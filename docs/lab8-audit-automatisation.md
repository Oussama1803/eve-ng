# Lab 8 : audit et contrôle automatiques

Deux questions différentes : la configuration est-elle **bien écrite**, et le réseau fait-il **ce qui est prévu** ? Une configuration propre peut bloquer un flux utile, et un réseau qui marche peut être mal protégé. Il faut les deux.

## 1. Auditer les configurations

`scripts/audit/audit_configs.py` utilise [NetGuard](https://github.com/Oussama1803/netguard), qui vérifie 18 points sur Cisco IOS et Huawei VRP. Il ajoute le suivi lab par lab, les exceptions justifiées et la recherche de secrets.

```
git clone https://github.com/Oussama1803/netguard.git ../netguard
python scripts/audit/audit_configs.py --netguard ../netguard --rapport docs/audit-configs.md
```

Code de sortie 2 s'il reste un écart HIGH dans les deux derniers labs. Dernier résultat : [audit-configs.md](audit-configs.md).

### Ce que l'audit a trouvé

Dans la première version du Lab 6 : aucune restriction d'adresse sur les lignes vty, SSH version 2 non imposé, pas de bannière. Les trois ont été corrigés.

Il reste, volontairement :

- ni serveur syslog ni NTP aux Labs 5 et 6, et pas de bannière au Lab 5. Le Lab 7 ajoute les trois.

### Exceptions

Un outil d'audit se trompe. Chaque exception est écrite dans le script avec sa raison :

- NetGuard cherche DTP sur les interfaces de **routeur**, qui n'en ont pas.
- Il ne distingue pas les types ICMP et croit certaines règles inutiles.
- Le port SPAN de SW2 n'accueille aucun poste.
- ISP, WEB et ADMIN simulent des éléments hors du périmètre.

## 2. Rejouer les tests

`scripts/eve/run_matrix.py` envoie les commandes sur les consoles et compare les réponses aux fichiers de `labs/tests/`. Il ne modifie aucune configuration.

```
scp scripts/eve/run_matrix.py labs/tests/lab6.json eve:/tmp/
ssh eve "python3 /tmp/run_matrix.py /tmp/lab6.json"
```

Il faut fermer les consoles ouvertes et attendre la fin du démarrage.

**Le témoin.** Si une machine est éteinte, tous ses flux sont « bloqués ». Le script ne valide donc un blocage que si un flux autorisé, le témoin, a réussi. Sinon il écrit « non concluant ».

Un flux autorisé a droit à trois essais, à cause du premier paquet perdu pendant l'ARP. Un blocage n'en a qu'un.

### Résultats du 23/12/2026

| Lab | Démarrage | Résultat |
|---|---|---|
| 6 | après une remise à zéro complète | 14 conformes sur 14 |
| 7 | après une remise à zéro complète | 28 conformes sur 28, une fois les horloges synchronisées |
| 5 | après un redémarrage | 19 sur 20, puis 20 sur 20 deux fois après correction du test |

Après la correction du premier paquet perdu et l'ajout du test de ping, le Lab 5 donne 21 conformes sur 21.

L'écart du Lab 5 venait du test, pas du réseau. GUEST vers PC2 était bien bloqué, mais sans le message ICMP attendu. `show ip icmp rate-limit` montre que R1 en avait retenu un : IOS envoie au plus un « unreachable » toutes les 500 ms, et le test précédent venait d'en recevoir un. Le test envoie maintenant trois pings.

## Suite possible

Sauvegarde automatique des configurations par SSH, et exécution de l'audit à chaque `git push`. Les deux demandent des comptes ou des réglages à créer.
