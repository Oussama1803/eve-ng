#!/bin/bash
# verify.sh
# Coche automatiquement ce qui peut l'etre dans la checklist de validation du lab.
# A lancer en root sur EVE-NG. Ne modifie rien.

pass=0; fail=0
check() {  # check "libelle" commande...
    local label=$1; shift
    if "$@" >/dev/null 2>&1; then echo "[x] $label"; pass=$((pass+1))
    else echo "[ ] $label"; fail=$((fail+1)); fi
}

echo "== Installation =="
check "Interface web repond (http://localhost)" curl -fsS -o /dev/null http://localhost/
check "Apache actif"                            systemctl is-active --quiet apache2
check "MySQL actif"                             systemctl is-active --quiet mysql
check "Au moins une image IOL"                  sh -c 'ls /opt/unetlab/addons/iol/bin/*.bin'
# Sans iourc, les images IOL ne demarrent pas, mais le lab tourne avec vIOS-L2 (QEMU) :
# c'est une information, pas une erreur.
if [ -s /opt/unetlab/addons/iol/bin/iourc ]; then
    echo "[x] Licence iourc presente"; pass=$((pass+1))
else
    echo "[-] Licence iourc absente : IOL inutilisable, utiliser vIOS-L2 (non compte)"
fi
check "Au moins une image QEMU"                 sh -c 'ls -d /opt/unetlab/addons/qemu/*/'
check "Au moins un lab cree"                    sh -c 'find /opt/unetlab/labs -name "*.unl" | grep -q .'

echo "== Performance =="
check "VT-x/AMD-V visible dans la VM"           grep -qE '(vmx|svm)' /proc/cpuinfo
check "Module KVM charge"                       test -e /dev/kvm
check "THP desactive"                           grep -q '\[never\]' /sys/kernel/mm/transparent_hugepage/enabled
check "Moins de 85 % du disque utilise"         sh -c '[ "$(df --output=pcent / | tail -1 | tr -dc 0-9)" -lt 85 ]'
check "Pas d'erreur recente dans unl_wrapper"   sh -c '! tail -n 200 /opt/unetlab/data/Logs/unl_wrapper.txt | grep -qi error'

echo "== Securite =="
# Compare le hash du mot de passe root avec "eve" (mot de passe par defaut).
check "Mot de passe root change"                python3 -c '
import crypt,spwd,sys
h=spwd.getspnam("root").sp_pwdp
sys.exit(1 if crypt.crypt("eve",h)==h else 0)'
check "SSH actif"                               systemctl is-active --quiet ssh
check "Login root SSH par mot de passe coupe"   sh -c 'sshd -T | grep -qiE "^permitrootlogin (prohibit-password|without-password|no)"'
check "Script de sauvegarde planifie"           sh -c 'crontab -l | grep -q backup_eve'

echo
echo "$pass OK, $fail a faire."
echo "A verifier a la main : login admin web, mot de passe admin change, ping PC1 <-> PC2."
