# Réviser le projet en une heure

À lire au réveil, dans l'ordre. Chaque bloc a une question à laquelle tu dois répondre **à voix haute** avant d'ouvrir la réponse.

## Le projet en une phrase

Un réseau d'entreprise virtuel, construit étape par étape : on le **découpe**, on le **protège**, on le **relie** à une agence, on le **surveille** et on **vérifie** automatiquement qu'il fait ce qui est prévu.

## La carte (5 minutes)

Pense à une école.

| Dans l'école | Dans le réseau | Lab |
|---|---|---|
| les classes séparées | VLAN 10 USERS, 20 SERVERS, 30 VOICE, 40 GUEST, 99 MGMT | 2, 4 |
| le couloir commun, avec des étiquettes sur les colis | trunk 802.1Q | 2 |
| le concierge qui passe d'une classe à l'autre | R1, routage entre VLAN | 2 |
| la liste des élèves à chaque porte | port-security, DHCP snooping, DAI | 3 |
| le règlement du concierge | ACL sur R1 | 4 |
| le portail et son gardien | FW, pare-feu à états | 5 |
| le hall d'accueil | DMZ avec le serveur web | 5 |
| la valise fermée vers l'autre école | VPN IPsec | 6 |
| les caméras et le registre | SOC : Suricata, journaux, NTP | 7 |
| l'inspecteur | audit et tests automatiques | 8 |

Dessine ce réseau de mémoire sur une feuille. Compare avec [l'architecture](architecture.md). C'est l'exercice le plus utile de la liste.

## Les sept idées à maîtriser (35 minutes)

**1. Pourquoi PC1 ne joint-il pas PC2 sans routeur ?**
<details><summary>Réponse</summary>

Ils sont dans deux VLAN, donc deux réseaux séparés. PC1 envoie à sa passerelle R1, qui route vers le VLAN 20. Preuve : le TTL passe de 64 à 63. [Chapitre 1](formation/01-modeles.md)
</details>

**2. À quoi servent port-security, DHCP snooping et DAI ?**
<details><summary>Réponse</summary>

Port-security : une seule MAC connue par port. DHCP snooping : seul le vrai serveur peut répondre, et il remplit une table IP, MAC, port. DAI : rejette une réponse ARP qui ne correspond pas à cette table. [Lab 3](lab3-l2-security.md)
</details>

**3. ACL ou pare-feu à états ?**
<details><summary>Réponse</summary>

L'ACL juge chaque paquet seul. Le pare-feu se souvient de la connexion et laisse revenir la réponse. R1 filtre entre VLAN avec des ACL, FW filtre avec les zones. [Lab 5](lab5-parefeu-dmz.md)
</details>

**4. Pourquoi une DMZ ?**
<details><summary>Réponse</summary>

Le serveur public peut être compromis. Depuis la DMZ, il ne joint ni le LAN, ni Internet, ni le pare-feu : testé.
</details>

**5. Comment le siège et l'agence se parlent-ils ?**
<details><summary>Réponse</summary>

BGP rend les adresses publiques joignables. IKE authentifie, ESP chiffre un tunnel GRE. OSPF échange les réseaux internes dedans. L'opérateur ne voit que de l'ESP. [Lab 6](lab6-ospf-bgp-ipsec.md)
</details>

**6. Que fait le SOC ?**
<details><summary>Réponse</summary>

Suricata reçoit une copie du trunk et signale ce qui sort de la politique. Les équipements envoient leurs refus par syslog. NTP met tout à la même heure pour pouvoir comparer. [Lab 7](lab7-soc-ids.md)
</details>

**7. Comment sais-tu que ça marche ?**
<details><summary>Réponse</summary>

Un script rejoue les flux autorisés et bloqués. Un blocage ne compte que si un flux témoin passe depuis la même machine. Un autre script audite les configurations. [Lab 8](lab8-audit-automatisation.md)
</details>

## Côté Huawei (10 minutes)

Lis les [huit différences qui piègent](huawei/cisco-vrp.md#différences-qui-piègent). Retiens au minimum : `display`, `undo`, `system-view` ; OSPF 10 et statique 60 ; une `traffic-filter` laisse passer ce qui n'est pas refusé ; zones local 100, trust 85, dmz 50, untrust 5.

## Répéter (10 minutes)

1. La présentation d'une minute, dans [questions.md](entretien/questions.md), avec **tes** mots.
2. Une panne racontée en quatre temps : constat, mesure, cause, leçon.
3. Les scénarios 1, 4 et 6 de [scenarios.md](entretien/scenarios.md).

## Rester honnête

- Tu n'as pas travaillé sur du matériel Huawei : tu as préparé les équivalents.
- Tout est virtuel, avec des images anciennes ; certains algorithmes ne vont plus en production.
- Si on demande comment le projet a été fait : tu as été assisté par un outil d'IA pour l'automatisation, une partie des configurations et la documentation. Ce qui compte est ce que tu sais expliquer et refaire.
