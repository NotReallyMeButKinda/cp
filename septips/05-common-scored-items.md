# Commonly scored vulnerabilities

Use this as a final sweep when you're stuck. Tick each line off on paper.

## Both OSes

- [ ] Forensics questions answered
- [ ] Unauthorized user removed (often 1–3 of them)
- [ ] Unauthorized admin demoted (often 1–2)
- [ ] User added to admin who should be admin (README lists them)
- [ ] Insecure/blank passwords changed
- [ ] Guest account disabled
- [ ] Root/built-in Administrator disabled or locked
- [ ] Minimum password length set
- [ ] Maximum password age set
- [ ] Password history set
- [ ] Password complexity enabled
- [ ] Account lockout threshold set
- [ ] Firewall enabled
- [ ] Automatic updates enabled
- [ ] OS updates installed
- [ ] Required app updated (Firefox / Chrome / Thunderbird / Notepad++ / etc.)
- [ ] Hacking tool removed (often 1–3)
- [ ] Game / non-work software removed
- [ ] Prohibited media file deleted (mp3 / mp4 / etc.)
- [ ] Plaintext password / credit-card / PII file deleted
- [ ] Unneeded service disabled (FTP, Telnet, web, SNMP, Remote Registry, Samba…)
- [ ] Required service secured (not removed!)
- [ ] Backdoor removed (netcat listener, malicious scheduled task / cron job)
- [ ] Malicious startup item removed
- [ ] Hosts file cleaned
- [ ] Browser hardened (popup blocker, phishing protection, no saved passwords)

## Windows only

- [ ] Audit policy (logon events, account management, policy change, etc.) enabled
- [ ] Reversible encryption disabled
- [ ] Defender real-time protection on / exclusions removed
- [ ] SmartScreen on
- [ ] UAC at highest level
- [ ] Remote Desktop / Remote Assistance disabled (if not required)
- [ ] RDP Network Level Authentication on (if RDP required)
- [ ] SMBv1 disabled
- [ ] Unauthorized share removed
- [ ] "Do not display last user name" enabled
- [ ] "Limit local account use of blank passwords" enabled
- [ ] Anonymous SAM enumeration disabled
- [ ] LAN Manager hash not stored / NTLMv2 only
- [ ] Sticky keys (`sethc.exe`) / utilman backdoor fixed
- [ ] Telnet / TFTP client feature removed
- [ ] AutoPlay disabled
- [ ] (Server) unauthorized Domain Admin removed
- [ ] (Server) DNS zone transfers restricted
- [ ] (Server) unneeded role/feature removed

## Linux only

- [ ] Extra UID 0 user removed
- [ ] Bad `/etc/sudoers` entry removed (`NOPASSWD`, unauthorized user)
- [ ] `nullok` removed from PAM
- [ ] pwquality / cracklib installed and configured
- [ ] `PASS_MAX_DAYS` / `PASS_MIN_DAYS` / `PASS_WARN_AGE` in `/etc/login.defs`
- [ ] Account lockout via faillock
- [ ] UFW enabled
- [ ] SSH: `PermitRootLogin no`
- [ ] SSH: unknown `authorized_keys` removed
- [ ] Guest account disabled (LightDM)
- [ ] `/etc/shadow` permissions fixed
- [ ] SUID bit removed from something that shouldn't have it
- [ ] Malicious cron job removed
- [ ] Bad alias in `.bashrc` removed
- [ ] `sysctl` hardening (`tcp_syncookies`, `ip_forward`, redirects)
- [ ] Apache `ServerTokens Prod` / `ServerSignature Off`
- [ ] vsftpd anonymous disabled
- [ ] Samba guest access disabled
- [ ] Bad APT source removed
- [ ] auditd installed and running
