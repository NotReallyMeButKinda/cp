# artificiale

CyberPatriot study notes, checklists and tips. Read these **before** a round, because the
rules ban AI during competition (see `../INFO.md`). Anything here is meant to be learned or
printed for practice, not looked up live with an AI tool.

## Contents

Start with `general/`, then go to the folder for your image.

### `general/` (every team member)
| File | What it covers |
|------|----------------|
| [competition-strategy.md](general/competition-strategy.md) | How to run a round: time, roles, order of work, what not to break |
| [forensics-basics.md](general/forensics-basics.md) | How forensics questions work and how to spot encodings |
| [cp19-rules-book.md](general/cp19-rules-book.md) | CP19 Rules Book as Markdown, with a summary up top (AI rules, allowed resources, penalties, advancement) |

### `cisco/` (Cisco quiz and Packet Tracer)
| File | What it covers |
|------|----------------|
| [networking-basics.md](cisco/networking-basics.md) | Quiz theory: OSI, ports, subnetting, IOS quick reference |
| [packet-tracer.md](cisco/packet-tracer.md) | Using PT, SSH, VLANs, routing, DHCP, ACLs, NAT, switch security, troubleshooting |

### `windows/` (Windows 10/11)
| File | What it covers |
|------|----------------|
| [checklist.md](windows/checklist.md) | Full hardening checklist with commands |
| [forensics.md](windows/forensics.md) | PowerShell commands for forensics questions (also used on Server) |
| [scored-items.md](windows/scored-items.md) | Tick-off list of commonly scored problems |

### `windows-server/` (Server 2019/2022)
| File | What it covers |
|------|----------------|
| [checklist.md](windows-server/checklist.md) | Extras on top of the Windows checklist (AD, roles, DNS, IIS…) |
| [scored-items.md](windows-server/scored-items.md) | Server-only scored problems |

### `linux/` (Ubuntu / Mint / Debian)
| File | What it covers |
|------|----------------|
| [checklist.md](linux/checklist.md) | Full hardening checklist with commands |
| [forensics.md](linux/forensics.md) | Bash commands for forensics questions |
| [scored-items.md](linux/scored-items.md) | Tick-off list of commonly scored problems |

### `scripts/` (practice helpers)
| File | What it covers |
|------|----------------|
| [cp-harden.sh](scripts/cp-harden.sh) | Debian/Mint menu script. Swipe left/right through users, admins, prohibited apps (incl. snaps/flatpaks) and prohibited files; checks for APT repos locked to an old release, password/lockout policy, firewall, updates, sysctl, services, SSH, cron/systemd/alias backdoors, SUID and file permissions. Nothing changes until you confirm, and changed files are backed up to `/root/cp-backups/`. Run `sudo ./cp-harden.sh --dry-run` first |
| [cp-harden.ps1](scripts/cp-harden.ps1) | Windows 10/11 and Server version of cp-harden.sh, same menu and swipe keys. Swipe users and admins (local or Active Directory on a DC), prohibited programs and Store apps, prohibited files; checks Windows Update blocks (paused, deferred, pinned version, WSUS, disabled services), password/lockout/audit policy, security options, Defender, firewall, SMB, RDP, risky services, shares, features, and backdoors (scheduled tasks, Run keys, services, sticky keys/IFEO, WMI, listeners, hosts). Backups go to `C:\Temp\cp-backups\`. Not tested on a real image yet. Run `.\cp-harden.ps1 -DryRun` as Administrator first |

## The 10 rules that win most points

1. **Read the README on the desktop twice.** It lists authorized users, admins, required
   services and software. Anything not listed there is a candidate for removal — anything
   listed must be kept working.
2. **Do the forensics questions first.** Fixing the image can destroy the evidence the
   question asks about.
3. **Never delete or disable your own account**, and do not change the password of the
   account you are logged in as unless the README says to.
4. **Do not remove critical services** the README names (e.g. "this is a web server" means
   keep Apache/IIS running).
5. **Check the scoring report after every few changes.** If points go *down*, undo the last
   thing you did — that is a penalty.
6. **Users and groups are easy points.** Remove unauthorized users, demote unauthorized
   admins, set strong passwords for everyone.
7. **Password / lockout / audit policy** is almost always scored.
8. **Updates**: OS updates, auto-update settings, and updating the specific apps the README
   mentions (browser, Notepad++, Firefox, etc.).
9. **Hunt for prohibited files and hacking tools** (mp3/mp4, password lists, netcat,
   Wireshark, John the Ripper, etc.).
10. **Firewall on, remote access off** unless the README needs it.

## Notes on the existing scripts in `../Windows`

- `Windows_process.txt` step 5.1 says `Start-MpScan -ScanType FillScan` — the correct value
  is **`FullScan`** (or `QuickScan`). `FillScan` will error.
- `wordlist_finder.ps1` expects `words.txt` at `C:\Temp\words.txt` and writes
  `C:\Temp\hits.csv`. Create `C:\Temp` first (`revencrypt.ps1` does this) or copy the
  file there manually. The full-drive file walk is slow — start it early and do other work
  while it runs.
- `revencrypt.ps1` keeps a backup at `C:\Temp\secpol.bak`. To roll back:
  `secedit /configure /db C:\Temp\restore.sdb /cfg C:\Temp\secpol.bak /areas SECURITYPOLICY`
