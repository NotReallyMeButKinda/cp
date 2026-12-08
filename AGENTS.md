# AGENTS.md

Guidance for AI coding agents working in this repository.

## What this repo is

CyberPatriot training material: checklists, notes and helper scripts for hardening the
competition VMs (Windows 10/11, Windows Server 2019/2022, Linux) plus Cisco notes.

**AI use is banned during CyberPatriot competition** (see `INFO.md`). Agents help only with
preparing and maintaining study material *outside* competition. Never help someone solve a
live competition image, and keep that warning in the docs.

## Layout

| Path | Contents |
|------|----------|
| `README.md` | Short repo description |
| `INFO.md` | Index of resources per OS and the AI-ban warning — update it when adding resources |
| `Windows/` | Owner's Windows 10/11 scripts and notes (`*.ps1`, `words.txt`, `Windows_process.txt`, `password_config.txt`) |
| `artificiale/` | Study docs split by OS: `general/`, `cisco/`, `windows/`, `windows-server/`, `linux/`; indexed in `artificiale/README.md` |

## Rules

- Commit directly to `main`. Do not create branches or pull requests unless asked.
- Don't rewrite or reformat the owner's files in `Windows/` or `INFO.md` without being
  asked; point out problems instead (e.g. in `artificiale/README.md`).
- New docs in `artificiale/` go in the matching OS folder (or `general/` if they apply to all) and get a row in `artificiale/README.md`.
- Commands in docs must be accurate and safe to run on a competition image: prefer targeted
  fixes over "harden everything" scripts, and warn before anything that can lock a user out
  (PAM, lockout policy, RDP/SSH changes) or break a service the README might require.
- PowerShell scripts target Windows PowerShell 5.1, run as Administrator. Scripts that read
  or write files use `C:\Temp\` (e.g. `wordlist_finder.ps1` reads `C:\Temp\words.txt`).
- Linux commands target Ubuntu / Linux Mint / Debian (`apt`, `ufw`, `systemctl`).
- Keep the writing plain and short: these are read under time pressure by high schoolers.
