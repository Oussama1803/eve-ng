#!/usr/bin/env python3
"""Resume du poste SOC : alertes Suricata, journaux des equipements, horloges.

    soc_rapport [minutes]     par defaut, les 60 dernieres minutes
"""
import collections
import datetime as dt
import json
import pathlib
import re
import sys

MINUTES = int(sys.argv[1]) if len(sys.argv) > 1 else 60
DEBUT = dt.datetime.now(dt.timezone.utc) - dt.timedelta(minutes=MINUTES)
NOMS = {"192.168.99.1": "R1", "192.168.99.11": "SW1", "192.168.99.12": "SW2", "10.255.0.1": "FW"}


def quand(texte):
    texte = re.sub(r"([+-]\d\d)(\d\d)$", r"\1:\2", texte)
    return dt.datetime.fromisoformat(texte)


alertes, evenements = collections.Counter(), collections.Counter()
eve = pathlib.Path("/var/log/suricata/eve.json")
for ligne in eve.open() if eve.exists() else []:
    try:
        e = json.loads(ligne)
        if quand(e["timestamp"]) < DEBUT:
            continue
    except (ValueError, KeyError):
        continue
    evenements[e["event_type"]] += 1
    if e["event_type"] == "alert":
        alertes[e["alert"]["severity"], e["alert"]["signature"], e["src_ip"], e["dest_ip"]] += 1

refus, volumes = collections.Counter(), collections.Counter()
for f in sorted(pathlib.Path("/var/log/equipements").glob("*.log")):
    nom = NOMS.get(f.stem, f.stem)
    for ligne in f.open(errors="replace"):
        try:
            if quand(ligne.split()[0]) < DEBUT:
                continue
        except (ValueError, IndexError):
            continue
        volumes[nom] += 1
        m = re.search(r"list (\S+) denied (\S+) (\d[\d.]+)\S* .*?-> (\d[\d.]+)\(?(\d*)", ligne)
        if m:
            refus[nom, m[1], m[2], m[3], m[4] + (":" + m[5] if m[5] else "")] += 1
        m = re.search(r"Dropping (\S+) (?:session|pkt) (\d[\d.]+):\d+ (\d[\d.]+):(\d+)", ligne)
        if m:
            refus[nom, "pare-feu", m[1], m[2], m[3] + ":" + m[4]] += 1

print(f"RAPPORT SOC, {MINUTES} dernieres minutes")
print("\nAlertes Suricata (gravite 1 = la plus haute)")
for (g, sig, src, dst), n in sorted(alertes.items(), key=lambda x: (x[0][0], -x[1])):
    print(f"  [{g}] {n:3} x {src} -> {dst} : {sig}")
if not alertes:
    print("  aucune")
print("\nRefus journalises par les equipements")
for (nom, regle, proto, src, dst), n in refus.most_common(20):
    print(f"  {n:3} x {nom} {regle} : {proto} {src} -> {dst}")
if not refus:
    print("  aucun")
print("\nLignes recues :", ", ".join(f"{k} {v}" for k, v in sorted(volumes.items())) or "aucune")
muets = sorted(set(NOMS.values()) - set(volumes))
if muets:
    print("Sans journal :", ", ".join(muets), "(equipement calme, ou journalisation en panne)")
print("Evenements reseau :", ", ".join(f"{k} {v}" for k, v in sorted(evenements.items())) or "aucun")
