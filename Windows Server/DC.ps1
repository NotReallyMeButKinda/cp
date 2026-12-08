Set-ADDefaultDomainPasswordPolicy -Identity (Get-ADDomain).DNSRoot `

  -MinPasswordLength 14 -PasswordHistoryCount 24 -ComplexityEnabled $true `

  -ReversibleEncryptionEnabled $false -MinPasswordAge 1.00:00:00 `

  -MaxPasswordAge 90.00:00:00 -LockoutThreshold 5 `

  -LockoutDuration 00:15:00 -LockoutObservationWindow 00:15:00