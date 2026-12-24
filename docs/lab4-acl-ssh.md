# Lab 4 : ACL et accès d'administration

Fichier : `labs/Lab4-ACL-SSH.unl`. Configs : `configs/lab4/`.

Le Lab 3 protégeait l'intérieur de chaque VLAN, mais R1 laissait tout passer d'un VLAN à l'autre. Ce lab filtre entre les VLAN et réserve l'administration à un seul poste.

## Topologie

```mermaid
graph TD
  R1["R1, routage, DHCP et ACL"] --- SW2
  SW2 --- SW1
  SW1 --- PC1["PC1, VLAN 10"]
  SW1 --- PC2["PC2, VLAN 20, .12"]
  SW1 --- GUEST["GUEST, VLAN 40"]
  SW1 --- VOICE["VOICE, VLAN 30"]
  SW2 --- PC3["PC3, VLAN 10"]
  SW2 --- PC4["PC4, VLAN 20, .14"]
  SW2 --- ADMIN["ADMIN, VLAN 99, .10"]
```

ADMIN est un routeur c3725 sans routage : les VPCS n'ont pas de client SSH. GUEST et VOICE prennent leur adresse par DHCP. Leurs ports ont les mêmes protections que ceux du Lab 3.

## Qui a le droit de faire quoi

Les ACL sont posées sur R1, en entrée de chaque sous-interface.

| ACL | Autorise | Refuse |
|---|---|---|
| USERS-IN | DHCP, ping de la passerelle, TCP 80 et 443 vers le VLAN 20 | le reste du réseau interne |
| SERVERS-IN | ping de la passerelle, réponses web vers le VLAN 10 | toute connexion ouverte par un serveur |
| VOICE-IN | DHCP, ping de la passerelle | le reste |
| GUEST-IN | DHCP, ping de la passerelle | tout le réseau interne |
| MGMT-IN | SSH de ADMIN vers R1, ping de la passerelle | le reste |

`established` laisse passer les paquets TCP avec ACK ou RST, donc les réponses. L'ACL ne suit pas les connexions : c'est la différence avec le pare-feu du Lab 5.

USERS-IN et GUEST-IN finissent par un `permit` vers les adresses hors 192.168.0.0/16. Il ne sert à rien aujourd'hui, il prépare l'accès à Internet. **Au Lab 5, il faudra aussi refuser à GUEST le lien 10.255.0.0/30 et la DMZ 172.16.50.0/24.**

## Administration

Sur R1, SW1 et SW2 :

```
ip ssh version 2
ip access-list standard ADMIN-ONLY
 permit host 192.168.99.10
 deny any log
line vty 0 4
 access-class ADMIN-ONLY in
 exec-timeout 5 0
 login local
 transport input ssh
no ip http server
```

`access-class` protège l'équipement lui-même. Il est nécessaire sur SW2 par exemple : SW1 est dans le même VLAN, donc son trafic ne passe pas par les ACL de R1.

DAI couvre aussi le VLAN 99. ADMIN a une adresse fixe, donc SW2 le connaît par une ARP ACL. CDP est coupé sur les ports des postes.

### À faire à la main après un import

La clé RSA et le compte ne sont pas dans les fichiers. La clé n'apparaît jamais dans `show running-config`, et le dépôt ne contient aucun mot de passe. Sur SW1 et SW2 (sur R1, sauter les lignes `interface Vlan99`) :

```
configure terminal
interface Vlan99
 shutdown
 no shutdown
exit
crypto key generate rsa general-keys modulus 2048
username admin privilege 15 secret MOT_DE_PASSE
end
write memory
```

Puis, depuis ADMIN : `ssh -l admin 192.168.99.1`, et de même pour .11 et .12.

## Tests (23/12/2026)

Le port 80 ou 22 est testé avec `ping -P 6 -p PORT` : un VPCS répond sur n'importe quel port TCP, ce n'est pas un vrai serveur web.

| De | Vers | Avant les ACL | Avec les ACL |
|---|---|---|---|
| PC1 | PC2, TCP 80 | passe | **passe** |
| PC1 | PC2, TCP 22 | passe | bloqué |
| PC1 | PC2, ping | passe | bloqué |
| PC1 | R1 192.168.99.1, TCP 22 | refusé par `access-class` | bloqué par USERS-IN |
| GUEST | PC2, ping, TCP 80 et 22 | passe | bloqué |
| GUEST | PC1, ping | passe | bloqué |
| VOICE | PC2, ping | passe | bloqué |
| PC2 | PC1 et ADMIN, ping | passe | bloqué |
| ADMIN | PC2, ping | non testé | bloqué |
| ADMIN | R1, SW1, SW2, TCP 22 | R1 : passe | **passe** |
| SW1 | SW2, TCP 22 | non testé | refusé par `access-class` |
| chaque poste testé | sa passerelle, ping | passe | **passe** |

R1 prévient l'expéditeur et écrit une ligne dans son journal :

```
GUEST> ping 192.168.20.12 -c 2
*192.168.40.1 icmp_seq=1 (ICMP type:3, code:13, Communication administratively prohibited)

%SEC-6-IPACCESSLOGP: list GUEST-IN denied tcp 192.168.40.100(48054) -> 192.168.20.12(80), 1 packet
```

Depuis SW1, dans le même VLAN que SW2 :

```
SW1#telnet 192.168.99.12 22
% Connection refused by remote host
```

Dans ce lab, la négociation SSH va jusqu'à la demande de mot de passe sur les trois équipements. La connexion complète a été réussie le 24/12/2026 au [Lab 7](lab7-soc-ids.md#connexion-ssh-complète), qui reprend les mêmes règles d'accès.

### Problèmes rencontrés

**Chiffrement.** SSH vers les switches échouait : `no matching cipher found`. Le client d'ADMIN (IOS 12.4) ne connaît que les chiffrements CBC, et les switches n'acceptent par défaut que CTR. `aes256-cbc` a été ajouté sur SW1 et SW2. C'est un compromis lié à l'âge du client : avec un poste moderne, il faut le retirer.

**Interface de gestion à terre après un import.** Au premier démarrage qui suit un import, `Vlan99` reste `down` sur SW1 et SW2, alors que le VLAN et les trunks sont actifs. Un `no shutdown` dans le fichier ne change rien. Il faut faire `shutdown` puis `no shutdown` une fois, et sauvegarder : testé sur SW1 et SW2, l'interface remonte ensuite seule à chaque redémarrage.

**R1 injoignable depuis ADMIN après un redémarrage.** EVE-NG donne une nouvelle adresse MAC à R1 à chaque démarrage. ADMIN gardait l'ancienne dans sa table ARP, valable 4 heures. R1 a maintenant une MAC fixe, `0200.0001.0001`. Après un nouveau redémarrage de R1, ADMIN le joint tout de suite.

### Lab effacé puis relancé depuis le fichier

Les nœuds ont été effacés et relancés depuis le `.unl`. Les configs de R1, SW1 et SW2 relues ensuite sont les mêmes que celles du dépôt, à une ligne CDP près sur les switches. Les tests du tableau ont été refaits depuis PC1, PC2, GUEST, VOICE et ADMIN, avec les mêmes résultats. Les clés RSA survivent à un redémarrage normal, pas à un effacement.

## Limites

- Les ACL sont sans état. Un paquet TCP forgé avec le bit ACK et le port source 80 passerait SERVERS-IN.
- R1 ne peut pas lancer de ping vers le VLAN 99 : MGMT-IN bloque la réponse. ADMIN peut tester R1, pas l'inverse.
- La console n'a pas de mot de passe. Dans une vraie salle, il en faut un.
- Les journaux restent sur chaque équipement. Un serveur Syslog et NTP seraient la suite logique.
- VOICE n'a pas de serveur de téléphonie, donc aucun flux voix n'est autorisé.
