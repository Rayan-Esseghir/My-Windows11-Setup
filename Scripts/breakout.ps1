<#
 BREAKOUT for PowerShell  (pwsh 7+ recommended, Windows Terminal looks best)
 Needs a terminal of at least 66 columns x 30 rows.

 Run:   pwsh ./breakout.ps1
        pwsh ./breakout.ps1 -Mode versus -Theme retro -Speed hyper

 MODES
   classic  solo, 8 hand-made levels then endless random ones, 3 lives
   endless  new brick rows keep pushing down - don't let the wall reach you
   blitz    90 seconds, smash as much as you can
   chaos    two balls, power-ups everywhere
   coop     2 players, 2 paddles on the same side, shared lives
   versus   2 players: P1 bottom, P2 top. Lose all your lives and you lose
   cpu      you (bottom) vs the computer (top)

 CONTROLS
   P1: A / D  (single player: also Left / Right)      P2: Left / Right
   Launch ball: Space / W / Up / Enter     P pause   T theme   Esc menu   Q quit

 POWER-UPS (catch the falling capsules)
   [W] wide paddle   [M] multi-ball   [S] slow ball (solo) / shrink rival (versus)
   [F] fireball - smashes through everything   [L] extra life (blitz: +8 seconds)
 BRICKS:  tough bricks need 2-3 hits, grey steel bricks are unbreakable, * bombs blow up neighbours.
 NOTE: on Windows the paddles read real held keys (2 players can hold keys at once).
       On other systems key-repeat is used, so 2-player works best on Windows.
#>
param(
    [ValidateSet("classic", "endless", "blitz", "chaos", "coop", "versus", "cpu")]
    [string]$Mode = "classic",
    [ValidateSet("neon", "retro", "ocean", "candy")]
    [string]$Theme = "neon",
    [ValidateSet("chill", "normal", "hyper")]
    [string]$Speed = "normal",
    [switch]$NoAsyncKeys
)

$esc   = [char]27
$reset = "$esc[0m"
$rand  = [System.Random]::new()
try { [Console]::OutputEncoding = [System.Text.Encoding]::UTF8 } catch {}

function Mk([int[]]$rgb) { return "$esc[38;2;$($rgb[0]);$($rgb[1]);$($rgb[2])m" }

# ------------------------------------------------------------------ constants
$FLW = 60; $FLH = 24            # playfield size (cells)
$FW  = 62; $FH  = 26            # playfield + border
$NB  = $FW * $FH
$testSize = $null               # (tests only)

# ------------------------------------------------------------------ real key state (Windows)
$useAsync = $false
if (-not $NoAsyncKeys) {
    try {
        if ($PSVersionTable.PSEdition -eq 'Desktop' -or $IsWindows) {
            Add-Type -Namespace BrkWin -Name Keys -MemberDefinition '[System.Runtime.InteropServices.DllImport("user32.dll")] public static extern short GetAsyncKeyState(int vKey);'
            $useAsync = $true
        }
    } catch { $useAsync = $false }
}

# ------------------------------------------------------------------ text colours
$red    = Mk 243, 139, 168
$yellow = Mk 249, 226, 175
$sapph  = Mk 116, 199, 236
$green  = Mk 166, 227, 161
$text   = Mk 205, 214, 244
$sub    = Mk 166, 173, 200
$dim    = Mk 88, 91, 112

# ------------------------------------------------------------------ palette (cell buffer colours)
$palette  = [System.Collections.Generic.List[string]]::new()
$palCache = @{}
[void]$palette.Add($reset)
$palCache[''] = 0
function Get-Pal([string]$style) {
    if ($palCache.ContainsKey($style)) { return $palCache[$style] }
    [void]$palette.Add("$esc[0m$style")
    $i = $palette.Count - 1
    $palCache[$style] = $i
    return $i
}

# ------------------------------------------------------------------ themes
$themeOrder = @("neon", "retro", "ocean", "candy")
$themes = @{
    "neon"  = @{ Name = "Neon"
        Rows = @(@(243,139,168), @(250,179,135), @(249,226,175), @(166,227,161), @(148,226,213), @(116,199,236), @(137,180,250), @(203,166,247))
        Pad1 = @(116,199,236); Pad2 = @(250,179,135); Ball = @(255,255,255); Wall = @(108,112,134); Accent = @(203,166,247) }
    "retro" = @{ Name = "Retro"
        Rows = @(@(255,95,87), @(255,140,50), @(255,200,40), @(190,225,50), @(60,210,110), @(40,190,200), @(110,130,255), @(190,110,255))
        Pad1 = @(255,200,40); Pad2 = @(60,210,110); Ball = @(255,255,255); Wall = @(130,130,130); Accent = @(255,200,40) }
    "ocean" = @{ Name = "Ocean"
        Rows = @(@(148,226,213), @(137,220,235), @(116,199,236), @(137,180,250), @(116,160,240), @(180,190,254), @(150,170,220), @(120,200,200))
        Pad1 = @(137,220,235); Pad2 = @(180,190,254); Ball = @(255,255,255); Wall = @(95,125,170); Accent = @(148,226,213) }
    "candy" = @{ Name = "Candy"
        Rows = @(@(245,194,231), @(243,139,168), @(250,179,135), @(249,226,175), @(203,166,247), @(180,190,254), @(242,205,205), @(235,160,172))
        Pad1 = @(245,194,231); Pad2 = @(249,226,175); Ball = @(255,255,255); Wall = @(170,120,160); Accent = @(245,194,231) }
}
$themeIdx = [Math]::Max(0, [Array]::IndexOf($themeOrder, $Theme))
$cl = @{}
$accRaw = ""; $p0Raw = ""; $p1Raw = ""

# ------------------------------------------------------------------ modes / speed
$modeOrder = @("classic", "endless", "blitz", "chaos", "coop", "versus", "cpu")
$modeCfg = @{
    "classic" = @{ Label = "CLASSIC";    Players = 1; Lives = 3; Versus = $false; AI = $false; Levels = $true;  Drop = 0.14; Time = 0;  Desc = "8 hand-made levels, then endless ones. 3 lives. Combos multiply score." }
    "endless" = @{ Label = "ENDLESS";    Players = 1; Lives = 3; Versus = $false; AI = $false; Levels = $false; Drop = 0.14; Time = 0;  Desc = "New rows keep pushing down! Don't let the wall reach your paddle." }
    "blitz"   = @{ Label = "BLITZ 90s";  Players = 1; Lives = 0; Versus = $false; AI = $false; Levels = $true;  Drop = 0.20; Time = 90; Desc = "90 seconds on the clock. Smash as many bricks as you can." }
    "chaos"   = @{ Label = "CHAOS";      Players = 1; Lives = 3; Versus = $false; AI = $false; Levels = $true;  Drop = 0.40; Time = 0;  Desc = "Two balls and power-ups raining down. Total mayhem." }
    "coop"    = @{ Label = "CO-OP";      Players = 2; Lives = 5; Versus = $false; AI = $false; Levels = $true;  Drop = 0.18; Time = 0;  Desc = "Two paddles, shared lives. P1: A/D   P2: Left/Right arrows." }
    "versus"  = @{ Label = "VERSUS";     Players = 2; Lives = 3; Versus = $true;  AI = $false; Levels = $false; Drop = 0.20; Time = 0;  Desc = "P1 bottom (A/D) vs P2 top (arrows). Lose all 3 lives and you lose!" }
    "cpu"     = @{ Label = "VS CPU";     Players = 1; Lives = 3; Versus = $true;  AI = $true;  Levels = $false; Drop = 0.20; Time = 0;  Desc = "You (bottom, A/D or arrows) vs the computer on top. Speed = difficulty." }
}
$speedOrder  = @("chill", "normal", "hyper")
$speedLabels = @{ "chill" = "CHILL"; "normal" = "NORMAL"; "hyper" = "HYPER" }
$speedBase   = @{ "chill" = 11.0; "normal" = 14.0; "hyper" = 18.0 }
$aiSpeedMap  = @{ "chill" = 24.0; "normal" = 34.0; "hyper" = 48.0 }
$aiErrMap    = @{ "chill" = 6.0;  "normal" = 3.0;  "hyper" = 1.0 }
$modeIdx  = [Math]::Max(0, [Array]::IndexOf($modeOrder, $Mode))
$speedIdx = [Math]::Max(0, [Array]::IndexOf($speedOrder, $Speed))

# ------------------------------------------------------------------ high scores
$baseDir = if (-not [string]::IsNullOrWhiteSpace($PSScriptRoot)) { $PSScriptRoot } else { (Get-Location).Path }
$hsFile  = Join-Path $baseDir ".breakout_hs.json"
$scoreKeys = @("classic", "endless", "blitz", "chaos", "coop", "vsP1", "vsP2", "cpuW", "cpuL")
$scores = @{}
foreach ($k in $scoreKeys) { $scores[$k] = 0 }
if (Test-Path $hsFile) {
    try {
        $loaded = Get-Content $hsFile -Raw | ConvertFrom-Json
        foreach ($k in $scoreKeys) { if ($null -ne $loaded.$k) { $scores[$k] = [int]$loaded.$k } }
    } catch {}
}
function Save-Scores {
    try {
        $o = [ordered]@{}
        foreach ($k in $scoreKeys) { $o[$k] = $scores[$k] }
        ([pscustomobject]$o) | ConvertTo-Json | Set-Content $hsFile -Encoding UTF8
    } catch {}
}

# ------------------------------------------------------------------ level patterns
# '.' empty  1/2/3 = hit points  # steel  B bomb
$patterns = @(
    @('1111111111', '1111111111', '2222222222', '2222222222', '1111111111'),
    @('....11....', '...1111...', '..111111..', '.11111111.', '1111111111'),
    @('1.1.1.1.1.', '.2.2.2.2.2', '1.1.1.1.1.', '.2.2.2.2.2', '1.1.1.1.1.'),
    @('#........#', '#.11BB11.#', '#.222222.#', '#.11BB11.#', '#........#'),
    @('....22....', '...2112...', '..211B12..', '...2112...', '....22....'),
    @('3333333333', '..........', '2222222222', '..........', '1111111111'),
    @('..1....1..', '...1..1...', '..111111..', '.11.11.11.', '1111111111', '1.111111.1', '1.1....1.1', '...11.11..'),
    @('B1B1B1B1B1', '1111111111', '2B2B2B2B2B', '2222222222', '3333333333')
)

# ------------------------------------------------------------------ cell buffers
$curG  = [int[]]::new($NB); $curC  = [int[]]::new($NB)
$prevG = [int[]]::new($NB); $prevC = [int[]]::new($NB)
$baseG = [int[]]::new($NB); $baseC = [int[]]::new($NB)
$sbR   = [System.Text.StringBuilder]::new(8192)

function Apply-Theme {
    $t = $themes[$themeOrder[$script:themeIdx]]
    $rows = @()
    foreach ($rgb in $t.Rows) { $rows += (Get-Pal (Mk $rgb)) }
    $script:accRaw = Mk $t.Accent
    $script:p0Raw  = Mk $t.Pad1
    $script:p1Raw  = Mk $t.Pad2
    $script:cl = @{
        rows = $rows
        pad0 = (Get-Pal (Mk $t.Pad1)); pad1 = (Get-Pal (Mk $t.Pad2))
        ball = (Get-Pal (Mk $t.Ball)); wall = (Get-Pal (Mk $t.Wall)); accent = (Get-Pal (Mk $t.Accent))
        t2 = (Get-Pal (Mk 190, 200, 230)); t3 = (Get-Pal (Mk 255, 215, 0))
        steel = (Get-Pal (Mk 108, 112, 134)); bomb = (Get-Pal (Mk 255, 110, 60)); fire = (Get-Pal (Mk 255, 140, 0))
        dim = (Get-Pal $dim); text = (Get-Pal $text)
        overlay = (Get-Pal ("$esc[7m" + (Mk $t.Accent)))
        pu = @{ W = (Get-Pal (Mk 137, 220, 235)); M = (Get-Pal (Mk 249, 226, 175)); S = (Get-Pal (Mk 137, 180, 250)); F = (Get-Pal (Mk 250, 179, 135)); L = (Get-Pal (Mk 166, 227, 161)) }
    }
    # static border
    for ($i = 0; $i -lt $NB; $i++) { $baseG[$i] = 32; $baseC[$i] = 0 }
    $wc = $script:cl.wall
    for ($x = 0; $x -lt $FW; $x++) {
        $baseG[$x] = 0x2550; $baseC[$x] = $wc
        $baseG[($FH - 1) * $FW + $x] = 0x2550; $baseC[($FH - 1) * $FW + $x] = $wc
    }
    for ($y = 0; $y -lt $FH; $y++) {
        $baseG[$y * $FW] = 0x2551; $baseC[$y * $FW] = $wc
        $baseG[$y * $FW + $FW - 1] = 0x2551; $baseC[$y * $FW + $FW - 1] = $wc
    }
    $baseG[0] = 0x2554; $baseG[$FW - 1] = 0x2557
    $baseG[($FH - 1) * $FW] = 0x255A; $baseG[$FH * $FW - 1] = 0x255D
}

function Reset-Prev {
    for ($i = 0; $i -lt $NB; $i++) { $prevG[$i] = -1; $prevC[$i] = -1 }
}

# ------------------------------------------------------------------ small helpers
function Write-Centered($sb, [int]$row, [int]$winW, [string]$visible, [string]$styled) {
    [int]$col = [Math]::Max(2, [int](($winW - $visible.Length) / 2))
    [void]$sb.Append("$esc[$row;${col}H$styled$reset")
}

function Format-Mmss([double]$sec) {
    if ($sec -lt 0) { $sec = 0 }
    $m = [int][Math]::Floor($sec / 60)
    $r = [int][Math]::Floor($sec % 60)
    return ('{0}:{1:00}' -f $m, $r)
}

function Get-WinSize {
    if ($null -ne $script:testSize) { return $script:testSize }
    $wn = 0; $wh = 0
    try { $wn = [int]$Host.UI.RawUI.WindowSize.Width; $wh = [int]$Host.UI.RawUI.WindowSize.Height } catch {}
    return @($wn, $wh)
}

# ------------------------------------------------------------------ bricks
function Count-Remaining($G) {
    $n = 0
    foreach ($v in $G.bhp) { if ($v -gt 0) { $n++ } }
    $G.remaining = $n
}

function Set-Brick($G, [int]$row, [int]$col, [int]$hp, [int]$type) {
    if ($row -lt 0 -or $row -ge $FLH -or $col -lt 0 -or $col -ge 10) { return }
    $i = $row * 10 + $col
    $G.bhp[$i] = $hp
    $G.bmax[$i] = if ($hp -gt 0) { $hp } else { 0 }
    $G.btype[$i] = $type
}

function Clear-Bricks($G) {
    [Array]::Clear($G.bhp, 0, $G.bhp.Length)
    [Array]::Clear($G.bmax, 0, $G.bmax.Length)
    [Array]::Clear($G.btype, 0, $G.btype.Length)
}

function Roll-Brick([double]$tough, [bool]$steel) {
    $r = $rand.NextDouble()
    if ($r -lt 0.05) { return @(1, 1) }                       # bomb
    if ($steel -and $r -lt 0.09) { return @(-1, 0) }          # steel
    $q = $rand.NextDouble()
    if ($q -lt (0.62 - $tough)) { return @(1, 0) }
    if ($q -lt 0.88 - ($tough / 2)) { return @(2, 0) }
    return @(3, 0)
}

function Fill-Random($G, [int]$r0, [int]$rows, [double]$dens, [double]$tough, [bool]$steel, [bool]$vmirror) {
    for ($r = 0; $r -lt $rows; $r++) {
        for ($c = 0; $c -lt 5; $c++) {
            if ($rand.NextDouble() -gt $dens) { continue }
            $b = Roll-Brick $tough $steel
            Set-Brick $G ($r0 + $r) $c $b[0] $b[1]
            Set-Brick $G ($r0 + $r) (9 - $c) $b[0] $b[1]
            if ($vmirror) {
                Set-Brick $G ($r0 + $rows - 1 - $r) $c $b[0] $b[1]
                Set-Brick $G ($r0 + $rows - 1 - $r) (9 - $c) $b[0] $b[1]
            }
        }
    }
}

function Gen-Level($G) {
    Clear-Bricks $G
    $cfg = $G.cfg
    if ($G.mode -eq 'endless') {
        Fill-Random $G 1 5 0.8 0.0 $false $false
    } elseif ($cfg.Versus) {
        Fill-Random $G 8 8 0.75 0.1 $true $true
    } elseif ($G.mode -eq 'chaos' -and $G.level -gt 1) {
        Fill-Random $G 3 7 0.78 ([Math]::Min(0.4, 0.05 * $G.level)) $true $false
    } elseif ($G.level -le $patterns.Count) {
        $pat = $patterns[$G.level - 1]
        for ($r = 0; $r -lt $pat.Count; $r++) {
            for ($c = 0; $c -lt 10; $c++) {
                $ch = $pat[$r][$c]
                switch ($ch) {
                    '#' { Set-Brick $G (3 + $r) $c -1 0 }
                    'B' { Set-Brick $G (3 + $r) $c 1 1 }
                    '1' { Set-Brick $G (3 + $r) $c 1 0 }
                    '2' { Set-Brick $G (3 + $r) $c 2 0 }
                    '3' { Set-Brick $G (3 + $r) $c 3 0 }
                }
            }
        }
    } else {
        Fill-Random $G 3 (5 + [Math]::Min(4, [int](($G.level - 8) / 2))) 0.8 ([Math]::Min(0.4, 0.04 * $G.level)) $true $false
    }
    Count-Remaining $G
    if ($G.remaining -le 0) { Set-Brick $G 4 4 1 0; Set-Brick $G 4 5 1 0; Count-Remaining $G }
}

function Shift-Down($G) {
    for ($r = $FLH - 1; $r -ge 1; $r--) {
        [Array]::Copy($G.bhp, ($r - 1) * 10, $G.bhp, $r * 10, 10)
        [Array]::Copy($G.bmax, ($r - 1) * 10, $G.bmax, $r * 10, 10)
        [Array]::Copy($G.btype, ($r - 1) * 10, $G.btype, $r * 10, 10)
    }
    for ($c = 0; $c -lt 10; $c++) { Set-Brick $G 0 $c 0 0 }
    $made = 0
    for ($c = 0; $c -lt 5; $c++) {
        if ($rand.NextDouble() -gt 0.78) { continue }
        $b = Roll-Brick ([Math]::Min(0.35, $G.time / 400.0)) $false
        Set-Brick $G 0 $c $b[0] $b[1]; Set-Brick $G 0 (9 - $c) $b[0] $b[1]
        $made++
    }
    if ($made -eq 0) { Set-Brick $G 0 4 1 0; Set-Brick $G 0 5 1 0 }
    Count-Remaining $G
    # push balls out of freshly filled cells
    foreach ($b in $G.balls) {
        if ($b.stuck) { continue }
        $cy = [int][Math]::Floor($b.y)
        while ($cy -gt 0 -and $G.bhp[$cy * 10 + [int][Math]::Floor([int][Math]::Floor($b.x) / 6)] -ne 0) { $cy--; $b.y = $cy + 0.5 }
    }
    # did the wall reach the paddle?
    $limit = $G.pads[0].y - 1
    for ($i = $limit * 10; $i -lt 10 * $FLH; $i++) {
        if ($G.bhp[$i] -ne 0) { $G.ended = $true; $G.endText = 'THE WALL FELL!'; break }
    }
}

# ------------------------------------------------------------------ game state
function New-Game([string]$modeKey, [string]$speedKey) {
    $cfg = $modeCfg[$modeKey]
    $G = @{
        mode = $modeKey; cfg = $cfg; speedKey = $speedKey
        time = 0.0; phase = 'play'; phaseT = 0.0; paused = $false
        bhp = [int[]]::new(10 * $FLH); bmax = [int[]]::new(10 * $FLH); btype = [int[]]::new(10 * $FLH); remaining = 0
        pads = @()
        balls = [System.Collections.Generic.List[hashtable]]::new()
        pups  = [System.Collections.Generic.List[hashtable]]::new()
        parts = [System.Collections.Generic.List[hashtable]]::new()
        level = 1; lives = $cfg.Lives; pscore = @(0, 0); combo = 0
        slowUntil = -1.0; fireUntil = @(-1.0, -1.0)
        baseSpeed = $speedBase[$speedKey]; maxSpeed = $speedBase[$speedKey] * 1.9; padSpeed = 46.0
        aiSpeed = $aiSpeedMap[$speedKey]; aiErr = $aiErrMap[$speedKey]
        timeLeft = [double]$cfg.Time; descentT = 10.0
        overlay = @(); pauseOverlay = @()
        ended = $false; endText = ''; winner = -1; newBest = $false
        hudLast = ''; lastW = 0; lastH = 0; small = $false; full = $true
        vkL = @(); vkR = @(); keyDir = @{}; serveAll = $true; respawnPad = 0
    }
    $bottomY = $FLH - 2
    if ($cfg.Versus) {
        $G.pads = @(
            @{ id = 0; x = 30.0; y = $bottomY; dir = -1; baseW = 10; w = 10.0; move = 0; wideUntil = -1.0; shrinkUntil = -1.0; lives = $cfg.Lives; fdir = 0; dirUntil = 0.0; ai = $false; aiTimer = 0.0; aiTarget = 30.0; serveT = 0.0 },
            @{ id = 1; x = 30.0; y = 1;        dir = 1;  baseW = 10; w = 10.0; move = 0; wideUntil = -1.0; shrinkUntil = -1.0; lives = $cfg.Lives; fdir = 0; dirUntil = 0.0; ai = $cfg.AI; aiTimer = 0.0; aiTarget = 30.0; serveT = 0.0 }
        )
    } elseif ($cfg.Players -eq 2) {
        $G.pads = @(
            @{ id = 0; x = 18.0; y = $bottomY; dir = -1; baseW = 10; w = 10.0; move = 0; wideUntil = -1.0; shrinkUntil = -1.0; lives = 0; fdir = 0; dirUntil = 0.0; ai = $false; aiTimer = 0.0; aiTarget = 0.0; serveT = 0.0 },
            @{ id = 1; x = 42.0; y = $bottomY; dir = -1; baseW = 10; w = 10.0; move = 0; wideUntil = -1.0; shrinkUntil = -1.0; lives = 0; fdir = 0; dirUntil = 0.0; ai = $false; aiTimer = 0.0; aiTarget = 0.0; serveT = 0.0 }
        )
    } else {
        $G.pads = @(
            @{ id = 0; x = 30.0; y = $bottomY; dir = -1; baseW = 10; w = 10.0; move = 0; wideUntil = -1.0; shrinkUntil = -1.0; lives = 0; fdir = 0; dirUntil = 0.0; ai = $false; aiTimer = 0.0; aiTarget = 0.0; serveT = 0.0 }
        )
    }
    # key bindings: VK codes for real key state, names for key-event fallback
    if ($cfg.Players -eq 2) {
        $G.vkL = @(@(0x41), @(0x25)); $G.vkR = @(@(0x44), @(0x27))
        $G.keyDir = @{ 'A' = @(0, -1); 'D' = @(0, 1); 'LeftArrow' = @(1, -1); 'RightArrow' = @(1, 1) }
    } else {
        $G.vkL = @(,@(0x41, 0x25)); $G.vkR = @(,@(0x44, 0x27))
        $G.keyDir = @{ 'A' = @(0, -1); 'LeftArrow' = @(0, -1); 'D' = @(0, 1); 'RightArrow' = @(0, 1) }
    }
    Gen-Level $G
    Spawn-Serve $G 0
    if ($modeKey -eq 'endless') { $G.descentT = 11.0 }
    return $G
}

function Get-BallSpeed($G) {
    return [Math]::Min($G.maxSpeed, $G.baseSpeed + ($G.level - 1) * 0.5)
}

function New-StuckBall($G, [int]$padIdx, [double]$off) {
    $G.balls.Add(@{ x = 30.0; y = 20.0; vx = 0.0; vy = 0.0; spd = (Get-BallSpeed $G); stuck = $true; pad = $padIdx; off = $off; owner = $padIdx })
}

function Spawn-Serve($G, [int]$padIdx) {
    if ($G.mode -eq 'chaos') {
        New-StuckBall $G $padIdx (-3.0)
        New-StuckBall $G $padIdx 3.0
    } else {
        New-StuckBall $G $padIdx 0.0
    }
    $G.pads[$padIdx].serveT = 0.0
}

function Launch-Ball($G, $b) {
    $pad = $G.pads[$b.pad]
    $a = $rand.NextDouble() * 0.8 - 0.4
    $b.spd = Get-BallSpeed $G
    $b.vx = $b.spd * [Math]::Sin($a) * 2.0
    $vy = $b.spd * [Math]::Cos($a)
    $b.vy = if ($pad.dir -lt 0) { -$vy } else { $vy }
    $b.stuck = $false
    $b.owner = $pad.id
}

function Serve-Balls($G, [int]$padIdx) {
    foreach ($b in $G.balls) {
        if (-not $b.stuck) { continue }
        if ($G.pads[$b.pad].ai) { continue }
        if ($padIdx -ge 0 -and $b.pad -ne $padIdx) { continue }
        Launch-Ball $G $b
    }
}

# ------------------------------------------------------------------ scoring / bricks / power-ups
function Add-Score($G, [int]$owner, [int]$pts) {
    $mult = 1 + [Math]::Min(4, [int][Math]::Floor($G.combo / 4))
    $G.pscore[$owner] += $pts * $mult
}

function Spawn-Powerup($G, [double]$x, [double]$y, [int]$owner) {
    $letters = 'WWWMMMSSSFFL'
    $t = [string]$letters[$rand.Next(0, $letters.Length)]
    $dir = if ($G.cfg.Versus -and $owner -eq 1) { -1 } else { 1 }
    $G.pups.Add(@{ x = $x; y = $y; t = $t; dir = $dir; owner = $owner })
}

function Destroy-Brick($G, [int]$start, [int]$owner) {
    $stack = [System.Collections.Generic.Stack[int]]::new()
    $stack.Push($start)
    $first = $true
    while ($stack.Count -gt 0) {
        $i = $stack.Pop()
        $hp = $G.bhp[$i]
        if ($hp -eq 0) { continue }
        if ($hp -lt 0 -and -not $first) { continue }
        $row = [int][Math]::Floor($i / 10)
        $col = $i % 10
        $type = $G.btype[$i]
        $max = $G.bmax[$i]
        $G.bhp[$i] = 0
        if ($hp -gt 0) {
            $G.remaining--
            Add-Score $G $owner (10 * $max)
        } else {
            Add-Score $G $owner 20
        }
        $G.parts.Add(@{ col = $col; row = $row; ttl = 0.22; color = $(if ($type -eq 1) { $cl.bomb } else { $cl.rows[$row % 8] }) })
        if (($first -or $rand.NextDouble() -lt 0.25) -and $rand.NextDouble() -lt $G.cfg.Drop) {
            Spawn-Powerup $G ($col * 6 + 3.0) ($row + 0.5) $owner
        }
        if ($type -eq 1) {
            for ($dr = -1; $dr -le 1; $dr++) {
                for ($dc = -1; $dc -le 1; $dc++) {
                    $nr = $row + $dr; $nc = $col + $dc
                    if ($nr -lt 0 -or $nr -ge $FLH -or $nc -lt 0 -or $nc -ge 10) { continue }
                    $ni = $nr * 10 + $nc
                    if ($G.bhp[$ni] -gt 0) { $stack.Push($ni) }
                }
            }
        }
        $first = $false
    }
}

function Hit-Brick($G, $b, [int]$bi) {
    $hp = $G.bhp[$bi]
    $fire = $G.time -lt $G.fireUntil[$b.owner]
    if ($hp -lt 0) {
        if ($fire) { Destroy-Brick $G $bi $b.owner }
        return
    }
    $G.combo++
    if ($fire) { Destroy-Brick $G $bi $b.owner; return }
    if ($hp -le 1) { Destroy-Brick $G $bi $b.owner }
    else { $G.bhp[$bi] = $hp - 1; Add-Score $G $b.owner 5 }
}

function Apply-Powerup($G, [int]$padIdx, [string]$type) {
    $pad = $G.pads[$padIdx]
    switch ($type) {
        'W' { $pad.wideUntil = $G.time + 12.0 }
        'S' {
            if ($G.cfg.Versus) { $G.pads[1 - $padIdx].shrinkUntil = $G.time + 8.0 }
            else { $G.slowUntil = $G.time + 8.0 }
        }
        'F' { $G.fireUntil[$padIdx] = $G.time + 8.0 }
        'L' {
            if ($G.mode -eq 'blitz') { $G.timeLeft += 8.0 }
            elseif ($G.cfg.Versus) { $pad.lives++ }
            else { $G.lives++ }
        }
        'M' {
            $live = @($G.balls | Where-Object { -not $_.stuck })
            if ($live.Count -eq 0) { Serve-Balls $G -1; return }
            foreach ($b in $live) {
                if ($G.balls.Count -ge 8) { break }
                foreach ($a in @(0.4, -0.4)) {
                    $ux = $b.vx / 2.0; $uy = $b.vy
                    $ca = [Math]::Cos($a); $sa = [Math]::Sin($a)
                    $G.balls.Add(@{ x = $b.x; y = $b.y; vx = (($ux * $ca - $uy * $sa) * 2.0); vy = ($ux * $sa + $uy * $ca); spd = $b.spd; stuck = $false; pad = $b.pad; off = 0.0; owner = $b.owner })
                }
            }
        }
    }
}

# ------------------------------------------------------------------ ball physics
function Paddle-Hit($G, $b, $pad) {
    $half = $pad.w / 2.0 + 0.7
    $off = ($b.x - $pad.x) / $half
    if ([Math]::Abs($off) -gt 1.0) { return $false }
    $b.spd = [Math]::Min($G.maxSpeed, $b.spd + 0.12)
    $b.vx = $b.spd * [Math]::Sin($off) * 2.0 + $pad.move * 5.0 + ($rand.NextDouble() - 0.5) * 1.6
    $vyv = $b.spd * [Math]::Cos($off)
    $b.vy = if ($pad.dir -lt 0) { -$vyv } else { $vyv }
    $b.owner = $pad.id
    $G.combo = 0
    return $true
}

function Step-Ball($G, $b, [double]$dt) {
    $slow = if ($G.time -lt $G.slowUntil) { 0.6 } else { 1.0 }
    $fire = $G.time -lt $G.fireUntil[$b.owner]
    $dx = $b.vx * $dt * $slow
    $dy = $b.vy * $dt * $slow
    $steps = [int][Math]::Ceiling([Math]::Max([Math]::Abs($dx) / 0.5, [Math]::Abs($dy) / 0.4))
    if ($steps -lt 1) { $steps = 1 }
    $kx = $dt * $slow / $steps
    for ($s = 0; $s -lt $steps; $s++) {
        # ---- horizontal move
        $nx = $b.x + $b.vx * $kx
        if ($nx -lt 0) { $nx = -$nx; $b.vx = -$b.vx }
        elseif ($nx -ge $FLW) { $nx = [Math]::Min($FLW - 0.001, ($FLW - 0.001) - ($nx - $FLW)); $b.vx = -$b.vx }
        $cx = [int][Math]::Floor($nx); $cy = [int][Math]::Floor($b.y)
        if ($cy -ge 0 -and $cy -lt $FLH) {
            $bi = $cy * 10 + [int][Math]::Floor($cx / 6)
            if ($G.bhp[$bi] -ne 0) {
                Hit-Brick $G $b $bi
                if (-not $fire) { $b.vx = -$b.vx; $nx = $b.x }
            }
        }
        $b.x = $nx

        # ---- vertical move
        $ny = $b.y + $b.vy * $kx
        if ($ny -lt 0) {
            if ($G.cfg.Versus) { return 'top' }
            $ny = -$ny; $b.vy = -$b.vy
        } elseif ($ny -ge $FLH) { return 'bottom' }

        foreach ($pad in $G.pads) {
            if ($pad.dir -lt 0) {
                if ($b.vy -gt 0 -and $b.y -lt ($pad.y + 0.6) -and $ny -ge $pad.y) {
                    if (Paddle-Hit $G $b $pad) { $ny = $pad.y - 0.01 }
                }
            } else {
                if ($b.vy -lt 0 -and $b.y -ge ($pad.y + 0.4) -and $ny -lt ($pad.y + 1)) {
                    if (Paddle-Hit $G $b $pad) { $ny = $pad.y + 1.01 }
                }
            }
        }

        $cx = [int][Math]::Floor($b.x); $cy = [int][Math]::Floor($ny)
        if ($cy -ge 0 -and $cy -lt $FLH) {
            $bi = $cy * 10 + [int][Math]::Floor($cx / 6)
            if ($G.bhp[$bi] -ne 0) {
                Hit-Brick $G $b $bi
                if (-not $fire) { $b.vy = -$b.vy; $ny = $b.y }
            }
        }
        $b.y = $ny
    }
    # never let the ball go (almost) horizontal
    $minVy = 0.3 * $b.spd
    if ([Math]::Abs($b.vy) -lt $minVy) { $b.vy = if ($b.vy -ge 0) { $minVy } else { -$minVy } }
    return 'ok'
}

# ------------------------------------------------------------------ AI
function Update-AI($G, $pad, [double]$dt) {
    $pad.aiTimer -= $dt
    if ($pad.aiTimer -le 0) {
        $pad.aiTimer = 0.10 + $rand.NextDouble() * 0.10
        $tx = $FLW / 2.0 + [Math]::Sin($G.time * 0.7) * 12.0
        $best = $null; $bt = 1e9
        foreach ($b in $G.balls) {
            if ($b.stuck -or $b.vy -ge 0) { continue }
            $t = ($b.y - ($pad.y + 1)) / (-$b.vy)
            if ($t -lt $bt) { $bt = $t; $best = $b }
        }
        if ($null -ne $best) {
            $px = $best.x + $best.vx * $bt
            $period = 2.0 * $FLW
            $m = $px % $period
            if ($m -lt 0) { $m += $period }
            if ($m -gt $FLW) { $m = $period - $m }
            $tx = $m + ($rand.NextDouble() * 2 - 1) * ($G.aiErr + 2.0)
        }
        $pad.aiTarget = $tx
    }
    $d = $pad.aiTarget - $pad.x
    $step = $G.aiSpeed * $dt
    if ([Math]::Abs($d) -le $step) { $pad.x = $pad.aiTarget; $pad.move = 0 }
    else { $pad.x += [Math]::Sign($d) * $step; $pad.move = [Math]::Sign($d) }
}

# ------------------------------------------------------------------ update
function Handle-Loss($G, [int]$lostBottom, [int]$lostTop) {
    if ($G.cfg.Versus) {
        $G.pads[0].lives -= $lostBottom
        $G.pads[1].lives -= $lostTop
        $dead0 = $G.pads[0].lives -le 0
        $dead1 = $G.pads[1].lives -le 0
        if ($dead0 -or $dead1) {
            $G.ended = $true
            if ($dead0 -and $dead1) { $G.winner = -1; $G.endText = 'DRAW!' }
            elseif ($dead0) { $G.winner = 1; $G.endText = if ($G.cfg.AI) { 'CPU WINS!' } else { 'PLAYER 2 WINS!' } }
            else { $G.winner = 0; $G.endText = if ($G.cfg.AI) { 'YOU WIN!' } else { 'PLAYER 1 WINS!' } }
            return
        }
        if ($G.balls.Count -eq 0) { Spawn-Serve $G $(if ($lostBottom -gt 0) { 0 } else { 1 }) }
        return
    }
    if ($G.mode -eq 'blitz') {
        $G.pscore[0] = [Math]::Max(0, $G.pscore[0] - 50 * $lostBottom)
        if ($G.balls.Count -eq 0) { Spawn-Serve $G 0 }
        return
    }
    if ($G.balls.Count -eq 0) {
        $G.lives--
        if ($G.lives -le 0) { $G.ended = $true; $G.endText = 'GAME OVER' }
        else {
            $G.respawnPad = ($G.respawnPad + 1) % $G.pads.Count
            Spawn-Serve $G $G.respawnPad
        }
    }
}

function Update-Game($G, [double]$dt) {
    $G.time += $dt
    # ---- paddles
    foreach ($pad in $G.pads) {
        $w = $pad.baseW
        if ($G.time -lt $pad.wideUntil) { $w += 6 }
        if ($G.time -lt $pad.shrinkUntil) { $w -= 4 }
        $pad.w = [double][Math]::Max(5, $w)
        if ($pad.ai) { Update-AI $G $pad $dt }
        else {
            if (-not $script:useAsync) { $pad.move = if ($G.time -lt $pad.dirUntil) { $pad.fdir } else { 0 } }
            $pad.x += $pad.move * $G.padSpeed * $dt
        }
        $half = $pad.w / 2.0
        $pad.x = [Math]::Max($half, [Math]::Min($FLW - $half, $pad.x))
    }
    # ---- particles always tick
    for ($i = $G.parts.Count - 1; $i -ge 0; $i--) {
        $G.parts[$i].ttl -= $dt
        if ($G.parts[$i].ttl -le 0) { $G.parts.RemoveAt($i) }
    }
    if ($G.phase -eq 'levelup') {
        $G.phaseT -= $dt
        if ($G.phaseT -le 0) { Next-Level $G }
        return
    }
    # ---- stuck balls ride the paddle (AI serves by itself)
    foreach ($b in $G.balls) {
        if (-not $b.stuck) { continue }
        $pad = $G.pads[$b.pad]
        $b.x = [Math]::Max(0.5, [Math]::Min($FLW - 0.5, $pad.x + $b.off))
        $b.y = if ($pad.dir -lt 0) { $pad.y - 0.5 } else { $pad.y + 1.5 }
        if ($pad.ai) {
            $pad.serveT += $dt
            if ($pad.serveT -ge 0.9) { Launch-Ball $G $b; $pad.serveT = 0.0 }
        }
    }
    # ---- balls
    $lostBottom = 0; $lostTop = 0
    for ($i = $G.balls.Count - 1; $i -ge 0; $i--) {
        $b = $G.balls[$i]
        if ($b.stuck) { continue }
        $res = Step-Ball $G $b $dt
        if ($res -eq 'bottom') { $G.balls.RemoveAt($i); $lostBottom++ }
        elseif ($res -eq 'top') { $G.balls.RemoveAt($i); $lostTop++ }
    }
    if ($lostBottom + $lostTop -gt 0) { Handle-Loss $G $lostBottom $lostTop }
    if ($G.ended) { return }

    # ---- falling power-ups
    for ($i = $G.pups.Count - 1; $i -ge 0; $i--) {
        $u = $G.pups[$i]
        $u.y += $u.dir * 7.0 * $dt
        if ($u.y -lt 0 -or $u.y -ge $FLH) { $G.pups.RemoveAt($i); continue }
        foreach ($pad in $G.pads) {
            $reach = $pad.w / 2.0 + 1.5
            $got = $false
            if ($u.dir -gt 0 -and $pad.dir -lt 0 -and $u.y -ge $pad.y -and $u.y -lt ($pad.y + 1.99) -and [Math]::Abs($u.x - $pad.x) -le $reach) { $got = $true }
            if ($u.dir -lt 0 -and $pad.dir -gt 0 -and $u.y -le ($pad.y + 1) -and $u.y -gt ($pad.y - 1) -and [Math]::Abs($u.x - $pad.x) -le $reach) { $got = $true }
            if ($got) {
                Apply-Powerup $G $pad.id $u.t
                $G.pscore[$pad.id] += 25
                $G.pups.RemoveAt($i)
                break
            }
        }
    }
    # ---- mode rules
    if ($G.mode -eq 'blitz') {
        $G.timeLeft -= $dt
        if ($G.timeLeft -le 0) { $G.timeLeft = 0; $G.ended = $true; $G.endText = "TIME'S UP!" ; return }
    }
    if ($G.mode -eq 'endless') {
        $G.level = 1 + [int][Math]::Floor($G.time / 45.0)
        $G.descentT -= $dt
        if ($G.descentT -le 0 -or $G.remaining -le 0) {
            Shift-Down $G
            $G.descentT = [Math]::Max(3.5, 11.0 - $G.time / 30.0)
            if ($G.ended) { return }
        }
    }
    if ($G.remaining -le 0 -and $G.phase -eq 'play') {
        if ($G.cfg.Versus) {
            Gen-Level $G
        } elseif ($G.cfg.Levels) {
            $bonus = 100 * $G.level
            $G.pscore[0] += $bonus
            if ($G.mode -eq 'blitz') { $G.timeLeft += 5.0 }
            $G.overlay = @("LEVEL $($G.level) CLEAR!", "BONUS +$bonus")
            $G.level++
            $G.phase = 'levelup'; $G.phaseT = 1.8
            $G.balls.Clear(); $G.pups.Clear()
        }
    }
}

function Next-Level($G) {
    Gen-Level $G
    $G.balls.Clear(); $G.pups.Clear()
    $G.combo = 0
    Spawn-Serve $G 0
    $G.phase = 'play'
    $G.overlay = @()
}

function Poll-Keys($G) {
    for ($i = 0; $i -lt $G.pads.Count; $i++) {
        $pad = $G.pads[$i]
        if ($pad.ai) { continue }
        $l = $false; $r = $false
        foreach ($vk in $G.vkL[$i]) { if ([BrkWin.Keys]::GetAsyncKeyState($vk) -lt 0) { $l = $true } }
        foreach ($vk in $G.vkR[$i]) { if ([BrkWin.Keys]::GetAsyncKeyState($vk) -lt 0) { $r = $true } }
        $pad.move = ([int]$r) - ([int]$l)
    }
}

function Commit-Result($G) {
    $m = $G.mode
    $new = $false
    if ($m -eq 'versus') {
        if ($G.winner -eq 0) { $scores['vsP1']++ } elseif ($G.winner -eq 1) { $scores['vsP2']++ }
        Save-Scores
    } elseif ($m -eq 'cpu') {
        if ($G.winner -eq 0) { $scores['cpuW']++ } elseif ($G.winner -eq 1) { $scores['cpuL']++ }
        Save-Scores
    } else {
        $total = $G.pscore[0] + $G.pscore[1]
        if ($total -gt $scores[$m]) { $scores[$m] = $total; $new = $true; Save-Scores }
    }
    $G.newBest = $new
}

# ------------------------------------------------------------------ rendering
function Set-Text([int]$fx, [int]$fy, [string]$str, [int]$col) {
    $baseI = ($fy + 1) * $FW + $fx + 1
    for ($k = 0; $k -lt $str.Length; $k++) {
        $x = $fx + $k
        if ($x -lt 0 -or $x -ge $FLW) { continue }
        $curG[$baseI + $k] = [int]$str[$k]
        $curC[$baseI + $k] = $col
    }
}

function Render-Game($G) {
    $sz = Get-WinSize
    [int]$wn = $sz[0]; [int]$wh = $sz[1]
    if ($wn -lt 66 -or $wh -lt 30) {
        if (-not $G.small) { [Console]::Write("$esc[2J"); $G.small = $true }
        [Console]::Write("$esc[1;1H${yellow}Window too small: need 66x30 (now ${wn}x${wh}). Resize to continue.$reset  ")
        $G.paused = $true
        return $false
    }
    if ($G.small -or $G.full -or $wn -ne $G.lastW -or $wh -ne $G.lastH) {
        [Console]::Write("$esc[2J")
        Reset-Prev
        $G.lastW = $wn; $G.lastH = $wh; $G.small = $false; $G.full = $false; $G.hudLast = ''
        [int]$hy = [Math]::Max(1, [int](($wh - 28) / 2))
        [int]$hx = [Math]::Max(1, [int](($wn - $FW) / 2))
        $hint = if ($G.cfg.Players -eq 2 -and -not $G.cfg.AI) { "P1: A/D   P2: Arrows   [Space] launch  [P] pause  [Esc] menu" } else { "[A/D or Arrows] move  [Space] launch  [P] pause  [T] theme  [Esc] menu" }
        [Console]::Write("$esc[$($hy + 27);${hx}H$dim$hint$reset")
    }
    [int]$oy = [Math]::Max(1, [int](($wh - 28) / 2))
    [int]$ox = [Math]::Max(1, [int](($wn - $FW) / 2))

    # ---- compose frame in the cell buffer
    [Array]::Copy($baseG, $curG, $NB)
    [Array]::Copy($baseC, $curC, $NB)

    $bhp = $G.bhp; $bmax = $G.bmax; $btype = $G.btype; $rowCols = $cl.rows
    for ($r = 0; $r -lt $FLH; $r++) {
        for ($c = 0; $c -lt 10; $c++) {
            $i = $r * 10 + $c
            $hp = $bhp[$i]
            if ($hp -eq 0) { continue }
            $mx = $bmax[$i]
            if ($hp -lt 0) { $col = $cl.steel; $gl = 0x2592 }
            elseif ($btype[$i] -eq 1) { $col = $cl.bomb; $gl = 0x2588 }
            else {
                if ($mx -le 1) { $col = $rowCols[$r % 8] } elseif ($mx -eq 2) { $col = $cl.t2 } else { $col = $cl.t3 }
                if ($hp -ge $mx) { $gl = 0x2588 } elseif ($hp -ge 2) { $gl = 0x2593 } else { $gl = 0x2592 }
            }
            $bi = ($r + 1) * $FW + $c * 6 + 1
            for ($k = 0; $k -lt 5; $k++) { $curG[$bi + $k] = $gl; $curC[$bi + $k] = $col }
            $curG[$bi + 5] = 0x258C; $curC[$bi + 5] = $col
            if ($btype[$i] -eq 1 -and $hp -gt 0) { $curG[$bi + 2] = 42 }
        }
    }
    foreach ($pt in $G.parts) {
        $bi = ($pt.row + 1) * $FW + $pt.col * 6 + 1
        for ($k = 0; $k -lt 6; $k++) { $curG[$bi + $k] = 0x2591; $curC[$bi + $k] = $pt.color }
    }
    foreach ($u in $G.pups) {
        $ux = [int][Math]::Floor($u.x); $uy = [int][Math]::Floor($u.y)
        $bi = ($uy + 1) * $FW + $ux
        $pc = $cl.pu[$u.t]
        $curG[$bi] = 91; $curC[$bi] = $pc
        $curG[$bi + 1] = [int][char]$u.t; $curC[$bi + 1] = $pc
        $curG[$bi + 2] = 93; $curC[$bi + 2] = $pc
    }
    foreach ($pad in $G.pads) {
        $left = [int][Math]::Round($pad.x - $pad.w / 2.0)
        $gl = if ($pad.dir -lt 0) { 0x2580 } else { 0x2584 }
        $pc = if ($pad.id -eq 0) { $cl.pad0 } else { $cl.pad1 }
        $bi = ($pad.y + 1) * $FW + 1
        for ($k = 0; $k -lt [int]$pad.w; $k++) {
            $x = $left + $k
            if ($x -lt 0 -or $x -ge $FLW) { continue }
            $curG[$bi + $x] = $gl; $curC[$bi + $x] = $pc
        }
    }
    foreach ($b in $G.balls) {
        $bx = [int][Math]::Floor($b.x); $by = [int][Math]::Floor($b.y)
        if ($bx -lt 0 -or $bx -ge $FLW -or $by -lt 0 -or $by -ge $FLH) { continue }
        $bi = ($by + 1) * $FW + $bx + 1
        if ($G.time -lt $G.fireUntil[$b.owner]) { $curG[$bi] = 64; $curC[$bi] = $cl.fire }
        else { $curG[$bi] = 0x25CF; $curC[$bi] = $cl.ball }
    }
    # launch prompt
    $anyStuck = $false; $prompt = ''
    foreach ($b in $G.balls) {
        if ($b.stuck -and -not $G.pads[$b.pad].ai) {
            $anyStuck = $true
            if ($G.cfg.Versus -and -not $G.cfg.AI) { $prompt = if ($b.pad -eq 0) { 'P1: press SPACE to serve' } else { 'P2: press UP to serve' } }
            else { $prompt = 'press SPACE to launch' }
        }
    }
    if ($anyStuck -and $G.phase -eq 'play' -and -not $G.paused) {
        Set-Text ([int](($FLW - $prompt.Length) / 2)) 17 $prompt $cl.accent
    }
    # overlays
    $lines = if ($G.paused) { $G.pauseOverlay } else { $G.overlay }
    for ($i = 0; $i -lt $lines.Count; $i++) {
        $ln = " " + $lines[$i] + " "
        Set-Text ([int](($FLW - $ln.Length) / 2)) (10 + $i) $ln $cl.overlay
    }

    # ---- diff against previous frame, emit only what changed
    [void]$sbR.Clear()
    $lastI = -2; $lastC = -1
    for ($i = 0; $i -lt $NB; $i++) {
        $g1 = $curG[$i]; $c1 = $curC[$i]
        if ($g1 -eq $prevG[$i] -and $c1 -eq $prevC[$i]) { continue }
        $prevG[$i] = $g1; $prevC[$i] = $c1
        $colI = $i % $FW
        if ($i -ne ($lastI + 1) -or $colI -eq 0) {
            $rowI = ($i - $colI) / $FW
            [void]$sbR.Append("$esc[$($oy + 1 + $rowI);$($ox + $colI)H")
            $lastC = -1
        }
        if ($c1 -ne $lastC) { [void]$sbR.Append($palette[$c1]); $lastC = $c1 }
        [void]$sbR.Append([char]$g1)
        $lastI = $i
    }
    if ($sbR.Length -gt 0) { [void]$sbR.Append($reset) }

    # ---- HUD line
    $segs = [System.Collections.Generic.List[object]]::new()
    $segs.Add(@($accRaw, ($G.cfg.Label + "  ")))
    $mult = 1 + [Math]::Min(4, [int][Math]::Floor($G.combo / 4))
    if ($G.cfg.Versus) {
        $l0 = 'o' * [Math]::Max(0, [Math]::Min(9, $G.pads[0].lives))
        $l1 = 'o' * [Math]::Max(0, [Math]::Min(9, $G.pads[1].lives))
        $n0 = if ($G.cfg.AI) { 'YOU' } else { 'P1' }
        $n1 = if ($G.cfg.AI) { 'CPU' } else { 'P2' }
        $segs.Add(@($p0Raw, "$n0 $l0 $($G.pscore[0])"))
        $segs.Add(@($sub, "   vs   "))
        $segs.Add(@($p1Raw, "$n1 $l1 $($G.pscore[1])"))
    } elseif ($G.cfg.Players -eq 2) {
        $segs.Add(@($p0Raw, "P1 $($G.pscore[0])  "))
        $segs.Add(@($p1Raw, "P2 $($G.pscore[1])  "))
        $segs.Add(@($text, "TEAM $($G.pscore[0] + $G.pscore[1])  "))
        $segs.Add(@($yellow, "LIVES $($G.lives)  "))
        $segs.Add(@($sapph, "LV $($G.level)"))
    } else {
        $segs.Add(@($text, "SCORE $($G.pscore[0])  "))
        if ($G.mode -eq 'blitz') { $segs.Add(@($sapph, "TIME $(Format-Mmss $G.timeLeft)  ")) }
        else { $segs.Add(@($yellow, "LIVES $($G.lives)  ")) }
        $segs.Add(@($sapph, "LV $($G.level)  "))
        $best = [Math]::Max($scores[$G.mode], $G.pscore[0])
        $segs.Add(@($sub, "BEST $best"))
    }
    if ($mult -gt 1) { $segs.Add(@($green, "  COMBO x$mult")) }
    if ($G.time -lt $G.slowUntil) { $segs.Add(@($sapph, "  SLOW")) }
    if ($G.time -lt $G.fireUntil[0] -or $G.time -lt $G.fireUntil[1]) { $segs.Add(@($yellow, "  FIRE")) }
    $plain = ''; $styled = ''
    foreach ($sg in $segs) { $plain += $sg[1]; $styled += $sg[0] + $sg[1] }
    $styled += ' ' * [Math]::Max(0, $FW - $plain.Length)
    if ($styled -ne $G.hudLast) {
        [void]$sbR.Append("$esc[${oy};${ox}H$styled$reset")
        $G.hudLast = $styled
    }
    if ($sbR.Length -gt 0) { [Console]::Write($sbR.ToString()) }
    return $true
}

# ------------------------------------------------------------------ menu
function Show-Menu {
    $logo = @(
        ' ____  ____  _____    _    _  _____  _   _ _____ ',
        '| __ )|  _ \| ____|  / \  | |/ / _ \| | | |_   _|',
        '|  _ \| |_) |  _|   / _ \ | '' / | | | | | | | |  ',
        '| |_) |  _ <| |___ / ___ \| . \ |_| | |_| | | |  ',
        '|____/|_| \_\_____/_/   \_\_|\_\___/ \___/  |_|  '
    )
    while ($true) {
        $sz = Get-WinSize
        [int]$wn = [Math]::Max(70, $sz[0]); [int]$wh = [Math]::Max(30, $sz[1])
        [Console]::Write("$esc[2J")
        $t = $themes[$themeOrder[$script:themeIdx]]
        $tAcc = Mk $t.Accent; $tWall = Mk $t.Wall
        [int]$boxW = 66
        [int]$bx = [Math]::Max(2, [int](($wn - $boxW) / 2))
        [int]$by = [Math]::Max(1, [int](($wh - 26) / 2))
        $sb = New-Object System.Text.StringBuilder
        $edge = "+" + ("-" * ($boxW - 2)) + "+"
        [void]$sb.Append("$esc[$by;${bx}H$tWall$edge$reset")
        for ($br = 1; $br -le 24; $br++) {
            [void]$sb.Append("$esc[$($by + $br);${bx}H$tWall|" + (" " * ($boxW - 2)) + "|$reset")
        }
        [void]$sb.Append("$esc[$($by + 25);${bx}H$tWall$edge$reset")

        for ($i = 0; $i -lt 5; $i++) {
            $lc = Mk $t.Rows[$i]
            Write-Centered $sb ($by + 1 + $i) $wn $logo[$i] ($lc + $logo[$i])
        }
        Write-Centered $sb ($by + 7) $wn "SELECT MODE (Up/Down or 1-7)" ($text + "SELECT MODE " + $dim + "(Up/Down or 1-7)")
        for ($i = 0; $i -lt $modeOrder.Count; $i++) {
            $mk = $modeOrder[$i]
            $lab = $modeCfg[$mk].Label.PadRight(12)
            $pl = "$($modeCfg[$mk].Players)P"
            if ($i -eq $script:modeIdx) {
                $plain = "> $($i + 1)  $lab ($pl)"
                Write-Centered $sb ($by + 8 + $i) $wn $plain ($tAcc + $plain)
            } else {
                $plain = "  $($i + 1)  $lab ($pl)"
                Write-Centered $sb ($by + 8 + $i) $wn $plain ($sub + $plain)
            }
        }
        $cur = $modeOrder[$script:modeIdx]
        $d = $modeCfg[$cur].Desc
        Write-Centered $sb ($by + 16) $wn $d ($text + $d)

        $spdPlain = "Speed [S]: "
        $spdStyled = $text + "Speed " + $dim + "[S]" + $text + ": "
        for ($si = 0; $si -lt 3; $si++) {
            $sl = $speedLabels[$speedOrder[$si]]
            if ($si -eq $script:speedIdx) { $spdPlain += "[$sl] "; $spdStyled += $yellow + "[$sl] " }
            else { $spdPlain += "$sl "; $spdStyled += $dim + "$sl " }
        }
        $optPlain = "$spdPlain  Theme [T]: $($t.Name)"
        $optStyled = "$spdStyled" + $text + "  Theme " + $dim + "[T]" + $text + ": " + $tAcc + $t.Name
        Write-Centered $sb ($by + 18) $wn $optPlain $optStyled

        if ($cur -eq 'versus') { $bt = "SESSION RECORD:  P1 $($scores['vsP1'])  -  $($scores['vsP2']) P2"; $bst = $bt }
        elseif ($cur -eq 'cpu') { $bt = "YOU vs CPU:  $($scores['cpuW']) wins  -  $($scores['cpuL']) losses" }
        else { $bt = "PERSONAL BEST ($($modeCfg[$cur].Label)): $($scores[$cur])" }
        Write-Centered $sb ($by + 19) $wn $bt ($yellow + $bt)

        $c1 = "P1: A/D (solo: also arrows)   P2: Left/Right arrows"
        $c2 = "Launch: Space   Pause: P   Theme: T   Menu: Esc"
        $c3 = if ($script:useAsync) { "Held-key input active - 2 players can hold keys together" } else { "Key-repeat input (2-player is best on Windows)" }
        Write-Centered $sb ($by + 21) $wn $c1 ($sub + $c1)
        Write-Centered $sb ($by + 22) $wn $c2 ($sub + $c2)
        Write-Centered $sb ($by + 23) $wn $c3 ($dim + $c3)

        $go = "Press [Enter] or [Space] to Start   [Q] Quit"
        Write-Centered $sb ($by + 25) $wn $go ($tAcc + "Press [Enter] or [Space] to Start   " + $dim + "[Q] Quit")
        [Console]::Write($sb.ToString())

        $mkey = [Console]::ReadKey($true)
        switch ($mkey.Key) {
            'Q'          { return 'quit' }
            'Escape'     { return 'quit' }
            'UpArrow'    { $script:modeIdx = ($script:modeIdx + $modeOrder.Count - 1) % $modeOrder.Count }
            'DownArrow'  { $script:modeIdx = ($script:modeIdx + 1) % $modeOrder.Count }
            'D1' { $script:modeIdx = 0 } 'D2' { $script:modeIdx = 1 } 'D3' { $script:modeIdx = 2 }
            'D4' { $script:modeIdx = 3 } 'D5' { $script:modeIdx = 4 } 'D6' { $script:modeIdx = 5 }
            'D7' { $script:modeIdx = 6 }
            'S'          { $script:speedIdx = ($script:speedIdx + 1) % 3 }
            'T'          { $script:themeIdx = ($script:themeIdx + 1) % $themeOrder.Count; Apply-Theme }
            'Enter'      { return 'start' }
            'Spacebar'   { return 'start' }
        }
    }
}

# ------------------------------------------------------------------ game loop
function Run-Game([string]$modeKey) {
    $G = New-Game $modeKey $speedOrder[$script:speedIdx]
    [Console]::Write("$esc[2J")
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    $last = $sw.Elapsed.TotalSeconds

    while ($true) {
        $nowS = $sw.Elapsed.TotalSeconds
        $dt = $nowS - $last
        $last = $nowS
        if ($dt -gt 0.05) { $dt = 0.05 }

        if ($script:useAsync -and -not $G.paused -and -not $G.ended) { Poll-Keys $G }

        while ([Console]::KeyAvailable) {
            $key = [Console]::ReadKey($true)
            $name = $key.Key.ToString()
            switch ($name) {
                'Q'      { Commit-Result $G; return 'quit' }
                'Escape' { Commit-Result $G; return 'menu' }
                'P' {
                    $G.paused = -not $G.paused
                    $G.pauseOverlay = @("PAUSED", "press P to resume")
                    $last = $sw.Elapsed.TotalSeconds
                }
                'T' { $script:themeIdx = ($script:themeIdx + 1) % $themeOrder.Count; Apply-Theme; $G.full = $true }
                default {
                    if ($G.paused) { }
                    elseif ($name -eq 'Spacebar' -or $name -eq 'Enter' -or $name -eq 'W' -or $name -eq 'UpArrow') {
                        if ($G.cfg.Versus -and -not $G.cfg.AI) {
                            if ($name -eq 'Spacebar' -or $name -eq 'W') { Serve-Balls $G 0 } else { Serve-Balls $G 1 }
                        } else { Serve-Balls $G -1 }
                    }
                    elseif (-not $script:useAsync -and $G.keyDir.ContainsKey($name)) {
                        $kd = $G.keyDir[$name]
                        $pad = $G.pads[$kd[0]]
                        $pad.fdir = $kd[1]; $pad.dirUntil = $G.time + 0.18
                    }
                }
            }
        }

        if (-not $G.paused) { Update-Game $G $dt }

        if ($G.ended) {
            Commit-Result $G
            $total = $G.pscore[0] + $G.pscore[1]
            $lines = @($G.endText)
            if ($G.cfg.Versus) { $lines += ("$($G.pscore[0]) - $($G.pscore[1])") }
            else { $lines += ("SCORE $total") }
            if ($G.newBest) { $lines += 'NEW BEST!' }
            $lines += '[R] Retry [M] Menu'
            $lines += '[Q] Quit'
            $G.overlay = $lines
            [void](Render-Game $G)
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

        [void](Render-Game $G)
        Start-Sleep -Milliseconds 5
    }
}

# ------------------------------------------------------------------ main
Apply-Theme
[Console]::Write("$esc[?25l$esc[2J")
try {
    $screen = 'menu'
    while ($true) {
        if ($screen -eq 'menu') {
            $choice = Show-Menu
            if ($choice -eq 'quit') { break }
        }
        $result = Run-Game $modeOrder[$modeIdx]
        if ($result -eq 'quit') { break }
        $screen = if ($result -eq 'retry') { 'game' } else { 'menu' }
    }
} finally {
    [Console]::Write("$reset$esc[2J$esc[H$esc[?25h")
}
