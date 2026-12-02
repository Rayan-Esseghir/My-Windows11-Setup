param(
    [int]$Blobs = 7
)

$esc = [char]27
$reset = "$esc[0m"
$themes = @(
    @{ Inner = @(250, 179, 135); Outer = @(243, 139, 168); Name = "Sunset (Peach/Red)" },
    @{ Inner = @(245, 194, 231); Outer = @(203, 166, 247); Name = "Nebula (Pink/Mauve)" },
    @{ Inner = @(148, 226, 213); Outer = @(116, 199, 236); Name = "Ocean (Teal/Sapphire)" },
    @{ Inner = @(249, 226, 175); Outer = @(166, 227, 161); Name = "Matcha (Yellow/Green)" }
)
$tIdx = 0
$rand = [System.Random]::new()

function New-Blob([int]$w, [int]$h) {
    [PSCustomObject]@{
        X  = $rand.NextDouble() * $w
        Y  = $rand.NextDouble() * ($h * 2)
        VX = ($rand.NextDouble() - 0.5) * 0.6
        VY = ($rand.NextDouble() - 0.5) * 0.8
        R  = $rand.NextDouble() * 4.5 + 4.5
    }
}

$w0 = [Math]::Max(20, [int]$Host.UI.RawUI.WindowSize.Width)
$h0 = [Math]::Max(10, [int]$Host.UI.RawUI.WindowSize.Height)
$blobList = [System.Collections.Generic.List[object]]::new()
for ($i = 0; $i -lt $Blobs; $i++) { $blobList.Add((New-Blob $w0 $h0)) }

[Console]::Write("$esc[?25l$esc[2J")
try {
    while ($true) {
        $w = [Math]::Max(20, [int]$Host.UI.RawUI.WindowSize.Width)
        $h = [Math]::Max(10, [int]$Host.UI.RawUI.WindowSize.Height - 1)
        $virtH = $h * 2

        if ([Console]::KeyAvailable) {
            $k = [Console]::ReadKey($true)
            switch ($k.Key) {
                'Q'        { return }
                'Escape'   { return }
                'C'        { $tIdx = ($tIdx + 1) % $themes.Count }
                'OemPlus'  { if ($blobList.Count -lt 14) { $blobList.Add((New-Blob $w $h)) } }
                'OemMinus' { if ($blobList.Count -gt 2) { $blobList.RemoveAt($blobList.Count - 1) } }
            }
        }

        foreach ($bl in $blobList) {
            $bl.X += $bl.VX
            $bl.Y += $bl.VY
            if ($bl.X -lt 4 -or $bl.X -gt ($w - 4)) { $bl.VX = -$bl.VX }
            if ($bl.Y -lt 4 -or $bl.Y -gt ($virtH - 4)) { $bl.VY = -$bl.VY }
        }

        $theme = $themes[$tIdx]
        $in = $theme.Inner
        $out = $theme.Outer
        $inAnsi  = "$esc[38;2;$($in[0]);$($in[1]);$($in[2])m"
        $outAnsi = "$esc[38;2;$($out[0]);$($out[1]);$($out[2])m"

        $sb = New-Object System.Text.StringBuilder
        [void]$sb.Append("$esc[H")

        for ($y = 0; $y -lt $h; $y++) {
            $yTop = $y * 2
            $yBot = $yTop + 1
            for ($x = 0; $x -lt $w; $x++) {
                $sumTop = 0.0
                $sumBot = 0.0
                foreach ($bl in $blobList) {
                    $dx = ($x - $bl.X) * 0.55
                    $dx2 = $dx * $dx
                    $r2 = $bl.R * $bl.R
                    $dyT = $yTop - $bl.Y
                    $dyB = $yBot - $bl.Y
                    $sumTop += $r2 / ($dx2 + $dyT * $dyT + 0.001)
                    $sumBot += $r2 / ($dx2 + $dyB * $dyB + 0.001)
                }

                $topOn = $sumTop -gt 1.0
                $botOn = $sumBot -gt 1.0

                if (-not $topOn -and -not $botOn) {
                    [void]$sb.Append(" ")
                } elseif ($topOn -and $botOn) {
                    $col = if ($sumTop -gt 1.65) { $inAnsi } else { $outAnsi }
                    [void]$sb.Append("$col█")
                } elseif ($topOn) {
                    $col = if ($sumTop -gt 1.65) { $inAnsi } else { $outAnsi }
                    [void]$sb.Append("$col▀")
                } else {
                    $col = if ($sumBot -gt 1.65) { $inAnsi } else { $outAnsi }
                    [void]$sb.Append("$col▄")
                }
            }
            [void]$sb.Append("`n")
        }

        [void]$sb.Append("$esc[$($h + 1);1H$esc[2K$esc[38;2;108;112;134m$($theme.Name) ($($blobList.Count) blobs)  |  [C] Theme  [+/-] Blobs  [Q] Quit$reset")
        [Console]::Write($sb.ToString())
        Start-Sleep -Milliseconds 35
    }
} finally {
    [Console]::Write("$esc[2J$esc[H$esc[?25h")
}
