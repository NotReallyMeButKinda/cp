New-Item C:\Temp -ItemType Directory -Force | Out-Null
secedit /export /cfg C:\Temp\secpol.cfg /areas SECURITYPOLICY
Copy-Item C:\Temp\secpol.cfg C:\Temp\secpol.bak

(Get-Content C:\Temp\secpol.cfg) `
  -replace '^PasswordComplexity\s*=.*', 'PasswordComplexity = 1' `
  -replace '^ClearTextPassword\s*=.*', 'ClearTextPassword = 0' |
  Set-Content C:\Temp\secpol.cfg -Encoding Unicode

secedit /configure /db C:\Temp\secpol.sdb /cfg C:\Temp\secpol.cfg /areas SECURITYPOLICYNew-Item C:\Temp -ItemType Directory -Force | Out-Null

secedit /export /cfg C:\Temp\secpol.cfg /areas SECURITYPOLICY

Copy-Item C:\Temp\secpol.cfg C:\Temp\secpol.bak



(Get-Content C:\Temp\secpol.cfg) `

  -replace '^PasswordComplexity\s*=.*', 'PasswordComplexity = 1' `

  -replace '^ClearTextPassword\s*=.*', 'ClearTextPassword = 0' |

  Set-Content C:\Temp\secpol.cfg -Encoding Unicode



secedit /configure /db C:\Temp\secpol.sdb /cfg C:\Temp\secpol.cfg /areas SECURITYPOLICY
