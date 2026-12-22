#!/usr/bin/env python3
"""console_send.py : envoie des commandes a la console telnet d'un noeud EVE-NG.

A lancer sur EVE-NG. Chaque noeud demarre a une console telnet sur un port local
(32769, 32770, ... : survole le noeud dans l'interface web pour le voir).

Usage :
    python3 console_send.py PORT fichier.txt     # une commande par ligne
    python3 console_send.py PORT - < fichier.txt
Options (variables d'environnement) :
    DELAY=0.4   pause entre deux lignes (les vieux IOS perdent des caracteres si on va trop vite)
    WAIT=2      attente finale pour lire la sortie
Codes de sortie : 1 = mauvais argument, 2 = connexion impossible ou coupee,
3 = console muette (deja ouverte ailleurs).
Les lignes vides et celles qui commencent par "!" ou "#" sont ignorees.
"""
import os
import socket
import sys
import time


def read_all(sock, timeout):
    sock.settimeout(timeout)
    out = b""
    try:
        while True:
            chunk = sock.recv(65535)
            if not chunk:
                break
            out += chunk
    except socket.timeout:
        pass
    # Retire les sequences de negociation telnet (IAC = 0xff + 2 octets).
    clean, i = bytearray(), 0
    while i < len(out):
        if out[i] == 0xFF and i + 2 < len(out):
            i += 3
            continue
        clean.append(out[i])
        i += 1
    return clean.decode("utf-8", "replace").replace("\r", "")


def fail(code, message):
    print(f"ERREUR : {message}", file=sys.stderr)
    sys.exit(code)


def main():
    if len(sys.argv) != 3:
        print(__doc__)
        sys.exit(1)
    try:
        port = int(sys.argv[1])
        delay = float(os.environ.get("DELAY", "0.4"))
        wait = float(os.environ.get("WAIT", "2"))
    except ValueError as e:
        fail(1, f"PORT, DELAY et WAIT doivent etre des nombres ({e}).")
    if not 1 <= port <= 65535:
        fail(1, f"port invalide : {port}.")
    src = sys.argv[2]
    try:
        if src == "-":
            lines = sys.stdin.read().splitlines()
        else:
            with open(src, encoding="utf-8") as f:
                lines = f.read().splitlines()
    except OSError as e:
        fail(1, f"fichier de commandes illisible ({e}).")

    try:
        sock = socket.create_connection(("127.0.0.1", port), timeout=5)
    except OSError as e:
        fail(2, f"pas de console sur le port {port} ({e}). Le noeud est-il demarre ?")

    with sock:
        # Une console VPCS n'accepte qu'un client : si elle est deja ouverte ailleurs,
        # la connexion passe mais rien ne repond. On le voit ici, avant d'envoyer quoi
        # que ce soit.
        sock.sendall(b"\r")
        out = read_all(sock, 3)
        if not out:
            fail(3, f"la console {port} ne repond pas : deja ouverte ailleurs, ou noeud "
                    "en cours de demarrage. Aucune commande envoyee.")
        try:
            for line in lines:
                if not line.strip() or line.lstrip().startswith(("!", "#")):
                    continue
                sock.sendall(line.encode() + b"\r")
                time.sleep(delay)
                out += read_all(sock, 0.2)
            out += read_all(sock, wait)
        except OSError as e:
            print(out)
            fail(2, f"connexion coupee pendant l'envoi ({e}).")
    print(out)


if __name__ == "__main__":
    main()
