# Windows Setup - 34 packages
# Run as Administrator under your normal Windows account.
[CmdletBinding()]
param([switch]$SkipStore, [switch]$Preview)
$ErrorActionPreference = 'Stop'
$packages = @(
    'Visual C++ x64|Microsoft.VCRedist.2015+.x64|winget'
    'Visual C++ x86|Microsoft.VCRedist.2015+.x86|winget'
    'DirectX Runtime|Microsoft.DirectX|winget'
    '.NET Desktop Runtime 10 LTS|Microsoft.DotNet.DesktopRuntime.10|winget'
    'PowerShell 7|Microsoft.PowerShell|winget'
    'Windows Terminal|Microsoft.WindowsTerminal|winget'
    'Brave|Brave.Brave|winget'
    'Google Chrome|Google.Chrome|winget'
    'Discord|Discord.Discord|winget'
    'Telegram Desktop|Telegram.TelegramDesktop|winget'
    'WhatsApp|9NKSQGP7F2NH|msstore'
    'WhatsApp Beta|9NBDXK71NK08|msstore'
    'Antigravity|Google.Antigravity|winget'
    'ChatGPT|9NT1R1C2HH7J|msstore'
    'Git|Git.Git|winget'
    'GitHub CLI|GitHub.cli|winget'
    'Node.js LTS|OpenJS.NodeJS.LTS|winget'
    'Notepad++|Notepad++.Notepad++|winget'
    'Termius|Termius.Termius|winget'
    'WinSCP|WinSCP.WinSCP|winget'
    'Obsidian|Obsidian.Obsidian|winget'
    'Foxit PDF Reader|Foxit.FoxitReader|winget'
    'Bitwarden|Bitwarden.Bitwarden|winget'
    'Microsoft PowerToys|Microsoft.PowerToys|winget'
    'Everything|voidtools.Everything|winget'
    'QuickLook|QL-Win.QuickLook|winget'
    'qView|jurplel.qView|winget'
    'WinRAR|RARLab.WinRAR|winget'
    'BetterTrumpet|xmn.BetterTrumpet|winget'
    'Mister Download Manager|AhmedNefzaoui.MisterDownloadManager|winget'
    'RustDesk|RustDesk.RustDesk|winget'
    'K-Lite Codec Pack Full|CodecGuide.K-LiteCodecPack.Full|winget'
    'Steam|Valve.Steam|winget'
    'Epic Games Launcher|EpicGames.EpicGamesLauncher|winget'
)
if ($Preview) { $packages | ForEach-Object { $_ -replace '\|', ' | ' }; return }
$principal = New-Object Security.Principal.WindowsPrincipal([Security.Principal.WindowsIdentity]::GetCurrent())
if (-not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw 'Open PowerShell as Administrator and try again.'
}
if (-not (Get-Command winget.exe -ErrorAction SilentlyContinue)) {
    throw 'WinGet missing. Install or update App Installer: https://aka.ms/getwinget'
}
$logDir = Join-Path $env:LOCALAPPDATA 'Windows-Setup-Logs'
New-Item -ItemType Directory -Path $logDir -Force | Out-Null
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$log = Join-Path $logDir "Setup-$stamp.txt"
$csv = Join-Path $logDir "Setup-$stamp.csv"
$results = @()
$index = 0
Start-Transcript -Path $log | Out-Null
try {
    Write-Host "`n[Preparation] Updating WinGet and package sources..." -ForegroundColor Cyan
    try {
        & winget.exe source update
        if ($LASTEXITCODE -ne 0) { Write-Warning 'Initial source update failed; continuing.' }
        & winget.exe upgrade --id Microsoft.AppInstaller --exact --source winget --silent --accept-package-agreements --accept-source-agreements --disable-interactivity
        if ($LASTEXITCODE -ne 0 -and ('{0:X8}' -f ([int]$LASTEXITCODE)) -ne '8A15002B') {
            Write-Warning 'WinGet self-update unavailable or unsuccessful; continuing with existing version.'
        }
    } catch { Write-Warning "WinGet update: $($_.Exception.Message)" }
    try {
        & winget.exe source update
        if ($LASTEXITCODE -ne 0) { Write-Warning 'Source update failed; continuing with available sources.' }
        & winget.exe --version
    } catch { Write-Warning "Source update: $($_.Exception.Message)" }
    foreach ($entry in $packages) {
        $index++
        $name, $id, $source = $entry.Split('|')
        Write-Host "`n[$index/$($packages.Count)] $name" -ForegroundColor Cyan
        $status = 'Failed'; $code = ''; $detail = ''
        if ($SkipStore -and $source -eq 'msstore') {
            $status = 'Skipped'; $detail = 'SkipStore requested'
        } else {
            try {
                # WinGet install detects existing packages and attempts an upgrade when available.
                # Do not use --no-upgrade, --force, or security bypass flags.
                $arguments = @('install','--id',$id,'--exact','--source',$source,'--silent','--accept-package-agreements','--accept-source-agreements','--disable-interactivity')
                & winget.exe @arguments
                $code = $LASTEXITCODE
                $hex = '{0:X8}' -f ([int]$code)
                if ($code -eq 0) { $status = 'Success'; $detail = 'WinGet completed install or upgrade' }
                elseif ($hex -eq '8A15002B') { $status = 'Skipped'; $detail = 'No applicable upgrade' }
                elseif ($code -in @(3010,1641)) { $status = 'Success'; $detail = 'Restart required or initiated by installer' }
                elseif ($id -eq 'Google.Chrome' -and $hex -eq '8A150011') {
                    $msi = Join-Path $env:TEMP ("GoogleChrome-" + [guid]::NewGuid() + ".msi")
                    try {
                        Write-Host 'Chrome hash mismatch. Trying signed official Google MSI.' -ForegroundColor Yellow
                        Invoke-WebRequest -UseBasicParsing -Uri 'https://dl.google.com/dl/chrome/install/googlechromestandaloneenterprise64.msi' -OutFile $msi
                        $sig = Get-AuthenticodeSignature $msi
                        if ($sig.Status -ne 'Valid' -or $sig.SignerCertificate.Subject -notmatch 'CN=Google LLC(,|$)') {
                            throw 'Chrome digital signature verification failed.'
                        }
                        $p = Start-Process msiexec.exe -ArgumentList "/i `"$msi`" /qn /norestart" -Wait -PassThru
                        $code = $p.ExitCode
                        if ($code -in @(0,3010)) { $status = 'Success'; $detail = 'Official signed Google MSI installed; exit ' + $code }
                        else { $detail = 'Google MSI failed; exit ' + $code }
                    } finally { Remove-Item $msi -Force -ErrorAction SilentlyContinue }
                }
                else { $detail = "WinGet exit code 0x$hex" }
            } catch { $detail = $_.Exception.Message }
        }
        $results += [pscustomobject]@{Name=$name; Id=$id; Source=$source; Status=$status; ExitCode=$code; Detail=$detail}
        $results | Export-Csv -Path $csv -NoTypeInformation -Encoding UTF8
        Write-Host "$status - $detail" -ForegroundColor $(if ($status -eq 'Failed') {'Red'} else {'Green'})
    }
    Write-Host "`nInstallation summary" -ForegroundColor Cyan
    $results | Format-Table Name,Status,Detail -AutoSize
    Write-Host "Log: $log`nCSV: $csv"
} finally { Stop-Transcript | Out-Null }
if (@($results | Where-Object Status -eq 'Failed').Count -gt 0) { Write-Warning 'Some packages failed. Review the logs and retry.' }
