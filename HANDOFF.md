# Reprise du lab EVE-NG (à coller au début d'une nouvelle conversation)

Tu reprends un lab avec moi, sur mon PC Windows « WALILI ». Tu as accès à mon dossier `projet reseau`.

## Le lab

Il s'agit du « Lab EVE-NG 1 : installation et configuration complète » de ma formation. Je joins le PDF si je l'ai sous la main. Ce lab porte sur le réseau et l'infrastructure : installer EVE-NG Community dans une VM VMware, ajouter des images Cisco (IOL, Dynamips, QEMU) et Linux (Kali), monter une topologie PC1 - Switch1 - PC2 et tester les pings. Il se termine par l'optimisation, la sauvegarde et une checklist de validation. Il sert de base aux labs de sécurité réseau qui suivent.

## Comment on travaille

- On fait le lab ensemble. Tu exécutes ce que tu peux sur mon PC, mais avant chaque étape tu m'expliques ce qu'on fait et pourquoi, pour que je comprenne vraiment. Je veux pouvoir agrandir le projet ensuite.
- Tu me demandes avant tout ce qui touche au système : installer un logiciel, modifier le BIOS ou les fonctionnalités Windows, redémarrer.
- Ce qui se passe dans l'interface graphique (assistant VMware, installation d'EVE-NG dans la VM, interface web), c'est moi qui le fais, et tu me guides.

## Déjà fait (dans une session cloud précédente)

Tout est sur GitHub : dépôt `Oussama1803/eve-ng`, branche `claude/eloquent-wright-wj82ti`.

```
docs/guide.md                  le lab étape par étape, avec les erreurs du PDF corrigées
scripts/host/check_host.ps1    vérifie le PC Windows (VT-x, Hyper-V/VBS, RAM, disque)
scripts/eve/post_install.sh    à lancer sur EVE-NG : mise à jour, SSH, sysctl, THP persistant
scripts/eve/install_image.sh   range une image IOL/Dynamips/QEMU et fixe les permissions
scripts/eve/verify.sh          checklist de validation automatique
scripts/eve/backup_eve.sh      sauvegarde labs + config + base MySQL, avec rotation
scripts/eve/maintenance.sh     maintenance sans vider /opt/unetlab/tmp par erreur
configs/                       Switch1.txt, PC1.vpc, PC2.vpc
labs/Test-Basic-Network.unl    topologie PC1 - Switch1 - PC2 à importer
```

Aucun de ces scripts n'a encore tourné sur une vraie VM EVE-NG : on les valide en avançant.

Erreurs du PDF déjà identifiées (le détail est dans `docs/guide.md`) :

- La c3725 est une image Dynamips, pas IOSv.
- `i86bi_linux_l2` est un switch IOL, pas un routeur IOSvL2. Dans EVE-NG, il faut donc choisir le template « Cisco IOL ».
- Les images IOL ont besoin d'un fichier de licence `iourc`, et le PDF n'en parle pas. Sans ce fichier, on utilise vIOS-L2.
- Il n'y a pas de DHCP dans la topologie : les IP des PC sont fixes.
- `kernel.shmmax = 134217728` réduit la limite au lieu de l'augmenter.
- `echo never > .../transparent_hugepage` n'est pas persistant après un reboot.
- `rm -rf /opt/unetlab/tmp/*` efface l'état de tous les nœuds.
- VMware Player n'existe plus. VMware Workstation Pro est gratuit pour un usage personnel.

## Étapes

- [x] 0. Cloner la branche dans `C:\Users\WaliliFood\eve-ng`
- [x] 1. Lancer `scripts\host\check_host.ps1` et corriger les points [KO] (VT-x dans le BIOS, Hyper-V/VBS/intégrité de la mémoire)
- [x] 2. Télécharger l'ISO EVE-NG Community, le Client Side Pack, VMware Workstation Pro et WinSCP
- [x] 3. Créer la VM (4 vCPU ou plus, 8 Go de RAM ou plus, 100 Go de disque, NAT, case VT-x/EPT cochée) et installer EVE-NG
- [x] 4. Premier démarrage : changer les mots de passe root et admin, mettre à jour `wireshark_wrapper.bat`, lancer `post_install.sh`
- [x] 5. Ajouter les images avec WinSCP puis `install_image.sh`
- [x] 6. Monter la topologie de test et faire les pings (PC1 -> 192.168.1.1, PC1 -> PC2), puis capturer le trafic avec Wireshark
- [x] 7. Sauvegarde planifiée, `verify.sh` au vert

Les étapes 0 à 7 ont été faites le 19/12/2026 sur la VM `EVE-NG-Lab` (192.168.69.130). verify.sh : 15 OK. Le détail des corrections est dans `docs/guide.md`.

## Pour commencer

Fais l'étape 0, puis lance l'étape 1 et explique-moi le résultat ligne par ligne :

```powershell
cd "projet reseau"
git clone -b claude/eloquent-wright-wj82ti https://github.com/Oussama1803/eve-ng.git eve-ng
cd eve-ng
powershell -ExecutionPolicy Bypass -File .\scripts\host\check_host.ps1
```

Si `git` n'est pas installé, télécharge le ZIP de la branche depuis GitHub et décompresse-le dans `eve-ng`.
