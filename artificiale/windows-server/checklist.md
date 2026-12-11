# Windows Server 2019 / 2022 checklist

Everything in `../windows/checklist.md` applies (forensics: `../windows/forensics.md`). This file covers what's **different or extra**
on Server.

## Is it a Domain Controller?

Check Server Manager → Dashboard, or:
```powershell
Get-WindowsFeature AD-Domain-Services | Select Installed
(Get-CimInstance Win32_ComputerSystem).DomainRole   # 4 or 5 = domain controller
```
If it's a DC, local users/`secpol.msc` don't exist the same way — use **Active Directory
Users and Computers** (`dsa.msc`) and **Group Policy Management** (`gpmc.msc`).

## Users and groups on a DC

```powershell
Get-ADUser -Filter * | Select SamAccountName,Enabled
Get-ADGroupMember "Domain Admins"
Get-ADGroupMember "Enterprise Admins"
Get-ADGroupMember "Schema Admins"
Get-ADGroupMember "Administrators"

Remove-ADUser baduser
Remove-ADGroupMember "Domain Admins" -Members bob
Set-ADAccountPassword alice -Reset -NewPassword (Read-Host -AsSecureString "pw")
Disable-ADAccount Guest
```
- Also check **Account Operators**, **Backup Operators**, **Server Operators**,
  **Print Operators**, **DnsAdmins**, **Group Policy Creator Owners**.
- Look for users with "Password never expires" or "Store password using reversible
  encryption" or "Do not require Kerberos preauthentication" checked:
  ```powershell
  Get-ADUser -Filter {PasswordNeverExpires -eq $true} | Select Name
  Get-ADUser -Filter {DoesNotRequirePreAuth -eq $true} | Select Name
  Get-ADUser -Filter {AllowReversiblePasswordEncryption -eq $true} | Select Name
  ```

## Policies on a DC

Password/lockout/audit policies for domain users come from the **Default Domain Policy**:
`gpmc.msc` → Forest → Domains → *domain* → right-click **Default Domain Policy** → Edit →
Computer Configuration → Policies → Windows Settings → Security Settings → Account Policies.

Security options/user rights for the DC come from **Default Domain Controllers Policy**.

After changes: `gpupdate /force`.

Check for unauthorized/malicious GPOs (e.g. ones that disable Defender or add users to
admins).

## Server roles and features

```powershell
Get-WindowsFeature | Where-Object Installed
Uninstall-WindowsFeature <Name>
```
Remove roles the README doesn't need (e.g. **Web-Ftp-Server**, **Web-Server** (IIS),
**SNMP-Service**, **Fax**, **FS-SMB1**, **Telnet-Client**). Keep roles the README says the server
provides. Telnet *Server* doesn't exist on 2019/2022, so a telnet server there is third-party
software: uninstall it like any other program.

### If DNS is required
- DNS Manager → zone properties → **Zone Transfers**: only to listed servers (or disabled).
- Dynamic updates → **Secure only**.

### If IIS is required
- Remove the default site if unused; disable **Directory Browsing**.
- Require HTTPS where possible; remove anonymous auth if the README implies logins.
- Check `C:\inetpub\wwwroot` for web shells (`.aspx`, `.php` files that run commands).

### If FTP is required
- Disable anonymous authentication, require SSL, restrict to authorized users.

### If file sharing (SMB) is required
- Check share permissions *and* NTFS permissions — remove `Everyone: Full Control`.
- SMB signing: Security Options → "Microsoft network server: Digitally sign communications
  (always)" → Enabled.
- `Set-SmbServerConfiguration -EnableSMB1Protocol $false`

## Other Server things

- **Server Manager → Local Server**: turn **IE Enhanced Security Configuration** On.
- Windows Update may be set via GPO to a WSUS server — check `HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate`.
- Check for a second remote-access path: **RDP**, **WinRM** (`Get-Service WinRM`),
  **OpenSSH Server** (`Get-Service sshd`) — disable the ones not required.
- Server images often have more scheduled tasks and services planted — go through them
  carefully.
