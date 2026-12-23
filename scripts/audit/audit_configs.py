#!/usr/bin/env python3
"""Lab 8 : audite les configs du depot avec NetGuard et suit les scores.

    python scripts/audit/audit_configs.py --netguard CHEMIN [--labs lab4 lab5]
    python scripts/audit/audit_configs.py --netguard CHEMIN --rapport docs/audit-configs.md

Code de sortie : 0 si aucun ecart HIGH hors exceptions, 2 sinon.
"""
import argparse
import re
import sys
from pathlib import Path

RACINE = Path(__file__).resolve().parents[2]
POIDS = {"critical": 0, "high": 1, "medium": 2, "low": 3, "info": 4}

# Chaque exception porte sa raison. Une exception sans raison serait un trou cache.
HORS_PERIMETRE = {
    "ISP": "simule l'operateur, hors de l'entreprise",
    "WEB": "simule un serveur, pas un equipement reseau",
    "ADMIN": "simule un poste, pas un equipement reseau",
}
ROUTEURS = {"R1", "FW", "EDGE", "BR", "ISP", "WEB", "ADMIN"}


def exception_acl(x):
    """Constats sur les ACL qui viennent des limites de NetGuard ou d'un choix documente."""
    if x.severity == "info":
        return "information : ACL utilisee par le NAT ou une class-map, ou regle non analysee"
    if x.kind in ("shadowed", "redundant") and " icmp " in x.rule:
        return "faux positif : NetGuard ne distingue pas les types ICMP"
    if x.acl == "TRANSIT-IN":
        return "TRANSIT-IN ne fait que l'anti-usurpation, le filtrage est fait par FW"
    return None


def seulement_span(chemin, resultat):
    """Vrai si les seuls ports en cause recoivent une copie SPAN, donc aucun poste."""
    texte = chemin.read_text(encoding="utf-8")
    span = {p.replace("Gi", "GigabitEthernet")
            for p in re.findall(r"^monitor session \d+ destination interface (\S+)", texte, re.M)}
    ports = set(re.findall(r"GigabitEthernet[\d/]+", " ".join(resultat.evidence)))
    return resultat.check_id in ("L2-03", "L2-04") and bool(ports) and ports <= span


def exception(equipement, controle):
    if equipement in HORS_PERIMETRE:
        return HORS_PERIMETRE[equipement]
    if controle == "L2-06" and equipement in ROUTEURS:
        return "faux positif : une interface de routeur n'a pas de DTP"
    return None


def secrets(chemin):
    """Lignes qui portent un secret lisible, meme si l'IOS le masque en type 7."""
    motif = re.compile(
        r"^\s*(enable password|username \S+ .*password|password|neighbor \S+ password|"
        r"crypto isakmp key|ip ospf message-digest-key|snmp-server community)\b", re.I)
    for n, ligne in enumerate(chemin.read_text(encoding="utf-8").splitlines(), 1):
        if motif.match(ligne) and "LabOnly-" not in ligne:
            yield n, ligne.split()[0]


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--netguard", required=True, help="dossier du depot NetGuard")
    p.add_argument("--labs", nargs="*", help="par defaut, tous les dossiers configs/labN")
    p.add_argument("--rapport", help="ecrit un rapport Markdown")
    a = p.parse_args()

    sys.path.insert(0, a.netguard)
    from netguard.config.acl import analyse_device_acls
    from netguard.config.checks import run_checks
    from netguard.config.parser import load_config

    labs = a.labs or sorted(d.name for d in (RACINE / "configs").glob("lab*") if d.is_dir())
    tableau, ecarts, exceptions, fuites = [], [], {}, []
    for lab in labs:
        for f in sorted((RACINE / "configs" / lab).glob("*.txt")):
            cfg = load_config(f)
            resultats = run_checks(cfg)
            retenus = []
            for r in resultats:
                if r.status == "fail":
                    raison = exception(f.stem, r.check_id)
                    if not raison and seulement_span(f, r):
                        raison = "port de destination SPAN : il ne recoit qu'une copie du trafic, aucun poste"
                    if raison:
                        exceptions.setdefault(raison, set()).add(f.stem)
                    else:
                        retenus.append((r.severity, r.check_id, r.title))
            for x in analyse_device_acls(cfg):
                raison = exception_acl(x)
                if f.stem in HORS_PERIMETRE:
                    continue
                if raison:
                    exceptions.setdefault(raison, set()).add(f.stem)
                else:
                    retenus.append((x.severity, "ACL", f"{x.acl} : {x.rule} ({x.detail})"))
            ok = sum(r.status == "pass" for r in resultats)
            tableau.append((lab, f.stem, ok, len(retenus), sum(s in ("high", "critical") for s, *_ in retenus)))
            ecarts += [(lab, f.stem, *e) for e in retenus]
            fuites += [(f.relative_to(RACINE), n, mot) for n, mot in secrets(f)]

    lignes = ["| Lab | Équipement | Contrôles réussis | Écarts | dont HIGH |", "|---|---|---|---|---|"]
    lignes += ["| {} | {} | {} | {} | {} |".format(*t) for t in tableau]
    print("\n".join(lignes))
    dernier = [e for e in ecarts if e[0] in labs[-2:]]
    detail = [f"- {lab} {eq}, {sev.upper()}, {cid} : {titre}"
              for lab, eq, sev, cid, titre in sorted(dernier, key=lambda e: (e[0], e[1], POIDS[e[2]]))]
    print("\nEcarts des deux derniers labs :", *detail, sep="\n")
    for chemin, n, mot in fuites:
        print(f"SECRET possible : {chemin}:{n} ({mot})")

    if a.rapport:
        texte = ["# Rapport d'audit des configurations", "",
                 "Généré par `scripts/audit/audit_configs.py` avec NetGuard. Ne pas modifier à la main.", "",
                 *lignes, "", "## Exceptions appliquées", "",
                 *[f"- {', '.join(sorted(v))} : {k}." for k, v in exceptions.items()], "",
                 "## Écarts restants des deux derniers labs", "", *(detail or ["Aucun."]), "",
                 "## Secrets possibles", "",
                 *([f"- {c.as_posix()}, ligne {n} ({m})" for c, n, m in fuites] or ["Aucun."]), ""]
        Path(a.rapport).write_text("\n".join(texte), encoding="utf-8", newline="\n")
    return 2 if any(e[2] in ("high", "critical") for e in dernier) else 0


if __name__ == "__main__":
    sys.exit(main())
