# Labs réseau et sécurité réseau sur EVE-NG

Un réseau d'entreprise monté pas à pas dans EVE-NG Community : d'abord la commutation et le routage, puis le durcissement, le filtrage, la DMZ et le VPN. Les équipements sont des Cisco virtuels (vIOS-L2, c3725), avec des scripts Bash et Python pour l'exploitation de la VM.

## État

| Lab | Sujet | État |
|---|---|---|
| 1 | [Installation d'EVE-NG et connectivité de base](docs/guide.md) | réalisé, 19/12/2026 |
| 2 | [VLAN, trunk 802.1Q, routage inter-VLAN](docs/lab2.md) | réalisé, 20/12/2026 |
| 3 | [Sécurité de niveau 2 : VLAN natif, port-security, DHCP snooping, DAI, BPDU guard, root guard](docs/lab3-l2-security.md) | réalisé, 23/12/2026 |
| 4 | [ACL entre les VLAN, SSH, VLAN de gestion](docs/lab4-acl-ssh.md) | réalisé, 23/12/2026 |
| 5 | [Pare-feu à zones, DMZ et NAT](docs/lab5-parefeu-dmz.md) | réalisé, 23/12/2026 |
| 6 | [OSPF, BGP filtré et VPN IPsec](docs/lab6-ospf-bgp-ipsec.md) | réalisé, 23/12/2026 |
| 7 | [Poste SOC : IDS Suricata, journaux et NTP](docs/lab7-soc-ids.md) | réalisé, 23/12/2026 |
| 8 | [Audit des configurations et rejeu automatique des tests](docs/lab8-audit-automatisation.md) | réalisé, 23/12/2026 |

L'avancement détaillé et ce qui n'est pas testé sont dans [docs/suivi.md](docs/suivi.md).

## Apprendre avec ce dépôt

- **Pour commencer : [réviser le projet en une heure](docs/revision-express.md)**
- [Cours réseau et SOC en huit chapitres](docs/formation/README.md), avec exercices corrigés
- [Certifications Huawei](docs/huawei/certifications.md) et [comparatif Cisco / VRP](docs/huawei/cisco-vrp.md)
- [Questions](docs/entretien/questions.md) et [scénarios d'entretien](docs/entretien/scenarios.md)

L'architecture, les flux attendus et les choix de conception sont dans [docs/architecture.md](docs/architecture.md). Les adresses sont dans [docs/ip-addressing.md](docs/ip-addressing.md).

## Topologie actuelle

```mermaid
graph TD
  R1["R1, routage inter-VLAN"] ---|"trunk 802.1Q"| SW2
  SW2 ---|"trunk 802.1Q"| SW1
  SW1 --- PC1["PC1, VLAN 10"]
  SW1 --- PC2["PC2, VLAN 20"]
  SW2 --- PC3["PC3, VLAN 10"]
  SW2 --- PC4["PC4, VLAN 20"]
  SW1 --- GV["GUEST et VOICE, VLAN 40 et 30"]
  SW2 --- ADMIN["ADMIN, VLAN 99"]
  FW["FW, pare-feu à zones"] --- R1
  FW --- WEB["WEB, DMZ"]
  FW --- ISP["ISP, Internet simulé"]
  ISP --- EXT["EXT, client externe"]
  SW2 -.->|"copie du trafic, SPAN"| SOC["SOC, VLAN 99"]
```

C'est le Lab 7, qui contient tout le Lab 5. Le Lab 6 a sa propre topologie, siège et agence.

Testé : PC1 joint PC3 à travers le trunk. Sans routeur, PC1 ne joint pas PC2. Avec R1, il le joint, et le TTL passe de 64 à 63.

Au Lab 3, trois protections ont été testées par un blocage réel : port-security ferme le port d'un poste inconnu, DHCP snooping coupe un serveur DHCP non autorisé, et DAI rejette les ARP d'une adresse non attribuée.

## Contenu

```
docs/guide.md                  Lab 1 pas à pas, avec les corrections du PDF
docs/lab2.md                   Lab 2 : étapes, tests, faiblesses restantes
docs/lab3-l2-security.md       Lab 3 : protections, tests de blocage, limites
docs/lab4-acl-ssh.md           Lab 4 : ACL, SSH, VLAN de gestion
docs/lab5-parefeu-dmz.md       Lab 5 : zones, NAT, matrice de flux, tests
docs/lab6-ospf-bgp-ipsec.md    Lab 6 : routage et VPN entre deux sites, pannes provoquées
docs/lab8-audit-automatisation.md   Lab 8 : audit et rejeu des tests
docs/lab7-soc-ids.md           Lab 7 : poste SOC, alertes observées, limites
docs/suivi.md                  avancement et limites
docs/formation/, huawei/, entretien/   supports d'apprentissage
docs/architecture.md           zones, frontières, flux, ressources, feuille de route
docs/ip-addressing.md          réseaux, équipements, ports des switches

labs/Lab1-PC-Switch-PC-viosl2.unl   PC1, Switch1, PC2 en vIOS-L2 (validé)
labs/Lab2-Segmentation-VLAN.unl     deux switches, R1, quatre PC (validé)
labs/Lab3-Securite-L2.unl           Lab 2 durci au niveau 2, configs incluses
labs/Lab4-ACL-SSH.unl               Lab 3 avec ACL et administration
labs/Lab5-Parefeu-DMZ.unl           Lab 4 avec pare-feu, DMZ et Internet simulé
labs/Lab6-OSPF-BGP-IPsec.unl        siège, opérateur et agence
labs/Lab7-SOC-IDS.unl               Lab 5 avec le poste SOC (image à construire)
labs/tests/                         matrices de tests rejouables
labs/Test-Basic-Network.unl         Lab 1 avec un switch IOL (demande iourc)
labs/Test-Kali.unl                  un nœud Kali seul

configs/                       Lab 1 : Switch1, PC1, PC2, et wrapper Wireshark par clé SSH
configs/lab2/                  SW1, SW2, R1
configs/lab3/                  SW1, SW2, R1 après durcissement
configs/lab4/ à lab7/          configs complètes de chaque lab

scripts/host/check_host.ps1    vérifie le PC Windows (VT-x, Hyper-V, RAM, disque)
scripts/eve/post_install.sh    mise à jour, SSH, réglages noyau, THP
scripts/eve/install_image.sh   range une image IOL, Dynamips ou QEMU
scripts/eve/verify.sh          checklist de validation automatique
scripts/eve/backup_eve.sh      sauvegarde labs, config et base MySQL, avec rotation
scripts/eve/maintenance.sh     maintenance sans effacer l'état des nœuds
scripts/eve/console_send.py    envoie des commandes à la console d'un nœud
scripts/eve/run_matrix.py      rejoue les tests d'un lab et vérifie les résultats
scripts/soc/                   construit l'image du poste SOC, règles Suricata, rapport
scripts/audit/audit_configs.py audite les configs avec NetGuard
scripts/eve/vnc_shot.py        capture PNG de l'écran d'un nœud VNC
```

## Environnement

EVE-NG Community 6.2.0-4 dans VMware Workstation, 4 vCPU et 8 Go de RAM.

Les images Cisco sont propriétaires : elles ne sont pas dans ce dépôt et doivent venir d'une source légale. Images utilisées : vIOS-L2 (high_iron_20180619), c3725 (12.4(15)T14), Kali 2019.3. Le poste SOC utilise Debian 12, une image libre.

Les mots de passe `cisco` des configs du Lab 1 ne servent que dans un lab isolé. Les secrets `LabOnly-...` du Lab 6 sont publics et ne doivent pas être réutilisés.

## Un point appris en route

Redémarrer Apache sur EVE-NG tue tous les nœuds lancés depuis l'interface web, car ce sont ses processus fils. `maintenance.sh` ne le fait donc que sur demande, et refuse si un nœud tourne.
