$words = Get-Content C:\Temp\words.txt | Where-Object { $_.Trim() } |

    ForEach-Object { [regex]::Escape($_.Trim()) }

if (-not $words) { throw "Word list is empty" }

$pattern = $words -join '|'



$results = & {

  # Installed apps

  Get-ItemProperty 'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',

    'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*',

    'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*' -EA SilentlyContinue |

    ForEach-Object { [pscustomobject]@{Type='App'; Item="$($_.DisplayName) | $($_.InstallLocation)"} }



  # Processes, services, startup entries, scheduled tasks

  Get-CimInstance Win32_Process |

    ForEach-Object { [pscustomobject]@{Type='Process'; Item="$($_.Name) | $($_.CommandLine)"} }

  Get-CimInstance Win32_Service |

    ForEach-Object { [pscustomobject]@{Type='Service'; Item="$($_.Name) | $($_.PathName)"} }

  Get-CimInstance Win32_StartupCommand |

    ForEach-Object { [pscustomobject]@{Type='Startup'; Item="$($_.Name) | $($_.Command)"} }

  Get-ScheduledTask | ForEach-Object { [pscustomobject]@{Type='Task';

    Item="$($_.TaskName) | $($_.Actions.Execute) $($_.Actions.Arguments)"} }



  # Files and folders on all fixed drives

  Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" | ForEach-Object {

    Get-ChildItem "$($_.DeviceID)\" -Recurse -Force -EA SilentlyContinue |

      ForEach-Object { [pscustomobject]@{Type='File'; Item=$_.FullName} }

  }

} | Where-Object Item -match $pattern



$results | Export-Csv C:\Temp\hits.csv -NoTypeInformation