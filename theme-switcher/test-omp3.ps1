param(
    [switch]$TestDracula
)

function Read-Text($path) { [IO.File]::ReadAllText($path, [Text.Encoding]::UTF8) }
function Set-Prop($obj, $prop, $value) { $obj | Add-Member -NotePropertyName $prop -NotePropertyValue $value -Force }

# Load Dracula theme
$theme = Read-Text 'themes/dracula.json' | ConvertFrom-Json
$theme.name = $theme.name

Write-Host "=== Theme Colors ===" -ForegroundColor White
foreach ($p in $theme.colors.PSObject.Properties) {
    Write-Host "  $($p.Name) = $($p.Value)" -ForegroundColor Cyan
}

Write-Host "`n=== Color Mapping Test ===" -ForegroundColor White

# Color mapping - exact keys from theme
$colorMap = @{
    'base'      = 'base'
    'crust'     = 'crust'
    'text'      = 'text'
    'subtext0'  = 'subtext0'
    'surface0'  = 'surface0'
    'surface1'  = 'surface1'
    'overlay0'  = 'overlay0'
    'overlay2'  = 'overlay2'
    'blue'      = 'blue'
    'sapphire'  = 'sapphire'
    'lavender'  = 'lavender'
    'mauve'     = 'mauve'
    'green'     = 'green'
    'yellow'    = 'yellow'
    'peach'     = 'peach'
    'red'       = 'red'
    'maroon'    = 'maroon'
}

# Try mapping each theme color key
foreach ($themeKey in $theme.colors.Keys) {
    if ($colorMap.ContainsKey($themeKey)) {
        $mappedKey = $colorMap[$themeKey]
        Write-Host "  Theme '$themeKey' -> Mapped to '$mappedKey'" -ForegroundColor Yellow
    } else {
        Write-Host "  Theme '$themeKey' -> NOT in colorMap" -ForegroundColor Red
    }
}

# Build Oh My Posh theme palette using the mapped colors
$poshColors = @{}
foreach ($themeKey in $theme.colors.Keys) {
    if ($colorMap.ContainsKey($themeKey)) {
        $mappedKey = $colorMap[$themeKey]
        $poshColors[$mappedKey] = $theme.colors[$themeKey]
        Write-Host "  Set poshColors['$mappedKey'] = $($theme.colors[$themeKey])" -ForegroundColor Green
    }
}

Write-Host "`n=== poshColors contents ===" -ForegroundColor White
foreach ($k in @('base','crust','text','subtext0','surface0','surface1','overlay0','overlay2','blue','sapphire','lavender','mauve','green','yellow','peach','red','maroon')) {
    if ($poshColors[$k]) {
        Write-Host "  $k = $($poshColors[$k])" -ForegroundColor Cyan
    } else {
        Write-Host "  $k = <empty>" -ForegroundColor Red
    }
}

# Build Oh My Posh theme
$ompTheme = [ordered]@{
    name = $theme.name
    final_space = true
    palette = [ordered]@{}
}

$palOrder = @('base','crust','text','subtext0','surface0','surface1','overlay0','overlay2','blue','sapphire','lavender','mauve','green','yellow','peach','red','maroon')
foreach ($p in $palOrder) {
    if ($poshColors[$p]) {
        $ompTheme.palette[$p] = $poshColors[$p]
        Write-Host "  Set palette[$p] = $($poshColors[$p])" -ForegroundColor Green
    } else {
        $ompTheme.palette[$p] = '#1e1e2e'
        Write-Host "  Set palette[$p] = #1e1e2e (fallback)" -ForegroundColor Red
    }
}

$blocks = @()

# Left prompt block
$leftBlock = [ordered]@{
    type = 'prompt'
    alignment = 'left'
    newline = true
    segments = @()
}
$leftBlock.segments += @(
    [ordered]@{
        type = 'text'
        style = 'plain'
        foreground = 'p:lavender'
        template = '\u256d\u2500'
    }
)
$leftBlock.segments += @(
    [ordered]@{
        type = 'os'
        style = 'powerline'
        leading_powerline_symbol = '\ue0b6'
        powerline_symbol = '\ue0b4'
        foreground = 'p:crust'
        background = 'p:lavender'
        template = ' {{ .Icon }} '
    }
)
$leftBlock.segments += @(
    [ordered]@{
        type = 'path'
        style = 'powerline'
        powerline_symbol = '\ue0b4'
        foreground = 'p:crust'
        background = 'p:sapphire'
        properties = @{ style = 'folder'; home_icon = '\uf015 ~' }
        template = ' {{ .Path }} '
    }
)
$leftBlock.segments += @(
    [ordered]@{
        type = 'git'
        style = 'powerline'
        powerline_symbol = '\ue0b4'
        foreground = 'p:crust'
        background = 'p:green'
        properties = @{ fetch_status = $true }
        template = ' {{ .HEAD }}{{ if .BranchStatus }} {{ .BranchStatus }}{{ end }} '
    }
)
$leftBlock.segments += @(
    [ordered]@{
        type = 'executiontime'
        style = 'powerline'
        powerline_symbol = '\ue0b4'
        foreground = 'p:crust'
        background = 'p:peach'
        properties = @{ threshold = 0; style = 'austin'; always_enabled = $true }
        template = ' \uf252 {{ .FormattedMs }} '
    }
)
$blocks += $leftBlock

# Right prompt block (time)
$rightBlock = [ordered]@{
    type = 'prompt'
    alignment = 'right'
    segments = @(
        [ordered]@{
            type = 'time'
            style = 'diamond'
            leading_diamond = '\ue0b6'
            trailing_diamond = '\ue0b4'
            foreground = 'p:crust'
            background = 'p:pink'
            properties = @{ time_format = '15:04:05' }
            template = ' \uf017 {{ .CurrentDate | date .Format }} '
        }
    )
}
$blocks += $rightBlock

# Status block
$statusBlock = [ordered]@{
    type = 'prompt'
    alignment = 'left'
    newline = true
    segments = @()
}
$statusBlock.segments += @(
    [ordered]@{
        type = 'text'
        style = 'plain'
        foreground = 'p:lavender'
        template = '\u2570\u2500'
    }
)
$statusBlock.segments += @(
    [ordered]@{
        type = 'status'
        style = 'plain'
        foreground = 'p:mauve'
        foreground_templates = @('{{ if gt .Code 0 }}p:red{{ end }}')
        properties = @{ always_enabled = $true }
        template = '\u276f '
    }
)
$blocks += $statusBlock

$ompTheme.blocks = $blocks

$json = ConvertTo-Json $ompTheme -Depth 10
Write-Host "`n=== Generated Oh My Posh theme ===" -ForegroundColor Green
Write-Host $json -ForegroundColor Gray