# 4. Routage, OSPF et BGP

## L'idée

Un routeur est un panneau à un carrefour. Il ne connaît pas toute la route : il sait seulement quelle sortie prendre. **OSPF**, ce sont les voisins d'une même ville qui se partagent un plan complet et calculent chacun le chemin le plus court. **BGP**, ce sont des pays qui s'annoncent leurs villes et choisissent leurs chemins selon leurs accords, pas selon la distance.

## Comment un routeur choisit

1. **Préfixe le plus long d'abord.** 10.1.1.0/24 gagne contre 10.1.0.0/16, quel que soit le protocole.
2. À préfixe égal : la **distance administrative** la plus petite (Huawei dit « préférence »).
3. À protocole égal : la **métrique** la plus petite.
4. Égalité complète : partage de charge (ECMP).

| Source | Cisco | Huawei VRP |
|---|---|---|
| Directement connecté | 0 | 0 |
| Statique | 1 | 60 |
| eBGP | 20 | 255 |
| OSPF interne | 110 | 10 |
| OSPF externe | 110 | 150 |
| IS-IS | 115 | 15 |
| RIP | 120 | 100 |
| iBGP | 200 | 255 |

Conséquence : avec une route statique et une route OSPF vers le même préfixe, **Cisco prend la statique et Huawei prend OSPF**.

## Route statique

```
ip route 0.0.0.0 0.0.0.0 203.0.113.1        ! route par défaut
ip route 192.168.0.0 255.255.0.0 10.255.0.2
ip route 0.0.0.0 0.0.0.0 198.51.100.1 250   ! secours, distance 250
```

Une route doit exister **dans les deux sens**. La moitié des pannes de routage sont des retours manquants.

## OSPF

### Fonctionnement

1. **Hello** vers 224.0.0.5 toutes les 10 s : les voisins se découvrent.
2. Ils échangent la liste puis le contenu de leurs annonces (**LSA**).
3. Tous les routeurs d'une aire ont la **même base** (LSDB).
4. Chacun lance l'algorithme de Dijkstra (SPF) et calcule ses chemins.

**États** : Down, Init, 2-Way, ExStart, Exchange, Loading, **Full**.

- Bloqué en **Init** : je le reçois, il ne me reçoit pas (ACL, multicast).
- Bloqué en **2-Way** : normal entre deux routeurs qui ne sont ni DR ni BDR.
- Bloqué en **ExStart/Exchange** : MTU différente, dans la grande majorité des cas.

**Pour être voisins, il faut le même** : numéro d'aire, sous-réseau et masque, timers hello et dead, authentification, type d'aire (stub ou non). Le **router-id doit être différent**. Le numéro de processus n'a pas besoin d'être identique.

### DR et BDR

Sur un réseau Ethernet partagé, chacun parlerait à tous. Un routeur élu (**DR**) centralise, un second (**BDR**) attend. Élection : plus grande priorité, puis plus grand router-id. Pas de préemption. Priorité 0 : jamais élu. Entre deux routeurs seulement, `ip ospf network point-to-point` évite l'élection : c'est ce que fait le Lab 6.

### Coût

Coût = bande passante de référence / bande passante du lien. La référence par défaut est 100 Mbit/s : un lien 100M, 1G et 10G ont tous un coût de 1. Il faut la relever partout : `auto-cost reference-bandwidth 10000` (Huawei : `bandwidth-reference 10000`).

### Aires et LSA

Toutes les aires touchent l'**aire 0**. Un routeur entre deux aires est un **ABR**, un routeur qui importe des routes externes est un **ASBR**.

| LSA | Créé par | Contenu |
|---|---|---|
| 1 Router | chaque routeur | ses liens |
| 2 Network | DR | les routeurs du segment |
| 3 Summary | ABR | réseaux d'une autre aire (`O IA`) |
| 4 ASBR summary | ABR | où est l'ASBR |
| 5 External | ASBR | routes importées (`O E1`, `O E2`) |
| 7 NSSA | ASBR dans une NSSA | converti en type 5 par l'ABR |

E2 (défaut) garde le même coût partout. E1 ajoute le coût interne.

### Sécurité

- `passive-interface default` : aucun hello vers les postes. Un PC ne peut pas devenir voisin.
- Authentification : MD5 au Lab 6, car cet IOS ancien ne fait pas mieux. Sur du matériel récent, HMAC-SHA-256.

## BGP

### Fonctionnement

BGP relie des **systèmes autonomes** (AS) par une session TCP 179 configurée à la main. eBGP entre deux AS, iBGP dans un même AS.

États : Idle, Connect, Active, OpenSent, OpenConfirm, **Established**. **Active est un mauvais signe** : le routeur essaie de se connecter sans y arriver.

### Meilleur chemin (Cisco)

1. Weight le plus grand (local au routeur, propre à Cisco)
2. **Local preference** la plus grande (décide la sortie, dans tout l'AS)
3. Route créée localement
4. **AS path** le plus court
5. Origin : IGP, puis EGP, puis incomplete
6. **MED** le plus petit (suggère l'entrée au voisin)
7. eBGP avant iBGP
8. Coût IGP le plus petit vers le next-hop
9. Départage : route la plus ancienne, puis plus petit router-id

Pour influencer la **sortie** : local preference. Pour influencer l'**entrée** : allonger son AS path, MED ou communautés.

### Points délicats

- iBGP ne réannonce pas à un autre voisin iBGP ce qu'il a appris en iBGP. Il faut un maillage complet ou un **route reflector**.
- Le next-hop eBGP ne change pas en iBGP : `next-hop-self`.
- `network` n'annonce un préfixe que s'il est **exactement** dans la table de routage. Le Lab 6 crée pour cela une route vers Null0.

### Sécuriser BGP

Le Lab 6 applique : mot de passe TCP MD5, `ttl-security hops 1` (refuse un voisin éloigné), liste de préfixes en entrée et en sortie, `maximum-prefix`. Sur Internet, on ajoute la validation **RPKI**. Sans filtre en sortie, un client peut réannoncer les routes d'un opérateur à un autre : une fuite de routes.

## Dépannage

| Étape | Cisco | Huawei |
|---|---|---|
| Table | `show ip route` | `display ip routing-table` |
| Voisins OSPF | `show ip ospf neighbor` | `display ospf peer brief` |
| Interface OSPF | `show ip ospf interface` | `display ospf interface` |
| Base | `show ip ospf database` | `display ospf lsdb` |
| Erreurs | `debug ip ospf adj` | `display ospf error` |
| Voisins BGP | `show ip bgp summary` | `display bgp peer` |
| Annonces | `show ip bgp neighbors X advertised-routes` | `display bgp routing-table peer X advertised-routes` |

## Exercices

1. Table : 10.0.0.0/8 par OSPF, 10.1.0.0/16 statique, 10.1.1.0/24 par RIP. Où va 10.1.1.5 ?
2. Deux voisins restent en ExStart. Première vérification ?
3. BGP est Established, mais le voisin ne reçoit pas mon préfixe. Trois causes ?
4. Pourquoi ne pas tout mettre dans l'aire 0 ?

<details><summary>Corrigé</summary>

1. Par RIP : le préfixe le plus long gagne avant la distance.
2. La MTU des deux interfaces.
3. Préfixe absent de la table (ou masque différent), filtre en sortie, filtre en entrée chez le voisin.
4. Dans une petite entreprise, c'est très bien. À grande échelle, chaque changement relance SPF partout ; les aires limitent cette zone et permettent de résumer.

</details>
