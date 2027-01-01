<#
.SYNOPSIS
    Installs the apps and copies the configs of My-Windows11-Setup.

.DESCRIPTION
    Run with no switches to get an interactive menu.
    Components: Core, Terminal, Tools, Launcher, Editor, Scripts.

.EXAMPLE
    .\install.ps1                                            # interactive menu
    .\install.ps1 -Only Core -Yasb2                          # Core with the old YASB 2 bar
    .\install.ps1 -List                                      # show components and packages
    .\install.ps1 -All                                       # everything, no menu
    .\install.ps1 -All -DryRun                               # preview, changes nothing
    .\install.ps1 -Only Terminal,Scripts                     # just these
    .\install.ps1 -Skip Editor,Launcher -HideTaskbar         # everything except these + THide
    .\install.ps1 -Only Terminal -SkipApps -Style Classic    # switch prompt style
    .\install.ps1 -Only Terminal -SkipApps -Shell Both       # install profile for PS 5.1 and PS 7
    .\install.ps1 -SkipApps -SkipConfigs -StartupTask        # only create the login task
    .\install.ps1 -Menu -DryRun                              # open menu in dry-run mode

    If scripts are blocked: powershell -ExecutionPolicy Bypass -File .\install.ps1
#>
param(
    [string[]]$Only,        # install only these components
    [string[]]$Skip,        # install everything except these
    [switch]$All,           # everything, no menu
    [switch]$Menu,          # open the interactive menu (even when other switches are passed)
    [switch]$List,          # list components and exit
    [switch]$DryRun,        # show what would happen without changing anything
    [switch]$Extras,        # also install TranslucentTB
    [switch]$HideTaskbar,   # also install THide and start it with Windows (asks for admin)
    [switch]$StartupTask,   # create the "StartKomorebiYASB" login task
    [ValidateSet("Minimal", "Classic")]
    [string]$Style = "Minimal",
    [ValidateSet("PS5", "PS7", "Both")]
    [string]$Shell = "PS5",
    [switch]$Yasb2,         # install the old YASB 2 bar instead of YASB 3.0
    [switch]$SkipApps,      # only copy the configs
    [switch]$SkipConfigs    # only install the apps
)

$ErrorActionPreference = "Continue"
try {
    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
} catch {}

$Repo            = $PSScriptRoot
$SourceUser      = "PC"                                  # username used inside the repo files
$Stamp           = Get-Date -Format "yyyyMMdd-HHmmss"
$Utf8NoBom       = New-Object System.Text.UTF8Encoding $false
$Utf8Bom         = New-Object System.Text.UTF8Encoding $true
$UserHome        = $env:USERPROFILE
$Docs            = [Environment]::GetFolderPath('MyDocuments')
if (-not $Docs) { $Docs = Join-Path $UserHome "Documents" }
$Failures        = New-Object System.Collections.Generic.List[string]
$LauncherPattern = '(?im)^\s*function\s+(global:)?launcher\b'
$LauncherSnippet = "function launcher { & `"`$env:USERPROFILE\Scripts\launcher.ps1`" @args }"
$PlannedLauncher = $false

# ------------------------------------------------------------ components
# To add an app, add its ID to the right list.
$Components = [ordered]@{
    Core     = @{ Info    = "Komorebi, whkd, Masir, YASB 3.0 (dev)"
                  Configs = "YASB, Komorebi, whkd, app rules"
                  Scoop   = @("extras/komorebi", "extras/whkd")
                  Winget  = @("LGUG2Z.masir", "JanDeDobbeleer.OhMyPosh") }   # Oh My Posh installs the font
    Terminal = @{ Info    = "Windows Terminal, prompt, Fastfetch, Cava"
                  Configs = "Terminal, profile, prompt theme, Fastfetch, Cava"
                  Scoop   = @()
                  Winget  = @("Microsoft.WindowsTerminal", "JanDeDobbeleer.OhMyPosh", "Fastfetch-cli.Fastfetch", "karlstav.cava") }
    Tools    = @{ Info    = "Yazi, fzf, fd, zoxide, ripgrep and preview helpers"
                  Configs = "none"
                  Scoop   = @("7zip")
                  Winget  = @("sxyazi.yazi", "junegunn.fzf", "sharkdp.fd", "ajeetdsouza.zoxide",
                              "BurntSushi.ripgrep.MSVC", "jqlang.jq", "Gyan.FFmpeg", "ImageMagick.ImageMagick") }
    Launcher = @{ Info    = "Flow Launcher and themes"
                  Configs = "Flow Launcher themes"
                  Scoop   = @()
                  Winget  = @("Flow-Launcher.Flow-Launcher") }
    Editor   = @{ Info    = "Visual Studio Code"
                  Configs = "none"
                  Scoop   = @()
                  Winget  = @("Microsoft.VisualStudioCode") }
    Scripts  = @{ Info    = "Terminal games and tools"
                  Configs = "~\Scripts and 'launcher' profile command"
                  Scoop   = @()
                  Winget  = @() }
}

# --------------------------------------------------------------- helpers
function Write-Step($t)    { Write-Host "`n==> $t" -ForegroundColor Cyan }
function Write-Plan($t)    { Write-Host "  [dry run] $t" -ForegroundColor DarkYellow }
function Add-Failure($t)   { $Failures.Add($t); Write-Warning $t }
function Test-Command($n)  { [bool](Get-Command $n -ErrorAction SilentlyContinue) }
function Test-Selected($n) { $Selected -contains $n }
function Get-ScoopRoot     { if ($env:SCOOP) { $env:SCOOP } else { Join-Path $UserHome "scoop" } }

function Test-Interactive {
    try { return ([Environment]::UserInteractive -and -not [Console]::IsInputRedirected) }
    catch { return [Environment]::UserInteractive }
}

function Test-IsAdmin {
    try {
        $id = [Security.Principal.WindowsIdentity]::GetCurrent()
        $p  = New-Object Security.Principal.WindowsPrincipal($id)
        return $p.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    } catch { return $false }
}

function Update-SessionPath {
    $machine = [Environment]::GetEnvironmentVariable("Path", "Machine")
    $user    = [Environment]::GetEnvironmentVariable("Path", "User")
    $parts   = @($machine, $user) | Where-Object { $_ }
    $env:Path = $parts -join ";"

    $shims = Join-Path (Get-ScoopRoot) "shims"
    if ((Test-Path -LiteralPath $shims) -and (($env:Path -split ";") -notcontains $shims)) {
        $env:Path = "$shims;$env:Path"
    }
}

function Get-ProfilePaths {
    $paths = @()
    if ($Shell -eq "PS5" -or $Shell -eq "Both") {
        $paths += Join-Path $Docs "WindowsPowerShell\Microsoft.PowerShell_profile.ps1"
    }
    if ($Shell -eq "PS7" -or $Shell -eq "Both") {
        $paths += Join-Path $Docs "PowerShell\Microsoft.PowerShell_profile.ps1"
    }
    return $paths
}

function Get-WindowsTerminalDir {
    $candidates = @(
        "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState",
        "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminalPreview_8wekyb3d8bbwe\LocalState",
        "$env:LOCALAPPDATA\Microsoft\Windows Terminal"
    )
    foreach ($dir in $candidates) {
        if (Test-Path -LiteralPath $dir) { return $dir }
    }
    return $null
}

function Test-HasUtf8Bom([string]$Path) {
    $bytes = [IO.File]::ReadAllBytes($Path)
    return ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF)
}

# Accepts "-Only Core,Terminal" (also through "powershell -File", which passes one string).
function Resolve-Names($names) {
    $resolved = New-Object System.Collections.Generic.List[string]
    foreach ($n in (($names -join ",") -split "[\s,]+" | ForEach-Object { $_.Trim() } | Where-Object { $_ })) {
        $match = @($Components.Keys) | Where-Object { $_ -ieq $n } | Select-Object -First 1
        if (-not $match) {
            Write-Host "Unknown component '$n'. Use: $(@($Components.Keys) -join ', ')" -ForegroundColor Red
            exit 1
        }
        if (-not $resolved.Contains($match)) { $resolved.Add($match) }
    }
    if ($resolved.Count -eq 0) {
        Write-Host "No valid component names provided. Use: $(@($Components.Keys) -join ', ')" -ForegroundColor Red
        exit 1
    }
    return $resolved.ToArray()
}

function Show-ComponentList {
    Write-Host "`nComponents:" -ForegroundColor Magenta
    foreach ($k in $Components.Keys) {
        $c = $Components[$k]
        $apps = @($c.Scoop + $c.Winget)
        Write-Host ("`n  {0} - {1}" -f $k, $c.Info) -ForegroundColor Cyan
        Write-Host ("    Apps:    {0}" -f $(if ($apps.Count) { $apps -join ", " } else { "none" }))
        Write-Host ("    Configs: {0}" -f $c.Configs)
    }
    Write-Host ""
}

function Show-Menu {
    param([string[]]$InitialSelected)
    $names = @($Components.Keys)
    $on = @{}
    foreach ($n in $names) { $on[$n] = ($InitialSelected -contains $n) }

    $hide  = [bool]$HideTaskbar
    $task  = [bool]$StartupTask
    $extra = [bool]$Extras
    $dry   = [bool]$DryRun
    $look  = $Style
    $sh    = $Shell
    $mode  = if ($SkipApps -and $SkipConfigs) { "Extras only" }
             elseif ($SkipApps)               { "Configs only" }
             elseif ($SkipConfigs)            { "Apps only" }
             else                             { "Apps + Configs" }
    $note  = ""

    while ($true) {
        Clear-Host
        Write-Host "`n  My Windows 11 Setup`n" -ForegroundColor Magenta
        for ($i = 0; $i -lt $names.Count; $i++) {
            $mark = if ($on[$names[$i]]) { "x" } else { " " }
            Write-Host ("  {0}. [{1}] {2,-9} {3}" -f ($i + 1), $mark, $names[$i], $Components[$names[$i]].Info)
        }
        Write-Host ""
        Write-Host "  A.     Toggle all components"
        Write-Host ("  M.     Mode:         {0}" -f $mode)
        Write-Host ("  S.     Prompt style: {0}" -f $look)
        Write-Host ("  P.     Profile:      {0}" -f $sh)
        Write-Host ("  T. [{0}] Hide the Windows taskbar (THide)" -f $(if ($hide)  { "x" } else { " " }))
        Write-Host ("  L. [{0}] Start everything at login"        -f $(if ($task)  { "x" } else { " " }))
        Write-Host ("  E. [{0}] Extras (TranslucentTB)"           -f $(if ($extra) { "x" } else { " " }))
        Write-Host ("  D. [{0}] Dry run (preview only)"           -f $(if ($dry)   { "x" } else { " " }))
        if ($note) { Write-Host "`n  $note" -ForegroundColor Yellow; $note = "" }
        Write-Host "`n  Type numbers/letters to toggle (e.g. 4 5 T). Enter = run, Q = quit." -ForegroundColor DarkGray
        $raw = (Read-Host "  >").Trim()
        if ($raw -eq "") { break }

        $tokens = $raw.ToUpper() -split "[\s,]+" | Where-Object { $_ }
        if ($tokens -contains "Q") { exit 0 }

        $bad = @()
        foreach ($tok in $tokens) {
            $num = 0
            if     ($tok -eq "T") { $hide  = -not $hide }
            elseif ($tok -eq "L") { $task  = -not $task }
            elseif ($tok -eq "E") { $extra = -not $extra }
            elseif ($tok -eq "D") { $dry   = -not $dry }
            elseif ($tok -eq "S") { $look  = if ($look -eq "Minimal") { "Classic" } else { "Minimal" } }
            elseif ($tok -eq "P") {
                $sh = switch ($sh) { "PS5" { "PS7" } "PS7" { "Both" } default { "PS5" } }
            }
            elseif ($tok -eq "M") {
                $mode = switch ($mode) {
                    "Apps + Configs" { "Configs only" }
                    "Configs only"   { "Apps only" }
                    default          { "Apps + Configs" }
                }
            }
            elseif ($tok -eq "A") {
                $allOn = (@($names | Where-Object { -not $on[$_] }).Count -eq 0)
                foreach ($n in $names) { $on[$n] = -not $allOn }
            }
            elseif ([int]::TryParse($tok, [ref]$num) -and $num -ge 1 -and $num -le $names.Count) {
                $on[$names[$num - 1]] = -not $on[$names[$num - 1]]
            }
            else {
                $bad += $tok
            }
        }
        if ($bad.Count) { $note = "Ignored unknown option(s): $($bad -join ', ')" }
    }

    $script:HideTaskbar = [switch]$hide
    $script:StartupTask = [switch]$task
    $script:Extras      = [switch]$extra
    $script:DryRun      = [switch]$dry
    $script:Style       = $look
    $script:Shell       = $sh
    $script:SkipApps    = [switch]($mode -eq "Configs only" -or $mode -eq "Extras only")
    $script:SkipConfigs = [switch]($mode -eq "Apps only"    -or $mode -eq "Extras only")
    return @($names | Where-Object { $on[$_] })
}

# Copies a text config and swaps "C:\Users\PC" for the current user's folder.
# Use -Bom for Windows PowerShell 5.1 .ps1 files so Unicode characters render properly.
function Copy-Config {
    param(
        [string]$Source,
        [string]$Dest,
        [switch]$Bom,
        [string]$AppendIfMissingPattern,
        [string]$AppendText,
        [switch]$NoBackup
    )

    if (-not (Test-Path -LiteralPath $Source)) {
        Add-Failure "Not found in repo: $Source"
        return
    }

    try {
        $text = [IO.File]::ReadAllText($Source)
        if ($UserHome -ine "C:\Users\$SourceUser") {
            $srcEsc = [regex]::Escape($SourceUser)
            $fwd    = ($UserHome -replace '\\', '/').Replace('$', '$$')
            $dbl    = ($UserHome -replace '\\', '\\').Replace('$', '$$')
            $sgl    = $UserHome.Replace('$', '$$')
            $opts   = [Text.RegularExpressions.RegexOptions]::IgnoreCase
            $text   = [regex]::Replace($text, "C:/Users/$srcEsc(?=`$|[^A-Za-z0-9_.-])",     $fwd, $opts)
            $text   = [regex]::Replace($text, "C:\\\\Users\\\\$srcEsc(?=`$|[^A-Za-z0-9_.-])", $dbl, $opts)
            $text   = [regex]::Replace($text, "C:\\Users\\$srcEsc(?=`$|[^A-Za-z0-9_.-])",    $sgl, $opts)
        }

        if ($AppendText -and (-not $AppendIfMissingPattern -or $text -notmatch $AppendIfMissingPattern)) {
            $sep  = if ($text -and -not $text.EndsWith("`n")) { "`r`n" } else { "" }
            $text = "$text$sep`r`n$AppendText`r`n"
        }

        $exists    = Test-Path -LiteralPath $Dest
        $unchanged = $false
        if ($exists) {
            $sameText = ([IO.File]::ReadAllText($Dest) -ceq $text)
            $sameBom  = (-not $Bom) -or (Test-HasUtf8Bom $Dest)
            $unchanged = $sameText -and $sameBom
        }

        if ($DryRun) {
            if ($unchanged) { Write-Plan "unchanged  $Dest" }
            elseif ($exists) { Write-Plan "backup + copy  $Source -> $Dest" }
            else { Write-Plan "create  $Source -> $Dest" }
            return
        }

        if ($unchanged) {
            Write-Host "  unchanged  $Dest" -ForegroundColor DarkGray
            return
        }

        $dir = Split-Path $Dest -Parent
        if ($dir -and -not (Test-Path -LiteralPath $dir)) {
            New-Item -ItemType Directory -Path $dir -Force | Out-Null
        }
        if ($exists -and -not $NoBackup) {
            Copy-Item -LiteralPath $Dest -Destination "$Dest.bak-$Stamp" -Force
        }

        $enc = if ($Bom) { $Utf8Bom } else { $Utf8NoBom }
        [IO.File]::WriteAllText($Dest, $text, $enc)
        Write-Host "  copied -> $Dest" -ForegroundColor Green
    } catch {
        Add-Failure "Config ($Dest): $_"
    }
}

# Creates (or replaces) the logon task that runs start-wm.ps1 from this repo folder.
function Register-StartupTask {
    $script = Join-Path $Repo "start-wm.ps1"
    if (-not (Test-Path -LiteralPath $script)) {
        Add-Failure "start-wm.ps1 not found in $Repo. Login task not created."
        return
    }
    if ($DryRun) { Write-Plan "create login task StartKomorebiYASB -> $script"; return }
    try {
        $arg      = '-NoProfile -NonInteractive -WindowStyle Hidden -ExecutionPolicy Bypass -File "{0}"' -f $script
        $action   = New-ScheduledTaskAction -Execute "powershell.exe" -Argument $arg
        $trigger  = New-ScheduledTaskTrigger -AtLogOn -User $env:USERNAME
        $settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries `
            -StartWhenAvailable -MultipleInstances IgnoreNew -Priority 4 -ExecutionTimeLimit ([TimeSpan]::Zero)
        Register-ScheduledTask -TaskName "StartKomorebiYASB" -Action $action -Trigger $trigger `
            -Settings $settings -Description "Starts Komorebi, whkd, Masir and YASB at login" -Force | Out-Null
        Write-Host "  task created: StartKomorebiYASB -> $script" -ForegroundColor Green
        Write-Host "  log file: $env:LOCALAPPDATA\start-wm.log" -ForegroundColor Green
    } catch {
        Add-Failure "Login task: $_  (try an elevated PowerShell, or follow the README)"
    }
}

# ----------------------------------------------------------------- apps
function Install-Scoop {
    param([string[]]$Packages)
    Write-Step "Scoop: $($Packages -join ', ')"
    $root = Get-ScoopRoot

    if ($DryRun) {
        if (-not (Test-Command scoop)) { Write-Plan "install Scoop (and git if missing)" }
        if (-not (Test-Path -LiteralPath (Join-Path $root "buckets\extras"))) { Write-Plan "scoop bucket add extras" }
        foreach ($p in $Packages) {
            $name = ($p -split "/")[-1]
            if (Test-Path -LiteralPath (Join-Path $root "apps\$name\current")) { Write-Plan "already installed  $name" }
            else { Write-Plan "scoop install $p" }
        }
        return
    }

    if (-not (Test-Command scoop)) {
        if (Test-IsAdmin) {
            Add-Failure "Scoop cannot be installed from an Administrator window. Re-run in a normal PowerShell window."
            return
        }
        try {
            Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser -Force -ErrorAction Stop
        } catch {
            # Expected when started with -ExecutionPolicy Bypass
        }
        try { Invoke-RestMethod -Uri https://get.scoop.sh | Invoke-Expression }
        catch { Add-Failure "Scoop setup: $_" }
        Update-SessionPath
    }
    if (-not (Test-Command scoop)) {
        Add-Failure "Scoop is not available. Run this in a normal (non-admin) window."
        return
    }

    if (-not (Test-Command git)) {
        scoop install git
        Update-SessionPath
    }
    $extrasDir = Join-Path $root "buckets\extras"
    if (-not (Test-Path -LiteralPath $extrasDir)) {
        scoop bucket add extras
        if (-not (Test-Path -LiteralPath $extrasDir)) {
            Add-Failure "Scoop: failed to add 'extras' bucket"
        }
    }

    foreach ($p in $Packages) {
        $name = ($p -split "/")[-1]
        $appDir = Join-Path $root "apps\$name\current"
        if (Test-Path -LiteralPath $appDir) {
            Write-Host "  already installed  $name" -ForegroundColor DarkGray
            continue
        }
        scoop install $p
        if (-not (Test-Path -LiteralPath $appDir)) { Add-Failure "Scoop: $name" }
    }
    Update-SessionPath
}

function Install-Winget {
    param([string[]]$Ids)
    Write-Step "winget apps ($($Ids.Count))"
    if ($DryRun) {
        if (-not (Test-Command winget)) { Write-Plan "warning: winget is not currently in PATH" }
        $Ids | ForEach-Object { Write-Plan "winget install $_" }
        return
    }
    if (-not (Test-Command winget)) {
        Add-Failure "winget not found. Install 'App Installer' from the Microsoft Store."
        return
    }
    # 0 = ok; 3010 = ok (reboot recommended); negative codes = already installed / no applicable upgrade
    $okCodes = @(0, 3010, -1978335189, -1978335188, -1978335135)
    foreach ($id in $Ids) {
        Write-Host "  installing $id"
        winget install --id $id -e --source winget --silent `
            --accept-package-agreements --accept-source-agreements
        if ($okCodes -notcontains $LASTEXITCODE) { Add-Failure "winget: $id (exit $LASTEXITCODE)" }
    }
    Update-SessionPath
}

function Install-THide {
    Write-Step "THide (hides the Windows taskbar)"
    if ($DryRun) { Write-Plan "download and install the latest THide MSI, then enable autostart"; return }
    $msi = $null
    try {
        $rel  = Invoke-RestMethod -Uri "https://api.github.com/repos/amnweb/thide/releases/latest" -Headers @{ "User-Agent" = "install.ps1" }
        $arch = if ($env:PROCESSOR_ARCHITECTURE -eq "ARM64") { "arm64" } else { "x64" }
        $asset = $rel.assets | Where-Object { $_.name -like "*$arch.msi" } | Select-Object -First 1
        if (-not $asset -and $arch -ne "x64") {
            $asset = $rel.assets | Where-Object { $_.name -like "*x64.msi" } | Select-Object -First 1
        }
        if (-not $asset) { throw "no matching MSI installer in the latest release" }

        $msi = Join-Path $env:TEMP $asset.name
        Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $msi -UseBasicParsing
        $spArgs = @{ FilePath = "msiexec.exe"; ArgumentList = "/i `"$msi`" /passive"; Wait = $true; PassThru = $true }
        if (-not (Test-IsAdmin)) { $spArgs.Verb = "RunAs" }
        $proc = Start-Process @spArgs
        if ($proc.ExitCode -notin @(0, 3010)) { throw "msiexec exited with code $($proc.ExitCode)" }

        Update-SessionPath
        if (Test-Command thide) {
            Start-Process thide -ArgumentList "start" -WindowStyle Hidden
            thide enable-autostart
            if ($LASTEXITCODE -ne 0) { Add-Failure "THide: enable-autostart failed (exit $LASTEXITCODE)" }
        } else {
            Write-Warning "Open a new window and run: thide start ; thide enable-autostart"
        }
    } catch {
        Add-Failure "THide: $_  (https://github.com/amnweb/thide/releases)"
    } finally {
        if ($msi -and (Test-Path -LiteralPath $msi)) {
            Remove-Item -LiteralPath $msi -Force -ErrorAction SilentlyContinue
        }
    }
}

function Install-Font {
    Write-Step "Nerd Font (JetBrainsMono)"
    if ($DryRun) { Write-Plan "oh-my-posh font install JetBrainsMono"; return }
    if (Test-Command oh-my-posh) {
        oh-my-posh font install JetBrainsMono
        if ($LASTEXITCODE -ne 0) {
            Add-Failure "Font install failed (exit $LASTEXITCODE). Try: oh-my-posh font install JetBrainsMono"
        }
    } else {
        Add-Failure "Font: open a new window and run: oh-my-posh font install JetBrainsMono"
    }
}

# Installs the YASB 3.0 dev build. YASB 2 lives on the "yasb2" branch of this repo.
function Install-Yasb {
    Write-Step "YASB 3.0 (dev build)"
    if (Test-Path -LiteralPath (Join-Path (Get-ScoopRoot) "apps\yasb")) {
        Add-Failure "YASB 2 from Scoop is installed. Run: yasbc stop; yasbc disable-autostart; scoop uninstall yasb  - then run this again."
        return
    }
    $exe = Join-Path $env:ProgramFiles "YASB\yasb.exe"
    if ((Test-Path -LiteralPath $exe) -and (Get-Item -LiteralPath $exe).VersionInfo.ProductVersion -like "3.*") {
        Write-Host "  already installed  YASB 3" -ForegroundColor DarkGray
        return
    }
    $arch = if ($env:PROCESSOR_ARCHITECTURE -eq "ARM64") { "aarch64" } else { "x64" }
    $url  = "https://github.com/amnweb/yasb/releases/download/dev/yasb-dev-$arch.msi"
    if ($DryRun) { Write-Plan "download and install $url"; return }
    $msi = Join-Path $env:TEMP "yasb-dev-$arch.msi"
    try {
        Invoke-WebRequest -Uri $url -OutFile $msi -UseBasicParsing -ErrorAction Stop
        $spArgs = @{ FilePath = "msiexec.exe"; ArgumentList = "/i `"$msi`" /passive"; Wait = $true; PassThru = $true }
        if (-not (Test-IsAdmin)) { $spArgs.Verb = "RunAs" }
        $proc = Start-Process @spArgs -ErrorAction Stop
        if ($proc.ExitCode -notin @(0, 3010)) { throw "msiexec exited with code $($proc.ExitCode)" }
        Update-SessionPath
    } catch {
        Add-Failure "YASB: $_  (https://github.com/amnweb/yasb/releases/tag/dev)"
    } finally {
        Remove-Item -LiteralPath $msi -Force -ErrorAction SilentlyContinue
    }
}

# Copies the whole YASB 3.0 config folder. An existing folder is copied aside first.
function Copy-YasbConfig {
    $src  = Join-Path $Repo "YASB 3.0\config"
    $dest = Join-Path $UserHome ".config\yasb"
    if (-not (Test-Path -LiteralPath $src)) { Add-Failure "Not found in repo: $src"; return }
    if (Test-Path -LiteralPath $dest) {
        if ($DryRun) { Write-Plan "back up folder $dest -> $dest.bak-$Stamp" }
        else {
            try {
                Copy-Item -LiteralPath $dest -Destination "$dest.bak-$Stamp" -Recurse -ErrorAction Stop
                # A YASB 2 config can't be read by YASB 3, so start from an empty folder.
                if (Test-Path -LiteralPath (Join-Path $dest "styles.css")) { Remove-Item -LiteralPath $dest -Recurse -Force -ErrorAction Stop }
            } catch { Add-Failure "YASB config backup failed, config not copied: $_"; return }
        }
    }
    $root = (Get-Item -LiteralPath $src).FullName
    $files = @(Get-ChildItem -LiteralPath $root -Recurse -File -Force)
    if ($DryRun) { Write-Plan "copy $($files.Count) files -> $dest"; return }
    foreach ($f in $files) {
        $rel = $f.FullName.Substring($root.Length + 1)
        Copy-Config $f.FullName (Join-Path $dest $rel) -Bom:(Test-HasUtf8Bom $f.FullName) -NoBackup
    }
}

# -------------------------------------------------------------- configs
function Copy-CoreConfigs {
    Write-Step "Core configs"
    if ($Yasb2) {
        Copy-Config "$Repo\YASB 2\config.yaml" "$UserHome\.config\yasb\config.yaml"
        Copy-Config "$Repo\YASB 2\styles.css"  "$UserHome\.config\yasb\styles.css"
    } else {
        Copy-YasbConfig
    }
    Copy-Config "$Repo\Komorebi\komorebi.json" "$UserHome\komorebi.json"
    Copy-Config "$Repo\Komorebi\whkdrc"        "$UserHome\.config\whkdrc"

    if ($DryRun) { Write-Plan "set KOMOREBI_CONFIG_HOME=$UserHome, run komorebic fetch-asc"; return }
    [Environment]::SetEnvironmentVariable("KOMOREBI_CONFIG_HOME", $UserHome, "User")
    $env:KOMOREBI_CONFIG_HOME = $UserHome
    if (Test-Command komorebic) {
        komorebic fetch-asc
        if ($LASTEXITCODE -ne 0) { Add-Failure "komorebic fetch-asc failed (exit $LASTEXITCODE)" }
    } else {
        Add-Failure "komorebic not found. Open a new window and run: komorebic fetch-asc"
    }
}

function Copy-TerminalConfigs {
    Write-Step "Terminal configs (prompt style: $Style, profile: $Shell)"
    $wtDir = Get-WindowsTerminalDir
    if ($wtDir) {
        Copy-Config "$Repo\Terminal\settings.json" (Join-Path $wtDir "settings.json")
    } elseif ($DryRun) {
        Write-Plan "Windows Terminal folder not found yet (open Windows Terminal once after installing)"
    } else {
        Add-Failure "Windows Terminal folder not found. Open it once, then run: .\install.ps1 -Only Terminal -SkipApps"
    }

    # Both styles use the same live file names, so switching is just a re-copy.
    $profileSrc = if ($Style -eq "Classic") { "Microsoft.PowerShell_profile.classic.ps1" } else { "Microsoft.PowerShell_profile.ps1" }
    $themeSrc   = if ($Style -eq "Classic") { "classic.omp.json" } else { "catppuccin_mocha.omp.json" }

    $includeLauncher = (Test-Selected Scripts) -or (Test-Path -LiteralPath "$UserHome\Scripts\launcher.ps1")
    foreach ($profileDest in (Get-ProfilePaths)) {
        $needsBom = ($profileDest -like "*WindowsPowerShell*")
        if ($includeLauncher) {
            $script:PlannedLauncher = $true
            Copy-Config "$Repo\PowerShell\$profileSrc" $profileDest -Bom:$needsBom `
                -AppendIfMissingPattern $LauncherPattern -AppendText $LauncherSnippet
        } else {
            Copy-Config "$Repo\PowerShell\$profileSrc" $profileDest -Bom:$needsBom
        }
    }

    Copy-Config "$Repo\OhMyPosh\$themeSrc"         "$UserHome\.config\oh-my-posh\catppuccin_mocha.omp.json"
    Copy-Config "$Repo\Fastfetch\config.jsonc"     "$UserHome\.config\fastfetch\config.jsonc"
    Copy-Config "$Repo\Fastfetch\planet-small.txt" "$UserHome\.config\fastfetch\planet-small.txt"
    Copy-Config "$Repo\Cava\config"                "$UserHome\.config\cava\config"
}

function Copy-LauncherThemes {
    Write-Step "Flow Launcher themes"
    $dest  = "$env:APPDATA\FlowLauncher\Themes"
    $files = @(Get-ChildItem "$Repo\Flow Launcher\Themes\*.xaml" -ErrorAction SilentlyContinue)
    if ($files.Count -eq 0) {
        Add-Failure "No Flow Launcher theme files (.xaml) found in $Repo\Flow Launcher\Themes"
        return
    }
    foreach ($f in $files) {
        Copy-Config $f.FullName (Join-Path $dest $f.Name)
    }
}

# Adds the "launcher" command to the target profile(s), only if it is not there yet.
function Add-LauncherCommand {
    foreach ($path in (Get-ProfilePaths)) {
        if ($DryRun -and $PlannedLauncher) { continue }
        $text = if (Test-Path -LiteralPath $path) { [IO.File]::ReadAllText($path) } else { "" }
        if ($text -match $LauncherPattern) {
            if ($DryRun) { Write-Plan "unchanged  $path ('launcher' already present)" }
            continue
        }
        if ($DryRun) { Write-Plan "add 'launcher' command -> $path"; continue }
        try {
            $dir = Split-Path $path -Parent
            if ($dir -and -not (Test-Path -LiteralPath $dir)) {
                New-Item -ItemType Directory -Path $dir -Force | Out-Null
            }
            if ($text -and -not (Test-Path -LiteralPath "$path.bak-$Stamp")) {
                Copy-Item -LiteralPath $path -Destination "$path.bak-$Stamp" -Force
            }
            $needsBom = ($path -like "*WindowsPowerShell*")
            $enc = if ($needsBom) { $Utf8Bom } else { $Utf8NoBom }
            $sep = if ($text -and -not $text.EndsWith("`n")) { "`r`n" } else { "" }
            [IO.File]::WriteAllText($path, "$text$sep`r`n$LauncherSnippet`r`n", $enc)
            Write-Host "  added 'launcher' command -> $path" -ForegroundColor Green
        } catch {
            Add-Failure "Profile ($path): $_"
        }
    }
}

function Copy-Scripts {
    Write-Step "Terminal scripts"
    $src  = Join-Path $Repo "Scripts"
    $dest = Join-Path $UserHome "Scripts"
    if (-not (Test-Path -LiteralPath $src)) {
        Add-Failure "Scripts folder not found in the repo."
        return
    }
    if ($DryRun) {
        $count = @(Get-ChildItem -LiteralPath $src -File -Recurse).Count
        Write-Plan "copy $count file(s) from $src -> $dest"
    } else {
        try {
            New-Item -ItemType Directory -Path $dest -Force | Out-Null
            Copy-Item "$src\*" $dest -Recurse -Force
            Get-ChildItem -LiteralPath $dest -Recurse -Filter *.ps1 | Unblock-File -ErrorAction SilentlyContinue
            Write-Host "  copied -> $dest" -ForegroundColor Green
        } catch {
            Add-Failure "Scripts ($dest): $_"
        }
    }
    Add-LauncherCommand
}

# ----------------------------------------------------------------- main
if ($List) { Show-ComponentList; exit 0 }

if ($Only -and $Skip) {
    Write-Host "Use -Only or -Skip, not both." -ForegroundColor Red
    exit 1
}
if ($All -and ($Only -or $Skip)) {
    Write-Host "Do not combine -All with -Only or -Skip." -ForegroundColor Red
    exit 1
}

if ($Only) {
    $Selected = @(Resolve-Names $Only)
} elseif ($Skip) {
    $skipped  = @(Resolve-Names $Skip)
    $Selected = @($Components.Keys | Where-Object { $skipped -notcontains $_ })
} elseif ($SkipApps -and $SkipConfigs -and -not $All -and -not $Menu) {
    $Selected = @()
} else {
    $Selected = @($Components.Keys)
}

$openMenu = $Menu -or ($PSBoundParameters.Count -eq 0 -and (Test-Interactive))
if ($openMenu) {
    if (-not (Test-Interactive)) {
        Write-Host "Cannot open interactive menu in a non-interactive shell. Use -All, -Only, or -Skip." -ForegroundColor Red
        exit 1
    }
    $Selected = @(Show-Menu -InitialSelected $Selected)
}

if ($SkipApps -and $Extras) {
    Write-Warning "-Extras is ignored when -SkipApps is set."
}

$hasComponentWork = ($Selected.Count -gt 0) -and (-not ($SkipApps -and $SkipConfigs))
$hasExtrasWork    = ($Extras -and -not $SkipApps)
if (-not $hasComponentWork -and -not $hasExtrasWork -and -not $HideTaskbar -and -not $StartupTask) {
    Write-Host "`nNothing to do." -ForegroundColor Yellow
    exit 0
}

Write-Host "`nComponents: $(if ($Selected.Count -and -not ($SkipApps -and $SkipConfigs)) { $Selected -join ', ' } else { 'none' })" -ForegroundColor Magenta
if ($DryRun) { Write-Host "Mode:       DRY RUN (no changes will be made)" -ForegroundColor DarkYellow }

if (-not $SkipApps) {
    $scoopList  = @($Selected | ForEach-Object { $Components[$_].Scoop }  | Where-Object { $_ } | Select-Object -Unique)
    $wingetList = @($Selected | ForEach-Object { $Components[$_].Winget } | Where-Object { $_ } | Select-Object -Unique)
    if ($Extras) { $wingetList = @($wingetList + "CharlesMilette.TranslucentTB" | Select-Object -Unique) }

    if ($Yasb2 -and (Test-Selected Core)) {
        if (Test-Path -LiteralPath "$env:ProgramFiles\YASB\yasb.exe") {
            Write-Host "Uninstall YASB 3 first (Settings > Apps), then run -Yasb2 again." -ForegroundColor Red
            exit 1
        }
        $scoopList += "extras/yasb"
    }
    if ($scoopList.Count)  { Install-Scoop  $scoopList }
    if ($wingetList.Count) { Install-Winget $wingetList }
    if ((Test-Selected Core) -and -not $Yasb2) { Install-Yasb }
    if ((Test-Selected Core) -or (Test-Selected Terminal)) { Install-Font }
}
# THide is opt-in, so it runs whenever asked for (even with -SkipApps).
if ($HideTaskbar) { Install-THide }

if (-not $SkipConfigs) {
    # Terminal goes before Scripts so the profile is written with 'launcher' in one pass.
    if (Test-Selected Core)     { Copy-CoreConfigs }
    if (Test-Selected Terminal) { Copy-TerminalConfigs }
    if (Test-Selected Launcher) { Copy-LauncherThemes }
    if (Test-Selected Scripts)  { Copy-Scripts }
}

if ($StartupTask) {
    Write-Step "Login task"
    Register-StartupTask
}

# -------------------------------------------------------------- summary
if ($DryRun) { Write-Host "`nDry run finished. Nothing was changed." -ForegroundColor Yellow }

if ($Failures.Count) {
    Write-Host "`nFinished with $($Failures.Count) problem(s):" -ForegroundColor Red
    $Failures | ForEach-Object { Write-Host "  - $_" -ForegroundColor Red }
} else {
    Write-Host "`nDone!" -ForegroundColor Green
}

$next = @()
if (-not $SkipConfigs) {
    if (Test-Selected Core) {
        $next += if ($Yasb2) { "Set your weather api_key and wallpapers image_path in $UserHome\.config\yasb\config.yaml" }
                 else { "Set your city and wallpaper folder in the YASB settings (addons list: YASB 3.0\addons.txt)" }
        $next += "Open a new terminal, then run .\start-wm.ps1"
        if (-not $StartupTask) { $next += "Start at login: .\install.ps1 -SkipApps -SkipConfigs -StartupTask" }
    }
    if (Test-Selected Launcher) { $next += "Flow Launcher > Settings > Theme > Catppuccin_Mocha" }
    if (Test-Selected Tools)    { $next += "Optional: install btop4win (see the README)" }
    if (Test-Selected Scripts)  { $next += "Open a new terminal and type: launcher" }
}
if ($StartupTask) { $next += "Sign out and in to test the login task (log: $env:LOCALAPPDATA\start-wm.log)" }

if ($next.Count -and -not $DryRun) {
    Write-Host "`nNext steps:" -ForegroundColor Yellow
    for ($i = 0; $i -lt $next.Count; $i++) { Write-Host "  $($i + 1). $($next[$i])" }
}
if ($Failures.Count) { exit 1 }