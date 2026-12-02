param(
    [ValidateSet("fire", "ice", "plasma")]
    [string]$Palette = "fire",
    [ValidateRange(20, 120)]
    [int]$Speed = 45
)

$esc   = [char]27
$reset = "$esc[0m"
$chars = " .:-=+*#%@"

$palOrder = @("fire", "ice", "plasma")
$palettes = @{
    "fire"   = @("$esc[38;2;49;50;68m", "$esc[38;2;243;139;168m", "$esc[38;2;250;179;135m", "$esc[38;2;249;226;175m", "$esc[38;2;245;224;220m")
    "ice"    = @("$esc[38;2;49;50;68m", "$esc[38;2;116;199;236m", "$esc[38;2;148;226;213m", "$esc[38;2;180;190;254m", "$esc[38;2;205;214;244m")
    "plasma" = @("$esc[38;2;49;50;68m", "$esc[38;2;137;180;250m", "$esc[38;2;203;166;247m", "$esc[38;2;245;194;231m", "$esc[38;2;245;224;220m")
}

$palIdx = [Array]::IndexOf($palOrder, $Palette)
$rng    = New-Object System.Random
$lastW  = -1; $lastH = -1
$heat   = $null

[Console]::Write("$esc[?25l$esc[2J")
try {
    while ($true) {
        if ([Console]::KeyAvailable) {
            $k = [Console]::ReadKey($true)
            if ($k.Key -eq 'Q' -or $k.Key -eq 'Escape') { break }
            if ($k.Key -eq 'C') { $palIdx = ($palIdx + 1) % $palOrder.Count }
        }

        $w = [Math]::Max(10, $Host.UI.RawUI.WindowSize.Width)
        $h = [Math]::Max(6, $Host.UI.RawUI.WindowSize.Height)

        if ($w -ne $lastW -or $h -ne $lastH) {
            $lastW = $w; $lastH = $h
            $heat  = New-Object int[] ($w * ($h + 1))
            [Console]::Write("$esc[2J")
        }

        # Seed bottom row with hot embers
        $base = $h * $w
        for ($x = 0; $x -lt $w; $x++) {
            $heat[$base + $x] = if ($rng.NextDouble() -lt 0.72) { 36 } else { $rng.Next(0, 18) }
        }

        # Propagate heat upward
        for ($y = 0; $y -lt $h; $y++) {
            $row = $y * $w
            $below = ($y + 1) * $w
            for ($x = 0; $x -lt $w; $x++) {
                $drift = $rng.Next(-1, 2)
                $srcX  = [Math]::Max(0, [Math]::Min($w - 1, $x + $drift))
                $decay = $rng.Next(0, 4)
                $val   = $heat[$below + $srcX] - $decay
                $heat[$row + $x] = if ($val -gt 0) { $val } else { 0 }
            }
        }

        $cols = $palettes[$palOrder[$palIdx]]
        $sb   = New-Object System.Text.StringBuilder ($w * $h + ($h * 16))
        $curC = -1

        for ($y = 0; $y -lt $h; $y++) {
            [void]$sb.Append("$esc[$($y + 1);1H")
            $row = $y * $w
            for ($x = 0; $x -lt $w; $x++) {
                $v = $heat[$row + $x]
                if ($v -le 1) {
                    if ($curC -ne 0) { $curC = 0; [void]$sb.Append($reset) }
                    [void]$sb.Append(' ')
                } else {
                    $cIdx = [Math]::Min(4, [int]($v / 8))
                    $chIdx = [Math]::Min($chars.Length - 1, [int]($v * $chars.Length / 37))
                    if ($cIdx -ne ($curC - 1)) {
                        $curC = $cIdx + 1
                        [void]$sb.Append($cols[$cIdx])
                    }
                    [void]$sb.Append($chars[$chIdx])
                }
            }
        }
        [void]$sb.Append($reset)
        [Console]::Write($sb.ToString())
        Start-Sleep -Milliseconds $Speed
    }
} finally {
    [Console]::Write("$esc[2J$esc[H$esc[?25h")
}