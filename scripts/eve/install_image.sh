#!/bin/bash
# install_image.sh
# Range une image deja copiee sur EVE-NG (par ex. dans /tmp avec WinSCP) au bon endroit,
# puis corrige les permissions.
#
# Usage :
#   ./install_image.sh iol      /tmp/i86bi_linux_l2-adventerprisek9-ms.high_iron_20180619.bin
#   ./install_image.sh dynamips /tmp/c3725-adventerprisek9-mz.124-15.T14.bin
#   ./install_image.sh qemu     /tmp/linux-kali-large-2019.3.tgz
#   ./install_image.sh qemu     /tmp/vios_l2-adventerprisek9-m.ssa.high_iron_20180619.qcow2 viosl2-high_iron_20180619
#
# Pour QEMU, EVE-NG attend un DOSSIER par image, nomme <prefixe>-<version>
# (prefixes : vios, viosl2, csr1000vng, linux, ...), contenant un disque virtioa.qcow2
# (ou hda.qcow2 selon le template). Les .tgz du pack Linux contiennent deja ce dossier.
set -euo pipefail

ADDONS=/opt/unetlab/addons
type=${1:-}; src=${2:-}; folder=${3:-}

[ "$(id -u)" -eq 0 ] || { echo "Lance ce script en root."; exit 1; }
[ -n "$type" ] && [ -f "$src" ] || { sed -n '2,15p' "$0"; exit 1; }

case "$type" in
  iol)
    mv -v "$src" "$ADDONS/iol/bin/"
    if [ ! -f "$ADDONS/iol/bin/iourc" ]; then
        echo "ATTENTION : pas de fichier iourc dans $ADDONS/iol/bin/."
        echo "Les images IOL ne demarrent pas sans licence iourc. Elle doit venir de la meme"
        echo "source legale que l'image. Sinon, utilise vIOS / vIOS-L2 (QEMU), qui n'en ont pas besoin."
    fi
    ;;
  dynamips)
    mv -v "$src" "$ADDONS/dynamips/"
    ;;
  qemu)
    case "$src" in
      *.tgz|*.tar.gz)
        tar -xzvf "$src" -C "$ADDONS/qemu/"
        rm -f "$src"
        ;;
      *.qcow2)
        [ -n "$folder" ] || { echo "Pour un .qcow2, donne le nom du dossier (3e argument)."; exit 1; }
        mkdir -p "$ADDONS/qemu/$folder"
        mv -v "$src" "$ADDONS/qemu/$folder/virtioa.qcow2"
        ;;
      *) echo "Format QEMU non gere : $src"; exit 1 ;;
    esac
    ;;
  *) echo "Type inconnu : $type (iol | dynamips | qemu)"; exit 1 ;;
esac

/opt/unetlab/wrappers/unl_wrapper -a fixpermissions
echo "OK. Contenu de $ADDONS/$type :"
ls -la "$ADDONS/$type" | tail -n +2
