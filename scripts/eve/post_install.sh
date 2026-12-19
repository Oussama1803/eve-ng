#!/bin/bash
# post_install.sh
# A lancer en root sur EVE-NG, juste apres le premier demarrage et l'assistant initial.
# Fait : mise a jour, SSH, reglages noyau utiles, desactivation persistante de THP.
# Ne change PAS les mots de passe : fais "passwd root" toi-meme (voir docs/guide.md).
set -euo pipefail

[ "$(id -u)" -eq 0 ] || { echo "Lance ce script en root."; exit 1; }

echo "== 1. Virtualisation vue par EVE-NG =="
# On ne compte que les lignes "flags" : les noyaux recents ajoutent une ligne
# "vmx flags" par CPU, ce qui doublait le resultat (8 au lieu de 4).
n=$(grep -cE '^flags.*\b(vmx|svm)\b' /proc/cpuinfo || true)
if [ "$n" -eq 0 ]; then
    echo "KO : VT-x/AMD-V absent dans la VM. Coche 'Virtualize Intel VT-x/EPT or AMD-V/RVI'"
    echo "dans VMware et verifie que Hyper-V est desactive sous Windows. Arret."
    exit 1
fi
echo "OK : $n vCPU avec vmx/svm"

echo "== 2. Mise a jour du systeme =="
apt update
apt upgrade -y
apt autoremove -y

echo "== 3. SSH =="
systemctl enable --now ssh
systemctl --no-pager status ssh | head -n 3

echo "== 4. Reglages noyau =="
# Le PDF ajoute aussi kernel.shmmax = 134217728 : c'est PLUS PETIT que la valeur
# par defaut d'Ubuntu, donc ca reduit la limite au lieu de l'augmenter. On ne le met pas.
conf=/etc/sysctl.d/99-eve-lab.conf
echo "vm.max_map_count = 262144" > "$conf"
sysctl --system >/dev/null
sysctl vm.max_map_count

echo "== 5. Transparent Huge Pages desactive (persistant) =="
# Un simple echo dans /sys est perdu au reboot, d'ou le service systemd.
cat > /etc/systemd/system/disable-thp.service <<'EOF'
[Unit]
Description=Desactive Transparent Huge Pages (lab EVE-NG)

[Service]
Type=oneshot
# Sans RemainAfterExit, le service apparait "inactive" une fois l'echo fait,
# ce qui fait croire a une panne dans systemctl et dans verify.sh.
RemainAfterExit=yes
ExecStart=/bin/sh -c 'echo never > /sys/kernel/mm/transparent_hugepage/enabled'

[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
systemctl enable --now disable-thp.service
cat /sys/kernel/mm/transparent_hugepage/enabled

echo
echo "Termine. Pense a : passwd root, puis changer le mot de passe admin (web > System > Users)."
