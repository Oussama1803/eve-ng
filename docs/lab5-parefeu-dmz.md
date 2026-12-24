# Lab 5 : pare-feu à états et DMZ

Fichier : `labs/Lab5-Parefeu-DMZ.unl`. Configs : `configs/lab5/`.

Les ACL du Lab 4 regardent chaque paquet séparément et oublient tout ensuite. Ce lab ajoute un pare-feu qui retient les connexions, un serveur web public dans une DMZ et un Internet simulé.

## L'idée

Une école a un portail (le pare-feu), un hall d'accueil (la DMZ) et des salles de classe (le réseau interne). Un visiteur peut entrer dans le hall. Il ne peut pas aller dans les salles, même s'il est déjà dans le hall. Un élève qui sort est noté par le gardien, qui le laisse donc rentrer.

## Topologie

```mermaid
graph LR
  LAN["Lab 4 : SW1, SW2, VLAN 10 à 99"] --- R1
  R1 ---|"10.255.0.0/30, zone LAN"| FW["FW, c3725"]
  FW ---|"172.16.50.0/24, zone DMZ"| WEB["WEB, .10"]
  FW ---|"203.0.113.0/24, zone WAN"| ISP
  ISP ---|"198.51.100.0/24"| EXT["EXT, .66"]
```

FW est un c3725 avec le pare-feu par zones d'IOS (ZBF). Une OPNsense était prévue au départ : le c3725 suffit pour apprendre les zones, les états et le NAT, sans télécharger d'image et avec beaucoup moins de mémoire. WEB est un c3725 sans routage dont le serveur HTTP est actif.

## Matrice de flux

Tout ce qui n'est pas autorisé ici est refusé et journalisé.

| Source | Destination | Autorisé |
|---|---|---|
| USERS, GUEST | Internet | HTTP, HTTPS, DNS, ICMP, avec PAT vers 203.0.113.2 |
| USERS | DMZ | HTTP, HTTPS vers WEB |
| ADMIN | DMZ | SSH et ping |
| ADMIN | FW | SSH et ping |
| Internet | WEB | HTTP, HTTPS sur 203.0.113.10 |
| Internet | LAN et FW | rien |
| DMZ | LAN, Internet et FW | rien |
| FW | toutes les zones | ICMP, pour le diagnostic |

## Comment se lit la configuration

ZBF empile quatre objets :

1. `class-map type inspect` : **quel trafic** ? Avec `match-all`, il faut la bonne adresse **et** le bon service.
2. `policy-map type inspect` : **que faire** ? `inspect` autorise et suit la connexion, `drop log` refuse et le note.
3. `zone security` : **quelles interfaces** ont le même niveau de confiance.
4. `zone-pair` : **dans quel sens**. LAN vers WAN et WAN vers LAN sont deux paires différentes.

La réponse d'une connexion inspectée revient sans règle : FW la reconnaît dans sa table.

La zone `self` est le pare-feu lui-même. **Sans paire vers `self`, tout trafic vers le pare-feu est accepté**, à l'inverse des autres zones. C'est pourquoi LAN-SELF, WAN-SELF et DMZ-SELF existent.

La règle WAN-WEB cite 172.16.50.10 et non 203.0.113.10 : pour un paquet qui arrive de l'extérieur, le NAT a lieu avant l'inspection.

Le paramètre `LIMITES` borne le nombre de connexions à moitié ouvertes, ce qui réduit l'effet d'une inondation de SYN. Cette limite n'a pas été testée.

### Changements sur R1

- Fa0/1 devient le lien vers FW, avec une route par défaut.
- `TRANSIT-IN` refuse, en venant de FW, une source 192.168.0.0/16 : ces adresses sont derrière R1, un tel paquet est usurpé.
- GUEST-IN refuse le lien de transit et la DMZ, comme prévu à la fin du Lab 4.

## Tests

Refaits le 23/12/2026 après une remise à zéro complète du lab.

| Test | Résultat |
|---|---|
| PC1 vers EXT, TCP 80 | passe, traduit en 203.0.113.2 |
| GUEST vers EXT, TCP 80 | passe |
| PC1 vers EXT, UDP 53 et ping | passent |
| PC1 vers EXT, TCP 22 | bloqué par FW |
| PC2 vers EXT, TCP 80 | bloqué par R1, ICMP code 13 |
| PC1 vers WEB, TCP 80 | passe |
| PC1 vers WEB, TCP 22 et ping | bloqués par FW |
| GUEST vers WEB, FW et PC2 | bloqués par R1 |
| EXT vers 203.0.113.10, TCP 80 | passe |
| EXT vers 203.0.113.10, TCP 22 | bloqué |
| EXT vers FW, ping et TCP 22 | bloqués |
| ISP vers PC1, avec une route ajoutée exprès | bloqué par WAN-LAN |
| WEB vers PC2, ADMIN, ISP et FW | tout est bloqué |
| ADMIN vers FW, SSH et ping | passent |
| ADMIN vers WEB, ping | passe |
| ADMIN vers EXT, ping | bloqué par R1 |

La requête HTTP d'ISP vers 203.0.113.10 reçoit une vraie réponse de WEB : `401 Unauthorized`, `Server: cisco-IOS`. Le NAT et le service fonctionnent donc de bout en bout.

Test ISP vers PC1 : sans route vers 192.168.0.0/16, le blocage viendrait du routage et ne prouverait rien sur le pare-feu. La route a été ajoutée le temps du test, le compteur de WAN-LAN a monté, puis elle a été retirée.

Ces tests se rejouent avec `scripts/eve/run_matrix.py` ([Lab 8](lab8-audit-automatisation.md)) : UDP 53 et le ping compris. Le test de la route ajoutée sur ISP reste manuel, car il change une configuration.

## Ce qui ne marche pas ou n'est pas testé

- **Connexion SSH complète** : non testée dans ce lab, réussie au [Lab 7](lab7-soc-ids.md#connexion-ssh-complète) avec la même configuration d'accès. Le compte est à créer (voir plus bas).
- **HTTPS vers WEB** : publié, mais WEB n'écoute que sur le port 80.
- **Premier test après un démarrage** : il peut expirer, le temps de la résolution ARP. Il faut le refaire avant de conclure.

## Le premier paquet perdu : une panne résolue

**Constat.** PC1 ne pouvait pas faire de ping vers Internet, alors que le web et le DNS passaient. Les connexions web mettaient toujours une seconde de trop.

**Fausses pistes.** La règle du pare-feu, puis un défaut de VPCS. Un ping envoyé par R1 passait à 3 sur 4, ce qui semblait accuser VPCS.

**Mesure décisive.** Des pings fabriqués, où un seul champ change à la fois. Aucun champ ne comptait : le premier paquet de chaque nouveau flux était perdu, les suivants passaient.

| Configuration de FW | Nouveau flux à chaque ping | Même flux |
|---|---|---|
| au départ | 0 sur 4 | 3 sur 4 |
| sans CEF | 4 sur 4 | 4 sur 4 |
| sans NAT, avec pare-feu | 4 sur 4 | 4 sur 4 |
| NAT, sans pare-feu | 0 sur 4 | 3 sur 4 |

**Cause.** Sur cette image IOS virtuelle, NAT et CEF ensemble perdent le paquet qui crée la traduction. VPCS change d'identifiant ICMP à chaque ping, donc chaque ping était un « premier paquet ». TCP, lui, renvoyait son SYN après une seconde.

**Correction.** `no ip cef` sur FW. PC1 joint Internet, 3 pings sur 3. CEF est la commutation rapide de Cisco : on ne la coupe pas en production, on met l'IOS à jour.

## Après un démarrage

1. Attendre environ deux minutes.
2. Sur SW1 et SW2, si `Vlan99` est `down` : `interface Vlan99`, `shutdown`, `no shutdown`.
3. Sur PC1, PC3, GUEST et VOICE : `ip dhcp`.
4. Sur FW, après un `wipe` seulement, recréer la clé SSH et un compte. Choisis toi-même le mot de passe :

```
configure terminal
crypto key generate rsa general-keys modulus 2048
username admin privilege 15 secret MOT-DE-PASSE
end
write memory
```

Puis, depuis ADMIN : `ssh -l admin 10.255.0.1`.

## Dépannage

| Commande | Question |
|---|---|
| `show zone security` | l'interface est-elle dans la bonne zone ? |
| `show zone-pair security` | une politique existe-t-elle dans ce sens ? |
| `show policy-map type inspect zone-pair LAN-WAN` | quelle classe compte les paquets ? |
| `show policy-map type inspect zone-pair sessions` | la session est-elle créée ? |
| `show ip nat translations` | l'adresse est-elle traduite ? |
| `show logging` | quel refus vient d'arriver ? |

Une interface sans zone ne communique avec aucune interface placée dans une zone. C'est l'oubli le plus courant quand on ajoute un lien.

## Équivalent Huawei USG

Syntaxe **non exécutée** : aucune image Huawei n'est disponible ici.

```
firewall zone trust
 add interface GigabitEthernet1/0/0
firewall zone untrust
 add interface GigabitEthernet1/0/1
firewall zone dmz
 add interface GigabitEthernet1/0/2
#
security-policy
 rule name USERS-INTERNET
  source-zone trust
  destination-zone untrust
  source-address 192.168.10.0 mask 255.255.255.0
  service http https dns icmp
  action permit
 rule name INTERNET-WEB
  source-zone untrust
  destination-zone dmz
  destination-address 172.16.50.10 mask 255.255.255.255
  service http https
  action permit
#
nat-policy
 rule name USERS-PAT
  source-zone trust
  destination-zone untrust
  source-address 192.168.10.0 mask 255.255.255.0
  action source-nat easy-ip
#
nat server WEB protocol tcp global 203.0.113.10 www inside 172.16.50.10 www
```

| Cisco ZBF | Huawei USG |
|---|---|
| zone LAN, WAN, DMZ | trust, untrust, dmz |
| zone self, ouverte par défaut | zone local ; accès d'administration aussi réglé par `service-manage` sur l'interface |
| zone-pair, class-map et policy-map | une règle de `security-policy` |
| PAT `overload` | `easy-ip` |
| `show policy-map type inspect zone-pair sessions` | `display firewall session table` |
