# septips

CyberPatriot study notes, checklists and tips. Read these **before** a round, because the
rules ban AI during competition (see `../INFO.md`). Anything here is meant to be learned or
printed for practice, not looked up live with an AI tool.

## Contents

| File | What it covers |
|------|----------------|
| [00-competition-strategy.md](00-competition-strategy.md) | How to run a round: time, roles, order of work, what not to break |
| [01-forensics-questions.md](01-forensics-questions.md) | How to solve the forensics questions (do these first) |
| [02-windows-10-11.md](02-windows-10-11.md) | Full Windows 10/11 hardening checklist with commands |
| [03-windows-server.md](03-windows-server.md) | Extra items for Windows Server 2019/2022 (AD, roles, DNS, IIS…) |
| [04-linux.md](04-linux.md) | Ubuntu/Mint/Debian hardening checklist with commands |
| [05-common-scored-items.md](05-common-scored-items.md) | The vulnerabilities that show up over and over, in one list |
| [06-cisco-networking.md](06-cisco-networking.md) | Quick notes for the Cisco / Packet Tracer and quiz part |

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
