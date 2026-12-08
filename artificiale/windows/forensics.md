# Forensics: Windows commands

Read `../general/forensics-basics.md` first. These also work on Windows Server.
Run PowerShell as Administrator.

## Find a hidden / specific file
```powershell
Get-ChildItem C:\ -Recurse -Force -EA SilentlyContinue -Filter "*name*"
Get-ChildItem C:\Users -Recurse -Force -EA SilentlyContinue | Where-Object { $_.Attributes -match 'Hidden' }
```

## Hash of a file
```powershell
Get-FileHash C:\path\file -Algorithm SHA256   # or MD5, SHA1
```

## Decode a string
```powershell
# Base64
[Text.Encoding]::UTF8.GetString([Convert]::FromBase64String('aGVsbG8='))
# Hex
-join ('68656c6c6f' -split '(..)' | ? { $_ } | % { [char][Convert]::ToByte($_, 16) })
# URL encoding
[uri]::UnescapeDataString('hello%20world')
```
For ROT13/Caesar, work it out by hand or ask a Linux teammate.

## Users, groups, SIDs
```powershell
net user <name>
net localgroup <group>
whoami /all
Get-LocalUser | Select Name,SID,Enabled,LastLogon
```

## Which port / process is listening
```powershell
netstat -ano
tasklist /fi "PID eq 1234"
Get-NetTCPConnection -State Listen | Select LocalPort,OwningProcess
```

## Who / when (logs)
Event Viewer (`eventvwr.msc`) → Windows Logs → Security.

| Event ID | Meaning |
|---|---|
| 4624 / 4625 | Logon / failed logon |
| 4720 / 4726 | User created / deleted |
| 4732 | User added to local group |
| 7045 | New service installed (System log) |

```powershell
Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4720} | Select -First 20
```

## Hidden data in files
- Right-click → Properties → Details for metadata (author, camera, dates).
- Alternate data streams: `Get-Item file.txt -Stream *` then
  `Get-Content file.txt -Stream <name>`.

## Shares, tasks, software
```powershell
net share
schtasks /query /fo LIST /v
Get-ItemProperty HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\* | Select DisplayName,DisplayVersion
```

Recycle Bin: `C:\$Recycle.Bin` (hidden) or the desktop icon.
