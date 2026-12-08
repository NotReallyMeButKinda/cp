# Cisco / networking notes

The Cisco part is usually a **NetAcad quiz** plus a **Packet Tracer** challenge.
The quiz pulls from the Cisco NetAcad course material for the season — study that first.

## Must-know concepts

### OSI model (top → bottom)
| # | Layer | Example | PDU |
|---|---|---|---|
| 7 | Application | HTTP, DNS, SMTP | Data |
| 6 | Presentation | TLS, JPEG | Data |
| 5 | Session | NetBIOS, RPC | Data |
| 4 | Transport | TCP, UDP | Segment |
| 3 | Network | IP, ICMP, routers | Packet |
| 2 | Data Link | Ethernet, MAC, switches | Frame |
| 1 | Physical | cables, hubs | Bits |

Mnemonic (7→1): **A**ll **P**eople **S**eem **T**o **N**eed **D**ata **P**rocessing.

### TCP/IP model
Application · Transport · Internet · Network Access.

### Common ports
| Port | Service |
|---|---|
| 20/21 | FTP |
| 22 | SSH |
| 23 | Telnet |
| 25 | SMTP |
| 53 | DNS |
| 67/68 | DHCP |
| 69 | TFTP |
| 80 | HTTP |
| 110 | POP3 |
| 143 | IMAP |
| 161/162 | SNMP |
| 443 | HTTPS |
| 445 | SMB |
| 3389 | RDP |

### Subnetting quick table
| CIDR | Mask | Hosts |
|---|---|---|
| /24 | 255.255.255.0 | 254 |
| /25 | 255.255.255.128 | 126 |
| /26 | 255.255.255.192 | 62 |
| /27 | 255.255.255.224 | 30 |
| /28 | 255.255.255.240 | 14 |
| /29 | 255.255.255.248 | 6 |
| /30 | 255.255.255.252 | 2 |

Usable hosts = 2^(32 − prefix) − 2. Network address = first, broadcast = last.

Private ranges: `10.0.0.0/8`, `172.16.0.0/12`, `192.168.0.0/16`.
Loopback `127.0.0.0/8`. APIPA (no DHCP) `169.254.0.0/16`.

## Packet Tracer / IOS commands

```
enable                              ! user EXEC → privileged EXEC
configure terminal                  ! → global config
hostname R1
enable secret Cl@ss123              ! encrypted privileged password (use secret, not password)
service password-encryption         ! encrypt plaintext passwords in config
banner motd #Authorized access only#
no ip domain-lookup                 ! stops typos from hanging the CLI

line console 0
 password cisco
 login
 exec-timeout 5 0
line vty 0 15
 transport input ssh                ! SSH only, no telnet
 login local

! SSH setup
ip domain-name example.com
username admin secret Adm1nP@ss
crypto key generate rsa             ! choose 1024 or 2048
ip ssh version 2

! interface
interface g0/0
 ip address 192.168.1.1 255.255.255.0
 no shutdown

! switch port security
interface f0/1
 switchport mode access
 switchport port-security
 switchport port-security maximum 2
 switchport port-security mac-address sticky
 switchport port-security violation shutdown

! VLAN
vlan 10
 name Sales
interface f0/2
 switchport mode access
 switchport access vlan 10

! disable unused ports
interface range f0/10 - 24
 shutdown

copy running-config startup-config  ! SAVE (or: write memory)
```

Useful `show` commands: `show running-config`, `show ip interface brief`, `show vlan brief`,
`show port-security`, `show ip route`, `show interfaces`.

## Packet Tracer tips

- Read the instructions twice; points are per-requirement.
- Use the **Check Results** / assessment button if the activity has one.
- Passwords and hostnames are **case-sensitive** — type exactly what they ask.
- Always `copy run start` before finishing.
