#!/bin/bash
# maintenance.sh
# Maintenance preventive, version prudente de celle du PDF.
#
# Le PDF fait "rm -rf /opt/unetlab/tmp/*". Ce dossier contient l'etat de chaque noeud
# demarre au moins une fois (disques de travail, configs, NVRAM). Le vider revient a
# faire "Wipe" sur TOUS les noeuds de TOUS les labs : on ne le fait que si on le demande.
#
# Usage :  ./maintenance.sh           (logs, disque, services)
#          ./maintenance.sh --wipe-tmp (en plus : vide tmp, seulement si aucun noeud ne tourne)
set -euo pipefail

echo "== Logs EVE-NG de plus de 30 jours =="
find /opt/unetlab/data/Logs/ -type f -mtime +30 -print -delete

echo "== Espace disque =="
df -h /

if [ "${1:-}" = "--wipe-tmp" ]; then
    if pgrep -f 'qemu-system|iol_wrapper|dynamips|vpcs' >/dev/null; then
        echo "Des noeuds tournent encore : arrete tous les labs d'abord. tmp non vide."
        exit 1
    fi
    read -r -p "Effacer l'etat de TOUS les noeuds (/opt/unetlab/tmp) ? Tape OUI : " a
    [ "$a" = "OUI" ] && rm -rf /opt/unetlab/tmp/* && echo "tmp vide."
fi

echo "== Redemarrage des services web =="
systemctl restart apache2 mysql
systemctl is-active apache2 mysql
