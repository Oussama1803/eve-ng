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
configs/                       configs de Switch1, PC1, PC2
labs/Test-Basic-Network.unl    topologie PC1 - Switch1 - PC2 à importer
```

## État

- [ ] PC vérifié
- [ ] VM créée, EVE-NG installé
- [ ] Mots de passe changés, post_install.sh lancé
- [ ] Images ajoutées
- [ ] Topologie de test : ping PC1 <-> PC2
- [ ] Sauvegarde planifiée, verify.sh au vert

Les scripts n'ont pas encore été exécutés sur une vraie instance EVE-NG.
