# Suivi d'avancement

Dernière mise à jour : 23/12/2026. « Testé » veut dire observé sur EVE-NG, pas seulement configuré.

| Partie | État | Preuve ou limite |
|---|---|---|
| Lab 1, connectivité | testé | [guide.md](guide.md) |
| Lab 2, VLAN et routage | testé | [lab2.md](lab2.md) |
| Lab 3, sécurité de niveau 2 | testé | [lab3-l2-security.md](lab3-l2-security.md) |
| Lab 4, ACL et administration | testé | [lab4-acl-ssh.md](lab4-acl-ssh.md) |
| Lab 5, pare-feu et DMZ | testé | [lab5-parefeu-dmz.md](lab5-parefeu-dmz.md) |
| Lab 6, OSPF, BGP, IPsec | testé | [lab6-ospf-bgp-ipsec.md](lab6-ospf-bgp-ipsec.md) |
| Lab 7, poste SOC | testé en détection (IDS) et en SSH complet, pas en blocage (IPS) | [lab7-soc-ids.md](lab7-soc-ids.md) |
| Lab 8, audit et rejeu des tests | testé | [lab8-audit-automatisation.md](lab8-audit-automatisation.md) |
| Cours réseau et SOC | écrit | [formation](formation/README.md) |
| Guide Huawei | écrit, commandes VRP non exécutées | [certifications](huawei/certifications.md), [comparatif](huawei/cisco-vrp.md) |
| Préparation d'entretien | écrit | [questions](entretien/questions.md), [scénarios](entretien/scenarios.md) |

## Ce que toi seul peux faire

1. **Recréer la clé et le compte SSH** après un redémarrage de R1 ou FW, avec ton mot de passe : [commandes](lab7-soc-ids.md#connexion-ssh-complète).
2. **Pratiquer VRP** si tu obtiens un accès à eNSP Pro ou à un équipement, puis corriger le comparatif.

## Idées pour la suite

- Lab de haute disponibilité : deux passerelles et VRRP.
- IPv6 sur les Labs 2 et 6.
- Suricata en mode IPS, sur le chemin entre FW et la DMZ.
- Un SIEM (Wazuh ou Elastic), sur une machine avec plus de mémoire.
