<#
 TETRIS for PowerShell  (pwsh 7+ recommended, Windows Terminal looks best)

 Run:   pwsh ./tetris.ps1
        pwsh ./tetris.ps1 -Mode sprint -Theme cyber -StartLevel 3

 Modes:  marathon (endless) | sprint (clear 40 lines fast) | ultra (2 minutes, max score)

 Controls
   Left/Right or A/D   move          Up / X / W   rotate clockwise
   Z                   rotate back   Down / S     soft drop
   Space               hard drop     C / H        hold piece
   P pause   T theme   Esc menu      Q quit
#>
param(
    [ValidateSet("marathon", "sprint", "ultra")]
    [string]$Mode = "marathon",
    [ValidateSet("classic", "cyber", "sunset", "ice")]
    [string]$Theme = "classic",
    [ValidateRange(1, 15)]
    [int]$StartLevel = 1
)

$esc   = [char]27
$reset = "$esc[0m"
$rand  = [System.Random]::new()
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}

function Mk([int[]]$rgb) { return "$esc[38;2;$($rgb[0]);$($rgb[1]);$($rgb[2])m" }

$red    = Mk 243, 139, 168
$yellow = Mk 249, 226, 175
$sapph  = Mk 116, 199, 236
$green  = Mk 166, 227, 161
$text   = Mk 205, 214, 244
$sub    = Mk 166, 173, 200
$dim    = Mk 88, 91, 112
$white  = Mk 255, 255, 255

$B2 = ([string][char]0x2588) * 2      # solid block
$G2 = ([string][char]0x2591) * 2      # ghost piece
$E2 = ([string][char]0x00B7) + " "    # empty cell dot

# ------------------------------------------------------------------ themes
$themeOrder = @("classic", "cyber", "sunset", "ice")
$themes = @{
    "classic" = @{ Name = "Classic"
        Piece  = @((Mk 137,220,235), (Mk 249,226,175), (Mk 203,166,247), (Mk 166,227,161), (Mk 243,139,168), (Mk 137,180,250), (Mk 250,179,135))
        Wall   = (Mk 108,112,134); Accent = (Mk 203,166,247) }
    "cyber"   = @{ Name = "Cyber"
        Piece  = @((Mk 116,199,236), (Mk 249,226,175), (Mk 245,194,231), (Mk 148,226,213), (Mk 243,139,168), (Mk 137,180,250), (Mk 203,166,247))
        Wall   = (Mk 137,180,250); Accent = (Mk 245,194,231) }
    "sunset"  = @{ Name = "Sunset"
        Piece  = @((Mk 249,226,175), (Mk 250,179,135), (Mk 243,139,168), (Mk 235,160,172), (Mk 245,194,231), (Mk 203,166,247), (Mk 242,205,205))
        Wall   = (Mk 235,160,172); Accent = (Mk 249,226,175) }
    "ice"     = @{ Name = "Ice"
        Piece  = @((Mk 148,226,213), (Mk 137,220,235), (Mk 116,199,236), (Mk 137,180,250), (Mk 180,190,254), (Mk 203,166,247), (Mk 245,194,231))
        Wall   = (Mk 147,153,178); Accent = (Mk 148,226,213) }
}
$themeIdx = [Math]::Max(0, [Array]::IndexOf($themeOrder, $Theme))

# ------------------------------------------------------------------ modes / scores
$modeOrder  = @("marathon", "sprint", "ultra")
$modeLabels = @{ "marathon" = "MARATHON"; "sprint" = "SPRINT 40"; "ultra" = "ULTRA 2:00" }
$modeIdx    = [Math]::Max(0, [Array]::IndexOf($modeOrder, $Mode))
$startLvl   = $StartLevel

$baseDir = if (-not [string]::IsNullOrWhiteSpace($PSScriptRoot)) { $PSScriptRoot } else { (Get-Location).Path }
$hsFile  = Join-Path $baseDir ".tetris_hs.json"
$scores  = @{ "marathon" = 0; "sprint" = 0; "ultra" = 0 }   # sprint = best time in ms (lower is better)
if (Test-Path $hsFile) {
    try {
        $loaded = Get-Content $hsFile -Raw | ConvertFrom-Json
        foreach ($m in $modeOrder) { if ($null -ne $loaded.$m) { $scores[$m] = [int]$loaded.$m } }
    } catch {}
}
function Save-Scores {
    try {
        [pscustomobject]@{
            marathon = $scores["marathon"]
            sprint   = $scores["sprint"]
            ultra    = $scores["ultra"]
        } | ConvertTo-Json | Set-Content $hsFile -Encoding UTF8
    } catch {}
}

# ------------------------------------------------------------------ pieces
# order: I O T S Z J L   (index 0..6, board value = index + 1)
$boxN = @(4, 2, 3, 3, 3, 3, 3)
$base = @(
    @(0,1, 1,1, 2,1, 3,1),
    @(0,0, 1,0, 0,1, 1,1),
    @(1,0, 0,1, 1,1, 2,1),
    @(1,0, 2,0, 0,1, 1,1),
    @(0,0, 1,0, 1,1, 2,1),
    @(0,0, 0,1, 1,1, 2,1),
    @(2,0, 0,1, 1,1, 2,1)
)
$rots = @()
for ($p = 0; $p -lt 7; $p++) {
    $n = $boxN[$p]
    $states = @()
    $cur = [int[]]$base[$p]
    for ($r = 0; $r -lt 4; $r++) {
        $states += , $cur
        $nxt = [int[]]::new(8)
        for ($i = 0; $i -lt 4; $i++) {
            $nxt[2 * $i]     = $n - 1 - $cur[2 * $i + 1]
            $nxt[2 * $i + 1] = $cur[2 * $i]
        }
        $cur = $nxt
    }
    $rots += , $states
}
$kicks = @(@(0,0), @(-1,0), @(1,0), @(0,-1), @(-2,0), @(2,0), @(-1,-1), @(1,-1), @(0,-2))

$keyMap = @{
    LeftArrow = 'left'; A = 'left'; RightArrow = 'right'; D = 'right'
    DownArrow = 'soft'; S = 'soft'; UpArrow = 'cw'; X = 'cw'; W = 'cw'; Z = 'ccw'
    C = 'hold'; H = 'hold'; Spacebar = 'drop'; P = 'pause'; T = 'theme'; Q = 'quit'; Escape = 'menu'
}

# ------------------------------------------------------------------ helpers
function Put-At($sb, [int]$row, [int]$col, [string]$str) {
    [void]$sb.Append("$esc[$row;${col}H$str$reset")
}

function Write-Centered($sb, [int]$row, [int]$winW, [string]$visible, [string]$styled) {
    [int]$col = [Math]::Max(2, [int](($winW - $visible.Length) / 2))
    [void]$sb.Append("$esc[$row;${col}H$styled$reset")
}

function Format-Time([double]$ms) {
    if ($ms -lt 0) { $ms = 0 }
    $mi = [int][Math]::Floor($ms / 60000)
    $se = [int][Math]::Floor(($ms % 60000) / 1000)
    $ce = [int][Math]::Floor(($ms % 1000) / 10)
    return ('{0}:{1:00}.{2:00}' -f $mi, $se, $ce)
}

function Get-GravityMs([int]$lvl) {
    $v = [Math]::Pow((0.8 - ($lvl - 1) * 0.007), ($lvl - 1)) * 1000.0
    return [Math]::Max(16.0, $v)
}

function Test-Fit([int[]]$board, [int[]]$cells, [int]$px, [int]$py) {
    for ($i = 0; $i -lt 8; $i += 2) {
        $x = $px + $cells[$i]
        $y = $py + $cells[$i + 1]
        if ($x -lt 0 -or $x -ge 10 -or $y -ge 20) { return $false }
        if ($y -ge 0 -and $board[$y * 10 + $x] -ne 0) { return $false }
    }
    return $true
}

function Add-Bag($queue) {
    $bag = 0..6
    for ($i = 6; $i -gt 0; $i--) {
        $j = $rand.Next(0, $i + 1)
        $t = $bag[$i]; $bag[$i] = $bag[$j]; $bag[$j] = $t
    }
    foreach ($b in $bag) { $queue.Add([int]$b) }
}

function New-State([string]$modeKey, [int]$lvl) {
    $q = [System.Collections.Generic.List[int]]::new()
    Add-Bag $q
    Add-Bag $q
    return @{
        mode = $modeKey; board = [int[]]::new(200); queue = $q
        piece = 0; rot = 0; px = 3; py = 0; hold = -1; canHold = $true
        score = 0; lines = 0; level = $lvl; startLevel = $lvl; combo = -1; b2b = $false
        elapsed = 0.0; gravAcc = 0.0; lockMs = 0.0; onGround = $false; resets = 0; lowest = 0
        phase = 'play'; flashRows = @(); flashMs = 0.0; lockedAt = 0.0
        msg = ''; msg2 = ''; msgUntil = 0.0
        paused = $false; overlay = @(); hideBoard = $false
        ended = $false; endText = ''; won = $false; newBest = $false
        lastW = 0; lastH = 0
    }
}

function Next-Piece($S) {
    if ($S.queue.Count -lt 7) { Add-Bag $S.queue }
    $p = $S.queue[0]
    $S.queue.RemoveAt(0)
    return $p
}

function Spawn-Piece($S, [int]$p) {
    $S.piece = $p
    $S.rot = 0
    $S.px = if ($p -eq 1) { 4 } else { 3 }
    $S.py = if ($p -eq 0) { -1 } else { 0 }
    $S.lowest = $S.py; $S.resets = 0; $S.onGround = $false; $S.lockMs = 0.0; $S.gravAcc = 0.0
    if (-not (Test-Fit $S.board $rots[$p][0] $S.px $S.py)) {
        $S.ended = $true
        $S.endText = 'TOP OUT!'
    }
}

function Next-Spawn($S) {
    $p = Next-Piece $S
    Spawn-Piece $S $p
    $S.canHold = $true
}

function Try-Move($S, [int]$ddx, [int]$ddy) {
    $cells = $rots[$S.piece][$S.rot]
    if (Test-Fit $S.board $cells ($S.px + $ddx) ($S.py + $ddy)) {
        $S.px += $ddx
        $S.py += $ddy
        if ($S.py -gt $S.lowest) { $S.lowest = $S.py; $S.resets = 0 }
        if ($S.onGround -and $S.resets -lt 15) { $S.lockMs = 0.0; $S.resets++ }
        return $true
    }
    return $false
}

function Try-Rotate($S, [int]$dir) {
    if ($S.piece -eq 1) { return $false }
    $nr = ($S.rot + $dir + 4) % 4
    $cells = $rots[$S.piece][$nr]
    foreach ($k in $kicks) {
        $tx = $S.px + $k[0]
        $ty = $S.py + $k[1]
        if (Test-Fit $S.board $cells $tx $ty) {
            $S.rot = $nr; $S.px = $tx; $S.py = $ty
            if ($S.py -gt $S.lowest) { $S.lowest = $S.py; $S.resets = 0 }
            if ($S.onGround -and $S.resets -lt 15) { $S.lockMs = 0.0; $S.resets++ }
            return $true
        }
    }
    return $false
}

function Do-Hold($S) {
    if (-not $S.canHold) { return }
    $cur = $S.piece
    if ($S.hold -ge 0) { $p = $S.hold } else { $p = Next-Piece $S }
    $S.hold = $cur
    Spawn-Piece $S $p
    $S.canHold = $false
}

function Lock-Piece($S) {
    $cells = $rots[$S.piece][$S.rot]
    $val = $S.piece + 1
    for ($i = 0; $i -lt 8; $i += 2) {
        $x = $S.px + $cells[$i]
        $y = $S.py + $cells[$i + 1]
        if ($y -lt 0) { $S.ended = $true; $S.endText = 'TOP OUT!'; return }
        $S.board[$y * 10 + $x] = $val
    }
    $full = @()
    for ($r = 0; $r -lt 20; $r++) {
        $isFull = $true
        for ($c = 0; $c -lt 10; $c++) {
            if ($S.board[$r * 10 + $c] -eq 0) { $isFull = $false; break }
        }
        if ($isFull) { $full += $r }
    }
    if ($full.Count -gt 0) {
        $S.phase = 'clear'
        $S.flashRows = $full
        $S.flashMs = 0.0
        $S.lockedAt = $S.elapsed
    } else {
        $S.combo = -1
        Next-Spawn $S
    }
}

function Hard-Drop($S) {
    $cells = $rots[$S.piece][$S.rot]
    $n = 0
    while (Test-Fit $S.board $cells $S.px ($S.py + 1)) { $S.py++; $n++ }
    $S.score += 2 * $n
    Lock-Piece $S
}

function Finish-Clear($S) {
    $n = $S.flashRows.Count
    $nb = [int[]]::new(200)
    $dst = 19
    for ($r = 19; $r -ge 0; $r--) {
        if ($S.flashRows -contains $r) { continue }
        [Array]::Copy($S.board, $r * 10, $nb, $dst * 10, 10)
        $dst--
    }
    $S.board = $nb
    $S.lines += $n

    $lvl = $S.level
    $pts = @(0, 100, 300, 500, 800)[$n] * $lvl
    $wasB2b = $S.b2b
    if ($n -eq 4 -and $wasB2b) { $pts = [int]($pts * 1.5) }
    $S.b2b = ($n -eq 4)
    $S.combo++
    if ($S.combo -gt 0) { $pts += 50 * $S.combo * $lvl }

    $empty = $true
    foreach ($v in $nb) { if ($v -ne 0) { $empty = $false; break } }
    if ($empty) { $pts += 1000 * $lvl }

    $S.score += $pts
    $names = @('', 'SINGLE', 'DOUBLE', 'TRIPLE', 'TETRIS!')
    $label = $names[$n]
    if ($n -eq 4 -and $wasB2b) { $label = 'B2B TETRIS!' }
    if ($empty) { $label = 'PERFECT CLEAR!' }
    $S.msg = $label
    $S.msg2 = "+$pts"
    $S.msgUntil = $S.elapsed + 1800

    $S.level = [Math]::Min(15, $S.startLevel + [int][Math]::Floor($S.lines / 10))
    $S.phase = 'play'
    $S.flashRows = @()

    if ($S.mode -eq 'sprint' -and $S.lines -ge 40) {
        $S.ended = $true; $S.won = $true; $S.endText = '40 LINES!'
        $S.elapsed = $S.lockedAt
        return
    }
    Next-Spawn $S
}

function Commit-Score($S) {
    $m = $S.mode
    $new = $false
    if ($m -eq 'sprint') {
        if ($S.won) {
            $ms = [int]$S.elapsed
            if ($scores['sprint'] -le 0 -or $ms -lt $scores['sprint']) { $scores['sprint'] = $ms; $new = $true }
        }
    } elseif ($S.score -gt $scores[$m]) {
        $scores[$m] = $S.score; $new = $true
    }
    if ($new) { Save-Scores }
    $S.newBest = $new
}

# ------------------------------------------------------------------ rendering
function Draw-Mini($sb, [int]$row, [int]$col, [int]$p, [string]$color) {
    [void]$sb.Append("$esc[$row;${col}H        $esc[$($row + 1);${col}H        ")
    if ($p -lt 0) { return }
    $cells = $rots[$p][0]
    $minX = 99; $minY = 99; $maxX = -1
    for ($i = 0; $i -lt 8; $i += 2) {
        $x = $cells[$i]; $y = $cells[$i + 1]
        if ($x -lt $minX) { $minX = $x }
        if ($y -lt $minY) { $minY = $y }
        if ($x -gt $maxX) { $maxX = $x }
    }
    $off = 4 - ($maxX - $minX + 1)
    for ($i = 0; $i -lt 8; $i += 2) {
        $cx = $col + $off + 2 * ($cells[$i] - $minX)
        $cy = $row + ($cells[$i + 1] - $minY)
        [void]$sb.Append("$esc[$cy;${cx}H$color$B2")
    }
    [void]$sb.Append($reset)
}

function Render-Game($S) {
    [int]$w = [Math]::Max(68, [int]$Host.UI.RawUI.WindowSize.Width)
    [int]$h = [Math]::Max(26, [int]$Host.UI.RawUI.WindowSize.Height)
    if ($w -ne $S.lastW -or $h -ne $S.lastH) {
        [Console]::Write("$esc[2J")
        $S.lastW = $w; $S.lastH = $h
    }
    $t    = $themes[$themeOrder[$script:themeIdx]]
    $pc   = $t.Piece
    $wall = $t.Wall
    $acc  = $t.Accent

    [int]$lx = [Math]::Max(1, [int](($w - 56) / 2))
    [int]$bx = $lx + 16
    [int]$rx = $bx + 24
    [int]$oy = [Math]::Max(1, [int](($h - 25) / 2))

    $sb = New-Object System.Text.StringBuilder

    # ---- title
    $modeLabel = $modeLabels[$S.mode]
    Put-At $sb $oy $lx ($acc + "TETRIS  " + $sub + $modeLabel + "      ")

    # ---- board contents
    if ($S.hideBoard) {
        $disp = [int[]]::new(200)
    } else {
        $disp = [int[]]$S.board.Clone()
        if ($S.phase -eq 'play' -and -not $S.ended) {
            $cells = $rots[$S.piece][$S.rot]
            $gy = $S.py
            while (Test-Fit $S.board $cells $S.px ($gy + 1)) { $gy++ }
            for ($i = 0; $i -lt 8; $i += 2) {
                $y = $gy + $cells[$i + 1]
                if ($y -ge 0) { $disp[$y * 10 + $S.px + $cells[$i]] = -($S.piece + 1) }
            }
            for ($i = 0; $i -lt 8; $i += 2) {
                $y = $S.py + $cells[$i + 1]
                if ($y -ge 0) { $disp[$y * 10 + $S.px + $cells[$i]] = $S.piece + 1 }
            }
        }
    }

    $border = "+" + ("-" * 20) + "+"
    Put-At $sb ($oy + 1) $bx ($wall + $border)
    for ($r = 0; $r -lt 20; $r++) {
        $isFlash = ($S.flashRows.Count -gt 0) -and ($S.flashRows -contains $r)
        [void]$sb.Append("$esc[$($oy + 2 + $r);${bx}H$wall|")
        $curCol = ""
        for ($c = 0; $c -lt 10; $c++) {
            $v = $disp[$r * 10 + $c]
            if ($isFlash)     { $col = $white;          $g = $B2 }
            elseif ($v -gt 0) { $col = $pc[$v - 1];     $g = $B2 }
            elseif ($v -lt 0) { $col = $pc[-$v - 1];    $g = $G2 }
            else              { $col = $dim;            $g = $E2 }
            if ($col -ne $curCol) { [void]$sb.Append($col); $curCol = $col }
            [void]$sb.Append($g)
        }
        [void]$sb.Append("$wall|$reset")
    }
    Put-At $sb ($oy + 22) $bx ($wall + $border)

    # ---- overlay text (pause / countdown / game over)
    if ($S.overlay.Count -gt 0) {
        for ($i = 0; $i -lt $S.overlay.Count; $i++) {
            $line = " " + $S.overlay[$i] + " "
            [int]$oc = $bx + 1 + [int]((20 - $line.Length) / 2)
            Put-At $sb ($oy + 10 + $i) $oc ("$esc[7m" + $acc + $line)
        }
    }

    # ---- left panel
    Put-At $sb ($oy + 2) $lx ($sub + "HOLD".PadRight(14))
    $holdColor = if ($S.canHold) { if ($S.hold -ge 0) { $pc[$S.hold] } else { $dim } } else { $dim }
    Draw-Mini $sb ($oy + 3) $lx $S.hold $holdColor

    $bestVal = $scores[$S.mode]
    if ($S.mode -eq 'sprint') {
        $bestStr = if ($bestVal -gt 0) { Format-Time $bestVal } else { "--" }
        $timeStr = Format-Time $S.elapsed
        $linesStr = "$($S.lines)/40"
    } else {
        $bestStr = [string][Math]::Max($bestVal, $S.score)
        $timeStr = if ($S.mode -eq 'ultra') { Format-Time (120000 - $S.elapsed) } else { Format-Time $S.elapsed }
        $linesStr = [string]$S.lines
    }
    Put-At $sb ($oy + 7)  $lx ($sub + "SCORE".PadRight(14))
    Put-At $sb ($oy + 8)  $lx ($text + ([string]$S.score).PadRight(14))
    Put-At $sb ($oy + 10) $lx ($sub + "LEVEL".PadRight(14))
    Put-At $sb ($oy + 11) $lx ($yellow + ([string]$S.level).PadRight(14))
    Put-At $sb ($oy + 13) $lx ($sub + "LINES".PadRight(14))
    Put-At $sb ($oy + 14) $lx ($text + $linesStr.PadRight(14))
    Put-At $sb ($oy + 16) $lx ($sub + "BEST".PadRight(14))
    Put-At $sb ($oy + 17) $lx ($yellow + $bestStr.PadRight(14))
    Put-At $sb ($oy + 19) $lx ($sub + "TIME".PadRight(14))
    Put-At $sb ($oy + 20) $lx ($sapph + $timeStr.PadRight(14))

    # ---- right panel
    Put-At $sb ($oy + 2) $rx ($sub + "NEXT".PadRight(16))
    for ($i = 0; $i -lt 3; $i++) {
        $np = $S.queue[$i]
        Draw-Mini $sb ($oy + 3 + 3 * $i) $rx $np $pc[$np]
    }
    $comboStr = if ($S.combo -gt 0) { "COMBO x$($S.combo)" } else { "" }
    $b2bStr   = if ($S.b2b) { "BACK-TO-BACK" } else { "" }
    Put-At $sb ($oy + 13) $rx ($acc + $comboStr.PadRight(16))
    Put-At $sb ($oy + 14) $rx ($green + $b2bStr.PadRight(16))
    if ($S.elapsed -lt $S.msgUntil) {
        Put-At $sb ($oy + 16) $rx ($yellow + $S.msg.PadRight(16))
        Put-At $sb ($oy + 17) $rx ($text + $S.msg2.PadRight(16))
    } else {
        Put-At $sb ($oy + 16) $rx (" " * 16)
        Put-At $sb ($oy + 17) $rx (" " * 16)
    }
    $ctl = @("Left/Right  Move", "Up / X   Rotate", "Z    Rotate back", "Down  Soft drop", "Space Hard drop", "C        Hold")
    for ($i = 0; $i -lt $ctl.Count; $i++) {
        Put-At $sb ($oy + 18 + $i) $rx ($dim + $ctl[$i].PadRight(16))
    }
    Put-At $sb ($oy + 24) $lx ($dim + "[P] Pause  [T] Theme  [Esc] Menu  [Q] Quit")

    [Console]::Write($sb.ToString())
}

# ------------------------------------------------------------------ menu
function Show-Menu {
    [Console]::Write("$esc[2J")
    $logo = @(
        ' _____ _____ _____ ____  ___ ____  ',
        '|_   _| ____|_   _|  _ \|_ _/ ___| ',
        '  | | |  _|   | | | |_) || |\___ \ ',
        '  | | | |___  | | |  _ < | | ___) |',
        '  |_| |_____| |_| |_| \_\___|____/ '
    )
    $menuLabels = @("MARATHON", "SPRINT 40", "ULTRA 2:00")
    $hints = @(
        "Endless. Clear lines, level up, chase a high score.",
        "Race to clear 40 lines as fast as you can.",
        "Score as many points as possible in 2 minutes."
    )
    while ($true) {
        [int]$w = [Math]::Max(68, [int]$Host.UI.RawUI.WindowSize.Width)
        [int]$h = [Math]::Max(26, [int]$Host.UI.RawUI.WindowSize.Height)
        [Console]::Write("$esc[2J")
        $t    = $themes[$themeOrder[$script:themeIdx]]
        $pc   = $t.Piece
        $tWall = $t.Wall
        $tAcc  = $t.Accent

        [int]$boxW = 66
        [int]$bx   = [Math]::Max(2, [int](($w - $boxW) / 2))
        [int]$by   = [Math]::Max(1, [int](($h - 21) / 2))
        $sb = New-Object System.Text.StringBuilder
        $edge = "+" + ("-" * ($boxW - 2)) + "+"
        [void]$sb.Append("$esc[$by;${bx}H$tWall$edge$reset")
        for ($br = 1; $br -le 19; $br++) {
            [void]$sb.Append("$esc[$($by + $br);${bx}H$tWall|" + (" " * ($boxW - 2)) + "|$reset")
        }
        [void]$sb.Append("$esc[$($by + 20);${bx}H$tWall$edge$reset")

        for ($i = 0; $i -lt 5; $i++) {
            Write-Centered $sb ($by + 1 + $i) $w $logo[$i] ($pc[$i] + $logo[$i])
        }

        $plain = ""; $styled = ""
        for ($i = 0; $i -lt 3; $i++) {
            if ($i -eq $script:modeIdx) {
                $plain  += "[" + $menuLabels[$i] + "]  "
                $styled += $tAcc + "[" + $menuLabels[$i] + "]" + $reset + "  "
            } else {
                $plain  += " " + $menuLabels[$i] + "   "
                $styled += $sub + " " + $menuLabels[$i] + " " + $reset + "  "
            }
        }
        Write-Centered $sb ($by + 7) $w "SELECT MODE (1-3 / Left-Right)" ($text + "SELECT MODE " + $dim + "(1-3 / Left-Right)")
        Write-Centered $sb ($by + 8) $w $plain.TrimEnd() $styled.TrimEnd()
        Write-Centered $sb ($by + 9) $w $hints[$script:modeIdx] ($sub + $hints[$script:modeIdx])

        $optPlain  = "Start level [L]: $($script:startLvl)    Theme [T]: $($t.Name)"
        $optStyled = $text + "Start level " + $dim + "[L]" + $text + ": " + $yellow + $script:startLvl + "    " + $text + "Theme " + $dim + "[T]" + $text + ": " + $tAcc + $t.Name
        Write-Centered $sb ($by + 11) $w $optPlain $optStyled

        $mk = $modeOrder[$script:modeIdx]
        $bv = $scores[$mk]
        $bestTxt = if ($mk -eq 'sprint') { if ($bv -gt 0) { Format-Time $bv } else { "--" } } else { [string]$bv }
        Write-Centered $sb ($by + 12) $w "PERSONAL BEST ($($modeLabels[$mk])): $bestTxt" ($text + "PERSONAL BEST ($($modeLabels[$mk])): " + $yellow + $bestTxt)

        $c1 = "Move: Left/Right   Rotate: Up/X   Rotate back: Z"
        $c2 = "Soft drop: Down   Hard drop: Space   Hold: C"
        $c3 = "Pause: P   Theme: T   Menu: Esc   Quit: Q"
        Write-Centered $sb ($by + 14) $w $c1 ($sub + $c1)
        Write-Centered $sb ($by + 15) $w $c2 ($sub + $c2)
        Write-Centered $sb ($by + 16) $w $c3 ($sub + $c3)

        $go = "Press [Enter] or [Space] to Start   [Q] Quit"
        Write-Centered $sb ($by + 18) $w $go ($tAcc + "Press [Enter] or [Space] to Start   " + $dim + "[Q] Quit")
        [Console]::Write($sb.ToString())

        $mkey = [Console]::ReadKey($true)
        switch ($mkey.Key) {
            'Q'          { return 'quit' }
            'Escape'     { return 'quit' }
            'LeftArrow'  { $script:modeIdx = ($script:modeIdx + 2) % 3 }
            'A'          { $script:modeIdx = ($script:modeIdx + 2) % 3 }
            'RightArrow' { $script:modeIdx = ($script:modeIdx + 1) % 3 }
            'D'          { $script:modeIdx = ($script:modeIdx + 1) % 3 }
            'D1'         { $script:modeIdx = 0 }
            'D2'         { $script:modeIdx = 1 }
            'D3'         { $script:modeIdx = 2 }
            'L'          { $script:startLvl = if ($script:startLvl -ge 15) { 1 } else { $script:startLvl + 1 } }
            'T'          { $script:themeIdx = ($script:themeIdx + 1) % $themeOrder.Count }
            'Enter'      { return 'start' }
            'Spacebar'   { return 'start' }
        }
    }
}

# ------------------------------------------------------------------ game loop
function Run-Game([string]$modeKey, [int]$lvl) {
    $S = New-State $modeKey $lvl
    [Console]::Write("$esc[2J")

    # countdown
    $S.hideBoard = $true
    foreach ($n in 3, 2, 1) {
        $S.overlay = @("$n")
        Render-Game $S
        Start-Sleep -Milliseconds 650
    }
    while ([Console]::KeyAvailable) { [void][Console]::ReadKey($true) }
    $S.overlay = @()
    $S.hideBoard = $false
    Next-Spawn $S

    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    $last = $sw.Elapsed.TotalMilliseconds
    $lastRender = -1000.0
    $dirty = $true

    while ($true) {
        $nowMs = $sw.Elapsed.TotalMilliseconds
        $dt = $nowMs - $last
        $last = $nowMs
        if ($dt -gt 100) { $dt = 100 }

        # ---- input
        while ([Console]::KeyAvailable) {
            $key = [Console]::ReadKey($true)
            $action = $keyMap[$key.Key.ToString()]
            $canAct = (-not $S.paused) -and ($S.phase -eq 'play') -and (-not $S.ended)
            switch ($action) {
                'quit'  { Commit-Score $S; return 'quit' }
                'menu'  { Commit-Score $S; return 'menu' }
                'pause' {
                    if (-not $S.ended) {
                        $S.paused = -not $S.paused
                        if ($S.paused) { $S.overlay = @("PAUSED", "P to resume"); $S.hideBoard = $true }
                        else           { $S.overlay = @(); $S.hideBoard = $false }
                    }
                }
                'theme' { $script:themeIdx = ($script:themeIdx + 1) % $themeOrder.Count }
                'left'  { if ($canAct) { [void](Try-Move $S (-1) 0) } }
                'right' { if ($canAct) { [void](Try-Move $S 1 0) } }
                'soft'  { if ($canAct) { if (Try-Move $S 0 1) { $S.score += 1; $S.gravAcc = 0.0 } } }
                'cw'    { if ($canAct) { [void](Try-Rotate $S 1) } }
                'ccw'   { if ($canAct) { [void](Try-Rotate $S (-1)) } }
                'hold'  { if ($canAct) { Do-Hold $S } }
                'drop'  { if ($canAct) { Hard-Drop $S } }
            }
            $dirty = $true
        }

        # ---- update
        if (-not $S.paused -and -not $S.ended) {
            $S.elapsed += $dt
            if ($S.phase -eq 'clear') {
                $S.flashMs += $dt
                if ($S.flashMs -ge 240) { Finish-Clear $S }
            } elseif ($S.mode -eq 'ultra' -and $S.elapsed -ge 120000) {
                $S.elapsed = 120000
                $S.ended = $true
                $S.endText = "TIME'S UP!"
            } else {
                $cells = $rots[$S.piece][$S.rot]
                if (Test-Fit $S.board $cells $S.px ($S.py + 1)) {
                    $S.onGround = $false
                    $S.gravAcc += $dt
                    $g = Get-GravityMs $S.level
                    $guard = 0
                    while ($S.gravAcc -ge $g -and $guard -lt 25) {
                        if (Try-Move $S 0 1) { $S.gravAcc -= $g; $guard++ } else { break }
                    }
                    if ($guard -ge 25) { $S.gravAcc = 0.0 }
                } else {
                    $S.gravAcc = 0.0
                    if (-not $S.onGround) {
                        $S.onGround = $true
                        if ($S.resets -lt 15) { $S.lockMs = 0.0 }
                    }
                    $S.lockMs += $dt
                    if ($S.lockMs -ge 500) { Lock-Piece $S }
                }
            }
            $dirty = $true
        }

        # ---- end of round
        if ($S.ended) {
            Commit-Score $S
            $lines = @($S.endText)
            if ($S.mode -eq 'sprint' -and $S.won) { $lines += (Format-Time $S.elapsed) }
            else { $lines += ("SCORE " + $S.score) }
            if ($S.newBest) { $lines += 'NEW BEST!' }
            $lines += '[R] Retry [M] Menu'
            $lines += '[Q] Quit'
            $S.overlay = $lines
            Render-Game $S
            Start-Sleep -Milliseconds 700
            while ([Console]::KeyAvailable) { [void][Console]::ReadKey($true) }
            while ($true) {
                $gk = [Console]::ReadKey($true)
                switch ($gk.Key) {
                    'Q'      { return 'quit' }
                    'M'      { return 'menu' }
                    'Escape' { return 'menu' }
                    'R'      { return 'retry' }
                    'Enter'  { return 'retry' }
                }
            }
        }

        # ---- draw
        if ($dirty -and (($nowMs - $lastRender) -ge 30)) {
            Render-Game $S
            $lastRender = $nowMs
            $dirty = $false
        }
        Start-Sleep -Milliseconds 8
    }
}

# ------------------------------------------------------------------ main
[Console]::Write("$esc[?25l$esc[2J")
try {
    $screen = 'menu'
    while ($true) {
        if ($screen -eq 'menu') {
            $choice = Show-Menu
            if ($choice -eq 'quit') { break }
        }
        $result = Run-Game $modeOrder[$modeIdx] $startLvl
        if ($result -eq 'quit') { break }
        $screen = if ($result -eq 'retry') { 'game' } else { 'menu' }
    }
} finally {
    [Console]::Write("$reset$esc[2J$esc[H$esc[?25h")
}
