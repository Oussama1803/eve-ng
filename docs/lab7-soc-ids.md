# Lab 7 : poste SOC, IDS, journaux et heure

Fichier : `labs/Lab7-SOC-IDS.unl`. Configs : `configs/lab7/`. Image et règles : `scripts/soc/`.

Les Labs 3 à 5 bloquent. Ce lab permet de **voir** ce qui a été bloqué, par qui et quand. Il reprend tout le Lab 5 et ajoute une machine. L'explication du métier est dans le [chapitre 8](formation/08-soc.md).

## L'idée

Le portail de l'école est fermé et le gardien a sa liste. On ajoute maintenant une caméra dans le couloir principal, un registre où chaque gardien note ses refus, et des horloges réglées à la même heure.

## Topologie

```mermaid
graph TD
  R1["R1, routage et ACL"] ---|"Gi0/1, trunk"| SW2
  R1 --- FW["FW"]
  SW2 --- SW1
  SW2 ---|"Gi1/1, VLAN 99"| M["SOC mgmt, 192.168.99.20"]
  SW2 -.->|"Gi1/2, copie de Gi0/1"| S["SOC miroir, sans adresse"]
```

Le trunk vers R1 est le bon endroit : tout ce qui change de VLAN ou part vers Internet y passe.

La carte `miroir` n'a pas d'adresse et ne répond à rien. Elle écoute.

## Ce que contient le poste

Debian 12, 1,5 Go de RAM, sans SSH et sans mot de passe : on y accède par la console EVE.

| Service | Rôle |
|---|---|
| Suricata | compare le trafic aux règles Emerging Threats Open et à cinq règles locales |
| rsyslog | reçoit les journaux en UDP 514, un fichier par équipement |
| chrony | donne l'heure à R1, FW, SW1 et SW2 |
| nftables | n'accepte que syslog, NTP et ping depuis la gestion et FW |
| `soc_rapport` | résume les alertes, les refus et les équipements muets |

Les règles locales traduisent la politique des labs :

| Règle | Politique d'origine |
|---|---|
| GUEST tente de joindre l'interne | Lab 4, GUEST-IN |
| accès à la gestion depuis un autre VLAN | Lab 4, VLAN 99 réservé à ADMIN |
| un serveur ouvre une connexion | Lab 4, SERVERS-IN |
| nombreuses connexions en une minute | comportement anormal |
| serveur DHCP non autorisé | Lab 3, DHCP snooping |

## Ce qui change sur les équipements

```
! SW2
monitor session 1 source interface Gi0/1
monitor session 1 destination interface Gi1/2

! R1, FW, SW1, SW2
logging host 192.168.99.20
logging trap informational
ntp server 192.168.99.20
```

Trois ouvertures étaient nécessaires, et pas une de plus :

- SW2, ARP ACL : l'adresse et la MAC du SOC, sinon DAI bloque ses réponses.
- R1, MGMT-IN : les réponses NTP du SOC vers R1 et FW.
- FW, zone `self` vers LAN : syslog et NTP vers le SOC seulement.

## Résultats du 23/12/2026

Lab effacé, redémarré, puis testé avec `labs/tests/lab7.json`. Les 21 flux du Lab 5 passent toujours tous.

Avec la supervision, la matrice donne **28 conformes sur 28** : services actifs, journaux reçus des quatre équipements, copie du trafic visible, heure.

**L'heure en détail.** R1 et FW se synchronisent en trois à cinq minutes. SW1 et SW2 joignent le serveur et se remettent à l'heure, mais prennent aussitôt du retard : leur horloge virtuelle avance de 17 secondes en 30 secondes réelles. NTP ne peut pas rattraper un tel écart. `soc_rapport` utilise donc l'heure de réception du SOC, pas celle écrite par l'équipement.

Extrait du rapport, après quelques essais anodins (connexions vers des ports fermés, pings interdits) :

```
Alertes Suricata
  2 x 192.168.40.100 -> 192.168.20.12 : GUEST tente de joindre le reseau interne
  1 x 192.168.20.12 -> 198.51.100.66 : un serveur ouvre une connexion
  1 x 192.168.10.100 -> 192.168.99.12 : acces a la gestion depuis un VLAN non autorise
  1 x 192.168.10.100 -> 192.168.99.11 : nombreuses connexions en peu de temps
Refus journalises par les equipements
  1 x R1 USERS-IN : tcp 192.168.10.100 -> 192.168.99.12:22
  1 x R1 SERVERS-IN : tcp 192.168.20.12 -> 198.51.100.66:80
  1 x FW pare-feu : ftp 192.168.10.100 -> 172.16.50.10:21
```

### Lire ce rapport comme un analyste

PC1 (192.168.10.100) apparaît trois fois : SSH vers SW2, une rafale de connexions, FTP vers la DMZ. **Suricata dit qu'il a essayé, R1 et FW disent qu'il a été refusé.** Ensemble, les deux sources racontent un balayage bloqué. Une seule n'aurait pas suffi.

Dans un vrai SOC : prévenir l'utilisateur ou isoler le port, chercher le programme responsable, garder les journaux.

### Un faux positif réel

Suricata signale aussi `TCPv4 invalid checksum` sur les réponses venues d'Internet. Ce sont nos propres tests autorisés, et seuls les flux qui passent par le NAT sont touchés. Je n'ai pas cherché plus loin : la cause est probablement l'émulation. En production, une telle alerte se vérifie avant d'être désactivée.

## Connexion SSH complète

Testée le 24/12/2026 depuis ADMIN, avec un compte `admin` créé à la main sur chaque équipement.

| Équipement | Commande depuis ADMIN | Résultat |
|---|---|---|
| SW1 | `ssh -l admin 192.168.99.11` | connecté, AES-256 en CBC |
| SW2 | `ssh -l admin 192.168.99.12` | connecté |
| R1 | `ssh -l admin 192.168.99.1` | connecté |
| FW | `ssh -l admin 10.255.0.1` | connecté, AES-128 en CBC |

SSH reste désactivé tant que l'équipement n'a pas de clé RSA. Après un effacement, et à chaque redémarrage de R1 et FW :

```
configure terminal
crypto key generate rsa general-keys modulus 2048
username admin privilege 15 secret MOT-DE-PASSE
end
write memory
```

Le mot de passe n'est ni dans Git ni dans les configurations exportées. Le mode CBC vient de la vieille image IOS du poste ADMIN ; en production, on choisit CTR ou GCM.

## Limites

- **IDS seulement.** Suricata alerte, il ne bloque pas. Le mode IPS n'est pas testé.
- **Angle mort** : le trafic d'Internet vers la DMZ ne passe pas par le trunk. Seul FW le journalise.
- Le trafic entre deux postes du même VLAN sur le même switch est invisible aussi.
- La règle « DHCP non autorisé » n'a pas été déclenchée.
- Syslog et NTP ne sont ni chiffrés ni authentifiés.
- Ce n'est pas un SIEM : pas de recherche, pas de corrélation automatique.

## Construire l'image

L'image n'est pas dans Git (environ 1 Go). Sur EVE-NG, en root, après avoir copié `scripts/soc` et téléchargé [l'image Debian officielle](https://cloud.debian.org/images/cloud/bookworm/latest/) `debian-12-genericcloud-amd64.qcow2` (vérifier `SHA512SUMS`) :

```
./construire_image.sh debian-12-genericcloud-amd64.qcow2
```

Compter environ trois minutes. Suricata vient des dépôts *backports* de Debian.

## Utiliser le poste

Ouvrir la console de SOC dans EVE, puis :

```
soc_rapport 30                              # les 30 dernières minutes
tail -f /var/log/suricata/fast.log          # alertes en direct
tail -f /var/log/equipements/192.168.99.1.log
tcpdump -nn -i miroir icmp                  # le trafic copié
```

**Exercice** : laisse la console ouverte sur `fast.log`, et depuis GUEST tape `ping 192.168.20.12`. L'alerte arrive en quelques secondes.

## Dépannage

| Symptôme | Vérifier |
|---|---|
| Aucune alerte | `show monitor session 1` sur SW2, puis `tcpdump -i miroir` |
| Un équipement muet | `show logging`, ping depuis l'équipement, `nft list ruleset` sur SOC |
| Heure fausse | `show ntp associations` : une étoile `*` marque la source retenue |
| SOC injoignable | l'ARP ACL `MGMT` de SW2, et la MAC 5000.0099.0020 |

## Équivalent Huawei

Syntaxe non exécutée.

```
observe-port 1 interface GigabitEthernet0/0/12
interface GigabitEthernet0/0/1
 port-mirroring to observe-port 1 both
#
info-center enable
info-center loghost 192.168.99.20
ntp-service unicast-server 192.168.99.20
```
