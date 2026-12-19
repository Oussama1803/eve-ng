# Lab EVE-NG 1 : installation et configuration

Ce lab porte sur l'infrastructure réseau. On y installe EVE-NG, la plateforme qui servira aux labs de sécurité réseau de la formation. Ce guide suit le PDF dans l'ordre, corrige ses erreurs et indique à chaque étape le script ou le fichier du dépôt à utiliser.

Repères : [PC] = sur ton PC Windows, [EVE] = sur EVE-NG (console VMware ou SSH), [Web] = dans l'interface web.

## 0. Vérifier le PC [PC]

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\host\check_host.ps1
```

Le point qui bloque le plus souvent : si Hyper-V, la VBS ou l'intégrité de la mémoire sont actifs sous Windows, VMware démarre quand même la VM, mais EVE-NG ne voit pas VT-x et les nœuds QEMU ne démarrent pas. Le script te le signale.

## 1. Téléchargements [PC]

- EVE-NG Community (ISO) et le Windows Client Side Pack : https://www.eve-ng.net/index.php/download/
- VMware : le PDF demande VMware Player 17.5.2 depuis techspot. Player n'existe plus. Depuis fin 2024, VMware Workstation Pro est gratuit pour un usage personnel. Télécharge-le sur le site de Broadcom/VMware plutôt que sur un site miroir.
- WinSCP : https://winscp.net/eng/download.php

## 2. Créer la VM [PC]

Dans VMware : « Create a New Virtual Machine », choisir l'ISO EVE-NG, OS invité Linux / Ubuntu 64-bit.

| Paramètre | Valeur |
|---|---|
| Nom | EVE-NG-Lab |
| CPU | au moins 4 vCPU, sans dépasser le nombre de cœurs physiques |
| RAM | 8 Go minimum, plus si ton PC en a 16 ou davantage |
| Disque | 100 Go, un seul fichier |
| Réseau | NAT pour commencer (Bridge si tu veux joindre EVE depuis d'autres machines) |

Avant de démarrer la VM : Edit virtual machine settings > Processors > cocher « Virtualize Intel VT-x/EPT or AMD-V/RVI ». C'est la seule case indispensable.

## 3. Installation et premier démarrage [EVE]

Démarre sur l'ISO et laisse l'installation se faire. Au reboot, connecte-toi avec `root` / `eve`. Un assistant se lance alors : nouveau mot de passe root, nom d'hôte, domaine, DHCP ou IP fixe (garde DHCP en NAT), NTP, proxy (aucun). À la fin, la console affiche l'IP d'EVE-NG. Note-la.

## 4. Accès web et sécurisation [Web] [EVE]

1. Ouvre `http://IP-EVE` dans le navigateur et connecte-toi avec `admin` / `eve`.
2. [Web] Change le mot de passe admin dans Management > User management.
3. [EVE] Si tu n'as pas changé le mot de passe root dans l'assistant : `passwd root`.
4. [PC] Si le mot de passe root a changé, mets-le aussi dans `C:\Program Files\EVE-NG\wireshark_wrapper.bat`, sur la ligne `SET PASSWORD=`. Sans ça, la capture Wireshark depuis l'interface web ne marche plus.

Ensuite, copie le dossier `scripts/eve/` sur EVE-NG avec WinSCP (par exemple dans `/root/`) et lance :

```bash
chmod +x /root/eve/*.sh && /root/eve/post_install.sh
```

Le script fait la mise à jour, active SSH et applique les réglages noyau. Il corrige deux points du PDF :

- `kernel.shmmax = 134217728` n'est pas appliqué. Cette valeur (128 Mo) est plus petite que celle d'Ubuntu par défaut, donc elle réduirait la limite au lieu de l'augmenter.
- La désactivation de THP est rendue persistante. Avec un simple `echo` dans `/sys`, le réglage est perdu au reboot.

## 5. Images [PC] [EVE]

Utilise uniquement des images obtenues légalement (CML, contrat Cisco, licence éducative).

Le PDF mélange plusieurs familles d'images. Voici ce que chaque fichier est vraiment et où il va :

| Fichier | Famille | Rôle | Dossier EVE-NG |
|---|---|---|---|
| `c3725-adventerprisek9-mz.124-15.T14.bin` | Dynamips (le PDF l'appelle IOSv, c'est faux) | routeur | `/opt/unetlab/addons/dynamips/` |
| `i86bi_linux_l2-adventerprisek9-ms...bin` | IOL L2 (le PDF le met dans « Routeurs » sous le nom IOSvL2) | switch | `/opt/unetlab/addons/iol/bin/` |
| `i86bi_linux-adventerprisek9-ms...bin` (sans `_l2`) | IOL L3 | routeur | `/opt/unetlab/addons/iol/bin/` |
| `vios-adventerprisek9-m...qcow2` | vIOS (QEMU) | routeur | `/opt/unetlab/addons/qemu/vios-<version>/virtioa.qcow2` |
| `vios_l2-adventerprisek9-m...qcow2` | vIOS-L2 (QEMU) | switch | `/opt/unetlab/addons/qemu/viosl2-<version>/virtioa.qcow2` |
| `csr1000v-universalk9...qcow2` | CSR1000v (QEMU) | routeur | `/opt/unetlab/addons/qemu/csr1000vng-<version>/virtioa.qcow2` |

Le PDF oublie une chose importante : les images IOL ne démarrent qu'avec un fichier de licence `iourc` dans `/opt/unetlab/addons/iol/bin/`. Il doit venir de la même source que l'image. Sans lui, prends vIOS-L2 pour le switch : c'est une image QEMU, elle ne demande pas de licence, mais elle consomme plus de RAM.

Copie l'image dans `/tmp` avec WinSCP, puis :

```bash
/root/eve/install_image.sh iol /tmp/i86bi_linux_l2-adventerprisek9-ms.high_iron_20180619.bin
```

```bash
/root/eve/install_image.sh qemu /tmp/linux-kali-large-2019.3.tgz
```

Le script range l'image dans le bon dossier, décompresse les `.tgz` et lance `fixpermissions`.

Identifiants des images Linux du pack : voir le tableau du PDF (Kali 2019.3 : `root` / `toor`).

## 6. Première topologie [Web]

Deux façons de faire :

- **À la main, comme dans le PDF.** New Lab, nom `Test-Basic-Network`. Ajoute un switch avec Add Node > **Cisco IOL** (et non IOSvL2 : l'image envoyée est une IOL) ou > Cisco vIOS L2 si tu n'as pas d'iourc. Ajoute ensuite 2 nœuds VPCS et relie PC1 à e0/0 et PC2 à e0/1.
- **Par import.** Dans le gestionnaire de fichiers, clique sur Import et choisis `labs/Test-Basic-Network.unl`, après l'avoir zippé. Le fichier attend l'image IOL `i86bi_linux_l2-adventerprisek9-ms.high_iron_20180619.bin`. Si le nom de ton image est différent, modifie le nœud après l'import.

Démarre tous les nœuds, puis :

- Switch1 : colle `configs/Switch1.txt`.
- PC1 et PC2 : colle `configs/PC1.vpc` et `configs/PC2.vpc`.

Le PDF dit que les PC « doivent recevoir des IP via DHCP ». C'est faux : aucun serveur DHCP n'existe dans cette topologie, les IP sont fixées à la main avec `ip`. Par ailleurs, le PDF ne règle pas les ports du switch : la config du dépôt les met en mode access avec portfast.

## 7. Tests

Sur PC1 :

```
show ip
ping 192.168.1.1
ping 192.168.1.20
```

Sur Switch1 :

```
show ip interface brief
show mac address-table
show interfaces status
```

Ce qu'il faut comprendre : après les pings, la table MAC du switch contient les MAC de PC1 sur e0/0 et de PC2 sur e0/1. C'est l'apprentissage de niveau 2. Le ping PC1 → PC2 passe sans routeur, parce que les deux PC sont dans le même réseau /24 et le même VLAN.

Pour aller plus loin : clic droit sur le lien PC1–Switch1 > Capture. Wireshark s'ouvre (grâce au Client Side Pack) et tu vois l'ARP, puis l'ICMP.

## 8. Ressources, sauvegarde, maintenance [EVE]

Calcul rapide : n nœuds IOL × 512 Mo à 1 Go, CSR1000v/ASAv 3 à 4 Go chacun, Kali 4 à 8 Go. Additionne et compare à la RAM de la VM avant de lancer un lab.

```bash
cp /root/eve/backup_eve.sh /root/ && /root/backup_eve.sh
```

Corrections par rapport au PDF :

- Sauvegarde : le dump de la base MySQL est ajouté (utilisateurs, dossiers). Les images ne sont sauvegardées que sur demande (`--images`), et seules les 7 dernières sauvegardes sont gardées. La commande `crontab` est en tête du script.
- Maintenance : le PDF fait `rm -rf /opt/unetlab/tmp/*`. Ce dossier contient l'état de tous les nœuds (configs sauvegardées, disques de travail). Le vider revient à effacer tous tes labs. `maintenance.sh` ne le fait qu'avec `--wipe-tmp`, quand aucun nœud ne tourne, et après confirmation.

## 9. Validation

```bash
/root/eve/verify.sh
```

Le script coche automatiquement la plupart des points de la checklist du PDF. Il reste trois points à vérifier à la main : le login admin web, le changement du mot de passe admin et les pings.

## Petites erreurs du PDF, pour mémoire

- `egrep` est obsolète, utilise `grep -E`.
- « Redémarrer PVE-NG » : il faut lire EVE-NG.
- `systemctl restart eve-ng` : ce service n'existe pas sur toutes les versions. Ce sont `apache2` et `mysql` qui comptent.
