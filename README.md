# cp

CyberPatriot training and stuff: checklists, study notes and helper scripts for hardening the
competition images (Windows 10/11, Windows Server, Linux) and for the Cisco / Packet Tracer
part.

> **AI is banned during CyberPatriot competition** (CP19 rulebook, pp. 32–33 — see
> [INFO.md](INFO.md)). Study this material *before* a round.
>
> - Anything made wholly or partly with AI can't be used in a round (rule 3010.4.D). That
>   includes `artificiale/scripts/cp-harden.sh` and `cp-harden.ps1`: they're for practice only.
> - Don't open this repo during a round. Rule 3011 bans resources "staged at an internet
>   location by the team". Bring your own (non-AI) scripts on a USB drive or on paper instead.

## Where to start

1. Read [artificiale/general/competition-strategy.md](artificiale/general/competition-strategy.md) —
   how to split the team and the order to work in.
2. Read [artificiale/general/forensics-basics.md](artificiale/general/forensics-basics.md) —
   forensics questions come first on every image.
3. Skim the summary at the top of [artificiale/general/cp19-rules-book.md](artificiale/general/cp19-rules-book.md),
   especially the AI rules and what you may use during a round.
4. Open the checklist for your image:

| Image | Checklist | Forensics | Final sweep | Scripts |
|---|---|---|---|---|
| Windows 10/11 | [checklist](artificiale/windows/checklist.md) | [forensics](artificiale/windows/forensics.md) | [scored items](artificiale/windows/scored-items.md) | [`Windows/`](Windows), [`cp-harden.ps1`](artificiale/scripts/cp-harden.ps1) (practice only) |
| Windows Server 2019/2022 | [checklist](artificiale/windows-server/checklist.md) (extras on top of Windows) | [forensics](artificiale/windows/forensics.md) | [scored items](artificiale/windows-server/scored-items.md) | [`Windows Server/`](<Windows Server>), [`cp-harden.ps1`](artificiale/scripts/cp-harden.ps1) (practice only) |
| Linux (Ubuntu / Mint / Debian) | [checklist](artificiale/linux/checklist.md) | [forensics](artificiale/linux/forensics.md) | [scored items](artificiale/linux/scored-items.md) | [`Linux (debian)/`](<Linux (debian)>), [`cp-harden.sh`](artificiale/scripts/cp-harden.sh) (practice only) |
| Cisco | [networking basics](artificiale/cisco/networking-basics.md) (quiz) | — | — | [Packet Tracer guide](artificiale/cisco/packet-tracer.md) |

## Layout

```
cp/
├── README.md          this file
├── INFO.md            resource index per OS + AI-ban warning
├── AGENTS.md          instructions for AI coding tools (CLAUDE.md loads it)
├── Windows/           Windows 10/11 scripts and notes
│   ├── Windows_process.txt     step-by-step order of work (Guest off, Defender check, then policy)
│   ├── password_config.txt     net accounts password / lockout commands (60-day max age, lockout window)
│   ├── revencrypt.ps1          complexity on, reversible encryption off
│   ├── vidaud.ps1              find audio/video files in C:\Users
│   ├── wordlist_finder.ps1     search apps/processes/services/tasks/files for words.txt hits
│   └── words.txt               wordlist of hacking tools / malware names
├── Windows Server/    Windows Server 2019/2022 scripts and notes
│   ├── Windows server process.txt  step-by-step order of work
│   ├── basics.ps1              firewall on, SMBv1 off, RDP NLA, audit all, Defender scan
│   ├── DC.ps1                  domain password / lockout policy (domain controllers)
│   ├── DCextra.txt             disable Guest, stop Print Spooler
│   ├── review.txt              commands to list roles, shares, open ports, services, DNS zones
│   └── (same password_config, revencrypt, vidaud, wordlist_finder, words.txt as Windows/)
├── Linux (debian)/    Debian scripts and notes
│   ├── Debian process.txt      step-by-step order of work
│   ├── user_config.txt         user / admin commands, list UID 0 (hidden admin) accounts
│   ├── password_config.txt     password age, pwquality, faillock lockout, history (backs up /etc/pam.d)
│   ├── portblock.txt           one-line ufw deny for common ports (check the README first)
│   ├── scan.sh                 search the system for words.txt hits (writes ~/hits.txt)
│   ├── scan_downs.txt          install and run ClamAV, rkhunter, chkrootkit
│   ├── vidaud.sh               find audio/video files (writes ~/media.txt)
│   └── words.txt               wordlist of hacking tools / malware names
└── artificiale/       study docs, split by OS (index: artificiale/README.md)
    ├── general/       strategy, forensics basics, CP19 rules book (PDF, Markdown + summary)
    ├── cisco/         quiz theory, Packet Tracer guide
    ├── windows/       checklist, forensics, scored items
    ├── windows-server/ checklist, scored items
    ├── linux/         checklist, forensics, scored items
    └── scripts/       cp-harden.sh (Debian/Mint) and cp-harden.ps1 (Windows), practice only;
                       script-stuff.md lists their dry-run flags, logs and backups
```

## Password policy values

Target numbers used across the configs. `Windows/password_config.txt` only sets length, max
age and lockout; add `/minpwage:1 /uniquepw:24` for the rest.

| Setting | Value |
|---|---|
| Max password age | 60 days |
| Min password age | 1 day |
| Min length | 14 |
| Password history | 24 |
| Lockout | 5 bad tries, locked 15 min, 15 min window |

## Using the Windows scripts

Same for `Windows/` and `Windows Server/`. Run PowerShell **as Administrator**. `wordlist_finder.ps1` reads `C:\Temp\words.txt` and
writes `C:\Temp\hits.csv`, so create `C:\Temp` and copy `words.txt` there first. If
scripts are blocked, run `Set-ExecutionPolicy -Scope Process Bypass` in that window.

On Server, take a snapshot before running `basics.ps1` or `DC.ps1`. `DC.ps1` only works on a
domain controller.

`artificiale/scripts/cp-harden.ps1` is the Windows version of `cp-harden.sh`. It's AI-made, so
it's for practice images only, and it hasn't been tested on a real image yet:

```powershell
.\cp-harden.ps1 -DryRun    # practice: nothing is changed
.\cp-harden.ps1
```

## Using the Linux scripts

Follow `Linux (debian)/Debian process.txt`. Put `words.txt` in your home folder, then run
`sudo bash scan.sh`. Hits go to `~/hits.txt`; expect false positives.

`password_config.txt` edits PAM. Take a snapshot and keep a root terminal open, then run
one section at a time, in order. It backs up `/etc/pam.d` to `/root/pam.d.bak` first. The
check at the end should print 4 lines; if not, edit the files by hand. Unlock a user with
`sudo faillock --user USERNAME --reset`.

Check `portblock.txt` against the README before running it: it blocks SSH, FTP, SMB, RDP
and database ports.

`artificiale/scripts/cp-harden.sh` is the menu script. It's AI-made, so practice images only:

```bash
chmod +x cp-harden.sh
./cp-harden.sh --dry-run    # practice: nothing is changed
sudo ./cp-harden.sh
```
