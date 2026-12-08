# cp

CyberPatriot training and stuff: checklists, study notes and helper scripts for hardening the
competition images (Windows 10/11, Windows Server, Linux) and for the Cisco / Packet Tracer
part.

> **AI is banned during CyberPatriot competition** (CP19 rulebook, pp. 32–33 — see
> [INFO.md](INFO.md)). Study this material *before* a round. Check the current rules before
> using any pre-written script in a scored round.

## Where to start

1. Read [septips/general/competition-strategy.md](septips/general/competition-strategy.md) —
   how to split the team and the order to work in.
2. Read [septips/general/forensics-basics.md](septips/general/forensics-basics.md) —
   forensics questions come first on every image.
3. Skim the summary at the top of [septips/general/cp19-rules-book.md](septips/general/cp19-rules-book.md),
   especially the AI rules and what you may use during a round.
4. Open the checklist for your image:

| Image | Checklist | Forensics | Final sweep | Scripts |
|---|---|---|---|---|
| Windows 10/11 | [checklist](septips/windows/checklist.md) | [forensics](septips/windows/forensics.md) | [scored items](septips/windows/scored-items.md) | [`Windows/`](Windows) |
| Windows Server 2019/2022 | [checklist](septips/windows-server/checklist.md) (extras on top of Windows) | [forensics](septips/windows/forensics.md) | [scored items](septips/windows-server/scored-items.md) | [`Windows/`](Windows) |
| Linux (Ubuntu / Mint / Debian) | [checklist](septips/linux/checklist.md) | [forensics](septips/linux/forensics.md) | [scored items](septips/linux/scored-items.md) | [`cp-harden.sh`](septips/scripts/cp-harden.sh) |
| Cisco | [networking basics](septips/cisco/networking-basics.md) (quiz) | — | — | [Packet Tracer guide](septips/cisco/packet-tracer.md) |

## Layout

```
cp/
├── README.md          this file
├── INFO.md            resource index per OS + AI-ban warning
├── AGENTS.md          instructions for AI coding tools (CLAUDE.md loads it)
├── Windows/           Windows 10/11 scripts and notes
│   ├── Windows_process.txt     step-by-step order of work
│   ├── password_config.txt     net accounts password / lockout commands
│   ├── revencrypt.ps1          complexity on, reversible encryption off
│   ├── vidaud.ps1              find audio/video files in C:\Users
│   ├── wordlist_finder.ps1     search apps/processes/services/tasks/files for words.txt hits
│   └── words.txt               wordlist of hacking tools / malware names
└── septips/           study docs, split by OS (index: septips/README.md)
    ├── general/       strategy, forensics basics, CP19 rules book (Markdown + summary)
    ├── cisco/         quiz theory, Packet Tracer guide
    ├── windows/       checklist, forensics, scored items
    ├── windows-server/ checklist, scored items
    ├── linux/         checklist, forensics, scored items
    └── scripts/       cp-harden.sh (Debian/Mint helper, try --dry-run first)
```

## Using the Windows scripts

Run PowerShell **as Administrator**. `wordlist_finder.ps1` reads `C:\Temp\words.txt` and
writes `C:\Temp\hits.csv`, so create `C:\Temp` and copy `words.txt` there first. If
scripts are blocked, run `Set-ExecutionPolicy -Scope Process Bypass` in that window.

## Using the Linux script

```bash
chmod +x cp-harden.sh
./cp-harden.sh --dry-run    # practice: nothing is changed
sudo ./cp-harden.sh
```
