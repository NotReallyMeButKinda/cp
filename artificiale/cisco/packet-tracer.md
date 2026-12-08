# Packet Tracer guide

The Packet Tracer (PT) challenge gives you a network (`.pka` activity file) and a list of
requirements. Each requirement met = points. This guide covers using PT, the commands that
come up most, and how to troubleshoot.

Quiz theory (OSI, ports, subnetting) is in `networking-basics.md`.

---

## 1. Using Packet Tracer

### Layout
- **Logical workspace** (default): devices and cables. Click a device to open it.
- **Bottom-left**: device categories (routers, switches, end devices, connections).
- **Bottom-right**: **Realtime** / **Simulation** mode toggle.
- **Instructions** window: the task list. Keep it open; reopen via **View → Instructions**
  (or the Instructions button on the activity).
- **Check Results** (in the Activity Results / instructions window): shows **Completion %**
  and, under **Assessment Items**, which items are correct. Use it often if the activity
  allows it.

### Device tabs
| Tab | Use |
|---|---|
| **Physical** | Power switch, add modules (power OFF first, drag module in, power ON) |
| **Config** | GUI settings. Fine for PCs/servers. On routers/switches it types IOS commands for you, but the CLI is faster and some settings only exist there |
| **CLI** | Router / switch command line |
| **Desktop** | PCs, laptops, servers: IP Configuration, Command Prompt, Web Browser, Terminal |
| **Services** | Servers: HTTP, DHCP, DNS, FTP, Email, Syslog, AAA, NTP |

### Cables
- **Copper straight-through**: different devices (PC–switch, switch–router).
- **Copper cross-over**: same type (switch–switch, router–router, PC–PC, PC–router).
- **Console** (light blue): PC RS-232 → router/switch Console. Then PC → Desktop → **Terminal**.
- **Serial DCE/DTE**: router serial links. The DCE end sets the clock: `clock rate 64000`.
- **Fiber**: needs fiber ports/modules on both ends.
- If unsure, the **Automatically choose connection type** cable (lightning bolt) picks one.

Link lights: **green** = up, **orange** = switch port still working out loop protection
(Spanning Tree; it goes green after ~30 s), **red** = down (wrong cable, port shut down,
or no power).

### Speed tips
- Speed up waiting: **Fast Forward Time** button (bottom bar) skips STP/DHCP delays.
- `Ctrl+C` / `Ctrl+Shift+6` stops a hung ping or lookup in the CLI.
- **Tab** completes commands, `?` lists options, abbreviations work (`conf t`, `int g0/0`,
  `sh ip int br`).
- `do` runs show commands from config mode: `do show ip int brief`.
- `no ip domain-lookup` stops mistyped commands from freezing the CLI for ~30 s.
- Paste a block of commands into the CLI to configure fast — keep your own snippets in a
  text file.

---

## 2. CLI modes

```
Router>                       user EXEC          → enable
Router#                       privileged EXEC    → configure terminal
Router(config)#               global config      → interface g0/0 / line vty 0 4 / router ospf 1
Router(config-if)#            interface config
exit   = up one level         end (or Ctrl+Z) = back to Router#
```

**Always save**: `copy running-config startup-config` (or `write memory` / `wr`).
Some activities only score the saved config, and reloading without saving loses
everything.

---

## 3. Basic device setup (almost always scored)

```
enable
configure terminal
hostname R1
no ip domain-lookup
enable secret Class123               ! use secret, NOT "enable password"
service password-encryption          ! hides plaintext passwords in show run
banner motd #Authorized access only!#
security passwords min-length 8      ! routers only

line console 0
 password Cisco123
 login
 logging synchronous                 ! stops log messages breaking your typing
 exec-timeout 5 0
 exit
line vty 0 15                        ! switches often 0 15, some routers 0 4
 password Cisco123
 login
 exec-timeout 5 0
 exit
end
copy running-config startup-config
```

Exact text matters: hostnames, passwords and banners are **case-sensitive**. Copy them
from the instructions character for character.

---

## 4. SSH (instead of Telnet)

```
hostname R1                         ! must not be default "Router"
ip domain-name cyberpatriot.org     ! use the domain the instructions give
username Admin secret Adm1nPass     ! local user (privilege 15 if asked: username Admin privilege 15 secret …)
crypto key generate rsa             ! answer 1024 (or 2048 if asked)
ip ssh version 2
ip ssh time-out 60
ip ssh authentication-retries 3
login block-for 120 attempts 3 within 60   ! brute-force protection, often scored

line vty 0 15
 transport input ssh                ! blocks telnet
 login local                        ! use the local username database
```
Test from a PC: Desktop → Command Prompt → `ssh -l Admin 192.168.1.1`.

---

## 5. Interfaces and IP addressing

### Router interface
```
interface g0/0
 description LAN to S1
 ip address 192.168.10.1 255.255.255.0
 no shutdown                         ! router ports are OFF by default
```

### Switch management IP (the switch itself, for SSH)
```
interface vlan 1                     ! or the management VLAN they give, e.g. vlan 99
 ip address 192.168.10.2 255.255.255.0
 no shutdown
exit
ip default-gateway 192.168.10.1
```

### PCs
Desktop → **IP Configuration** → Static: IP, Subnet Mask, Default Gateway, DNS Server.
Or choose **DHCP** if a DHCP server exists.

### IPv6 (if asked)
```
ipv6 unicast-routing                 ! global, on routers
interface g0/0
 ipv6 address 2001:db8:acad:1::1/64
 ipv6 address fe80::1 link-local
```

---

## 6. Switch security

### Unused ports
```
interface range f0/10 - 24
 switchport mode access
 switchport access vlan 999          ! a "black hole" VLAN if they name one
 shutdown
```

### Port security
```
interface f0/1
 switchport mode access              ! required before port-security
 switchport port-security
 switchport port-security maximum 2
 switchport port-security mac-address sticky
 switchport port-security violation restrict   ! or shutdown / protect, as asked
```
Check: `show port-security interface f0/1`, `show port-security address`.
Re-enable a port that got err-disabled: `shutdown` then `no shutdown` on it.

### Spanning Tree protection on PC-facing ports
```
interface range f0/1 - 9
 spanning-tree portfast
 spanning-tree bpduguard enable
```

### DHCP snooping (stops rogue DHCP servers)
```
ip dhcp snooping
ip dhcp snooping vlan 10,20
no ip dhcp snooping information option
interface g0/1                       ! the uplink toward the REAL DHCP server
 ip dhcp snooping trust
interface range f0/1 - 24
 ip dhcp snooping limit rate 6
```

### Disable trunk negotiation on access ports
```
interface range f0/1 - 24
 switchport mode access
 switchport nonegotiate
```

---

## 7. VLANs and trunks

```
vlan 10
 name Sales
vlan 20
 name IT
vlan 99
 name Management
exit

interface range f0/1 - 5
 switchport mode access
 switchport access vlan 10

interface g0/1                       ! link to another switch or router
 switchport mode trunk
 switchport trunk native vlan 99     ! must match on BOTH ends
 switchport trunk allowed vlan 10,20,99
```
Check: `show vlan brief` (access ports), `show interfaces trunk` (trunks — trunk ports
don't appear in `show vlan brief`).

### Router-on-a-stick (routing between VLANs)
Switch port to the router = trunk. On the router:
```
interface g0/0
 no shutdown                         ! no IP on the physical interface
interface g0/0.10
 encapsulation dot1Q 10
 ip address 192.168.10.1 255.255.255.0
interface g0/0.20
 encapsulation dot1Q 20
 ip address 192.168.20.1 255.255.255.0
interface g0/0.99
 encapsulation dot1Q 99 native
 ip address 192.168.99.1 255.255.255.0
```
Each VLAN's PCs use their subinterface IP as the default gateway.

### Layer 3 switch (instead of router-on-a-stick)
```
ip routing
interface vlan 10
 ip address 192.168.10.1 255.255.255.0
```

---

## 8. Routing

### Static routes
```
ip route 192.168.30.0 255.255.255.0 10.0.0.2      ! network, mask, next-hop
ip route 0.0.0.0 0.0.0.0 203.0.113.1              ! default route (to the ISP/internet)
```

### OSPF
```
router ospf 1
 router-id 1.1.1.1
 network 192.168.10.0 0.0.0.255 area 0            ! wildcard = inverse of mask
 network 10.0.0.0 0.0.0.3 area 0
 passive-interface g0/0                           ! LAN ports: no OSPF hellos to PCs
 default-information originate                    ! share a default route, if asked
```
Wildcard = 255.255.255.255 − mask. `/24` → `0.0.0.255`, `/30` → `0.0.0.3`.

OSPF authentication (sometimes scored):
```
interface s0/0/0
 ip ospf message-digest-key 1 md5 OspfKey1
router ospf 1
 area 0 authentication message-digest
```

Check: `show ip route` (O = OSPF, S = static, C = connected), `show ip ospf neighbor`,
`show ip protocols`.

---

## 9. DHCP on a router

```
ip dhcp excluded-address 192.168.10.1 192.168.10.10   ! keep gateway/servers out of the pool
ip dhcp pool SALES
 network 192.168.10.0 255.255.255.0
 default-router 192.168.10.1
 dns-server 192.168.50.10
 domain-name cyberpatriot.org
```
If the DHCP server is on a different network, on the router interface facing the clients:
`ip helper-address <DHCP server IP>`.

Check: `show ip dhcp binding`, `show ip dhcp pool`. On the PC, flip to Static then back
to DHCP to renew.

---

## 10. Access control lists (ACLs)

Rules are checked top-down; the first match wins; there's an invisible **`deny any`** at the end.

### Standard ACL (source only) — place **close to the destination**
```
ip access-list standard VTY-ADMIN
 permit host 192.168.10.5
 deny any
line vty 0 15
 access-class VTY-ADMIN in                 ! restrict who can SSH to the device (very common)
```

### Extended ACL (source, destination, protocol, port) — place **close to the source**
```
ip access-list extended BLOCK-FTP
 deny tcp 192.168.20.0 0.0.0.255 host 192.168.50.20 eq ftp
 permit tcp 192.168.20.0 0.0.0.255 host 192.168.50.20 eq www
 permit icmp any any
 permit ip any any
interface g0/0.20
 ip access-group BLOCK-FTP in
```
Port keywords: `eq www` (80), `eq 443`, `eq ftp` (21), `eq 22`, `eq telnet` (23),
`eq domain` (53), `eq smtp` (25), `eq pop3` (110).

Numbered versions: standard 1–99, extended 100–199 (`access-list 101 deny tcp ...`).

Check: `show access-lists` (shows match counts), `show ip interface g0/0`.

Editing a named ACL: `ip access-list extended NAME` then `no 20` to remove line 20,
`15 permit ...` to insert between 10 and 20.

---

## 11. NAT / PAT (sharing one public IP)

```
interface g0/0
 ip nat inside                       ! LAN side
interface s0/0/0
 ip nat outside                      ! ISP side

access-list 1 permit 192.168.0.0 0.0.255.255
ip nat inside source list 1 interface s0/0/0 overload       ! PAT

ip nat inside source static 192.168.50.10 203.0.113.10       ! static NAT for a public server
```
Check: `show ip nat translations` (generate traffic first), `show ip nat statistics`.

---

## 12. Logging, time, AAA

```
! NTP + timestamps
ntp server 192.168.50.10
service timestamps log datetime msec

! Syslog
logging host 192.168.50.10
logging trap warnings

! AAA with a RADIUS or TACACS+ server (server configured under Services → AAA)
aaa new-model
radius-server host 192.168.50.10 key RadiusKey1
aaa authentication login default group radius local
! TACACS+ version:
! tacacs-server host 192.168.50.10 key TacKey1
! aaa authentication login default group tacacs+ local
```
In PT the server's AAA client entry must use the **router's IP and the same key**.

---

## 13. End devices and servers

- **Server → Services**: turn **off** services that aren't needed (HTTP, FTP, Telnet,
  Email…), turn **on** only what's asked. For FTP, remove/rename the default `cisco` user
  and set strong passwords with only the permissions needed.
- **DNS service**: add A records (name → IP). Test from a PC with
  `nslookup www.example.com` or by browsing to the name.
- **Wireless router (home router, e.g. WRT300N)** → GUI tab:
  - Change the default admin password (Administration tab).
  - Wireless security: **WPA2 Personal**, AES, strong passphrase.
  - Change the SSID from the default; disable SSID broadcast only if asked.
  - Disable remote management.
  - Laptops connect via Desktop → **PC Wireless** with the same SSID/passphrase.
- **Firewall on PCs/servers** (Desktop → Firewall) can be scored too.

---

## 14. Troubleshooting order

1. **Lights**: red link → wrong cable, port `shutdown`, or device off.
2. `show ip interface brief` — every used interface should be **up / up** with the right IP.
   - `administratively down` → `no shutdown`.
   - `up/down` on serial → check the cable/clock rate on the DCE side.
3. **PC IP config**: right IP, mask, **default gateway**, DNS. `ipconfig /all` on the PC.
4. **Ping step by step**: PC → its gateway → the next router → destination. Where it
   stops is where the problem is. The first ping or two often time out (ARP) — try again.
5. `show vlan brief` / `show interfaces trunk` — port in the right VLAN? Trunk up with
   the right allowed/native VLANs?
6. `show ip route` — does each router have a route to the destination *and back*?
7. `show access-lists` — is an ACL blocking it? Watch the match counters.
8. **Simulation mode**: send a PDU (envelope icon, click source then destination) and step
   through to see exactly where the packet gets dropped and why (click the packet).

Useful show commands:
```
show running-config            show ip interface brief       show interfaces status
show vlan brief                show interfaces trunk         show mac address-table
show ip route                  show ip ospf neighbor         show cdp neighbors
show port-security             show access-lists             show ip nat translations
show ip dhcp binding           show ip ssh                   show users
```

---

## 15. Scoring tips

- Read **every** requirement before starting; do the quick ones (hostnames, passwords,
  banners, `no shutdown`) first.
- Check results after each section so you know what's still missing.
- Item still not counting? Compare the exact spelling/case, the exact interface number,
  and whether it wants a named or numbered ACL / a specific ACL number.
- Don't delete devices or cables in the activity unless told to — the scoring tracks
  specific devices.
- Save the running config on every device (`wr`) and save the `.pka` file (Ctrl+S).
- Practice: Cisco NetAcad's free Packet Tracer labs (the "Skills Integration Challenge"
  and "Configure Secure Passwords and SSH" style labs) are very close to competition tasks.
