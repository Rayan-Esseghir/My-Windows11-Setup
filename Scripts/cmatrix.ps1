param(
    [ValidateSet("green", "lavender", "teal", "sapphire", "mauve", "rosewater")]
    [string]$Color = "green",
    [ValidateRange(1, 10)]
    [int]$Density = 6,
    [ValidateRange(20, 150)]
    [int]$Speed = 45
)

$esc   = [char]27
$reset = "$esc[0m"
$chars = "0123456789ABCDUQDvDUxFShoWWbHougyHjr0tFz3E38fX8e0bnTUpya-P0mXW@#$%&*+=-:<>?/"

$softOrder = @("green", "lavender", "teal", "sapphire", "mauve", "rosewater")
$mainRgb = @{
    "green"     = "$esc[38;2;166;227;161m"
    "lavender"  = "$esc[38;2;180;190;254m"
    "teal"      = "$esc[38;2;148;226;213m"
    "sapphire"  = "$esc[38;2;116;199;236m"
    "mauve"     = "$esc[38;2;203;166;247m"
    "rosewater" = "$esc[38;2;245;224;220m"
}
$headRgb = "$esc[38;2;245;245;255m"
$midRgb  = "$esc[38;2;147;153;178m"
$tailRgb = "$esc[38;2;88;91;112m"

$colorIdx = [Array]::IndexOf($softOrder, $Color)
$rng      = New-Object System.Random
$streams  = New-Object System.Collections.Generic.List[object]

function New-Stream([int]$maxW, [int]$maxH, [bool]$randomY) {
    $startY = if ($randomY) { [double]$rng.Next(-$maxH, $maxH) } else { [double](-$rng.Next(1, [Math]::Max(4, [int]($maxH / 2)))) }
    $len    = $rng.Next(6, [Math]::Max(10, [int]($maxH * 0.7)))
    $glyphs = New-Object char[] $len
    for ($g = 0; $g -lt $len; $g++) {
        $glyphs[$g] = $chars[$rng.Next(0, $chars.Length)]
    }
    [PSCustomObject]@{
        X      = $rng.Next(0, [Math]::Max(1, $maxW))
        Y      = $startY
        Vel    = 0.45 + ($rng.NextDouble() * 0.65)
        Len    = $len
        Glyphs = $glyphs
    }
}

$lastW   = -1
$lastH   = -1
$charBuf = $null
$toneBuf = $null

[Console]::Write("$esc[?25l$esc[2J")
try {
    while ($true) {
        if ([Console]::KeyAvailable) {
            $k = [Console]::ReadKey($true)
            if ($k.Key -eq 'Q' -or $k.Key -eq 'Escape') { break }
            if ($k.Key -eq 'C') { $colorIdx = ($colorIdx + 1) % $softOrder.Count }
            if ($k.Key -eq 'UpArrow' -or $k.KeyChar -eq '+') { $Density = [Math]::Min(10, $Density + 1) }
            if ($k.Key -eq 'DownArrow' -or $k.KeyChar -eq '-') { $Density = [Math]::Max(1, $Density - 1) }
        }

        $w = [Math]::Max(10, $Host.UI.RawUI.WindowSize.Width)
        $h = [Math]::Max(5, $Host.UI.RawUI.WindowSize.Height)

        if ($w -ne $lastW -or $h -ne $lastH) {
            $lastW = $w
            $lastH = $h
            $charBuf = New-Object char[] ($w * $h)
            $toneBuf = New-Object byte[] ($w * $h)
            $streams.Clear()
            [Console]::Write("$esc[2J")
        }

        $targetStreams = [Math]::Max(10, [int]($w * $Density / 10))
        while ($streams.Count -lt $targetStreams) {
            $streams.Add((New-Stream $w $h ($streams.Count -lt ($targetStreams / 2))))
        }
        while ($streams.Count -gt $targetStreams) {
            $streams.RemoveAt($streams.Count - 1)
        }

        [Array]::Clear($charBuf, 0, $charBuf.Length)
        [Array]::Clear($toneBuf, 0, $toneBuf.Length)

        for ($i = 0; $i -lt $streams.Count; $i++) {
            $s = $streams[$i]
            $s.Y += $s.Vel
            $headY = [int][Math]::Floor($s.Y)

            if (($headY - $s.Len) -ge $h) {
                $streams[$i] = New-Stream $w $h $false
                continue
            }

            # Randomly mutate a couple of glyphs for the Matrix shimmer effect
            if ($rng.NextDouble() -lt 0.35) {
                $mIdx = $rng.Next(0, $s.Len)
                $s.Glyphs[$mIdx] = $chars[$rng.Next(0, $chars.Length)]
            }

            for ($seg = 0; $seg -lt $s.Len; $seg++) {
                $py = $headY - $seg
                if ($py -lt 0 -or $py -ge $h -or $s.X -ge $w) { continue }
                $idx = ($py * $w) + $s.X

                $tone = if ($seg -eq 0) { 4 }
                        elseif ($seg -lt ($s.Len * 0.45)) { 3 }
                        elseif ($seg -lt ($s.Len * 0.78)) { 2 }
                        else { 1 }

                if ($tone -ge $toneBuf[$idx]) {
                    $charBuf[$idx] = $s.Glyphs[$seg]
                    $toneBuf[$idx] = $tone
                }
            }
        }

        $activeRgb = $mainRgb[$softOrder[$colorIdx]]
        $sb = New-Object System.Text.StringBuilder ($w * $h + ($h * 16))
        $curTone = 255

        for ($r = 0; $r -lt $h; $r++) {
            [void]$sb.Append("$esc[$($r + 1);1H")
            $rowOffset = $r * $w
            for ($c = 0; $c -lt $w; $c++) {
                $t = $toneBuf[$rowOffset + $c]
                if ($t -ne $curTone) {
                    $curTone = $t
                    switch ($t) {
                        0 { [void]$sb.Append($reset) }
                        1 { [void]$sb.Append($tailRgb) }
                        2 { [void]$sb.Append($midRgb) }
                        3 { [void]$sb.Append($activeRgb) }
                        4 { [void]$sb.Append($headRgb) }
                    }
                }
                $ch = $charBuf[$rowOffset + $c]
                if ([int]$ch -eq 0) {
                    [void]$sb.Append(' ')
                } else {
                    [void]$sb.Append($ch)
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