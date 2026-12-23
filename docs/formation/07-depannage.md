# 7. Méthode de dépannage

## L'idée

Un médecin ne donne pas dix médicaments en même temps. Il pose des questions, mesure, fait **une** hypothèse, la vérifie. Changer plusieurs choses à la fois, c'est perdre la cause même quand la panne disparaît.

## La méthode

1. **Définir** : qui, vers où, quel service, depuis quand, qu'est-ce qui a changé ?
2. **Délimiter** : un poste ou tous ? Un VLAN ou tous ? Une application ou tout ?
3. **Mesurer** au milieu : `ping` de la passerelle. Si ça marche, la panne est au-dessus ; sinon, en dessous.
4. **Une hypothèse, un test, un changement.**
5. **Vérifier** le service, pas seulement le ping.
6. **Noter** la cause et sauvegarder.

## L'ordre des vérifications

| Couche | Question | Commande |
|---|---|---|
| 1 | Le lien est-il actif ? | `show ip interface brief`, `show interfaces` |
| 2 | Bon VLAN ? Trunk ? MAC apprise ? Port bloqué ? | `show vlan brief`, `show interfaces trunk`, `show mac address-table`, `show spanning-tree` |
| 2,5 | ARP résolu ? La bonne MAC ? | `show ip arp` |
| 3 | IP, masque, passerelle ? Route aller **et** retour ? | `show ip route`, `traceroute` |
| 3-4 | Un filtre ? Un NAT ? | `show access-lists`, `show ip nat translations` |
| 4 | Le port répond-il ? | `telnet IP PORT` |
| 7 | Le service, le DNS ? | journaux du serveur |

Lire une interface : `administratively down` = `shutdown` ; `down/down` = câble ou voisin ; `up/down` = niveau 2 ; `err-disabled` = une protection a fermé le port.

## Les pannes réelles de ce projet

Elles valent mieux que des exemples inventés : en entretien, tu peux les raconter.

### ADMIN ne joint plus R1 après un redémarrage (Lab 4)

- **Constat** : SW2 joint R1, ADMIN non. SSH reste muet.
- **Mesure** : `show ip arp` sur ADMIN donne une MAC pour 192.168.99.1. R1 en a une autre.
- **Cause** : EVE-NG change la MAC de R1 à chaque démarrage, et ARP garde l'ancienne 4 heures.
- **Solution** : une MAC fixe sur R1.
- **Leçon** : vérifier que l'ARP est présent **et juste**. En entreprise, le même symptôme arrive quand on remplace un routeur.

### SSH refusé vers les switches (Lab 4)

- **Constat** : le port 22 répond, mais la connexion s'arrête aussitôt.
- **Mesure** : le journal dit `no matching cipher found`.
- **Cause** : client ancien (CBC), serveur récent (CTR seulement).
- **Leçon** : un port ouvert ne prouve pas que le service marche.

### Vlan99 down après un import (Lab 4)

- **Constat** : VLAN actif, trunk bon, interface `down`.
- **Tests** : `no shutdown` dans le fichier, sans effet. `shutdown` puis `no shutdown` à la main, l'interface monte et le reste après redémarrage.
- **Leçon** : tester chaque hypothèse séparément. La première solution, un script automatique, était inutile.

### PC1 coupé après un redémarrage du switch (Labs 3 et 4)

- **Cause** : la table de DHCP snooping est vide, donc DAI rejette les ARP de PC1.
- **Leçon** : une protection dépend parfois d'une table qui disparaît. En production, on la sauvegarde avec `ip dhcp snooping database`.

### Le premier paquet perdu (Lab 5)

- **Constat** : le ping de PC1 vers Internet échoue, le web passe mais avec une seconde de retard.
- **Fausses pistes** : la règle du pare-feu, puis VPCS.
- **Mesure** : des pings où un seul champ change à la fois, puis une fonction de FW coupée à la fois. Sans NAT, tout passe. Sans CEF, tout passe.
- **Cause** : NAT et CEF ensemble, sur cette vieille image, perdent le paquet qui crée une traduction.
- **Leçon** : un petit retard régulier est un indice, pas un détail. Et ne pas s'arrêter à la première explication plausible.

### Tous les tests bloquent d'un coup (VM)

- **Constat** : plus rien ne répond, sans message d'erreur.
- **Mesure** : l'horloge de la VM avançait de 0,3 s en 5 s, après une mise en veille du PC.
- **Leçon** : vérifier la plateforme avant d'accuser le réseau.

## Exercices de panne

Copier un lab, faire la modification sans noter où, attendre une heure, puis chercher.

1. Retirer le VLAN 20 du trunk entre SW1 et SW2.
2. Donner à PC2 le masque 255.255.0.0.
3. Mettre une clé OSPF différente sur un seul côté.
4. Régler `ip mtu 1300` sur un seul côté du tunnel.
5. Retirer la route de retour sur FW vers 192.168.0.0/16.

<details><summary>Ce que l'on doit voir</summary>

1. PC2 et PC4 ne se joignent plus, `show interfaces trunk` ne montre plus le VLAN 20 d'un côté.
2. PC2 croit que 192.168.10.x est local : il fait un ARP au lieu d'utiliser sa passerelle.
3. Le voisin disparaît après le dead timer. `debug ip ospf adj` parle de `Mismatch Authentication Key`.
4. OSPF peut rester en ExStart, à cause de la MTU différente.
5. Les paquets sortent, les réponses arrivent à FW et n'ont pas de chemin vers le LAN.

</details>
