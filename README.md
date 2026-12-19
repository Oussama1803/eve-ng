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
configs/                       configs de Switch1 (IOL et vIOS-L2), PC1, PC2, wrapper Wireshark par clé SSH
labs/Lab1-PC-Switch-PC-viosl2.unl   topologie PC1 - Switch1 - PC2, switch vIOS-L2 (validée)
labs/Test-Basic-Network.unl         même topologie avec un switch IOL (demande iourc)
```

## État

Validé le 19/12/2026 sur une VM VMware Workstation (EVE-NG 6.2.0-4, 4 vCPU, 8 Go).

- [x] PC vérifié (VT-x actif, hyperviseur Windows coupé)
- [x] VM créée, EVE-NG installé
- [x] Mots de passe changés, post_install.sh lancé, SSH root par clé seulement
- [x] Images ajoutées (vIOS-L2, CSR1000v, Kali 2019.3, c3725, IOL sans iourc)
- [x] Topologie de test : ping PC1 <-> PC2, table MAC, capture Wireshark
- [x] Sauvegarde planifiée, verify.sh au vert (15 OK)

Reste à tester sur la VM : `maintenance.sh`, l'export des configs dans le `.unl`, le démarrage d'un nœud Kali.
