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

[Console]::Write("$esc[?25l$esc[2J")
try {
    while ($true) {
        [int]$w = [Math]::Max(30, [int]$Host.UI.RawUI.WindowSize.Width)
        [int]$h = [Math]::Max(12, [int]$Host.UI.RawUI.WindowSize.Height - 1)
        if ($w -ne $lastW -or $h -ne $lastH) {
            [Console]::Write("$esc[2J")
            $lastW = $w; $lastH = $h
            [int]$newW = [Math]::Max(15, [int]($w / 2))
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
                'Escape'     { return }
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
        }

        if ((-not $paused) -or $stepOnce) {
            $stepOnce = $false
            $next = [byte[,]]::new($gridH, $gridW)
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
                }
            }
            $grid = $next
            $gen++
        }

        $curTheme = $themes[$tIdx]
        $aliveCol = $curTheme.Alive
        $curCol   = $curTheme.Cursor
        $dimCol   = "$esc[38;2;69;71;90m"
        [int]$aliveCount = 0

        $sb = New-Object System.Text.StringBuilder
        for ($r = 0; $r -lt $gridH; $r++) {
            [int]$rowNum = $r + 1
            [void]$sb.Append("$esc[$rowNum;1H")
            for ($c = 0; $c -lt $gridW; $c++) {
                $isAlive = ($grid[$r, $c] -eq 1)
                if ($isAlive) { $aliveCount++ }
                if ($r -eq $curY -and $c -eq $curX) {
                    $glyph = if ($isAlive) { "[]" } else { "<>" }
                    [void]$sb.Append("$curCol$glyph$reset")
                } elseif ($isAlive) {
                    [void]$sb.Append("$aliveCol" + [char]0x2588 + [char]0x2588)
                } else {
                    [void]$sb.Append("$dimCol. ")
                }
            }
            [int]$usedCols = $gridW * 2
            if ($usedCols -lt $w) {
                [void]$sb.Append(" " * ($w - $usedCols))
            }
        }

        [int]$statusRow = $h + 1
        $stateTag = if ($paused) { "PAUSED" } else { "RUN" }
        $hud = "Gen: $gen | Alive: $aliveCount ($stateTag) | [Space] Run/Pause [N] Step [Arrows+Enter] Draw [1] Glider [2] Pulsar [3] Gun [R] Rand [X] Clear [C] Color [Q] Quit"
        if ($hud.Length -gt ($w - 1)) { $hud = $hud.Substring(0, $w - 1) }
        [void]$sb.Append("$esc[$statusRow;1H$esc[2K$esc[38;2;166;173;200m$hud$reset")

        [Console]::Write($sb.ToString())
        Start-Sleep -Milliseconds $delayMs
    }
} finally {
    [Console]::Write("$esc[2J$esc[H$esc[?25h")
}
