# 8. SOC : surveiller le réseau

## L'idée

Les chapitres précédents posent des serrures : VLAN, ACL, pare-feu, VPN. Le SOC, ce sont les caméras et le gardien. Une serrure arrête quelqu'un, mais c'est la caméra qui dit qu'il a essayé, à quelle heure et sur quelle porte.

**SOC** veut dire *Security Operations Center* : l'équipe qui surveille, trie les alertes et réagit.

## Les trois sources du Lab 7

| Source | Outil | Ce qu'elle répond |
|---|---|---|
| Trafic réseau | Suricata, sur une copie du trunk | que voit-on passer ? |
| Journaux des équipements | rsyslog, UDP 514 | qui a été refusé, par quelle règle ? |
| Heure commune | NTP avec chrony | dans quel ordre ? |

Sans heure commune, on ne peut pas relier l'alerte de l'IDS au refus du pare-feu. Dans les labs précédents, les routeurs repartaient en mars 2002 à chaque démarrage.

## IDS et IPS

- **IDS** : reçoit une copie du trafic (SPAN sur Cisco, *port mirroring* sur Huawei) et alerte. S'il tombe en panne, le réseau continue.
- **IPS** : placé sur le chemin, il bloque. Un faux positif coupe un service, une panne aussi.

On commence en général par l'IDS, on corrige les faux positifs, puis on bloque ce qui est sûr.

Deux façons de détecter :

| | Signature | Comportement |
|---|---|---|
| Cherche | un motif connu | un écart par rapport à la normale |
| Force | précis, explicable | peut voir l'inconnu |
| Faiblesse | aveugle à la nouveauté | plus de faux positifs |

**Limite majeure** : sans déchiffrement, l'IDS ne lit pas le contenu HTTPS. Il voit encore les adresses, les volumes et souvent le nom du site.

## Lire une règle Suricata

```
alert tcp 192.168.20.0/24 any -> any any (msg:"un serveur ouvre une connexion"; flags:S; sid:1000004; rev:1;)
```

| Morceau | Sens |
|---|---|
| `alert` | action ; en IPS on peut mettre `drop` |
| `tcp 192.168.20.0/24 any -> any any` | protocole, source, port, sens, destination, port |
| `flags:S` | seulement un paquet SYN, donc un début de connexion |
| `sid` | numéro unique ; les règles locales commencent à 1000000 |

Cette règle est utile car la politique du Lab 4 dit qu'un serveur n'ouvre aucune connexion. **Les meilleures alertes viennent de la politique : tout ce qui n'est pas prévu est suspect.**

## Le travail d'un analyste

1. **Trier** : vrai ou faux positif ? Quelle machine, quelle importance ?
2. **Vérifier** avec une deuxième source. Suricata voit la tentative, le journal du routeur dit si elle a été refusée.
3. **Qualifier** : gravité, étendue, heure de début.
4. **Contenir** : isoler le port ou le VLAN, sans détruire les preuves.
5. **Éradiquer et rétablir.**
6. **Écrire** : chronologie, cause, ce qu'il faut améliorer.

**N1** trie, **N2** analyse et contient, **N3** cherche activement et écrit les règles.

| | Alerte | Pas d'alerte |
|---|---|---|
| Incident réel | vrai positif | **faux négatif**, le plus dangereux |
| Rien d'anormal | faux positif, fatigue l'équipe | vrai négatif |

Indicateurs : **MTTD**, temps moyen pour détecter ; **MTTR**, temps moyen pour répondre.

## Vocabulaire

- **SIEM** : rassemble et corrèle les journaux (Splunk, Wazuh, Microsoft Sentinel, QRadar). Le Lab 7 n'en est pas un : il collecte et résume.
- **EDR** : surveille les postes eux-mêmes.
- **SOAR** : automatise les réponses.
- **IOC** : indice technique, par exemple une adresse ou une empreinte de fichier.
- **MITRE ATT&CK** : catalogue des tactiques et techniques des attaquants. NetGuard y rattache ses détections.
- **Severity syslog** : 0 (urgence) à 7 (débogage). Le lab envoie de 0 à 6.

## Faiblesses à connaître

- Syslog en UDP n'est ni chiffré ni garanti. En production : TLS sur TCP 6514.
- Le NTP du lab n'est pas authentifié.
- Une ACL avec `log` regroupe les paquets : l'IOS écrit le premier, puis un résumé toutes les cinq minutes. Le nombre de lignes n'est pas le nombre de paquets.
- L'absence de journal est une information : un équipement muet est peut-être en panne.

## Exercices

1. Suricata signale GUEST vers un serveur. R1 a une ligne « GUEST-IN denied ». Incident ?
2. Suricata signale un serveur qui ouvre une connexion, mais aucun équipement n'a journalisé de refus. Pourquoi est-ce plus grave ?
3. Pourquoi placer l'IDS sur le trunk vers le routeur et pas sur un port de poste ?
4. Tous les journaux de SW1 s'arrêtent à 14 h 02. Que fais-tu ?

<details><summary>Corrigé</summary>

1. Tentative bloquée. À noter et à surveiller si elle se répète ; une seule fois, c'est souvent une erreur ou une application curieuse.
2. La connexion est peut-être passée. Il faut vérifier la table de sessions, isoler le serveur et chercher ce qui l'a lancée.
3. Tout le trafic entre VLAN et vers Internet y passe. Il ne voit pas ce qui reste à l'intérieur d'un VLAN sur un même switch.
4. Vérifier qu'il répond, puis la configuration de journalisation, l'heure et le chemin réseau. Couper les journaux est aussi un moyen de se cacher.

</details>
