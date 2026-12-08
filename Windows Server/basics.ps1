Set-NetFirewallProfile -All -Enabled True

Set-SmbServerConfiguration -EnableSMB1Protocol $false -Force

Set-ItemProperty 'HKLM:\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp' UserAuthentication 1

auditpol /set /category:* /success:enable /failure:enable

Update-MpSignature; Start-MpScan -ScanType FullScan