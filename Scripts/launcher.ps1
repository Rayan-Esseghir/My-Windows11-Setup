param(
    [string]$ScriptsDir = $PSScriptRoot
)

if ([string]::IsNullOrWhiteSpace($ScriptsDir)) { $ScriptsDir = (Get-Location).Path }

$esc = [char]27
$reset = "$esc[0m"
$mauve    = "$esc[38;2;203;166;247m"
$teal     = "$esc[38;2;148;226;213m"
$sapphire = "$esc[38;2;116;199;236m"
$peach    = "$esc[38;2;250;179;135m"
$text     = "$esc[38;2;205;214;244m"
$subtext  = "$esc[38;2;166;173;200m"
$dim      = "$esc[38;2;88;91;112m"
$selBg    = "$esc[48;2;49;50;68m"

$descriptions = @{
    "clock.ps1"    = "Oversized digital clock, Pomodoro, stopwatch, countdown & world time"
    "aquarium.ps1" = "Animated ASCII aquarium with feeding, bubbles & color themes"
    "donut.ps1"    = "3D spinning ASCII torus with variable speed & Catppuccin colors"
    "life.ps1"     = "Conway's Game of Life with glider guns, pulsars & interactive drawing"
    "sysmon.ps1"   = "Live CPU, RAM, disk & network sparkline monitor"
    "weather.ps1"  = "Current conditions & 3-day forecast with ASCII weather art"
    "typing.ps1"   = "Terminal typing speed & accuracy test with personal best tracking"
    "snake.ps1"    = "Classic terminal Snake game with persistent high score"
    "matrix.ps1"   = "Digital rain screensaver"
    "pipes.ps1"    = "3D box-drawing pipes screensaver"
}

function Get-ScriptList([string]$dir) {
    $selfName = [System.IO.Path]::GetFileName($PSCommandPath)
    return @(Get-ChildItem -Path $dir -Filter "*.ps1" -File |
        Where-Object { $_.Name -ne $selfName } |
        Sort-Object Name)
}

[int]$selIdx = 0
$scripts = Get-ScriptList $ScriptsDir

[Console]::Write("$esc[?25l$esc[2J")
try {
    while ($true) {
        [int]$w = [Math]::Max(44, [int]$Host.UI.RawUI.WindowSize.Width)
        [int]$h = [Math]::Max(14, [int]$Host.UI.RawUI.WindowSize.Height)
        [int]$boxW = [Math]::Min(76, $w - 4)
        [int]$left = [Math]::Max(2, [int](($w - $boxW) / 2))
        [int]$top  = 2

        $sb = New-Object System.Text.StringBuilder
        [void]$sb.Append("$esc[$top;${left}H$esc[2K$mauve TERMINAL SCRIPTS LAUNCHER   $dim($ScriptsDir)$reset")
        [void]$sb.Append("$esc[$($top + 1);${left}H$esc[2K$dim" + ("-" * $boxW) + "$reset")

        if ($scripts.Count -eq 0) {
            [void]$sb.Append("$esc[$($top + 3);${left}H$esc[2K$peach No other .ps1 scripts found in $ScriptsDir$reset")
        } else {
            $selIdx = [Math]::Max(0, [Math]::Min($scripts.Count - 1, $selIdx))
            [int]$maxVisible = [Math]::Max(5, $h - 7)
            [int]$scrollTop = 0
            if ($selIdx -ge $maxVisible) { $scrollTop = $selIdx - $maxVisible + 1 }

            for ($vi = 0; $vi -lt $maxVisible; $vi++) {
                [int]$idx = $scrollTop + $vi
                [int]$row = $top + 2 + $vi
                [void]$sb.Append("$esc[$row;${left}H$esc[2K")
                if ($idx -lt $scripts.Count) {
                    $file = $scripts[$idx]
                    $desc = if ($descriptions.ContainsKey($file.Name)) { $descriptions[$file.Name] } else { "PowerShell script ($([Math]::Round($file.Length / 1KB, 1)) KB)" }
                    [int]$maxDesc = [Math]::Max(10, $boxW - 22)
                    if ($desc.Length -gt $maxDesc) { $desc = $desc.Substring(0, $maxDesc - 3) + "..." }

                    if ($idx -eq $selIdx) {
                        $lineText = " > $($file.Name.PadRight(15)) $desc"
                        [void]$sb.Append("$selBg$teal$($lineText.PadRight($boxW))$reset")
                    } else {
                        [void]$sb.Append("   $text$($file.Name.PadRight(15)) $subtext$desc$reset")
                    }
                }
            }
        }

        [int]$footRow = $h - 2
        [void]$sb.Append("$esc[$footRow;${left}H$esc[2K$dim" + ("-" * $boxW) + "$reset")
        [void]$sb.Append("$esc[$($footRow + 1);${left}H$esc[2K$dim [Up/Down] Select   [Enter] Launch   [U] Unblock All   [R] Refresh   [Q] Quit$reset")
        [Console]::Write($sb.ToString())

        $k = [Console]::ReadKey($true)
        switch ($k.Key) {
            'Q'         { return }
            'Escape'    { return }
            'UpArrow'   { if ($scripts.Count -gt 0) { $selIdx = ($selIdx - 1 + $scripts.Count) % $scripts.Count } }
            'K'         { if ($scripts.Count -gt 0) { $selIdx = ($selIdx - 1 + $scripts.Count) % $scripts.Count } }
            'DownArrow' { if ($scripts.Count -gt 0) { $selIdx = ($selIdx + 1) % $scripts.Count } }
            'J'         { if ($scripts.Count -gt 0) { $selIdx = ($selIdx + 1) % $scripts.Count } }
            'R'         { $scripts = Get-ScriptList $ScriptsDir; [Console]::Write("$esc[2J") }
            'U'         {
                Get-ChildItem -Path $ScriptsDir -Filter "*.ps1" | Unblock-File -ErrorAction SilentlyContinue
                [Console]::Write("$esc[$($footRow + 1);${left}H$esc[2K$teal Unblocked all .ps1 files in $ScriptsDir!$reset")
                Start-Sleep -Milliseconds 800
            }
            'Enter'     {
                if ($scripts.Count -gt 0) {
                    $chosen = $scripts[$selIdx].FullName
                    Unblock-File -Path $chosen -ErrorAction SilentlyContinue
                    [Console]::Write("$esc[2J$esc[H$esc[?25h")
                    try {
                        & $chosen
                    } catch {
                        Write-Host "`nError running $($scripts[$selIdx].Name): $($_.Exception.Message)" -ForegroundColor Red
                        Write-Host "Press any key to return to launcher..."
                        $null = [Console]::ReadKey($true)
                    }
                    [Console]::Write("$esc[?25l$esc[2J")
                }
            }
        }
    }
} finally {
    [Console]::Write("$esc[2J$esc[H$esc[?25h")
}
