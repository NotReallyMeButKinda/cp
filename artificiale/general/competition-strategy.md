# Competition strategy

## Before the round

- Know the rules for the current season (team size, allowed outside resources, no AI,
  no communicating with other teams). Printed/handwritten notes and your team's own
  scripts on a USB drive are allowed (rule 3011). Opening your own repo online during a
  round is **not** allowed, because it's a resource "staged at an internet location by the
  team". Nothing made with AI may be used in a round (3010.4.D).
- Practice on the practice images each team member is responsible for.
- Make sure every member can type the core commands **from memory**: `net user`,
  `net localgroup`, `secpol.msc`, `services.msc`, `sudo apt`, `ufw`, `passwd`, `chage`, etc.
- Have a printed copy of the checklists in this folder.

## Splitting the team

Typical 3-image round (Windows 10/11, Windows Server, Linux) + Cisco:

| Person | Image |
|--------|-------|
| A | Windows 10/11 |
| B | Windows Server |
| C | Linux (Ubuntu / Mint / Debian) |
| D–E (if you have them) | Cisco quiz / Packet Tracer, then help whoever is lowest on points |

Swap people onto an image when someone gets stuck for more than ~20 minutes.

## Order of work on each image

1. **Start the image, read the README, note the competition start time.**
2. Write down: authorized admins, authorized users, required services, required software,
   and any "do not" instructions.
3. **Forensics questions** (see `forensics.md` in your OS folder).
4. Users & groups (fast, nearly always scored).
5. Account/password/lockout policy, audit policy.
6. Start long-running stuff in the background: updates, AV full scan, the file-hunt script.
7. Firewall, services, remote access, sharing.
8. Prohibited software and media files.
9. Application hardening (browser, FTP/SSH/web server config).
10. Deeper stuff: registry, scheduled tasks/cron, startup items, backdoors, hosts file.

## Habits that save points

- **Check the score after every few fixes.** A drop means you caused a penalty — undo it.
- Keep a running list of what you changed (paper or a text file on the desktop) so you can
  undo things.
- Don't reboot in the last 10 minutes — updates can hang the VM.
- Don't run "harden everything" scripts from the internet. They break critical services and
  cost points, and many are against the spirit of the rules.
- Don't close the scoring report window; reopen it from the desktop shortcut if you do.
- If the VM freezes, don't panic — it usually comes back. CP19 allows snapshots (rule
  3012.5), so take one before risky changes and roll back if the image breaks. You may only
  run **one instance** of each image, and copying the whole image as a backup isn't allowed.
- Points are often hidden in the same category multiple times (e.g. 3 bad users, 2 bad
  admins). Keep going after the first one.

## When you're stuck

Go back through `scored-items.md` in your OS folder line by line. Most "missing" points are on that
list. Also re-read the README — it often hints at the last few (e.g. "the company uses
Firefox for all browsing" → Firefox settings are scored).
