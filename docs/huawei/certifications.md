# Certifications Huawei : réseau et sécurité

Données relevées le **23/12/2026** sur [Huawei Talent](https://e.huawei.com/en/talent/cert/#/careerCert). Les prix et versions changent : revérifier avant de s'inscrire.

## Comment c'est organisé

Trois niveaux. **HCIA** : les bases. **HCIP** : le professionnel. **HCIE** : l'expert, avec une épreuve pratique.

- Les épreuves écrites passent par Pearson VUE.
- Un certificat est valable **3 ans**. On le prolonge en réussissant un examen du même niveau ou d'un niveau supérieur dans la filière.
- **Datacom** est la filière réseau : routage, commutation, campus. Elle a remplacé l'ancien nom « Routing & Switching ».

## Examens

Durée de 90 minutes et seuil de 600 sur 1000 pour toutes les épreuves écrites ci-dessous.

| Certification | Version | Code | Prix | Langues |
|---|---|---|---|---|
| HCIA-Datacom | V2.0 | H12-811 | 200 USD | anglais |
| HCIP-Datacom-Advanced Routing & Switching Technology | V1.0 | H12-821 **et** H12-831 | 300 et 180 USD | chinois, anglais, japonais |
| HCIE-Datacom, écrit | V2.0 | H12-891 | 300 USD | anglais |
| HCIE-Datacom, pratique (8 h, 80/100) | V2.0 | H12-892 | 1200 USD | anglais |
| HCIA-Security | V4.0 | H12-711 | 200 USD | chinois, anglais, **français** |
| HCIP-Security | V4.0 | H12-725 | 300 USD | chinois, anglais |

Aucune **HCIE-Security** ne figure sur la liste officielle à cette date. Des sites tiers la citent encore : ne pas s'y fier.

Autres filières visibles : HCIP-Datacom-Campus Network Planning and Deployment V1.5, HCIP et HCIE Data Center Network, HCIP et HCIE WLAN.

Questions possibles : choix unique, choix multiple, vrai ou faux, réponse courte, glisser-déposer.

## Programmes

### HCIA-Datacom V2.0

Prérequis : savoir utiliser un PC. Formation officielle de 10 jours.

| Thème | Dans ce dépôt |
|---|---|
| Modèles, Ethernet, VLAN, STP et RSTP, agrégation | [chapitre 1](../formation/01-modeles.md), [chapitre 3](../formation/03-commutation.md), Labs 1 à 3 |
| IPv4, sous-réseaux, DHCP, NAT | [chapitre 2](../formation/02-ipv4-subnetting.md), [chapitre 5](../formation/05-services.md) |
| Routage statique, OSPF, IPv6 | [chapitre 4](../formation/04-routage.md), Lab 6 ; IPv6 seulement en bref |
| ACL, AAA, SSH | [chapitre 6](../formation/06-securite.md), Lab 4 |
| WLAN, SNMP, NETCONF, RESTCONF, Python | **non couvert**, sauf l'automatisation du Lab 8 |

### HCIA-Security V4.0

Prérequis : bases de TCP/IP, du routage et de la commutation.

| Thème | Dans ce dépôt |
|---|---|
| Menaces, politiques de pare-feu, NAT | chapitres 5 et 6, Lab 5 |
| VPN IPsec | chapitre 6, Lab 6 |
| Haute disponibilité du pare-feu | théorie, [questions d'entretien](../entretien/questions.md) |
| AAA, authentification des utilisateurs | bases seulement |
| IPS, antivirus | bases seulement, Lab 7 non réalisé |
| Chiffrement, hash, PKI | bases seulement |

### HCIP-Security V4.0

Poids officiels de l'examen :

| Thème | Poids |
|---|---|
| Contrôle d'accès au réseau (NAC) | 15 % |
| VPN IPsec | 13 % |
| Attaques et défense | 12 % |
| Filtrage de contenu | 12 % |
| Défense contre les vulnérabilités et tests d'intrusion | 10 % |
| VPN SSL | 9 % |
| Haute disponibilité | 7 % |
| Systèmes virtuels | 6 % |
| Choix intelligent du lien de sortie | 6 % |
| Gestion du trafic | 5 % |
| Réponse à incident | 5 % |

### HCIP-Datacom-Advanced Routing & Switching

OSPF et IS-IS avancés, BGP avancé et route reflectors, routage IPv6, Super-VLAN, MUX-VLAN, QinQ, sécurité de commutation, MPLS et VPN MPLS, dépannage, migration. Il faut connaître le cours HCIP-Datacom-Core Technology.

## Gratuit ou payant

| Gratuit | Payant |
|---|---|
| Pages, programmes et poids des examens | Chaque passage d'examen |
| Supports PDF, guides de labs, examens blancs et cours en ligne affichés sur les pages officielles ; certains demandent un compte Huawei, gratuit | Formation en classe chez un partenaire agréé (HALP) |
| Documentation produits sur [support.huawei.com](https://support.huawei.com/enterprise/en/index.html) ; certains téléchargements sont restreints | |

- **Huawei ICT Academy** : programme avec les écoles. Des campagnes ont offert des bons d'examen à des étudiants, mais les pages trouvées datent de 2021 et 2022. À demander à l'ESI, sans compter dessus.
- **eNSP Pro**, le simulateur officiel : [présentation](https://info.support.huawei.com/info-finder/encyclopedia/en/eNSP+Pro.html). Son [téléchargement](https://support.huawei.com/enterprise/br/enterprise-professional-services/ensp-pro-pid-260215817) est réservé à certains partenaires certifiés. Un simple compte ne suffit donc pas, d'après cette page.
- Éviter les sites de « dumps » : ils violent les règles d'examen et se trompent souvent.

## Parcours conseillé

1. **HCIA-Datacom** : la base demandée pour un poste réseau. La plus grande partie du programme est déjà pratiquée ici, côté Cisco.
2. **HCIA-Security** : proche des Labs 4 à 6, et passable en français.
3. **HCIP-Security** pour la sécurité, ou **HCIP-Datacom** pour le réseau, une fois en poste.

Avant le premier examen : lire les supports officiels, combler WLAN, IPv6 et automatisation, puis faire l'examen blanc.

En entretien, dire simplement : « Je n'ai pas encore de certification Huawei. J'ai monté les labs sur Cisco et préparé les équivalents VRP ; HCIA-Datacom est la première que je viserais. » C'est vrai et vérifiable.
