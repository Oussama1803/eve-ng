#!/bin/bash
# Prepare l'image du poste SOC (Lab 7), a lancer en root sur EVE-NG.
#   ./construire_image.sh debian-12-genericcloud-amd64.qcow2 [mandataire]
# Image : https://cloud.debian.org/images/cloud/bookworm/latest/ (verifier SHA512SUMS)
# mandataire, si la VM n'a pas Internet : socks5h://169.254.2.2:1080
# (169.254.2.2 designe la VM EVE vue depuis virt-customize)
set -euo pipefail
BASE=$1; PROXY=${2:-}
ICI=$(dirname "$(readlink -f "$0")")/fichiers
DEST=/opt/unetlab/addons/qemu/linux-debian12-soc
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
REGLES=https://rules.emergingthreats.net/open/suricata-7.0.3/emerging.rules.tar.gz
curl -fsSL ${PROXY:+--proxy "${PROXY/169.254.2.2/127.0.0.1}"} -o "$TMP/et.tar.gz" "$REGLES"
cp "$BASE" "$TMP/virtioa.qcow2"
cat > "$TMP/10-mgmt.link" <<L
[Match]
MACAddress=50:00:00:99:00:20
[Link]
Name=mgmt
L
cat > "$TMP/10-miroir.link" <<L
[Match]
MACAddress=50:00:00:99:00:21
[Link]
Name=miroir
L
cat > "$TMP/10-mgmt.network" <<L
[Match]
Name=mgmt
[Network]
Address=192.168.99.20/24
Gateway=192.168.99.1
LinkLocalAddressing=no
L
cat > "$TMP/10-miroir.network" <<L
[Match]
Name=miroir
[Link]
Promiscuous=yes
ARP=no
[Network]
LinkLocalAddressing=no
L
cat > "$TMP/autologin.conf" <<L
[Service]
ExecStart=
ExecStart=-/sbin/agetty --autologin root --keep-baud 115200,9600 ttyS0 vt100
L
cat > "$TMP/suricata.conf" <<L
[Unit]
After=systemd-networkd.service
[Service]
Restart=on-failure
RestartSec=5
L
[ -n "$PROXY" ] && echo "Acquire::http::Proxy \"$PROXY\";" > "$TMP/99proxy" || : > "$TMP/99proxy"
virt-customize -a "$TMP/virtioa.qcow2" --hostname soc \
  --upload "$TMP/99proxy:/etc/apt/apt.conf.d/99proxy" \
  --run-command 'export DEBIAN_FRONTEND=noninteractive; apt-get update -q && apt-get install -yq --no-install-recommends rsyslog chrony nftables tcpdump ethtool jq python3 suricata-update && apt-get install -yq --no-install-recommends -t bookworm-backports suricata && apt-get clean' \
  --delete /etc/apt/apt.conf.d/99proxy \
  --upload "$TMP/et.tar.gz:/root/et.tar.gz" \
  --upload "$ICI/local.rules:/etc/suricata/local.rules" \
  --upload "$ICI/10-lab.conf:/etc/rsyslog.d/10-lab.conf" \
  --upload "$ICI/chrony.conf:/etc/chrony/chrony.conf" \
  --upload "$ICI/nftables.conf:/etc/nftables.conf" \
  --upload "$ICI/soc_rapport.py:/usr/local/bin/soc_rapport" \
  --upload "$TMP/10-mgmt.link:/etc/systemd/network/10-mgmt.link" \
  --upload "$TMP/10-miroir.link:/etc/systemd/network/10-miroir.link" \
  --upload "$TMP/10-mgmt.network:/etc/systemd/network/10-mgmt.network" \
  --upload "$TMP/10-miroir.network:/etc/systemd/network/10-miroir.network" \
  --mkdir /etc/systemd/system/serial-getty@ttyS0.service.d \
  --upload "$TMP/autologin.conf:/etc/systemd/system/serial-getty@ttyS0.service.d/autologin.conf" \
  --mkdir /etc/systemd/system/suricata.service.d \
  --upload "$TMP/suricata.conf:/etc/systemd/system/suricata.service.d/lab.conf" \
  --mkdir /var/log/equipements \
  --run-command 'chmod 755 /usr/local/bin/soc_rapport; touch /etc/cloud/cloud-init.disabled; rm -f /etc/netplan/*' \
  --run-command 'suricata-update --no-test --no-reload --url file:///root/et.tar.gz --local /etc/suricata/local.rules' \
  --run-command 'sed -i -e "s|HOME_NET: \"\[192.*|HOME_NET: \"[192.168.0.0/16,10.255.0.0/30,172.16.50.0/24]\"|" -e "s|^default-rule-path:.*|default-rule-path: /var/lib/suricata/rules|" -e "s|^  - interface: eth0|  - interface: miroir|" /etc/suricata/suricata.yaml; sed -i "s|eth0|miroir|" /etc/default/suricata; ip link add miroir type dummy 2>/dev/null; suricata -T -c /etc/suricata/suricata.yaml' \
  --run-command 'systemctl enable suricata rsyslog chrony nftables systemd-networkd; systemctl disable ssh apt-daily.timer apt-daily-upgrade.timer unattended-upgrades 2>/dev/null; systemctl mask ssh; true'
mkdir -p "$DEST"; mv "$TMP/virtioa.qcow2" "$DEST/virtioa.qcow2"
/opt/unetlab/wrappers/unl_wrapper -a fixpermissions
echo "Image prete : $DEST"
