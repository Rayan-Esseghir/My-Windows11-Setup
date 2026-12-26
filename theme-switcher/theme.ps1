<#
  theme.ps1 - switch YASB 2, Windows Terminal and Komorebi themes.
  theme.ps1 [name] | -List | -New x -From mocha | -Only yasb,terminal | -DryRun | -Restore [-Original]
#>
param(
    [Parameter(Position = 0)][string]$Name,
    [switch]$List,
    [string]$New,
    [string]$From = 'mocha',
    [string[]]$Only = @('yasb', 'terminal', 'komorebi'),
    [switch]$DryRun,
    [switch]$Restore,
    [switch]$Original,
    [string]$Import
)
$ErrorActionPreference = 'Stop'
$Only = @($Only -split ',' | ForEach-Object { $_.Trim().ToLower() })
$bad = $Only | Where-Object { @('yasb', 'terminal', 'komorebi') -notcontains $_ }
if ($bad) { throw "Unknown app in -Only: $bad" }

$ThemeDir = Join-Path $PSScriptRoot 'themes'
$BackupRoot = Join-Path $PSScriptRoot 'backups'
$Utf8 = New-Object System.Text.UTF8Encoding($false)

function Read-Text($path) { [IO.File]::ReadAllText($path, [Text.Encoding]::UTF8) }
function Set-Prop($obj, $prop, $value) { $obj | Add-Member -NotePropertyName $prop -NotePropertyValue $value -Force }

function Get-Targets {
    $yasb = if ($env:YASB_CONFIG_HOME) { $env:YASB_CONFIG_HOME } else { Join-Path $HOME '.config/yasb' }
    $komo = if ($env:KOMOREBI_CONFIG_HOME) { $env:KOMOREBI_CONFIG_HOME } else { $HOME }
    $t = @{ yasb = Join-Path $yasb 'styles.css'; komorebi = Join-Path $komo 'komorebi.json' }
    if ($env:LOCALAPPDATA) {
        $t.terminal = @(
            'Packages/Microsoft.WindowsTerminal_8wekyb3d8bbwe/LocalState/settings.json',
            'Packages/Microsoft.WindowsTerminalPreview_8wekyb3d8bbwe/LocalState/settings.json',
            'Microsoft/Windows Terminal/settings.json'
        ) | ForEach-Object { Join-Path $env:LOCALAPPDATA $_ } | Where-Object { Test-Path $_ } | Select-Object -First 1
    }
    $t
}

function Update-Komorebi($path) {
    if (Get-Command komorebic -ErrorAction SilentlyContinue) {
        komorebic replace-configuration $path
        if ($LASTEXITCODE -ne 0) { Write-Warning 'komorebic could not load the config (is Komorebi running?)' }
    }
}

function New-YasbText($theme) {
    $own = Join-Path $ThemeDir "$($theme.name)/styles.css"
    $file = if (Test-Path $own) { $own } else { Join-Path $PSScriptRoot 'templates/styles.css' }
    $css = Read-Text $file
    $colors = @{}
    $theme.colors.PSObject.Properties | ForEach-Object { $colors[$_.Name] = $_.Value }
    # Optional shades fall back to a standard color
    $fallback = @{ hover = 'surface0'; hover_border = 'surface1'; alert_text = 'yellow' }
    foreach ($k in $fallback.Keys) { if (-not $colors[$k]) { $colors[$k] = $colors[$fallback[$k]] } }
    foreach ($k in $colors.Keys) {
        $hex = $colors[$k]
        if ($hex -notmatch '^#[0-9a-fA-F]{6}$') { throw "Color '$k' must look like #1e1e2e, got '$hex'" }
        $rgb = (1, 3, 5 | ForEach-Object { [Convert]::ToInt32($hex.Substring($_, 2), 16) }) -join ', '
        $css = $css.Replace("{{$k}}", $hex).Replace("{{${k}_rgb}}", $rgb)
    }
    if ($css -match '\{\{(\w+)\}\}') { throw "Theme is missing color '$($Matches[1])'" }
    $css
}

function New-TerminalText($theme, $path) {
    $json = Read-Text $path | ConvertFrom-Json
    $c = $theme.colors
    $scheme = $theme.terminal.scheme
    if (-not (@($json.schemes) | Where-Object { $_.name -eq $scheme })) {
        $new = [ordered]@{
            name = $scheme; background = $c.base; foreground = $c.text
            cursorColor = $c.text; selectionBackground = $c.surface1
            black = $c.surface1; red = $c.red; green = $c.green; yellow = $c.yellow
            blue = $c.blue; purple = $c.mauve; cyan = $c.sapphire; white = $c.subtext0
            brightBlack = $c.overlay0; brightRed = $c.red; brightGreen = $c.green
            brightYellow = $c.yellow; brightBlue = $c.blue; brightPurple = $c.mauve
            brightCyan = $c.sapphire; brightWhite = $c.text
        }
        Set-Prop $json 'schemes' (@($json.schemes | Where-Object { $_ }) + [pscustomobject]$new)
    }
    $d = $json.profiles.defaults
    Set-Prop $d 'colorScheme' $scheme
    Set-Prop $d 'opacity' $theme.terminal.opacity
    Set-Prop $d 'useAcrylic' $theme.terminal.acrylic
    ConvertTo-Json $json -Depth 32
}

function New-KomorebiText($theme, $path) {
    $json = Read-Text $path | ConvertFrom-Json
    Set-Prop $json 'theme' $theme.komorebi
    ConvertTo-Json $json -Depth 32
}

function Set-Wallpaper($image) {
    $image = [Environment]::ExpandEnvironmentVariables($image)
    if (-not (Test-Path $image)) { Write-Warning "Wallpaper not found: $image"; return }
    Add-Type -Namespace Win32 -Name Wall -MemberDefinition '[DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern bool SystemParametersInfo(int a, int b, string c, int d);'
    [void][Win32.Wall]::SystemParametersInfo(20, 0, (Resolve-Path $image).Path, 3)
}

$names = @(Get-ChildItem $ThemeDir -Filter *.json | ForEach-Object { $_.BaseName })

if ($List) { $names; return }

if ($New) {
    if ($New -notmatch '^[\w-]+$') { throw 'Use only letters, numbers, - and _ in theme names' }
    $dest = Join-Path $ThemeDir "$New.json"
    if (Test-Path $dest) { throw "$New already exists" }
    $theme = Read-Text (Join-Path $ThemeDir "$From.json") | ConvertFrom-Json
    $theme.name = $New
    $theme.terminal.scheme = $New
    # A copy of a Catppuccin theme needs its own border colors to follow your edits
    if ($theme.komorebi.palette -eq 'Catppuccin') { Write-Warning "Borders still use Catppuccin $($theme.komorebi.name). Copy the komorebi block from nord.json for custom ones." }
    [IO.File]::WriteAllText($dest, (ConvertTo-Json $theme -Depth 8), $Utf8)
    "Created $dest - edit its colors, then run: theme.ps1 $New"
    return
}

if ($Import) {
    if ($Import -notmatch '^[a-zA-Z0-9_-]+$') { throw 'Use only letters, numbers, - and _ in theme names' }
    $destPath = Join-Path $ThemeDir "$Import.json"
    if (Test-Path $destPath) { throw "$Import theme already exists in themes/ - keeping your hand-made themes unchanged" }

    $url = "https://raw.githubusercontent.com/tinted-theming/schemes/spec-0.11/base16/$Import.yaml"
    $text = try { (Invoke-WebRequest -Uri $url -UseBasicParsing -ErrorAction Stop).Content } catch {
      $code = $null
      if ($_.Exception.Response) { $code = $_.Exception.Response.StatusCode.Value__ }
      if ($code -eq 404) {
        $suggestions = @('tokyo-night-storm', 'gruvbox-dark', 'dracula', 'nord', 'catppuccin-mocha')
        throw "Base16 scheme '$Import' not found (404). Names are lowercase in the repo, e.g. $($suggestions -join ', ')."
      }
      throw "Failed to fetch '$Import': $_"
    }

    $pal = [ordered]@{}
    foreach ($line in ([regex]::Split($text, '\r?\n'))) {
      if ($line -match '^\s*(base0[0-9A-Fa-f])\s*:\s*"?#?([0-9a-fA-F]{6})"?') {
        $pal[$Matches[1].ToUpper()] = '#' + $Matches[2].ToLower()
      }
    }
    $missing = @()
    foreach ($slot in 'base00','base01','base02','base03','base04','base05','base06','base07','base08','base09','base0A','base0B','base0C','base0D','base0E','base0F') {
      if ($pal[$slot] -eq $null) { $missing += $slot }
    }
    if ($pal.Count -eq 0) { throw "No palette slots found in $Import.yaml" }
    if ($missing) { throw "Scheme '$Import' is missing color slots: $($missing -join ', ')" }

    $yamlName = $Import
    # Try to extract name from YAML
    foreach ($l in ([regex]::Split($text, '\r?\n'))) {
      if ($l -match '^name:\s*"(.*)"') { $yamlName = $Matches[1]; break }
    }

    $isCat = $Import -match 'catppuccin'
    $colors = [ordered]@{
      base     = $pal['BASE00']
      crust    = $pal['BASE01']
      text     = $pal['BASE05']
      subtext0 = $pal['BASE04']
      surface0 = $pal['BASE02']
      surface1 = $pal['BASE03']
      overlay0 = $pal['BASE03']
      overlay2 = $pal['BASE04']
      blue     = $pal['BASE0D']
      sapphire = $pal['BASE0C']
      lavender = $pal['BASE07']
      mauve    = $pal['BASE0E']
      green    = $pal['BASE0B']
      yellow   = $pal['BASE0A']
      peach    = $pal['BASE09']
      red      = $pal['BASE08']
      maroon   = $pal['BASE0F']
    }

    $komoColours = [ordered]@{}
    foreach ($k in $pal.Keys) { $komoColours["base_$($k.Substring(4).ToLower())"] = $pal[$k] }

    # Explicit Komorebi colours, so every import loads without relying on built-in palettes
    $theme = [ordered]@{
      name     = $Import
      colors   = $colors
      terminal = [ordered]@{
        scheme  = $yamlName
        opacity = 65
        acrylic = $true
      }
      komorebi = [ordered]@{
        palette = 'Custom'
        colours = $komoColours
        accent  = 'Base0D'
      }
      wallpaper = $null
    }

    if ($DryRun) { "Would import $Import from tinted-theming/schemes → $destPath"; return }
    [IO.File]::WriteAllText($destPath, (ConvertTo-Json $theme -Depth 10), $Utf8)
    "Imported $Import from tinted-theming/schemes → $destPath"
    return
}

if ($Restore) {
    $all = @(Get-ChildItem $BackupRoot -Directory -ErrorAction SilentlyContinue | Sort-Object Name)
    if (-not $all) { throw 'No backups yet' }
    $pick = if ($Original) { $all[0] } else { $all[-1] }
    $saved = Read-Text (Join-Path $pick.FullName 'manifest.json') | ConvertFrom-Json
    foreach ($p in $saved.PSObject.Properties) {
        if ($DryRun) { "Would restore $($p.Value)"; continue }
        Copy-Item (Join-Path $pick.FullName $p.Name) $p.Value -Force
        "Restored $($p.Value)"
        if ($p.Name -eq 'komorebi') { Update-Komorebi $p.Value }
    }
    return
}

if (-not $Name) {
    for ($i = 0; $i -lt $names.Count; $i++) { "{0}. {1}" -f ($i + 1), $names[$i] }
    $n = 0
    if (-not [int]::TryParse((Read-Host 'Pick a number'), [ref]$n) -or $n -lt 1 -or $n -gt $names.Count) { return }
    $Name = $names[$n - 1]
}
if ($names -notcontains $Name) { throw "No theme '$Name'. Available: $($names -join ', ')" }

$theme = Read-Text (Join-Path $ThemeDir "$Name.json") | ConvertFrom-Json
$theme.name = $Name
$targets = Get-Targets

# Build everything first, so a broken theme changes nothing
$out = [ordered]@{}
foreach ($app in $Only) {
    $path = $targets[$app]
    if (-not $path -or -not (Test-Path $path)) { Write-Warning "$app config not found, skipped"; continue }
    $out[$app] = switch ($app) {
        'yasb' { New-YasbText $theme }
        'terminal' { New-TerminalText $theme $path }
        'komorebi' { New-KomorebiText $theme $path }
    }
}
if ($out.Count -eq 0) { throw 'Nothing to change' }
if ($DryRun) { $out.Keys | ForEach-Object { "Would update $($targets[$_])" }; return }

$backup = Join-Path $BackupRoot (Get-Date -Format 'yyyyMMdd-HHmmss-fff')
New-Item -ItemType Directory -Force $backup | Out-Null
$manifest = @{}
foreach ($app in $out.Keys) {
    Copy-Item $targets[$app] (Join-Path $backup $app)
    $manifest[$app] = $targets[$app]
}
[IO.File]::WriteAllText((Join-Path $backup 'manifest.json'), (ConvertTo-Json $manifest), $Utf8)

foreach ($app in $out.Keys) {
    [IO.File]::WriteAllText($targets[$app], $out[$app], $Utf8)
    "Updated $app"
    if ($app -eq 'komorebi') { Update-Komorebi $targets[$app] }
}
if ($theme.wallpaper) { Set-Wallpaper $theme.wallpaper }
"Theme: $Name"
