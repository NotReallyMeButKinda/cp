# Windows 10 / 11 checklist

Run PowerShell / cmd **as Administrator**. `secpol.msc` = Local Security Policy,
`gpedit.msc` = Group Policy, `lusrmgr.msc` = Local Users and Groups,
`services.msc` = Services, `wf.msc` = Firewall.

## 1. Forensics
Do these first — see `forensics.md` in this folder.

## 2. Users and groups

```cmd
:: list users
net user
:: list admins
net localgroup Administrators
:: remove unauthorized user
net user baduser /delete
:: demote unauthorized admin
net localgroup Administrators bob /delete
:: set password
net user alice "Str0ng!Passw0rd#2026"
:: disable Guest
net user Guest /active:no
:: disable built-in Administrator (if you aren't using it)
net user Administrator /active:no
```
(`::` comments only work at the start of a line. Don't paste them after a command.)

- Compare against the README: every user not listed → delete; every admin not listed as
  admin → remove from Administrators.
- Check other groups too: `Remote Desktop Users`, `Backup Operators`, `Power Users`.
- Make sure users are allowed to change password and "Password never expires" is **off**:
  `Set-LocalUser alice -PasswordNeverExpires $false` (PowerShell) or in `lusrmgr.msc`.
  (`wmic` is off by default on newer Windows 11, so don't rely on it.)
- Rename the built-in Administrator/Guest accounts sometimes scores
  (Security Options → "Accounts: Rename administrator account").

## 3. Account policies (`secpol.msc` → Account Policies)

**Password Policy**
| Setting | Value |
|---|---|
| Enforce password history | 24 |
| Maximum password age | 60–90 days |
| Minimum password age | 1 day |
| Minimum password length | 10–14 |
| Password must meet complexity requirements | Enabled |
| Store passwords using reversible encryption | **Disabled** |

**Account Lockout Policy**
| Setting | Value |
|---|---|
| Account lockout threshold | 5–10 invalid attempts |
| Account lockout duration | 15–30 min |
| Reset account lockout counter after | 15–30 min |

Quick command version, using the team's values (`../../Windows/password_config.txt` has the
same lockout line but leaves out `/minpwage` and `/uniquepw`):
```cmd
net accounts /minpwlen:14 /maxpwage:60 /minpwage:1 /uniquepw:24
net accounts /lockoutthreshold:5 /lockoutduration:15 /lockoutwindow:15
```
Complexity + reversible encryption aren't in `net accounts` → use `../../Windows/revencrypt.ps1`
or set them in `secpol.msc`.

## 4. Audit policy

`secpol.msc` → Local Policies → Audit Policy → set everything to **Success, Failure**.
Command version:
```cmd
auditpol /set /category:* /success:enable /failure:enable
```

## 5. Security Options (`secpol.msc` → Local Policies → Security Options)

Commonly scored:
- Accounts: Limit local account use of blank passwords to console logon only → **Enabled**
- Interactive logon: Do not display last user name → **Enabled**
- Interactive logon: Do not require CTRL+ALT+DEL → **Disabled**
- Network access: Do not allow anonymous enumeration of SAM accounts (and shares) → **Enabled**
- Network access: Let Everyone permissions apply to anonymous users → **Disabled**
- Network security: Do not store LAN Manager hash value → **Enabled**
- Network security: LAN Manager authentication level → **Send NTLMv2 response only. Refuse LM & NTLM**
- Shutdown: Allow system to be shut down without having to log on → **Disabled**
- User Account Control: all UAC settings **Enabled**; "Behavior of the elevation prompt for
  administrators" → **Prompt for consent on the secure desktop**

**User Rights Assignment**: check "Access this computer from the network", "Allow log on
through Remote Desktop Services", "Debug programs", "Take ownership", "Act as part of the
operating system" — remove Everyone/Guest/unauthorized users.

## 6. Updates

- Settings → Windows Update → Check for updates; make sure updates aren't paused.
- `services.msc` → **Windows Update** service → not Disabled (Manual/Automatic).
- Update apps the README mentions (Firefox, Chrome, Notepad++, 7-Zip, etc.) — download from
  the official site or use the app's built-in updater.

## 7. Windows Defender / Security

```powershell
Set-MpPreference -DisableRealtimeMonitoring $false
Update-MpSignature
Start-MpScan -ScanType FullScan     # slow; QuickScan is faster
Get-MpThreatDetection                # see what it found
```
- Windows Security → Virus & threat protection → Real-time, Cloud-delivered, Tamper
  protection **On**.
- Check exclusions: `Get-MpPreference | Select ExclusionPath,ExclusionProcess,ExclusionExtension`
  — malware often adds itself as an exclusion. Remove with `Remove-MpPreference -ExclusionPath "C:\bad"`.
- SmartScreen **on**.

## 8. Firewall

```powershell
Set-NetFirewallProfile -Profile Domain,Public,Private -Enabled True
Get-NetFirewallProfile | Select Name,Enabled
```
Look for suspicious inbound allow rules in `wf.msc` (e.g. "Allow all", rules for netcat).

## 9. Services (`services.msc`)

Disable (Stop + Startup type **Disabled**) unless the README requires them:

| Service | Why |
|---|---|
| Remote Registry | remote registry editing |
| Remote Desktop Services (TermService) | RDP — only if not required |
| Telnet | cleartext remote shell |
| FTP Publishing Service / Microsoft FTP Service | FTP server |
| SNMP Service / SNMP Trap | old network mgmt |
| World Wide Web Publishing (W3SVC) | IIS web server |
| UPnP Device Host, SSDP Discovery | network discovery |
| Simple TCP/IP Services | legacy |
| Internet Connection Sharing | |
| Remote Access Auto Connection / Routing and Remote Access | |

PowerShell:
```powershell
Stop-Service RemoteRegistry; Set-Service RemoteRegistry -StartupType Disabled
```

Also: Turn Windows features on or off (`optionalfeatures`) → uncheck **Telnet Client**,
**TFTP Client**, **SMB 1.0/CIFS**, **Internet Information Services** (if not needed).
```powershell
Disable-WindowsOptionalFeature -Online -FeatureName SMB1Protocol
```

## 10. Remote access

- System Properties (`sysdm.cpl`) → Remote → **Don't allow Remote Assistance** and
  **Don't allow remote connections** (unless RDP is required).
- If RDP *is* required: enable **Network Level Authentication**.

## 11. Shares

```cmd
net share                 :: list
net share BadShare /delete
```
Leave the default admin shares (`C$`, `ADMIN$`, `IPC$`) alone.

## 12. Prohibited software & files

- Settings → Apps → uninstall anything the README doesn't authorize: games, hacking tools
  (Wireshark, Nmap, Cain & Abel, John the Ripper, Hashcat, netcat, Angry IP Scanner),
  P2P/torrent clients, remote-control apps (TeamViewer, AnyDesk, VNC) etc.
- Run `../../Windows/wordlist_finder.ps1` (wordlist at `C:\Temp\words.txt`).
- Run `../../Windows/vidaud.ps1` for media files. Also look for `.txt`/`.xlsx` files with
  passwords or credit cards.
- Check `C:\Program Files`, `C:\Program Files (x86)`, `C:\ProgramData`,
  `C:\Users\*\AppData`, `C:\Windows\Temp`, and the Recycle Bin.

## 13. Persistence / backdoors

```powershell
Get-ScheduledTask | Where-Object TaskPath -notlike '\Microsoft\*'   # non-Microsoft tasks
Get-CimInstance Win32_StartupCommand | Select Name,Command,Location
```
- Registry run keys:
  - `HKLM\Software\Microsoft\Windows\CurrentVersion\Run` (and `RunOnce`)
  - `HKCU\Software\Microsoft\Windows\CurrentVersion\Run`
- Startup folders: `shell:startup` and `shell:common startup` (type into Win+R).
- **Sticky keys / utilman backdoor**: `C:\Windows\System32\sethc.exe` or `utilman.exe`
  replaced by `cmd.exe`. Check the file size/description matches the real one, and check
  `HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options\sethc.exe`
  for a `Debugger` value.
- Hosts file: `C:\Windows\System32\drivers\etc\hosts` — remove odd redirects.
- `netstat -ano` → look for listeners on weird ports and check the owning process.

## 14. Browser hardening (when a browser is mentioned)

- Update it.
- Enable pop-up blocker, Safe Browsing / phishing & malware protection, "Do Not Track".
- Don't save passwords; remove saved passwords.
- Remove sketchy extensions and reset the home page/search engine.

## 15. Misc points seen before

- Turn on automatic screen lock / screensaver with password.
- Disable AutoPlay: Settings → Bluetooth & devices → AutoPlay → Off.
- Enable **Show file extensions** (helps you, sometimes scored as "file extensions visible").
- BitLocker is rarely scored and can lock you out — skip unless asked.
