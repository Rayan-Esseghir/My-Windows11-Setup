param(
    [ValidateSet("mauve", "teal", "peach", "lavender", "red", "green", "yellow")]
    [string]$Color = "mauve",
    [double]$Speed = 1.0
)

$esc = [char]27
$reset = "$esc[0m"
$colorOrder = @("mauve", "teal", "peach", "lavender", "red", "green", "yellow")
$colors = @(
    "$esc[38;2;203;166;247m",
    "$esc[38;2;148;226;213m",
    "$esc[38;2;250;179;135m",
    "$esc[38;2;180;190;254m",
    "$esc[38;2;243;139;168m",
    "$esc[38;2;166;227;161m",
    "$esc[38;2;249;226;175m"
)
$cIdx = [Math]::Max(0, [Array]::IndexOf($colorOrder, $Color))
$paused = $false
$A = 0.0
$B = 0.0
$shades = ".,-~:;=!*#$@"

$lastW = -1
$lastH = -1

[Console]::Write("$esc[?25l$esc[2J")
try {
    while ($true) {
        if ([Console]::KeyAvailable) {
            $k = [Console]::ReadKey($true)
            switch ($k.Key) {
                'Q'         { return }
                'Escape'    { return }
                'C'         { $cIdx = ($cIdx + 1) % $colors.Count }
                'Spacebar'  { $paused = -not $paused }
                'UpArrow'   { $Speed = [Math]::Min(3.0, $Speed + 0.25) }
                'OemPlus'   { $Speed = [Math]::Min(3.0, $Speed + 0.25) }
                'DownArrow' { $Speed = [Math]::Max(0.25, $Speed - 0.25) }
                'OemMinus'  { $Speed = [Math]::Max(0.25, $Speed - 0.25) }
            }
        }

        [int]$w = [Math]::Max(20, [int]$Host.UI.RawUI.WindowSize.Width)
        [int]$h = [Math]::Max(10, [int]$Host.UI.RawUI.WindowSize.Height - 1)
        if ($w -ne $lastW -or $h -ne $lastH) {
            [Console]::Write("$esc[2J")
            $lastW = $w; $lastH = $h
        }

        [int]$size = $w * $h
        $buf  = [char[]]::new($size)
        $zbuf = [double[]]::new($size)
        for ($i = 0; $i -lt $size; $i++) { $buf[$i] = ' ' }

        $cosA = [Math]::Cos($A); $sinA = [Math]::Sin($A)
        $cosB = [Math]::Cos($B); $sinB = [Math]::Sin($B)

        $scaleX = [Math]::Min($w * 0.42, $h * 0.85)
        $scaleY = $scaleX * 0.5

        for ($j = 0.0; $j -lt 6.28318; $j += 0.09) {
            $cosJ = [Math]::Cos($j); $sinJ = [Math]::Sin($j)
            for ($i = 0.0; $i -lt 6.28318; $i += 0.03) {
                $cosI = [Math]::Cos($i); $sinI = [Math]::Sin($i)

                $hVal = $cosJ + 2.0
                $D = 1.0 / ($sinI * $hVal * $sinA + $sinJ * $cosA + 5.0)
                $t = $sinI * $hVal * $cosA - $sinJ * $sinA

                [int]$x = [int](($w / 2.0) + $scaleX * $D * ($cosI * $hVal * $cosB - $t * $sinB))
                [int]$y = [int](($h / 2.0) + $scaleY * $D * ($cosI * $hVal * $sinB + $t * $cosB))

                if ($y -ge 0 -and $y -lt $h -and $x -ge 0 -and $x -lt $w) {
                    [int]$o = $x + $w * $y
                    if ($D -gt $zbuf[$o]) {
                        $zbuf[$o] = $D
                        [int]$N = [int](8.0 * (($sinJ * $sinA - $sinI * $cosJ * $cosA) * $cosB - $sinI * $cosJ * $sinA - $sinJ * $cosA - $cosI * $cosJ * $sinB))
                        [int]$idx = if ($N -gt 0) { [Math]::Min(11, $N) } else { 0 }
                        $buf[$o] = $shades[$idx]
                    }
                }
            }
        }

        $sb = New-Object System.Text.StringBuilder
        [void]$sb.Append($colors[$cIdx])
        for ($row = 0; $row -lt $h; $row++) {
            [int]$rowNum = $row + 1
            [void]$sb.Append("$esc[$rowNum;1H")
            [void]$sb.Append([string]::new($buf, $row * $w, $w))
        }
        [int]$statusRow = $h + 1
        [void]$sb.Append("$esc[$statusRow;1H$esc[2K$esc[38;2;108;112;134mSpeed: $($Speed.ToString('0.00'))x  |  [Up/Down] Speed  [C] Color  [Space] Pause  [Q] Quit$reset")
        [Console]::Write($sb.ToString())

        if (-not $paused) {
            $A += (0.06 * $Speed)
            $B += (0.03 * $Speed)
        }
        Start-Sleep -Milliseconds 25
    }
} finally {
    [Console]::Write("$esc[2J$esc[H$esc[?25h")
}
