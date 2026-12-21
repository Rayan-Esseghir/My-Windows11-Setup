param(
    [ValidateSet("teal", "mauve", "green", "peach", "lavender", "sapphire")]
    [string]$Color = "teal",
    [double]$Density = 0.25
)

$esc = [char]27
$reset = "$esc[0m"
$rand = [System.Random]::new()

$themes = @(
    @{ Name = "Teal";     Alive = "$esc[38;2;148;226;213m"; Cursor = "$esc[48;2;243;139;168m$esc[38;2;30;30;46m" },
    @{ Name = "Mauve";    Alive = "$esc[38;2;203;166;247m"; Cursor = "$esc[48;2;249;226;175m$esc[38;2;30;30;46m" },
    @{ Name = "Green";    Alive = "$esc[38;2;166;227;161m"; Cursor = "$esc[48;2;250;179;135m$esc[38;2;30;30;46m" },
    @{ Name = "Peach";    Alive = "$esc[38;2;250;179;135m"; Cursor = "$esc[48;2;116;199;236m$esc[38;2;30;30;46m" },
    @{ Name = "Lavender"; Alive = "$esc[38;2;180;190;254m"; Cursor = "$esc[48;2;243;139;168m$esc[38;2;30;30;46m" },
    @{ Name = "Sapphire"; Alive = "$esc[38;2;116;199;236m"; Cursor = "$esc[48;2;245;194;231m$esc[38;2;30;30;46m" }
)
$colorOrder = @("teal", "mauve", "green", "peach", "lavender", "sapphire")
$tIdx = [Math]::Max(0, [Array]::IndexOf($colorOrder, $Color))

function New-LifeGrid([int]$rows, [int]$cols, [double]$dens) {
    $g = [byte[,]]::new($rows, $cols)
    if ($dens -gt 0) {
        for ($r = 0; $r -lt $rows; $r++) {
            for ($c = 0; $c -lt $cols; $c++) {
                if ($rand.NextDouble() -lt $dens) { $g[$r, $c] = 1 }
            }
        }
    }
    return ,$g
}

function Set-Pattern([byte[,]]$g, [int]$rows, [int]$cols, [int]$cy, [int]$cx, [string[]]$pattern) {
    for ($py = 0; $py -lt $pattern.Count; $py++) {
        $line = $pattern[$py]
        for ($px = 0; $px -lt $line.Length; $px++) {
            if ($line[$px] -eq 'O') {
                [int]$ry = (($cy + $py) % $rows + $rows) % $rows
                [int]$rx = (($cx + $px) % $cols + $cols) % $cols
                $g[$ry, $rx] = 1
            }
        }
    }
}

$patGlider = @(
    ".O.",
    "..O",
    "OOO"
)
$patPulsar = @(
    "..OOO...OOO..",
    ".............",
    "O....O.O....O",
    "O....O.O....O",
    "O....O.O....O",
    "..OOO...OOO..",
    ".............",
    "..OOO...OOO..",
    "O....O.O....O",
    "O....O.O....O",
    "O....O.O....O",
    ".............",
    "..OOO...OOO.."
)
$patGosperGun = @(
    "........................O...........",
    "......................O.O...........",
    "............OO......OO............OO",
    "...........O...O....OO............OO",
    "OO........O.....O...OO..............",
    "OO........O...O.OO....O.O...........",
    "..........O.....O.......O...........",
    "...........O...O....................",
    "............OO......................"
)

[int]$lastW = -1
[int]$lastH = -1
[int]$gridW = 40
[int]$gridH = 20
$grid = New-LifeGrid $gridH $gridW $Density
[int]$curX = 20
[int]$curY = 10
[int]$gen = 0
$paused = $false
$stepOnce = $false
$delayMs = 70

# --- HUD ---
$history = [System.Collections.Generic.List[int]]::new()
$lastGen = -1
$showHelp = $false
$showTrails = $true
$age = [int[,]]::new(1, 1)
$trail = [int[,]]::new(1, 1)
$seen = [System.Collections.Generic.List[string]]::new()
$births = 0
$deaths = 0
$period = 0

$patShip = @(".O..O", "O....", "O...O", "OOOO.")
$patRPent = @(".OO", "OO.", ".O.")
$patAcorn = @(".O.....", "...O...", "OO..OOO")

function Get-HelpLines {
    $now = "Cells are being born and dying as the pattern evolves."
    if ($period -eq 1) { $now = "Still life: nothing changes any more." }
    if ($period -gt 1) { $now = "Loop: the board repeats every $period generations." }
    if ($paused)       { $now = "Paused. Press Space to run or N to step once." }
    if ($aliveCount -eq 0) { $now = "The board is empty. Press R, or 1-6 to add life." }
    @(
        "CONWAY'S GAME OF LIFE",
        "Each cell looks at its 8 neighbors, every generation:",
        " - a live cell survives with 2 or 3 live neighbors",
        " - an empty cell is born with exactly 3",
        " - every other cell dies or stays empty",
        "",
        "RIGHT NOW",
        " $now",
        " Generation $gen, $aliveCount alive",
        " Last step: $births born, $deaths died",
        "",
        "COLORS  white = newborn, theme = alive, shade = just died",
        "PATTERNS  1 glider  2 pulsar  3 gun",
        "          4 spaceship  5 R-pentomino  6 acorn",
        "KEYS  Space run/pause, N step, +/- speed, C color",
        "      arrows move, Enter draw, R random, X clear",
        "      T trails, Q quit",
        "",
        "H or Esc closes this panel"
    )
}

function Fg([string]$rgb) { "$esc[38;2;${rgb}m" }
function Bg([string]$rgb) { "$esc[48;2;${rgb}m" }

# Joins segments left to right, skipping any that no longer fit.
function Join-Hud($segments, [int]$width) {
    $out = (Bg "24;24;37"); $used = 0
    foreach ($s in $segments) {
        $len = $s.Text.Length + "$($s.Label)".Length
        if ($used + $len -le $width) {
            $out += $s.Style + $s.Text + "$esc[22m" + (Fg "127;132;156") + $s.Label + (Bg "24;24;37")
            $used += $len
        }
    }
    return $out + (" " * [Math]::Max(0, $width - $used)) + $reset
}

function Seg([string]$text, [string]$style, [string]$label) { @{ Text = $text; Style = $style; Label = $label } }

$oldEncoding = [Console]::OutputEncoding
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
[Console]::Write("$esc[?25l$esc[2J")
try {
    while ($true) {
        [int]$w = [Math]::Max(30, [int]$Host.UI.RawUI.WindowSize.Width)
        [int]$h = [Math]::Max(12, [int]$Host.UI.RawUI.WindowSize.Height - 2)
        if ($w -ne $lastW -or $h -ne $lastH) {
            [Console]::Write("$esc[2J")
            $lastW = $w; $lastH = $h
            [int]$newW = [Math]::Max(15, [Math]::Floor($w / 2))
            [int]$newH = [Math]::Max(10, $h)
            $newGrid = New-LifeGrid $newH $newW 0
            [int]$copyR = [Math]::Min($gridH, $newH)
            [int]$copyC = [Math]::Min($gridW, $newW)
            for ($r = 0; $r -lt $copyR; $r++) {
                for ($c = 0; $c -lt $copyC; $c++) {
                    $newGrid[$r, $c] = $grid[$r, $c]
                }
            }
            $grid = $newGrid
            $gridW = $newW; $gridH = $newH
            $curX = [Math]::Min($gridW - 1, $curX)
            $curY = [Math]::Min($gridH - 1, $curY)
        }

        if ([Console]::KeyAvailable) {
            $k = [Console]::ReadKey($true)
            switch ($k.Key) {
                'Q'          { return }
                'Escape'     { if ($showHelp) { $showHelp = $false } else { return } }
                'H'          { $showHelp = -not $showHelp }
                'F1'         { $showHelp = -not $showHelp }
                'T'          { $showTrails = -not $showTrails }
                'D4'         { Set-Pattern $grid $gridH $gridW $curY $curX $patShip }
                'D5'         { Set-Pattern $grid $gridH $gridW $curY $curX $patRPent }
                'D6'         { Set-Pattern $grid $gridH $gridW $curY $curX $patAcorn }
                'Spacebar'   { $paused = -not $paused }
                'N'          { $paused = $true; $stepOnce = $true }
                'R'          { $grid = New-LifeGrid $gridH $gridW $Density; $gen = 0 }
                'X'          { $grid = New-LifeGrid $gridH $gridW 0; $gen = 0; $paused = $true }
                'C'          { $tIdx = ($tIdx + 1) % $themes.Count }
                'UpArrow'    { $curY = ($curY - 1 + $gridH) % $gridH }
                'DownArrow'  { $curY = ($curY + 1) % $gridH }
                'LeftArrow'  { $curX = ($curX - 1 + $gridW) % $gridW }
                'RightArrow' { $curX = ($curX + 1) % $gridW }
                'Enter'      { $grid[$curY, $curX] = if ($grid[$curY, $curX] -eq 1) { 0 } else { 1 } }
                'D1'         { Set-Pattern $grid $gridH $gridW $curY $curX $patGlider }
                'D2'         { Set-Pattern $grid $gridH $gridW $curY $curX $patPulsar }
                'D3'         { Set-Pattern $grid $gridH $gridW $curY $curX $patGosperGun }
                'OemPlus'    { $delayMs = [Math]::Max(15, $delayMs - 15) }
                'OemMinus'   { $delayMs = [Math]::Min(300, $delayMs + 15) }
            }
            if ($k.KeyChar -eq '?') { $showHelp = -not $showHelp }
            if ("$($k.Key)" -match '^(Enter|R|X|D[1-6])$') { $seen.Clear(); $period = 0 }
            if ("$($k.Key)" -match '^(R|X)$') { $births = 0; $deaths = 0; $age = [int[,]]::new(1, 1) }
        }
        if ($age.GetLength(0) -ne $gridH -or $age.GetLength(1) -ne $gridW) {
            $age = [int[,]]::new($gridH, $gridW)
            $trail = [int[,]]::new($gridH, $gridW)
            $seen.Clear(); $period = 0
        }

        if ((-not $paused) -or $stepOnce) {
            $stepOnce = $false
            $next = [byte[,]]::new($gridH, $gridW)
            $births = 0; $deaths = 0
            for ($r = 0; $r -lt $gridH; $r++) {
                [int]$rUp = ($r - 1 + $gridH) % $gridH
                [int]$rDn = ($r + 1) % $gridH
                for ($c = 0; $c -lt $gridW; $c++) {
                    [int]$cLt = ($c - 1 + $gridW) % $gridW
                    [int]$cRt = ($c + 1) % $gridW
                    [int]$n = $grid[$rUp, $cLt] + $grid[$rUp, $c] + $grid[$rUp, $cRt] +
                              $grid[$r,   $cLt]                   + $grid[$r,   $cRt] +
                              $grid[$rDn, $cLt] + $grid[$rDn, $c] + $grid[$rDn, $cRt]
                    if ($grid[$r, $c] -eq 1) {
                        if ($n -eq 2 -or $n -eq 3) { $next[$r, $c] = 1 }
                    } else {
                        if ($n -eq 3) { $next[$r, $c] = 1 }
                    }
                    if ($next[$r, $c] -eq 1) {
                        if ($grid[$r, $c] -eq 0) { $births++ }
                        $age[$r, $c] = $age[$r, $c] + 1
                        $trail[$r, $c] = 0
                    } else {
                        $age[$r, $c] = 0
                        if ($grid[$r, $c] -eq 1) { $deaths++; $trail[$r, $c] = 3 }
                        elseif ($trail[$r, $c] -gt 0) { $trail[$r, $c] = $trail[$r, $c] - 1 }
                    }
                }
            }
            $grid = $next
            $gen++

            # Loop detection: compare the whole board with recent generations
            $bytes = [byte[]]::new($grid.Length)
            [Buffer]::BlockCopy($grid, 0, $bytes, 0, $bytes.Length)
            $key = [Convert]::ToBase64String($bytes)
            $at = $seen.LastIndexOf($key)
            $period = 0
            if ($at -ge 0) { $period = $seen.Count - $at }
            $seen.Add($key)
            if ($seen.Count -gt 60) { $seen.RemoveAt(0) }
        }

        $curTheme = $themes[$tIdx]
        $aliveCol = $curTheme.Alive
        $curCol   = $curTheme.Cursor
        $dimCol   = "$esc[38;2;69;71;90m"
        # Lay out the help panel first, so the board is never drawn underneath it
        $boxRows = 0
        if ($showHelp) {
            $lines = @(Get-HelpLines)
            $boxCells = [int][Math]::Min(31, $gridW)
            $boxLeft = [int][Math]::Floor(($gridW - $boxCells) / 2)
            $boxRows = [int][Math]::Min($lines.Count, $gridH)
            $boxTop = [int][Math]::Floor(($gridH - $boxRows) / 2)
        }

        [int]$aliveCount = 0

        $sb = New-Object System.Text.StringBuilder
        for ($r = 0; $r -lt $gridH; $r++) {
            [int]$rowNum = $r + 1
            [void]$sb.Append("$esc[$rowNum;1H")
            for ($c = 0; $c -lt $gridW; $c++) {
                $isAlive = ($grid[$r, $c] -eq 1)
                if ($isAlive) { $aliveCount++ }
                if ($boxRows -gt 0 -and $r -ge $boxTop -and $r -lt ($boxTop + $boxRows) -and
                    $c -ge $boxLeft -and $c -lt ($boxLeft + $boxCells)) {
                    if ($c -eq $boxLeft) {
                        $boxW = $boxCells * 2
                        $line = " " + $lines[$r - $boxTop]
                        if ($line.Length -gt $boxW) { $line = $line.Substring(0, $boxW) }
                        [void]$sb.Append((Bg "49;50;68") + (Fg "205;214;244") + $line.PadRight($boxW) + $reset)
                    }
                    continue
                }
                if ($r -eq $curY -and $c -eq $curX) {
                    $glyph = if ($isAlive) { "[]" } else { "<>" }
                    [void]$sb.Append("$curCol$glyph$reset")
                } elseif ($isAlive) {
                    $cellCol = $aliveCol
                    if ($showTrails -and $age[$r, $c] -eq 1) { $cellCol = "$esc[38;2;245;248;255m" }
                    [void]$sb.Append("$cellCol" + [char]0x2588 + [char]0x2588)
                } elseif ($showTrails -and $trail[$r, $c] -gt 0) {
                    $shade = [string][char](0x2590 + $trail[$r, $c])
                    [void]$sb.Append("$dimCol$shade$shade")
                } else {
                    [void]$sb.Append("$dimCol. ")
                }
            }
            [int]$usedCols = $gridW * 2
            if ($usedCols -lt $w) {
                [void]$sb.Append(" " * ($w - $usedCols))
            }
        }

        # Population history: one sample per generation
        if ($gen -eq 0 -and $lastGen -ne 0) { $history.Clear() }
        if ($gen -ne $lastGen) {
            $history.Add($aliveCount)
            if ($history.Count -gt 40) { $history.RemoveAt(0) }
            $lastGen = $gen
        } elseif ($history.Count) {
            $history[$history.Count - 1] = $aliveCount   # edits while paused
        }

        $spark = ""; $min = $aliveCount; $max = $aliveCount
        $recent = @($history | Select-Object -Last 20)
        foreach ($v in $recent) { $min = [Math]::Min($min, $v); $max = [Math]::Max($max, $v) }
        foreach ($v in $recent) {
            $level = 3
            if ($max -gt $min) { $level = [int][Math]::Floor(7 * ($v - $min) / ($max - $min)) }
            $spark += [char](0x2581 + $level)
        }

        $delta = 0
        if ($history.Count -gt 1) { $delta = $history[$history.Count - 1] - $history[$history.Count - 2] }
        $trend = "$([char]0x2022) 0"; $trendRgb = "127;132;156"
        if ($delta -gt 0) { $trend = "$([char]0x25B2) $delta";      $trendRgb = "166;227;161" }
        if ($delta -lt 0) { $trend = "$([char]0x25BC) $(-$delta)";  $trendRgb = "243;139;168" }

        $mode = " $([char]0x25B6) RUNNING "; $modeRgb = "166;227;161"
        if ($period -eq 1)    { $mode = " $([char]0x2261) STILL ";  $modeRgb = "137;180;250" }
        if ($period -gt 1)    { $mode = " $([char]0x221E) LOOP $period "; $modeRgb = "203;166;247" }
        if ($paused)          { $mode = " $([char]0x2016) PAUSED ";  $modeRgb = "249;226;175" }
        if ($aliveCount -eq 0) { $mode = " $([char]0x00D7) EMPTY ";  $modeRgb = "243;139;168" }

        $accent = $aliveCol
        $text = Fg "205;214;244"
        $muted = Fg "127;132;156"
        $sep = Seg " $([char]0x2502) " (Fg "69;71;90")
        $pct = 100.0 * $aliveCount / ($gridW * $gridH)

        $stats = @(
            (Seg $mode ("$esc[1m" + (Bg $modeRgb) + (Fg "30;30;46"))),
            (Seg " GEN " $muted), (Seg ("{0:N0}" -f $gen) "$esc[1m$text"), $sep,
            (Seg "POP " $muted), (Seg ("{0:N0} " -f $aliveCount) "$esc[1m$accent"),
            (Seg $trend (Fg $trendRgb)), (Seg " $spark" $accent), $sep,
            (Seg ("{0:N1}% full" -f $pct) $text), $sep,
            (Seg "delay ${delayMs}ms" $text), $sep,
            (Seg "x$curX y$curY" $muted), $sep,
            (Seg $curTheme.Name $accent)
        )

        $keys = @()
        $hints = @(
            @("H", "help"), @("Space", "play/pause"), @("Q", "quit"), @("Arrows", "move"), @("Enter", "draw"),
            @("N", "step"), @("+/-", "speed"), @("1", "glider"), @("2", "pulsar"), @("3", "gun"), @("4", "ship"), @("5", "r-pent"), @("6", "acorn"), @("T", "trails"),
            @("R", "random"), @("X", "clear"), @("C", "color")
        )
        foreach ($pair in $hints) {
            # key and label are one segment, so they are kept or dropped together
            $keys += Seg " $($pair[0])" "$esc[1m$accent" " $($pair[1]) "
        }

        [void]$sb.Append("$esc[$($h + 1);1H" + (Join-Hud $stats ($w - 1)))
        [void]$sb.Append("$esc[$($h + 2);1H" + (Join-Hud $keys ($w - 1)))

        [Console]::Write("$esc[?2026h" + $sb.ToString() + "$esc[?2026l")
        Start-Sleep -Milliseconds $delayMs
    }
} finally {
    [Console]::Write("$esc[2J$esc[H$esc[?25h")
    [Console]::OutputEncoding = $oldEncoding
}
