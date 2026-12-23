# Scénarios techniques

Lis l'énoncé, réponds à voix haute pendant trois minutes, puis compare. L'examinateur regarde surtout **l'ordre** de tes questions.

## 1. Un utilisateur n'a plus Internet, ses collègues oui

<details><summary>Réponse</summary>

1. Un seul poste : la panne est proche de lui.
2. Son adresse. 169.254.x.x : pas de DHCP, donc câble, VLAN du port ou protection de niveau 2.
3. Ping de la passerelle. Échec : `show interfaces status`, `show vlan brief`, `show port-security interface`, table MAC.
4. Passerelle correcte : ping d'une IP publique, puis d'un nom. Si seul le nom échoue, c'est le DNS.

Exemple vécu : après un redémarrage du switch, la table DHCP snooping était vide et DAI rejetait les ARP du poste. Il a suffi de refaire la demande DHCP.

</details>

## 2. Tout un étage est très lent depuis ce matin

<details><summary>Réponse</summary>

Qu'est-ce qui a changé ? Suspect principal : une boucle, par exemple un câble branché sur deux prises.

- `show interfaces` : débit de broadcast très élevé.
- `show processes cpu` : charge haute.
- Journal : `MACFLAP`, une même MAC sur deux ports.
- `show spanning-tree` : changements de topologie récents.

Isoler le port, puis prévenir : BPDU guard et storm-control sur les ports des postes.

</details>

## 3. Deux VLAN ne communiquent plus, chacun marche en interne

<details><summary>Réponse</summary>

Le niveau 2 est bon dans chaque VLAN. Je regarde donc la passerelle.

1. Chaque poste joint-il sa passerelle ?
2. VLAN autorisé sur le trunk vers le routeur ? Sous-interface `up` avec le bon `encapsulation dot1Q` ?
3. Une ACL ? `show access-lists`, compteurs qui montent.
4. Pare-feu local du poste de destination.

</details>

## 4. Un voisin OSPF ne monte pas

<details><summary>Réponse</summary>

- **Aucun voisin** : ping, aire, masque, timers, authentification, interface passive, ACL qui bloque le protocole 89.
- **Init** : un seul sens fonctionne.
- **ExStart ou Exchange** : MTU.
- **2-Way** : normal entre deux routeurs ni DR ni BDR.

`show ip ospf interface` des deux côtés montre presque tout. Au Lab 6, une clé fausse sur R1 a fait disparaître le voisin et toutes les routes apprises.

</details>

## 5. Le VPN est « up » mais rien ne passe

<details><summary>Réponse</summary>

`show crypto ipsec sa` :

- `encaps` à 0 : le trafic n'entre pas dans le tunnel. Routage, règle de trafic ou NAT appliqué avant.
- `encaps` monte, `decaps` à 0 : ESP est bloqué au retour, ou le site distant ne renvoie rien.
- Les deux montent : le tunnel marche. Chercher une ACL, un pare-feu local ou une route de retour.
- Le ping passe, les gros transferts bloquent : MTU et MSS.

</details>

## 6. Publier un serveur web

<details><summary>Réponse</summary>

1. Serveur dans une DMZ dédiée.
2. NAT de destination limité aux ports 80 et 443.
3. Règle Internet vers DMZ pour ces deux ports seulement.
4. DMZ vers LAN refusé. Si une base est nécessaire : une règle précise vers une adresse et un port.
5. Administration depuis le VLAN de gestion.
6. Devant : WAF ou proxy inverse, IPS, journaux.
7. Tester un flux autorisé et les flux interdits.

C'est le Lab 5.

</details>

## 7. Concevoir le réseau d'une PME de 200 personnes, deux étages

<details><summary>Réponse</summary>

**Demander d'abord** : budget, téléphonie, Wi-Fi, serveurs sur place ou dans le cloud, croissance, coupure acceptable.

- Deux switches cœur L3 en VRRP, switches d'accès reliés aux deux par LACP.
- VLAN : utilisateurs par étage, voix, serveurs, invités, imprimantes, gestion.
- Un /24 par VLAN dans un bloc résumable, par exemple 10.10.0.0/20.
- Deux pare-feu en haute disponibilité, DMZ, deux opérateurs.
- 802.1X avec RADIUS, invités isolés.
- DHCP snooping, DAI, BPDU guard, port-security.
- Supervision, journaux, NTP, sauvegarde des configurations.

Justifier chaque choix par un besoin, et dire ce que l'on retire si le budget baisse.

</details>

## 8. Une ACL correcte sur Cisco laisse tout passer sur Huawei

<details><summary>Réponse</summary>

L'ACL finit par le refus implicite de Cisco. Avec `traffic-filter`, VRP transmet ce qui ne correspond à aucune règle. Il manque `rule deny ip`. Vérifier avec `display acl` et `display traffic-filter applied-record`.

</details>

## 9. Une route statique de secours est ignorée après passage à Huawei

<details><summary>Réponse</summary>

Sur Huawei, OSPF a la préférence 10 et la statique 60 : OSPF gagne. Sur Cisco, la statique (1) gagnait. Pour un même comportement, régler `preference` sur la route statique. Penser aussi que l'effet peut être inverse : une statique « principale » devient un secours.

</details>

## 10. Vous voyez des réponses DHCP d'une adresse inconnue

<details><summary>Réponse</summary>

1. Trouver la MAC, puis le port : `show mac address-table address ...`.
2. Couper le port et prévenir le responsable. Souvent, c'est une box personnelle.
3. Trouver les postes qui ont reçu une mauvaise adresse et renouveler leur bail.
4. Corriger la cause : DHCP snooping, avec `trust` seulement vers le vrai serveur.
5. Garder les preuves et rédiger un court compte rendu.

</details>

## 11. Le flux passe dans un sens seulement

<details><summary>Réponse</summary>

Routage asymétrique possible : l'aller passe par un pare-feu et le retour par un autre, qui ne connaît pas la session et jette le paquet. Comparer les traceroutes des deux côtés et la table de sessions. Solution : rendre le chemin symétrique, ou synchroniser les sessions.

</details>

## 12. Vous devez changer une ACL sur un routeur distant

<details><summary>Réponse</summary>

1. Sauvegarder la configuration et noter le retour arrière.
2. Vérifier que ma propre connexion reste autorisée.
3. Programmer un retour automatique : `reload in 10` sur Cisco, sans sauvegarder avant d'avoir vérifié.
4. Appliquer dans une plage prévue.
5. Tester un flux autorisé, un flux bloqué, et ouvrir une **nouvelle** session d'administration.
6. Annuler le redémarrage, sauvegarder, documenter.

</details>
