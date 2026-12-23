# Architecture

Le projet construit, lab après lab, un réseau d'entreprise découpé en quatre zones. Depuis le Lab 5, les quatre zones existent.

| Zone | Contenu | État |
|---|---|---|
| Interne | SW1, SW2, R1, VLAN 10 USERS et 20 SERVERS | réalisé (Lab 2), durci au niveau 2 (Lab 3) |
| Interne | VLAN 30 VOICE et 40 GUEST | réalisé (Lab 4) |
| Gestion | VLAN 99, poste d'administration, SSH | réalisé (Lab 4) |
| Gestion | poste SOC, copie du trunk de R1 | réalisé (Lab 7) |
| DMZ | serveur web public | réalisé (Lab 5) |
| Externe | Internet simulé, client externe | réalisé (Lab 5) |

## Topologie réalisée (Labs 2 et 3)

```mermaid
graph TD
  R1["R1, c3725<br/>.10.1 et .20.1"]
  SW2["SW2, vIOS-L2"]
  SW1["SW1, vIOS-L2"]
  R1 ---|"trunk 802.1Q"| SW2
  SW2 ---|"trunk 802.1Q"| SW1
  SW1 --- PC1["PC1, VLAN 10"]
  SW1 --- PC2["PC2, VLAN 20"]
  SW2 --- PC3["PC3, VLAN 10"]
  SW2 --- PC4["PC4, VLAN 20"]
```

## Topologie complète (Lab 5)

```mermaid
graph TD
  subgraph EXT["Zone externe, simulée"]
    KALI["EXT, client externe"]
    ISP["ISP, c3725"]
  end
  FW["FW, c3725, pare-feu par zones"]
  subgraph DMZ["DMZ"]
    WEB["Serveur web"]
  end
  subgraph INT["Zone interne"]
    R1["R1, routage et ACL"]
    SW2["SW2"]
    SW1["SW1"]
    V10["VLAN 10 USERS"]
    V20["VLAN 20 SERVERS"]
    V30["VLAN 30 VOICE"]
    V40["VLAN 40 GUEST"]
  end
  subgraph MGT["Zone de gestion"]
    ADM["VLAN 99, poste d'administration"]
  end
  KALI --- ISP
  ISP ---|WAN| FW
  FW ---|DMZ| WEB
  FW ---|"LAN, transit /30"| R1
  R1 --- SW2
  SW2 --- SW1
  SW1 --- V10
  SW1 --- V20
  SW1 --- V30
  SW1 --- V40
  SW2 --- ADM
```

Les VLAN 10 et 20 existent sur les deux switches. Le schéma ne les montre qu'une fois.

## Frontières de sécurité

| Frontière | Appliquée par | Type de contrôle |
|---|---|---|
| Externe vers DMZ et interne | règles du pare-feu FW | avec état, refus par défaut, NAT |
| DMZ vers interne | règles du pare-feu FW | avec état, refus par défaut |
| Entre les VLAN internes | ACL sur les sous-interfaces de R1 | filtrage de paquets, sans état |
| Accès aux équipements | VLAN 99, ACL sur les lignes vty, SSH | adresse source et compte local |
| Entre machines d'un même VLAN | port-security, DHCP snooping, DAI sur les switches | niveau 2 |

Un VLAN seul ne suffit pas à protéger : dès que R1 route entre deux VLAN, tout passe tant qu'aucune ACL ne filtre. C'était le cas à la fin du Lab 3. Depuis le Lab 4, une ACL filtre l'entrée de chaque VLAN sur R1.

## Flux attendus

| # | Source | Destination | Service | Chemin | Point de contrôle | Décision |
|---|---|---|---|---|---|---|
| 1 | Client externe | Serveur web DMZ | TCP 80, 443 | ISP, FW | FW, WAN | autorisé |
| 2 | Client externe | VLAN 10, 20, 99 | tous | ISP, FW | FW, WAN | bloqué |
| 3 | VLAN 10 | VLAN 20 | TCP 80, 443 | SW, R1, SW | R1, ACL | autorisé |
| 4 | VLAN 40 | VLAN 10, 20, 30, 99 | tous | SW, R1 | R1, ACL | bloqué |
| 5 | Poste d'admin, VLAN 99 | Switches, R1, FW | TCP 22 | SW, R1 | ACL vty | autorisé |
| 6 | VLAN 10 | Interfaces de gestion | SSH, HTTP | SW, R1 | R1, ACL et vty | bloqué |
| 7 | Serveur web DMZ | Réseaux internes | tous | FW | FW, DMZ | bloqué |
| 8 | VLAN 10 | Internet simulé | TCP 80, 443 | R1, FW, ISP | FW, LAN | autorisé, avec NAT |
| 9 | Site distant (Lab 6) | VLAN 20 | IPsec | tunnel | EDGE, ACL du tunnel | autorisé en TCP 80, 443 et ping |

Les flux 1 à 8 sont en place au Lab 5, le flux 9 au Lab 6. Chaque lab montre des tests autorisés et des tests bloqués.

## Choix de conception

### Un seul pare-feu à plusieurs interfaces

L'architecture de référence montre un pare-feu externe et un pare-feu interne. Ici, un seul pare-feu porte les zones WAN, DMZ et LAN, et les ACL de R1 forment la frontière entre les VLAN.

Avec 8 Go de RAM pour toute la VM, un deuxième pare-feu prendrait la place d'autres nœuds. Le compromis est réel : si ce pare-feu est compromis, il n'y a pas de second équipement derrière lui, et les ACL de R1 ne suivent pas l'état des connexions. Le second pare-feu reste une extension possible.

Le pare-feu est un c3725 avec le pare-feu par zones d'IOS. OPNsense était le premier choix, mais elle demandait un téléchargement et beaucoup plus de mémoire. Ce qu'on y perd : l'inspection applicative, l'IPS et une interface web.

### La DMZ n'est pas un VLAN interne

Elle est branchée directement sur le pare-feu. Si elle passait par SW1 ou SW2, une erreur de configuration sur un trunk suffirait à la relier au LAN.

### Les labs restent séparés

Chaque lab a son propre fichier `.unl`. Le suivant part d'une copie, et le précédent reste reproductible.

## Ressources

La VM a 4 vCPU et 8 Go de RAM. Avec le Lab 2 démarré, il restait environ 4,7 Go. Les autres valeurs sont des estimations.

| Lab | Nœuds | RAM des nœuds | Remarque |
|---|---|---|---|
| 2 | SW1, SW2, R1, 4 VPCS | environ 2,3 Go | déclaré : 2 x 1 Go et 256 Mo |
| 3 | les mêmes que le Lab 2 | environ 2,3 Go | réalisé sans Kali |
| 4 | Lab 3, poste d'administration, 2 VPCS | environ 2,6 Go | réalisé |
| 5 | Lab 4, FW, ISP, WEB en c3725, 1 VPCS | environ 3,4 Go | réalisé, environ 5 Go restaient libres |
| 7 | Lab 5 et le poste SOC | environ 4,9 Go | réalisé |
| 6 | R1, EDGE, ISP, BR en c3725, 3 VPCS | environ 1 Go | réalisé, sans les switches |

Un seul lab tourne à la fois.

## Feuille de route

| Lab | Sujet | État |
|---|---|---|
| 1 | Connectivité de base | réalisé |
| 2 | VLAN et routage inter-VLAN | réalisé |
| 3 | Sécurité de niveau 2 | réalisé |
| 4 | ACL et accès d'administration | réalisé |
| 5 | Pare-feu et DMZ | réalisé |
| 6 | OSPF, BGP et VPN IPsec | réalisé |
| 7 | Poste SOC : Suricata, journaux, NTP | réalisé |
| 8 | Audit et automatisation | réalisé |

Les équivalents Huawei VRP sont dans [huawei/cisco-vrp.md](huawei/cisco-vrp.md). Ils ne sont pas exécutés, faute d'image Huawei.
