#!/bin/bash
# backup_eve.sh
# Version corrigee du script du PDF :
#  - ajoute la base MySQL (utilisateurs, dossiers des labs), absente du PDF ;
#  - sauvegarde les images a part et seulement si demande (elles pesent des dizaines de Go) ;
#  - garde les 7 dernieres sauvegardes au lieu de remplir le disque.
#
# Usage :  ./backup_eve.sh            (labs + config + base)
#          ./backup_eve.sh --images   (ajoute /opt/unetlab/addons)
# Planifier chaque nuit a 2h :
#   (crontab -l 2>/dev/null; echo "0 2 * * * /root/eve/backup_eve.sh >> /var/log/backup_eve.log 2>&1") | crontab -
set -euo pipefail
status=0
# Les dumps contiennent les hash des mots de passe web : lisibles par root seulement.
umask 077

BACKUP_DIR=/backup/eve-ng
KEEP=7
DATE=$(date +%Y%m%d_%H%M%S)
DEST="$BACKUP_DIR/$DATE"

mkdir -p "$DEST"

tar -czf "$DEST/labs.tar.gz"   -C /opt/unetlab labs
tar -czf "$DEST/config.tar.gz" -C /opt/unetlab/html includes
# eve_ng_db : utilisateurs et dossiers de l'interface web. guacdb : console HTML5.
# MySQL refuse root sans mot de passe sur EVE-NG. On passe par le compte de
# maintenance d'Ubuntu (/etc/mysql/debian.cnf, lisible par root seulement) :
# aucun mot de passe n'est ecrit dans ce script.
MYCNF=/etc/mysql/debian.cnf
for db in eve_ng_db guacdb; do
    if ! mysqldump --defaults-file="$MYCNF" --single-transaction "$db" > "$DEST/$db.sql"; then
        echo "ERREUR : dump MySQL de $db echoue."
        rm -f "$DEST/$db.sql"
        status=1
    fi
done

if [ "${1:-}" = "--images" ]; then
    tar -czf "$DEST/addons.tar.gz" -C /opt/unetlab addons
fi

# Rotation : on ne garde que les $KEEP sauvegardes les plus recentes.
ls -1dt "$BACKUP_DIR"/*/ | tail -n +$((KEEP + 1)) | xargs -r rm -rf

du -sh "$DEST"
echo "Sauvegarde terminee : $DEST"
echo "Copie-la aussi HORS de la VM (WinSCP), sinon elle disparait avec la VM."
exit $status
