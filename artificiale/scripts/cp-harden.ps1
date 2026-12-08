<#
cp-harden.ps1 - CyberPatriot hardening helper for Windows 10/11 and Windows Server 2019/2022
(Windows version of cp-harden.sh - same menu, same swipe controls.)

Practice tool for training images. It was made with an AI assistant, so CP19 rule 3010.4
bans it in competition rounds. Use it on practice images only.

Usage (PowerShell window opened with "Run as Administrator", not PowerShell ISE):
  Set-ExecutionPolicy -Scope Process Bypass
  .\cp-harden.ps1 -DryRun     # practice mode: finds problems, changes nothing
  .\cp-harden.ps1             # normal mode

Swipe controls:
  Left  / A / H   remove / fix   (swipe left)
  Right / D / L   keep / skip    (swipe right)
  U               undo the last swipe
  Q               stop and go to review

Nothing is changed until you type yes on the review screen. Changed files and registry keys
are backed up to C:\Temp\cp-backups\<time>\ and removed files are moved there.
Log: C:\Temp\cp-harden.log
#>
param([switch]$DryRun, [switch]$Help)

$Script:Dry          = [bool]$DryRun
$Script:WorkDir      = 'C:\Temp'
$Script:LogFile      = 'C:\Temp\cp-harden.log'
$Script:BackupRoot   = 'C:\Temp\cp-backups'
$Script:BackupSession = $null
$Script:BackedUp     = @{}
$Script:SwipeLeft    = 'REMOVE'
$Script:SwipeRight   = 'KEEP'
$Script:IsDC         = $false
$Script:Issues       = New-Object System.Collections.ArrayList

# Policy values (same as artificiale/windows/checklist.md)
$Script:PwMinLength  = 14
$Script:PwMaxAge     = 60
$Script:PwMinAge     = 1
$Script:PwHistory    = 24
$Script:LockCount    = 5
$Script:LockMinutes  = 30

# ---------- app list ----------
# Commonly planted / unwanted software, matched against the program name (regex).
# Format:  pattern|category|why it's flagged
# FTP / Remote access / File sharing / Server entries get an extra "check the README" warning.
$Script:AppList = @'
FileZilla Server|FTP|FTP server - sends passwords in plain text
FileZilla|FTP|FTP client
Core ?FTP|FTP|FTP client/server
Serv-U|FTP|FTP server
Xlight FTP|FTP|FTP server
TFTPD|FTP|TFTP server - no authentication at all
TeamViewer|Remote access|Remote control app
AnyDesk|Remote access|Remote control app
VNC|Remote access|VNC remote desktop (RealVNC / TightVNC / UltraVNC / TigerVNC)
Radmin|Remote access|Remote control app
LogMeIn|Remote access|Remote control app
Chrome Remote Desktop|Remote access|Remote control app
Splashtop|Remote access|Remote control app
RustDesk|Remote access|Remote control app
ScreenConnect|Remote access|Remote control app
Ammyy|Remote access|Remote control app
uTorrent|Torrent / P2P|BitTorrent client
BitTorrent|Torrent / P2P|BitTorrent client
qBittorrent|Torrent / P2P|BitTorrent client
Deluge|Torrent / P2P|BitTorrent client
Vuze|Torrent / P2P|BitTorrent client
FrostWire|Torrent / P2P|P2P file sharing
LimeWire|Torrent / P2P|P2P file sharing
eMule|Torrent / P2P|P2P file sharing
Shareaza|Torrent / P2P|P2P file sharing
Transmission|Torrent / P2P|BitTorrent client
BitComet|Torrent / P2P|BitTorrent client
Tixati|Torrent / P2P|BitTorrent client
^Steam$|Game|Game store / launcher
Epic Games|Game|Game store / launcher
Minecraft|Game|Game
Roblox|Game|Game
League of Legends|Game|Game
Fortnite|Game|Game
Battle\.net|Game|Game launcher
Ubisoft Connect|Game|Game launcher
GOG Galaxy|Game|Game launcher
^EA app$|^Origin$|Game|Game launcher
Pinball|Game|Game
Minesweeper|Game|Game
Solitaire|Game|Game
Apache HTTP Server|Server|Web server
XAMPP|Server|Web server bundle (Apache, MySQL, FTP)
WampServer|Server|Web server bundle
nginx|Server|Web server
MySQL Server|Server|Database server
MariaDB|Server|Database server
PostgreSQL|Server|Database server
hMailServer|Server|Mail server
Wireshark|Hacking tool|Packet sniffer
^Npcap|Hacking tool|Packet capture driver (used by Wireshark / Nmap)
WinPcap|Hacking tool|Packet capture driver
Nmap|Hacking tool|Network scanner
Zenmap|Hacking tool|Network scanner
Angry IP Scanner|Hacking tool|Network scanner
Cain|Hacking tool|Password cracker (Cain and Abel)
John the Ripper|Hacking tool|Password cracker
Hashcat|Hacking tool|Password cracker
Ophcrack|Hacking tool|Password cracker
L0phtCrack|Hacking tool|Password cracker
Metasploit|Hacking tool|Exploit framework
Burp Suite|Hacking tool|Web attack proxy
Cheat Engine|Hacking tool|Memory editor / game cheat tool
Ettercap|Hacking tool|Man-in-the-middle tool
NetStumbler|Hacking tool|Wi-Fi scanner
Aircrack|Hacking tool|Wi-Fi cracker
Nessus|Hacking tool|Vulnerability scanner
Acunetix|Hacking tool|Web vulnerability scanner
Tor Browser|Hacking tool|Anonymous browser - usually not allowed
'@

# Store (AppX) apps matched against the package name
$Script:AppxList = @'
Microsoft\.MicrosoftSolitaireCollection|Game|Solitaire
Microsoft\.MicrosoftMahjong|Game|Mahjong
Microsoft\.MicrosoftJigsaw|Game|Jigsaw puzzles
Microsoft\.MinecraftUWP|Game|Minecraft
king\.com|Game|Candy Crush / Bubble Witch (King games)
MarchofEmpires|Game|Game
HiddenCity|Game|Game
Asphalt|Game|Game
FarmVille|Game|Game
Roblox|Game|Game
'@

# =====================================================================
#  Helpers
# =====================================================================
function Write-Info($m) { Write-Host '[*] ' -ForegroundColor Cyan -NoNewline; Write-Host $m }
function Write-Ok($m)   { Write-Host '[+] ' -ForegroundColor Green -NoNewline; Write-Host $m }
function Write-Warn($m) { Write-Host '[!] ' -ForegroundColor Yellow -NoNewline; Write-Host $m }
function Write-Err($m)  { Write-Host '[x] ' -ForegroundColor Red -NoNewline; Write-Host $m }

function Write-Log($m) {
    $line = '{0} {1}' -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $m
    if ($Script:Dry) { $line += ' [dry-run]' }
    try { Add-Content -Path $Script:LogFile -Value $line -ErrorAction Stop } catch { }
}

function Wait-Key {
    Write-Host 'Press any key to continue...' -ForegroundColor DarkGray -NoNewline
    [void][Console]::ReadKey($true)
    Write-Host ''
}

function Confirm-Yes([string]$Prompt) {
    $a = Read-Host "$Prompt Type yes to continue"
    return ($a -eq 'yes')
}

function Test-Admin {
    $id = [Security.Principal.WindowsIdentity]::GetCurrent()
    return (New-Object Security.Principal.WindowsPrincipal($id)).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Get-BackupSession {
    if (-not $Script:BackupSession) {
        $Script:BackupSession = Join-Path $Script:BackupRoot (Get-Date -Format 'yyyyMMdd-HHmmss')
        New-Item -ItemType Directory -Path $Script:BackupSession -Force | Out-Null
    }
    return $Script:BackupSession
}

# C:\Users\bob\a.mp3 -> C:\Temp\cp-backups\<time>\C\Users\bob\a.mp3
function Get-BackupPath([string]$Path) {
    $full = [IO.Path]::GetFullPath($Path)
    $rel = $full -replace '^([A-Za-z]):', '$1'
    return (Join-Path (Get-BackupSession) $rel)
}

function Backup-File([string]$Path) {
    if ($Script:Dry -or $Script:BackedUp.ContainsKey($Path) -or -not (Test-Path -LiteralPath $Path)) { return }
    $dest = Get-BackupPath $Path
    New-Item -ItemType Directory -Path (Split-Path $dest) -Force | Out-Null
    Copy-Item -LiteralPath $Path -Destination $dest -Force
    $Script:BackedUp[$Path] = $true
    Write-Log "Backed up $Path to $dest"
}

# Move a file into the backup folder (removes it from where it was, but keeps a copy).
function Move-ToBackup([string]$Path) {
    $dest = Get-BackupPath $Path
    New-Item -ItemType Directory -Path (Split-Path $dest) -Force | Out-Null
    Move-Item -LiteralPath $Path -Destination $dest -Force -ErrorAction Stop
    $Script:BackedUp[$Path] = $true
    Write-Log "Moved $Path to $dest"
}

# Save an object (share, WMI consumer...) as JSON in the backup folder before deleting it.
function Backup-Object([string]$Name, $Object) {
    if ($Script:Dry) { return }
    $dir = Join-Path (Get-BackupSession) 'objects'
    New-Item -ItemType Directory -Path $dir -Force | Out-Null
    $file = Join-Path $dir (($Name -replace '[\\/:*?"<>| ]', '_') + '.json')
    $Object | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath $file -Encoding UTF8
}

# Comment out one line of a text file (hosts file etc.)
function Disable-FileLine([string]$Path, [int]$LineNumber) {
    Backup-File $Path
    $lines = @(Get-Content -LiteralPath $Path)
    $lines[$LineNumber - 1] = '# disabled by cp-harden: ' + $lines[$LineNumber - 1]
    Set-Content -LiteralPath $Path -Value $lines -Encoding ASCII
}

# ---------- registry ----------
# Keys are written reg.exe style: HKLM\SOFTWARE\...
function ConvertTo-PSReg([string]$Key) {
    return ($Key -replace '^HKLM\\', 'HKLM:\' -replace '^HKCU\\', 'HKCU:\' -replace '^HKU\\', 'Registry::HKEY_USERS\')
}

function Backup-RegKey([string]$Key) {
    if ($Script:Dry -or $Script:BackedUp.ContainsKey($Key)) { return }
    $name = $Key -replace '[\\/:*?"<>| ]', '_'
    if ($name.Length -gt 150) { $name = $name.Substring($name.Length - 150) }
    $dest = Join-Path (Get-BackupSession) ('registry\' + $name + '.reg')
    New-Item -ItemType Directory -Path (Split-Path $dest) -Force | Out-Null
    & reg.exe export $Key $dest /y | Out-Null
    $Script:BackedUp[$Key] = $true
    Write-Log "Backed up registry $Key to $dest"
}

function Get-RegValue([string]$Key, [string]$Name) {
    try { return (Get-ItemProperty -Path (ConvertTo-PSReg $Key) -Name $Name -ErrorAction Stop).$Name } catch { return $null }
}

function Set-RegValue([string]$Key, [string]$Name, $Value, [string]$Type = 'DWord') {
    Backup-RegKey $Key
    $p = ConvertTo-PSReg $Key
    if (-not (Test-Path $p)) { New-Item -Path $p -Force | Out-Null }
    New-ItemProperty -Path $p -Name $Name -Value $Value -PropertyType $Type -Force -ErrorAction Stop | Out-Null
}

function Remove-RegValue([string]$Key, [string]$Name) {
    Backup-RegKey $Key
    Remove-ItemProperty -Path (ConvertTo-PSReg $Key) -Name $Name -ErrorAction Stop
}

# ---------- security policy (secedit) ----------
function Get-SecPol {
    $file = Join-Path $Script:WorkDir 'cp-harden-secpol.inf'
    & secedit.exe /export /cfg $file /quiet | Out-Null
    $result = @{}
    $section = ''
    foreach ($line in (Get-Content -LiteralPath $file -ErrorAction SilentlyContinue)) {
        if ($line -match '^\[(.+)\]$') { $section = $Matches[1]; $result[$section] = @{}; continue }
        if ($section -and $line -match '^\s*([^=]+?)\s*=\s*(.*)$') { $result[$section][$Matches[1]] = $Matches[2] }
    }
    Remove-Item -LiteralPath $file -ErrorAction SilentlyContinue
    return $result
}

function Backup-SecPol {
    if ($Script:Dry -or $Script:BackedUp.ContainsKey('secpol')) { return }
    $dest = Join-Path (Get-BackupSession) 'secpol-before.inf'
    & secedit.exe /export /cfg $dest /quiet | Out-Null
    $Script:BackedUp['secpol'] = $true
    Write-Log "Backed up security policy to $dest (restore: secedit /configure /db C:\Temp\restore.sdb /cfg `"$dest`")"
}

# Set-SecPol 'System Access' @{ MinimumPasswordLength = 14 }
function Set-SecPol([string]$Section, [hashtable]$Values) {
    Backup-SecPol
    $inf = Join-Path $Script:WorkDir 'cp-harden-apply.inf'
    $db  = Join-Path $Script:WorkDir ('cp-harden-' + (Get-Random) + '.sdb')
    $text = @('[Unicode]', 'Unicode=yes', '[Version]', 'signature="$CHICAGO$"', 'Revision=1', "[$Section]")
    foreach ($k in $Values.Keys) { $text += ('{0} = {1}' -f $k, $Values[$k]) }
    Set-Content -LiteralPath $inf -Value $text -Encoding Unicode
    $areas = 'SECURITYPOLICY'
    if ($Section -eq 'Privilege Rights') { $areas = 'USER_RIGHTS' }
    & secedit.exe /configure /db $db /cfg $inf /areas $areas /quiet | Out-Null
    $code = $LASTEXITCODE
    Remove-Item -LiteralPath $inf, $db -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath ($db -replace '\.sdb$', '.jfm') -ErrorAction SilentlyContinue
    if ($code -ne 0) { throw "secedit failed (exit code $code)" }
}

# ---------- programs, paths and signatures ----------
$Script:LolBins = @('cmd.exe', 'powershell.exe', 'pwsh.exe', 'wscript.exe', 'cscript.exe', 'mshta.exe',
                    'rundll32.exe', 'regsvr32.exe', 'certutil.exe', 'bitsadmin.exe', 'nc.exe', 'nc64.exe',
                    'ncat.exe', 'netcat.exe', 'socat.exe', 'python.exe', 'pythonw.exe', 'perl.exe', 'ruby.exe')

# Pull the program path out of a command line
function Get-ExePath([string]$Command) {
    if (-not $Command) { return $null }
    $c = [Environment]::ExpandEnvironmentVariables($Command.Trim())
    $c = $c -replace '^\\\?\?\\', '' -replace '^\\SystemRoot\\', ($env:windir + '\')
    if ($c.StartsWith('"')) { $p = $c.Substring(1).Split('"')[0] }
    elseif ($c -match '^(.+?\.(exe|com|bat|cmd|ps1|vbs|js|dll|scr))(\s|,|$)') { $p = $Matches[1] }
    else { $p = ($c -split '\s+')[0] }
    if ($p -and $p -notmatch '\\') {
        $found = Get-Command $p -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($found) { $p = $found.Source }
    }
    return $p
}

function Test-UserWritablePath([string]$Path) {
    if (-not $Path) { return $false }
    if ($Path -match '(?i)\\ProgramData\\Microsoft\\') { return $false }
    return ($Path -match '(?i)\\(Users|AppData|ProgramData|Temp|Tmp|PerfLogs|\$Recycle\.Bin)\\' -or $Path -match '(?i)^[A-Z]:\\(Temp|Tmp)\\')
}

$Script:SignerCache = @{}
function Get-SignerName([string]$Path) {
    if (-not $Path -or -not (Test-Path -LiteralPath $Path)) { return $null }
    if ($Script:SignerCache.ContainsKey($Path)) { return $Script:SignerCache[$Path] }
    $cn = $null
    $sig = Get-AuthenticodeSignature -LiteralPath $Path -ErrorAction SilentlyContinue
    if ($sig -and $sig.Status -eq 'Valid') { $cn = $sig.SignerCertificate.Subject -replace '^CN="?([^",]+).*$', '$1' }
    $Script:SignerCache[$Path] = $cn
    return $cn
}

# Reasons a program / command line looks bad. Empty list = nothing suspicious.
function Get-SuspicionReasons([string]$Exe, [string]$Command, [switch]$AllowLolBins) {
    $r = @()
    if (-not $Exe) { return @('Could not tell which program it runs.') }
    $leaf = (Split-Path $Exe -Leaf).ToLower()
    if (-not $AllowLolBins -and $Script:LolBins -contains $leaf) { $r += "Runs $leaf, which malware often uses." }
    if (Test-UserWritablePath $Exe) { $r += 'The program is in a folder normal users can write to.' }
    if ($Command -match '(?i)-enc\b|-encodedcommand|frombase64|downloadstring|downloadfile|invoke-webrequest|\biwr\b|\bcurl\b|\bwget\b|https?://|-w(indowstyle)?\s+h(idden)?|bypass|\\\\[0-9]') {
        $r += 'The command line downloads, hides or encodes something.'
    }
    if (-not (Test-Path -LiteralPath $Exe)) { $r += 'The program file is missing.' }
    elseif (-not (Get-SignerName $Exe)) { $r += 'The program is not digitally signed.' }
    return $r
}

function Test-MicrosoftSigned([string]$Exe) {
    $s = Get-SignerName $Exe
    return ($s -and $s -match 'Microsoft')
}

# Read one keypress and translate it into an action.
function Read-SwipeKey {
    $k = [Console]::ReadKey($true)
    switch ($k.Key.ToString()) {
        'LeftArrow'  { return 'left' }
        'A'          { return 'left' }
        'H'          { return 'left' }
        'RightArrow' { return 'right' }
        'D'          { return 'right' }
        'L'          { return 'right' }
        'U'          { return 'undo' }
        'Q'          { return 'quit' }
    }
    return 'other'
}

# =====================================================================
#  Generic swipe engine (used by every swipe feature)
# =====================================================================
function Show-CardHeader([string]$Title, [int]$Index, [int]$Total, [string]$Big) {
    Clear-Host
    Write-Host "  $Title" -NoNewline
    Write-Host "   card $Index of $Total" -ForegroundColor DarkGray
    if ($Script:Dry) { Write-Host '  DRY RUN - nothing will actually be changed' -ForegroundColor Yellow }
    Write-Host ''
    if ($Big.Length -gt 44) { $Big = $Big.Substring(0, 44) }
    Write-Host '  +----------------------------------------------+'
    Write-Host ('  |  {0,-44}|' -f '')
    Write-Host '  |  ' -NoNewline
    Write-Host ('{0,-44}' -f $Big) -ForegroundColor White -NoNewline
    Write-Host '|'
    Write-Host ('  |  {0,-44}|' -f '')
    Write-Host '  +----------------------------------------------+'
    Write-Host ''
}

function Show-CardFooter {
    Write-Host ''
    Write-Host '  ' -NoNewline
    Write-Host "<- $($Script:SwipeLeft)" -ForegroundColor Red -NoNewline
    Write-Host '  (left / A)          (right / D)  ' -NoNewline
    Write-Host "$($Script:SwipeRight) ->" -ForegroundColor Green
    Write-Host '  U = undo   Q = finish and review' -ForegroundColor DarkGray
}

function Write-Field([string]$Label, $Value, [string]$Color = '') {
    $v = [string]$Value
    if ($v.Length -gt 90) { $v = $v.Substring(0, 87) + '...' }
    Write-Host ('  {0,-12}: ' -f $Label) -NoNewline
    if ($Color) { Write-Host $v -ForegroundColor $Color } else { Write-Host $v }
}

function Write-Flag([string]$Text, [string]$Color = 'Yellow') { Write-Host "  ! $Text" -ForegroundColor $Color }

function Show-SwipeAnimation([string]$Direction, [string]$Label) {
    $w = 79
    try { $w = [Math]::Max(20, [Console]::WindowWidth - 1) } catch { }
    for ($i = 1; $i -le 6; $i++) {
        if ($Direction -eq 'left') { $text = '  ' + (' ' * ((6 - $i) * 6)) + "<<< $Label"; $c = 'Red' }
        else { $text = '  ' + (' ' * ($i * 6)) + "$Label >>>"; $c = 'Green' }
        if ($text.Length -gt $w) { $text = $text.Substring(0, $w) }
        Write-Host ("`r" + $text.PadRight($w)) -ForegroundColor $c -NoNewline
        Start-Sleep -Milliseconds 30
    }
    Write-Host ''
}

# Returns a hashtable: item index -> 'left' / 'right'
function Invoke-Swipe([object[]]$Items, [scriptblock]$Draw, [scriptblock]$Label) {
    $dec = @{}
    $i = 0
    try { [Console]::CursorVisible = $false } catch { }
    try {
        while ($i -lt $Items.Count) {
            & $Draw $Items[$i] ($i + 1) $Items.Count | Out-Null
            $key = Read-SwipeKey
            if ($key -eq 'left' -or $key -eq 'right') {
                Show-SwipeAnimation $key (& $Label $Items[$i])
                $dec[$i] = $key
                $i++
            } elseif ($key -eq 'undo') {
                if ($i -gt 0) { $i--; $dec.Remove($i) }
            } elseif ($key -eq 'quit') {
                break
            }
        }
    } finally {
        try { [Console]::CursorVisible = $true } catch { }
    }
    return $dec
}

# Prints the review screen and returns the items swiped left.
function Show-Review([object[]]$Items, [hashtable]$Decisions, [scriptblock]$Label) {
    Clear-Host
    Write-Host '  Review'
    Write-Host ''
    $selected = New-Object System.Collections.ArrayList
    for ($i = 0; $i -lt $Items.Count; $i++) {
        $text = & $Label $Items[$i]
        if ($Decisions[$i] -eq 'left') {
            Write-Host ('  {0,-8} ' -f $Script:SwipeLeft) -ForegroundColor Red -NoNewline
            Write-Host $text
            [void]$selected.Add($Items[$i])
        } elseif ($Decisions[$i] -eq 'right') {
            Write-Host ('  {0,-8} ' -f $Script:SwipeRight) -ForegroundColor Green -NoNewline
            Write-Host $text
        } else {
            Write-Host ('  {0,-8} {1} (not swiped)' -f 'SKIP', $text) -ForegroundColor DarkGray
        }
    }
    Write-Host ''
    return , $selected.ToArray()
}

# =====================================================================
#  Issue engine: checks call Add-Issue, then you swipe left to fix.
# =====================================================================
# -Fix is a scriptblock that gets -Arg as its only argument and throws on failure.
# -Manual 'instructions' = the script won't change this; it goes on your to-do list.
function Add-Issue {
    param([string]$Category, [string]$Title, [string]$Detail, [string]$Warning = '',
          [string]$FixDesc = '', [scriptblock]$Fix = $null, $Arg = $null, [string]$Manual = '')
    [void]$Script:Issues.Add([pscustomobject]@{
        Category = $Category; Title = $Title; Detail = $Detail; Warning = $Warning
        FixDesc = $FixDesc; Fix = $Fix; Arg = $Arg; Manual = $Manual })
}

function Get-IssueLabel($Index) {
    $iss = $Script:Issues[$Index]
    return ('{0}: {1}' -f $iss.Category, $iss.Title)
}

function Show-IssueCard($Index, $Number, $Total) {
    $iss = $Script:Issues[$Index]
    Show-CardHeader $iss.Category $Number $Total $iss.Title
    $lines = @($iss.Detail -split "`n") | Select-Object -First 16
    foreach ($l in $lines) {
        if ($l.Length -gt 100) { $l = $l.Substring(0, 97) + '...' }
        Write-Host "  $l"
    }
    if ($iss.Warning) {
        Write-Host ''
        foreach ($w in ($iss.Warning -split "`n")) { Write-Flag $w }
    }
    Write-Host ''
    if ($iss.Manual) {
        Write-Host "  The script won't change this for you. Swipe left to add it to your to-do list." -ForegroundColor DarkGray
    } else {
        Write-Host "  Swiping left will: $($iss.FixDesc)" -ForegroundColor DarkGray
    }
    Show-CardFooter
}

function Invoke-IssueFix($Index) {
    $iss = $Script:Issues[$Index]
    $label = Get-IssueLabel $Index
    if ($iss.Manual) { Write-Warn "To do by hand - ${label}: $($iss.Manual)"; return }
    if ($Script:Dry) {
        Write-Ok "[dry-run] would: $($iss.FixDesc)  ($label)"
        Write-Log "Would fix: $label - $($iss.FixDesc)"
        return
    }
    try {
        $ErrorActionPreference = 'Stop'
        & $iss.Fix $iss.Arg | Out-Null
        Write-Ok "Fixed: $label"
        Write-Log "Fixed: $label - $($iss.FixDesc)"
    } catch {
        Write-Err "Failed: $label - $($_.Exception.Message)"
        Write-Log "FAILED to fix: $label - $($_.Exception.Message)"
    }
}

function Invoke-Audit([string]$Title, [string[]]$Checks) {
    $Script:SwipeLeft = 'FIX'; $Script:SwipeRight = 'SKIP'
    $Script:Issues.Clear()
    Clear-Host
    Write-Info "${Title}: checking..."
    foreach ($c in $Checks) {
        try { & $c | Out-Null } catch { Write-Warn "Check $c failed: $($_.Exception.Message)" }
    }
    if ($Script:Issues.Count -eq 0) { Write-Ok 'No problems found.'; Wait-Key; return }

    $items = @(0..($Script:Issues.Count - 1))
    Write-Info "Found $($items.Count) thing(s) to look at."
    Start-Sleep -Seconds 1

    $dec = Invoke-Swipe -Items $items -Draw ${function:Show-IssueCard} -Label ${function:Get-IssueLabel}
    $toFix = Show-Review -Items $items -Decisions $dec -Label ${function:Get-IssueLabel}
    if ($toFix.Count -eq 0) { Write-Info 'Nothing marked to fix.'; Wait-Key; return }
    if (-not (Confirm-Yes "Fix $($toFix.Count) item(s)? Files and registry keys are backed up first.")) {
        Write-Info 'Cancelled. Nothing was changed.'; Wait-Key; return
    }
    Write-Host ''
    # Backwards, so line numbers in the same file stay valid.
    for ($i = $toFix.Count - 1; $i -ge 0; $i--) { Invoke-IssueFix $toFix[$i] }
    if (-not $Script:Dry -and $Script:BackupSession) { Write-Info "Backups are in $($Script:BackupSession)" }
    Write-Host ''
    Wait-Key
}

# =====================================================================
#  Accounts (local or Active Directory)
# =====================================================================
$Script:BuiltinRids = @('500', '501', '502', '503', '504')   # Administrator, Guest, krbtgt, DefaultAccount, WDAGUtilityAccount
function Test-Builtin([string]$Sid) { return ($Script:BuiltinRids -contains ($Sid -split '-')[-1]) }
function Test-IsMe([string]$Name) { return ($Name -eq $env:USERNAME) }

function Get-AdsiNames($Collection, [string]$Property) {
    $out = @()
    foreach ($m in $Collection) {
        try { $out += $m.GetType().InvokeMember($Property, 'GetProperty', $null, $m, $null) } catch { }
    }
    return $out
}

function Get-LocalUserGroupNames([string]$Name) {
    try {
        $u = [ADSI]"WinNT://$env:COMPUTERNAME/$Name,user"
        return @(Get-AdsiNames ($u.psbase.Invoke('Groups')) 'Name')
    } catch { return @() }
}

function Get-GroupNameFromSid([string]$Sid) {
    $acct = (New-Object Security.Principal.SecurityIdentifier($Sid)).Translate([Security.Principal.NTAccount]).Value
    return ($acct -split '\\')[-1]
}

# Users in a local group (by group SID). Returns objects with Name, Account (DOMAIN\name), Sid, IsGroup.
function Get-LocalGroupUsers([string]$GroupSid) {
    $out = @()
    try {
        $gname = Get-GroupNameFromSid $GroupSid
        $g = [ADSI]"WinNT://$env:COMPUTERNAME/$gname,group"
        foreach ($m in $g.psbase.Invoke('Members')) {
            $path  = $m.GetType().InvokeMember('ADsPath', 'GetProperty', $null, $m, $null)
            $class = $m.GetType().InvokeMember('Class', 'GetProperty', $null, $m, $null)
            $sidBytes = $m.GetType().InvokeMember('objectSid', 'GetProperty', $null, $m, $null)
            $sid = (New-Object Security.Principal.SecurityIdentifier($sidBytes, 0)).Value
            $parts = ($path -replace '^WinNT://', '') -split '/'
            $out += [pscustomobject]@{ Name = $parts[-1]; Account = ($parts[-2] + '\' + $parts[-1]); Sid = $sid; IsGroup = ($class -eq 'Group') }
        }
    } catch { }
    return $out
}

function Test-HiddenFromLogon([string]$Name) {
    return ((Get-RegValue 'HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon\SpecialAccounts\UserList' $Name) -eq 0)
}

function Get-UserRecords {
    if ($Script:IsDC) {
        Get-ADUser -Filter * -Properties Enabled, LastLogonDate, PasswordLastSet, PasswordNotRequired, PasswordNeverExpires, Description, MemberOf, DisplayName |
            ForEach-Object {
                [pscustomobject]@{
                    Name = $_.SamAccountName; Sid = $_.SID.Value; Enabled = $_.Enabled; LastLogon = $_.LastLogonDate
                    PasswordLastSet = $_.PasswordLastSet; PasswordRequired = (-not $_.PasswordNotRequired)
                    PasswordNeverExpires = $_.PasswordNeverExpires; Description = $_.Description; FullName = $_.DisplayName
                    Groups = @($_.MemberOf | ForEach-Object { ($_ -split ',')[0] -replace '^CN=', '' })
                }
            }
    } else {
        Get-LocalUser | ForEach-Object {
            [pscustomobject]@{
                Name = $_.Name; Sid = $_.SID.Value; Enabled = $_.Enabled; LastLogon = $_.LastLogon
                PasswordLastSet = $_.PasswordLastSet; PasswordRequired = $_.PasswordRequired
                PasswordNeverExpires = ($null -eq $_.PasswordExpires); Description = $_.Description; FullName = $_.FullName
                Groups = @(Get-LocalUserGroupNames $_.Name)
            }
        }
    }
}

# =====================================================================
#  1) Swipe users
# =====================================================================
function Show-UserCard($u, $Number, $Total) {
    Show-CardHeader 'User Swipe' $Number $Total $u.Name
    Write-Field 'Full name' $u.FullName
    Write-Field 'Enabled' $u.Enabled
    Write-Field 'Groups' (($u.Groups | Sort-Object) -join ', ')
    Write-Field 'Last logon' $(if ($u.LastLogon) { $u.LastLogon } else { 'never' })
    Write-Field 'Password set' $(if ($u.PasswordLastSet) { $u.PasswordLastSet } else { 'never' })
    Write-Field 'Description' $u.Description
    Write-Host ''
    if (-not $u.PasswordRequired) { Write-Flag 'No password required for this account!' 'Red' }
    if ($u.PasswordNeverExpires) { Write-Flag 'Password never expires' }
    if ($u.Groups -contains (Get-GroupNameFromSid 'S-1-5-32-544') -or $u.Groups -contains 'Domain Admins') { Write-Flag 'Administrator' }
    if ($u.Name.EndsWith('$')) { Write-Flag 'Name ends with $ - a trick to hide accounts' 'Red' }
    if (-not $Script:IsDC -and (Test-HiddenFromLogon $u.Name)) { Write-Flag 'Hidden from the login screen (SpecialAccounts\UserList)' 'Red' }
    Show-CardFooter
}

function Invoke-SwipeUsers {
    $Script:SwipeLeft = 'REMOVE'; $Script:SwipeRight = 'KEEP'
    Clear-Host
    Write-Info 'Reading user accounts...'
    $users = @(Get-UserRecords | Where-Object { -not (Test-Builtin $_.Sid) -and -not (Test-IsMe $_.Name) } | Sort-Object Name)
    if ($users.Count -eq 0) { Write-Info 'No removable user accounts found.'; Wait-Key; return }

    $dec = Invoke-Swipe -Items $users -Draw ${function:Show-UserCard} -Label { param($u) $u.Name }
    $toRemove = Show-Review -Items $users -Decisions $dec -Label { param($u) $u.Name }
    if ($toRemove.Count -eq 0) { Write-Info 'Nothing marked for removal.'; Wait-Key; return }

    Write-Warn 'Check this against the authorized users list in the README before confirming!'
    Write-Host ''
    $delProfile = $false
    if (-not $Script:IsDC) {
        $a = Read-Host 'Also delete their profile folders (C:\Users\<name>)? They may hold forensics answers. [y/N]'
        $delProfile = ($a -match '^[yY]')
    }
    if (-not (Confirm-Yes "Remove $($toRemove.Count) user(s)?")) { Write-Info 'Cancelled. No users were removed.'; Wait-Key; return }

    foreach ($u in $toRemove) {
        if (Test-IsMe $u.Name) { Write-Warn "Skipping your own account $($u.Name)"; continue }
        if ($Script:Dry) { Write-Ok "[dry-run] would remove $($u.Name)"; Write-Log "Would remove user $($u.Name)"; continue }
        try {
            if ($Script:IsDC) { Remove-ADUser -Identity $u.Sid -Confirm:$false -ErrorAction Stop }
            else { Remove-LocalUser -SID $u.Sid -ErrorAction Stop }
            if ($delProfile) {
                Get-CimInstance Win32_UserProfile -Filter "SID='$($u.Sid)'" -ErrorAction SilentlyContinue | Remove-CimInstance -ErrorAction SilentlyContinue
            }
            Write-Ok "Removed $($u.Name)"
            Write-Log "Removed user $($u.Name) ($($u.Sid)) profile deleted: $delProfile"
        } catch {
            Write-Err "Could not remove $($u.Name): $($_.Exception.Message)"
            Write-Log "FAILED to remove user $($u.Name): $($_.Exception.Message)"
        }
    }
    Write-Host ''
    Wait-Key
}

# =====================================================================
#  2) Swipe admins + privileged groups and user rights
# =====================================================================
$Script:DcAdminGroups = @('Domain Admins', 'Enterprise Admins', 'Schema Admins', 'Administrators')

function Get-AdminRecords {
    if ($Script:IsDC) {
        $map = @{}
        foreach ($g in $Script:DcAdminGroups) {
            Get-ADGroupMember -Identity $g -ErrorAction SilentlyContinue | Where-Object objectClass -eq 'user' | ForEach-Object {
                if (-not $map.ContainsKey($_.SID.Value)) { $map[$_.SID.Value] = [pscustomobject]@{ Name = $_.SamAccountName; Account = $_.SamAccountName; Sid = $_.SID.Value; AdminGroups = @() } }
                $map[$_.SID.Value].AdminGroups += $g
            }
        }
        return @($map.Values)
    }
    $gname = Get-GroupNameFromSid 'S-1-5-32-544'
    return @(Get-LocalGroupUsers 'S-1-5-32-544' | Where-Object { -not $_.IsGroup } | ForEach-Object {
        [pscustomobject]@{ Name = $_.Name; Account = $_.Account; Sid = $_.Sid; AdminGroups = @($gname) } })
}

function Show-AdminCard($a, $Number, $Total) {
    Show-CardHeader 'Admin Swipe' $Number $Total $a.Account
    Write-Field 'Admin groups' ($a.AdminGroups -join ', ') 'Red'
    if (-not $Script:IsDC) { Write-Field 'All groups' ((Get-LocalUserGroupNames $a.Name) -join ', ') }
    Write-Host ''
    Write-Host '  Is this user listed as an ADMINISTRATOR in the README?' -ForegroundColor DarkGray
    Show-CardFooter
}

function Invoke-SwipeAdmins {
    $Script:SwipeLeft = 'DEMOTE'; $Script:SwipeRight = 'KEEP'
    Clear-Host
    Write-Info 'Reading administrators...'
    $admins = @(Get-AdminRecords | Where-Object { -not (Test-Builtin $_.Sid) -and -not (Test-IsMe $_.Name) } | Sort-Object Name)

    if ($admins.Count -gt 0) {
        $dec = Invoke-Swipe -Items $admins -Draw ${function:Show-AdminCard} -Label { param($a) $a.Account }
        $toDemote = Show-Review -Items $admins -Decisions $dec -Label { param($a) $a.Account }
        if ($toDemote.Count -gt 0 -and (Confirm-Yes "Remove admin rights from $($toDemote.Count) user(s)?")) {
            foreach ($a in $toDemote) {
                foreach ($g in $a.AdminGroups) {
                    if ($Script:Dry) { Write-Ok "[dry-run] would remove $($a.Account) from $g"; continue }
                    try {
                        if ($Script:IsDC) { Remove-ADGroupMember -Identity $g -Members $a.Sid -Confirm:$false -ErrorAction Stop }
                        else { Remove-LocalGroupMember -SID 'S-1-5-32-544' -Member $a.Sid -ErrorAction Stop }
                        Write-Ok "Removed $($a.Account) from $g"
                        Write-Log "Removed $($a.Account) from group $g"
                    } catch { Write-Err "Could not remove $($a.Account) from ${g}: $($_.Exception.Message)" }
                }
            }
        }
    } else {
        Write-Info 'No other admins found (besides you and the built-in Administrator).'
    }

    Write-Host ''
    $line = Read-Host 'Users the README says SHOULD be admins (space-separated, Enter to skip)'
    foreach ($u in ($line -split '\s+' | Where-Object { $_ })) {
        if ($Script:Dry) { Write-Ok "[dry-run] would make $u an administrator"; continue }
        try {
            if ($Script:IsDC) { Add-ADGroupMember -Identity 'Domain Admins' -Members $u -ErrorAction Stop }
            else { Add-LocalGroupMember -SID 'S-1-5-32-544' -Member $u -ErrorAction Stop }
            Write-Ok "Made $u an administrator"
            Write-Log "Added $u to administrators"
        } catch { Write-Err "Could not add ${u}: $($_.Exception.Message)" }
    }
    Write-Host ''
    Wait-Key

    Invoke-Audit 'Privileged groups and user rights' @('Test-PrivilegedGroups', 'Test-UserRights')
}

function Test-PrivilegedGroups {
    if ($Script:IsDC) {
        $groups = @('Account Operators', 'Server Operators', 'Print Operators', 'Backup Operators', 'DnsAdmins',
                    'Group Policy Creator Owners', 'Remote Desktop Users')
        foreach ($g in $groups) {
            Get-ADGroupMember -Identity $g -ErrorAction SilentlyContinue | ForEach-Object {
                Add-Issue -Category 'Groups' -Title "$($_.SamAccountName) is in $g" `
                    -Detail "$g gives extra powers on the domain." `
                    -Warning 'Keep it only if the README says this user needs it.' `
                    -FixDesc "remove $($_.SamAccountName) from $g" `
                    -Fix { param($a) Remove-ADGroupMember -Identity $a[0] -Members $a[1] -Confirm:$false } -Arg @($g, $_.SID.Value)
            }
        }
        return
    }
    $groups = [ordered]@{ 'S-1-5-32-555' = 'can log in with Remote Desktop'; 'S-1-5-32-551' = 'can read every file (backup rights)'
                          'S-1-5-32-547' = 'legacy group with extra rights'; 'S-1-5-32-578' = 'controls Hyper-V'
                          'S-1-5-32-580' = 'can use PowerShell remoting (WinRM)' }
    foreach ($sid in $groups.Keys) {
        $gname = $null
        try { $gname = Get-GroupNameFromSid $sid } catch { continue }
        foreach ($m in (Get-LocalGroupUsers $sid)) {
            Add-Issue -Category 'Groups' -Title "$($m.Name) is in $gname" `
                -Detail "$gname $($groups[$sid])." `
                -Warning 'Keep it only if the README says this user needs it.' `
                -FixDesc "remove $($m.Account) from $gname" `
                -Fix { param($a) Remove-LocalGroupMember -SID $a[0] -Member $a[1] } -Arg @($sid, $m.Sid)
        }
    }
}

# Dangerous user rights (secpol: Local Policies > User Rights Assignment) -> SIDs allowed to have them
$Script:RightsAllowed = [ordered]@{
    'SeDebugPrivilege'              = @('S-1-5-32-544')
    'SeTakeOwnershipPrivilege'      = @('S-1-5-32-544')
    'SeTcbPrivilege'                = @()
    'SeLoadDriverPrivilege'         = @('S-1-5-32-544', 'S-1-5-32-550')
    'SeCreateTokenPrivilege'        = @()
    'SeSecurityPrivilege'           = @('S-1-5-32-544')
    'SeBackupPrivilege'             = @('S-1-5-32-544', 'S-1-5-32-551')
    'SeRestorePrivilege'            = @('S-1-5-32-544', 'S-1-5-32-551')
    'SeRemoteInteractiveLogonRight' = @('S-1-5-32-544', 'S-1-5-32-555')
}
$Script:RightsNames = @{
    'SeDebugPrivilege' = 'Debug programs'; 'SeTakeOwnershipPrivilege' = 'Take ownership of files'
    'SeTcbPrivilege' = 'Act as part of the operating system'; 'SeLoadDriverPrivilege' = 'Load device drivers'
    'SeCreateTokenPrivilege' = 'Create a token object'; 'SeSecurityPrivilege' = 'Manage auditing and security log'
    'SeBackupPrivilege' = 'Back up files'; 'SeRestorePrivilege' = 'Restore files'
    'SeRemoteInteractiveLogonRight' = 'Allow log on through Remote Desktop'
}

function Get-SidName([string]$Sid) {
    try { return (New-Object Security.Principal.SecurityIdentifier($Sid)).Translate([Security.Principal.NTAccount]).Value } catch { return $Sid }
}

function Test-UserRights {
    if ($Script:IsDC) {
        Add-Issue -Category 'User rights' -Title 'Check user rights in Group Policy' `
            -Detail "On a domain controller, user rights come from the Default Domain Controllers Policy." `
            -Manual 'gpmc.msc > Default Domain Controllers Policy > Edit > Computer Config > Policies > Windows Settings > Security Settings > Local Policies > User Rights Assignment'
        return
    }
    $pol = Get-SecPol
    $rights = $pol['Privilege Rights']
    if (-not $rights) { return }
    foreach ($r in $Script:RightsAllowed.Keys) {
        if (-not $rights.ContainsKey($r)) { continue }
        $entries = @($rights[$r] -split ',' | ForEach-Object { $_.Trim() } | Where-Object { $_ })
        $sids = @($entries | ForEach-Object {
            $e = $_
            if ($e.StartsWith('*')) { $e.Substring(1) }
            else { try { (New-Object Security.Principal.NTAccount($e)).Translate([Security.Principal.SecurityIdentifier]).Value } catch { $e } }
        })
        $bad = @($sids | Where-Object { $Script:RightsAllowed[$r] -notcontains $_ })
        if ($bad.Count -eq 0) { continue }
        $keep = @($sids | Where-Object { $Script:RightsAllowed[$r] -contains $_ } | ForEach-Object { "*$_" })
        Add-Issue -Category 'User rights' -Title "$($Script:RightsNames[$r])" `
            -Detail ("'$($Script:RightsNames[$r])' ($r) is given to:`n" + (($bad | ForEach-Object { '  ' + (Get-SidName $_) }) -join "`n")) `
            -Warning 'Only keep them if the README says they need this right.' `
            -FixDesc 'remove those accounts from this right (secedit)' `
            -Fix { param($a) Set-SecPol 'Privilege Rights' @{ $a[0] = $a[1] } } -Arg @($r, ($keep -join ','))
    }
}

# =====================================================================
#  3) Swipe installed apps (programs + Store apps)
# =====================================================================
function ConvertFrom-ListText([string]$Text) {
    $out = @()
    foreach ($line in ($Text -split "`r?`n")) {
        if (-not $line.Trim()) { continue }
        $parts = $line -split '\|'
        $note = $parts[-1]; $cat = $parts[-2]; $pattern = ($parts[0..($parts.Count - 3)] -join '|')
        $out += [pscustomobject]@{ Pattern = $pattern; Category = $cat; Note = $note }
    }
    return $out
}

function Test-NeedsReadmeCheck([string]$Category) { return (@('FTP', 'Remote access', 'File sharing', 'Server') -contains $Category) }

function Get-FlaggedApps {
    $list = ConvertFrom-ListText $Script:AppList
    $seen = @{}
    $paths = @('HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*',
               'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*',
               'Registry::HKEY_USERS\*\Software\Microsoft\Windows\CurrentVersion\Uninstall\*')
    foreach ($p in $paths) {
        foreach ($e in @(Get-ItemProperty -Path $p -ErrorAction SilentlyContinue)) {
            if (-not $e.DisplayName -or $e.SystemComponent -eq 1 -or $e.ParentKeyName) { continue }
            $hit = $list | Where-Object { $e.DisplayName -match $_.Pattern } | Select-Object -First 1
            if (-not $hit) { continue }
            $id = "$($e.DisplayName)|$($e.DisplayVersion)"
            if ($seen.ContainsKey($id)) { continue }
            $seen[$id] = $true
            [pscustomobject]@{
                Kind = 'program'; Name = $e.DisplayName; Version = $e.DisplayVersion; Publisher = $e.Publisher
                Location = $e.InstallLocation; Uninstall = $e.UninstallString; Quiet = $e.QuietUninstallString
                KeyName = $e.PSChildName; IsMsi = ($e.WindowsInstaller -eq 1); Category = $hit.Category; Note = $hit.Note
            }
        }
    }
    $appx = ConvertFrom-ListText $Script:AppxList
    foreach ($pkg in @(Get-AppxPackage -AllUsers -ErrorAction SilentlyContinue)) {
        $hit = $appx | Where-Object { $pkg.Name -match $_.Pattern } | Select-Object -First 1
        if (-not $hit -or $seen.ContainsKey($pkg.Name)) { continue }
        $seen[$pkg.Name] = $true
        [pscustomobject]@{
            Kind = 'appx'; Name = $pkg.Name; Version = $pkg.Version; Publisher = $pkg.Publisher
            Location = $pkg.InstallLocation; Uninstall = $null; Quiet = $null; KeyName = $null; IsMsi = $false
            Category = $hit.Category; Note = $hit.Note
        }
    }
}

function Show-AppCard($a, $Number, $Total) {
    Show-CardHeader 'App Swipe' $Number $Total $a.Name
    $color = 'Yellow'
    if ($a.Category -eq 'Hacking tool') { $color = 'Red' }
    Write-Field 'Installed as' $(if ($a.Kind -eq 'appx') { 'Microsoft Store app' } else { 'Program' })
    Write-Field 'Category' $a.Category $color
    Write-Field 'Why flagged' $a.Note
    Write-Field 'Version' $a.Version
    Write-Field 'Publisher' $a.Publisher
    Write-Field 'Location' $a.Location
    $how = 'Store app removal (all users)'
    if ($a.Kind -eq 'program') {
        if ($a.IsMsi -and $a.KeyName -match '^\{[0-9A-Fa-f-]+\}$') { $how = 'Silent MSI uninstall' }
        elseif ($a.Quiet) { $how = 'Silent uninstall' }
        else { $how = 'Its uninstaller (may open a window you have to click through)' }
    }
    Write-Field 'Removal' $how
    if (Test-NeedsReadmeCheck $a.Category) {
        Write-Host ''
        Write-Flag 'Check the README - if this is a required service, KEEP it'
        Write-Flag '  (and secure it instead).'
    }
    Show-CardFooter
}

function Remove-App($a) {
    if ($a.Kind -eq 'appx') {
        Get-AppxPackage -AllUsers -Name $a.Name | ForEach-Object { Remove-AppxPackage -Package $_.PackageFullName -AllUsers -ErrorAction Stop }
        Get-AppxProvisionedPackage -Online -ErrorAction SilentlyContinue | Where-Object DisplayName -eq $a.Name |
            ForEach-Object { Remove-AppxProvisionedPackage -Online -PackageName $_.PackageName -ErrorAction SilentlyContinue | Out-Null }
        return
    }
    if ($a.IsMsi -and $a.KeyName -match '^\{[0-9A-Fa-f-]+\}$') {
        $p = Start-Process msiexec.exe -ArgumentList "/x $($a.KeyName) /qn /norestart" -Wait -PassThru
        if (@(0, 1605, 3010) -notcontains $p.ExitCode) { throw "msiexec exit code $($p.ExitCode)" }
        return
    }
    $cmd = $a.Quiet
    if (-not $cmd) { $cmd = $a.Uninstall; Write-Warn "The uninstaller for $($a.Name) may open a window - click through it." }
    if (-not $cmd) { throw 'No uninstall command found - remove it from Settings > Apps.' }
    $p = Start-Process cmd.exe -ArgumentList "/c `"$cmd`"" -Wait -PassThru
    if ($p.ExitCode -ne 0) { Write-Warn "Uninstaller exit code $($p.ExitCode) - check Settings > Apps that it's gone." }
}

function Invoke-SwipeApps {
    $Script:SwipeLeft = 'REMOVE'; $Script:SwipeRight = 'KEEP'
    Clear-Host
    Write-Info 'Checking installed programs and Store apps...'
    $apps = @(Get-FlaggedApps | Sort-Object Category, Name)
    if ($apps.Count -eq 0) {
        Write-Ok 'None of the listed apps are installed.'
        Write-Info 'Still worth checking by hand: C:\Program Files, C:\ProgramData, C:\Users\*\AppData, and Windows\wordlist_finder.ps1.'
        Wait-Key; return
    }
    $dec = Invoke-Swipe -Items $apps -Draw ${function:Show-AppCard} -Label { param($a) $a.Name }
    $toRemove = Show-Review -Items $apps -Decisions $dec -Label { param($a) $a.Name }
    if ($toRemove.Count -eq 0) { Write-Info 'Nothing marked for removal.'; Wait-Key; return }
    if (-not (Confirm-Yes "Uninstall $($toRemove.Count) app(s)?")) { Write-Info 'Cancelled. Nothing was removed.'; Wait-Key; return }
    foreach ($a in $toRemove) {
        if ($Script:Dry) { Write-Ok "[dry-run] would uninstall $($a.Name)"; Write-Log "Would uninstall $($a.Name)"; continue }
        Write-Info "Uninstalling $($a.Name)..."
        try {
            Remove-App $a
            Write-Ok "Removed $($a.Name)"
            Write-Log "Uninstalled $($a.Name) $($a.Version)"
        } catch {
            Write-Err "Could not uninstall $($a.Name): $($_.Exception.Message)"
            Write-Log "FAILED to uninstall $($a.Name): $($_.Exception.Message)"
        }
    }
    Write-Host ''
    Wait-Key
}

# =====================================================================
#  4) Swipe prohibited files (media, password files, personal data)
# =====================================================================
$Script:MediaExt = @('.mp3', '.mp4', '.m4a', '.m4v', '.wav', '.flac', '.ogg', '.oga', '.opus', '.aac', '.wma', '.avi',
                     '.mkv', '.mov', '.wmv', '.flv', '.webm', '.mpg', '.mpeg', '.aiff', '.mid', '.3gp')
$Script:ImageExt = @('.jpg', '.jpeg', '.png', '.gif', '.bmp')
$Script:TextExt  = @('.txt', '.csv', '.log', '.ini', '.xml', '.json', '.md', '.cfg', '.conf', '.bat', '.ps1')
$Script:PiiPattern = '(?i)password\s*[:=]|\b\d{4}[- ]\d{4}[- ]\d{4}[- ]\d{4}\b|\b\d{3}-\d{2}-\d{4}\b'
$Script:SkipRootDirs = @('Windows', 'Program Files', 'Program Files (x86)', 'ProgramData', 'Users', 'System Volume Information',
                         'Recovery', 'PerfLogs', 'Documents and Settings', 'Config.Msi', '$WinREAgent', 'Boot', '$Recycle.Bin')

function Find-BadFiles {
    $drive = $env:SystemDrive + '\'
    $roots = @(Join-Path $env:SystemDrive 'Users') + @(Join-Path $env:SystemDrive '$Recycle.Bin')
    $roots += @(Get-ChildItem -LiteralPath $drive -Directory -Force -ErrorAction SilentlyContinue |
                Where-Object { $Script:SkipRootDirs -notcontains $_.Name } | ForEach-Object { $_.FullName })
    $seen = @{}
    foreach ($root in $roots) {
        Get-ChildItem -LiteralPath $root -Recurse -File -Force -ErrorAction SilentlyContinue | ForEach-Object {
            $f = $_.FullName
            if ($f.StartsWith($Script:BackupRoot, 'OrdinalIgnoreCase') -or $f -match '(?i)\\AppData\\' -or $seen.ContainsKey($f)) { return }
            $ext = $_.Extension.ToLower()
            $inUsers = $f -match '(?i)^[A-Z]:\\Users\\'
            $reason = $null
            if ($Script:MediaExt -contains $ext) { $reason = 'Music / video file' }
            elseif ($_.Name -match '(?i)password|passwd|credential|creditcard|credit_card|secret' -or $ext -eq '.kdbx') {
                $reason = 'File name looks like stored passwords / private data'
            }
            elseif ($inUsers -and $Script:TextExt -contains $ext -and $_.Length -lt 2MB -and
                    (Select-String -LiteralPath $f -Pattern $Script:PiiPattern -Quiet -ErrorAction SilentlyContinue)) {
                $reason = 'Contains passwords, card numbers or SSN-like numbers'
            }
            elseif ($inUsers -and $Script:ImageExt -contains $ext) { $reason = 'Picture (only remove if clearly not work-related)' }
            if ($reason) {
                $seen[$f] = $true
                [pscustomobject]@{ Path = $f; Reason = $reason; Size = $_.Length; Modified = $_.LastWriteTime }
            }
        }
    }
}

function Show-FileCard($f, $Number, $Total) {
    Show-CardHeader 'File Swipe' $Number $Total (Split-Path $f.Path -Leaf)
    Write-Field 'Path' $f.Path
    Write-Field 'Why flagged' $f.Reason
    Write-Field 'Size' ('{0:N0} KB' -f [Math]::Ceiling($f.Size / 1KB))
    $owner = $null
    try { $owner = (Get-Acl -LiteralPath $f.Path).Owner } catch { }
    Write-Field 'Owner' $owner
    Write-Field 'Modified' $f.Modified
    if ($f.Reason -like 'Contains*') {
        Write-Host ''
        Write-Host '  Matching lines:' -ForegroundColor DarkGray
        Select-String -LiteralPath $f.Path -Pattern $Script:PiiPattern -ErrorAction SilentlyContinue | Select-Object -First 3 | ForEach-Object {
            $l = $_.Line; if ($l.Length -gt 70) { $l = $l.Substring(0, 70) }
            Write-Host "    $l"
        }
    }
    Write-Host ''
    Write-Flag 'Answer forensics questions about files BEFORE removing them.'
    Show-CardFooter
}

function Invoke-SwipeFiles {
    $Script:SwipeLeft = 'REMOVE'; $Script:SwipeRight = 'KEEP'
    Clear-Host
    Write-Info 'Searching for media, password files and personal data (can take a few minutes)...'
    $files = @(Find-BadFiles)
    if ($files.Count -eq 0) { Write-Ok 'No suspicious files found.'; Wait-Key; return }
    $dec = Invoke-Swipe -Items $files -Draw ${function:Show-FileCard} -Label { param($f) $f.Path }
    $toRemove = Show-Review -Items $files -Decisions $dec -Label { param($f) $f.Path }
    if ($toRemove.Count -eq 0) { Write-Info 'Nothing marked for removal.'; Wait-Key; return }
    if (-not (Confirm-Yes "Move $($toRemove.Count) file(s) to the backup folder (removes them from where they are)?")) {
        Write-Info 'Cancelled.'; Wait-Key; return
    }
    foreach ($f in $toRemove) {
        if ($Script:Dry) { Write-Ok "[dry-run] would remove $($f.Path)"; continue }
        try { Move-ToBackup $f.Path; Write-Ok "Removed $($f.Path)" }
        catch { Write-Err "Could not remove $($f.Path): $($_.Exception.Message)" }
    }
    if (-not $Script:Dry -and $Script:BackupSession) { Write-Info "Copies are in $($Script:BackupSession) in case you need one back." }
    Write-Host ''
    Wait-Key
}

# =====================================================================
#  5) Windows Update checks
#     Finds things that stop Windows from updating: paused or deferred updates,
#     pinned to an old version, a custom WSUS server, update services disabled.
# =====================================================================
$Script:WUKey = 'HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate'
$Script:AUKey = 'HKLM\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU'

function Test-UpdatePolicies {
    $wu = Get-RegValue $Script:WUKey 'WUServer'
    if ($wu) {
        Add-Issue -Category 'Updates' -Title 'Updates come from a WSUS server' `
            -Detail "WUServer = $wu`nUseWUServer = $(Get-RegValue $Script:AUKey 'UseWUServer')`nA fake or dead update server means no updates." `
            -Warning 'On a domain / Server image this may be on purpose - check the README.' `
            -FixDesc 'remove the WSUS server settings so Windows uses Microsoft Update' `
            -Fix {
                foreach ($n in 'WUServer', 'WUStatusServer', 'UpdateServiceUrlAlternate') {
                    if ($null -ne (Get-RegValue $Script:WUKey $n)) { Remove-RegValue $Script:WUKey $n }
                }
                if ($null -ne (Get-RegValue $Script:AUKey 'UseWUServer')) { Set-RegValue $Script:AUKey 'UseWUServer' 0 }
            }
    }
    if ((Get-RegValue $Script:WUKey 'TargetReleaseVersion') -eq 1) {
        Add-Issue -Category 'Updates' -Title 'Locked to an old Windows version' `
            -Detail "TargetReleaseVersion is on, pinned to: $(Get-RegValue $Script:WUKey 'ProductVersion') $(Get-RegValue $Script:WUKey 'TargetReleaseVersionInfo')" `
            -FixDesc 'remove the version lock' `
            -Fix { foreach ($n in 'TargetReleaseVersion', 'TargetReleaseVersionInfo', 'ProductVersion') { if ($null -ne (Get-RegValue $Script:WUKey $n)) { Remove-RegValue $Script:WUKey $n } } }
    }
    $deferNames = @('DeferFeatureUpdates', 'DeferFeatureUpdatesPeriodInDays', 'DeferQualityUpdates', 'DeferQualityUpdatesPeriodInDays',
                    'PauseFeatureUpdatesStartTime', 'PauseQualityUpdatesStartTime', 'DeferUpgrade', 'DeferUpgradePeriod',
                    'DeferUpdatePeriod', 'PauseDeferrals')
    $found = @($deferNames | Where-Object { $v = Get-RegValue $Script:WUKey $_; $null -ne $v -and "$v" -ne '0' -and "$v" -ne '' })
    if ($found.Count -gt 0) {
        Add-Issue -Category 'Updates' -Title 'Updates are deferred or paused by policy' `
            -Detail (($found | ForEach-Object { "$_ = $(Get-RegValue $Script:WUKey $_)" }) -join "`n") `
            -FixDesc 'remove the deferral / pause policies' -Arg $found `
            -Fix { param($names) foreach ($n in $names) { Remove-RegValue $Script:WUKey $n } }
    }
    $blockNames = @('DisableWindowsUpdateAccess', 'SetDisableUXWUAccess', 'DoNotConnectToWindowsUpdateInternetLocations')
    $found = @($blockNames | Where-Object { (Get-RegValue $Script:WUKey $_) -eq 1 })
    if ($found.Count -gt 0) {
        Add-Issue -Category 'Updates' -Title 'Windows Update is blocked by policy' `
            -Detail (($found | ForEach-Object { "$_ = 1" }) -join "`n") `
            -FixDesc 'remove the blocking policies' -Arg $found `
            -Fix { param($names) foreach ($n in $names) { Remove-RegValue $Script:WUKey $n } }
    }
}

function Test-UpdatePause {
    $key = 'HKLM\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings'
    $names = @('PauseUpdatesExpiryTime', 'PauseFeatureUpdatesEndTime', 'PauseQualityUpdatesEndTime', 'PauseUpdatesStartTime',
               'PauseFeatureUpdatesStartTime', 'PauseQualityUpdatesStartTime', 'FlightSettingsMaxPauseDays',
               'DeferFeatureUpdatesPeriodInDays', 'DeferQualityUpdatesPeriodInDays')
    $found = @($names | Where-Object { $v = Get-RegValue $key $_; $null -ne $v -and "$v" -ne '0' -and "$v" -ne '' })
    if ($found.Count -eq 0) { return }
    Add-Issue -Category 'Updates' -Title 'Updates are paused' `
        -Detail (($found | ForEach-Object { "$_ = $(Get-RegValue $key $_)" }) -join "`n") `
        -FixDesc 'remove the pause settings (Settings > Windows Update > Resume)' -Arg $found `
        -Fix { param($names) foreach ($n in $names) { Remove-RegValue 'HKLM\SOFTWARE\Microsoft\WindowsUpdate\UX\Settings' $n } }
}

function Test-UpdateServices {
    $want = [ordered]@{ 'wuauserv' = 'Manual'; 'BITS' = 'Manual'; 'UsoSvc' = 'Automatic'; 'CryptSvc' = 'Automatic'; 'TrustedInstaller' = 'Manual' }
    foreach ($n in $want.Keys) {
        $s = Get-Service -Name $n -ErrorAction SilentlyContinue
        if (-not $s -or $s.StartType -ne 'Disabled') { continue }
        Add-Issue -Category 'Updates' -Title "$($s.DisplayName) service is disabled" `
            -Detail "$n is Disabled, so Windows can't update." `
            -FixDesc "set $n to $($want[$n]) and start it" -Arg @($n, $want[$n]) `
            -Fix { param($a) Set-Service -Name $a[0] -StartupType $a[1]; Start-Service -Name $a[0] -ErrorAction SilentlyContinue }
    }
    $medic = Get-RegValue 'HKLM\SYSTEM\CurrentControlSet\Services\WaaSMedicSvc' 'Start'
    if ($medic -eq 4) {
        Add-Issue -Category 'Updates' -Title 'Windows Update Medic service is disabled' `
            -Detail 'WaaSMedicSvc repairs Windows Update. It is protected, so the script may not be able to change it.' `
            -FixDesc 'set WaaSMedicSvc back to Manual (registry Start = 3)' `
            -Fix { Set-RegValue 'HKLM\SYSTEM\CurrentControlSet\Services\WaaSMedicSvc' 'Start' 3 }
    }
}

function Test-AutoUpdate {
    $noAuto = Get-RegValue $Script:AUKey 'NoAutoUpdate'
    $opt = Get-RegValue $Script:AUKey 'AUOptions'
    if ($noAuto -eq 1 -or ($null -ne $opt -and @(1, 2) -contains $opt)) {
        Add-Issue -Category 'Updates' -Title 'Automatic updates are off' `
            -Detail "NoAutoUpdate = $noAuto, AUOptions = $opt (4 = download and install automatically)." `
            -Warning 'Also check Settings > Windows Update > Advanced options.' `
            -FixDesc 'turn automatic updates on (NoAutoUpdate = 0, AUOptions = 4)' `
            -Fix { Set-RegValue $Script:AUKey 'NoAutoUpdate' 0; Set-RegValue $Script:AUKey 'AUOptions' 4 }
    }
}

function Test-LastUpdate {
    $last = $null
    try { $last = (New-Object -ComObject Microsoft.Update.AutoUpdate).Results.LastInstallationSuccessDate } catch { }
    $days = $null
    if ($last) { $days = [int]((Get-Date) - [datetime]$last).TotalDays }
    if ($null -ne $days -and $days -le 7) { return }
    Add-Issue -Category 'Updates' -Title 'Updates not installed recently' `
        -Detail $(if ($null -eq $days) { "Couldn't find when updates were last installed." } else { "Last successful update install was $days day(s) ago." }) `
        -Warning "Fix the other Windows Update problems first.`nStart this EARLY - updates are slow. Keep working while they download." `
        -FixDesc 'open Windows Update and start checking for updates' `
        -Fix {
            Start-Process 'ms-settings:windowsupdate-action' -ErrorAction SilentlyContinue
            $uso = Join-Path $env:windir 'System32\UsoClient.exe'
            if (Test-Path $uso) { Start-Process $uso -ArgumentList 'StartInteractiveScan' -ErrorAction SilentlyContinue }
        }
}

$Script:UpdateChecks = @('Test-UpdatePolicies', 'Test-UpdatePause', 'Test-UpdateServices', 'Test-AutoUpdate', 'Test-LastUpdate')

# =====================================================================
#  6) Password, lockout, audit policy & security options
# =====================================================================
function Test-PasswordPolicy {
    if ($Script:IsDC) {
        $p = Get-ADDefaultDomainPasswordPolicy
        $bad = @()
        if ($p.MinPasswordLength -lt $Script:PwMinLength) { $bad += "Minimum length is $($p.MinPasswordLength)" }
        if (-not $p.ComplexityEnabled) { $bad += 'Complexity is off' }
        if ($p.ReversibleEncryptionEnabled) { $bad += 'Reversible encryption is ON' }
        if ($p.PasswordHistoryCount -lt $Script:PwHistory) { $bad += "History is $($p.PasswordHistoryCount)" }
        if ($p.MaxPasswordAge.TotalDays -eq 0 -or $p.MaxPasswordAge.TotalDays -gt $Script:PwMaxAge) { $bad += "Maximum age is $($p.MaxPasswordAge.TotalDays) days" }
        if ($p.MinPasswordAge.TotalDays -lt $Script:PwMinAge) { $bad += "Minimum age is $($p.MinPasswordAge.TotalDays) days" }
        if ($p.LockoutThreshold -eq 0 -or $p.LockoutThreshold -gt 10) { $bad += "Lockout threshold is $($p.LockoutThreshold)" }
        if ($p.LockoutDuration.TotalMinutes -lt 15) { $bad += "Lockout duration is $($p.LockoutDuration.TotalMinutes) min" }
        if ($bad.Count -eq 0) { return }
        Add-Issue -Category 'Password policy' -Title 'Weak domain password / lockout policy' `
            -Detail ("Default Domain Policy:`n" + (($bad | ForEach-Object { "  $_" }) -join "`n")) `
            -FixDesc "length $($Script:PwMinLength), complexity on, history $($Script:PwHistory), age $($Script:PwMinAge)-$($Script:PwMaxAge) days, lockout $($Script:LockCount) tries / $($Script:LockMinutes) min" `
            -Fix {
                $t = New-TimeSpan -Minutes $Script:LockMinutes
                Set-ADDefaultDomainPasswordPolicy -Identity (Get-ADDomain).DistinguishedName -MinPasswordLength $Script:PwMinLength `
                    -ComplexityEnabled $true -ReversibleEncryptionEnabled $false -PasswordHistoryCount $Script:PwHistory `
                    -MaxPasswordAge (New-TimeSpan -Days $Script:PwMaxAge) -MinPasswordAge (New-TimeSpan -Days $Script:PwMinAge) `
                    -LockoutThreshold $Script:LockCount -LockoutDuration $t -LockoutObservationWindow $t
                & gpupdate.exe /force | Out-Null
            }
        return
    }
    $sa = (Get-SecPol)['System Access']
    if (-not $sa) { return }
    $bad = @()
    if ([int]$sa['MinimumPasswordLength'] -lt $Script:PwMinLength) { $bad += "Minimum password length is $($sa['MinimumPasswordLength']) (want $($Script:PwMinLength))" }
    if ($sa['PasswordComplexity'] -ne '1') { $bad += 'Password must meet complexity requirements is OFF' }
    $max = [int]$sa['MaximumPasswordAge']
    if ($max -le 0 -or $max -gt $Script:PwMaxAge) { $bad += "Maximum password age is $max days (want $($Script:PwMaxAge))" }
    if ([int]$sa['MinimumPasswordAge'] -lt $Script:PwMinAge) { $bad += "Minimum password age is $($sa['MinimumPasswordAge']) days (want $($Script:PwMinAge))" }
    if ([int]$sa['PasswordHistorySize'] -lt $Script:PwHistory) { $bad += "Password history is $($sa['PasswordHistorySize']) (want $($Script:PwHistory))" }
    if ($sa['ClearTextPassword'] -ne '0') { $bad += 'Store passwords using reversible encryption is ON' }
    if ($bad.Count -gt 0) {
        Add-Issue -Category 'Password policy' -Title "$($bad.Count) weak password setting(s)" `
            -Detail ("secpol.msc > Account Policies > Password Policy:`n" + (($bad | ForEach-Object { "  $_" }) -join "`n")) `
            -FixDesc 'set the password policy from the checklist (secedit)' `
            -Fix {
                Set-SecPol 'System Access' @{
                    MinimumPasswordLength = $Script:PwMinLength; PasswordComplexity = 1; MaximumPasswordAge = $Script:PwMaxAge
                    MinimumPasswordAge = $Script:PwMinAge; PasswordHistorySize = $Script:PwHistory; ClearTextPassword = 0 }
            }
    }
    $bad = @()
    $count = [int]$sa['LockoutBadCount']
    if ($count -eq 0 -or $count -gt 10) { $bad += "Account lockout threshold is $count (want $($Script:LockCount))" }
    if ($count -ne 0) {
        if ([int]$sa['LockoutDuration'] -lt 15) { $bad += "Lockout duration is $($sa['LockoutDuration']) min (want $($Script:LockMinutes))" }
        if ([int]$sa['ResetLockoutCount'] -lt 15) { $bad += "Reset lockout counter after $($sa['ResetLockoutCount']) min (want $($Script:LockMinutes))" }
    }
    if ($bad.Count -gt 0) {
        Add-Issue -Category 'Password policy' -Title 'Weak account lockout policy' `
            -Detail ("secpol.msc > Account Policies > Account Lockout Policy:`n" + (($bad | ForEach-Object { "  $_" }) -join "`n")) `
            -FixDesc "lock accounts after $($Script:LockCount) bad tries for $($Script:LockMinutes) minutes (secedit)" `
            -Fix { Set-SecPol 'System Access' @{ LockoutBadCount = $Script:LockCount; LockoutDuration = $Script:LockMinutes; ResetLockoutCount = $Script:LockMinutes } }
    }
}

function Test-AuditPolicy {
    $rows = @(& auditpol.exe /get /category:* /r | Where-Object { $_ -and $_.Trim() } | ConvertFrom-Csv)
    if ($rows.Count -eq 0) { return }
    $bad = @($rows | Where-Object { $_.'Inclusion Setting' -ne 'Success and Failure' })
    if ($bad.Count -eq 0) { return }
    $shown = @($bad | Select-Object -First 12 | ForEach-Object { '  {0}: {1}' -f $_.Subcategory, $_.'Inclusion Setting' })
    if ($bad.Count -gt 12) { $shown += "  ...and $($bad.Count - 12) more" }
    Add-Issue -Category 'Audit policy' -Title "$($bad.Count) audit setting(s) not on Success and Failure" `
        -Detail ($shown -join "`n") `
        -Warning 'On a domain controller, Group Policy may set these back.' `
        -FixDesc 'auditpol /set /category:* /success:enable /failure:enable' `
        -Fix {
            $bk = Join-Path (Get-BackupSession) 'auditpol-before.csv'
            & auditpol.exe /backup "/file:$bk" | Out-Null
            & auditpol.exe /set /category:* /success:enable /failure:enable | Out-Null
            if ($LASTEXITCODE -ne 0) { throw "auditpol exit code $LASTEXITCODE" }
        }
}

$Script:PolSys = 'HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System'
$Script:Lsa    = 'HKLM\SYSTEM\CurrentControlSet\Control\Lsa'
# key | value name | wanted | value Windows uses when it's missing | secpol name
$Script:SecurityOptions = @(
    @($Script:Lsa, 'LimitBlankPasswordUse', 1, 1, 'Accounts: Limit local account use of blank passwords to console logon only'),
    @($Script:PolSys, 'DontDisplayLastUserName', 1, 0, 'Interactive logon: Do not display last user name'),
    @($Script:PolSys, 'DisableCAD', 0, 1, 'Interactive logon: Do not require CTRL+ALT+DEL (should be Disabled)'),
    @($Script:Lsa, 'RestrictAnonymousSAM', 1, 1, 'Network access: Do not allow anonymous enumeration of SAM accounts'),
    @($Script:Lsa, 'RestrictAnonymous', 1, 0, 'Network access: Do not allow anonymous enumeration of SAM accounts and shares'),
    @($Script:Lsa, 'EveryoneIncludesAnonymous', 0, 0, 'Network access: Let Everyone permissions apply to anonymous users (should be Disabled)'),
    @($Script:Lsa, 'NoLMHash', 1, 1, 'Network security: Do not store LAN Manager hash value'),
    @($Script:Lsa, 'LmCompatibilityLevel', 5, 3, 'Network security: LAN Manager authentication level (NTLMv2 only, refuse LM & NTLM)'),
    @($Script:PolSys, 'ShutdownWithoutLogon', 0, 1, 'Shutdown: Allow system to be shut down without having to log on (should be Disabled)'),
    @($Script:PolSys, 'EnableLUA', 1, 1, 'User Account Control: Run all administrators in Admin Approval Mode'),
    @($Script:PolSys, 'ConsentPromptBehaviorAdmin', 2, 5, 'UAC: Behavior of the elevation prompt for administrators (consent on secure desktop)'),
    @($Script:PolSys, 'PromptOnSecureDesktop', 1, 1, 'UAC: Switch to the secure desktop when prompting for elevation'),
    @($Script:PolSys, 'FilterAdministratorToken', 1, 0, 'UAC: Admin Approval Mode for the built-in Administrator account'),
    @($Script:PolSys, 'EnableInstallerDetection', 1, 1, 'UAC: Detect application installations and prompt for elevation'),
    @($Script:PolSys, 'EnableSecureUIAPaths', 1, 1, 'UAC: Only elevate UIAccess applications installed in secure locations'),
    @($Script:PolSys, 'EnableVirtualization', 1, 1, 'UAC: Virtualize file and registry write failures to per-user locations')
)

function Test-SecurityOptions {
    foreach ($o in $Script:SecurityOptions) {
        $cur = Get-RegValue $o[0] $o[1]
        $eff = $cur
        if ($null -eq $eff) { $eff = $o[3] }
        if ([int]$eff -eq $o[2]) { continue }
        $warn = ''
        if ($o[1] -eq 'LmCompatibilityLevel') { $warn = 'Can break connections to very old servers or shares.' }
        if ($o[1] -eq 'EnableLUA') { $warn = 'Needs a restart to take effect.' }
        if ($Script:IsDC) { $warn = ($warn + "`nOn a domain controller, Group Policy may set this back.").Trim() }
        Add-Issue -Category 'Security options' -Title $o[1] `
            -Detail ("$($o[4])`n`nRegistry: $($o[0])\$($o[1])`nNow: " + $(if ($null -eq $cur) { "not set (acts like $($o[3]))" } else { $cur }) + "   Should be: $($o[2])") `
            -Warning $warn -FixDesc "set $($o[1]) = $($o[2])" -Arg $o `
            -Fix { param($o) Set-RegValue $o[0] $o[1] $o[2] }
    }
}

function Test-BuiltinAccounts {
    if ($Script:IsDC) {
        $guest = Get-ADUser -Filter * | Where-Object { $_.SID.Value -like '*-501' } | Select-Object -First 1
        if ($guest -and $guest.Enabled) {
            Add-Issue -Category 'Accounts' -Title 'Guest account is enabled' -Detail 'Anyone can log in as Guest.' `
                -FixDesc 'disable the Guest account' -Arg $guest.SID.Value -Fix { param($s) Disable-ADAccount -Identity $s }
        }
        return
    }
    foreach ($u in @(Get-LocalUser | Where-Object { $_.SID.Value -like '*-501' -or $_.SID.Value -like '*-500' })) {
        if (-not $u.Enabled) { continue }
        if ($u.SID.Value -like '*-501') {
            Add-Issue -Category 'Accounts' -Title 'Guest account is enabled' -Detail 'Anyone can log in as Guest.' `
                -FixDesc 'disable the Guest account' -Arg $u.SID.Value -Fix { param($s) Disable-LocalUser -SID $s }
        } elseif (Test-IsMe $u.Name) {
            Add-Issue -Category 'Accounts' -Title 'Built-in Administrator is enabled' `
                -Detail "You're logged in as the built-in Administrator ($($u.Name))." `
                -Manual 'log in with the admin account the README gives you, then disable the built-in Administrator'
        } else {
            Add-Issue -Category 'Accounts' -Title 'Built-in Administrator is enabled' `
                -Detail "The built-in Administrator account ($($u.Name)) is enabled. It's a favourite target for password guessing." `
                -Warning "Make sure you know the password of another admin account first (you're running as $env:USERNAME)." `
                -FixDesc "disable $($u.Name)" -Arg $u.SID.Value -Fix { param($s) Disable-LocalUser -SID $s }
        }
    }
}

function Test-UserPasswordFlags {
    if ($Script:IsDC) {
        $checks = @(
            @('PasswordNeverExpires', "{PasswordNeverExpires -eq `$true}", 'Password never expires', { param($s) Set-ADUser -Identity $s -PasswordNeverExpires $false }),
            @('PasswordNotRequired', "{PasswordNotRequired -eq `$true}", 'No password required', { param($s) Set-ADUser -Identity $s -PasswordNotRequired $false }),
            @('AllowReversiblePasswordEncryption', "{AllowReversiblePasswordEncryption -eq `$true}", 'Password stored with reversible encryption', { param($s) Set-ADUser -Identity $s -AllowReversiblePasswordEncryption $false }),
            @('DoesNotRequirePreAuth', "{DoesNotRequirePreAuth -eq `$true}", 'Kerberos pre-authentication not required', { param($s) Set-ADAccountControl -Identity $s -DoesNotRequirePreAuth $false })
        )
        foreach ($c in $checks) {
            $users = @(Get-ADUser -Filter $c[1] -Properties $c[0] | Where-Object { -not (Test-Builtin $_.SID.Value) })
            foreach ($u in $users) {
                Add-Issue -Category 'Accounts' -Title "$($u.SamAccountName): $($c[2])" `
                    -Detail "$($c[2]) is set on $($u.SamAccountName)." -FixDesc "turn off '$($c[2])'" -Arg $u.SID.Value -Fix $c[3]
            }
        }
        return
    }
    foreach ($u in @(Get-LocalUser | Where-Object { $_.Enabled -and -not (Test-Builtin $_.SID.Value) })) {
        if (-not $u.PasswordRequired) {
            Add-Issue -Category 'Accounts' -Title "$($u.Name): no password required" `
                -Detail "$($u.Name) is allowed to have a blank password." `
                -FixDesc "require a password for $($u.Name)" -Arg $u.Name `
                -Fix { param($n) & net.exe user $n /passwordreq:yes | Out-Null; if ($LASTEXITCODE -ne 0) { throw "net user exit code $LASTEXITCODE" } }
        }
        if ($null -eq $u.PasswordExpires) {
            Add-Issue -Category 'Accounts' -Title "$($u.Name): password never expires" `
                -Detail "$($u.Name)'s password never expires." `
                -FixDesc "turn off 'Password never expires' for $($u.Name)" -Arg $u.SID.Value `
                -Fix { param($s) Set-LocalUser -SID $s -PasswordNeverExpires $false }
        }
        if (-not $u.UserMayChangePassword) {
            Add-Issue -Category 'Accounts' -Title "$($u.Name): can't change password" `
                -Detail "$($u.Name) is not allowed to change their own password." `
                -FixDesc "let $($u.Name) change their password" -Arg $u.SID.Value `
                -Fix { param($s) Set-LocalUser -SID $s -UserMayChangePassword $true }
        }
    }
}

# Blank password test: a network logon with an empty password fails with error 1327 when the password
# really is blank (blocked by LimitBlankPasswordUse). A wrong password costs one bad-logon count.
function Test-BlankPasswords {
    if (-not ('CpHarden.Native' -as [type])) {
        Add-Type -Namespace CpHarden -Name Native -MemberDefinition @'
[DllImport("advapi32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
public static extern bool LogonUser(string user, string domain, string password, int logonType, int provider, out IntPtr token);
[DllImport("kernel32.dll")]
public static extern bool CloseHandle(IntPtr handle);
'@
    }
    $domain = '.'
    if ($Script:IsDC) { $domain = $env:USERDOMAIN }
    Write-Info 'Testing for blank passwords (counts as one wrong password for each user)...'
    $users = @(Get-UserRecords | Where-Object { $_.Enabled -and -not (Test-Builtin $_.Sid) })
    foreach ($u in $users) {
        $token = [IntPtr]::Zero
        $ok = [CpHarden.Native]::LogonUser($u.Name, $domain, '', 3, 0, [ref]$token)
        $code = [Runtime.InteropServices.Marshal]::GetLastWin32Error()
        if ($ok) { [void][CpHarden.Native]::CloseHandle($token) }
        if (-not ($ok -or $code -eq 1327)) { continue }
        Add-Issue -Category 'Accounts' -Title "$($u.Name) has a BLANK password" `
            -Detail "Anyone can log in as $($u.Name) without a password." `
            -Warning 'If the README gives this user a password, use that one.' `
            -FixDesc "ask you for a new password for $($u.Name)" -Arg $u `
            -Fix {
                param($u)
                $pw = Read-Host "New password for $($u.Name)" -AsSecureString
                if ($Script:IsDC) { Set-ADAccountPassword -Identity $u.Sid -Reset -NewPassword $pw }
                else { Set-LocalUser -SID $u.Sid -Password $pw }
            }
    }
}

function Test-Autologon {
    $key = 'HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon'
    $auto = Get-RegValue $key 'AutoAdminLogon'
    $pw = Get-RegValue $key 'DefaultPassword'
    if ("$auto" -ne '1' -and $null -eq $pw) { return }
    Add-Issue -Category 'Accounts' -Title 'Automatic login is on' `
        -Detail ("AutoAdminLogon = $auto, DefaultUserName = $(Get-RegValue $key 'DefaultUserName')" + $(if ($null -ne $pw) { "`nA password is stored in plain text in the registry (DefaultPassword)!" } else { '' })) `
        -FixDesc 'turn off automatic login and delete the stored password' `
        -Fix {
            $k = 'HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon'
            Set-RegValue $k 'AutoAdminLogon' '0' 'String'
            if ($null -ne (Get-RegValue $k 'DefaultPassword')) { Remove-RegValue $k 'DefaultPassword' }
        }
}

function Test-ScreenLock {
    $v = Get-RegValue $Script:PolSys 'InactivityTimeoutSecs'
    if ($null -ne $v -and $v -gt 0 -and $v -le 900) { return }
    Add-Issue -Category 'Accounts' -Title 'No automatic screen lock' `
        -Detail "Interactive logon: Machine inactivity limit = $(if ($null -eq $v) { 'not set' } else { "$v seconds" })." `
        -FixDesc 'lock the screen after 15 minutes of inactivity' `
        -Fix { Set-RegValue $Script:PolSys 'InactivityTimeoutSecs' 900 }
}

$Script:PolicyChecks = @('Test-BlankPasswords', 'Test-BuiltinAccounts', 'Test-Autologon', 'Test-UserPasswordFlags',
                         'Test-PasswordPolicy', 'Test-AuditPolicy', 'Test-SecurityOptions', 'Test-ScreenLock')

# =====================================================================
#  7) Firewall, Defender & system settings
# =====================================================================
function Test-Firewall {
    $bad = @()
    foreach ($p in @(Get-NetFirewallProfile)) {
        if ($p.Enabled -ne $true) { $bad += "$($p.Name) profile: firewall is OFF" }
        if ($p.DefaultInboundAction -eq 'Allow') { $bad += "$($p.Name) profile: allows all incoming traffic" }
    }
    $polKey = 'HKLM\SOFTWARE\Policies\Microsoft\WindowsFirewall'
    $polOff = @()
    foreach ($prof in 'DomainProfile', 'PrivateProfile', 'PublicProfile', 'StandardProfile') {
        if ((Get-RegValue "$polKey\$prof" 'EnableFirewall') -eq 0) { $polOff += $prof; $bad += "Policy turns the firewall off ($prof)" }
    }
    if ($bad.Count -eq 0) { return }
    Add-Issue -Category 'Firewall' -Title 'Firewall not set up' -Detail ($bad -join "`n") `
        -Warning 'Rules that already allow required services (e.g. Remote Desktop) keep working.' `
        -FixDesc 'turn the firewall on for all profiles and block incoming by default' -Arg $polOff `
        -Fix {
            param($polOff)
            foreach ($prof in $polOff) { Remove-RegValue "HKLM\SOFTWARE\Policies\Microsoft\WindowsFirewall\$prof" 'EnableFirewall' }
            Set-NetFirewallProfile -Profile Domain, Private, Public -Enabled True -DefaultInboundAction Block -DefaultOutboundAction Allow
        }
}

function Test-FirewallRules {
    $apps = @{}
    foreach ($f in @(Get-NetFirewallApplicationFilter -All -ErrorAction SilentlyContinue)) { $apps[$f.InstanceID] = $f.Program }
    foreach ($r in @(Get-NetFirewallRule -Direction Inbound -Enabled True -Action Allow -ErrorAction SilentlyContinue)) {
        $prog = $apps[$r.Name]
        if ($prog -eq 'Any' -or $prog -eq 'System') { $prog = $null }
        $exe = $null
        if ($prog) { $exe = [Environment]::ExpandEnvironmentVariables($prog) }
        $why = @()
        if ($r.DisplayName -match '(?i)\b(nc|ncat|netcat|backdoor|shell|meterpreter|rat)\b') { $why += 'The rule name looks like a backdoor.' }
        if ($exe -and $Script:LolBins -contains (Split-Path $exe -Leaf).ToLower()) { $why += "It lets $((Split-Path $exe -Leaf)) accept connections." }
        if ($exe -and (Test-UserWritablePath $exe)) { $why += 'The program is in a folder normal users can write to.' }
        if ($why.Count -eq 0) { continue }
        Add-Issue -Category 'Firewall' -Title "Allow rule: $($r.DisplayName)" `
            -Detail ("Inbound allow rule '$($r.DisplayName)'`nProgram: $(if ($exe) { $exe } else { 'any' })`n`n" + ($why -join "`n")) `
            -Warning 'Keep it if the README needs this program to accept connections.' `
            -FixDesc 'disable this firewall rule' -Arg $r.Name -Fix { param($n) Disable-NetFirewallRule -Name $n }
    }
}

function Test-Defender {
    $polKey = 'HKLM\SOFTWARE\Policies\Microsoft\Windows Defender'
    $rtKey  = "$polKey\Real-Time Protection"
    $polBad = @()
    foreach ($n in 'DisableAntiSpyware', 'DisableAntiVirus') { if ((Get-RegValue $polKey $n) -eq 1) { $polBad += @(, @($polKey, $n)) } }
    foreach ($n in 'DisableRealtimeMonitoring', 'DisableBehaviorMonitoring', 'DisableOnAccessProtection', 'DisableIOAVProtection', 'DisableScanOnRealtimeEnable') {
        if ((Get-RegValue $rtKey $n) -eq 1) { $polBad += @(, @($rtKey, $n)) }
    }
    if ($polBad.Count -gt 0) {
        Add-Issue -Category 'Defender' -Title 'Policy turns Defender off' `
            -Detail (($polBad | ForEach-Object { "$($_[0])\$($_[1]) = 1" }) -join "`n") `
            -FixDesc 'remove the policies that turn Defender off' -Arg $polBad `
            -Fix { param($list) foreach ($x in $list) { Remove-RegValue $x[0] $x[1] } }
    }
    $pref = $null; $status = $null
    try { $pref = Get-MpPreference -ErrorAction Stop; $status = Get-MpComputerStatus -ErrorAction Stop } catch {
        Add-Issue -Category 'Defender' -Title "Can't read Windows Defender" -Detail $_.Exception.Message `
            -Manual 'open Windows Security > Virus & threat protection and turn protection on (or check another antivirus is installed)'
        return
    }
    $off = @()
    if ($pref.DisableRealtimeMonitoring) { $off += 'Real-time protection' }
    if ($pref.DisableBehaviorMonitoring) { $off += 'Behavior monitoring' }
    if ($pref.DisableIOAVProtection) { $off += 'Scanning of downloads' }
    if ($pref.DisableScriptScanning) { $off += 'Script scanning' }
    if ($pref.DisableBlockAtFirstSeen) { $off += 'Block at first sight' }
    if ($pref.MAPSReporting -eq 0) { $off += 'Cloud-delivered protection' }
    if ($pref.PUAProtection -eq 0) { $off += 'Potentially unwanted app blocking' }
    if ($off.Count -gt 0) {
        Add-Issue -Category 'Defender' -Title "$($off.Count) Defender protection(s) off" -Detail ("Turned off:`n" + (($off | ForEach-Object { "  $_" }) -join "`n")) `
            -FixDesc 'turn them back on (Set-MpPreference)' `
            -Fix {
                Set-MpPreference -DisableRealtimeMonitoring $false -DisableBehaviorMonitoring $false -DisableIOAVProtection $false `
                    -DisableScriptScanning $false -DisableBlockAtFirstSeen $false -MAPSReporting Advanced -PUAProtection Enabled
            }
    }
    if ($status.AntivirusSignatureAge -gt 1) {
        Add-Issue -Category 'Defender' -Title 'Virus definitions are out of date' `
            -Detail "Definitions are $($status.AntivirusSignatureAge) day(s) old." `
            -FixDesc 'update Defender definitions (Update-MpSignature)' -Fix { Update-MpSignature }
    }
    if ($status.PSObject.Properties['IsTamperProtected'] -and -not $status.IsTamperProtected) {
        Add-Issue -Category 'Defender' -Title 'Tamper protection is off' -Detail 'Malware can turn Defender off.' `
            -Manual 'Windows Security > Virus & threat protection > Manage settings > Tamper Protection: On'
    }
    foreach ($kind in 'ExclusionPath', 'ExclusionProcess', 'ExclusionExtension', 'ExclusionIpAddress') {
        foreach ($x in @($pref.$kind)) {
            if (-not $x -or $x -like 'N/A*') { continue }
            Add-Issue -Category 'Defender' -Title "Exclusion: $x" `
                -Detail "Defender skips scanning this ($kind):`n  $x`nMalware often adds itself here." `
                -Warning 'Keep it only if the README asks for it.' `
                -FixDesc 'remove this exclusion' -Arg @($kind, $x) `
                -Fix { param($a) $p = @{ $a[0] = $a[1] }; Remove-MpPreference @p }
        }
    }
}

function Test-SmartScreen {
    $bad = @()
    if ((Get-RegValue 'HKLM\SOFTWARE\Policies\Microsoft\Windows\System' 'EnableSmartScreen') -eq 0) { $bad += 'Policy: EnableSmartScreen = 0' }
    if ((Get-RegValue 'HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer' 'SmartScreenEnabled') -eq 'Off') { $bad += 'Explorer: SmartScreenEnabled = Off' }
    if ((Get-RegValue 'HKLM\SOFTWARE\Policies\Microsoft\Edge' 'SmartScreenEnabled') -eq 0) { $bad += 'Edge policy: SmartScreenEnabled = 0' }
    if ($bad.Count -eq 0) { return }
    Add-Issue -Category 'System' -Title 'SmartScreen is off' -Detail (($bad -join "`n") + "`nSmartScreen warns before running unknown downloads.") `
        -FixDesc 'turn SmartScreen back on' `
        -Fix {
            if ((Get-RegValue 'HKLM\SOFTWARE\Policies\Microsoft\Windows\System' 'EnableSmartScreen') -eq 0) { Set-RegValue 'HKLM\SOFTWARE\Policies\Microsoft\Windows\System' 'EnableSmartScreen' 1 }
            if ((Get-RegValue 'HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer' 'SmartScreenEnabled') -eq 'Off') { Set-RegValue 'HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer' 'SmartScreenEnabled' 'Warn' 'String' }
            if ((Get-RegValue 'HKLM\SOFTWARE\Policies\Microsoft\Edge' 'SmartScreenEnabled') -eq 0) { Remove-RegValue 'HKLM\SOFTWARE\Policies\Microsoft\Edge' 'SmartScreenEnabled' }
        }
}

function Test-Smb {
    $cfg = $null
    try { $cfg = Get-SmbServerConfiguration -ErrorAction Stop } catch { return }
    if ($cfg.EnableSMB1Protocol) {
        Add-Issue -Category 'System' -Title 'SMBv1 is on' -Detail 'SMB version 1 is old and was used by WannaCry.' `
            -FixDesc 'turn off SMBv1 (Set-SmbServerConfiguration)' -Fix { Set-SmbServerConfiguration -EnableSMB1Protocol $false -Force }
    }
    if (-not $cfg.RequireSecuritySignature) {
        Add-Issue -Category 'System' -Title "SMB signing isn't required" `
            -Detail "Microsoft network server: Digitally sign communications (always) is off." `
            -Warning 'Very old devices may not connect after this.' `
            -FixDesc 'require SMB signing' -Fix { Set-SmbServerConfiguration -RequireSecuritySignature $true -Force }
    }
}

function Test-AutoPlay {
    $v = Get-RegValue 'HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer' 'NoDriveTypeAutoRun'
    if ($v -eq 255) { return }
    Add-Issue -Category 'System' -Title 'AutoPlay is on' -Detail "NoDriveTypeAutoRun = $(if ($null -eq $v) { 'not set' } else { $v }) (255 turns AutoPlay off for all drives)." `
        -FixDesc 'turn AutoPlay off for all drives' `
        -Fix { Set-RegValue 'HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer' 'NoDriveTypeAutoRun' 255 }
}

$Script:SystemChecks = @('Test-Firewall', 'Test-FirewallRules', 'Test-Defender', 'Test-SmartScreen', 'Test-Smb', 'Test-AutoPlay')

# =====================================================================
#  8) Services, remote access, shares & features
# =====================================================================
$Script:RiskyServices = [ordered]@{
    'RemoteRegistry' = 'Remote Registry - lets others edit the registry over the network'
    'TermService'    = 'Remote Desktop Services (RDP)'
    'TlntSvr'        = 'Telnet server - plain-text remote shell'
    'ftpsvc'         = 'Microsoft FTP Service'
    'MSFTPSVC'       = 'FTP Publishing Service'
    'SNMP'           = 'SNMP Service'
    'SNMPTRAP'       = 'SNMP Trap'
    'W3SVC'          = 'World Wide Web Publishing (IIS web server)'
    'WMSvc'          = 'IIS remote management'
    'SMTPSVC'        = 'SMTP mail server'
    'upnphost'       = 'UPnP Device Host'
    'SSDPSRV'        = 'SSDP Discovery'
    'simptcp'        = 'Simple TCP/IP Services'
    'SharedAccess'   = 'Internet Connection Sharing'
    'RasAuto'        = 'Remote Access Auto Connection Manager'
    'RemoteAccess'   = 'Routing and Remote Access'
    'WinRM'          = 'Windows Remote Management (PowerShell remoting)'
    'sshd'           = 'OpenSSH server'
    'Fax'            = 'Fax'
    'Browser'        = 'Computer Browser (legacy)'
    'p2psvc'         = 'Peer Networking Grouping'
    'p2pimsvc'       = 'Peer Networking Identity Manager'
    'PNRPsvc'        = 'Peer Name Resolution Protocol'
    'tvnserver'      = 'TightVNC server'
    'uvnc_service'   = 'UltraVNC server'
    'vncserver'      = 'RealVNC server'
    'TeamViewer'     = 'TeamViewer'
    'AnyDesk'        = 'AnyDesk'
}

function Test-RiskyServices {
    foreach ($n in $Script:RiskyServices.Keys) {
        $s = Get-Service -Name $n -ErrorAction SilentlyContinue
        if (-not $s) { continue }
        if ($s.Status -ne 'Running' -and $s.StartType -ne 'Automatic') { continue }
        Add-Issue -Category 'Services' -Title "$n is $($s.Status.ToString().ToLower())" `
            -Detail "$($Script:RiskyServices[$n])`nStatus: $($s.Status)   Startup type: $($s.StartType)" `
            -Warning 'Check the README - if this is a required service, KEEP it and secure it instead.' `
            -FixDesc "stop it and set it to Disabled" -Arg $n `
            -Fix { param($n) Stop-Service -Name $n -Force -ErrorAction SilentlyContinue; Set-Service -Name $n -StartupType Disabled }
    }
}

function Test-RemoteDesktop {
    $ts = 'HKLM\SYSTEM\CurrentControlSet\Control\Terminal Server'
    $tsPol = 'HKLM\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services'
    $deny = Get-RegValue $ts 'fDenyTSConnections'
    $polDeny = Get-RegValue $tsPol 'fDenyTSConnections'
    $on = ($deny -eq 0 -or $polDeny -eq 0)
    if ($on) {
        Add-Issue -Category 'Remote access' -Title 'Remote Desktop is ON' `
            -Detail ("Anyone with a password can log in over the network.`nfDenyTSConnections = $deny" + $(if ($null -ne $polDeny) { ", policy = $polDeny" } else { '' })) `
            -Warning 'Keep it on if the README says Remote Desktop is required.' `
            -FixDesc 'turn Remote Desktop off' `
            -Fix {
                if ($null -ne (Get-RegValue 'HKLM\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services' 'fDenyTSConnections')) {
                    Remove-RegValue 'HKLM\SOFTWARE\Policies\Microsoft\Windows NT\Terminal Services' 'fDenyTSConnections'
                }
                Set-RegValue 'HKLM\SYSTEM\CurrentControlSet\Control\Terminal Server' 'fDenyTSConnections' 1
            }
        $rdp = "$ts\WinStations\RDP-Tcp"
        if ((Get-RegValue $rdp 'UserAuthentication') -eq 0) {
            Add-Issue -Category 'Remote access' -Title 'RDP without Network Level Authentication' `
                -Detail 'Network Level Authentication (NLA) is off, so the login screen is shown to anyone.' `
                -FixDesc 'require Network Level Authentication' `
                -Fix { Set-RegValue 'HKLM\SYSTEM\CurrentControlSet\Control\Terminal Server\WinStations\RDP-Tcp' 'UserAuthentication' 1 }
        }
    }
    if ((Get-RegValue 'HKLM\SYSTEM\CurrentControlSet\Control\Remote Assistance' 'fAllowToGetHelp') -eq 1) {
        Add-Issue -Category 'Remote access' -Title 'Remote Assistance is allowed' `
            -Detail 'Someone can be invited to control this computer.' `
            -FixDesc "turn off 'Allow Remote Assistance connections'" `
            -Fix { Set-RegValue 'HKLM\SYSTEM\CurrentControlSet\Control\Remote Assistance' 'fAllowToGetHelp' 0 }
    }
}

function Test-Shares {
    $skip = @('NETLOGON', 'SYSVOL', 'print$')
    foreach ($s in @(Get-SmbShare -ErrorAction SilentlyContinue | Where-Object { -not $_.Special -and $skip -notcontains $_.Name })) {
        $access = @(Get-SmbShareAccess -Name $s.Name -ErrorAction SilentlyContinue)
        $lines = @($access | ForEach-Object { '  {0} {1} {2}' -f $_.AccountName, $_.AccessControlType, $_.AccessRight })
        $warn = 'Check the README - if this share is required, KEEP it and fix its permissions instead.'
        if ($access | Where-Object { $_.AccountName -match 'Everyone' -and $_.AccessRight -eq 'Full' }) { $warn += "`nEveryone has FULL control of this share." }
        Add-Issue -Category 'Shares' -Title "Shared folder: $($s.Name)" `
            -Detail ("Path: $($s.Path)`nDescription: $($s.Description)`nAccess:`n" + ($lines -join "`n")) `
            -Warning $warn -FixDesc 'stop sharing this folder (the folder itself is kept)' -Arg $s.Name `
            -Fix { param($n) Backup-Object "share-$n" (Get-SmbShare -Name $n | Select-Object Name, Path, Description); Remove-SmbShare -Name $n -Force }
    }
}

function Test-Features {
    $isServer = [bool](Get-Command Get-WindowsFeature -ErrorAction SilentlyContinue)
    if ($isServer) {
        $list = [ordered]@{ 'Telnet-Client' = 'Telnet client'; 'Telnet-Server' = 'Telnet server'; 'TFTP-Client' = 'TFTP client'
                            'FS-SMB1' = 'SMB 1.0'; 'PowerShell-V2' = 'PowerShell 2.0 (bypasses logging)'; 'Simple-TCPIP' = 'Simple TCP/IP services'
                            'Web-Server' = 'IIS web server'; 'Web-Ftp-Server' = 'IIS FTP server'; 'SNMP-Service' = 'SNMP'; 'Fax' = 'Fax server' }
        foreach ($f in @(Get-WindowsFeature -Name @($list.Keys) -ErrorAction SilentlyContinue | Where-Object Installed)) {
            Add-Issue -Category 'Features' -Title "$($f.Name) is installed" -Detail "$($list[$f.Name]) ($($f.DisplayName))." `
                -Warning 'Check the README - keep roles the server is supposed to provide.' `
                -FixDesc "uninstall the $($f.Name) feature" -Arg $f.Name -Fix { param($n) Uninstall-WindowsFeature -Name $n | Out-Null }
        }
    } else {
        $list = [ordered]@{ 'TelnetClient' = 'Telnet client'; 'TFTP' = 'TFTP client'; 'SMB1Protocol' = 'SMB 1.0'
                            'MicrosoftWindowsPowerShellV2Root' = 'PowerShell 2.0 (bypasses logging)'; 'SimpleTCP' = 'Simple TCP/IP services'
                            'IIS-WebServerRole' = 'IIS web server'; 'IIS-FTPServer' = 'IIS FTP server' }
        foreach ($n in $list.Keys) {
            $f = Get-WindowsOptionalFeature -Online -FeatureName $n -ErrorAction SilentlyContinue
            if (-not $f -or $f.State -ne 'Enabled') { continue }
            Add-Issue -Category 'Features' -Title "$n is turned on" -Detail "$($list[$n]) is enabled in Windows features." `
                -Warning 'Check the README - keep it if a required service needs it.' `
                -FixDesc "turn off the $n feature" -Arg $n -Fix { param($n) Disable-WindowsOptionalFeature -Online -FeatureName $n -NoRestart | Out-Null }
        }
    }
    foreach ($c in @(Get-WindowsCapability -Online -ErrorAction SilentlyContinue | Where-Object { $_.State -eq 'Installed' -and $_.Name -match '^(OpenSSH\.Server|SNMP\.Client|WMI-SNMP-Provider)' })) {
        Add-Issue -Category 'Features' -Title "$(($c.Name -split '~')[0]) is installed" -Detail "Optional feature $($c.Name)." `
            -Warning 'Check the README - keep it if a required service needs it.' `
            -FixDesc 'remove this optional feature' -Arg $c.Name -Fix { param($n) Remove-WindowsCapability -Online -Name $n | Out-Null }
    }
}

$Script:ServiceChecks = @('Test-RiskyServices', 'Test-RemoteDesktop', 'Test-Shares', 'Test-Features')

# =====================================================================
#  9) Backdoors & permissions
# =====================================================================
$Script:BadPorts = @(1234, 1337, 4444, 4445, 5555, 6666, 6667, 9001, 12345, 31337, 54321)

function Test-Listeners {
    $socks = @()
    $socks += @(Get-NetTCPConnection -State Listen -ErrorAction SilentlyContinue | Select-Object @{n = 'Proto'; e = { 'TCP' } }, LocalAddress, LocalPort, OwningProcess)
    $socks += @(Get-NetUDPEndpoint -ErrorAction SilentlyContinue | Select-Object @{n = 'Proto'; e = { 'UDP' } }, LocalAddress, LocalPort, OwningProcess)
    foreach ($grp in ($socks | Group-Object OwningProcess)) {
        $procId = [int]$grp.Name
        if ($procId -le 4) { continue }
        $proc = Get-Process -Id $procId -ErrorAction SilentlyContinue
        if (-not $proc) { continue }
        $cim = Get-CimInstance Win32_Process -Filter "ProcessId=$procId" -ErrorAction SilentlyContinue
        $exe = $proc.Path
        $ports = @($grp.Group | ForEach-Object { "$($_.Proto) $($_.LocalAddress):$($_.LocalPort)" } | Sort-Object -Unique)
        $why = @()
        $leaf = ($proc.ProcessName + '.exe').ToLower()
        if ($Script:LolBins -contains $leaf) { $why += "$leaf listening on the network is a classic backdoor / reverse shell." }
        if ($grp.Group | Where-Object { $Script:BadPorts -contains $_.LocalPort }) { $why += 'It uses a port commonly used by backdoors.' }
        if ($exe -and (Test-UserWritablePath $exe)) { $why += 'The program is in a folder normal users can write to.' }
        if ($exe -and -not (Get-SignerName $exe)) { $why += 'The program is not digitally signed.' }
        if ($why.Count -eq 0) { continue }
        $parent = $null
        if ($cim) { $parent = (Get-Process -Id $cim.ParentProcessId -ErrorAction SilentlyContinue).ProcessName }
        Add-Issue -Category 'Backdoors' -Title "$($proc.ProcessName) listening ($($ports.Count) port(s))" `
            -Detail ("Ports   : " + (($ports | Select-Object -First 4) -join ', ') + "`nPID     : $procId`nProgram : $exe`nCommand : $(if ($cim) { $cim.CommandLine })`nParent  : $parent`n`n" + ($why -join "`n")) `
            -Warning "Killing it only stops it until it's started again - also check tasks, services and Run keys." `
            -FixDesc "stop process $procId" -Arg $procId -Fix { param($p) Stop-Process -Id $p -Force }
    }
}

function Test-ScheduledTasks {
    foreach ($t in @(Get-ScheduledTask -ErrorAction SilentlyContinue)) {
        $isMs = $t.TaskPath -like '\Microsoft\*'
        foreach ($a in @($t.Actions)) {
            if (-not $a.PSObject.Properties['Execute'] -or -not $a.Execute) { continue }   # COM handler actions
            $cmd = "$($a.Execute) $($a.Arguments)".Trim()
            $exe = Get-ExePath $a.Execute
            if ($isMs) {
                # Built-in tasks: only flag real red flags (missing / unsigned files are common and harmless here)
                $why = @(Get-SuspicionReasons $exe $cmd -AllowLolBins | Where-Object { $_ -like '*normal users can write*' -or $_ -like '*downloads, hides*' })
                if ($why.Count -eq 0) { continue }
            } else {
                if ((Test-MicrosoftSigned $exe) -and -not (Get-SuspicionReasons $exe $cmd)) { continue }
                $why = @(Get-SuspicionReasons $exe $cmd)
                if ($why.Count -eq 0) { $why = @('Not a built-in Windows task. Probably fine if it belongs to an app the README allows (an updater, say).') }
            }
            $triggers = @($t.Triggers | ForEach-Object { ($_.CimClass.CimClassName -replace '^MSFT_Task', '' -replace 'Trigger$', '') }) -join ', '
            Add-Issue -Category 'Backdoors' -Title "Scheduled task $($t.TaskName)" `
                -Detail ("Task    : $($t.TaskPath)$($t.TaskName)`nState   : $($t.State)`nRuns as : $($t.Principal.UserId)`nWhen    : $triggers`nCommand : $cmd`n`n" + ($why -join "`n")) `
                -Warning 'Keep it if the README mentions this task.' `
                -FixDesc 'save a copy of the task, then delete it' -Arg @($t.TaskPath, $t.TaskName) `
                -Fix {
                    param($a)
                    $dir = Join-Path (Get-BackupSession) 'tasks'
                    New-Item -ItemType Directory -Path $dir -Force | Out-Null
                    Export-ScheduledTask -TaskPath $a[0] -TaskName $a[1] | Set-Content -LiteralPath (Join-Path $dir (($a[1] -replace '[\\/:*?"<>|]', '_') + '.xml')) -Encoding Unicode
                    Unregister-ScheduledTask -TaskPath $a[0] -TaskName $a[1] -Confirm:$false
                }
            break
        }
    }
}

function Get-RunKeys {
    $keys = @('HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Run', 'HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\RunOnce',
              'HKLM\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Run', 'HKLM\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\RunOnce',
              'HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\Explorer\Run')
    foreach ($sid in @(Get-ChildItem 'Registry::HKEY_USERS' -ErrorAction SilentlyContinue | Where-Object { $_.PSChildName -match '^S-1-5-21-[\d-]+$' } | ForEach-Object { $_.PSChildName })) {
        $keys += "HKU\$sid\Software\Microsoft\Windows\CurrentVersion\Run"
        $keys += "HKU\$sid\Software\Microsoft\Windows\CurrentVersion\RunOnce"
        $keys += "HKU\$sid\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer\Run"
    }
    return $keys
}

function Test-RunKeys {
    foreach ($key in (Get-RunKeys)) {
        $item = Get-Item -Path (ConvertTo-PSReg $key) -ErrorAction SilentlyContinue
        if (-not $item) { continue }
        foreach ($name in $item.GetValueNames()) {
            if (-not $name) { continue }
            $cmd = [string]$item.GetValue($name)
            $exe = Get-ExePath $cmd
            $why = @(Get-SuspicionReasons $exe $cmd)
            if ($why.Count -eq 0 -and (Test-MicrosoftSigned $exe)) { continue }
            if ($why.Count -eq 0) { $why = @("Signed by $(Get-SignerName $exe). Probably fine if the README allows this app.") }
            Add-Issue -Category 'Backdoors' -Title "Startup entry: $name" `
                -Detail ("Key     : $key`nName    : $name`nCommand : $cmd`n`n" + ($why -join "`n")) `
                -Warning 'Runs every time someone logs in. Keep it if the README allows this program.' `
                -FixDesc 'delete this startup entry (the key is backed up first)' -Arg @($key, $name) `
                -Fix { param($a) Remove-RegValue $a[0] $a[1] }
        }
    }
}

function Test-StartupFolders {
    $dirs = @((Join-Path $env:ProgramData 'Microsoft\Windows\Start Menu\Programs\StartUp'))
    $dirs += @(Get-ChildItem (Join-Path $env:SystemDrive 'Users') -Directory -Force -ErrorAction SilentlyContinue |
               ForEach-Object { Join-Path $_.FullName 'AppData\Roaming\Microsoft\Windows\Start Menu\Programs\Startup' })
    $shell = New-Object -ComObject WScript.Shell
    foreach ($d in $dirs) {
        foreach ($f in @(Get-ChildItem -LiteralPath $d -File -Force -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne 'desktop.ini' })) {
            $target = ''
            if ($f.Extension -eq '.lnk') { $lnk = $shell.CreateShortcut($f.FullName); $target = "$($lnk.TargetPath) $($lnk.Arguments)".Trim() }
            Add-Issue -Category 'Backdoors' -Title "Startup folder: $($f.Name)" `
                -Detail ("File    : $($f.FullName)" + $(if ($target) { "`nRuns    : $target" } else { '' }) + "`n`nRuns every time someone logs in.") `
                -Warning 'Keep it if the README allows this program.' `
                -FixDesc 'move it to the backup folder' -Arg $f.FullName -Fix { param($p) Move-ToBackup $p }
        }
    }
}

function Test-SuspiciousServices {
    foreach ($s in @(Get-CimInstance Win32_Service -ErrorAction SilentlyContinue)) {
        if (-not $s.PathName) { continue }
        $exe = Get-ExePath $s.PathName
        $why = @(Get-SuspicionReasons $exe $s.PathName)
        if ($why.Count -eq 0) { continue }
        Add-Issue -Category 'Backdoors' -Title "Service $($s.Name)" `
            -Detail ("Name    : $($s.DisplayName)`nCommand : $($s.PathName)`nState   : $($s.State), start: $($s.StartMode), runs as $($s.StartName)`n`n" + ($why -join "`n")) `
            -Warning 'Keep it if the README mentions this service or its program.' `
            -FixDesc 'stop it and delete the service (its registry key is backed up first)' -Arg $s.Name `
            -Fix {
                param($n)
                Backup-RegKey "HKLM\SYSTEM\CurrentControlSet\Services\$n"
                Stop-Service -Name $n -Force -ErrorAction SilentlyContinue
                & sc.exe delete $n | Out-Null
                if ($LASTEXITCODE -ne 0) { throw "sc delete exit code $LASTEXITCODE" }
            }
    }
}

function Test-Ifeo {
    foreach ($base in 'HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Image File Execution Options',
                      'HKLM\SOFTWARE\WOW6432Node\Microsoft\Windows NT\CurrentVersion\Image File Execution Options') {
        foreach ($k in @(Get-ChildItem -Path (ConvertTo-PSReg $base) -ErrorAction SilentlyContinue)) {
            $dbg = $k.GetValue('Debugger')
            if (-not $dbg) { continue }
            Add-Issue -Category 'Backdoors' -Title "$($k.PSChildName) is hijacked" `
                -Detail "Starting $($k.PSChildName) really runs:`n  $dbg`n(Image File Execution Options 'Debugger' - the classic sticky keys / utilman backdoor.)" `
                -FixDesc 'delete the Debugger value' -Arg "$base\$($k.PSChildName)" -Fix { param($key) Remove-RegValue $key 'Debugger' }
        }
    }
    $spe = 'HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SilentProcessExit'
    foreach ($k in @(Get-ChildItem -Path (ConvertTo-PSReg $spe) -ErrorAction SilentlyContinue)) {
        $mon = $k.GetValue('MonitorProcess')
        if (-not $mon) { continue }
        Add-Issue -Category 'Backdoors' -Title "Program runs when $($k.PSChildName) closes" `
            -Detail "When $($k.PSChildName) exits, Windows runs:`n  $mon" `
            -FixDesc 'delete the MonitorProcess value' -Arg "$spe\$($k.PSChildName)" -Fix { param($key) Remove-RegValue $key 'MonitorProcess' }
    }
}

function Test-AccessibilityBinaries {
    $sys = Join-Path $env:windir 'System32'
    $shells = @{}
    foreach ($s in 'cmd.exe', 'powershell.exe', 'explorer.exe', 'taskmgr.exe') {
        $p = Join-Path $sys $s
        if ($s -eq 'powershell.exe') { $p = Join-Path $sys 'WindowsPowerShell\v1.0\powershell.exe' }
        if ($s -eq 'explorer.exe') { $p = Join-Path $env:windir 'explorer.exe' }
        if (Test-Path $p) { $shells[(Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash] = $s }
    }
    foreach ($b in 'sethc.exe', 'utilman.exe', 'osk.exe', 'Magnify.exe', 'Narrator.exe', 'DisplaySwitch.exe', 'AtBroker.exe') {
        $p = Join-Path $sys $b
        if (-not (Test-Path $p)) { continue }
        $why = @()
        $hash = (Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash
        if ($shells.ContainsKey($hash)) { $why += "It's really a copy of $($shells[$hash])!" }
        if (-not (Get-SignerName $p)) { $why += "It isn't signed by Microsoft." }
        if ($why.Count -eq 0) { continue }
        Add-Issue -Category 'Backdoors' -Title "$b has been replaced" `
            -Detail ("$p`n" + ($why -join "`n") + "`nThis gives anyone at the login screen a SYSTEM command prompt.") `
            -FixDesc "restore the real $b with System File Checker (sfc /scanfile)" -Arg $p `
            -Fix { param($p) & sfc.exe "/scanfile=$p" | Out-Null }
    }
}

function Test-Winlogon {
    $key = 'HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon'
    if ((Get-RegValue 'HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion' 'InstallationType') -eq 'Server Core') { return }
    $userinit = [string](Get-RegValue $key 'Userinit')
    $shell = [string](Get-RegValue $key 'Shell')
    $okInit = $userinit.TrimEnd(',').Trim() -ieq (Join-Path $env:windir 'system32\userinit.exe')
    if (-not $okInit) {
        Add-Issue -Category 'Backdoors' -Title 'Winlogon Userinit changed' `
            -Detail "Userinit = $userinit`nShould be: $env:windir\system32\userinit.exe,`nExtra programs here run at every login." `
            -FixDesc 'set Userinit back to the default' `
            -Fix { Set-RegValue 'HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon' 'Userinit' "$env:windir\system32\userinit.exe," 'String' }
    }
    if ($shell -and $shell -ine 'explorer.exe') {
        Add-Issue -Category 'Backdoors' -Title 'Winlogon Shell changed' `
            -Detail "Shell = $shell`nShould be: explorer.exe" `
            -FixDesc 'set Shell back to explorer.exe' `
            -Fix { Set-RegValue 'HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Winlogon' 'Shell' 'explorer.exe' 'String' }
    }
}

function Test-AppInit {
    foreach ($key in 'HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Windows', 'HKLM\SOFTWARE\WOW6432Node\Microsoft\Windows NT\CurrentVersion\Windows') {
        $dlls = Get-RegValue $key 'AppInit_DLLs'
        if (-not $dlls) { continue }
        Add-Issue -Category 'Backdoors' -Title 'AppInit_DLLs is set' `
            -Detail "These DLLs are loaded into almost every program (a rootkit trick):`n  $dlls`nLoadAppInit_DLLs = $(Get-RegValue $key 'LoadAppInit_DLLs')" `
            -FixDesc 'clear AppInit_DLLs and turn LoadAppInit_DLLs off' -Arg $key `
            -Fix { param($k) Set-RegValue $k 'AppInit_DLLs' '' 'String'; Set-RegValue $k 'LoadAppInit_DLLs' 0 }
    }
}

function Test-CommandAutoRun {
    $keys = @('HKLM\SOFTWARE\Microsoft\Command Processor', 'HKLM\SOFTWARE\WOW6432Node\Microsoft\Command Processor')
    foreach ($sid in @(Get-ChildItem 'Registry::HKEY_USERS' -ErrorAction SilentlyContinue | Where-Object { $_.PSChildName -match '^S-1-5-21-[\d-]+$' } | ForEach-Object { $_.PSChildName })) {
        $keys += "HKU\$sid\Software\Microsoft\Command Processor"
    }
    foreach ($k in $keys) {
        $v = Get-RegValue $k 'AutoRun'
        if (-not $v) { continue }
        Add-Issue -Category 'Backdoors' -Title 'Command Prompt AutoRun is set' `
            -Detail "Every time cmd.exe starts it runs:`n  $v`n($k)" `
            -FixDesc 'delete the AutoRun value' -Arg $k -Fix { param($k) Remove-RegValue $k 'AutoRun' }
    }
}

function Test-WmiPersistence {
    $consumers = @()
    foreach ($cls in 'CommandLineEventConsumer', 'ActiveScriptEventConsumer') {
        $consumers += @(Get-CimInstance -Namespace root/subscription -ClassName $cls -ErrorAction SilentlyContinue)
    }
    foreach ($c in $consumers) {
        $what = $c.CommandLineTemplate
        if (-not $what) { $what = $c.ScriptText }
        $cls = $c.CimClass.CimClassName
        Add-Issue -Category 'Backdoors' -Title "WMI event consumer $($c.Name)" `
            -Detail "A hidden WMI subscription runs this when an event happens:`n  $what" `
            -FixDesc 'delete the WMI consumer, its filter and binding (saved to the backup folder first)' -Arg @($cls, $c.Name) `
            -Fix {
                param($a)
                $ns = 'root/subscription'
                $con = Get-CimInstance -Namespace $ns -ClassName $a[0] | Where-Object Name -eq $a[1]
                Backup-Object "wmi-$($a[1])" ($con | Select-Object * -ExcludeProperty Cim*)
                foreach ($b in @(Get-CimInstance -Namespace $ns -ClassName __FilterToConsumerBinding | Where-Object { $_.Consumer.Name -eq $a[1] })) {
                    $fname = $b.Filter.Name
                    Remove-CimInstance -InputObject $b
                    Get-CimInstance -Namespace $ns -ClassName __EventFilter | Where-Object Name -eq $fname | Remove-CimInstance
                }
                $con | Remove-CimInstance
            }
    }
}

function Test-PSProfiles {
    $files = @((Join-Path $env:windir 'System32\WindowsPowerShell\v1.0\profile.ps1'),
               (Join-Path $env:windir 'System32\WindowsPowerShell\v1.0\Microsoft.PowerShell_profile.ps1'),
               (Join-Path $env:windir 'SysWOW64\WindowsPowerShell\v1.0\profile.ps1'),
               (Join-Path $env:windir 'SysWOW64\WindowsPowerShell\v1.0\Microsoft.PowerShell_profile.ps1'))
    foreach ($u in @(Get-ChildItem (Join-Path $env:SystemDrive 'Users') -Directory -Force -ErrorAction SilentlyContinue)) {
        foreach ($sub in 'Documents\WindowsPowerShell', 'Documents\PowerShell') {
            $files += @(Get-ChildItem -LiteralPath (Join-Path $u.FullName $sub) -Filter '*profile.ps1' -File -Force -ErrorAction SilentlyContinue | ForEach-Object { $_.FullName })
        }
    }
    foreach ($f in ($files | Sort-Object -Unique)) {
        if (-not (Test-Path -LiteralPath $f)) { continue }
        $content = @(Get-Content -LiteralPath $f -ErrorAction SilentlyContinue | Where-Object { $_.Trim() -and $_.Trim() -notlike '#*' })
        if ($content.Count -eq 0) { continue }
        Add-Issue -Category 'Backdoors' -Title "PowerShell profile: $(Split-Path $f -Leaf)" `
            -Detail ("File: $f`nRuns every time PowerShell starts:`n" + (($content | Select-Object -First 10 | ForEach-Object { "  $_" }) -join "`n")) `
            -Warning 'Profiles can redefine normal commands. Keep it only if you know what it is.' `
            -FixDesc 'move the profile to the backup folder' -Arg $f -Fix { param($p) Move-ToBackup $p }
    }
}

function Test-Hosts {
    $path = Join-Path $env:windir 'System32\drivers\etc\hosts'
    if (-not (Test-Path $path)) { return }
    $n = 0
    foreach ($line in @(Get-Content -LiteralPath $path)) {
        $n++
        $t = $line.Trim()
        if (-not $t -or $t.StartsWith('#')) { continue }
        if ($t -match '^(127\.0\.0\.1|::1)\s+localhost\s*$') { continue }
        $warn = "Keep it if the README needs it (e.g. a local server name)."
        if ($t -match '(?i)microsoft|windowsupdate|update') { $warn = "This BLOCKS or redirects Windows Update / Microsoft sites!`n" + $warn }
        Add-Issue -Category 'Backdoors' -Title 'Extra entry in the hosts file' `
            -Detail "Line ${n}: $t`n`nThis sends those names to that IP address (can block updates or fake websites)." `
            -Warning $warn -FixDesc 'comment out this line' -Arg @($path, $n) -Fix { param($a) Disable-FileLine $a[0] $a[1] }
    }
}

# Write rights that "Everyone", "Users", "Authenticated Users" or "Guests" should never have on system folders
$Script:WriteMask = 0x500D0116
function Test-SystemFolderPerms {
    $badSids = @{ 'S-1-1-0' = 'Everyone'; 'S-1-5-32-545' = 'Users'; 'S-1-5-11' = 'Authenticated Users'; 'S-1-5-32-546' = 'Guests' }
    $dirs = @($env:windir, (Join-Path $env:windir 'System32'), $env:ProgramFiles, ${env:ProgramFiles(x86)}) | Where-Object { $_ -and (Test-Path $_) }
    foreach ($d in $dirs) {
        $acl = Get-Acl -LiteralPath $d
        $bad = @($acl.GetAccessRules($true, $false, [Security.Principal.SecurityIdentifier]) | Where-Object {
            $badSids.ContainsKey($_.IdentityReference.Value) -and $_.AccessControlType -eq 'Allow' -and (([long]$_.FileSystemRights -band $Script:WriteMask) -ne 0) })
        if ($bad.Count -eq 0) { continue }
        Add-Issue -Category 'Permissions' -Title "Others can write in $d" `
            -Detail (($bad | ForEach-Object { "  $($badSids[$_.IdentityReference.Value]): $($_.FileSystemRights)" }) -join "`n") `
            -Warning "Windows may refuse this change (TrustedInstaller owns these folders). If it fails, fix it by hand with icacls." `
            -FixDesc 'remove those write permissions' -Arg $d `
            -Fix {
                param($d)
                $acl = Get-Acl -LiteralPath $d
                $ids = @('S-1-1-0', 'S-1-5-32-545', 'S-1-5-11', 'S-1-5-32-546')
                foreach ($r in @($acl.GetAccessRules($true, $false, [Security.Principal.SecurityIdentifier]))) {
                    if ($ids -contains $r.IdentityReference.Value -and $r.AccessControlType -eq 'Allow' -and (([long]$r.FileSystemRights -band $Script:WriteMask) -ne 0)) {
                        [void]$acl.RemoveAccessRuleSpecific($r)
                    }
                }
                Set-Acl -LiteralPath $d -AclObject $acl
            }
    }
}

$Script:BackdoorChecks = @('Test-Listeners', 'Test-ScheduledTasks', 'Test-RunKeys', 'Test-StartupFolders', 'Test-SuspiciousServices',
                           'Test-Ifeo', 'Test-AccessibilityBinaries', 'Test-Winlogon', 'Test-AppInit', 'Test-CommandAutoRun',
                           'Test-WmiPersistence', 'Test-PSProfiles', 'Test-Hosts', 'Test-SystemFolderPerms')

# =====================================================================
#  Menu
# =====================================================================
function Invoke-UpdateAudit   { Invoke-Audit 'Windows Update' $Script:UpdateChecks }
function Invoke-PolicyAudit   { Invoke-Audit 'Password, lockout, audit & security options' $Script:PolicyChecks }
function Invoke-SystemAudit   { Invoke-Audit 'Firewall, Defender & system settings' $Script:SystemChecks }
function Invoke-ServiceAudit  { Invoke-Audit 'Services, remote access & shares' $Script:ServiceChecks }
function Invoke-BackdoorAudit { Invoke-Audit 'Backdoors & permissions' $Script:BackdoorChecks }
function Invoke-AllAudits {
    Invoke-Audit 'All checks' ($Script:PolicyChecks + $Script:ServiceChecks + $Script:BackdoorChecks + $Script:SystemChecks + $Script:UpdateChecks)
}

function Show-Log {
    Clear-Host
    if (Test-Path $Script:LogFile) { Get-Content -LiteralPath $Script:LogFile -Tail 40 } else { Write-Info "No log yet ($($Script:LogFile))." }
    Write-Host ''
    Wait-Key
}

# To add a feature: write a function, then add a label + function name here.
$Script:Menu = @(
    @('Swipe users (keep / remove)', 'Invoke-SwipeUsers'),
    @('Swipe admins + check privileged groups and user rights', 'Invoke-SwipeAdmins'),
    @('Swipe installed apps (FTP, games, torrents, remote control, hacking tools)', 'Invoke-SwipeApps'),
    @('Swipe prohibited files (music, video, password lists, personal data)', 'Invoke-SwipeFiles'),
    @('Check Windows Update (paused, deferred, locked version, WSUS, services)', 'Invoke-UpdateAudit'),
    @('Password, lockout, audit policy & security options', 'Invoke-PolicyAudit'),
    @('Firewall, Defender & system settings', 'Invoke-SystemAudit'),
    @('Services, remote access, shares & Windows features', 'Invoke-ServiceAudit'),
    @('Backdoors & permissions (tasks, Run keys, services, sticky keys, listeners)', 'Invoke-BackdoorAudit'),
    @('Run all checks (5-9)', 'Invoke-AllAudits'),
    @('View log', 'Show-Log')
)

function Show-Menu {
    while ($true) {
        Clear-Host
        Write-Host '  CyberPatriot Hardening Helper' -NoNewline
        $kind = 'Windows'
        if ($Script:IsDC) { $kind = 'Windows Server - domain controller' }
        Write-Host "  ($kind)" -ForegroundColor DarkGray
        if ($Script:Dry) { Write-Host '  DRY RUN MODE - no changes will be made' -ForegroundColor Yellow }
        Write-Host '  Do the forensics questions first. Read the README twice.' -ForegroundColor DarkGray
        Write-Host ''
        for ($i = 0; $i -lt $Script:Menu.Count; $i++) { Write-Host ('  {0,2}) {1}' -f ($i + 1), $Script:Menu[$i][0]) }
        Write-Host '   q) Quit'
        Write-Host ''
        $choice = Read-Host '  Choose an option'
        if ($choice -match '^[qQ]$') { Clear-Host; return }
        $n = 0
        if ([int]::TryParse($choice, [ref]$n) -and $n -ge 1 -and $n -le $Script:Menu.Count) {
            try { & $Script:Menu[$n - 1][1] }
            catch { Write-Err $_.Exception.Message; Wait-Key }
        }
    }
}

function Start-CpHarden {
    if ($Help) {
        $text = Get-Content -LiteralPath $PSCommandPath
        $end = [Array]::IndexOf($text, '#>')
        $text[1..($end - 1)] | ForEach-Object { Write-Host $_ }
        return
    }
    if ($Host.Name -match 'ISE') { Write-Err 'Run this in a normal PowerShell window, not PowerShell ISE (the swipe keys need a console).'; return }
    if ([Environment]::Is64BitOperatingSystem -and -not [Environment]::Is64BitProcess) {
        Write-Err 'Run this in 64-bit PowerShell (C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe).'; return
    }
    if (-not (Test-Admin)) {
        if ($Script:Dry) {
            Write-Warn 'Not running as Administrator: many checks cannot read what they need.'
            Write-Warn 'For a full practice run, open PowerShell with "Run as Administrator".'
            Start-Sleep -Seconds 2
        } else {
            Write-Err 'Run this from a PowerShell window opened with "Run as Administrator".'
            Write-Err 'Or try it safely with:  .\cp-harden.ps1 -DryRun'
            return
        }
    }
    New-Item -ItemType Directory -Path $Script:WorkDir -Force | Out-Null
    try { $Script:IsDC = ((Get-CimInstance Win32_ComputerSystem).DomainRole -ge 4) } catch { }
    if ($Script:IsDC) {
        try { Import-Module ActiveDirectory -ErrorAction Stop } catch {
            Write-Warn 'This is a domain controller but the ActiveDirectory module is missing - account features will fail.'
            Start-Sleep -Seconds 2
        }
    }
    Write-Log 'Script started'
    Show-Menu
}

Start-CpHarden
