# Lab 6 : OSPF, BGP et VPN IPsec

Fichier : `labs/Lab6-OSPF-BGP-IPsec.unl`. Configs : `configs/lab6/`.

Le siège et une agence sont reliés par Internet. BGP rend leurs adresses publiques joignables, IPsec chiffre ce qui circule entre eux, et OSPF échange leurs réseaux internes dans le tunnel.

## L'idée

Deux écoles s'envoient des dossiers. La poste (l'opérateur, BGP) connaît les adresses des bâtiments mais pas le contenu. Les dossiers voyagent dans une valise fermée (IPsec). Dans la valise, les secrétaires s'échangent aussi le plan de leurs salles (OSPF), que la poste ne voit jamais.

## Topologie

```mermaid
graph LR
  PC1["PC1, 192.168.10.11"] --- R1
  SRV["SRV, 192.168.20.12"] --- R1
  R1 ---|"10.255.0.0/30, OSPF aire 0"| EDGE["EDGE, AS 64496"]
  EDGE ---|"203.0.113.0/24, eBGP"| ISP["ISP, AS 64500"]
  ISP ---|"192.0.2.0/24, eBGP"| BR["BR, AS 64497"]
  BR --- PCBR["PC-BR, 192.168.110.11"]
  EDGE -.-|"Tunnel0, 10.255.1.0/30, GRE sur IPsec"| BR
```

Les switches et le pare-feu du Lab 5 sont absents : le lab reste léger et se concentre sur le routage. EDGE prend la place de FW.

## Ce qui est configuré

| Élément | Choix | Pourquoi |
|---|---|---|
| OSPF | aire 0 au siège et dans le tunnel, aire 110 pour l'agence | montre une route inter-aire `O IA` |
| OSPF | `passive-interface default`, clé MD5 | aucun poste ne peut devenir voisin |
| BGP | /25 publics annoncés avec une route Null0 | `network` exige la route exacte |
| BGP | listes de préfixes dans les deux sens, `maximum-prefix 20` | arrête une fuite de routes |
| BGP | mot de passe TCP, `ttl-security hops 1` | refuse un voisin éloigné ou inconnu |
| IKE | v1, AES-256, SHA-1, groupe DH 5, clé partagée | le maximum de cet IOS 12.4 |
| IPsec | ESP AES-256 et SHA-1, mode transport, PFS groupe 5 | GRE fait déjà le tunnel |
| Tunnel | `ip mtu 1400`, `adjust-mss 1360` | laisse la place aux en-têtes |
| EDGE | `WAN-IN` | n'accepte que BGP, IKE, ESP et ICMP |
| EDGE | `DEPUIS-AGENCE` sur le tunnel | un VPN ne veut pas dire « tout est permis » |

SHA-1 et DH 5 ne conviennent plus en production. Aujourd'hui : IKEv2, AES-GCM, SHA-256, DH 19 ou 20.

Les secrets `LabOnly-...` sont des valeurs publiques de lab. Ne jamais les réutiliser.

## Tests du 23/12/2026

| Test | Résultat |
|---|---|
| Voisins OSPF R1-EDGE et EDGE-BR | FULL |
| Route 192.168.110.0/24 sur EDGE | présente, `O IA`, par Tunnel0 |
| Sessions BGP EDGE-ISP et BR-ISP | établies, 3 préfixes reçus |
| Phase 1 et phase 2 | `QM_IDLE`, 32 paquets chiffrés et 32 déchiffrés |
| PC-BR vers SRV, ping et TCP 80 | passent |
| PC-BR vers SRV, TCP 22 | bloqué par EDGE, ICMP code 13 |
| PC-BR vers PC1 | bloqué par EDGE |
| Capture sur le lien opérateur | seulement de l'ESP |
| Table de routage d'ISP | aucune adresse privée |
| Ping de 1400 octets sans fragmentation, puis 1401 | passe, puis échoue |

### Pannes provoquées

| Panne | Ce que l'on voit |
|---|---|
| Clé OSPF fausse sur R1 | le voisin disparaît, R1 perd toutes ses routes OSPF |
| Clé IKE fausse sur BR | la phase 1 reste en `MM_KEY_EXCH` et OSPF tombe dans le tunnel |
| ISP annonce une route par défaut (vers BR), 10.66.0.0/16, 192.168.20.0/25 et le /32 198.51.100.200 | tout est refusé par `DEPUIS-ISP` |

Pour la dernière, ISP a aussi annoncé 100.70.0.0/16 : elle **a été acceptée**. La plage 100.64.0.0/10 manquait au filtre. Une fois ajoutée, le même essai a été rejoué : la route est refusée sur EDGE et sur BR.

Après chaque panne, la configuration d'origine a été remise et le voisinage est revenu.

## Limites

- `DEPUIS-AGENCE` est une ACL sans état : elle bloque aussi les réponses de l'agence. PC1 ne peut donc pas joindre PC-BR. Un pare-feu à états réglerait ce point.
- Il n'y a pas d'accès Internet pour les postes : ni NAT ni route par défaut.
- Connexion SSH non testée : aucun compte n'est créé.

## Dépannage

1. `show ip bgp summary` : sans BGP, pas de route vers l'autre extrémité, donc pas de tunnel.
2. `ping 192.0.2.2` depuis EDGE.
3. `show crypto isakmp sa` : phase 1.
4. `show crypto ipsec sa` : `encaps` et `decaps` montent-ils tous les deux ?
5. `show ip ospf neighbor` : la dernière couche à monter.

Au démarrage, compter une à deux minutes avant que tout soit établi.

**Piège classique** : ne jamais annoncer dans le tunnel la route qui mène à l'extrémité du tunnel. Il se couperait et se rétablirait sans fin (*recursive routing*).

Équivalents Huawei : [cisco-vrp.md](huawei/cisco-vrp.md#ospf-et-bgp-lab-6).
