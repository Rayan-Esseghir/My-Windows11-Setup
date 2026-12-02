param(
    [int]$FishCount = 8,
    [ValidateSet("catppuccin", "deepsea", "coral", "midnight")]
    [string]$Theme = "catppuccin"
)

$esc = [char]27
$reset = "$esc[0m"
$rand = [System.Random]::new()

# Color themes (water, kelp, sand, bubbles, accents, fish)
$themes = @(
    @{
        Name   = "Catppuccin"
        Water  = "$esc[38;2;137;180;250m"
        Kelp   = "$esc[38;2;166;227;161m"
        Sand   = "$esc[38;2;245;224;220m"
        Bubble = "$esc[38;2;148;226;213m"
        Stone  = "$esc[38;2;127;132;156m"
        Crab   = "$esc[38;2;243;139;168m"
        Pellet = "$esc[38;2;249;226;175m"
        Fish   = @(
            "$esc[38;2;250;179;135m", # Peach
            "$esc[38;2;116;199;236m", # Sapphire
            "$esc[38;2;245;194;231m", # Pink
            "$esc[38;2;249;226;175m", # Yellow
            "$esc[38;2;203;166;247m"  # Mauve
        )
    },
    @{
        Name   = "Deep Sea"
        Water  = "$esc[38;2;116;199;236m"
        Kelp   = "$esc[38;2;148;226;213m"
        Sand   = "$esc[38;2;166;173;200m"
        Bubble = "$esc[38;2;205;214;244m"
        Stone  = "$esc[38;2;88;91;112m"
        Crab   = "$esc[38;2;250;179;135m"
        Pellet = "$esc[38;2;249;226;175m"
        Fish   = @(
            "$esc[38;2;148;226;213m",
            "$esc[38;2;137;180;250m",
            "$esc[38;2;180;190;254m",
            "$esc[38;2;203;166;247m"
        )
    },
    @{
        Name   = "Coral Reef"
        Water  = "$esc[38;2;148;226;213m"
        Kelp   = "$esc[38;2;166;227;161m"
        Sand   = "$esc[38;2;249;226;175m"
        Bubble = "$esc[38;2;245;224;220m"
        Stone  = "$esc[38;2;235;160;172m"
        Crab   = "$esc[38;2;243;139;168m"
        Pellet = "$esc[38;2;250;179;135m"
        Fish   = @(
            "$esc[38;2;243;139;168m",
            "$esc[38;2;250;179;135m",
            "$esc[38;2;249;226;175m",
            "$esc[38;2;245;194;231m",
            "$esc[38;2;116;199;236m"
        )
    },
    @{
        Name   = "Midnight"
        Water  = "$esc[38;2;108;112;134m"
        Kelp   = "$esc[38;2;116;199;236m"
        Sand   = "$esc[38;2;88;91;112m"
        Bubble = "$esc[38;2;180;190;254m"
        Stone  = "$esc[38;2;69;71;90m"
        Crab   = "$esc[38;2;203;166;247m"
        Pellet = "$esc[38;2;249;226;175m"
        Fish   = @(
            "$esc[38;2;180;190;254m",
            "$esc[38;2;203;166;247m",
            "$esc[38;2;148;226;213m",
            "$esc[38;2;245;194;231m"
        )
    }
)

$themeIdx = switch ($Theme) {
    "catppuccin" { 0 }
    "deepsea"    { 1 }
    "coral"      { 2 }
    "midnight"   { 3 }
    default      { 0 }
}

# Pure ASCII fish sprites (guaranteed 1-column width per char across every Windows font)
$fishTemplates = @(
    @{ R = "><(((o>";  L = "<o)))><" },
    @{ R = "><>";      L = "<><" },
    @{ R = ">))'>";    L = "<'((<" },
    @{ R = "><(((*>";  L = "<*)))><" },
    @{ R = ">=))'>";   L = "<'((=<" },
    @{ R = ">-('>";    L = "<')-<" }
)

function New-Fish([int]$w, [int]$h, [int]$tIdx) {
    $tpl = $fishTemplates[$rand.Next($fishTemplates.Count)]
    $dir = if ($rand.Next(2) -eq 0) { 1 } else { -1 }
    $maxY = [Math]::Max(5, $h - 4)
    $pal = $themes[$tIdx].Fish
    [PSCustomObject]@{
        X     = if ($dir -eq 1) { -[double]$tpl.R.Length } else { [double]$w + 1.0 }
        Y     = [double]$rand.Next(3, $maxY)
        Dir   = $dir
        Speed = $rand.NextDouble() * 0.45 + 0.25
        Color = $pal[$rand.Next($pal.Count)]
        Right = $tpl.R
        Left  = $tpl.L
    }
}

$w0 = [Math]::Max(30, [int]$Host.UI.RawUI.WindowSize.Width)
$h0 = [Math]::Max(12, [int]$Host.UI.RawUI.WindowSize.Height)
$fishes = [System.Collections.Generic.List[object]]::new()
for ($i = 0; $i -lt [Math]::Max(1, $FishCount); $i++) {
    $fish = New-Fish $w0 $h0 $themeIdx
    $fish.X = [double]$rand.Next(2, [Math]::Max(10, $w0 - 10))
    $fishes.Add($fish)
}

$bubbles   = [System.Collections.Generic.List[object]]::new()
$foods     = [System.Collections.Generic.List[object]]::new()
$tick      = 0
$paused    = $false
$showHelp  = $true
$speedMult = 1.0
$crabX     = [double][Math]::Max(6, [int]($w0 * 0.4))
$crabDir   = 1

$lastW = -1
$lastH = -1

[Console]::Write("$esc[?25l$esc[2J")
try {
    while ($true) {
        [int]$w = [Math]::Max(30, [int]$Host.UI.RawUI.WindowSize.Width)
        [int]$h = [Math]::Max(12, [int]$Host.UI.RawUI.WindowSize.Height - 1)
        if ($w -ne $lastW -or $h -ne $lastH) {
            [Console]::Write("$esc[2J")
            $lastW = $w; $lastH = $h
        }

        [int]$surfaceRow = 1
        [int]$sandRow    = $h - 2
        [int]$kelpBase   = $h - 3
        [int]$kelpTop    = [Math]::Max(4, $h - 11)
        [int]$maxFishY   = [Math]::Max(5, $h - 4)

        if ([Console]::KeyAvailable) {
            $k = [Console]::ReadKey($true)
            switch ($k.Key) {
                'Q'         { return }
                'Escape'    { return }
                'F'         { $fishes.Add((New-Fish $w $h $themeIdx)) }
                'D'         { if ($fishes.Count -gt 1) { $fishes.RemoveAt($fishes.Count - 1) } }
                'B'         {
                    [int]$bx = $rand.Next(5, [Math]::Max(10, $w - 5))
                    for ($i = 0; $i -lt 7; $i++) {
                        [int]$bubX = $bx + $rand.Next(-2, 3)
                        [int]$bubY = $kelpBase - $i
                        $bubbles.Add([PSCustomObject]@{
                            X    = $bubX
                            Y    = $bubY
                            Char = if (($i % 2) -eq 0) { "o" } else { "." }
                        })
                    }
                }
                'E'         {
                    # Drop fish food pellets from the water surface
                    [int]$fx = $rand.Next(6, [Math]::Max(12, $w - 6))
                    for ($i = 0; $i -lt 5; $i++) {
                        $foods.Add([PSCustomObject]@{
                            X = [double]($fx + $rand.Next(-3, 4))
                            Y = [double]($surfaceRow + 1)
                        })
                    }
                }
                'C'         {
                    $themeIdx = ($themeIdx + 1) % $themes.Count
                    $pal = $themes[$themeIdx].Fish
                    foreach ($f in $fishes) {
                        $f.Color = $pal[$rand.Next($pal.Count)]
                    }
                }
                'Spacebar'  { $paused = -not $paused }
                'UpArrow'   { $speedMult = [Math]::Min(3.0, $speedMult + 0.25) }
                'OemPlus'   { $speedMult = [Math]::Min(3.0, $speedMult + 0.25) }
                'DownArrow' { $speedMult = [Math]::Max(0.25, $speedMult - 0.25) }
                'OemMinus'  { $speedMult = [Math]::Max(0.25, $speedMult - 0.25) }
                'H'         { $showHelp = -not $showHelp; [Console]::Write("$esc[2J") }
            }
        }

        $curTheme = $themes[$themeIdx]
        $waterRgb = $curTheme.Water
        $kelpRgb  = $curTheme.Kelp
        $sandRgb  = $curTheme.Sand
        $bubRgb   = $curTheme.Bubble
        $stoneRgb = $curTheme.Stone
        $crabRgb  = $curTheme.Crab
        $pelRgb   = $curTheme.Pellet

        if (-not $paused) {
            if ($rand.NextDouble() -lt 0.18) {
                $bubbles.Add([PSCustomObject]@{
                    X    = [int]$rand.Next(3, [Math]::Max(6, $w - 3))
                    Y    = $kelpBase
                    Char = if ($rand.Next(2) -eq 0) { "o" } else { "." }
                })
            }

            # Move bubbles upward
            for ($i = $bubbles.Count - 1; $i -ge 0; $i--) {
                $bub = $bubbles[$i]
                $bub.Y = [int]$bub.Y - 1
                if ($rand.Next(3) -eq 0) {
                    $bub.X = [int]$bub.X + $rand.Next(-1, 2)
                }
                if ([int]$bub.Y -le $surfaceRow) {
                    $bubbles.RemoveAt($i)
                }
            }

            # Sink food pellets slowly
            for ($i = $foods.Count - 1; $i -ge 0; $i--) {
                $p = $foods[$i]
                $p.Y += (0.22 * $speedMult)
                if ([int]$p.Y -ge $sandRow) {
                    $foods.RemoveAt($i)
                }
            }

            # Scuttle bottom crab
            $crabX += ($crabDir * 0.22 * $speedMult)
            if ($crabX -gt ($w - 10)) { $crabDir = -1 }
            elseif ($crabX -lt 4)     { $crabDir = 1 }

            # Move fish (steers toward nearest food pellet if present)
            foreach ($f in $fishes) {
                if ($foods.Count -gt 0) {
                    $target = $foods[0]
                    $bestDist = [Math]::Abs($target.X - $f.X) + [Math]::Abs($target.Y - $f.Y)
                    foreach ($fd in $foods) {
                        $d = [Math]::Abs($fd.X - $f.X) + [Math]::Abs($fd.Y - $f.Y)
                        if ($d -lt $bestDist) { $target = $fd; $bestDist = $d }
                    }
                    $f.Dir = if ($target.X -ge $f.X) { 1 } else { -1 }
                    if ($target.Y -gt $f.Y + 0.3) { $f.Y += (0.15 * $speedMult) }
                    elseif ($target.Y -lt $f.Y - 0.3) { $f.Y -= (0.15 * $speedMult) }
                    $f.X += ($f.Dir * $f.Speed * 1.35 * $speedMult)

                    # Eat pellet if close
                    for ($fi = $foods.Count - 1; $fi -ge 0; $fi--) {
                        if ([Math]::Abs($foods[$fi].X - $f.X) -lt 3.0 -and [Math]::Abs($foods[$fi].Y - $f.Y) -lt 1.5) {
                            $foods.RemoveAt($fi)
                        }
                    }
                } else {
                    $f.X += ($f.Dir * $f.Speed * $speedMult)
                    if ($f.Dir -eq 1 -and $f.X -gt ($w + 1)) {
                        $f.Dir = -1
                        $f.Y = [double]$rand.Next(3, $maxFishY)
                    } elseif ($f.Dir -eq -1 -and $f.X -lt -9) {
                        $f.Dir = 1
                        $f.Y = [double]$rand.Next(3, $maxFishY)
                    }
                }
            }
            $tick++
        }

        $grid = [string[,]]::new($h, $w)

        # 1. Fixed Water Surface (pure 1-cell ASCII '~' and '-' so line length never shifts or wraps)
        [int]$wavePhase = [int]($tick / 4)
        for ($x = 0; $x -lt $w; $x++) {
            $waveCh = if ((($x + $wavePhase) % 6) -lt 3) { "~" } else { "-" }
            $grid[$surfaceRow, $x] = "$waterRgb$waveCh"
        }

        # 2. Swaying kelp columns
        [int[]]$kelpCols = @(6, 9, [int]($w * 0.35), [int]($w * 0.72), [Math]::Max(12, $w - 8))
        foreach ($kx in $kelpCols) {
            if ($kx -ge 0 -and $kx -lt ($w - 2)) {
                for ($ky = $kelpBase; $ky -gt $kelpTop; $ky--) {
                    $sway = if ((($ky + [int]($tick / 4)) % 2) -eq 0) { "(" } else { ")" }
                    $grid[$ky, $kx] = "$kelpRgb$sway"
                }
            }
        }

        # 3. Decorative bottom rocks
        [int[]]$rockCols = @([int]($w * 0.18), [int]($w * 0.56), [Math]::Max(15, $w - 14))
        foreach ($rx in $rockCols) {
            if ($rx -gt 1 -and $rx -lt ($w - 4) -and $kelpBase -gt 3) {
                $grid[$kelpBase, $rx]       = "$stoneRgb/"
                $grid[$kelpBase, ($rx + 1)] = "$stoneRgb^"
                $grid[$kelpBase, ($rx + 2)] = "$stoneRgb\"
            }
        }

        # 4. Bottom crab
        $crabSprite = if (($tick % 6) -lt 3) { "(\/)o_o(\/)" } else { "(\/)o.o(\/)" }
        [int]$icx = [int]$crabX
        if ($kelpBase -gt 3) {
            for ($c = 0; $c -lt $crabSprite.Length; $c++) {
                [int]$px = $icx + $c
                if ($px -ge 0 -and $px -lt $w) {
                    $grid[$kelpBase, $px] = "$crabRgb$($crabSprite[$c])"
                }
            }
        }

        # 5. Bubbles
        foreach ($bub in $bubbles) {
            [int]$bx = $bub.X
            [int]$by = $bub.Y
            if ($bx -ge 0 -and $bx -lt $w -and $by -gt $surfaceRow -and $by -lt $sandRow) {
                $grid[$by, $bx] = "$bubRgb$($bub.Char)"
            }
        }

        # 6. Food pellets
        foreach ($fd in $foods) {
            [int]$fx = [int]$fd.X
            [int]$fy = [int]$fd.Y
            if ($fx -ge 0 -and $fx -lt $w -and $fy -gt $surfaceRow -and $fy -lt $sandRow) {
                $grid[$fy, $fx] = "$pelRgb*"
            }
        }

        # 7. Fish
        foreach ($f in $fishes) {
            $sprite = if ($f.Dir -eq 1) { $f.Right } else { $f.Left }
            [int]$ix = [int]$f.X
            [int]$iy = [Math]::Min($kelpBase - 1, [Math]::Max($surfaceRow + 1, [int]$f.Y))
            for ($c = 0; $c -lt $sprite.Length; $c++) {
                [int]$px = $ix + $c
                if ($px -ge 0 -and $px -lt $w) {
                    $grid[$iy, $px] = "$($f.Color)$($sprite[$c])"
                }
            }
        }

        # 8. Sandy seabed (pure 1-cell ASCII characters)
        for ($x = 0; $x -lt $w; $x++) {
            $sandCh = if (($x % 7) -eq 0) { ":" } elseif (($x % 5) -eq 0) { "." } else { "=" }
            $grid[$sandRow, $x] = "$sandRgb$sandCh"
        }

        # Render frame cleanly with explicit row positioning (prevents line-wrap tearing)
        $sb = New-Object System.Text.StringBuilder
        for ($y = 0; $y -lt $h; $y++) {
            [int]$rowNum = $y + 1
            [void]$sb.Append("$esc[$rowNum;1H")
            for ($x = 0; $x -lt $w; $x++) {
                $cell = $grid[$y, $x]
                if ($null -ne $cell) { [void]$sb.Append($cell) } else { [void]$sb.Append(" ") }
            }
        }

        [int]$statusRow = $h + 1
        if ($showHelp) {
            $stateTag = if ($paused) { "PAUSED" } else { "$($speedMult.ToString('0.00'))x" }
            $hud = "$($curTheme.Name) | Fish: $($fishes.Count) ($stateTag) | [F] +Fish [D] -Fish [E] Feed [B] Bubbles [C] Theme [Up/Dn] Speed [Space] Pause [H] Hide [Q] Quit"
            if ($hud.Length -gt ($w - 1)) {
                $hud = $hud.Substring(0, $w - 1)
            }
            [void]$sb.Append("$esc[$statusRow;1H$esc[2K$esc[38;2;108;112;134m$hud$reset")
        } else {
            [void]$sb.Append("$esc[$statusRow;1H$esc[2K$reset")
        }

        [Console]::Write($sb.ToString())
        Start-Sleep -Milliseconds 55
    }
} finally {
    [Console]::Write("$esc[2J$esc[H$esc[?25h")
}
