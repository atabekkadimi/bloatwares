# Windows Setup

Automated Windows application installation and updates with PowerShell and WinGet.

## Quick start

Open PowerShell **as Administrator** under your normal Windows account and run:

```powershell
irm "https://raw.githubusercontent.com/atabekkadimi/bloatwares/main/Windows-Setup.ps1?t=$([DateTimeOffset]::UtcNow.ToUnixTimeSeconds())" | iex
```

Only execute remote scripts you trust. Review [Windows-Setup.ps1](Windows-Setup.ps1) before running it. The timestamp reduces the chance of receiving a cached version.

## Requirements

- Windows with WinGet (Microsoft App Installer)
- Administrator privileges
- Internet connection and Microsoft Store access for Store applications

## Features

- Updates WinGet and package sources before installation (best effort).
- Installs missing applications and attempts to upgrade existing ones.
- Skips applications with no applicable update.
- Uses silent installation where supported.
- Continues after individual package failures.
- Uses the official signed Google Chrome MSI if WinGet reports a hash mismatch.
- Installs or updates RustDesk from official GitHub releases, verifying the published SHA-256 digest.
- Saves TXT and CSV reports in `%LOCALAPPDATA%\Windows-Setup-Logs`.

## Application list (34)

| # | Application |
|---:|---|
| 1 | Microsoft Visual C++ Redistributable x64 |
| 2 | Microsoft Visual C++ Redistributable x86 |
| 3 | DirectX Runtime |
| 4 | .NET Desktop Runtime 10 LTS |
| 5 | PowerShell 7 |
| 6 | Windows Terminal |
| 7 | Brave |
| 8 | Google Chrome |
| 9 | Discord |
| 10 | Telegram Desktop |
| 11 | WhatsApp |
| 12 | WhatsApp Beta |
| 13 | Google Antigravity |
| 14 | ChatGPT |
| 15 | Git |
| 16 | GitHub CLI |
| 17 | Node.js LTS |
| 18 | Notepad++ |
| 19 | Termius |
| 20 | WinSCP |
| 21 | Obsidian |
| 22 | Foxit PDF Reader |
| 23 | Bitwarden |
| 24 | Microsoft PowerToys |
| 25 | Everything |
| 26 | QuickLook |
| 27 | qView |
| 28 | WinRAR |
| 29 | BetterTrumpet |
| 30 | Mister Download Manager |
| 31 | RustDesk |
| 32 | K-Lite Codec Pack Full |
| 33 | Steam |
| 34 | Epic Games Launcher |

## Optional parameters

To preview the list without installing anything, or to skip Microsoft Store packages, download the script first:

```powershell
$setup = Join-Path $env:TEMP 'Windows-Setup.ps1'
Invoke-WebRequest -UseBasicParsing -Uri 'https://raw.githubusercontent.com/atabekkadimi/bloatwares/main/Windows-Setup.ps1' -OutFile $setup
```

After reviewing the downloaded file, run one of the following:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$setup" -Preview
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$setup" -SkipStore
```

## Troubleshooting

- Run PowerShell as Administrator.
- If WinGet is missing, install or update [App Installer](https://aka.ms/getwinget).
- Check the TXT and CSV logs for failures and rerun the script after resolving them.
- Do not disable installer hash or signature checks.
- Some installers may require a restart, user interaction, or a valid Store connection.

## Test status

On December 10, 2026, the corrected script (commit `c5c78f2`) completed all 34 entries on an existing Windows installation: 33 skipped as having no applicable upgrade, 1 successful RustDesk installation (1.5.5), and 0 failures. A complete unattended test on a fresh Windows installation is still pending.

This is an independent automation script; the listed applications belong to their respective publishers.
