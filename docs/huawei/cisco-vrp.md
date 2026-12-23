# Cisco IOS et Huawei VRP

VRP est le système des équipements Huawei. Les idées sont les mêmes, les mots changent.

**Rien ici n'a été exécuté** : aucune image Huawei n'est disponible dans ce projet. Les commandes suivent la syntaxe VRP habituelle et peuvent varier selon le modèle et la version. Les blocs Cisco viennent des labs testés.

## Se repérer

| Cisco | Huawei | |
|---|---|---|
| `enable`, puis `configure terminal` | `system-view` | |
| `exit` | `quit` | |
| `end` | `return` | |
| `show` | `display` | |
| `no` | `undo` | |
| `write memory` | `save` | depuis la vue utilisateur |
| `show running-config` | `display current-configuration` | |
| `show startup-config` | `display saved-configuration` | |
| `show ... \| include X` | `display ... \| include X` | |
| `hostname SW1` | `sysname SW1` | |
| `reload` | `reboot` | |

`<SW1>` est la vue utilisateur, `[SW1]` la vue système, `[SW1-GigabitEthernet0/0/1]` une interface. Sur VRP8 (CloudEngine, NE), une modification ne s'applique qu'après **`commit`**.

## VLAN et trunk (Lab 2)

```
! Cisco                                  # Huawei
vlan 10                                  vlan batch 10 20 999
 name USERS                              vlan 10
                                          description USERS
interface GigabitEthernet0/1             interface GigabitEthernet0/0/1
 switchport mode access                   port link-type access
 switchport access vlan 10                port default vlan 10
 spanning-tree portfast                   stp edged-port enable

interface GigabitEthernet0/0             interface GigabitEthernet0/0/24
 switchport mode trunk                    port link-type trunk
 switchport trunk allowed vlan 10,20      port trunk allow-pass vlan 10 20
 switchport trunk native vlan 999         port trunk pvid vlan 999
                                          undo port trunk allow-pass vlan 1
```

## Routage entre VLAN

```
! Cisco, router-on-a-stick               # Huawei, switch L3
interface FastEthernet0/0.10             interface Vlanif10
 encapsulation dot1Q 10                   ip address 192.168.10.1 24
 ip address 192.168.10.1 255.255.255.0
                                         # Huawei, sous-interface de routeur
                                         interface GigabitEthernet0/0/0.10
                                          dot1q termination vid 10
                                          ip address 192.168.10.1 24
                                          arp broadcast enable
```

Sans `arp broadcast enable`, la sous-interface peut ignorer l'ARP sur certaines versions.

## DHCP et sécurité de niveau 2 (Lab 3)

```
! Cisco                                  # Huawei
ip dhcp pool USERS                       dhcp enable
 network 192.168.10.0 255.255.255.0      ip pool USERS
 default-router 192.168.10.1              network 192.168.10.0 mask 24
                                          gateway-list 192.168.10.1
                                         interface Vlanif10
                                          dhcp select global

ip dhcp snooping                         dhcp snooping enable
ip dhcp snooping vlan 10                 vlan 10
interface GigabitEthernet0/1              dhcp snooping enable
 ip dhcp snooping trust                  interface GigabitEthernet0/0/24
                                          dhcp snooping trusted

ip arp inspection vlan 10                vlan 10
                                          arp anti-attack check user-bind enable

switchport port-security                 port-security enable
switchport port-security maximum 1       port-security max-mac-num 1
switchport port-security mac sticky      port-security mac-address sticky
                                         port-security protect-action shutdown

spanning-tree bpduguard enable           stp bpdu-protection   (global)
spanning-tree guard root                 stp root-protection
spanning-tree vlan 10 priority 4096      stp priority 4096
```

## SSH et ACL (Lab 4)

```
! Cisco                                  # Huawei
crypto key generate rsa modulus 2048     rsa local-key-pair create
ip ssh version 2                         stelnet server enable
line vty 0 4                             user-interface vty 0 4
 login local                              authentication-mode aaa
 transport input ssh                      protocol inbound ssh
 access-class ADMIN-ONLY in               acl 2000 inbound
                                         ssh user admin authentication-type password
                                         ssh user admin service-type stelnet
                                         aaa
                                          local-user admin password irreversible-cipher ...
                                          local-user admin privilege level 15
                                          local-user admin service-type ssh

ip access-list extended USERS-IN         acl number 3000
 permit tcp 192.168.10.0 0.0.0.255        rule 5 permit tcp source 192.168.10.0 0.0.0.255
  192.168.20.0 0.0.0.255 eq 443            destination 192.168.20.0 0.0.0.255 destination-port eq 443
 deny ip any any                          rule 100 deny ip
interface FastEthernet0/0.10             interface GigabitEthernet0/0/1
 ip access-group USERS-IN in              traffic-filter inbound acl 3000
```

## NAT sur un routeur (Lab 5)

```
! Cisco                                  # Huawei AR
ip nat inside source list 1              acl number 2000
  interface FastEthernet0/1 overload      rule permit source 192.168.10.0 0.0.0.255
                                         interface GigabitEthernet0/0/1
                                          nat outbound 2000
```

Huawei n'a pas de `ip nat inside` ni `outside` : tout se règle sur l'interface de sortie. Pour le pare-feu USG, voir la fin du [Lab 5](../lab5-parefeu-dmz.md#équivalent-huawei-usg).

## OSPF et BGP (Lab 6)

```
! Cisco                                  # Huawei
router ospf 1                            ospf 1 router-id 10.0.0.1
 router-id 10.0.0.1                       silent-interface all
 passive-interface default                undo silent-interface GigabitEthernet0/0/1
 network 10.255.0.0 0.0.0.3 area 0        area 0.0.0.0
                                           network 10.255.0.0 0.0.0.3
interface FastEthernet0/1                interface GigabitEthernet0/0/1
 ip ospf authentication message-digest    ospf authentication-mode hmac-sha256 1 cipher ...
 ip ospf message-digest-key 1 md5 ...     ospf network-type p2p
 ip ospf network point-to-point

router bgp 64496                         bgp 64496
 neighbor 203.0.113.1 remote-as 64500     peer 203.0.113.1 as-number 64500
 neighbor 203.0.113.1 password ...        peer 203.0.113.1 password cipher ...
 neighbor 203.0.113.1 ttl-security hops 1 peer 203.0.113.1 valid-ttl-hops 1
 network 198.51.100.0 mask                ipv4-family unicast
   255.255.255.128                         network 198.51.100.0 25
 neighbor 203.0.113.1 prefix-list X in     peer 203.0.113.1 ip-prefix X import
```

## IPsec (Lab 6)

| Cisco | Huawei |
|---|---|
| `crypto isakmp policy 10` | `ike proposal 10` |
| `crypto isakmp key ... address ...` | `ike peer NOM`, puis `pre-shared-key` et `remote-address` |
| `crypto ipsec transform-set` | `ipsec proposal` |
| `crypto ipsec profile` | `ipsec profile` |
| `tunnel protection ipsec profile` | `ipsec profile` sur l'interface Tunnel |
| `show crypto isakmp sa` | `display ike sa` |
| `show crypto ipsec sa` | `display ipsec sa` |

## Agrégation et passerelle redondante

```
! Cisco                                  # Huawei
interface Port-channel1                  interface Eth-Trunk1
interface GigabitEthernet0/1              mode lacp
 channel-group 1 mode active              trunkport GigabitEthernet 0/0/1 to 0/0/2

vrrp 1 ip 192.168.10.254                 vrrp vrid 1 virtual-ip 192.168.10.254
vrrp 1 priority 120                      vrrp vrid 1 priority 120
```

## Commandes de diagnostic

| Cisco | Huawei |
|---|---|
| `show ip interface brief` | `display ip interface brief` |
| `show vlan brief` | `display vlan` |
| `show interfaces trunk` | `display port vlan` |
| `show mac address-table` | `display mac-address` |
| `show ip arp` | `display arp` |
| `show spanning-tree` | `display stp brief` |
| `show ip route` | `display ip routing-table` |
| `show ip ospf neighbor` | `display ospf peer brief` |
| `show ip bgp summary` | `display bgp peer` |
| `show access-lists` | `display acl all` |
| `show ip dhcp snooping binding` | `display dhcp snooping user-bind all` |
| `show logging` | `display logbuffer` |

## Différences qui piègent

1. **Préférence des routes.** Cisco : statique 1, OSPF 110. Huawei : OSPF 10, statique 60. La même configuration ne choisit donc pas la même route.
2. **Fin d'une ACL.** Cisco refuse ce qui ne correspond à rien. Avec `traffic-filter`, Huawei le **laisse passer**. Il faut écrire le refus. Une ACL sur les lignes vty refuse, elle, ce qui n'est pas permis : le résultat dépend du module qui utilise l'ACL.
3. **VLAN d'un trunk.** Cisco autorise tous les VLAN par défaut. Huawei n'autorise que le VLAN 1.
4. **Spanning tree.** Cisco : un arbre par VLAN. Huawei : MSTP par défaut. Entre les deux, vérifier la racine et les ports bloqués.
5. **Type de port.** Huawei a aussi `hybrid`, étiqueté pour certains VLAN et pas pour d'autres. C'est le type par défaut de certains modèles.
6. **EIGRP, HSRP, CDP, VTP, PAgP** viennent de Cisco. En réseau mixte : OSPF, VRRP, LLDP, LACP.
7. **`network` en OSPF** se tape dans la vue de l'aire, pas dans celle du processus.
8. **`commit`** sur VRP8, sinon rien n'est appliqué.
