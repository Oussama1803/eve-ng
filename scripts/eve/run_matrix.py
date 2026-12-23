#!/usr/bin/env python3
"""Lab 8 : rejoue la matrice de tests d'un lab sur les consoles EVE-NG.

A lancer sur EVE-NG, lab demarre :
    python3 run_matrix.py labs/tests/lab5.json

Chaque test envoie une commande a une console et compare la sortie a une
expression reguliere. Les consoles sont traitees en parallele, une session
par console. Les commandes ne modifient aucune configuration.

Un test de blocage n'est retenu que si son temoin (un flux autorise depuis la
meme source) a reussi. Sinon il est "non concluant" : une machine eteinte ne
prouve pas qu'un filtre fonctionne.

Code de sortie : 0 si tout est conforme, 1 sinon, 2 si une console ne repond pas.
"""
import json
import re
import socket
import sys
import threading
import time

PROMPT = re.compile(rb"[\w.~:@/-]+(?:\([\w-]+\))?[#>] ?$")


class Console:
    def __init__(self, port):
        self.s = socket.create_connection(("127.0.0.1", port), timeout=5)
        self.s.settimeout(0.3)
        if not self.envoie("", 6).strip():
            raise OSError("console muette, deja ouverte ailleurs ?")

    def envoie(self, ligne, delai=20):
        self.s.sendall(ligne.encode() + b"\r")
        fin, recu = time.time() + delai, b""
        while time.time() < fin:
            try:
                bloc = self.s.recv(65535)
                if not bloc:
                    break
                recu += bloc
            except socket.timeout:
                if PROMPT.search(re.sub(rb"\x1b\[[0-9;?]*[a-zA-Z]", b"", recu).rstrip()):
                    break
        # Retire la negociation telnet et les sequences d'affichage du terminal.
        recu = re.sub(rb"\xff..|\x1b\[[0-9;?]*[a-zA-Z]", b"", recu)
        return recu.decode("latin1").replace("\r", "")


def une_console(port, tests, prepare, resultats, erreurs):
    try:
        c = Console(port)
        for ligne in prepare:
            c.envoie(ligne)
        for t in tests:
            # Le premier paquet peut se perdre pendant la resolution ARP :
            # un flux autorise a droit a trois essais, un blocage a un seul.
            for _ in range(1 if t["type"] == "bloque" else 3):
                sortie = c.envoie(t["cmd"])
                ok = re.search(t["attendu"], sortie) is not None
                if ok:
                    break
            resultats[t["nom"]] = (ok, sortie)
        c.s.close()
    except OSError as e:
        erreurs.append(f"console {port} : {e}")


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    plan = json.load(open(sys.argv[1], encoding="utf-8"))
    par_port, resultats, erreurs = {}, {}, []
    for t in plan["tests"]:
        par_port.setdefault(plan["consoles"][t["source"]], []).append(t)
    fils = [threading.Thread(target=une_console, args=(p, ts, plan["prepare"].get(ts[0]["source"], []), resultats, erreurs))
            for p, ts in par_port.items()]
    for f in fils:
        f.start()
    for f in fils:
        f.join()

    print(f"# {plan['lab']}\n\n| Source | Test | Attendu | Resultat |\n|---|---|---|---|")
    conformes = 0
    for t in plan["tests"]:
        ok, sortie = resultats.get(t["nom"], (False, ""))
        verdict = "conforme" if ok else "NON CONFORME"
        temoin = t.get("temoin")
        if t["type"] == "bloque" and not resultats.get(temoin, (False,))[0]:
            verdict, ok = f"non concluant, temoin en echec ({temoin})", False
        conformes += ok
        print(f"| {t['source']} | {t['nom']} | {t['type']} | {verdict} |")
        if not ok:
            print("\n".join("    " + x for x in sortie.splitlines()[-6:]), file=sys.stderr)
    print(f"\n{conformes} conformes sur {len(plan['tests'])}.")
    for e in erreurs:
        print("ERREUR", e, file=sys.stderr)
    sys.exit(2 if erreurs else conformes != len(plan["tests"]))


if __name__ == "__main__":
    main()
