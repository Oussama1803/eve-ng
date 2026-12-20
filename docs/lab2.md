# Lab 2 : segmentation par VLAN et routage inter-VLAN

Fichier : `labs/Lab2-Segmentation-VLAN.unl`. Configs : `configs/lab2/`.

## Topologie

```
PC1 (VLAN 10) ─ Gi0/1 ┐                     ┌ Gi0/2 ─ PC3 (VLAN 10)
PC2 (VLAN 20) ─ Gi0/2 ┤ SW1 ══ trunk ══ SW2 ┤ Gi0/3 ─ PC4 (VLAN 20)
                      └ Gi0/0       Gi0/0 ┘ Gi0/1
                                              ║ trunk 802.1Q
                                           R1 Fa0/0 (.10 et .20)
```

| Équipement | Image | Rôle |
|---|---|---|
| SW1, SW2 | vIOS-L2 | VLAN 10 USERS, VLAN 20 SERVERS, trunk dot1q entre eux |
| R1 | c3725 (Dynamips) | router-on-a-stick, sous-interfaces Fa0/0.10 et Fa0/0.20 |
| PC1 à PC4 | VPCS | un poste par VLAN et par switch |

## Plan d'adressage

| VLAN | Réseau | Passerelle (R1) | Postes |
|---|---|---|---|
| 10 USERS | 192.168.10.0/24 | 192.168.10.1 | PC1 .11, PC3 .13 |
| 20 SERVERS | 192.168.20.0/24 | 192.168.20.1 | PC2 .12, PC4 .14 |

## Étapes

1. Sur chaque switch : créer les VLAN 10 et 20, mettre les ports des PC en `switchport mode access` dans leur VLAN, et les liens SW1-SW2 et SW2-R1 en trunk (`switchport trunk encapsulation dot1q` puis `switchport mode trunk`, obligatoire sur vIOS-L2).
2. Sur les PC : `ip <adresse>/24 <passerelle>`, `set pcname`, `save`.
3. Test sans routeur : PC1 -> PC3 et PC2 -> PC4 répondent (même VLAN, à travers le trunk). PC1 -> PC2 échoue avec « host (192.168.10.1) not reachable » : pas de passerelle.
4. Sur R1 : `no shutdown` sur Fa0/0, puis une sous-interface par VLAN avec `encapsulation dot1Q <vlan>` avant `ip address`.
5. Test avec routeur depuis PC1 : la passerelle répond avec TTL 255 (c'est R1 qui répond), PC2 et PC4 répondent avec TTL 63 (R1 a décrémenté le TTL de 64). Le premier paquet se perd pendant la résolution ARP.

## Résultat (20/12/2026)

```
R1#sh ip int br
Interface                  IP-Address      OK? Method Status                Protocol
FastEthernet0/0            unassigned      YES unset  up                    up
FastEthernet0/0.10         192.168.10.1    YES manual up                    up
FastEthernet0/0.20         192.168.20.1    YES manual up                    up
FastEthernet0/1            unassigned      YES unset  administratively down down
```

## Remarques

- Une console VPCS n'accepte qu'un client à la fois : fermer l'onglet de console avant d'y envoyer des commandes par script.
- R1 affiche `%CDP-4-DUPLEX_MISMATCH` : le c3725 émulé négocie en half duplex face au vIOS-L2 en full. Sans effet sur le lab, mais `duplex full` sur Fa0/0 fait taire le message.
- Le VLAN natif est resté le VLAN 1, ce qui expose au double tagging. C'est la prochaine étape de durcissement.

## Suite prévue

- DMZ en VLAN 30 avec un honeypot (Cowrie), pare-feu par zones sur R1, Kali comme attaquant extérieur.
- Durcissement niveau 2 : VLAN natif inutilisé, ports libres en shutdown, DTP désactivé.
- ACL entre VLAN, table de correspondance Cisco / Huawei VRP.
