# 2. IPv4 et sous-réseaux

## L'idée

Une adresse IP, c'est une rue et un numéro. Le **masque** dit où la rue s'arrête et où le numéro commence. Deux maisons dans la même rue se parlent directement. Pour changer de rue, il faut passer par le carrefour : la passerelle.

## Les bases

Une adresse a 32 bits, écrits en 4 octets. `/24` veut dire : 24 bits pour le réseau, 8 pour les machines.

- **Adresse réseau** : tous les bits machine à 0.
- **Broadcast** : tous les bits machine à 1.
- **Machines utilisables** : 2^(bits machine) - 2. Exception : /31, 2 adresses utilisables pour un lien point à point (RFC 3021).

| Préfixe | Masque | Taille | Utilisables | Wildcard |
|---|---|---|---|---|
| /24 | 255.255.255.0 | 256 | 254 | 0.0.0.255 |
| /25 | 255.255.255.128 | 128 | 126 | 0.0.0.127 |
| /26 | 255.255.255.192 | 64 | 62 | 0.0.0.63 |
| /27 | 255.255.255.224 | 32 | 30 | 0.0.0.31 |
| /28 | 255.255.255.240 | 16 | 14 | 0.0.0.15 |
| /29 | 255.255.255.248 | 8 | 6 | 0.0.0.7 |
| /30 | 255.255.255.252 | 4 | 2 | 0.0.0.3 |

Le **wildcard** des ACL et d'OSPF est le masque inversé : 255.255.255.255 moins le masque.

## Méthode rapide

Question : dans quel réseau est 172.16.45.200/20 ?

1. Trouver l'octet où le masque n'est ni 255 ni 0. /20 donne 255.255.**240**.0 : le troisième.
2. Calculer le pas : 256 - 240 = **16**.
3. Prendre le multiple du pas juste en dessous de 45 : 32.
4. Réseau : **172.16.32.0/20**. Le suivant est 172.16.48.0, donc le broadcast est **172.16.47.255**.
5. Machines : 172.16.32.1 à 172.16.47.254, soit 4094.

## VLSM : des tailles différentes

Besoin, à partir de 192.168.50.0/24 : 100 postes, 50 postes, 20 postes, et deux liens entre routeurs.

**Toujours commencer par le plus grand.**

| Besoin | Préfixe | Réseau | Plage utilisable |
|---|---|---|---|
| 100 | /25 (126) | 192.168.50.0 | .1 à .126 |
| 50 | /26 (62) | 192.168.50.128 | .129 à .190 |
| 20 | /27 (30) | 192.168.50.192 | .193 à .222 |
| lien 1 | /30 (2) | 192.168.50.224 | .225 à .226 |
| lien 2 | /30 (2) | 192.168.50.228 | .229 à .230 |

## Résumer des routes

Regrouper 10.1.8.0/24 à 10.1.11.0/24 : 8 = 00001000 et 11 = 00001011. Les 6 premiers bits du troisième octet sont communs, donc 16 + 6 = **10.1.8.0/22**. La table de routage a une ligne au lieu de quatre.

## Adresses particulières

| Plage | Usage |
|---|---|
| 10.0.0.0/8, 172.16.0.0/12, 192.168.0.0/16 | privées (RFC 1918) |
| 100.64.0.0/10 | NAT d'opérateur |
| 127.0.0.0/8 | machine locale |
| 169.254.0.0/16 | automatique : le DHCP n'a pas répondu |
| 224.0.0.0/4 | multicast (OSPF : 224.0.0.5 et .6) |
| 192.0.2.0/24, 198.51.100.0/24, 203.0.113.0/24 | documentation, utilisées ici comme faux Internet |

Piège : 172.16.0.0/12 va jusqu'à **172.31.255.255**. 172.32.0.1 est publique.

## IPv6 en bref

128 bits, écrits en hexadécimal. Pas de broadcast, pas d'ARP : c'est NDP (ICMPv6) qui trouve les voisins. Un LAN est en /64. `fe80::/10` est locale au lien et toujours présente, `2000::/3` est publique, `fc00::/7` est privée. Un poste peut créer son adresse seul avec SLAAC. Bloquer tout ICMPv6 casse le réseau.

## Exercices

1. Réseau, broadcast et nombre de machines de 10.20.30.77/27 ?
2. 192.168.1.130/25 et 192.168.1.120/25 se parlent-ils sans routeur ?
3. Quel préfixe pour 500 machines ?
4. Résume 172.20.16.0/24 à 172.20.31.0/24.
5. Écris le wildcard d'un /22.

<details><summary>Corrigé</summary>

1. Pas de 32 : réseau 10.20.30.64, broadcast 10.20.30.95, 30 machines.
2. Non. Le premier est dans 192.168.1.128/25, le second dans 192.168.1.0/25.
3. /23, soit 510 machines.
4. 172.20.16.0/20.
5. 0.0.3.255.

</details>
