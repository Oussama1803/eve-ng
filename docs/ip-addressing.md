# Plan d'adressage

Les adresses des Labs 1 et 2 sont conservées. Tout ce qui est marqué « prévu » n'est pas encore configuré.

## Réseaux

| VLAN | Nom | Réseau | Passerelle | État |
|---|---|---|---|---|
| 10 | USERS | 192.168.10.0/24 | 192.168.10.1 (R1) | réalisé |
| 20 | SERVERS | 192.168.20.0/24 | 192.168.20.1 (R1) | réalisé |
| 30 | VOICE | 192.168.30.0/24 | 192.168.30.1 (R1) | réalisé, Lab 4 |
| 40 | GUEST | 192.168.40.0/24 | 192.168.40.1 (R1) | réalisé, Lab 4 |
| 99 | MGMT | 192.168.99.0/24 | 192.168.99.1 (R1) | réalisé, Lab 4 |
| 998 | PARKING, ports éteints | aucun | aucune | réalisé, Lab 3 |
| 999 | NATIVE | aucun | aucune | réalisé, Lab 3 |
| hors VLAN | Transit R1 et FW | 10.255.0.0/30 | sans objet | réalisé, Lab 5 |
| hors VLAN | DMZ | 172.16.50.0/24 | 172.16.50.1 (FW) | réalisé, Lab 5 |
| hors VLAN | Internet simulé, côté entreprise | 203.0.113.0/24 | 203.0.113.1 (ISP) | réalisé, Lab 5 |
| hors VLAN | Internet simulé, client externe | 198.51.100.0/24 | 198.51.100.1 (ISP) | réalisé, Lab 5 |
| hors VLAN | Internet simulé, site distant | 192.0.2.0/24 | 192.0.2.1 (ISP) | réalisé, Lab 6 |
| hors VLAN | LAN du site distant | 192.168.110.0/24 | 192.168.110.1 | réalisé, Lab 6 |

203.0.113.0/24, 198.51.100.0/24 et 192.0.2.0/24 sont réservés à la documentation (RFC 5737) et ne sont pas routés sur Internet. Ils servent ici à représenter l'extérieur, sans risque de confusion avec un vrai réseau.

Le Lab 1 est indépendant et utilise 192.168.1.0/24.

Depuis le Lab 3, R1 distribue les adresses du VLAN 10 par DHCP, de 192.168.10.100 à 192.168.10.254, et depuis le Lab 4 celles des VLAN 30 et 40 de la même façon. Les adresses .1 à .99 sont réservées. Le VLAN 20 reste en adresses fixes.

## Équipements

| Équipement | Interface | VLAN | Adresse | Masque | Passerelle | Rôle | État |
|---|---|---|---|---|---|---|---|
| R1 | Fa0/0.10 | 10 | 192.168.10.1 | 255.255.255.0 | | passerelle USERS | réalisé |
| R1 | Fa0/0.20 | 20 | 192.168.20.1 | 255.255.255.0 | | passerelle SERVERS | réalisé |
| R1 | Fa0/0.30 | 30 | 192.168.30.1 | 255.255.255.0 | | passerelle VOICE | réalisé |
| R1 | Fa0/0.40 | 40 | 192.168.40.1 | 255.255.255.0 | | passerelle GUEST | réalisé |
| R1 | Fa0/0.99 | 99 | 192.168.99.1 | 255.255.255.0 | | passerelle MGMT | réalisé |
| R1 | Fa0/1 | | 10.255.0.2 | 255.255.255.252 | 10.255.0.1 | transit vers FW | réalisé |
| PC1 | eth0 | 10 | DHCP (Lab 2 : 192.168.10.11) | 255.255.255.0 | 192.168.10.1 | utilisateur | réalisé |
| PC3 | eth0 | 10 | DHCP (Lab 2 : 192.168.10.13) | 255.255.255.0 | 192.168.10.1 | utilisateur | réalisé |
| PC2 | eth0 | 20 | 192.168.20.12 | 255.255.255.0 | 192.168.20.1 | serveur | réalisé |
| PC4 | eth0 | 20 | 192.168.20.14 | 255.255.255.0 | 192.168.20.1 | serveur | réalisé |
| Admin | eth0 | 99 | 192.168.99.10 | 255.255.255.0 | 192.168.99.1 | administration | réalisé |
| SOC (Lab 7) | mgmt | 99 | 192.168.99.20 | 255.255.255.0 | 192.168.99.1 | IDS, journaux, NTP | réalisé |
| SOC (Lab 7) | miroir | | aucune | | | reçoit la copie du trunk | réalisé |
| SW1 | Vlan99 | 99 | 192.168.99.11 | 255.255.255.0 | 192.168.99.1 | gestion | réalisé |
| SW2 | Vlan99 | 99 | 192.168.99.12 | 255.255.255.0 | 192.168.99.1 | gestion | réalisé |
| FW | LAN | | 10.255.0.1 | 255.255.255.252 | | transit vers R1 | réalisé |
| FW | DMZ | | 172.16.50.1 | 255.255.255.0 | | passerelle DMZ | réalisé |
| FW | WAN | | 203.0.113.2 | 255.255.255.0 | 203.0.113.1 | sortie | réalisé |
| WEB | eth0 | | 172.16.50.10 | 255.255.255.0 | 172.16.50.1 | site public | réalisé |
| ISP | Fa0/0 | | 203.0.113.1 | 255.255.255.0 | | opérateur simulé | réalisé |
| ISP | Fa0/1 | | 198.51.100.1 | 255.255.255.0 | | côté client externe | réalisé |
| EXT | eth0 | | 198.51.100.66 | 255.255.255.0 | 198.51.100.1 | client externe (VPCS) | réalisé |

FW s'administre par 10.255.0.1, depuis ADMIN seulement. WEB est publié sur 203.0.113.10.

### Lab 6

| Équipement | Interface | Adresse | Rôle |
|---|---|---|---|
| R1 | Fa0/0, Fa1/0 | 192.168.10.1/24, 192.168.20.1/24 | passerelles du siège |
| R1 | Fa0/1 | 10.255.0.2/30 | vers EDGE |
| EDGE | Fa0/0, Fa0/1 | 10.255.0.1/30, 203.0.113.2/24 | bordure du siège, AS 64496 |
| ISP | Fa0/0, Fa0/1 | 203.0.113.1/24, 192.0.2.1/24 | opérateur, AS 64500 |
| BR | Fa0/0, Fa0/1 | 192.168.110.1/24, 192.0.2.2/24 | bordure de l'agence, AS 64497 |
| EDGE, BR | Tunnel0 | 10.255.1.1/30, 10.255.1.2/30 | GRE sur IPsec |
| R1, EDGE, BR | Loopback0 | 10.0.0.1, .2, .3 /32 | router-id |
| PC1, SRV, PC-BR | eth0 | 192.168.10.11, 192.168.20.12, 192.168.110.11 | postes |

Préfixes annoncés en BGP : 198.51.100.0/25 par le siège, 198.51.100.128/25 par l'agence.

## Ports des switches

| Switch | Port | Mode | VLAN | Vers | État |
|---|---|---|---|---|---|
| SW1 | Gi0/0 | trunk | 10, 20, 30, 40, 99, natif 999 | SW2 Gi0/0 | réalisé |
| SW1 | Gi0/1 | access | 10 | PC1 | réalisé |
| SW1 | Gi0/2 | access | 20 | PC2 | réalisé |
| SW1 | Gi0/3 | access | 40 | PC invité | réalisé |
| SW1 | Gi1/0 | access | 30 | PC voix | réalisé |
| SW1 | Gi1/1 | access | 10 | poste de test Kali | prévu |
| SW2 | Gi0/0 | trunk | 10, 20, 30, 40, 99, natif 999 | SW1 Gi0/0 | réalisé |
| SW2 | Gi0/1 | trunk | 10, 20, 30, 40, 99, natif 999 | R1 Fa0/0 | réalisé |
| SW2 | Gi0/2 | access | 10 | PC3 | réalisé |
| SW2 | Gi0/3 | access | 20 | PC4 | réalisé |
| SW2 | Gi1/0 | access | 99 | poste d'administration | réalisé |
| SW2 | Gi1/1 | access | 99 | SOC, gestion | réalisé, Lab 7 |
| SW2 | Gi1/2 | destination SPAN | | SOC, copie de Gi0/1 | réalisé, Lab 7 |

Depuis le Lab 3, tous les ports sans équipement sont éteints et placés dans le VLAN 998, y compris ceux marqués « prévu ». Pour en utiliser un, il faut le changer de VLAN puis faire `no shutdown`. Un nouveau VLAN doit aussi être ajouté aux trunks avec `switchport trunk allowed vlan add`.
