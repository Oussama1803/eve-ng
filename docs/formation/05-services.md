# 5. DHCP, DNS et NAT

## DHCP

**L'idée** : à l'hôtel, tu demandes une chambre, on te propose un numéro, tu acceptes, on te donne la clé pour quelques nuits.

**DORA** : Discover, Offer, Request, Acknowledge. Le client utilise UDP 68, le serveur UDP 67. Discover part en broadcast, puisque le client n'a pas encore d'adresse. Le bail est renouvelé à la moitié de sa durée (T1), puis à 87,5 % (T2).

Le serveur donne aussi le masque, la passerelle (option 3), le DNS (option 6), et pour les téléphones et bornes un serveur TFTP (150) ou un contrôleur (43).

**Relais** : un broadcast ne traverse pas un routeur. Si le serveur est ailleurs, la passerelle relaie avec `ip helper-address` (Huawei : `dhcp select relay` et `dhcp relay server-ip`). Dans nos labs, R1 est à la fois passerelle et serveur : pas besoin de relais.

```
ip dhcp excluded-address 192.168.10.1 192.168.10.99
ip dhcp pool USERS
 network 192.168.10.0 255.255.255.0
 default-router 192.168.10.1
```

| Symptôme | Cause probable |
|---|---|
| 169.254.x.x | aucune réponse : VLAN, trunk, serveur ou relais |
| Une adresse d'un autre réseau | faux serveur, ou port dans le mauvais VLAN |
| DORA s'arrête après D | la demande n'arrive pas, ou l'offre est bloquée (snooping : le port vers le serveur doit être `trust`) |
| Plus d'adresse libre | plage épuisée, bail trop long |

## DNS

**L'idée** : l'annuaire. Tu connais le nom, il te donne le numéro.

Le poste interroge son **résolveur**. Celui-ci demande à un serveur racine, puis au serveur de `.ma`, puis au serveur du domaine, et garde la réponse pendant le TTL.

| Enregistrement | Contenu |
|---|---|
| A, AAAA | adresse IPv4, IPv6 |
| CNAME | alias |
| MX | serveur de messagerie |
| NS | serveurs du domaine |
| PTR | nom à partir d'une IP |
| TXT | texte : SPF, DKIM, DMARC |

UDP 53 en général, TCP 53 pour les grandes réponses et les transferts de zone : **bloquer TCP 53 crée des pannes rares et difficiles**. DNSSEC signe les réponses, il ne les chiffre pas. DoT (853) et DoH (443) chiffrent.

Test : si `ping 8.8.8.8` marche et que `ping google.com` échoue, c'est le DNS.

## NAT

**L'idée** : une entreprise a un seul numéro de téléphone public. Le standard note qui appelle et lui repasse la réponse.

| Type | Usage | Lab 5 |
|---|---|---|
| Statique 1:1 | une IP publique par serveur | |
| Redirection de port | un service publié | 203.0.113.10:80 vers 172.16.50.10:80 |
| Dynamique | un groupe d'IP publiques | |
| **PAT** (overload) | beaucoup de postes, une IP, ports différents | USERS et GUEST derrière 203.0.113.2 |

Vocabulaire Cisco : **inside local** (adresse réelle interne), **inside global** (celle vue de l'extérieur), **outside global** (le serveur distant).

```
interface FastEthernet0/0
 ip nat inside
interface FastEthernet0/1
 ip nat outside
ip nat inside source list NAT-CLIENTS interface FastEthernet0/1 overload
ip nat inside source static tcp 172.16.50.10 80 203.0.113.10 80 extendable
```

### Ordre des opérations

Sur Cisco IOS, de l'intérieur vers l'extérieur : **routage, puis NAT**. De l'extérieur vers l'intérieur : **NAT, puis routage**. Une ACL en entrée sur le WAN voit donc l'adresse publique, mais le pare-feu par zones voit l'**adresse interne** du serveur. C'est pourquoi la règle WAN-WEB du Lab 5 cite 172.16.50.10. Sur un pare-feu Huawei USG aussi, la politique de sécurité se rédige avec l'adresse réelle du serveur lorsque l'on utilise `nat server`.

**Le NAT n'est pas un pare-feu.** Il cache les adresses, mais c'est la politique de sécurité qui autorise ou refuse.

### NAT et VPN

Le trafic qui entre dans un tunnel IPsec ne doit pas être traduit, sinon il ne correspond plus à la règle de chiffrement. C'est la première chose à regarder quand un VPN est « up » sans trafic. Avec une interface Tunnel (Lab 6), la question ne se pose pas : le trafic ne sort pas en clair par le WAN.

### Dépannage

`show ip nat translations`, `show ip nat statistics`. Pas de traduction : ACL de NAT, inside/outside inversés, ou paquet jamais arrivé. Une traduction mais pas de réponse : route de retour, ou pare-feu.

## Exercices

1. 200 postes sortent avec une seule IP publique. Comment le routeur retrouve-t-il le bon poste ?
2. Un serveur publié est joignable de l'extérieur, mais pas par un poste interne avec son adresse publique. Pourquoi ?
3. Le DHCP marche dans le VLAN 10, pas dans le VLAN 30, et le serveur est dans le VLAN 20. Que manque-t-il ?

<details><summary>Corrigé</summary>

1. Par le port source, qu'il rend unique dans sa table.
2. Il faut un NAT « hairpin » : le paquet entre et ressort par l'intérieur. Solution courante : un DNS interne qui donne l'adresse privée.
3. Un relais DHCP sur la passerelle du VLAN 30.

</details>
