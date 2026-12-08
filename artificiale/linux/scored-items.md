# Commonly scored vulnerabilities: Linux

Final sweep when you're stuck. Tick each line off on paper.
Details for each item are in `checklist.md`.

## Accounts
- [ ] Forensics questions answered
- [ ] Unauthorized user removed (often 1–3 of them)
- [ ] Unauthorized admin removed from `sudo` / `adm` (often 1–2)
- [ ] User added to `sudo` who should be admin (README lists them)
- [ ] Insecure/blank passwords changed
- [ ] Extra UID 0 user removed
- [ ] Bad `/etc/sudoers` entry removed (`NOPASSWD`, unauthorized user)
- [ ] Root account locked
- [ ] Guest account disabled (LightDM)

## Policy
- [ ] `PASS_MAX_DAYS` / `PASS_MIN_DAYS` / `PASS_WARN_AGE` in `/etc/login.defs`
- [ ] `nullok` removed from PAM
- [ ] pwquality / cracklib installed and configured
- [ ] Password history (`remember=`) set
- [ ] Account lockout via faillock

## Updates and protection
- [ ] Automatic updates enabled
- [ ] OS updates installed
- [ ] Required app updated (Firefox etc.)
- [ ] Bad APT source removed
- [ ] UFW enabled
- [ ] `sysctl` hardening (`tcp_syncookies`, `ip_forward`, redirects)
- [ ] AppArmor enabled
- [ ] auditd installed and running

## Services
- [ ] Unneeded service disabled/removed (FTP, Telnet, Apache/nginx, Samba, SNMP…)
- [ ] Required service secured (not removed!)
- [ ] SSH: `PermitRootLogin no`
- [ ] SSH: unknown `authorized_keys` removed
- [ ] Apache `ServerTokens Prod` / `ServerSignature Off`
- [ ] vsftpd anonymous disabled
- [ ] Samba guest access disabled

## Software and files
- [ ] Hacking tool removed (often 1–3)
- [ ] Game / non-work software removed
- [ ] Prohibited media file deleted (mp3 / mp4 / etc.)
- [ ] Plaintext password / credit-card / PII file deleted
- [ ] Browser hardened (popup blocker, phishing protection, no saved passwords)

## Backdoors and permissions
- [ ] Malicious cron job / systemd service removed
- [ ] Netcat / reverse-shell listener removed
- [ ] Bad alias in `.bashrc` removed
- [ ] SUID bit removed from something that shouldn't have it
- [ ] `/etc/shadow` permissions fixed
- [ ] Hosts file cleaned
