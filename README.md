# Lab EVE-NG

Installation et configuration d'EVE-NG Community, base des labs de sécurité réseau de la formation.

Domaine : réseau / infrastructure (préparation de l'environnement). Les labs suivants s'appuieront dessus pour la partie sécurité.

## Contenu

```
docs/guide.md                  le lab pas à pas, avec les corrections du PDF
scripts/host/check_host.ps1    vérifie le PC Windows (VT-x, Hyper-V, RAM, disque)
scripts/eve/post_install.sh    mise à jour, SSH, réglages noyau, THP
scripts/eve/install_image.sh   range une image IOL / Dynamips / QEMU et fixe les permissions
scripts/eve/verify.sh          checklist de validation automatique
scripts/eve/backup_eve.sh      sauvegarde labs + config + base MySQL, avec rotation
scripts/eve/maintenance.sh     maintenance sans effacer l'état des nœuds
scripts/eve/console_send.py    envoie des commandes à la console telnet d'un nœud
scripts/eve/vnc_shot.py        capture PNG de l'écran d'un nœud VNC (Kali, Linux)
docs/lab2.md                   Lab 2 : VLAN, trunk 802.1Q, routage inter-VLAN
configs/                       configs de Switch1 (IOL et vIOS-L2), PC1, PC2, wrapper Wireshark par clé SSH
configs/lab2/                  configs de SW1, SW2 et R1 du Lab 2
labs/Lab1-PC-Switch-PC-viosl2.unl   topologie PC1 - Switch1 - PC2, switch vIOS-L2 (validée)
labs/Lab2-Segmentation-VLAN.unl     deux switches vIOS-L2, trunk, R1 router-on-a-stick, 4 PC (validée)
labs/Test-Basic-Network.unl         même topologie avec un switch IOL (demande iourc)
labs/Test-Kali.unl                  un nœud Kali seul, pour tester une image Linux
```

## État

Validé le 19/12/2026 sur une VM VMware Workstation (EVE-NG 6.2.0-4, 4 vCPU, 8 Go).

- [x] PC vérifié (VT-x actif, hyperviseur Windows coupé)
- [x] VM créée, EVE-NG installé
- [x] Mots de passe changés, post_install.sh lancé, SSH root par clé seulement
- [x] Images ajoutées (vIOS-L2, CSR1000v, Kali 2019.3, c3725, IOL sans iourc)
- [x] Topologie de test : ping PC1 <-> PC2, table MAC, capture Wireshark
- [x] Sauvegarde planifiée, verify.sh au vert (15 OK)
- [x] maintenance.sh testé, et corrigé : redémarrer apache2 tuait tous les nœuds
- [x] Configs exportées dans le .unl vIOS-L2 (Export all CFGs), le lab démarre déjà configuré
- [x] Nœud Kali 2019.3 démarré jusqu'à l'écran de connexion
- [x] Lab 2 (20/12/2026) : VLAN 10 et 20 isolés, routage inter-VLAN par R1, ping PC1 -> PC2 et PC4 en TTL 63
