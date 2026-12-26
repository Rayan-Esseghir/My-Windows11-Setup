param(
    [switch]$TestDracula
)

function Read-Text($path) { [IO.File]::ReadAllText($path, [Text.Encoding]::UTF8) }
function Set-Prop($obj, $prop, $value) { $obj | Add-Member -NotePropertyName $prop -NotePropertyValue $value -Force }

# Load Dracula theme
$theme = Read-Text 'themes/dracula.json' | ConvertFrom-Json
$theme.name = $theme.name

Write-Host "Testing Oh My Posh theme generation..."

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

Write-Host "Theme colors keys:" -ForegroundColor White
foreach ($k in $theme.colors.Keys) { Write-Host "  $k" -ForegroundColor Cyan }

Write-Host "`nColorMap keys:" -ForegroundColor White
foreach ($k in $colorMap.Keys) { Write-Host "  $k" -ForegroundColor Cyan }

Write-Host "`nMapping check:" -ForegroundColor White
foreach ($key in $theme.colors.Keys) {
    $mapped = $colorMap[$key]
    Write-Host "  Theme key '$key' -> Map value '$mapped'" -ForegroundColor $mapped ? 'Yellow' : 'Red'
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
    } else {
        $ompTheme.palette[$p] = '#1e1e2e'
    }
}