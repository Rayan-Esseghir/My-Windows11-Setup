<#
  theme.ps1 - switch YASB 2, Windows Terminal, Komorebi, Oh My Posh, Fastfetch, Cava, and Flow Launcher themes.
  Usage:
    theme.ps1 [name]
    theme.ps1 -List
    theme.ps1 -ListYasbStyles
    theme.ps1 <name> -YasbStyle <pills|minimal|neon|compact|default>
    theme.ps1 -YasbStyle <style>          # swaps YASB style only on the current theme
    theme.ps1 -New <name> [-From mocha]
    theme.ps1 -Import <base16-name>
    theme.ps1 <name> -Only yasb,terminal,ohmyposh,fastfetch,cava,flowlauncher
    theme.ps1 <name> -DryRun
    theme.ps1 -Restore [-Original]
#>
param(
    [Parameter(Position = 0)][string]$Name,
    [switch]$List,
    [switch]$ListYasbStyles,
    [string]$YasbStyle,
    [string]$New,
    [string]$From = 'mocha',
    [string[]]$Only = @('yasb', 'terminal', 'komorebi', 'ohmyposh', 'fastfetch', 'cava', 'flowlauncher'),
    [switch]$DryRun,
    [switch]$Restore,
    [switch]$Original,
    [string]$Import
)
$ErrorActionPreference = 'Stop'

$AllApps = @('yasb', 'terminal', 'komorebi', 'ohmyposh', 'fastfetch', 'cava', 'flowlauncher')
$Only = @($Only -split ',' | ForEach-Object { $_.Trim().ToLower() } | Where-Object { $_ })
$bad = $Only | Where-Object { $AllApps -notcontains $_ }
if ($bad) { throw "Unknown app in -Only: $bad. Valid: $($AllApps -join ', ')" }

$ThemeDir    = Join-Path $PSScriptRoot 'themes'
$TemplateDir = Join-Path $PSScriptRoot 'templates'
$BackupRoot  = Join-Path $PSScriptRoot 'backups'
$CurrentFile = Join-Path $PSScriptRoot '.current'
$Utf8        = New-Object System.Text.UTF8Encoding($false)

function Read-Text($path) { [IO.File]::ReadAllText($path, [Text.Encoding]::UTF8) }
function Set-Prop($obj, $prop, $value) { $obj | Add-Member -NotePropertyName $prop -NotePropertyValue $value -Force }

function Get-ColorMap($theme) {
    $map = @{}
    $theme.colors.PSObject.Properties | ForEach-Object { $map[$_.Name] = $_.Value }
    $fallback = @{ hover = 'surface0'; hover_border = 'surface1'; alert_text = 'yellow'; pink = 'mauve' }
    foreach ($k in $fallback.Keys) {
        if (-not $map[$k]) { $map[$k] = $map[$fallback[$k]] }
    }
    $map
}

function Get-YasbStyleNames {
    $styles = @()
    if (Test-Path (Join-Path $TemplateDir 'styles.css')) { $styles += 'default' }
    Get-ChildItem $TemplateDir -Filter 'styles-*.css' -ErrorAction SilentlyContinue | ForEach-Object {
        $styles += ($_.BaseName -replace '^styles-', '')
    }
    $styles
}

function Get-FlowLauncherThemesDir($settingsPath) {
    $dir = Split-Path $settingsPath -Parent
    if ((Split-Path $dir -Leaf) -eq 'Settings') {
        return Join-Path (Split-Path $dir -Parent) 'Themes'
    }
    return Join-Path $dir 'Themes'
}

function Get-FlowLauncherState {
    $procs = @(Get-Process -Name 'Flow.Launcher' -ErrorAction SilentlyContinue)
    $wasRunning = $procs.Count -gt 0
    $exe = $null
    if ($wasRunning -and $procs[0].Path) {
        $p = $procs[0].Path
        # Prefer Squirrel root stub over app-x.y.z\Flow.Launcher.exe when present
        $parent = Split-Path (Split-Path $p -Parent) -Parent
        $stub = Join-Path $parent 'Flow.Launcher.exe'
        $exe = if (Test-Path $stub) { $stub } else { $p }
    } elseif ($env:LOCALAPPDATA) {
        $exe = @(
            (Join-Path $env:LOCALAPPDATA 'FlowLauncher\Flow.Launcher.exe'),
            (Join-Path $env:LOCALAPPDATA 'Programs\FlowLauncher\Flow.Launcher.exe')
        ) | Where-Object { Test-Path $_ } | Select-Object -First 1
    }
    @{ WasRunning = $wasRunning; Exe = $exe }
}

function Stop-FlowLauncher {
    Get-Process -Name 'Flow.Launcher' -ErrorAction SilentlyContinue | Stop-Process -Force
    $deadline = (Get-Date).AddSeconds(4)
    while ((Get-Process -Name 'Flow.Launcher' -ErrorAction SilentlyContinue) -and (Get-Date) -lt $deadline) {
        Start-Sleep -Milliseconds 100
    }
}

function Get-Targets {
    $yasb = if ($env:YASB_CONFIG_HOME) { $env:YASB_CONFIG_HOME } else { Join-Path $HOME '.config\yasb' }
    $komo = if ($env:KOMOREBI_CONFIG_HOME) { $env:KOMOREBI_CONFIG_HOME } else { $HOME }
    $t = @{
        yasb      = Join-Path $yasb 'styles.css'
        komorebi  = Join-Path $komo 'komorebi.json'
        ohmyposh  = Join-Path $HOME '.config\oh-my-posh\catppuccin_mocha.omp.json'
        fastfetch = Join-Path $HOME '.config\fastfetch\config.jsonc'
        cava      = Join-Path $HOME '.config\cava\config'
    }
    if ($env:LOCALAPPDATA) {
        $t.terminal = @(
            'Packages/Microsoft.WindowsTerminal_8wekyb3d8bbwe/LocalState/settings.json',
            'Packages/Microsoft.WindowsTerminalPreview_8wekyb3d8bbwe/LocalState/settings.json',
            'Microsoft/Windows Terminal/settings.json'
        ) | ForEach-Object { Join-Path $env:LOCALAPPDATA $_ } | Where-Object { Test-Path $_ } | Select-Object -First 1
    }

    $flProc = Get-Process -Name 'Flow.Launcher' -ErrorAction SilentlyContinue | Select-Object -First 1
    $flCandidates = @()
    if ($flProc -and $flProc.Path) {
        $procDir = Split-Path $flProc.Path -Parent
        $procParent = Split-Path $procDir -Parent
        $flCandidates += (Join-Path $procDir 'UserData\Settings\Settings.json')
        $flCandidates += (Join-Path $procParent 'UserData\Settings\Settings.json')
    }
    if ($env:APPDATA) {
        $flCandidates += (Join-Path $env:APPDATA 'FlowLauncher\Settings\Settings.json')
        $flCandidates += (Join-Path $env:APPDATA 'FlowLauncher\Settings.json')
    }
    if ($env:LOCALAPPDATA) {
        $flCandidates += (Join-Path $env:LOCALAPPDATA 'FlowLauncher\UserData\Settings\Settings.json')
    }
    $t.flowlauncher = $flCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1

    $t
}

function Update-Komorebi($path) {
    if (Get-Command komorebic -ErrorAction SilentlyContinue) {
        komorebic replace-configuration $path
        if ($LASTEXITCODE -ne 0) { Write-Warning 'komorebic could not load the config (is Komorebi running?)' }
    }
}

# --- App Generators ---

function New-YasbText($theme, $styleOverride) {
    $file = $null
    if ($styleOverride) {
        $s = $styleOverride.Trim().ToLower()
        $candidate = if ($s -eq 'default') { Join-Path $TemplateDir 'styles.css' } else { Join-Path $TemplateDir "styles-$s.css" }
        if (-not (Test-Path $candidate)) {
            throw "YASB style '$styleOverride' not found. Available: $((Get-YasbStyleNames) -join ', ')"
        }
        $file = $candidate
    } else {
        $own = Join-Path $ThemeDir "$($theme.name)\styles.css"
        if (Test-Path $own) {
            $file = $own
        } elseif ($theme.PSObject.Properties['yasb'] -and $theme.yasb -and $theme.yasb.PSObject.Properties['style'] -and $theme.yasb.style -and $theme.yasb.style -ne 'default') {
            $candidate = Join-Path $TemplateDir "styles-$($theme.yasb.style.ToLower()).css"
            if (Test-Path $candidate) {
                $file = $candidate
            } else {
                Write-Warning "YASB style '$($theme.yasb.style)' not found in templates/, falling back to styles.css"
                $file = Join-Path $TemplateDir 'styles.css'
            }
        } else {
            $file = Join-Path $TemplateDir 'styles.css'
        }
    }

    $css = Read-Text $file
    $colors = Get-ColorMap $theme

    foreach ($k in $colors.Keys) {
        $hex = $colors[$k]
        if ($hex -notmatch '^#[0-9a-fA-F]{6}$') { throw "Color '$k' must look like #1e1e2e, got '$hex'" }
        $rgb = (1, 3, 5 | ForEach-Object { [Convert]::ToInt32($hex.Substring($_, 2), 16) }) -join ', '
        $css = $css.Replace("{{$k}}", $hex).Replace("{{${k}_rgb}}", $rgb)
    }

    if ($theme.PSObject.Properties['yasb'] -and $theme.yasb) {
        if ($theme.yasb.PSObject.Properties['font'] -and $theme.yasb.font) {
            $css = $css -replace 'font-family:\s*"JetBrainsMono NFP"', "font-family: `"$($theme.yasb.font)`""
        }
        if ($theme.yasb.PSObject.Properties['font_size'] -and $theme.yasb.font_size) {
            $css = [regex]::Replace($css, '(\*\s*\{[^}]*font-size:\s*)\d+px', "`${1}$($theme.yasb.font_size)px")
        }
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

function New-OhMyPoshText($theme) {
    $poshColors = Get-ColorMap $theme
    $palette = [ordered]@{}
    $palOrder = @(
        'base','crust','text','subtext0','surface0','surface1','overlay0','overlay2',
        'blue','sapphire','lavender','mauve','pink','green','yellow','peach','red','maroon'
    )
    foreach ($p in $palOrder) {
        $palette[$p] = if ($poshColors[$p]) { $poshColors[$p] } else { '#1e1e2e' }
    }

    $topCorner    = "$([char]0x256d)$([char]0x2500)"
    $bottomCorner = "$([char]0x2570)$([char]0x2500)"
    $plLeft       = "$([char]0xe0b6)"
    $plRight      = "$([char]0xe0b4)"
    $homeIcon     = "$([char]0xf015) ~"
    $timerIcon    = "$([char]0xf252)"
    $clockIcon    = "$([char]0xf017)"
    $promptArrow  = "$([char]0x276f) "

    $ompTheme = [ordered]@{
        '$schema'   = 'https://raw.githubusercontent.com/JanDeDobbeleer/oh-my-posh/main/themes/schema.json'
        version     = 3
        final_space = $true
        palette     = $palette
        blocks      = @(
            [ordered]@{
                type      = 'prompt'
                alignment = 'left'
                newline   = $true
                segments  = @(
                    [ordered]@{ type = 'text'; style = 'plain'; foreground = 'p:lavender'; template = $topCorner },
                    [ordered]@{
                        type = 'os'; style = 'powerline'
                        leading_powerline_symbol = $plLeft; powerline_symbol = $plRight
                        foreground = 'p:crust'; background = 'p:lavender'
                        template = ' {{ .Icon }} '
                    },
                    [ordered]@{
                        type = 'path'; style = 'powerline'; powerline_symbol = $plRight
                        foreground = 'p:crust'; background = 'p:sapphire'
                        properties = [ordered]@{ style = 'folder'; home_icon = $homeIcon }
                        template = ' {{ .Path }} '
                    },
                    [ordered]@{
                        type = 'git'; style = 'powerline'; powerline_symbol = $plRight
                        foreground = 'p:crust'; background = 'p:green'
                        properties = [ordered]@{ fetch_status = $true }
                        template = ' {{ .HEAD }}{{ if .BranchStatus }} {{ .BranchStatus }}{{ end }} '
                    },
                    [ordered]@{
                        type = 'executiontime'; style = 'powerline'; powerline_symbol = $plRight
                        foreground = 'p:crust'; background = 'p:peach'
                        properties = [ordered]@{ threshold = 0; style = 'austin'; always_enabled = $true }
                        template = " $timerIcon {{ .FormattedMs }} "
                    }
                )
            },
            [ordered]@{
                type      = 'prompt'
                alignment = 'right'
                segments  = @(
                    [ordered]@{
                        type = 'time'; style = 'diamond'
                        leading_diamond = $plLeft; trailing_diamond = $plRight
                        foreground = 'p:crust'; background = 'p:pink'
                        properties = [ordered]@{ time_format = '15:04:05' }
                        template = " $clockIcon {{ .CurrentDate | date .Format }} "
                    }
                )
            },
            [ordered]@{
                type      = 'prompt'
                alignment = 'left'
                newline   = $true
                segments  = @(
                    [ordered]@{ type = 'text'; style = 'plain'; foreground = 'p:lavender'; template = $bottomCorner },
                    [ordered]@{
                        type = 'status'; style = 'plain'; foreground = 'p:mauve'
                        foreground_templates = @('{{ if gt .Code 0 }}p:red{{ end }}')
                        properties = [ordered]@{ always_enabled = $true }
                        template = $promptArrow
                    }
                )
            }
        )
    }

    ConvertTo-Json $ompTheme -Depth 10
}

function New-FastfetchText($theme, $path) {
    $json = Read-Text $path | ConvertFrom-Json
    $c = Get-ColorMap $theme
    $logoColors = [ordered]@{
        '1' = $c.text
        '2' = $c.maroon
        '3' = $c.mauve
        '4' = $c.subtext0
        '5' = $c.yellow
        '6' = $c.green
        '7' = $c.sapphire
        '8' = $c.lavender
        '9' = $c.blue
    }
    if ($json.logo) {
        Set-Prop $json.logo 'color' ([pscustomobject]$logoColors)
    }
    ConvertTo-Json $json -Depth 32
}

function New-CavaText($theme, $path) {
    $text = Read-Text $path
    $c = Get-ColorMap $theme
    $replacements = [ordered]@{
        'background'       = $c.base
        'gradient_color_1' = $c.green
        'gradient_color_2' = $c.sapphire
        'gradient_color_3' = $c.blue
        'gradient_color_4' = $c.lavender
        'gradient_color_5' = $c.mauve
        'gradient_color_6' = $c.maroon
        'gradient_color_7' = $c.peach
        'gradient_color_8' = $c.red
    }
    foreach ($k in $replacements.Keys) {
        $text = [regex]::Replace($text, "(?m)^(\s*$k\s*=\s*)'#[0-9a-fA-F]{6}'", "`${1}'$($replacements[$k])'")
    }
    $text
}

function New-FlowLauncherXaml($theme) {
    $c = Get-ColorMap $theme
    @"
<ResourceDictionary
    xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
    xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
    xmlns:system="clr-namespace:System;assembly=mscorlib">
    <ResourceDictionary.MergedDictionaries>
        <ResourceDictionary Source="pack://application:,,,/Themes/Win11Light.xaml" />
    </ResourceDictionary.MergedDictionaries>
    <system:Boolean x:Key="ThemeBlurEnabled">True</system:Boolean>
    <system:String x:Key="SystemBG">Auto</system:String>
    <Color x:Key="LightBG">$($c.crust)</Color>
    <Color x:Key="DarkBG">$($c.crust)</Color>
    <Style x:Key="ItemBulletSelectedStyle" BasedOn="{StaticResource ItemBulletSelectedStyle}" TargetType="{x:Type Border}">
        <Setter Property="Background" Value="$($c.mauve)" />
    </Style>
    <Style x:Key="ItemGlyph" BasedOn="{StaticResource ItemGlyph}" TargetType="{x:Type TextBlock}">
        <Setter Property="Foreground" Value="$($c.subtext0)" />
    </Style>
    <Style x:Key="QueryBoxStyle" BasedOn="{StaticResource QueryBoxStyle}" TargetType="{x:Type TextBox}">
        <Setter Property="Foreground" Value="$($c.text)" />
        <Setter Property="CaretBrush" Value="$($c.text)" />
        <Setter Property="SelectionBrush" Value="$($c.surface1)" />
    </Style>
    <Style x:Key="QuerySuggestionBoxStyle" BasedOn="{StaticResource QuerySuggestionBoxStyle}" TargetType="{x:Type TextBox}">
        <Setter Property="Foreground" Value="$($c.subtext0)" />
    </Style>
    <Style x:Key="WindowBorderStyle" BasedOn="{StaticResource WindowBorderStyle}" TargetType="{x:Type Border}">
        <Setter Property="BorderBrush" Value="$($c.surface0)" />
        <Setter Property="Background" Value="$($c.crust)" />
    </Style>
    <Style x:Key="ItemTitleStyle" BasedOn="{StaticResource ItemTitleStyle}" TargetType="{x:Type TextBlock}">
        <Setter Property="Foreground" Value="$($c.text)" />
    </Style>
    <Style x:Key="ItemSubTitleStyle" BasedOn="{StaticResource ItemSubTitleStyle}" TargetType="{x:Type TextBlock}">
        <Setter Property="Foreground" Value="$($c.subtext0)" />
    </Style>
    <Style x:Key="SeparatorStyle" BasedOn="{StaticResource SeparatorStyle}" TargetType="{x:Type Rectangle}">
        <Setter Property="Fill" Value="$($c.surface1)" />
    </Style>
    <Style x:Key="ItemTitleSelectedStyle" BasedOn="{StaticResource ItemTitleSelectedStyle}" TargetType="{x:Type TextBlock}">
        <Setter Property="Foreground" Value="$($c.text)" />
    </Style>
    <Style x:Key="ItemSubTitleSelectedStyle" BasedOn="{StaticResource ItemSubTitleSelectedStyle}" TargetType="{x:Type TextBlock}">
        <Setter Property="Foreground" Value="$($c.subtext0)" />
    </Style>
    <SolidColorBrush x:Key="ItemSelectedBackgroundColor">$($c.surface0)</SolidColorBrush>
    <Style x:Key="ThumbStyle" BasedOn="{StaticResource ThumbStyle}" TargetType="{x:Type Thumb}">
        <Setter Property="Template">
            <Setter.Value>
                <ControlTemplate TargetType="{x:Type Thumb}">
                    <Border Background="$($c.surface0)" BorderBrush="Transparent" BorderThickness="0" CornerRadius="2" DockPanel.Dock="Right" />
                </ControlTemplate>
            </Setter.Value>
        </Setter>
    </Style>
    <Style x:Key="SearchIconStyle" BasedOn="{StaticResource SearchIconStyle}" TargetType="{x:Type Path}">
        <Setter Property="Fill" Value="$($c.overlay2)" />
    </Style>
    <Style x:Key="SearchIconPosition" BasedOn="{StaticResource SearchIconPosition}" TargetType="{x:Type Canvas}">
        <Setter Property="Background" Value="$($c.crust)" />
    </Style>
    <Style x:Key="ItemHotkeyStyle" TargetType="{x:Type TextBlock}">
        <Setter Property="Foreground" Value="$($c.overlay0)" />
    </Style>
    <Style x:Key="ItemHotkeySelectedStyle" TargetType="{x:Type TextBlock}">
        <Setter Property="Foreground" Value="$($c.mauve)" />
    </Style>
    <Style x:Key="ItemGlyphSelectedStyle" BasedOn="{StaticResource ItemGlyphSelectedStyle}" TargetType="{x:Type TextBlock}">
        <Setter Property="Foreground" Value="$($c.text)" />
    </Style>
    <Style x:Key="ClockBox" BasedOn="{StaticResource ClockBox}" TargetType="{x:Type TextBlock}">
        <Setter Property="Foreground" Value="$($c.subtext0)" />
    </Style>
    <Style x:Key="DateBox" BasedOn="{StaticResource DateBox}" TargetType="{x:Type TextBlock}">
        <Setter Property="Foreground" Value="$($c.subtext0)" />
    </Style>
    <Style x:Key="PreviewBorderStyle" BasedOn="{StaticResource PreviewBorderStyle}" TargetType="{x:Type Border}">
        <Setter Property="BorderBrush" Value="$($c.crust)" />
    </Style>
    <Style x:Key="PreviewItemTitleStyle" BasedOn="{StaticResource PreviewItemTitleStyle}" TargetType="{x:Type TextBlock}">
        <Setter Property="Foreground" Value="$($c.blue)" />
    </Style>
    <Style x:Key="PreviewItemSubTitleStyle" BasedOn="{StaticResource PreviewItemSubTitleStyle}" TargetType="{x:Type TextBlock}">
        <Setter Property="Foreground" Value="$($c.surface1)" />
    </Style>
    <Style x:Key="PreviewGlyph" BasedOn="{StaticResource PreviewGlyph}" TargetType="{x:Type TextBlock}">
        <Setter Property="Foreground" Value="$($c.blue)" />
    </Style>
</ResourceDictionary>
"@
}

function New-FlowLauncherText($theme, $path) {
    $json = Read-Text $path | ConvertFrom-Json
    Set-Prop $json 'Theme' "ThemeSwitcher-$($theme.name)"
    ConvertTo-Json $json -Depth 32
}

# --- Wallpaper Helper ---

function Set-Wallpaper($theme) {
    $target = $theme.wallpaper
    if (-not $target) {
        $autoDir = Join-Path $ThemeDir "$($theme.name)\wallpapers"
        if (Test-Path $autoDir -PathType Container) { $target = $autoDir }
    }
    if (-not $target) { return }

    $target = [Environment]::ExpandEnvironmentVariables($target)
    if (-not (Test-Path $target)) { Write-Warning "Wallpaper not found: $target"; return }

    if (Test-Path $target -PathType Container) {
        $imgs = @(Get-ChildItem $target -File | Where-Object { $_.Extension -match '^\.(jpg|jpeg|png|bmp|webp)$' })
        if ($imgs.Count -eq 0) { Write-Warning "No images found in wallpaper folder: $target"; return }
        $target = ($imgs | Get-Random).FullName
    }

    Add-Type -Namespace Win32 -Name Wall -MemberDefinition '[DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern bool SystemParametersInfo(int a, int b, string c, int d);'
    [void][Win32.Wall]::SystemParametersInfo(20, 0, (Resolve-Path $target).Path, 3)
    "Wallpaper: $(Split-Path $target -Leaf)"
}

# --- fzf Picker ---

function Format-Swatch($hex) {
    if ($hex -notmatch '^#([0-9a-fA-F]{2})([0-9a-fA-F]{2})([0-9a-fA-F]{2})$') { return '  ' }
    $r = [Convert]::ToInt32($Matches[1], 16)
    $g = [Convert]::ToInt32($Matches[2], 16)
    $b = [Convert]::ToInt32($Matches[3], 16)
    $esc = [char]27
    "$esc[38;2;${r};${g};${b}m$([char]0x2588)$([char]0x2588)$esc[0m"
}

function Select-ThemeInteractive($names) {
    $current = if (Test-Path $CurrentFile) { (Read-Text $CurrentFile).Trim() } else { '' }

    if (Get-Command fzf -ErrorAction SilentlyContinue) {
        $lines = foreach ($n in $names) {
            $t = Read-Text (Join-Path $ThemeDir "$n.json") | ConvertFrom-Json
            $c = $t.colors
            $swatches = (@($c.base, $c.blue, $c.mauve, $c.green, $c.peach, $c.red) | ForEach-Object { Format-Swatch $_ }) -join ' '
            $mark = if ($n -eq $current) { '  * current' } else { '' }
            "{0,-22} {1}{2}" -f $n, $swatches, $mark
        }
        $picked = $lines | fzf --ansi --height=55% --reverse --border --prompt='Theme > ' --header='Select a theme (Esc to cancel)'
        if (-not $picked) { return $null }
        return ($picked.Trim() -split '\s+')[0]
    }

    for ($i = 0; $i -lt $names.Count; $i++) {
        $mark = if ($names[$i] -eq $current) { ' *' } else { '' }
        "{0}. {1}{2}" -f ($i + 1), $names[$i], $mark
    }
    $n = 0
    if (-not [int]::TryParse((Read-Host 'Pick a number'), [ref]$n) -or $n -lt 1 -or $n -gt $names.Count) { return $null }
    $names[$n - 1]
}

# --- Main ---

$names = @(Get-ChildItem $ThemeDir -Filter *.json | ForEach-Object { $_.BaseName })

if ($List) { $names; return }
if ($ListYasbStyles) { Get-YasbStyleNames; return }

if ($New) {
    if ($New -notmatch '^[\w-]+$') { throw 'Use only letters, numbers, - and _ in theme names' }
    $dest = Join-Path $ThemeDir "$New.json"
    if (Test-Path $dest) { throw "$New already exists" }
    $theme = Read-Text (Join-Path $ThemeDir "$From.json") | ConvertFrom-Json
    $theme.name = $New
    $theme.terminal.scheme = $New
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
        if ($null -eq $pal[$slot]) { $missing += $slot }
    }
    if ($pal.Count -eq 0) { throw "No palette slots found in $Import.yaml" }
    if ($missing) { throw "Scheme '$Import' is missing color slots: $($missing -join ', ')" }

    $yamlName = $Import
    foreach ($l in ([regex]::Split($text, '\r?\n'))) {
        if ($l -match '^name:\s*"(.*)"') { $yamlName = $Matches[1]; break }
    }

    $colors = [ordered]@{
        base     = $pal['BASE00']; crust    = $pal['BASE01']
        text     = $pal['BASE05']; subtext0 = $pal['BASE04']
        surface0 = $pal['BASE02']; surface1 = $pal['BASE03']
        overlay0 = $pal['BASE03']; overlay2 = $pal['BASE04']
        blue     = $pal['BASE0D']; sapphire = $pal['BASE0C']
        lavender = $pal['BASE07']; mauve    = $pal['BASE0E']
        green    = $pal['BASE0B']; yellow   = $pal['BASE0A']
        peach    = $pal['BASE09']; red      = $pal['BASE08']
        maroon   = $pal['BASE0F']
    }
    $komoColours = [ordered]@{}
    foreach ($k in $pal.Keys) { $komoColours["base_$($k.Substring(4).ToLower())"] = $pal[$k] }

    $theme = [ordered]@{
        name      = $Import
        colors    = $colors
        terminal  = [ordered]@{ scheme = $yamlName; opacity = 65; acrylic = $true }
        komorebi  = [ordered]@{ palette = 'Custom'; colours = $komoColours; accent = 'Base0D' }
        wallpaper = $null
    }

    if ($DryRun) { "Would import $Import from tinted-theming/schemes -> $destPath"; return }
    [IO.File]::WriteAllText($destPath, (ConvertTo-Json $theme -Depth 10), $Utf8)
    "Imported $Import from tinted-theming/schemes -> $destPath"
    return
}

if ($Restore) {
    $all = @(Get-ChildItem $BackupRoot -Directory -ErrorAction SilentlyContinue | Sort-Object Name)
    if (-not $all) { throw 'No backups yet' }
    $pick = if ($Original) { $all[0] } else { $all[-1] }
    $saved = Read-Text (Join-Path $pick.FullName 'manifest.json') | ConvertFrom-Json

    $flState = $null
    $needsFlRestart = $false
    if ($saved.PSObject.Properties['flowlauncher'] -and -not $DryRun) {
        $flState = Get-FlowLauncherState
        if ($flState.WasRunning) {
            Stop-FlowLauncher
            $needsFlRestart = $true
        }
    }

    foreach ($p in $saved.PSObject.Properties) {
        if ($DryRun) { "Would restore $($p.Value)"; continue }
        Copy-Item (Join-Path $pick.FullName $p.Name) $p.Value -Force
        "Restored $($p.Value)"
        if ($p.Name -eq 'komorebi') { Update-Komorebi $p.Value }
    }

    if ($needsFlRestart -and $flState.Exe) {
        Start-Process -FilePath $flState.Exe
        'Restarted Flow Launcher'
    }
    return
}

# Allow: .\theme.ps1 -YasbStyle pills (switches only YASB style on current theme)
if (-not $Name -and $YasbStyle) {
    $Name = if (Test-Path $CurrentFile) { (Read-Text $CurrentFile).Trim() } else { 'default' }
    if (-not $PSBoundParameters.ContainsKey('Only')) { $Only = @('yasb') }
}

if (-not $Name) {
    $Name = Select-ThemeInteractive $names
    if (-not $Name) { return }
}
if ($names -notcontains $Name) { throw "No theme '$Name'. Available: $($names -join ', ')" }

$theme = Read-Text (Join-Path $ThemeDir "$Name.json") | ConvertFrom-Json
$theme.name = $Name
$targets = Get-Targets

# Build everything first so a broken theme changes nothing
$out = [ordered]@{}
foreach ($app in $Only) {
    $path = $targets[$app]
    if (-not $path -or -not (Test-Path $path)) { Write-Warning "$app config not found, skipped"; continue }
    $out[$app] = switch ($app) {
        'yasb'         { New-YasbText $theme $YasbStyle }
        'terminal'     { New-TerminalText $theme $path }
        'komorebi'     { New-KomorebiText $theme $path }
        'ohmyposh'     { New-OhMyPoshText $theme }
        'fastfetch'    { New-FastfetchText $theme $path }
        'cava'         { New-CavaText $theme $path }
        'flowlauncher' { New-FlowLauncherText $theme $path }
    }
}
if ($out.Count -eq 0) { throw 'Nothing to change' }
if ($DryRun) { $out.Keys | ForEach-Object { "Would update $($targets[$_])" }; return }

# Backup current live configs before writing
$backup = Join-Path $BackupRoot (Get-Date -Format 'yyyyMMdd-HHmmss-fff')
New-Item -ItemType Directory -Force $backup | Out-Null
$manifest = @{}
foreach ($app in $out.Keys) {
    Copy-Item $targets[$app] (Join-Path $backup $app)
    $manifest[$app] = $targets[$app]
}
if ($out.Contains('flowlauncher')) {
    $curFl = Read-Text $targets['flowlauncher'] | ConvertFrom-Json
    $flThemesDir = Get-FlowLauncherThemesDir $targets['flowlauncher']
    if ($curFl.Theme -and $curFl.Theme -like 'ThemeSwitcher*') {
        $oldXaml = Join-Path $flThemesDir "$($curFl.Theme).xaml"
        if (Test-Path $oldXaml) {
            Copy-Item $oldXaml (Join-Path $backup 'flowlauncher_theme')
            $manifest['flowlauncher_theme'] = $oldXaml
        }
    }
}
[IO.File]::WriteAllText((Join-Path $backup 'manifest.json'), (ConvertTo-Json $manifest), $Utf8)

# Write generated configs
foreach ($app in $out.Keys) {
    if ($app -eq 'flowlauncher') {
        $flState = Get-FlowLauncherState
        if ($flState.WasRunning) { Stop-FlowLauncher }

        $flThemesDir = Get-FlowLauncherThemesDir $targets['flowlauncher']
        New-Item -ItemType Directory -Force $flThemesDir | Out-Null
        Get-ChildItem $flThemesDir -Filter 'ThemeSwitcher*.xaml' -ErrorAction SilentlyContinue | Remove-Item -Force

        $flThemeName = "ThemeSwitcher-$($theme.name)"
        [IO.File]::WriteAllText((Join-Path $flThemesDir "$flThemeName.xaml"), (New-FlowLauncherXaml $theme), $Utf8)
        [IO.File]::WriteAllText($targets['flowlauncher'], $out['flowlauncher'], $Utf8)

        if ($flState.WasRunning -and $flState.Exe) {
            Start-Process -FilePath $flState.Exe
            "Updated flowlauncher ($flThemeName, restarted)"
        } else {
            "Updated flowlauncher ($flThemeName - start Flow Launcher to see it)"
        }
        continue
    }

    [IO.File]::WriteAllText($targets[$app], $out[$app], $Utf8)
    "Updated $app"
    if ($app -eq 'komorebi') { Update-Komorebi $targets[$app] }
}

if ($Only.Count -gt 1 -or -not $YasbStyle) {
    Set-Wallpaper $theme
    [IO.File]::WriteAllText($CurrentFile, $Name, $Utf8)
}
"Theme: $Name"