# Formation réseau

Un parcours des bases au niveau ingénieur. Chaque chapitre suit le même ordre : l'idée en mots simples, le fonctionnement réel, la configuration dans les labs du dépôt, le dépannage, puis des exercices corrigés.

| # | Chapitre | Pratique dans le dépôt |
|---|---|---|
| 1 | [Modèles OSI et TCP/IP, trajet d'un paquet](01-modeles.md) | Lab 1, Wireshark |
| 2 | [IPv4 et découpage en sous-réseaux](02-ipv4-subnetting.md) | plan d'adressage |
| 3 | [Commutation, VLAN, trunk, STP](03-commutation.md) | Labs 2 et 3 |
| 4 | [Routage, OSPF, BGP](04-routage.md) | Labs 2 et 6 |
| 5 | [DHCP, DNS, NAT](05-services.md) | Labs 3, 4 et 5 |
| 6 | [ACL, pare-feu, VPN](06-securite.md) | Labs 4, 5 et 6 |
| 7 | [Méthode de dépannage](07-depannage.md) | pannes réelles du projet |
| 8 | [SOC : surveiller le réseau](08-soc.md) | Lab 7 |

Ensuite : [comparatif Cisco / Huawei VRP](../huawei/cisco-vrp.md), [certifications Huawei](../huawei/certifications.md), [questions d'entretien](../entretien/questions.md) et [scénarios](../entretien/scenarios.md).

## Comment travailler

1. Lire le chapitre une fois sans rien taper.
2. Démarrer le lab indiqué et retrouver chaque notion avec une commande `show`.
3. **Casser une chose, une seule**, puis la retrouver sans regarder la solution.
4. Expliquer la notion à voix haute en deux minutes, sans notes. Si ça bloque, c'est là qu'il faut relire.

## Plan sur huit semaines

| Semaine | Sujet | Objectif vérifiable |
|---|---|---|
| 1 | Chapitres 1 et 2 | découper un /24 en sous-réseaux de tailles différentes en moins de 5 minutes |
| 2 | Chapitre 3 | refaire le Lab 2 depuis zéro sans la documentation |
| 3 | Lab 3 | provoquer puis expliquer chaque blocage de niveau 2 |
| 4 | Chapitre 4, OSPF | expliquer les états d'un voisinage OSPF et réparer trois pannes |
| 5 | Chapitre 4, BGP et chapitre 5 | dérouler le choix du meilleur chemin BGP |
| 6 | Chapitre 6, Labs 4 et 5 | écrire une matrice de flux et la traduire en règles |
| 7 | Lab 6, VPN | reconnaître une panne IKE phase 1, phase 2 ou routage |
| 8 | Chapitre 7 et entretien | résoudre les scénarios à voix haute |

## Si l'entretien est demain

Dans l'ordre : le trajet d'un paquet (chapitre 1), le [calcul rapide de sous-réseaux](02-ipv4-subnetting.md#méthode-rapide), VLAN et STP (chapitre 3), OSPF (chapitre 4), puis la partie [différences qui piègent](../huawei/cisco-vrp.md#différences-qui-piègent) de VRP.
