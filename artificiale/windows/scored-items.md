# Commonly scored vulnerabilities: Windows 10/11

Final sweep when you're stuck. Tick each line off on paper.
Details for each item are in `checklist.md`.

## Accounts
- [ ] Forensics questions answered
- [ ] Unauthorized user removed (often 1–3 of them)
- [ ] Unauthorized admin demoted (often 1–2)
- [ ] User added to admin who should be admin (README lists them)
- [ ] Insecure/blank passwords changed
- [ ] Guest account disabled
- [ ] Built-in Administrator disabled

## Policy
- [ ] Minimum password length set
- [ ] Maximum password age set
- [ ] Password history set
- [ ] Password complexity enabled
- [ ] Reversible encryption disabled
- [ ] Account lockout threshold set
- [ ] Audit policy (logon events, account management, policy change, etc.) enabled
- [ ] UAC at highest level
- [ ] "Do not display last user name" enabled
- [ ] "Limit local account use of blank passwords" enabled
- [ ] Anonymous SAM enumeration disabled
- [ ] LAN Manager hash not stored / NTLMv2 only

## Updates and protection
- [ ] Automatic updates enabled
- [ ] OS updates installed
- [ ] Required app updated (Firefox / Chrome / Thunderbird / Notepad++ / etc.)
- [ ] Defender real-time protection on / exclusions removed
- [ ] SmartScreen on
- [ ] Firewall enabled

## Services and features
- [ ] Unneeded service disabled (FTP, Telnet, IIS, SNMP, Remote Registry…)
- [ ] Required service secured (not removed!)
- [ ] Remote Desktop / Remote Assistance disabled (if not required)
- [ ] RDP Network Level Authentication on (if RDP required)
- [ ] SMBv1 disabled
- [ ] Telnet / TFTP client feature removed
- [ ] Unauthorized share removed
- [ ] AutoPlay disabled

## Software and files
- [ ] Hacking tool removed (often 1–3)
- [ ] Game / non-work software removed
- [ ] Prohibited media file deleted (mp3 / mp4 / etc.)
- [ ] Plaintext password / credit-card / PII file deleted
- [ ] Browser hardened (popup blocker, phishing protection, no saved passwords)

## Backdoors
- [ ] Backdoor removed (netcat listener, malicious scheduled task)
- [ ] Malicious startup item / Run key removed
- [ ] Sticky keys (`sethc.exe`) / utilman backdoor fixed
- [ ] Hosts file cleaned
