param(
    [ValidateRange(1, 60)]
    [int]$FishCount = 12,
    [ValidateSet("catppuccin", "deepsea", "coral", "midnight", "sunset", "neon")]
    [string]$Theme = "catppuccin",
    [ValidateRange(0.25, 3.0)]
    [double]$Speed = 1.0,
    [switch]$NoBackground,        # skip the water-colored background
    [switch]$NoHud
)

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$esc   = [char]27
$reset = "$esc[0m"
$rand  = [System.Random]::new()

# ---------- fast frame diff (C#); falls back to pure PowerShell if Add-Type is unavailable ----------
$fastDiff = $false
try {
    if (-not ('AquaFrameDiff' -as [type])) {
        Add-Type -ErrorAction Stop -TypeDefinition @"
using System.Text;
public static class AquaFrameDiff {
    public static string Run(char[] ch, byte[] tn, char[] pch, byte[] ptn, int w, int rows, string[] tbl, string[] rowBg) {
        StringBuilder sb = new StringBuilder(8192);
        int cur = -1;
        for (int r = 0; r < rows; r++) {
            int off = r * w;
            bool run = false;
            for (int c = 0; c < w; c++) {
                int i = off + c;
                byte t = tn[i];
                char x = ch[i];
                if (t == ptn[i] && x == pch[i]) { run = false; continue; }
                ptn[i] = t; pch[i] = x;
                if (!run) {
                    sb.Append((char)27).Append('[').Append(r + 1).Append(';').Append(c + 1).Append('H');
                    sb.Append(rowBg[r]);
                    run = true;
                }
                if (t == 0) { sb.Append(' '); }
                else {
                    if (t != cur) { sb.Append(tbl[t]); cur = t; }
                    sb.Append(x);
                }
            }
        }
        return sb.ToString();
    }
}
"@
    }
    $fastDiff = $true
} catch { $fastDiff = $false }

# ---------- themes (RGB triples) ----------
$themeNames = @("catppuccin", "deepsea", "coral", "midnight", "sunset", "neon")
$themeDefs = @{
    "catppuccin" = @{ Name = "Catppuccin"; Water = @(137,180,250); Kelp = @(166,227,161); Sand = @(245,224,220); Bubble = @(148,226,213); Stone = @(127,132,156)
        Crab = @(243,139,168); Pellet = @(249,226,175); Coral1 = @(245,194,231); Coral2 = @(250,179,135); Jelly = @(203,166,247); Shark = @(147,153,178)
        Top = @(24,38,68); Bottom = @(9,12,26); SandBg = @(40,36,42)
        Fish = @(@(250,179,135), @(116,199,236), @(245,194,231), @(249,226,175), @(203,166,247)) }
    "deepsea"    = @{ Name = "Deep Sea"; Water = @(116,199,236); Kelp = @(148,226,213); Sand = @(166,173,200); Bubble = @(205,214,244); Stone = @(88,91,112)
        Crab = @(250,179,135); Pellet = @(249,226,175); Coral1 = @(180,190,254); Coral2 = @(137,180,250); Jelly = @(148,226,213); Shark = @(127,132,156)
        Top = @(10,30,52); Bottom = @(4,8,20); SandBg = @(28,30,40)
        Fish = @(@(148,226,213), @(137,180,250), @(180,190,254), @(203,166,247)) }
    "coral"      = @{ Name = "Coral Reef"; Water = @(148,226,213); Kelp = @(166,227,161); Sand = @(249,226,175); Bubble = @(245,224,220); Stone = @(235,160,172)
        Crab = @(243,139,168); Pellet = @(250,179,135); Coral1 = @(243,139,168); Coral2 = @(250,179,135); Jelly = @(245,194,231); Shark = @(147,153,178)
        Top = @(14,52,60); Bottom = @(6,20,30); SandBg = @(54,46,38)
        Fish = @(@(243,139,168), @(250,179,135), @(249,226,175), @(245,194,231), @(116,199,236)) }
    "midnight"   = @{ Name = "Midnight"; Water = @(108,112,134); Kelp = @(116,199,236); Sand = @(88,91,112); Bubble = @(180,190,254); Stone = @(69,71,90)
        Crab = @(203,166,247); Pellet = @(249,226,175); Coral1 = @(203,166,247); Coral2 = @(180,190,254); Jelly = @(180,190,254); Shark = @(108,112,134)
        Top = @(18,18,32); Bottom = @(6,6,14); SandBg = @(24,24,34)
        Fish = @(@(180,190,254), @(203,166,247), @(148,226,213), @(245,194,231)) }
    "sunset"     = @{ Name = "Sunset"; Water = @(250,179,135); Kelp = @(166,227,161); Sand = @(249,226,175); Bubble = @(245,224,220); Stone = @(147,153,178)
        Crab = @(243,139,168); Pellet = @(249,226,175); Coral1 = @(243,139,168); Coral2 = @(235,160,172); Jelly = @(245,194,231); Shark = @(127,132,156)
        Top = @(70,34,44); Bottom = @(20,12,28); SandBg = @(56,40,38)
        Fish = @(@(249,226,175), @(243,139,168), @(245,194,231), @(116,199,236), @(203,166,247)) }
    "neon"       = @{ Name = "Neon"; Water = @(148,226,213); Kelp = @(166,227,161); Sand = @(180,190,254); Bubble = @(245,194,231); Stone = @(108,112,134)
        Crab = @(249,226,175); Pellet = @(249,226,175); Coral1 = @(245,194,231); Coral2 = @(137,180,250); Jelly = @(245,194,231); Shark = @(203,166,247)
        Top = @(16,10,38); Bottom = @(4,2,14); SandBg = @(22,14,40)
        Fish = @(@(245,194,231), @(148,226,213), @(249,226,175), @(137,180,250), @(203,166,247), @(166,227,161)) }
}
$themeIdx = [Math]::Max(0, [Array]::IndexOf($themeNames, $Theme))

# Color slots in the tone table
$cWater = 1; $cKelp = 2; $cSand = 3; $cBubble = 4; $cStone = 5; $cCrab = 6; $cPellet = 7; $cCoral1 = 8; $cCoral2 = 9
$cJelly = 10; $cShark = 11; $cRay = 12; $cSnow = 13; $cGlow = 14; $cFoam = 15; $cGold = 16; $cAlert = 17; $cFish = 20

function Fg($rgb, [double]$f) {
    "$esc[38;2;$([int][Math]::Min(255, $rgb[0] * $f));$([int][Math]::Min(255, $rgb[1] * $f));$([int][Math]::Min(255, $rgb[2] * $f))m"
}
function Bg($rgb, [double]$f) {
    "$esc[48;2;$([int][Math]::Min(255, $rgb[0] * $f));$([int][Math]::Min(255, $rgb[1] * $f));$([int][Math]::Min(255, $rgb[2] * $f))m"
}

function Build-Table($def, [double]$dim) {
    $t  = New-Object 'string[]' 40
    $ff = 0.55 + 0.45 * $dim                       # fish stay readable at night
    $jf = [Math]::Max($dim, 0.85)                  # jellyfish glow
    $t[$cWater]  = Fg $def.Water  $dim
    $t[$cKelp]   = Fg $def.Kelp   $dim
    $t[$cSand]   = Fg $def.Sand   $dim
    $t[$cBubble] = Fg $def.Bubble ([Math]::Max($dim, 0.7))
    $t[$cStone]  = Fg $def.Stone  $dim
    $t[$cCrab]   = Fg $def.Crab   $ff
    $t[$cPellet] = Fg $def.Pellet ([Math]::Max($dim, 0.8))
    $t[$cCoral1] = Fg $def.Coral1 $dim
    $t[$cCoral2] = Fg $def.Coral2 $dim
    $t[$cJelly]  = Fg $def.Jelly  $jf
    $t[$cShark]  = Fg $def.Shark  $ff
    $t[$cRay]    = Fg $def.Water  (0.42 * $dim)
    $t[$cSnow]   = Fg $def.Bubble (0.38 * $dim)
    $t[$cGlow]   = Fg $def.Bubble 1.0
    $t[$cFoam]   = Fg @([int]($def.Water[0] * 0.4 + 153), [int]($def.Water[1] * 0.4 + 153), [int]($def.Water[2] * 0.4 + 153)) ([Math]::Max($dim, 0.75))
    $t[$cGold]   = Fg $def.Pellet 1.0
    $t[$cAlert]  = Fg $def.Crab 1.0
    for ($i = 0; $i -lt $def.Fish.Count -and $i -lt 12; $i++) { $t[$cFish + $i] = Fg $def.Fish[$i] $ff }
    return $t
}

function Build-RowBg($def, [double]$dim, [int]$rows, [int]$sandRow, [bool]$on) {
    $a = New-Object 'string[]' $rows
    for ($r = 0; $r -lt $rows; $r++) {
        if (-not $on) { $a[$r] = ""; continue }
        $fr = $r / [double][Math]::Max(1, $rows - 1)
        if ($r -ge $sandRow) { $a[$r] = Bg $def.SandBg $dim; continue }
        $c = @(
            ($def.Top[0] + ($def.Bottom[0] - $def.Top[0]) * $fr),
            ($def.Top[1] + ($def.Bottom[1] - $def.Top[1]) * $fr),
            ($def.Top[2] + ($def.Bottom[2] - $def.Top[2]) * $fr)
        )
        $f = if ($r -eq 0) { 1.5 * $dim } else { $dim }
        $a[$r] = Bg $c $f
    }
    return $a
}

# ---------- sprites ----------
function Get-Mirror([string]$s) {
    $a = $s.ToCharArray()
    [Array]::Reverse($a)
    for ($i = 0; $i -lt $a.Length; $i++) {
        switch ([string]$a[$i]) {
            '/' { $a[$i] = '\' }  '\' { $a[$i] = '/' }
            '(' { $a[$i] = ')' }  ')' { $a[$i] = '(' }
            '<' { $a[$i] = '>' }  '>' { $a[$i] = '<' }
            '[' { $a[$i] = ']' }  ']' { $a[$i] = '[' }
            '{' { $a[$i] = '}' }  '}' { $a[$i] = '{' }
        }
    }
    return (-join $a)
}
function New-Sprite([string[]]$rows) {
    $wd = ($rows | Measure-Object -Property Length -Maximum).Maximum
    $r  = @($rows | ForEach-Object { $_.PadRight($wd) })
    $l  = @($r | ForEach-Object { Get-Mirror $_ })
    [PSCustomObject]@{ R = $r; L = $l; W = [int]$wd; H = $r.Count }
}

$soloSpecies = @(
    @{ Spr = (New-Sprite @('><(((o>'));  Sp = @(0.28, 0.50) },
    @{ Spr = (New-Sprite @('><>'));      Sp = @(0.30, 0.55) },
    @{ Spr = (New-Sprite @(">))'>"));    Sp = @(0.28, 0.50) },
    @{ Spr = (New-Sprite @('><(((*>'));  Sp = @(0.25, 0.45) },
    @{ Spr = (New-Sprite @(">=))'>"));   Sp = @(0.25, 0.45) },
    @{ Spr = (New-Sprite @(">-('>"));    Sp = @(0.30, 0.50) },
    @{ Spr = (New-Sprite @('  /\   ', '><(o  )>', '  \/   ')); Sp = @(0.16, 0.28) }     # angelfish (rare, big, slow)
)
$schoolSpecies = @{ Spr = (New-Sprite @('><>')); Sp = @(0.38, 0.52) }
$sharkSpr  = New-Sprite @('         /\          ', '  ______/  \_______  ', ' <_______________o_> ')
$jellyA    = New-Sprite @(' .-''-. ', '(_____)', ' /|/|\ ')
$jellyB    = New-Sprite @(' .-''-. ', '(_____)', ' \|\|/ ')
$chestShut = @(' .-----. ', ' |__$__| ')
$chestOpen = @(' .~~~~~. ', ' |_____| ')
$crabA = '(\/)o_o(\/)'
$crabB = '(\/)o.o(\/)'

# ---------- state ----------
$clk        = [System.Diagnostics.Stopwatch]::StartNew()
$fishes     = New-Object System.Collections.Generic.List[object]
$bubbles    = New-Object System.Collections.Generic.List[object]
$foods      = New-Object System.Collections.Generic.List[object]
$jellies    = New-Object System.Collections.Generic.List[object]
$snow       = New-Object System.Collections.Generic.List[object]
$schools    = @{}
$schoolSeq  = 0
$shark      = $null
$sharkIn    = $rand.Next(1500, 2800)
$fed        = 0
$tick       = 0
$paused     = $false
$speedMult  = $Speed
$dayMode    = 0              # 0 auto cycle, 1 always day, 2 always night
$ambient    = $true          # light rays + drifting particles
$bgOn       = -not $NoBackground
$showHud    = -not $NoHud
$crab       = [PSCustomObject]@{ X = 20.0; Dir = 1; Pause = 0; Eat = 0 }
$chest      = [PSCustomObject]@{ Open = 0; Next = 120 }
$layout     = $null
$lastW = -1; $lastH = -1; $lastDim = -1.0; $lastTheme = -1; $lastBg = $bgOn
$charBuf = $null; $toneBuf = $null; $prevChar = $null; $prevTone = $null
$tbl = $null; $rowBg = $null; $dimQ = 1.0; $isNight = $false
$sb  = New-Object System.Text.StringBuilder 65536
$hudRgb = "$esc[38;2;166;173;200m"
$hudLo  = "$esc[38;2;108;112;134m"
$w = 0; $h = 0; $surfaceRow = 0; $sandRow = 0; $kelpBase = 0

function Put([int]$x, [int]$y, [string]$s, [int]$t) {
    if ($y -lt 0 -or $y -ge $script:h) { return }
    $row = $y * $script:w
    for ($i = 0; $i -lt $s.Length; $i++) {
        $px = $x + $i
        if ($px -ge 0 -and $px -lt $script:w) {
            $c = $s[$i]
            if ($c -ne ' ') { $script:charBuf[$row + $px] = $c; $script:toneBuf[$row + $px] = $t }
        }
    }
}

function Invalidate-All { for ($i = 0; $i -lt $script:prevTone.Length; $i++) { $script:prevTone[$i] = 255 } }

function New-Fish($sp, [double]$x, [double]$y, [int]$dir, [int]$cidx, [int]$school, [double]$spd) {
    [PSCustomObject]@{
        X = $x; Y = $y; Vx = $dir * $spd; Vy = 0.0; Dir = $dir; Speed = $spd; Spr = $sp.Spr
        Color = $cidx; School = $school; TargetY = $y; Turn = $rand.Next(80, 420); Flee = 0; Bob = $rand.NextDouble() * 6.28
    }
}

function Add-Solo {
    $i  = if ($rand.NextDouble() -lt 0.12) { $soloSpecies.Count - 1 } else { $rand.Next(0, $soloSpecies.Count - 1) }
    $sp = $soloSpecies[$i]
    $dir = if ($rand.Next(2) -eq 0) { 1 } else { -1 }
    $x  = if ($dir -eq 1) { -[double]$sp.Spr.W } else { [double]$script:w + 1 }
    $y  = [double]$rand.Next(2, [Math]::Max(4, $script:kelpBase - 4))
    $spd = $sp.Sp[0] + $rand.NextDouble() * ($sp.Sp[1] - $sp.Sp[0])
    $script:fishes.Add((New-Fish $sp $x $y $dir $rand.Next(0, 12) -1 $spd))
}

function Add-School([int]$n, [bool]$offscreen) {
    $id  = $script:schoolSeq++
    $dir = if ($rand.Next(2) -eq 0) { 1 } else { -1 }
    $cx  = if ($offscreen) { if ($dir -eq 1) { -6.0 } else { [double]$script:w + 6 } } else { [double]$rand.Next(8, [Math]::Max(10, $script:w - 8)) }
    $cy  = [double]$rand.Next(3, [Math]::Max(5, $script:kelpBase - 5))
    $cid = $rand.Next(0, 12)
    $base = $schoolSpecies.Sp[0] + $rand.NextDouble() * ($schoolSpecies.Sp[1] - $schoolSpecies.Sp[0])
    for ($i = 0; $i -lt $n; $i++) {
        $script:fishes.Add((New-Fish $schoolSpecies ($cx + $rand.Next(-5, 6)) ($cy + $rand.Next(-2, 3)) $dir $cid $id ($base * (0.93 + $rand.NextDouble() * 0.14))))
    }
}

function Add-Bubble([double]$x, [double]$y) {
    if ($script:bubbles.Count -gt 300) { return }
    $script:bubbles.Add([PSCustomObject]@{ X = $x; Y = $y; Vy = 0.18 + $rand.NextDouble() * 0.16; Ph = $rand.NextDouble() * 6.28 })
}

function New-Layout([int]$w, [int]$h) {
    $r   = [System.Random]::new($w * 977 + $h)
    $kb  = $h - 3
    $decor = New-Object System.Collections.Generic.List[object]
    $kelp  = New-Object System.Collections.Generic.List[object]
    $zones = New-Object System.Collections.Generic.List[object]
    $castleX = -1; $chestX = -1
    if ($w -ge 70) {
        $castleX = [int]($w * 0.20)
        $zones.Add(@(($castleX - 1), ($castleX + 10)))
        $decor.Add([PSCustomObject]@{ X = $castleX; Y = $kb - 2; Rows = @(' []_[]_[]', ' |  __  |', ' | |  | |'); Tone = $cStone })
    }
    if ($w -ge 50) {
        $chestX = [int]($w * 0.64)
        $zones.Add(@(($chestX - 1), ($chestX + 10)))
    }
    $free = { param($x) foreach ($z in $zones) { if ($x -ge $z[0] -and $x -le $z[1]) { return $false } }; return $true }
    $kn = [Math]::Max(3, [Math]::Min(16, [int]($w / 13)))
    $maxH = [Math]::Max(5, [Math]::Min(13, $h - 9))
    for ($i = 0; $i -lt $kn; $i++) {
        for ($try = 0; $try -lt 12; $try++) {
            $x = $r.Next(3, [Math]::Max(5, $w - 4))
            $ok = (& $free $x)
            foreach ($k in $kelp) { if ([Math]::Abs($k.X - $x) -lt 4) { $ok = $false } }
            if ($ok) { $kelp.Add([PSCustomObject]@{ X = $x; Ht = $r.Next(5, $maxH + 1); Ph = $r.NextDouble() * 6.28 }); break }
        }
    }
    $cn = [Math]::Max(2, [int]($w / 22))
    for ($i = 0; $i -lt $cn; $i++) {
        $x = $r.Next(3, [Math]::Max(5, $w - 8))
        if (-not (& $free $x) -or -not (& $free ($x + 5))) { continue }
        switch ($r.Next(0, 5)) {
            0 { $decor.Add([PSCustomObject]@{ X = $x; Y = $kb - 1; Rows = @('\|/', ' | '); Tone = $cCoral1 }) }
            1 { $decor.Add([PSCustomObject]@{ X = $x; Y = $kb - 1; Rows = @('(Y)', ' | '); Tone = $cCoral2 }) }
            2 { $decor.Add([PSCustomObject]@{ X = $x; Y = $kb;     Rows = @('/^\'); Tone = $cStone }) }
            3 { $decor.Add([PSCustomObject]@{ X = $x; Y = $kb;     Rows = @('*');   Tone = $cCoral2 }) }
            default { $decor.Add([PSCustomObject]@{ X = $x; Y = $kb; Rows = @('(@)'); Tone = $cSand }) }
        }
    }
    $rays = New-Object System.Collections.Generic.List[object]
    $rn = [Math]::Max(2, [Math]::Min(5, [int]($w / 40)))
    for ($i = 0; $i -lt $rn; $i++) { $rays.Add([PSCustomObject]@{ X0 = $r.NextDouble() * $w; Sl = 0.45 + $r.NextDouble() * 0.35; Ph = $r.NextDouble() * 6.28 }) }
    [PSCustomObject]@{ Kelp = $kelp; Decor = $decor; ChestX = $chestX; Rays = $rays }
}

[Console]::Write("$esc[?25l$esc[2J")
try {
    while ($true) {
        $nowMs = $clk.ElapsedMilliseconds

        # ---------- size ----------
        $w = [Math]::Max(30, [int]$Host.UI.RawUI.WindowSize.Width)
        $h = [Math]::Max(12, [int]$Host.UI.RawUI.WindowSize.Height - 1)
        $surfaceRow = 0
        $sandRow    = $h - 2
        $kelpBase   = $h - 3
        $minY       = 2.0

        if ($w -ne $lastW -or $h -ne $lastH) {
            $lastW = $w; $lastH = $h
            $charBuf  = New-Object char[] ($w * $h)
            $toneBuf  = New-Object byte[] ($w * $h)
            $prevChar = New-Object char[] ($w * $h)
            $prevTone = New-Object byte[] ($w * $h)
            Invalidate-All
            $layout = New-Layout $w $h
            $snow.Clear()
            $sn = [Math]::Max(8, [int]($w * $h / 160))
            for ($i = 0; $i -lt $sn; $i++) {
                $snow.Add([PSCustomObject]@{ X = $rand.NextDouble() * $w; Y = $rand.NextDouble() * $h; Vy = 0.03 + $rand.NextDouble() * 0.07; Ph = $rand.NextDouble() * 6.28; Glow = ($rand.NextDouble() -lt 0.3) })
            }
            $lastDim = -1.0
            if ($fishes.Count -eq 0) {
                $schoolFish = [int][Math]::Floor($FishCount * 0.4)
                $placed = 0
                while ($schoolFish -ge 3) { $n = [Math]::Min(6, $schoolFish); Add-School $n $false; $schoolFish -= $n; $placed += $n }
                for ($i = $placed; $i -lt $FishCount; $i++) {
                    Add-Solo
                    $fx = $fishes[$fishes.Count - 1]
                    $fx.X = [double]$rand.Next(2, [Math]::Max(10, $w - 12)); $fx.Y = [double]$rand.Next(3, [Math]::Max(5, $kelpBase - 5))
                }
                for ($i = 0; $i -lt [Math]::Max(1, [int]($w / 55)); $i++) {
                    $jellies.Add([PSCustomObject]@{ X = [double]$rand.Next(6, [Math]::Max(8, $w - 8)); Y = [double]$rand.Next(4, [Math]::Max(6, $kelpBase - 4)); Ph = $rand.NextDouble() * 6.28; Dr = $rand.NextDouble() * 6.28 })
                }
                $crab.X = [double][Math]::Max(6, [int]($w * 0.4))
            } else {
                foreach ($f in $fishes) { if ($f.X -gt ($w - 3)) { $f.X = [double]$rand.Next(1, [Math]::Max(2, $w - 10)) } }
            }
            [Console]::Write("$esc[2J")
        }
        $maxFy = [double][Math]::Max(4, $kelpBase - 2)

        # ---------- input ----------
        while ([Console]::KeyAvailable) {
            $k = [Console]::ReadKey($true); $kc = $k.KeyChar
            switch ($k.Key) {
                'Q'         { return }
                'Escape'    { return }
                'F'         { if ($fishes.Count -lt 60) { Add-Solo } }
                'D'         { if ($fishes.Count -gt 1) { $fishes.RemoveAt($fishes.Count - 1) } }
                'V'         { if ($fishes.Count -lt 54) { Add-School 6 $true } }
                'B'         { $bx = $rand.Next(5, [Math]::Max(10, $w - 5)); for ($i = 0; $i -lt 9; $i++) { Add-Bubble ($bx + $rand.Next(-1, 2)) ($kelpBase - $i * 0.8) } }
                'E'         {
                    $fx = $rand.Next(6, [Math]::Max(12, $w - 6))
                    for ($i = 0; $i -lt 7; $i++) { $foods.Add([PSCustomObject]@{ X = [double]($fx + $rand.Next(-4, 5)); Y = [double](1 + $rand.NextDouble() * 2); Settled = $false; Life = 0; Ph = $rand.NextDouble() * 6.28 }) }
                }
                'S'         { if ($null -eq $shark) { $sharkIn = 0 } }
                'J'         { if ($jellies.Count -lt 6) { $jellies.Add([PSCustomObject]@{ X = [double]$rand.Next(6, [Math]::Max(8, $w - 8)); Y = [double]($kelpBase - 3); Ph = $rand.NextDouble() * 6.28; Dr = $rand.NextDouble() * 6.28 }) } else { $jellies.Clear() } }
                'C'         { $themeIdx = ($themeIdx + 1) % $themeNames.Count }
                'N'         { $dayMode = ($dayMode + 1) % 3; $lastDim = -1.0 }
                'G'         { $ambient = -not $ambient }
                'K'         { $bgOn = -not $bgOn }
                'H'         { $showHud = -not $showHud }
                'Spacebar'  { $paused = -not $paused }
                'UpArrow'   { $speedMult = [Math]::Min(3.0, $speedMult + 0.25) }
                'DownArrow' { $speedMult = [Math]::Max(0.25, $speedMult - 0.25) }
                default {
                    if     ($kc -eq '+' -or $kc -eq '=') { $speedMult = [Math]::Min(3.0, $speedMult + 0.25) }
                    elseif ($kc -eq '-' -or $kc -eq '_') { $speedMult = [Math]::Max(0.25, $speedMult - 0.25) }
                }
            }
        }

        # ---------- day / night + color tables ----------
        $def = $themeDefs[$themeNames[$themeIdx]]
        $v = switch ($dayMode) { 0 { 0.5 + 0.5 * [Math]::Sin(2 * [Math]::PI * $nowMs / 240000.0 + [Math]::PI / 2) } 1 { 1.0 } default { 0.0 } }
        $dimNew = [Math]::Floor((0.40 + 0.60 * $v) * 20) / 20.0
        if ($dimNew -ne $lastDim -or $themeIdx -ne $lastTheme -or $bgOn -ne $lastBg) {
            $lastDim = $dimNew; $lastTheme = $themeIdx; $lastBg = $bgOn; $dimQ = $dimNew
            $tbl   = [string[]](Build-Table $def $dimQ)
            $rowBg = [string[]](Build-RowBg $def $dimQ $h $sandRow $bgOn)
            Invalidate-All
        }
        $isNight = ($dimQ -lt 0.62)
        $palN = $def.Fish.Count

        # ---------- simulate ----------
        if (-not $paused) {
            $tick++
            $sm = $speedMult

            # shark (scares everyone)
            $sharkIn--
            if ($null -eq $shark -and $sharkIn -le 0) {
                $sd = if ($rand.Next(2) -eq 0) { 1 } else { -1 }
                $shark = [PSCustomObject]@{ X = $(if ($sd -eq 1) { -[double]$sharkSpr.W } else { [double]$w }); Y = [double]$rand.Next(4, [Math]::Max(6, $kelpBase - 6)); Dir = $sd }
                $sharkIn = $rand.Next(1800, 3600)
            }
            if ($null -ne $shark) {
                $shark.X += $shark.Dir * 0.55 * $sm
                if (($shark.Dir -eq 1 -and $shark.X -gt ($w + 2)) -or ($shark.Dir -eq -1 -and $shark.X -lt (-$sharkSpr.W - 2))) { $shark = $null }
            }

            # ambient bubbles
            if ($rand.NextDouble() -lt 0.12) { Add-Bubble ([double]$rand.Next(3, [Math]::Max(6, $w - 3))) ([double]$kelpBase) }
            foreach ($kl in $layout.Kelp) { if ($rand.NextDouble() -lt 0.004) { Add-Bubble ([double]$kl.X) ([double]($kelpBase - $kl.Ht)) } }

            # treasure chest
            if ($layout.ChestX -ge 0) {
                if ($chest.Open -gt 0) {
                    $chest.Open--
                    if (($chest.Open % 4) -eq 0) { Add-Bubble ([double]($layout.ChestX + 4 + $rand.Next(-1, 2))) ([double]($kelpBase - 2)) }
                } else {
                    $chest.Next--
                    if ($chest.Next -le 0) { $chest.Open = 36; $chest.Next = $rand.Next(160, 340) }
                }
            }

            # bubbles
            for ($i = $bubbles.Count - 1; $i -ge 0; $i--) {
                $b = $bubbles[$i]
                $b.Y -= $b.Vy * $sm
                $b.X += [Math]::Sin($b.Ph + $b.Y * 0.45) * 0.10
                if ($b.Y -le 1.5) { $bubbles.RemoveAt($i) }
            }

            # food
            for ($i = $foods.Count - 1; $i -ge 0; $i--) {
                $p = $foods[$i]
                if ($p.Settled) { $p.Life--; if ($p.Life -le 0) { $foods.RemoveAt($i) }; continue }
                $p.Y += 0.20 * $sm
                $p.X += [Math]::Sin($p.Ph + $p.Y * 0.8) * 0.04
                if ($p.Y -ge $kelpBase) { $p.Y = [double]$kelpBase; $p.Settled = $true; $p.Life = 600 }
            }

            # crab: wanders, walks to fallen food and eats it
            if ($crab.Eat -gt 0) { $crab.Eat-- }
            elseif ($crab.Pause -gt 0) { $crab.Pause-- }
            else {
                $tgt = $null; $bd = 1e9
                foreach ($p in $foods) { if ($p.Settled) { $dd = [Math]::Abs($p.X - ($crab.X + 5)); if ($dd -lt $bd) { $bd = $dd; $tgt = $p } } }
                if ($null -ne $tgt) {
                    if ($bd -lt 2.5) { [void]$foods.Remove($tgt); $crab.Eat = 14; $fed++ }
                    else { $crab.Dir = if ($tgt.X -gt ($crab.X + 5)) { 1 } else { -1 }; $crab.X += $crab.Dir * 0.35 * $sm }
                } else {
                    $crab.X += $crab.Dir * 0.2 * $sm
                    if ($rand.NextDouble() -lt 0.006) { $crab.Pause = $rand.Next(20, 80); if ($rand.NextDouble() -lt 0.4) { $crab.Dir = -$crab.Dir } }
                }
                if ($crab.X -gt ($w - 12)) { $crab.Dir = -1 } elseif ($crab.X -lt 3) { $crab.Dir = 1 }
            }

            # jellyfish
            foreach ($j in $jellies) {
                $j.Ph += 0.10 * $sm
                $rise = [Math]::Max(0.0, [Math]::Sin($j.Ph)) * 0.20
                $j.Y += (0.035 - $rise) * $sm
                $j.X += [Math]::Sin($j.Ph * 0.35 + $j.Dr) * 0.06 * $sm
                if ($j.Y -lt 3) { $j.Y = [double]($kelpBase - 3); $j.X = [double]$rand.Next(6, [Math]::Max(8, $w - 8)) }
                if ($j.Y -gt ($kelpBase - 3)) { $j.Y = [double]($kelpBase - 3) }
                if ($j.X -lt 2) { $j.X = 2.0 } elseif ($j.X -gt ($w - 9)) { $j.X = [double]($w - 9) }
            }

            # schools: shared heading / depth, recomputed from members each frame
            foreach ($s in $schools.Values) { $s.N = 0; $s.SX = 0.0; $s.SY = 0.0 }
            foreach ($f in $fishes) {
                if ($f.School -lt 0) { continue }
                if (-not $schools.ContainsKey($f.School)) {
                    $schools[$f.School] = [PSCustomObject]@{ Dir = $f.Dir; TargetY = $f.Y; Timer = $rand.Next(80, 300); CX = $f.X; CY = $f.Y; N = 0; SX = 0.0; SY = 0.0 }
                }
                $s = $schools[$f.School]; $s.N++; $s.SX += $f.X; $s.SY += $f.Y
            }
            foreach ($s in $schools.Values) {
                if ($s.N -le 0) { continue }
                $s.CX = $s.SX / $s.N; $s.CY = $s.SY / $s.N
                $s.Timer--
                if ($s.Timer -le 0) {
                    $s.Timer = $rand.Next(100, 380)
                    if ($rand.NextDouble() -lt 0.5) { $s.Dir = -$s.Dir }
                    $s.TargetY = $minY + $rand.NextDouble() * ($maxFy - $minY - 2)
                }
                if ($s.CX -lt 10) { $s.Dir = 1 } elseif ($s.CX -gt ($w - 12)) { $s.Dir = -1 }
            }

            # fish
            for ($fi = 0; $fi -lt $fishes.Count; $fi++) {
                $f = $fishes[$fi]
                $sw = $f.Spr.W; $sh = $f.Spr.H
                $mouth = if ($f.Dir -eq 1) { $f.X + $sw - 1 } else { $f.X }
                $cy = $f.Y + ($sh - 1) / 2.0
                $boost = 1.0
                $targetY = $f.TargetY

                # flee from shark
                if ($null -ne $shark) {
                    $sdx = ($f.X + $sw / 2.0) - ($shark.X + $sharkSpr.W / 2.0)
                    $sdy = $cy - ($shark.Y + 1)
                    if ([Math]::Abs($sdx) -lt 30 -and [Math]::Abs($sdy) -lt 7) {
                        $f.Flee = 28
                        $f.Dir = if ($sdx -ge 0) { 1 } else { -1 }
                        $targetY = $f.Y + $(if ($sdy -ge 0) { 4 } else { -4 })
                    }
                }

                $hunt = $null
                if ($f.Flee -gt 0) { $f.Flee--; $boost = 2.3 }
                else {
                    $bd = 1e9
                    foreach ($p in $foods) {
                        if ($p.Settled) { continue }
                        $dd = [Math]::Abs($p.X - $mouth) + 2.0 * [Math]::Abs($p.Y - $cy)
                        if ($dd -lt $bd) { $bd = $dd; $hunt = $p }
                    }
                    if ($null -ne $hunt -and $bd -lt 60) {
                        $f.Dir = if ($hunt.X -ge $mouth) { 1 } else { -1 }
                        $targetY = $hunt.Y - ($sh - 1) / 2.0
                        $boost = 1.7
                        if ([Math]::Abs($hunt.X - $mouth) -lt 2.0 -and [Math]::Abs($hunt.Y - $cy) -lt 1.4) {
                            [void]$foods.Remove($hunt); $fed++
                            Add-Bubble $mouth $cy
                        }
                    } else {
                        $hunt = $null
                        if ($f.School -ge 0) {
                            $s = $schools[$f.School]
                            $f.Dir = if ([Math]::Abs($s.CX - $f.X) -gt 12) { if ($s.CX -gt $f.X) { 1 } else { -1 } } else { $s.Dir }
                            $targetY = $s.TargetY + [Math]::Sin($f.Bob) * 1.6
                        } else {
                            $f.Turn--
                            if ($f.Turn -le 0) {
                                $f.Turn = $rand.Next(80, 420)
                                if ($rand.NextDouble() -lt 0.45) { $f.Dir = -$f.Dir }
                                $f.TargetY = $minY + $rand.NextDouble() * ($maxFy - $minY - $sh)
                            }
                        }
                    }
                }

                # soft turn at the walls
                if ($f.X -lt 1 -and $f.Dir -eq -1) { $f.Dir = 1 }
                elseif (($f.X + $sw) -gt ($w - 1) -and $f.Dir -eq 1) { $f.Dir = -1 }

                $f.Vx += (($f.Dir * $f.Speed * $boost) - $f.Vx) * 0.10
                $want = [Math]::Max(-0.18, [Math]::Min(0.18, ($targetY - $f.Y) * 0.05))
                $f.Vy += ($want - $f.Vy) * 0.15
                $f.X += $f.Vx * $sm
                $f.Y += ($f.Vy + [Math]::Sin($tick * 0.12 + $f.Bob) * 0.012) * $sm
                if ($f.Y -lt $minY) { $f.Y = $minY } elseif ($f.Y -gt ($maxFy - $sh + 1)) { $f.Y = $maxFy - $sh + 1 }
                if ($rand.NextDouble() -lt 0.0012) { Add-Bubble $mouth $f.Y }
            }

            # drifting particles
            foreach ($p in $snow) {
                $p.Y += $p.Vy * $sm
                $p.X += [Math]::Sin($tick * 0.03 + $p.Ph) * 0.03
                if ($p.Y -ge ($sandRow - 1)) { $p.Y = 2.0; $p.X = $rand.NextDouble() * $w }
            }
        }

        # ---------- draw (back to front) ----------
        [Array]::Clear($charBuf, 0, $charBuf.Length)
        [Array]::Clear($toneBuf, 0, $toneBuf.Length)

        # light rays (day) and plankton
        if ($ambient) {
            if (-not $isNight) {
                foreach ($ray in $layout.Rays) {
                    $x0 = $ray.X0 + [Math]::Sin($tick * 0.01 + $ray.Ph) * 4
                    for ($y = 1; $y -lt ($sandRow - 2); $y++) {
                        if ((($y + [int]$ray.Ph) % 3) -ne 0) { continue }
                        $rx = [int]($x0 + $y * $ray.Sl)
                        if ($rx -ge 0 -and $rx -lt $w) { $charBuf[$y * $w + $rx] = [char]'\'; $toneBuf[$y * $w + $rx] = $cRay }
                    }
                }
            }
            foreach ($p in $snow) {
                $px = [int]$p.X; $py = [int]$p.Y
                if ($px -lt 0 -or $px -ge $w -or $py -lt 1 -or $py -ge $sandRow) { continue }
                if ($isNight -and $p.Glow) {
                    if ([Math]::Sin($tick * 0.08 + $p.Ph * 3) -gt 0.2) { $charBuf[$py * $w + $px] = [char]'*'; $toneBuf[$py * $w + $px] = $cGlow }
                } else {
                    $charBuf[$py * $w + $px] = [char]'.'; $toneBuf[$py * $w + $px] = $cSnow
                }
            }
        }

        # decor (castle, corals, rocks, shells)
        foreach ($d in $layout.Decor) { for ($r = 0; $r -lt $d.Rows.Count; $r++) { Put $d.X ($d.Y + $r) $d.Rows[$r] $d.Tone } }

        # chest
        if ($layout.ChestX -ge 0) {
            $crow = if ($chest.Open -gt 0) { $chestOpen } else { $chestShut }
            Put $layout.ChestX ($kelpBase - 1) $crow[0] $cGold
            Put $layout.ChestX $kelpBase $crow[1] $cGold
            if ($chest.Open -gt 0 -and (($tick % 6) -lt 3)) { Put ($layout.ChestX + 4) ($kelpBase - 2) '*' $cGlow }
        }

        # kelp (sways sideways more toward the tip)
        foreach ($kl in $layout.Kelp) {
            for ($j = 0; $j -lt $kl.Ht; $j++) {
                $ky = $kelpBase - $j
                if ($ky -le 2) { break }
                $off = [int][Math]::Round([Math]::Sin($tick * 0.07 + $kl.Ph + $j * 0.5) * [Math]::Min(1.6, $j * 0.2))
                $kx = $kl.X + $off
                if ($kx -ge 0 -and $kx -lt $w) {
                    $charBuf[$ky * $w + $kx] = $(if ((($j + [int]($tick / 5)) % 2) -eq 0) { [char]'(' } else { [char]')' })
                    $toneBuf[$ky * $w + $kx] = $cKelp
                }
            }
        }

        # crab
        $crabSprite = if ($crab.Eat -gt 0) { if (($tick % 4) -lt 2) { $crabA } else { $crabB } } elseif (($tick % 8) -lt 4) { $crabA } else { $crabB }
        Put ([int]$crab.X) $kelpBase $crabSprite $cCrab

        # bubbles (grow as they rise)
        $span = [double][Math]::Max(1, $kelpBase - 1)
        foreach ($b in $bubbles) {
            $bx = [int][Math]::Round($b.X); $by = [int]$b.Y
            if ($bx -ge 0 -and $bx -lt $w -and $by -ge 1 -and $by -lt $sandRow) {
                $fr = ($kelpBase - $b.Y) / $span
                $charBuf[$by * $w + $bx] = $(if ($fr -lt 0.35) { [char]'.' } elseif ($fr -lt 0.75) { [char]'o' } else { [char]'O' })
                $toneBuf[$by * $w + $bx] = $cBubble
            }
        }

        # food
        foreach ($p in $foods) {
            $px = [int]$p.X; $py = [int]$p.Y
            if ($px -ge 0 -and $px -lt $w -and $py -ge 1 -and $py -lt $sandRow) { $charBuf[$py * $w + $px] = [char]'*'; $toneBuf[$py * $w + $px] = $cPellet }
        }

        # jellyfish
        foreach ($j in $jellies) {
            $spr = if ([Math]::Sin($j.Ph) -gt 0) { $jellyA } else { $jellyB }
            for ($r = 0; $r -lt $spr.H; $r++) { Put ([int]$j.X) ([int]$j.Y + $r) $spr.R[$r] $cJelly }
        }

        # fish
        foreach ($f in $fishes) {
            $rows = @(if ($f.Dir -eq 1) { $f.Spr.R } else { $f.Spr.L })
            $tone = $cFish + ($f.Color % $palN)
            $ix = [int][Math]::Floor($f.X); $iy = [int][Math]::Floor($f.Y)
            for ($r = 0; $r -lt $rows.Count; $r++) { Put $ix ($iy + $r) $rows[$r] $tone }
            if ($f.Flee -gt 0) { Put ($ix + [int]($f.Spr.W / 2)) ($iy - 1) '!' $cAlert }
        }

        # shark
        if ($null -ne $shark) {
            $rows = @(if ($shark.Dir -eq 1) { $sharkSpr.R } else { $sharkSpr.L })
            for ($r = 0; $r -lt $rows.Count; $r++) { Put ([int]$shark.X) ([int]$shark.Y + $r) $rows[$r] $cShark }
        }

        # surface waves
        for ($x = 0; $x -lt $w; $x++) {
            $wv = [Math]::Sin($x * 0.45 + $tick * 0.13)
            if ($wv -gt 0.55)      { $charBuf[$x] = [char]'~'; $toneBuf[$x] = $cFoam }
            elseif ($wv -gt -0.2)  { $charBuf[$x] = [char]'~'; $toneBuf[$x] = $cWater }
            else                   { $charBuf[$x] = [char]'-'; $toneBuf[$x] = $cWater }
            if ($wv -gt 0.2 -and $w -gt 0) { $charBuf[$w + $x] = [char]'.'; $toneBuf[$w + $x] = $cRay }
        }

        # seabed
        for ($x = 0; $x -lt $w; $x++) {
            $sc = if (($x % 7) -eq 0) { [char]':' } elseif (($x % 5) -eq 0) { [char]'.' } else { [char]'=' }
            $charBuf[$sandRow * $w + $x] = $sc; $toneBuf[$sandRow * $w + $x] = $cSand
            $charBuf[($h - 1) * $w + $x] = $(if ((($x * 7 + 3) % 11) -lt 3) { [char]'.' } else { [char]',' })
            $toneBuf[($h - 1) * $w + $x] = $cStone
        }

        # ---------- render (only cells that changed) ----------
        [void]$sb.Clear()
        if ($fastDiff) {
            [void]$sb.Append([AquaFrameDiff]::Run($charBuf, $toneBuf, $prevChar, $prevTone, $w, $h, $tbl, $rowBg))
        } else {
            $cur = -1
            for ($r = 0; $r -lt $h; $r++) {
                $off = $r * $w; $run = $false
                for ($c = 0; $c -lt $w; $c++) {
                    $i = $off + $c
                    $t = [int]$toneBuf[$i]; $ch = $charBuf[$i]
                    if ($t -eq $prevTone[$i] -and $ch -ceq $prevChar[$i]) { $run = $false; continue }
                    $prevTone[$i] = $t; $prevChar[$i] = $ch
                    if (-not $run) { [void]$sb.Append("$esc[$($r + 1);$($c + 1)H"); [void]$sb.Append($rowBg[$r]); $run = $true }
                    if ($t -eq 0) { [void]$sb.Append(' ') }
                    else { if ($t -ne $cur) { [void]$sb.Append($tbl[$t]); $cur = $t }; [void]$sb.Append($ch) }
                }
            }
        }
        [void]$sb.Append($reset)

        # ---------- status line ----------
        $statusRow = $h + 1
        if ($showHud) {
            $dayTxt = switch ($dayMode) { 0 { if ($isNight) { "night" } else { "day" } } 1 { "day (locked)" } default { "night (locked)" } }
            $stateTag = if ($paused) { "PAUSED" } else { "$($speedMult.ToString('0.00'))x" }
            $hud  = " $($def.Name) · $($fishes.Count) fish · fed $fed · $dayTxt · $stateTag"
            $keys = "  |  F/D fish  V school  E feed  B bubbles  S shark  J jelly  C theme  N day/night  G ambience  K bg  Up/Dn speed  Space pause  H hud  Q quit"
            if (($hud + $keys).Length -ge $w) { $keys = "" }
            if ($hud.Length -ge $w) { $hud = $hud.Substring(0, $w - 1) }
            [void]$sb.Append("$esc[$statusRow;1H$esc[2K$hudRgb$hud$hudLo$keys$reset")
        } else {
            [void]$sb.Append("$esc[$statusRow;1H$esc[2K$reset")
        }
        [Console]::Write($sb.ToString())
        Start-Sleep -Milliseconds 55
    }
} finally {
    [Console]::Write("$esc[0m$esc[2J$esc[H$esc[?25h")
}
