# Forensics questions

Forensics questions are text files on the desktop ("Forensics Question 1.txt"). Each is worth
a lot of points and **can be destroyed by your own hardening**, so answer them first.

## How to answer

- Open the file, read the question, put the answer on the `ANSWER:` line exactly in the
  format given (case, spaces, slashes matter). Save the file.
- Don't edit anything else in the file.
- Check the scoring report — a correct answer shows up immediately.

## Common question types and how to solve them

### Find a hidden / specific file
Windows:
```powershell
Get-ChildItem C:\ -Recurse -Force -EA SilentlyContinue -Filter "*name*"
Get-ChildItem C:\Users -Recurse -Force -EA SilentlyContinue | Where-Object { $_.Attributes -match 'Hidden' }
```
Linux:
```bash
sudo find / -iname "*name*" 2>/dev/null
sudo find /home -name ".*" -type f 2>/dev/null
```

### Hash of a file (MD5 / SHA1 / SHA256)
Windows: `Get-FileHash C:\path\file -Algorithm SHA256` (or `MD5`, `SHA1`)
Linux: `sha256sum file`, `md5sum file`, `sha1sum file`

### Decode a string
- **Base64** (ends in `=` / `==`, letters + digits + `+/`):
  - Linux: `echo 'aGVsbG8=' | base64 -d`
  - PowerShell: `[Text.Encoding]::UTF8.GetString([Convert]::FromBase64String('aGVsbG8='))`
- **Hex**: Linux `echo '68656c6c6f' | xxd -r -p`
- **ROT13 / Caesar**: Linux `echo 'uryyb' | tr 'A-Za-z' 'N-ZA-Mn-za-m'`
- **Binary** (01101000…): convert each 8 bits to ASCII.
- If it looks like gibberish with only letters, try ROT13 / Caesar shifts; with `%xx` it's URL
  encoding.

### Which user / group / UID
- Windows: `net user <name>`, `net localgroup <group>`, `whoami /all`,
  `Get-LocalUser | Select Name,SID`
- Linux: `id <user>`, `getent passwd <user>`, `getent group <group>`, `cat /etc/passwd`

### Which port / process / service is listening
- Windows: `netstat -ano` then `tasklist /fi "PID eq 1234"`, or
  `Get-NetTCPConnection -State Listen | Select LocalPort,OwningProcess`
- Linux: `sudo ss -tulpn`

### Who / when (logs)
- Windows: Event Viewer → Windows Logs → Security (4624 logon, 4625 failed logon,
  4720 user created, 4732 added to group). PowerShell:
  `Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4720} | Select -First 20`
- Linux: `/var/log/auth.log`, `last`, `lastlog`, `journalctl`, `~/.bash_history`

### Hidden data in images / files
- Check file properties / EXIF (right-click → Properties → Details on Windows,
  `exiftool file.jpg` on Linux if installed).
- `strings file | less` (Linux) to find text inside binaries.
- A file with the wrong extension: `file something.txt` (Linux) tells the real type.

### Shared folders / scheduled jobs / installed software
- Windows shares: `net share`; tasks: `schtasks /query /fo LIST /v`; software: Settings →
  Apps, or the Uninstall registry keys.
- Linux: `crontab -l -u <user>`, `ls /etc/cron.*`, `systemctl list-timers`,
  `apt list --installed`, Samba shares in `/etc/samba/smb.conf`.

## Tips

- Copy the evidence somewhere safe (or write it down) before you delete malware or a user —
  a later question may need it.
- If a question asks about something you already deleted, check the Recycle Bin (Windows)
  or `~/.local/share/Trash` (Linux).
- Answer format examples in the question are exact: if it says `C:\Users\bob\file.txt`,
  don't write `c:/users/bob/file.txt`.
