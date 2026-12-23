# 1. Modèles OSI et TCP/IP

## L'idée

Tu envoies une lettre. Tu écris le message, tu le mets dans une enveloppe avec le nom du destinataire, la poste met l'enveloppe dans un sac pour la bonne ville, et le camion transporte le sac. Chacun fait son travail sans lire le reste. Les couches réseau, c'est ça : chaque couche ajoute son enveloppe (**encapsulation**), et la couche en face la retire.

## Les couches

| OSI | Rôle | Unité | Adresse | Exemples | Équipement |
|---|---|---|---|---|---|
| 7 Application | service pour l'utilisateur | données | nom | HTTP, DNS, SSH, DHCP | proxy, pare-feu applicatif |
| 6 Présentation | format, chiffrement | données | | encodage, souvent TLS | |
| 5 Session | dialogue | données | | | |
| 4 Transport | livrer au bon programme | segment (TCP), datagramme (UDP) | port | TCP, UDP | pare-feu à états |
| 3 Réseau | aller d'un réseau à l'autre | paquet | IP | IPv4, IPv6, ICMP, OSPF | routeur, switch L3 |
| 2 Liaison | livrer sur le même lien | trame | MAC | Ethernet, 802.1Q, STP | switch |
| 1 Physique | transporter les bits | bit | | cuivre, fibre, Wi-Fi | câble, répéteur |

TCP/IP regroupe : Application (5 à 7), Transport (4), Internet (3), Accès réseau (1 et 2).

ARP relie les couches 2 et 3 : il trouve une MAC à partir d'une IP. OSPF voyage directement dans IP (protocole 89), BGP dans TCP (port 179).

## Le trajet d'un paquet, la question la plus fréquente

PC1 (192.168.10.11, VLAN 10) envoie un ping à PC2 (192.168.20.12, VLAN 20), comme au Lab 2.

1. PC1 compare les réseaux avec son masque : 192.168.20.12 n'est pas dans 192.168.10.0/24. Il doit passer par sa **passerelle**.
2. PC1 ne connaît pas la MAC de 192.168.10.1. Il envoie une requête **ARP** en broadcast. R1 répond.
3. PC1 envoie la trame : **MAC destination = R1**, **IP destination = PC2**. L'IP reste celle de PC2.
4. Le switch lit la MAC source (il apprend le port de PC1), puis la MAC destination, et ajoute l'étiquette VLAN 10 sur le trunk.
5. R1 retire la trame, lit l'IP, cherche dans sa table de routage, baisse le **TTL** de 1 et refait une trame pour le VLAN 20 avec de nouvelles MAC.
6. PC2 répond, et tout recommence dans l'autre sens.

À retenir : **les MAC changent à chaque saut, les IP ne changent pas** (sauf avec du NAT). Au Lab 2, le TTL passe de 64 à 63 : la preuve qu'un routeur a traité le paquet.

## TCP et UDP

| | TCP | UDP |
|---|---|---|
| Connexion | oui, 3 échanges | non |
| Fiabilité | accusés de réception, renvoi, ordre | aucune |
| Débit | contrôle de flux et de congestion | libre |
| Usage | web, SSH, BGP | DNS, DHCP, voix, IKE |

Ouverture TCP : `SYN`, `SYN-ACK`, `ACK`. Fermeture : `FIN` et `ACK` dans chaque sens. `RST` coupe net.

Ce que l'on déduit d'un test sur un port :

- **SYN-ACK** : le service écoute.
- **RST** : la machine est joignable, mais rien n'écoute (ou un équipement refuse).
- **Aucune réponse** : filtré en silence, ou pas de route.

## Ports à connaître

| Port | Service | Port | Service |
|---|---|---|---|
| 20, 21 TCP | FTP | 123 UDP | NTP |
| 22 TCP | SSH | 161, 162 UDP | SNMP, traps |
| 23 TCP | Telnet | 179 TCP | BGP |
| 25 TCP | SMTP | 443 TCP | HTTPS |
| 53 UDP et TCP | DNS | 500, 4500 UDP | IKE, NAT-T |
| 67, 68 UDP | DHCP | 514 UDP | Syslog |
| 69 UDP | TFTP | 1812, 1813 UDP | RADIUS |
| 80 TCP | HTTP | 49 TCP | TACACS+ |

Protocoles IP : ICMP 1, TCP 6, UDP 17, GRE 47, ESP 50, AH 51, OSPF 89, VRRP 112.

## ICMP

`ping` envoie un echo request (type 8) et attend un echo reply (type 0). `traceroute` envoie des paquets avec un TTL de 1, 2, 3 et lit les « time exceeded » (type 11) de chaque routeur. Le type 3 dit « inaccessible » : code 1 hôte, code 3 port, code 4 fragmentation nécessaire (indispensable à la découverte de la MTU), **code 13 refusé par un filtre**. C'est le code 13 que R1 renvoie au Lab 4.

## MTU

Une trame Ethernet transporte 1500 octets. Un tunnel ajoute ses en-têtes : il reste moins de place. Au Lab 6, le tunnel est réglé à 1400, et TCP est prévenu avec `ip tcp adjust-mss 1360` (1400 moins 20 d'IP et 20 de TCP). Symptôme d'une MTU fausse : **le ping passe, les petites pages passent, les gros transferts bloquent**.

## Exercices

1. Un PC joint sa passerelle mais pas Internet. Quelles couches sont hors de cause ?
2. Pourquoi un switch de niveau 2 n'a-t-il pas besoin d'adresse IP pour faire son travail ?
3. Wireshark montre des SYN qui partent et aucun retour. Donne trois causes.

<details><summary>Corrigé</summary>

1. Les couches 1 et 2 locales, et l'IP locale. Il reste le routage, le NAT, un filtre ou le DNS. Tester d'abord une IP publique, puis un nom.
2. Il transmet selon les MAC. L'IP ne sert qu'à l'administrer (Vlan99 au Lab 4).
3. Un filtre qui jette sans prévenir, pas de route à l'aller, ou une réponse qui revient par un autre chemin et se fait bloquer (routage asymétrique).

</details>
