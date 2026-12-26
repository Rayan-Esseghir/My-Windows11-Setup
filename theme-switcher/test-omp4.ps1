param()

function Read-Text($path) { [IO.File]::ReadAllText($path, [Text.Encoding]::UTF8) }

# Load Dracula theme
$theme = Read-Text 'themes/dracula.json' | ConvertFrom-Json

Write-Host "=== Theme colors PSObject.Properties ===" -ForegroundColor White
foreach ($p in $theme.colors.PSObject.Properties) {
    Write-Host "  Name: '$($p.Name)' Value: $($p.Value)" -ForegroundColor Cyan
}

Write-Host "`n=== Check specific keys ===" -ForegroundColor White

# Test ContainsKey
$colorMap = @{
    'base'      = 'base'
    'crust'     = 'crust'
    'text'      = 'text'
}

Write-Host "Checking 'base':" -ForegroundColor White
Write-Host "  ContainsKey: $($colorMap.ContainsKey('base'))" -ForegroundColor Cyan
Write-Host "  base value: $($colorMap['base'])" -ForegroundColor Cyan

Write-Host "`nChecking 'base' from theme:" -ForegroundColor White
if ($colorMap.ContainsKey('base')) {
    Write-Host "  FOUND" -ForegroundColor Green
} else {
    Write-Host "  NOT FOUND" -ForegroundColor Red
}

# Now test with the actual theme keys
foreach ($key in $theme.colors.Keys) {
    Write-Host "Theme key: '$key'" -ForegroundColor White
    $hasKey = $colorMap.ContainsKey($key)
    Write-Host "  ContainsKey result: $hasKey" -ForegroundColor Cyan
    if ($hasKey) {
        Write-Host "  Mapped to: $($colorMap[$key])" -ForegroundColor Green
    }
}