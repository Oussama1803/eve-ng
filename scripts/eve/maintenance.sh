#!/bin/bash
# maintenance.sh
# Maintenance preventive, version prudente de celle du PDF.
#
# Le PDF fait "rm -rf /opt/unetlab/tmp/*". Ce dossier contient l'etat de chaque noeud
# demarre au moins une fois (disques de travail, configs, NVRAM). Le vider revient a
# faire "Wipe" sur TOUS les noeuds de TOUS les labs : on ne le fait que si on le demande.
#
# Le PDF redemarre aussi apache2 a chaque maintenance. Or les noeuds lances depuis
# l'interface web sont des processus fils d'Apache (meme groupe systemd) :
# "systemctl restart apache2" les tue TOUS, sans les arreter proprement.
# Constate sur la VM le 19/12/2026. On ne redemarre donc les services que sur demande,
# et seulement si aucun noeud ne tourne.
#
# Usage :  ./maintenance.sh                    (logs, disque, etat des services)
#          ./maintenance.sh --restart-services (en plus : redemarre apache2 et mysql)
#          ./maintenance.sh --wipe-tmp         (en plus : vide tmp)
# Les deux options exigent qu'aucun noeud ne tourne.
set -euo pipefail

nodes_running() { pgrep -f 'qemu-system|iol_wrapper|dynamips|vpcs' >/dev/null; }

echo "== Logs EVE-NG de plus de 30 jours =="
find /opt/unetlab/data/Logs/ -type f -mtime +30 -print -delete

echo "== Espace disque =="
df -h /

if [ "${1:-}" = "--wipe-tmp" ]; then
    if nodes_running; then
        echo "Des noeuds tournent encore : arrete tous les labs d'abord. tmp non vide."
        exit 1
    fi
    read -r -p "Effacer l'etat de TOUS les noeuds (/opt/unetlab/tmp) ? Tape OUI : " a
    [ "$a" = "OUI" ] && rm -rf /opt/unetlab/tmp/* && echo "tmp vide."
fi

if [ "${1:-}" = "--restart-services" ]; then
    if nodes_running; then
        echo "Des noeuds tournent : redemarrer apache2 les tuerait. Arrete tous les labs d'abord."
        exit 1
    fi
    echo "== Redemarrage des services web =="
    systemctl restart apache2 mysql
fi

echo "== Etat des services =="
systemctl is-active apache2 mysql
