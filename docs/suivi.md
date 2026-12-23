# Suivi d'avancement

Dernière mise à jour : 23/12/2026. « Testé » veut dire observé sur EVE-NG, pas seulement configuré.

| Partie | État | Preuve ou limite |
|---|---|---|
| Lab 1, connectivité | testé | [guide.md](guide.md) |
| Lab 2, VLAN et routage | testé | [lab2.md](lab2.md) |
| Lab 3, sécurité de niveau 2 | testé | [lab3-l2-security.md](lab3-l2-security.md) |
| Lab 4, ACL et administration | testé, sauf la connexion SSH complète | [lab4-acl-ssh.md](lab4-acl-ssh.md) |
| Lab 5, pare-feu et DMZ | testé, sauf la connexion SSH complète ; ping VPCS vers Internet non résolu | [lab5-parefeu-dmz.md](lab5-parefeu-dmz.md) |
| Lab 6, OSPF, BGP, IPsec | testé | [lab6-ospf-bgp-ipsec.md](lab6-ospf-bgp-ipsec.md) |
| Lab 7, IDS/IPS | non commencé, optionnel | demande une image à télécharger et de la mémoire |
| Lab 8, audit et rejeu des tests | testé | [lab8-audit-automatisation.md](lab8-audit-automatisation.md) |
| Cours réseau | écrit | [formation](formation/README.md) |
| Guide Huawei | écrit, commandes VRP non exécutées | [certifications](huawei/certifications.md), [comparatif](huawei/cisco-vrp.md) |
| Préparation d'entretien | écrit | [questions](entretien/questions.md), [scénarios](entretien/scenarios.md) |

## Ce que toi seul peux faire

1. **Créer les comptes d'administration**, avec un mot de passe que tu choisis. Au Lab 5, sur R1, SW1, SW2 et FW :

   ```
   configure terminal
   username admin privilege 15 secret MOT-DE-PASSE
   end
   write memory
   ```

   Puis, depuis ADMIN : `ssh -l admin 192.168.99.11` (SW1), `.12` (SW2), `.1` (R1) et `ssh -l admin 10.255.0.1` (FW). Sur R1 et FW, le compte disparaît au redémarrage du nœud.
2. **Décider pour le Lab 7** : il faut télécharger une image, par exemple une OPNsense avec Suricata.
3. **Pratiquer VRP** si tu obtiens un accès à eNSP Pro ou à un équipement, puis corriger le comparatif.

## Idées pour la suite

- Lab de haute disponibilité : deux passerelles et VRRP.
- IPv6 sur les Labs 2 et 6.
- Serveur syslog et NTP, les deux écarts laissés par l'audit.
