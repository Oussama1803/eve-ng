# Lab EVE-NG 1 : installation et configuration

Ce lab porte sur l'infrastructure réseau. On y installe EVE-NG, la plateforme qui servira aux labs de sécurité réseau de la formation. Ce guide suit le PDF dans l'ordre, corrige ses erreurs et indique à chaque étape le script ou le fichier du dépôt à utiliser.

Repères : [PC] = sur ton PC Windows, [EVE] = sur EVE-NG (console VMware ou SSH), [Web] = dans l'interface web.

## 0. Vérifier le PC [PC]

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\host\check_host.ps1
```

Le point qui bloque le plus souvent : si Hyper-V, la VBS ou l'intégrité de la mémoire sont actifs sous Windows, VMware démarre quand même la VM, mais EVE-NG ne voit pas VT-x et les nœuds QEMU ne démarrent pas. Le script te le signale.

Attention à un faux négatif : tant que l'hyperviseur Windows tourne, Windows annonce VT-x « désactivé » même s'il est actif dans le BIOS. Le script affiche alors « [??] » au lieu de [KO]. Ne va dans le BIOS que si VT-x reste à False une fois l'hyperviseur coupé.

Sur Windows 11 Famille, Hyper-V n'existe pas, mais WSL2 (et Docker Desktop) lancent le même hyperviseur. Plutôt que de désinstaller des fonctionnalités Windows, on empêche juste l'hyperviseur de démarrer :

1. Sécurité Windows > Sécurité de l'appareil > Isolation du noyau > Intégrité de la mémoire : désactivée.
2. Dans un terminal administrateur : `bcdedit /set hypervisorlaunchtype off`, puis redémarrer.

Pour retrouver WSL2 et Docker : `bcdedit /set hypervisorlaunchtype auto` et redémarrer. Les nœuds QEMU d'EVE-NG ne tournent plus tant que l'hyperviseur est actif.

Le disque de la VM est dynamique : 60 Go libres suffisent pour ce lab, même si la VM annonce 100 Go.

## 1. Téléchargements [PC]

- EVE-NG Community (ISO) et le Windows Client Side Pack : https://www.eve-ng.net/index.php/download/
- VMware : le PDF demande VMware Player 17.5.2 depuis techspot. Player n'existe plus. Depuis fin 2024, VMware Workstation Pro est gratuit pour un usage personnel. Télécharge-le sur le site de Broadcom/VMware plutôt que sur un site miroir.
- WinSCP : https://winscp.net/eng/download.php

## 2. Créer la VM [PC]

Dans VMware : « Create a New Virtual Machine », choisir « I will install the operating system later », OS invité Linux / Ubuntu 64-bit. Si tu donnes l'ISO directement, VMware reconnaît Ubuntu et lance « Easy Install », qui remplace l'installateur d'EVE-NG. On attache l'ISO ensuite, dans « Customize Hardware » > CD/DVD.

| Paramètre | Valeur |
|---|---|
| Nom | EVE-NG-Lab |
| CPU | au moins 4 vCPU, sans dépasser le nombre de cœurs physiques |
| RAM | 8 Go minimum, plus si ton PC en a 16 ou davantage |
| Disque | 100 Go, un seul fichier |
| Réseau | NAT pour commencer (Bridge si tu veux joindre EVE depuis d'autres machines) |

Avant de démarrer la VM : Edit virtual machine settings > Processors > cocher « Virtualize Intel VT-x/EPT or AMD-V/RVI ». C'est la seule case indispensable.

Sur un PC à 16 Go et 8 cœurs (dont des cœurs « efficaces » sur les Intel 12e génération et plus) : 4 vCPU et 8 Go. Tout donner à la VM fait ramer Windows et la VM avec. Une fois EVE-NG installé, décoche « Connect at power on » sur le CD/DVD pour ne pas redémarrer sur l'installateur.

Les réglages CPU et RAM sont grisés tant que la VM est « suspendue » : reprends-la, éteins-la proprement (`poweroff` dans la console), puis modifie-les.

## 3. Installation et premier démarrage [EVE]

Démarre sur l'ISO et laisse l'installation se faire. Au reboot, connecte-toi avec `root` / `eve`. Un assistant se lance alors : nouveau mot de passe root, nom d'hôte, domaine, DHCP ou IP fixe (garde DHCP en NAT), NTP, proxy (aucun). À la fin, la console affiche l'IP d'EVE-NG. Note-la.

## 4. Accès web et sécurisation [Web] [EVE]

1. Ouvre `http://IP-EVE` dans le navigateur et connecte-toi avec `admin` / `eve`. Le compte web est `admin`, pas `root` : `root` ne sert qu'à la console et à SSH. Le navigateur doit faire au moins 992 px de large.
2. [Web] Change le mot de passe admin dans Management > User management.
3. [EVE] Si tu n'as pas changé le mot de passe root dans l'assistant : `passwd root`.
4. [EVE] Si SSH ne répond pas (port 22 fermé) : `systemctl enable --now ssh` dans la console.

### Accès SSH par clé [PC]

Une clé évite de taper le mot de passe root et de l'écrire en clair dans des fichiers. Sur le PC :

```powershell
ssh-keygen -t ed25519 -f $env:USERPROFILE\.ssh\eve-ng-lab -C eve-ng-lab
type $env:USERPROFILE\.ssh\eve-ng-lab.pub | ssh root@IP-EVE "mkdir -p ~/.ssh && chmod 700 ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys"
```

La deuxième commande demande le mot de passe root une seule fois. Ajoute ensuite un raccourci dans `%USERPROFILE%\.ssh\config` :

```
Host eve
    HostName IP-EVE
    User root
    IdentityFile ~/.ssh/eve-ng-lab
    IdentitiesOnly yes
```

`ssh eve` suffit alors pour se connecter. Pour WinSCP : Avancé > SSH > Authentification > Fichier de clé privée > `eve-ng-lab` (WinSCP propose de le convertir en `.ppk`).

### Capture Wireshark sans mot de passe [PC]

Le `wireshark_wrapper.bat` du Client Side Pack se connecte avec `plink` et le mot de passe root écrit en clair (`SET PASSWORD=`). Il faut le modifier à chaque changement de mot de passe, et il est lisible par tous. On le remplace par une version qui passe par la clé : la ligne finale devient

```
"%SystemRoot%\System32\OpenSSH\ssh.exe" -i "%USERPROFILE%\.ssh\eve-ng-lab" -o BatchMode=yes root@%HOST% "tcpdump -U -i %INT% -s 0 -w -%FILTER%" | "C:\Program Files\Wireshark\Wireshark.exe" -k -i -
```

Le fichier est dans `C:\Program Files\EVE-NG\`, il faut donc les droits administrateur pour le modifier.

### Scripts du dépôt [PC] [EVE]

Sous Windows, Git convertit les fins de ligne en CRLF et bash refuse alors les scripts (`$'\r': command not found`). Le fichier `.gitattributes` du dépôt force LF sur les `.sh` : vérifie-le si tu as cloné avant qu'il existe.

```powershell
scp -r scripts/eve eve:/root/
ssh eve "chmod +x /root/eve/*.sh && /root/eve/post_install.sh"
```

Après la mise à jour, EVE-NG demande souvent un redémarrage (`/var/run/reboot-required`) : `ssh eve reboot`.

Le script fait la mise à jour, active SSH et applique les réglages noyau. Il corrige deux points du PDF :

- `kernel.shmmax = 134217728` n'est pas appliqué. Cette valeur (128 Mo) est plus petite que celle d'Ubuntu par défaut, donc elle réduirait la limite au lieu de l'augmenter.
- La désactivation de THP est rendue persistante. Avec un simple `echo` dans `/sys`, le réglage est perdu au reboot.

Une fois la clé en place, on peut interdire à root de se connecter en SSH par mot de passe :

```bash
printf 'PermitRootLogin prohibit-password\n' > /etc/ssh/sshd_config.d/10-eve-lab.conf
sshd -t && systemctl reload ssh
```

Le fichier `sshd_config` d'EVE-NG contient `PermitRootLogin yes`, mais l'`Include` de `sshd_config.d` est lu avant, et sshd garde la première valeur. La console VMware accepte toujours le mot de passe.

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

Pour vérifier qu'une image Linux démarre, `labs/Test-Kali.unl` contient un seul nœud Kali (2 vCPU, 4 Go, console VNC) relié à un réseau isolé. Sur la VM de référence, Kali arrive à l'écran de connexion graphique en moins de 2 min 30, et le message « Connection failed » est normal : il n'y a pas de DHCP sur ce réseau. Deux pièges vus en écrivant ce lab à la main :

- Un nœud `linux` écrit à la main dans un `.unl` doit avoir un attribut `firstmac` (par exemple `firstmac="00:50:00:00:01:00"`). Sans lui, EVE-NG calcule une MAC à partir de l'id du lab, qui est un UUID, et l'API répond « A non-numeric value encountered » : le lab ne s'ouvre pas. L'interface web met cet attribut toute seule quand elle crée le nœud.
- EVE-NG ne démarre que les nœuds du lab ouvert dans ta session. Pour passer d'un lab à un autre, il faut arrêter les nœuds du premier (Stop all nodes) puis Close lab.

Pour voir l'écran d'un nœud VNC sans client VNC, `scripts/eve/vnc_shot.py` en fait une capture PNG depuis EVE-NG : `python3 /root/eve/vnc_shot.py 32769 /tmp/kali.png`.

## 6. Première topologie [Web]

Deux topologies sont fournies, selon le switch :

| Fichier | Switch | Config du switch | Ports |
|---|---|---|---|
| `labs/Lab1-PC-Switch-PC-viosl2.unl` | vIOS-L2 (QEMU, sans licence) | `configs/Switch1-viosl2.txt` | Gi0/0, Gi0/1 |
| `labs/Test-Basic-Network.unl` | IOL L2 (demande `iourc`) | `configs/Switch1.txt` | e0/0, e0/1 |

Sans `iourc`, prends la version vIOS-L2. C'est celle qui a été validée sur la VM.

Trois façons de faire :

- **À la main, comme dans le PDF.** New Lab, ajoute un switch avec Add Node > **Cisco vIOS L2**, ou > **Cisco IOL** si tu as l'`iourc` (et non IOSvL2 : l'image IOL est une IOL). Ajoute 2 nœuds VPCS et relie PC1 au premier port, PC2 au second.
- **Par SSH**, le plus simple : `scp labs/Lab1-PC-Switch-PC-viosl2.unl eve:/opt/unetlab/labs/` puis `ssh eve /opt/unetlab/wrappers/unl_wrapper -a fixpermissions`. Le lab apparaît dans le gestionnaire de fichiers.
- **Par import web.** Gestionnaire de fichiers > Import, avec le `.unl` zippé. Si le nom de ton image diffère, modifie le nœud après l'import.

Ne réutilise pas un nom de lab existant : un `.unl` du même nom écrase l'ancien.

Démarre tous les nœuds (More actions > Start all nodes). vIOS-L2 met 2 à 3 minutes à démarrer. Puis :

- Switch1 : `enable`, `configure terminal`, colle la config du switch, puis `write memory`.
- PC1 et PC2 : colle `configs/PC1.vpc` et `configs/PC2.vpc`. Si `save` arrive pendant « Checking for duplicate address », retape-le.

Les consoles s'ouvrent selon le mode choisi à la connexion web : « Native console » ouvre un lien `telnet://` dans PuTTY (Client Side Pack), « Html5 console » ouvre la console dans le navigateur. Pour automatiser, `scripts/eve/console_send.py` envoie un fichier de commandes à la console telnet d'un nœud depuis EVE-NG. Les ports (32769, 32770…) se voient en survolant le nœud :

```bash
python3 /root/eve/console_send.py 32770 /root/eve/PC1.vpc
```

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

Ce qu'il faut comprendre : après les pings, la table MAC du switch contient les MAC de PC1 sur le premier port (Gi0/0 ou e0/0) et de PC2 sur le second. C'est l'apprentissage de niveau 2. Le ping PC1 → PC2 passe sans routeur, parce que les deux PC sont dans le même réseau /24 et le même VLAN. Le premier ping vers le switch peut se perdre : c'est le temps de la résolution ARP.

Résultats obtenus sur la VM de référence : 4/5 puis 5/5 vers 192.168.1.1, 5/5 vers PC2 (environ 5 ms), MAC `0050.7966.6802` sur Gi0/0 et `0050.7966.6803` sur Gi0/1.

Pour aller plus loin : clic droit sur PC1 > Capture > son interface. Wireshark s'ouvre (grâce au Client Side Pack) et tu vois l'ARP, puis l'ICMP. Filtre avec `arp || icmp` : un ping de 3 paquets donne 2 ARP (requête en broadcast, réponse directe) et 6 ICMP. Tout le reste vient du switch, qui parle même quand les PC se taisent : STP toutes les 2 secondes, CDP toutes les 60 secondes. Le CDP annonce en clair le nom, le port et la version d'IOS du switch : à retenir pour les labs de sécurité (`no cdp run` ou `no cdp enable` sur les ports utilisateurs).

## 8. Ressources, sauvegarde, maintenance [EVE]

Calcul rapide : n nœuds IOL × 512 Mo à 1 Go, CSR1000v/ASAv 3 à 4 Go chacun, Kali 4 à 8 Go. Additionne et compare à la RAM de la VM avant de lancer un lab.

```bash
/root/eve/backup_eve.sh
(crontab -l 2>/dev/null; echo "0 2 * * * /root/eve/backup_eve.sh >> /var/log/backup_eve.log 2>&1") | crontab -
```

Corrections par rapport au PDF :

- Sauvegarde : les bases MySQL `eve_ng_db` (utilisateurs, dossiers) et `guacdb` (console HTML5) sont ajoutées. Sur EVE-NG, MySQL refuse `root` sans mot de passe : le script passe par le compte de maintenance d'Ubuntu (`/etc/mysql/debian.cnf`), sans mot de passe écrit dans le script. Les fichiers sont lisibles par root seulement, car le dump contient les hash des mots de passe web. Les images ne sont sauvegardées que sur demande (`--images`), et seules les 7 dernières sauvegardes sont gardées.
- Limites : le cron ne tourne que si la VM est allumée à 2 h, et les sauvegardes restent dans la VM. Récupère-les régulièrement sur le PC : `scp -r eve:/backup/eve-ng .`
- `labs.tar.gz` contient les topologies, pas les configs tapées dans les nœuds (elles vivent dans `/opt/unetlab/tmp`). Pour les ranger dans le `.unl`, utilise More actions > Export all CFGs dans l'interface web, nœuds démarrés. Les configs sont stockées dans le `.unl` en base64. Coche ensuite « Startup-configs » (ou mets `config="1"` sur les nœuds) pour qu'un lab importé ailleurs démarre déjà configuré. C'est le cas du `.unl` vIOS-L2 du dépôt.
- Export et mots de passe : pour lire la config d'un vIOS-L2, EVE-NG se connecte à sa console avec `cisco` / `cisco` en utilisateur local. Avec la config du PDF (`password cisco` sur la ligne, sans utilisateur), l'export échoue avec « Failed to export config (16) ». Les configs du dépôt utilisent donc `username cisco secret cisco` et `login local`, ce qui est aussi plus propre : le mot de passe est haché.
- Export et délai : EVE-NG ne laisse que 15 secondes à l'export d'un vIOS-L2, et il en faut environ 8 quand tout va bien. Si l'export échoue juste après une connexion à la console, ferme la session (`exit`) et relance : il est passé au troisième essai sur la VM de référence.
- Maintenance : le PDF fait `rm -rf /opt/unetlab/tmp/*`. Ce dossier contient l'état de tous les nœuds (configs sauvegardées, disques de travail). Le vider revient à effacer tous tes labs. `maintenance.sh` ne le fait qu'avec `--wipe-tmp`, quand aucun nœud ne tourne, et après confirmation.
- Maintenance encore : le PDF redémarre `apache2` à chaque passage. Or les nœuds lancés depuis l'interface web sont des processus fils d'Apache : `systemctl restart apache2` les tue tous d'un coup, sans arrêt propre. Constaté sur la VM de référence : 11 processus de nœuds avant, 0 après. `maintenance.sh` ne redémarre donc les services qu'avec `--restart-services`, et refuse si un nœud tourne. Ce qui a été sauvegardé (`write memory`, `save` sur VPCS) survit, le reste est perdu.

## 9. Validation

```bash
/root/eve/verify.sh
```

Le script coche automatiquement la plupart des points de la checklist du PDF. Il reste trois points à vérifier à la main : le login admin web, le changement du mot de passe admin et les pings. Sans `iourc`, la ligne de licence s'affiche « [-] » et n'est pas comptée comme une erreur. Sur la VM de référence : 15 OK, 0 à faire.

## Petites erreurs du PDF, pour mémoire

- `egrep` est obsolète, utilise `grep -E`.
- « Redémarrer PVE-NG » : il faut lire EVE-NG.
- `systemctl restart eve-ng` : ce service n'existe pas sur toutes les versions. Ce sont `apache2` et `mysql` qui comptent.
