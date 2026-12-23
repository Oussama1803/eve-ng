# Lab 3 : sécurité de niveau 2

Fichier : `labs/Lab3-Securite-L2.unl`. Configs : `configs/lab3/`.

Le Lab 2 séparait et routait, sans rien protéger. Ce lab garde la même topologie et durcit les deux switches. R1 gagne un rôle : serveur DHCP du VLAN 10.

## Topologie

```mermaid
graph TD
  R1["R1, routage et DHCP"] ---|"trunk, port de confiance"| SW2
  SW2 ---|"trunk, port de confiance"| SW1
  SW1 ---|"Gi0/1, protégé"| PC1["PC1, VLAN 10, DHCP"]
  SW1 ---|"Gi0/2, protégé"| PC2["PC2, VLAN 20, .12"]
  SW2 ---|"Gi0/2, protégé"| PC3["PC3, VLAN 10, DHCP"]
  SW2 ---|"Gi0/3, protégé"| PC4["PC4, VLAN 20, .14"]
```

Les postes du VLAN 10 prennent leur adresse par DHCP, à partir de 192.168.10.100. Les serveurs du VLAN 20 gardent une adresse fixe.

## Protections

| Protection | Où | Ce qu'elle empêche | Testée par un blocage |
|---|---|---|---|
| VLAN natif 999, sans poste | trunks | l'usage du VLAN 1 comme VLAN natif | non |
| VLAN autorisés limités à 10 et 20 | trunks | le passage d'un VLAN non prévu | non |
| DTP coupé (`switchport nonegotiate`) | trunks | la négociation d'un trunk | non |
| Ports libres éteints, VLAN 998 | SW1 Gi0/3 et Gi1/0-3, SW2 Gi1/0-3 | un branchement sur une prise libre | non |
| Port-security, 1 adresse MAC, sticky | ports des PC | un autre appareil sur la prise | oui |
| BPDU guard et PortFast | ports des PC | un switch branché à la place d'un PC | non |
| Racine STP choisie et root guard | SW2, Gi0/0 et Gi0/1 | un autre switch qui prend la place de racine | oui |
| DHCP snooping | VLAN 10 et 20 | un serveur DHCP non autorisé | oui |
| DAI | VLAN 10 et 20 | une fausse association IP et MAC | oui |

« Non » veut dire que la protection est configurée et visible dans les commandes `show`, et que le trafic légitime passe toujours. Son effet de blocage n'a pas été provoqué.

## Configuration

Les fichiers complets sont dans `configs/lab3/`. Voici l'essentiel, avec les ports de SW1.

### Trunks

```
vlan 999
 name NATIVE
interface gi0/0
 switchport trunk native vlan 999
 switchport trunk allowed vlan 10,20
 switchport nonegotiate
```

Les deux bouts d'un trunk entre switches doivent avoir le même VLAN natif. Pour ajouter un VLAN plus tard, il faut écrire `switchport trunk allowed vlan add 30` : sans `add`, la liste existante est remplacée.

R1 n'a pas de sous-interface pour le VLAN 999. Il n'échange que des trames étiquetées 10 et 20.

### Ports libres

```
vlan 998
 name PARKING
interface range gi0/3, gi1/0 - 3
 switchport mode access
 switchport access vlan 998
 shutdown
```

### Ports des PC

```
interface range gi0/1 - 2
 switchport port-security maximum 1
 switchport port-security mac-address sticky
 switchport port-security violation shutdown
 switchport port-security
 spanning-tree portfast edge
 spanning-tree bpduguard enable
```

`maximum 1` et `violation shutdown` sont les valeurs par défaut : `show running-config` ne les affiche pas.

### Racine STP

```
! SW2, racine : R1 est branché dessus
spanning-tree vlan 10,20 priority 4096
interface range gi0/0 - 1
 spanning-tree guard root

! SW1, suppléant
spanning-tree vlan 10,20 priority 8192
```

La plus petite priorité gagne. Avant ce réglage, SW1 était racine parce que son adresse MAC était la plus petite, pas par choix.

### DHCP

Sur R1 :

```
ip dhcp excluded-address 192.168.10.1 192.168.10.99
ip dhcp pool USERS
 network 192.168.10.0 255.255.255.0
 default-router 192.168.10.1
```

Sur les switches :

```
ip dhcp snooping
ip dhcp snooping vlan 10,20
no ip dhcp snooping information option
interface gi0/0
 ip dhcp snooping trust
interface range gi0/1 - 2
 ip dhcp snooping limit rate 10
```

Sur SW2, le port vers R1 (Gi0/1) est aussi de confiance. L'option 82 est désactivée, car R1 est dans le même VLAN que les clients et n'en a pas besoin.

### DAI

```
arp access-list SERVERS
 permit ip host 192.168.20.12 mac host 0050.7966.6805
interface gi0/0
 ip arp inspection trust
ip arp inspection filter SERVERS vlan 20
ip arp inspection vlan 10,20
```

DAI compare chaque message ARP à la table de DHCP snooping. PC2 et PC4 ont une adresse fixe, donc ils n'y figurent pas : l'ARP ACL les déclare à la main. Sans elle, ils seraient coupés du réseau.

## Tests (22/12/2026)

### Port-security

Le port Gi0/1 de SW1 est réservé à une autre adresse MAC, puis PC1 envoie du trafic.

```
%PM-4-ERR_DISABLE: psecure-violation error detected on Gi0/1, putting Gi0/1 in err-disable state
%PORT_SECURITY-2-PSECURE_VIOLATION: Security violation occurred, caused by MAC address 0050.7966.6804 on port GigabitEthernet0/1.
```

| Moment | PC1 vers PC3 | Gi0/1 |
|---|---|---|
| avant | répond | connected |
| pendant la violation | 0 sur 3 | err-disabled |
| après rétablissement | 3 sur 3 | connected |

Un port en err-disabled ne revient pas seul. Il faut corriger la cause, puis faire `shutdown` et `no shutdown`.

Le premier essai n'a rien bloqué : l'ancienne adresse sticky était encore dans la table, en plus de la nouvelle. Désactiver puis réactiver port-security sur le port l'a vidée.

### DHCP snooping

Le port de R1 perd sa confiance sur SW2 : R1 est alors traité comme un serveur non autorisé.

```
PC3> ip dhcp
DDD
Can't find dhcp server
```

Une fois la confiance rendue, PC3 retrouve 192.168.10.101. Le compteur de paquets rejetés est resté à 0. L'explication probable est que le switch n'envoie les demandes des clients que vers les ports de confiance, donc que R1 n'a rien reçu. Aucun vrai serveur DHCP pirate n'a été branché.

```
SW1#show ip dhcp snooping binding
MacAddress          IpAddress        Lease(sec)  Type           VLAN  Interface
00:50:79:66:68:04   192.168.10.100   86249       dhcp-snooping   10    GigabitEthernet0/1
```

### DAI

PC1 prend l'adresse 192.168.10.50, que R1 ne lui a pas donnée.

```
%SW_DAI-4-DHCP_SNOOPING_DENY: 1 Invalid ARPs (Req) on Gi0/1, vlan 10.([0050.7966.6804/192.168.10.50/...])

PC1> ping 192.168.10.101 -c 3
host (192.168.10.101) not reachable
```

SW1 compte 6 messages ARP rejetés dans le VLAN 10. Après un nouveau `ip dhcp`, PC1 joint PC3 et PC2 à 3 sur 3.

### Root guard (23/12/2026)

SW1 prend la priorité 0 dans le VLAN 10, meilleure que celle de SW2.

```
%SPANTREE-2-ROOTGUARD_BLOCK: Root guard blocking port GigabitEthernet0/0 on VLAN0010.

SW2#show spanning-tree inconsistentports
VLAN0010             GigabitEthernet0/0       Root Inconsistent
```

SW2 reste racine et bloque le trunk pour le VLAN 10 : PC1 ne joint plus PC3. SW1 reprend ensuite la priorité 8192. Le port se rouvre seul (`ROOTGUARD_UNBLOCK`), sans `shutdown`, moins de 30 secondes plus tard, puis repasse par les états d'écoute et d'apprentissage. PC1 et PC3 joignent à nouveau tout le monde à 3 sur 3.

### Trafic normal, toutes protections actives

| De | Vers | Résultat | TTL |
|---|---|---|---|
| PC1 | PC3, même VLAN | 3 sur 3 | 64 |
| PC1 | PC2, autre VLAN | 3 sur 3 | 63 |
| PC1 | PC4, autre VLAN | 3 sur 3 | 63 |
| PC3 | PC4, autre VLAN | 3 sur 3 | 63 |

### Import du fichier `.unl`

Une copie du lab, importée sous un autre identifiant et démarrée à neuf, retrouve les configs de SW1 et SW2 à l'identique. PC1 et PC3 obtiennent une adresse et joignent PC2 et PC4. L'import prend quelques minutes au premier démarrage : ne pas ouvrir les consoles des switches pendant ce temps.

## Au démarrage du lab

- La table de DHCP snooping est en mémoire vive. Elle est vide après un redémarrage des switches.
- Les PC démarrent plus vite que les switches, donc leur première demande DHCP peut échouer. Il faut alors taper `ip dhcp` dans la console de PC1 et de PC3. Cela remplit aussi la table.
- R1 (Dynamips) relit à chaque démarrage le `startup-config` de son dossier sur EVE-NG. Un `write memory` tapé dans R1 ne suffit donc pas : il faut aussi mettre à jour ce fichier et la config du `.unl`.
- Après un arrêt du lab, attendre une à deux minutes avant de le relancer si des consoles étaient ouvertes. Sinon un PC peut refuser de démarrer (`Address already in use` dans son `wrapper.txt`), le port de sa console n'étant pas encore libéré.

## Limites

- Une adresse MAC se copie. Port-security limite les branchements, mais n'authentifie personne : c'est le rôle de 802.1X.
- Root guard est posé sur le seul lien entre les deux switches. Si on ajoute un troisième switch avec des liens redondants, il faudra revoir sa place : SW1 doit pouvoir devenir racine si SW2 tombe.
- R1 laisse encore passer tout le trafic entre les VLAN. Les ACL viennent au Lab 4.
- La console n'a pas de mot de passe et le serveur HTTP est actif. L'administration est traitée au Lab 4.
