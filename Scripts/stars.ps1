param(
    [int]$Stars = 140,
    [double]$Speed = 1.0
)

$esc = [char]27
$reset = "$esc[0m"
$palettes = @(
    @("$esc[38;2;108;112;134m", "$esc[38;2;180;190;254m", "$esc[38;2;205;214;244m"),
    @("$esc[38;2;88;91;112m",   "$esc[38;2;116;199;236m", "$esc[38;2;148;226;213m"),
    @("$esc[38;2;108;112;134m", "$esc[38;2;245;194;231m", "$esc[38;2;245;224;220m")
)
$palIdx = 0
$warpTrails = $true
$rand = [System.Random]::new()

$starList = for ($i = 0; $i -lt $Stars; $i++) {
    [PSCustomObject]@{
        X  = ($rand.NextDouble() * 2.0 - 1.0) * 40.0
        Y  = ($rand.NextDouble() * 2.0 - 1.0) * 25.0
        Z  = $rand.NextDouble() * 40.0 + 1.0
        PZ = 40.0
    }
}

[Console]::Write("$esc[?25l$esc[2J")
try {
    while ($true) {
        if ([Console]::KeyAvailable) {
            $k = [Console]::ReadKey($true)
            switch ($k.Key) {
                'Q'         { return }
                'Escape'    { return }
                'UpArrow'   { $Speed = [Math]::Min(4.0, $Speed + 0.25) }
                'OemPlus'   { $Speed = [Math]::Min(4.0, $Speed + 0.25) }
                'DownArrow' { $Speed = [Math]::Max(0.25, $Speed - 0.25) }
                'OemMinus'  { $Speed = [Math]::Max(0.25, $Speed - 0.25) }
                'W'         { $warpTrails = -not $warpTrails }
                'C'         { $palIdx = ($palIdx + 1) % $palettes.Count }
            }
        }

        $w = [Math]::Max(20, [int]$Host.UI.RawUI.WindowSize.Width)
        $h = [Math]::Max(10, [int]$Host.UI.RawUI.WindowSize.Height)
        $cx = $w / 2.0
        $cy = $h / 2.0
        $pal = $palettes[$palIdx]

        $grid = New-Object 'string[,]' $h, $w

        foreach ($st in $starList) {
            $st.PZ = $st.Z
            $st.Z -= (0.65 * $Speed)

            if ($st.Z -le 0.5) {
                $st.X = ($rand.NextDouble() * 2.0 - 1.0) * 40.0
                $st.Y = ($rand.NextDouble() * 2.0 - 1.0) * 25.0
                $st.Z = 40.0
                $st.PZ = 40.0
            }

            $sx = [int](($st.X / $st.Z) * ($w * 0.45) + $cx)
            $sy = [int](($st.Y / $st.Z) * ($h * 0.45) + $cy)

            if ($sx -ge 0 -and $sx -lt $w -and $sy -ge 0 -and $sy -lt $h) {
                if ($st.Z -gt 26) {
                    $col = $pal[0]; $ch = "."
                } elseif ($st.Z -gt 13) {
                    $col = $pal[1]; $ch = "+"
                } else {
                    $col = $pal[2]; $ch = "*"
                }
                $grid[$sy, $sx] = "$col$ch"

                if ($warpTrails -and $Speed -ge 1.25 -and $st.Z -lt 24) {
                    $px = [int](($st.X / $st.PZ) * ($w * 0.45) + $cx)
                    $py = [int](($st.Y / $st.PZ) * ($h * 0.45) + $cy)
                    $mx = [int](($sx + $px) / 2)
                    $my = [int](($sy + $py) / 2)
                    if ($mx -ge 0 -and $mx -lt $w -and $my -ge 0 -and $my -lt $h -and $null -eq $grid[$my, $mx]) {
                        $grid[$my, $mx] = "$($pal[0])·"
                    }
                }
            }
        }

        $sb = New-Object System.Text.StringBuilder
        [void]$sb.Append("$esc[H")
        for ($y = 0; $y -lt ($h - 1); $y++) {
            for ($x = 0; $x -lt $w; $x++) {
                $cell = $grid[$y, $x]
                if ($null -ne $cell) { [void]$sb.Append($cell) } else { [void]$sb.Append(" ") }
            }
            [void]$sb.Append("`n")
        }
        $hud = "$($pal[0])Warp: $($Speed.ToString('0.00'))x  |  [Up/Down] Speed  [W] Trails  [C] Color  [Q] Quit$reset"
        [void]$sb.Append("$esc[$h;1H$esc[2K$hud")
        [Console]::Write($sb.ToString())
        Start-Sleep -Milliseconds 30
    }
} finally {
    [Console]::Write("$esc[2J$esc[H$esc[?25h")
}
