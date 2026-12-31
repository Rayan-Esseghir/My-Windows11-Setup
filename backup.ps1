<#
.SYNOPSIS
    Copies your live configs into this repo, ready to commit.
    Includes the whole YASB 3.0 config folder and your ~\Scripts. API keys in YASB files are masked.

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
    [switch]$SkipScripts,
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

    Save-TextIfChanged -Dest $dest -RelPath $item.To -Text $text -Bom:([bool]$item.Bom)
}

# YASB 3.0: mirror the whole config folder
$yasbSrc  = Join-Path $UserHome ".config\yasb"
$yasbRel  = "YASB 3.0\config"
$yasbDest = Join-Path $Repo $yasbRel
$skip     = '(^|[\\/])(cache|dumps|__pycache__|\.git)([\\/]|$)|\.(log|tmp|dmp|old|bak)$|\.bak-'
if (-not (Test-Path -LiteralPath (Join-Path $yasbSrc "config.yaml")) -or (Test-Path -LiteralPath (Join-Path $yasbSrc "styles.css"))) {
    if (Test-Path -LiteralPath (Join-Path $yasbSrc "styles.css")) {
        # YASB 2 is the live bar: save its two files to "YASB 2"
        foreach ($name in "config.yaml", "styles.css") {
            $from = Join-Path $yasbSrc $name
            if (-not (Test-Path -LiteralPath $from)) { continue }
            $text = [IO.File]::ReadAllText($from)
            if ($NormalizeUser) { $text = Convert-ToPlaceholderUser $text }
            $text = [regex]::Replace($text, '(?m)^([ \t]*api_key[ \t]*:[ \t]*)[^#\r\n]*?([ \t]*(#[^\r\n]*)?\r?)$', '${1}"YOUR_API_KEY_HERE"${2}')
            Save-TextIfChanged -Dest (Join-Path $Repo "YASB 2\$name") -RelPath "YASB 2\$name" -Text $text
        }
    } else {
        Write-Warning "Skipped YASB: no config in $yasbSrc"
    }
} else {
    $root = (Get-Item -LiteralPath $yasbSrc -Force).FullName
    $kept = @{}
    Get-ChildItem -LiteralPath $root -Recurse -File -Force | ForEach-Object {
        $rel = $_.FullName.Substring($root.Length + 1)
        if ($rel -match $skip) { return }
        $kept[$rel] = $true
        $dest = Join-Path $yasbDest $rel
        if ($_.Extension -in ".png", ".jpg", ".jpeg", ".gif", ".webp", ".ico", ".ttf", ".otf", ".dll", ".exe") {
            if (-not $DryRun) {
                New-Item -ItemType Directory -Path (Split-Path $dest -Parent) -Force | Out-Null
                Copy-Item -LiteralPath $_.FullName -Destination $dest -Force
            }
            return
        }
        $text = [IO.File]::ReadAllText($_.FullName)
        if ($NormalizeUser) { $text = Convert-ToPlaceholderUser $text }
        if ($_.Extension -in ".yaml", ".yml", ".qml", ".js", ".json", ".toml") {
            # only quoted or plain literal values, so QML expressions are left alone
            $text = [regex]::Replace($text, '(?im)^([ \t]*"?api_?key"?[ \t]*:[ \t]*)("[^"\r\n]+"|''[^''\r\n]+''|[A-Za-z0-9_-]{16,})', '${1}"YOUR_API_KEY_HERE"')
        }
        Save-TextIfChanged -Dest $dest -RelPath "$yasbRel\$rel" -Text $text -Bom:(Test-HasUtf8Bom $_.FullName)
    }
    # Remove repo files that no longer exist in your live config
    if (Test-Path -LiteralPath $yasbDest) {
        $destRoot = (Get-Item -LiteralPath $yasbDest).FullName
        Get-ChildItem -LiteralPath $destRoot -Recurse -File -Force | ForEach-Object {
            $rel = $_.FullName.Substring($destRoot.Length + 1)
            if (-not $kept.ContainsKey($rel)) {
                if ($DryRun) { Write-Host "  [dry run] remove     $yasbRel\$rel" -ForegroundColor DarkYellow }
                else { Remove-Item -LiteralPath $_.FullName -Force; Write-Host "  removed    $yasbRel\$rel" -ForegroundColor DarkYellow }
            }
        }
    }
}

# Installed addons list
$yasbc = Get-Command yasbc -ErrorAction SilentlyContinue
if ($yasbc) {
    $addons = @(& $yasbc addons list)
    if ($LASTEXITCODE -eq 0 -and $addons.Count) {
        Save-TextIfChanged -Dest (Join-Path $Repo "YASB 3.0\addons.txt") -RelPath "YASB 3.0\addons.txt" -Text (($addons -join "`r`n") + "`r`n")
    }
}

# Scripts: only the ones already in the repo, so unrelated personal scripts are never published
$liveScripts = Join-Path $UserHome "Scripts"
if (-not $SkipScripts -and (Test-Path -LiteralPath $liveScripts)) {
    Get-ChildItem -LiteralPath $liveScripts -Filter *.ps1 -File | ForEach-Object {
        $rel  = "Scripts\$($_.Name)"
        $dest = Join-Path $Repo $rel
        if (-not (Test-Path -LiteralPath $dest)) { Write-Warning "New script, not copied (add it by hand): $($_.Name)"; return }
        $text = [IO.File]::ReadAllText($_.FullName)
        if ($NormalizeUser) { $text = Convert-ToPlaceholderUser $text }
        Save-TextIfChanged -Dest $dest -RelPath $rel -Text $text -Bom:(Test-HasUtf8Bom $_.FullName)
    }
}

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