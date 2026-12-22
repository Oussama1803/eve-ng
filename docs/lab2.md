# Lab 2 : segmentation par VLAN et routage inter-VLAN

Fichier : `labs/Lab2-Segmentation-VLAN.unl`. Configs : `configs/lab2/`.

## Topologie

```mermaid
graph TD
  R1["R1, Fa0/0.10 et Fa0/0.20"] ---|"trunk : Fa0/0, Gi0/1"| SW2
  SW2 ---|"trunk : Gi0/0, Gi0/0"| SW1
  SW1 ---|"Gi0/1"| PC1["PC1, VLAN 10"]
  SW1 ---|"Gi0/2"| PC2["PC2, VLAN 20"]
  SW2 ---|"Gi0/2"| PC3["PC3, VLAN 10"]
  SW2 ---|"Gi0/3"| PC4["PC4, VLAN 20"]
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
- Les VLAN sont enregistrés dans `vlan.dat`, pas dans la running-config. Les fichiers de `configs/lab2/` contiennent donc des blocs `vlan` ajoutés à la main. Même chose pour le `no shutdown` de Fa0/0 sur R1.
- Le `.unl` ne contient pas encore les configs des équipements. Importé ailleurs, le lab démarre vierge : coller les fichiers de `configs/lab2/`.

## Ce qui n'est pas encore protégé

Ce lab sépare et route. Il ne filtre rien et ses équipements ne sont pas durcis. Le [Lab 3](lab3-l2-security.md) corrige les faiblesses de niveau 2.

| Faiblesse | Conséquence | Traitée au |
|---|---|---|
| VLAN natif 1, tous les VLAN autorisés sur les trunks | saut de VLAN par double étiquette | Lab 3 |
| DTP actif | une négociation de trunk reste possible | Lab 3 |
| Ports inutilisés allumés, dans le VLAN 1 | accès physique au réseau | Lab 3 |
| Racine STP non fixée | un switch ajouté peut devenir racine | Lab 3, reste à faire |
| Aucune ACL entre les VLAN | le VLAN 10 joint tout le VLAN 20 | Lab 4 |
| Console sans mot de passe, pas de SSH, serveur HTTP actif | administration non protégée | Lab 4 |

La suite est décrite dans [architecture.md](architecture.md), et les adresses dans [ip-addressing.md](ip-addressing.md).
