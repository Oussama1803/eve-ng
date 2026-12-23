# Questions d'entretien : réseau et sécurité réseau

Répondre en trois temps : **la définition en une phrase, le fonctionnement, un exemple de tes labs**. Puis s'arrêter. Si tu ne sais pas : « Je ne l'ai pas pratiqué. Voici comment je chercherais. »

## Parler du projet

**Présentez votre projet en une minute.**
> J'ai monté un réseau d'entreprise dans EVE-NG, étape par étape. D'abord des VLAN et le routage entre eux, puis la sécurité de niveau 2, des ACL et un VLAN d'administration. J'ai ajouté un pare-feu à zones avec une DMZ, et un second lab relie un siège et une agence avec OSPF, BGP et un VPN IPsec. Pour chaque règle, je teste un flux autorisé et un flux bloqué, et un script rejoue ces tests.

N'annonce que ce que tu peux expliquer. Relis le Lab 5 et le Lab 6 avant de les citer, et dis franchement que tu as été aidé pour l'automatisation et la documentation si on te le demande.

**Quelle panne vous a le plus appris ?**
> Après un redémarrage, mon poste d'administration ne joignait plus le routeur, alors qu'un switch y arrivait. Sa table ARP avait encore l'ancienne adresse MAC. J'ai fixé la MAC du routeur virtuel. Depuis, je vérifie que l'entrée ARP est présente, mais aussi qu'elle est juste.

**Racontez une panne difficile.**
> Un poste ne pouvait pas faire de ping vers Internet, alors que le web passait avec une seconde de retard. J'ai d'abord soupçonné la règle, puis le simulateur. En changeant une seule chose à la fois, on a vu que seul le premier paquet de chaque flux était perdu, et seulement quand le NAT et CEF étaient actifs ensemble. La leçon : ne pas s'arrêter à la première explication plausible.

**Que changeriez-vous pour la production ?**
> Un cœur redondant avec VRRP et agrégation de liens, un vrai pare-feu en haute disponibilité, RADIUS ou TACACS+ avec 802.1X, un serveur de journaux et NTP, et IKEv2 avec des algorithmes actuels.

**Avez-vous travaillé sur du Huawei ?**
> Pas encore sur un équipement réel. J'ai travaillé sur Cisco et préparé les équivalents VRP. Je connais les différences qui comptent, comme la préférence d'OSPF à 10 et le comportement par défaut d'une ACL dans une traffic-filter.

## Bases

**Que se passe-t-il quand on tape une URL ?** DNS donne l'adresse. Le poste voit qu'elle est hors de son réseau et cherche la MAC de sa passerelle par ARP. TCP ouvre la connexion, TLS négocie les clés, puis HTTP demande la page. Sur le chemin : switch, routeur, NAT et pare-feu.

**Différence entre switch et routeur ?** Le switch transmet des trames selon les MAC dans un même réseau. Le routeur transmet des paquets selon les IP entre réseaux et arrête les broadcasts.

**TCP ou UDP ?** TCP garantit la livraison et l'ordre. UDP n'a pas de connexion : moins de délai, pour la voix ou le DNS.

**À quoi sert le TTL ?** Chaque routeur le baisse de 1. À 0, le paquet est détruit : une boucle de routage ne dure pas. Traceroute s'en sert.

**Combien de machines dans un /26 ?** 62.

**Pourquoi ARP est-il un risque ?** Il n'authentifie rien : une machine peut répondre à la place d'une autre. Protection : DAI avec DHCP snooping.

## Commutation

**Qu'est-ce qu'un VLAN et pourquoi ?** Un domaine de broadcast séparé sur le même matériel. Il réduit les broadcasts et permet de filtrer entre groupes. Seul, il ne filtre rien dès qu'un routeur relie les VLAN.

**Access et trunk ?** Access : un VLAN, sans étiquette, pour un poste. Trunk : plusieurs VLAN avec étiquette 802.1Q, entre équipements.

**Pourquoi changer le VLAN natif ?** Il circule sans étiquette. S'il est le même que celui des postes, une trame doublement étiquetée peut atteindre un autre VLAN. J'utilise un VLAN 999 vide.

**Comment STP choisit-il la racine ?** Plus petite priorité, puis plus petite MAC. On la choisit soi-même avec une priorité basse.

**STP et RSTP ?** RSTP converge en général en moins de deux secondes, avec une négociation entre voisins et des ports alternate et backup. STP attend ses temporisateurs, 30 à 50 secondes.

**BPDU guard et root guard ?** BPDU guard ferme un port de poste qui reçoit un BPDU. Root guard bloque seulement un voisin qui veut devenir racine, tant qu'il insiste.

**Pourquoi LACP plutôt qu'une agrégation statique ?** LACP vérifie que l'autre côté est d'accord et détecte une erreur de câblage.

## Routage

**Comment un routeur choisit-il une route ?** Préfixe le plus long, puis distance administrative, puis métrique.

**Expliquez OSPF.** Protocole à état de liens. Les voisins échangent des LSA, chacun a la même base et calcule le plus court chemin avec Dijkstra. Les aires limitent la taille de la base.

**Conditions pour être voisins ?** Même aire, même sous-réseau, mêmes timers, même authentification, même type d'aire, router-id différents. La MTU doit aussi correspondre pour atteindre FULL.

**À quoi sert le DR ?** À réduire le nombre d'adjacences sur un segment partagé. Tous échangent avec lui au lieu de tous avec tous.

**Pourquoi l'aire 0 ?** Les routes entre aires passent par elle, ce qui évite les boucles entre aires.

**OSPF ou BGP ?** OSPF pour l'interne : rapide, choisit au coût. BGP entre organisations : choisit selon une politique et supporte un très grand nombre de routes.

**Citez l'ordre de choix BGP.** Sur Cisco : weight, local preference, route locale, AS path, origin, MED, eBGP avant iBGP, coût vers le next-hop. Sur Huawei, `PrefVal` joue le rôle de weight.

**Une session BGP reste en Active ?** Le TCP 179 n'aboutit pas : adresse ou AS du voisin, route, ACL, mot de passe, TTL.

## Services

**Décrivez DHCP.** Discover, Offer, Request, Ack. À travers un routeur, il faut un relais.

**NAT et PAT ?** Le NAT change l'adresse. Le PAT change aussi le port, et permet à beaucoup de postes de partager une IP publique.

**Le NAT protège-t-il ?** Non, c'est un effet secondaire. La protection vient de la politique du pare-feu.

## Sécurité

**ACL et pare-feu à états ?** L'ACL juge chaque paquet seul. Le pare-feu retient la connexion et n'accepte une réponse que si elle correspond à une demande.

**Pourquoi une DMZ ?** Un serveur public est exposé. Dans une DMZ, sa compromission ne donne pas accès au LAN. J'ai testé ce sens : le serveur web ne peut joindre ni le LAN, ni Internet, ni le pare-feu.

**Zones d'un pare-feu Huawei ?** local 100, trust 85, dmz 50, untrust 5. Le trafic entre zones est refusé sans règle qui l'autorise.

**Pourquoi la règle vers un serveur publié cite-t-elle son adresse privée ?** Le NAT de destination est appliqué avant la vérification de la politique.

**Expliquez IPsec.** Phase 1 : IKE authentifie les deux côtés et crée un canal protégé. Phase 2 : négociation des clés d'ESP, qui chiffre les données. PFS ajoute un échange Diffie-Hellman à la phase 2.

**Pourquoi GRE sur IPsec ?** Pour transporter le multicast et donc un protocole de routage dynamique.

**IKEv1 et IKEv2 ?** IKEv2 a moins de messages, intègre NAT-T et la détection de panne, et résiste mieux aux abus. C'est le choix actuel.

**IPsec ou VPN SSL ?** IPsec relie surtout des sites, au niveau 3. Le VPN SSL sert aux utilisateurs distants, passe par TCP 443 et traverse facilement les réseaux.

**Haute disponibilité d'un pare-feu ?** Deux boîtiers, un actif et un en attente, ou les deux actifs. Ils partagent une adresse virtuelle et synchronisent leurs sessions, pour ne pas couper les connexions. Chez Huawei : HRP avec VGMP et VRRP.

**IDS et IPS ?** L'IDS observe une copie et alerte. L'IPS est sur le chemin et bloque, donc un faux positif peut couper un service.

**RADIUS et TACACS+ ?** RADIUS sert surtout aux accès réseau, sur UDP, et protège seulement le mot de passe. TACACS+ sert à l'administration, sur TCP, chiffre tout le contenu et autorise commande par commande.

**Comment limiter une inondation de SYN ?** Limiter les connexions à moitié ouvertes, utiliser les SYN cookies, filtrer en amont chez l'opérateur, ou passer par un service anti-DDoS.

**Durcir un équipement ?** SSH v2 seul, comptes individuels avec AAA, accès depuis le VLAN de gestion, services inutiles coupés, SNMPv3, journaux centralisés, NTP, ports libres éteints, mises à jour et sauvegardes.

**Comment surveillez-vous ce réseau ?** Un poste SOC reçoit une copie du trunk du routeur. Suricata compare le trafic à la politique, les équipements envoient leurs refus par syslog, et NTP donne une heure commune pour relier les deux.

**Une alerte arrive, que faites-vous ?** Je vérifie si elle est vraie avec une deuxième source, j'identifie la machine et l'étendue, je contiens si nécessaire, puis je documente.

**Faux positif ou faux négatif, lequel est le pire ?** Le faux négatif : l'incident passe inaperçu. Mais trop de faux positifs finissent par en créer, car l'équipe ne regarde plus.

**Où placer un IDS ?** Là où passe le trafic important : ici, le lien entre le switch et le routeur. Il ne voit pas ce qui reste dans un même VLAN sur un switch, ni le trafic d'Internet vers la DMZ.

## Culture Huawei

**Qu'est-ce que VRP ?** Le système d'exploitation réseau de Huawei, commun aux switches, routeurs et pare-feu.

**Gammes à connaître ?** CloudEngine pour les switches, NetEngine et AR pour les routeurs, HiSecEngine USG pour les pare-feu, AirEngine pour le Wi-Fi, iMaster NCE pour la gestion.

**VXLAN en deux phrases ?** Il transporte des trames Ethernet dans UDP, port 4789, avec 24 bits d'identifiant, soit environ 16 millions de réseaux. EVPN sur BGP distribue les adresses MAC et IP entre équipements.

## Questions à poser

- Quelles technologies l'équipe utilise-t-elle le plus au quotidien ?
- Le poste est-il plutôt tourné vers le déploiement, le support ou la conception ?
- Quelle certification conseillez-vous pendant les premiers mois ?
