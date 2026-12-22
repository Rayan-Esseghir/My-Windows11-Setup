<#
.SYNOPSIS
    Copies your live configs into this repo, ready to commit.
    The weather API key in YASB's config.yaml is replaced with a placeholder.

.EXAMPLE
    powershell -ExecutionPolicy Bypass -File .\backup.ps1
    powershell -ExecutionPolicy Bypass -File .\backup.ps1 -DryRun
    powershell -ExecutionPolicy Bypass -File .\backup.ps1 -Style Classic
    powershell -ExecutionPolicy Bypass -File .\backup.ps1 -Shell PS7
    powershell -ExecutionPolicy Bypass -File .\backup.ps1 -IncludeStartWm
    powershell -ExecutionPolicy Bypass -File .\backup.ps1 -NormalizeUser
#>
param(
    [ValidateSet("Minimal", "Classic")]
    [string]$Style = "Minimal",
    [ValidateSet("PS5", "PS7")]
    [string]$Shell = "PS5",
    [switch]$IncludeStartWm,
    [switch]$NormalizeUser,
    [switch]$DryRun
)

$ErrorActionPreference = "Continue"
$Repo       = $PSScriptRoot
$TargetUser = "PC"                                  # placeholder username expected by install.ps1
$UserHome   = $env:USERPROFILE.TrimEnd('\')
$Docs       = [Environment]::GetFolderPath('MyDocuments')
if (-not $Docs) { $Docs = Join-Path $UserHome "Documents" }
$Utf8NoBom  = New-Object System.Text.UTF8Encoding $false
$Utf8Bom    = New-Object System.Text.UTF8Encoding $true

function Get-WindowsTerminalSettings {
    $candidates = @(
        "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json",
        "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminalPreview_8wekyb3d8bbwe\LocalState\settings.json",
        "$env:LOCALAPPDATA\Microsoft\Windows Terminal\settings.json"
    )
    foreach ($p in $candidates) {
        if (Test-Path -LiteralPath $p) { return $p }
    }
    return $candidates[0]
}

function Test-HasUtf8Bom([string]$Path) {
    $bytes = [IO.File]::ReadAllBytes($Path)
    return ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF)
}

function Convert-ToPlaceholderUser([string]$Text) {
    if ($UserHome -ieq "C:\Users\$TargetUser") { return $Text }
    $opts    = [Text.RegularExpressions.RegexOptions]::IgnoreCase
    $safeUsr = $TargetUser.Replace('$', '$$')
    $fwdPat  = [regex]::Escape(($UserHome -replace '\\', '/'))  + '(?=$|[^A-Za-z0-9_.-])'
    $dblPat  = [regex]::Escape(($UserHome -replace '\\', '\\')) + '(?=$|[^A-Za-z0-9_.-])'
    $sglPat  = [regex]::Escape($UserHome)                       + '(?=$|[^A-Za-z0-9_.-])'

    $Text = [regex]::Replace($Text, $fwdPat, "C:/Users/$safeUsr",      $opts)
    $Text = [regex]::Replace($Text, $dblPat, "C:\\Users\\$safeUsr",    $opts)
    $Text = [regex]::Replace($Text, $sglPat, "C:\Users\$safeUsr",      $opts)
    return $Text
}

function Save-TextIfChanged {
    param([string]$Dest, [string]$RelPath, [string]$Text, [switch]$Bom)

    $exists    = Test-Path -LiteralPath $Dest
    $unchanged = $false
    if ($exists) {
        $sameText  = ([IO.File]::ReadAllText($Dest) -ceq $Text)
        $sameBom   = if ($Bom) { Test-HasUtf8Bom $Dest } else { -not (Test-HasUtf8Bom $Dest) }
        $unchanged = $sameText -and $sameBom
    }

    if ($DryRun) {
        if ($unchanged) { Write-Host "  [dry run] unchanged  $RelPath" -ForegroundColor DarkGray }
        else { Write-Host "  [dry run] backup ->  $RelPath" -ForegroundColor DarkYellow }
        return
    }
    if ($unchanged) {
        Write-Host "  unchanged  $RelPath" -ForegroundColor DarkGray
        return
    }

    $dir = Split-Path $Dest -Parent
    if ($dir -and -not (Test-Path -LiteralPath $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }
    $enc = if ($Bom) { $Utf8Bom } else { $Utf8NoBom }
    [IO.File]::WriteAllText($Dest, $Text, $enc)
    Write-Host "  backed up -> $RelPath" -ForegroundColor Green
}

$profileFrom = if ($Shell -eq "PS7") {
    Join-Path $Docs "PowerShell\Microsoft.PowerShell_profile.ps1"
} else {
    Join-Path $Docs "WindowsPowerShell\Microsoft.PowerShell_profile.ps1"
}
$profileTo = if ($Style -eq "Classic") {
    "PowerShell\Microsoft.PowerShell_profile.classic.ps1"
} else {
    "PowerShell\Microsoft.PowerShell_profile.ps1"
}
$themeTo = if ($Style -eq "Classic") {
    "OhMyPosh\classic.omp.json"
} else {
    "OhMyPosh\catppuccin_mocha.omp.json"
}

$items = @(
    @{ From = "$UserHome\.config\yasb\config.yaml";                    To = "YASB\config.yaml"; MaskApiKey = $true },
    @{ From = "$UserHome\.config\yasb\styles.css";                     To = "YASB\styles.css" },
    @{ From = "$UserHome\komorebi.json";                               To = "Komorebi\komorebi.json" },
    @{ From = "$UserHome\.config\whkdrc";                              To = "Komorebi\whkdrc" },
    @{ From = (Get-WindowsTerminalSettings);                           To = "Terminal\settings.json" },
    @{ From = $profileFrom;                                            To = $profileTo; Bom = ($Shell -eq "PS5") },
    @{ From = "$UserHome\.config\oh-my-posh\catppuccin_mocha.omp.json"; To = $themeTo },
    @{ From = "$UserHome\.config\fastfetch\config.jsonc";              To = "Fastfetch\config.jsonc" },
    @{ From = "$UserHome\.config\fastfetch\planet-small.txt";          To = "Fastfetch\planet-small.txt" },
    @{ From = "$UserHome\.config\cava\config";                         To = "Cava\config" },
    @{ From = "$env:APPDATA\FlowLauncher\Settings\Settings.json";      To = "Flow Launcher\Settings.json" }
)

if ($IncludeStartWm) {
    $startWmSrc  = Join-Path $UserHome "start-wm.ps1"
    $startWmDest = Join-Path $Repo "start-wm.ps1"
    if ($startWmSrc -ine $startWmDest) {
        $items += @{ From = $startWmSrc; To = "start-wm.ps1"; Bom = $true }
    }
}

Write-Host "`nBacking up configs (style: $Style, shell: $Shell)" -ForegroundColor Cyan
if ($DryRun) { Write-Host "Mode: DRY RUN (no files will be changed)" -ForegroundColor DarkYellow }

foreach ($item in $items) {
    if (-not (Test-Path -LiteralPath $item.From)) {
        Write-Warning "Skipped (not found): $($item.From)"
        continue
    }

    $dest = Join-Path $Repo $item.To
    $text = [IO.File]::ReadAllText($item.From)
    if ($NormalizeUser) { $text = Convert-ToPlaceholderUser $text }

    if ($item.MaskApiKey) {
        $text = [regex]::Replace(
            $text,
            '(?m)^([ \t]*api_key[ \t]*:[ \t]*)(?:"[^"\r\n]*"|''[^''\r\n]*''|[^#\r\n]*?)([ \t]*#[^\r\n]*)?[ \t]*(\r?)$',
            '${1}"YOUR_API_KEY_HERE"${2}${3}'
        )
        if ($text -match '(?m)^[ \t]*api_key[ \t]*:' -and $text -notmatch 'YOUR_API_KEY_HERE') {
            Write-Warning "Could not verify api_key masking in $($item.To) - check git diff before pushing!"
        }
    }

    Save-TextIfChanged -Dest $dest -RelPath $item.To -Text $text -Bom:([bool]$item.Bom)
}

# Note: Scripts/ and start-wm.ps1 live directly in this repo.

# Flow Launcher themes (.xaml)
$themeSrc = "$env:APPDATA\FlowLauncher\Themes"
if (Test-Path -LiteralPath $themeSrc) {
    Get-ChildItem -LiteralPath $themeSrc -Filter *.xaml | ForEach-Object {
        $rel  = "Flow Launcher\Themes\$($_.Name)"
        $dest = Join-Path $Repo $rel
        $text = [IO.File]::ReadAllText($_.FullName)
        if ($NormalizeUser) { $text = Convert-ToPlaceholderUser $text }
        Save-TextIfChanged -Dest $dest -RelPath $rel -Text $text
    }
} else {
    Write-Warning "Skipped (not found): $themeSrc"
}

if ($DryRun) {
    Write-Host "`nDry run finished. Nothing was changed." -ForegroundColor Yellow
} else {
    Write-Host "`nDone. Review the changes with 'git diff' before you push." -ForegroundColor Yellow
}