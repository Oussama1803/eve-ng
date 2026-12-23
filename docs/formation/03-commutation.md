# 3. Commutation, VLAN, trunk et STP

## L'idée

Un switch est un gardien d'immeuble. Il note quel visage (MAC) sort de quelle porte (port), et apporte le courrier à la bonne porte. S'il ne connaît pas le destinataire, il frappe à toutes les portes.

Un **VLAN** coupe l'immeuble en plusieurs immeubles séparés, sans construire de mur. Un **trunk** est l'ascenseur commun : chaque colis y porte une étiquette avec le numéro de son immeuble.

## Ce que fait un switch

1. **Apprendre** : MAC source et port d'arrivée vont dans la table MAC (300 s par défaut).
2. **Transmettre** : MAC destination connue, un seul port.
3. **Inonder** : MAC inconnue, broadcast ou multicast, tous les ports du VLAN sauf celui d'arrivée.

Un broadcast s'arrête aux limites du VLAN : c'est un **domaine de broadcast**. Chaque port d'un switch est un domaine de collision.

## VLAN et 802.1Q

L'étiquette 802.1Q ajoute 4 octets à la trame, dont 12 bits de numéro de VLAN (1 à 4094) et 3 bits de priorité.

- **Port access** : un seul VLAN, trames sans étiquette, pour un poste.
- **Port trunk** : plusieurs VLAN, trames étiquetées, entre équipements.
- **VLAN natif** : le seul qui circule sans étiquette sur un trunk. Il doit être le même des deux côtés.

Configuration des labs :

```
interface GigabitEthernet0/0
 switchport trunk encapsulation dot1q
 switchport trunk native vlan 999
 switchport trunk allowed vlan 10,20,30,40,99
 switchport mode trunk
 switchport nonegotiate
```

Le VLAN 999 ne contient personne : une trame sans étiquette n'arrive nulle part. `nonegotiate` empêche un poste de négocier un trunk.

### Passer d'un VLAN à l'autre

| Méthode | Fonctionnement | Quand |
|---|---|---|
| Router-on-a-stick (nos labs) | une sous-interface par VLAN sur un seul lien | petit réseau, lab |
| Switch L3, interfaces VLAN | routage en matériel dans le switch | entreprise |

Limite du premier : tout le trafic entre VLAN passe deux fois par le même câble.

## STP

Deux switches reliés par deux câbles forment une boucle. Une trame Ethernet n'a **pas de TTL** : un broadcast tournerait sans fin et saturerait le réseau. STP bloque un lien en secours.

Élections, dans l'ordre :

1. **Root bridge** : plus petit Bridge ID (priorité, puis MAC). Priorité par pas de 4096.
2. **Root port** : sur chaque autre switch, le port au plus petit coût vers la racine.
3. **Designated port** : un par segment, celui qui mène à la racine au moindre coût.
4. Le reste est **bloqué**.

Égalité : plus petit coût, puis plus petit Bridge ID du voisin, puis plus petit Port ID du voisin.

| | STP 802.1D | RSTP 802.1w | MSTP 802.1s |
|---|---|---|---|
| Convergence | 30 à 50 s | souvent moins de 2 s | comme RSTP |
| Instances | une | une | plusieurs VLAN par instance |
| États | blocking, listening, learning, forwarding | discarding, learning, forwarding | comme RSTP |

Cisco utilise par défaut une instance par VLAN (PVST+ ou Rapid PVST+). Huawei utilise MSTP par défaut.

Toujours **choisir** la racine. Sinon c'est la plus petite MAC, donc souvent le plus vieux switch. Ici SW2 est racine (4096) parce que R1 y est branché, et SW1 prend le relais (8192).

### Protéger STP

| Protection | Où | Effet |
|---|---|---|
| PortFast | ports des postes | passe tout de suite en forwarding |
| BPDU guard | ports des postes | ferme le port si un switch y apparaît |
| Root guard | ports vers les switches d'accès | refuse une meilleure racine |
| Loop guard | ports non désignés | évite une boucle si les BPDU disparaissent |

Root guard a été testé au Lab 3 : quand SW1 a annoncé une priorité 0, SW2 a bloqué le port.

## Agrégation de liens

LACP (802.3ad) réunit plusieurs câbles en un lien logique, vu comme un seul par STP. Un flux donné reste sur un seul câble : 2 x 1 Gbit/s ne donnent pas 2 Gbit/s à un seul transfert. Vitesse, duplex, mode et VLAN doivent être identiques. Cisco : EtherChannel. Huawei : Eth-Trunk.

## Sécurité de niveau 2

| Risque | Protection | Lab |
|---|---|---|
| Poste inconnu branché | port-security | 3 |
| Faux serveur DHCP | DHCP snooping | 3 |
| Fausse réponse ARP | DAI, qui utilise la table de snooping | 3 |
| Trunk négocié par un poste | mode access, nonegotiate | 3 |
| Accès sans identité | 802.1X et RADIUS | non réalisé |

## Dépannage

| Symptôme | Commandes | Cause fréquente |
|---|---|---|
| Deux PC du même VLAN ne se joignent pas | `show vlan brief`, `show interfaces trunk` | VLAN absent du trunk ou du switch |
| Un port est en err-disabled | `show interfaces status err-disabled`, `show port-security` | port-security ou BPDU guard |
| Réseau très lent, voyants fixes | `show spanning-tree`, `show processes cpu` | boucle |
| Un PC avec DHCP est coupé après un redémarrage du switch | `show ip dhcp snooping binding` | table vide, refaire la demande DHCP |

## Exercices

1. SW1 a la priorité 32768 et la MAC 5000.0001, SW2 la même priorité et 5000.0002. Qui est racine ?
2. PC1 et PC3 sont dans le VLAN 10 sur deux switches. Le trunk autorise 20,30. Que se passe-t-il ?
3. Pourquoi DAI a-t-il besoin de DHCP snooping ?

<details><summary>Corrigé</summary>

1. SW1, par sa MAC plus petite.
2. Aucune communication : le VLAN 10 ne traverse pas. Le lien reste pourtant « up ».
3. DAI compare chaque ARP à la table IP, MAC et port construite par le snooping. Pour une adresse fixe, il faut une ARP ACL (PC2, PC4 et ADMIN dans nos labs).

</details>
