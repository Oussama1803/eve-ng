# Rapport d'audit des configurations

Généré par `scripts/audit/audit_configs.py` avec NetGuard. Ne pas modifier à la main.

| Lab | Équipement | Contrôles réussis | Écarts | dont HIGH |
|---|---|---|---|---|
| lab2 | R1 | 3 | 8 | 3 |
| lab2 | SW1 | 4 | 13 | 7 |
| lab2 | SW2 | 4 | 13 | 7 |
| lab3 | R1 | 3 | 8 | 3 |
| lab3 | SW1 | 9 | 8 | 3 |
| lab3 | SW2 | 9 | 8 | 3 |
| lab4 | ADMIN | 4 | 0 | 0 |
| lab4 | R1 | 8 | 3 | 0 |
| lab4 | SW1 | 14 | 3 | 0 |
| lab4 | SW2 | 14 | 3 | 0 |
| lab5 | ADMIN | 4 | 0 | 0 |
| lab5 | FW | 8 | 3 | 0 |
| lab5 | ISP | 4 | 0 | 0 |
| lab5 | R1 | 8 | 3 | 0 |
| lab5 | SW1 | 14 | 3 | 0 |
| lab5 | SW2 | 14 | 3 | 0 |
| lab5 | WEB | 3 | 0 | 0 |
| lab6 | BR | 10 | 2 | 0 |
| lab6 | EDGE | 10 | 2 | 0 |
| lab6 | ISP | 9 | 0 | 0 |
| lab6 | R1 | 10 | 2 | 0 |

## Exceptions appliquées

- BR, EDGE, FW, R1 : faux positif : une interface de routeur n'a pas de DTP.
- ADMIN : simule un poste, pas un equipement reseau.
- BR, EDGE, FW, R1 : information : ACL utilisee par le NAT ou une class-map, ou regle non analysee.
- ISP : simule l'operateur, hors de l'entreprise.
- R1 : TRANSIT-IN ne fait que l'anti-usurpation, le filtrage est fait par FW.
- WEB : simule un serveur, pas un equipement reseau.
- BR, EDGE : faux positif : NetGuard ne distingue pas les types ICMP.

## Écarts restants des deux derniers labs

- lab5 FW, MEDIUM, LOG-01 : Remote syslog configured
- lab5 FW, LOW, MGMT-05 : Legal warning banner
- lab5 FW, LOW, LOG-02 : NTP time source configured
- lab5 R1, MEDIUM, LOG-01 : Remote syslog configured
- lab5 R1, LOW, MGMT-05 : Legal warning banner
- lab5 R1, LOW, LOG-02 : NTP time source configured
- lab5 SW1, MEDIUM, LOG-01 : Remote syslog configured
- lab5 SW1, LOW, MGMT-05 : Legal warning banner
- lab5 SW1, LOW, LOG-02 : NTP time source configured
- lab5 SW2, MEDIUM, LOG-01 : Remote syslog configured
- lab5 SW2, LOW, MGMT-05 : Legal warning banner
- lab5 SW2, LOW, LOG-02 : NTP time source configured
- lab6 BR, MEDIUM, LOG-01 : Remote syslog configured
- lab6 BR, LOW, LOG-02 : NTP time source configured
- lab6 EDGE, MEDIUM, LOG-01 : Remote syslog configured
- lab6 EDGE, LOW, LOG-02 : NTP time source configured
- lab6 R1, MEDIUM, LOG-01 : Remote syslog configured
- lab6 R1, LOW, LOG-02 : NTP time source configured

## Secrets possibles

Aucun.
