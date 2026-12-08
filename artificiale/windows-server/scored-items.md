# Commonly scored vulnerabilities: Windows Server

Go through `../windows/scored-items.md` first — almost all of it applies to Server too.
These are the Server-only extras. Details are in `checklist.md`.

## Active Directory (if it's a domain controller)
- [ ] Unauthorized domain user removed / disabled
- [ ] Unauthorized member removed from Domain Admins
- [ ] Unauthorized member removed from Enterprise Admins / Schema Admins
- [ ] Unauthorized member removed from Account / Backup / Server / Print Operators, DnsAdmins
- [ ] "Password never expires" turned off on users
- [ ] "Store password using reversible encryption" turned off on users
- [ ] "Do not require Kerberos preauthentication" turned off on users
- [ ] Password / lockout policy set in **Default Domain Policy**
- [ ] Audit policy set in **Default Domain Controllers Policy**
- [ ] Malicious GPO removed or unlinked

## Roles and services
- [ ] Unneeded role/feature removed (Telnet Server, FTP, IIS, SNMP, Fax…)
- [ ] DNS zone transfers restricted
- [ ] DNS dynamic updates set to Secure only
- [ ] IIS directory browsing disabled / web shell removed (if IIS required)
- [ ] FTP anonymous authentication disabled (if FTP required)
- [ ] Share NTFS permissions fixed (no `Everyone: Full Control`)
- [ ] SMB signing required
- [ ] Unneeded WinRM / OpenSSH Server disabled
- [ ] IE Enhanced Security Configuration on
