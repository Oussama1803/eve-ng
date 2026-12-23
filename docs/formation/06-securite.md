# 6. ACL, pare-feu et VPN

## ACL

**L'idée** : un surveillant avec une liste. Il la lit du haut vers le bas et s'arrête à la première ligne qui correspond. Si personne ne correspond, sur Cisco, il refuse.

| | Standard | Étendue |
|---|---|---|
| Filtre sur | source | source, destination, protocole, ports |
| Placer | près de la destination | près de la source |
| Numéros Cisco | 1 à 99 | 100 à 199 |
| Numéros Huawei | 2000 à 2999 (basic) | 3000 à 3999 (advanced) |

Règles pratiques :

1. Le plus précis en haut.
2. Finir par un `deny ... log` visible, pour voir ce qui est refusé.
3. Ne pas oublier le DHCP, les protocoles de routage et le ping de diagnostic.
4. Une ACL sur une interface ne filtre pas le trafic **créé par** le routeur en sortie.

**Sans état** : l'ACL oublie tout entre deux paquets. Pour les réponses, le Lab 4 utilise `established` (ACK ou RST présent), ce qu'un paquet forgé peut imiter.

## Pare-feu à états

Il retient chaque connexion dans une **table de sessions** : adresses, ports, protocole, état TCP. Une réponse n'est acceptée que si une demande existe.

| Génération | Regarde |
|---|---|
| ACL | un paquet |
| À états | une connexion |
| NGFW | l'application, l'utilisateur, le contenu (IPS, antivirus, URL) |

### Zones

On range les interfaces par niveau de confiance, puis on écrit des règles **entre zones**.

| Zone Lab 5 | Équivalent Huawei USG | Priorité par défaut |
|---|---|---|
| LAN | trust | 85 |
| DMZ | dmz | 50 |
| WAN | untrust | 5 |
| self | local | 100 |

### Pourquoi une DMZ

Un serveur public sera attaqué. S'il est compromis, il ne doit pas donner accès au réseau interne. Trois sens à contrôler :

- Internet vers DMZ : seulement le service publié.
- LAN vers DMZ : ce qui est utile.
- **DMZ vers LAN : rien.** C'est cette règle qui fait la DMZ.

### Écrire une politique

Partir de la **matrice de flux** (source, destination, service, décision), jamais des commandes. Tester une ligne autorisée **et** une ligne refusée. Tout ce qui n'est pas dans la matrice est refusé.

## VPN IPsec

**L'idée** : deux bureaux s'envoient des colis par la poste. Avant, ils se mettent d'accord sur un coffre et une clé secrète (IKE). Ensuite, chaque colis voyage dans le coffre fermé (ESP).

### Les deux phases

| | Phase 1 (IKE SA) | Phase 2 (IPsec SA) |
|---|---|---|
| But | s'authentifier, créer un canal protégé | protéger les données |
| Paramètres | chiffrement, hash, groupe DH, authentification, durée | ESP, chiffrement, intégrité, PFS, trafic concerné |
| Port ou protocole | UDP 500, 4500 avec NAT | protocole 50 |
| État sain IKEv1 | `QM_IDLE` | compteurs encaps **et** decaps qui montent |

- **ESP** chiffre et authentifie. **AH** authentifie seulement et ne supporte pas le NAT.
- **Mode tunnel** : nouvel en-tête IP, entre deux passerelles. **Mode transport** : en-tête d'origine conservé, utilisé avec GRE.
- **PFS** : nouvelle clé Diffie-Hellman en phase 2. Une clé volée n'ouvre pas les autres sessions.
- **IKEv2** : moins de messages, NAT-T et détection de panne intégrés. C'est le choix actuel.

### Pourquoi GRE avec IPsec

IPsec seul, avec des crypto maps, ne transporte pas le multicast, donc pas OSPF. GRE crée une interface, IPsec chiffre GRE : le Lab 6 fait tourner OSPF dedans.

### Quels algorithmes

| | Lab 6 (IOS 12.4) | Aujourd'hui |
|---|---|---|
| IKE | v1 | v2 |
| Chiffrement | AES-256-CBC | AES-256-GCM |
| Intégrité | SHA-1 | SHA-256 ou plus |
| Diffie-Hellman | groupe 5 | 14 minimum, 19 ou 20 conseillés |
| Authentification | clé partagée | certificats |

Le lab apprend le mécanisme. Ses algorithmes ne conviennent pas à la production.

### Dépannage

1. Les deux adresses publiques se joignent-elles ?
2. Phase 1 : `show crypto isakmp sa`. `MM_NO_STATE` : UDP 500 bloqué ou politiques différentes. `MM_KEY_EXCH` : souvent la clé partagée.
3. Phase 2 : `show crypto ipsec sa`. Aucune SA : transform-set, PFS ou trafic différents.
4. `encaps` monte, `decaps` reste à 0 : le problème est en face, ou ESP est bloqué au retour.
5. SA correctes mais pas de trafic : routage ou NAT.

## Autres notions attendues

- **AAA** : authentification (qui), autorisation (quoi), traçabilité (quand). RADIUS chiffre seulement le mot de passe et sert aux accès réseau. TACACS+ chiffre tout et contrôle chaque commande.
- **802.1X** : le switch n'ouvre le port qu'après authentification auprès de RADIUS.
- **IDS** observe et alerte, **IPS** est sur le trajet et bloque.
- **Zero Trust** : la place dans le réseau ne donne aucun droit, chaque accès est vérifié.

## Exercices

1. Une ACL Cisco a une seule ligne : `deny tcp any any eq 23`. Que passe-t-il ?
2. Le même contenu dans une `traffic-filter` Huawei ?
3. Sur un pare-feu à états, faut-il une règle pour la réponse du serveur web ?
4. Le tunnel est `up/up`, OSPF aussi, le ping passe, un gros fichier bloque. Cause ?

<details><summary>Corrigé</summary>

1. Rien : le refus implicite bloque tout le reste.
2. Seul Telnet est bloqué : ce qui ne correspond à aucune règle est transmis.
3. Non, la session l'autorise.
4. La MTU. Régler `ip mtu` et `adjust-mss`.

</details>
