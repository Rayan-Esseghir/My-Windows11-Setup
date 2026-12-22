param(
    [ValidateSet("rainbow", "mix", "fire", "ocean", "lavender", "teal", "sapphire", "mauve", "rosewater", "green", "peach")]
    [string]$Color = "rainbow",
    [ValidateRange(1, 10)]
    [int]$Density = 6,            # 1-10, scales with window size (change live: Left/Right or 1-9,0)
    [ValidateRange(0, 500)]
    [int]$Pipes = 0,              # exact pipe count; 0 = derive from -Density
    [ValidateRange(5, 150)]
    [int]$Speed = 30,             # ms per frame, lower = faster
    [ValidateSet("rounded", "heavy", "double", "block", "ascii")]
    [string]$Style = "rounded",
    [ValidateRange(0, 500)]
    [int]$Trail = 0,              # 0 = pipes stay forever; N = each pipe only keeps its last N cells (snake mode)
    [ValidateRange(10, 95)]
    [int]$Fill = 55,              # % of the screen that may fill up before a fresh start (when Trail = 0)
    [ValidateRange(0, 100)]
    [int]$Curve = 18,             # % chance per step that a pipe turns
    [switch]$NoHud
)

$esc   = [char]27
$reset = "$esc[0m"

# ---------- colors ----------
$colorModes = @("rainbow", "mix", "fire", "ocean", "lavender", "teal", "sapphire", "mauve", "rosewater", "green", "peach")
$palette = @{
    "lavender"  = "$esc[38;2;180;190;254m"
    "teal"      = "$esc[38;2;148;226;213m"
    "sapphire"  = "$esc[38;2;116;199;236m"
    "mauve"     = "$esc[38;2;203;166;247m"
    "rosewater" = "$esc[38;2;245;224;220m"
    "green"     = "$esc[38;2;166;227;161m"
    "peach"     = "$esc[38;2;250;179;135m"
}
$rainbowKeys = @("lavender", "teal", "sapphire", "mauve", "rosewater", "green", "peach")
$hudRgb = "$esc[38;2;88;91;112m"
$hudHi  = "$esc[38;2;166;173;200m"

function Get-RgbEsc([double]$h, [double]$s, [double]$v) {
    $c  = $v * $s
    $hp = (($h % 360) + 360) % 360 / 60.0
    $x  = $c * (1 - [Math]::Abs(($hp % 2) - 1))
    $m  = $v - $c
    if     ($hp -lt 1) { $r = $c; $g = $x; $b = 0 }
    elseif ($hp -lt 2) { $r = $x; $g = $c; $b = 0 }
    elseif ($hp -lt 3) { $r = 0;  $g = $c; $b = $x }
    elseif ($hp -lt 4) { $r = 0;  $g = $x; $b = $c }
    elseif ($hp -lt 5) { $r = $x; $g = 0;  $b = $c }
    else               { $r = $c; $g = 0;  $b = $x }
    $ri = [int](($r + $m) * 255); $gi = [int](($g + $m) * 255); $bi = [int](($b + $m) * 255)
    return "$esc[38;2;${ri};${gi};${bi}m"
}

# 360-step gradient tables; every pipe walks through them as it grows, so each pipe fades through colors along its length
$grad = @{}
foreach ($gm in @("rainbow", "fire", "ocean")) {
    $arr = New-Object 'string[]' 360
    for ($i = 0; $i -lt 360; $i++) {
        $t = 0.5 - 0.5 * [Math]::Cos(2 * [Math]::PI * $i / 360.0)   # smooth 0..1..0 loop
        switch ($gm) {
            "rainbow" { $arr[$i] = Get-RgbEsc $i 0.55 1.0 }
            "fire"    { $arr[$i] = Get-RgbEsc (2 + 52 * $t) 0.85 1.0 }
            "ocean"   { $arr[$i] = Get-RgbEsc (165 + 95 * $t) 0.60 1.0 }
        }
    }
    $grad[$gm] = $arr
}

# ---------- styles ----------
# Order: V, H, TL(down-right), TR(down-left), BL(up-right), BR(up-left)
$styleNames = @("rounded", "heavy", "double", "block", "ascii")
$styles = @(
    @([char]0x2502, [char]0x2500, [char]0x256D, [char]0x256E, [char]0x2570, [char]0x256F),
    @([char]0x2503, [char]0x2501, [char]0x250F, [char]0x2513, [char]0x2517, [char]0x251B),
    @([char]0x2551, [char]0x2550, [char]0x2554, [char]0x2557, [char]0x255A, [char]0x255D),
    @([char]0x2588, [char]0x2588, [char]0x2588, [char]0x2588, [char]0x2588, [char]0x2588),
    @([char]'|',    [char]'-',    [char]'+',    [char]'+',    [char]'+',    [char]'+')
)

$trailSteps = @(0, 24, 64, 160)

# Direction: 0=Up, 1=Right, 2=Down, 3=Left
$dx = @(0, 1, 0, -1)
$dy = @(-1, 0, 1, 0)

function Get-PipeChar([int]$oldDir, [int]$newDir, [char[]]$st) {
    if ($oldDir -eq $newDir) {
        if ($oldDir -eq 0 -or $oldDir -eq 2) { return $st[0] } else { return $st[1] }
    }
    if (($oldDir -eq 0 -and $newDir -eq 1) -or ($oldDir -eq 3 -and $newDir -eq 2)) { return $st[2] }
    if (($oldDir -eq 0 -and $newDir -eq 3) -or ($oldDir -eq 1 -and $newDir -eq 2)) { return $st[3] }
    if (($oldDir -eq 2 -and $newDir -eq 1) -or ($oldDir -eq 3 -and $newDir -eq 0)) { return $st[4] }
    return $st[5]
}

# ---------- state ----------
$rng        = New-Object System.Random
$modeIdx    = [Math]::Max(0, [Array]::IndexOf($colorModes, $Color))
$styleIdx   = [Math]::Max(0, [Array]::IndexOf($styleNames, $Style))
$trailIdx   = 0
$trailLen   = $Trail
if ($Trail -gt 0) { $trailIdx = -1 }          # custom trail length from the command line
$density    = $Density
$fixedCount = $Pipes
$speedMs    = $Speed
$curveP     = $Curve / 100.0
$fillMax    = $Fill / 100.0
$showHud    = -not $NoHud
$paused     = $false

$w = 0; $hh = 0; $lastW = -1; $lastH = -1
$grid       = $null
$filled     = 0
$stall      = 0
$hudDirty   = $true
$heads      = [System.Collections.Generic.List[object]]::new()

function Get-TargetCount {
    if ($script:fixedCount -gt 0) { return $script:fixedCount }
    $n = [int][Math]::Round($script:w * $script:hh * $script:density / 1200.0)
    return [Math]::Max(1, [Math]::Min(400, $n))
}

function New-PipeObj {
    [PSCustomObject]@{
        X = 0; Y = 0; Dir = 0; G = $script:rng.Next(0, 360); Color = $script:rainbowKeys[$script:rng.Next(0, $script:rainbowKeys.Count)]
        Alive = $false
        Q = [System.Collections.Generic.Queue[int]]::new()
    }
}

# Put a pipe on a random free cell. Returns $false if the screen is too crowded to find one.
function Start-Pipe($p) {
    for ($try = 0; $try -lt 14; $try++) {
        $x = $script:rng.Next(0, $script:w)
        $y = $script:rng.Next(0, $script:hh)
        if ($script:grid[$y * $script:w + $x] -eq 0) {
            $p.X = $x; $p.Y = $y; $p.Dir = $script:rng.Next(0, 4)
            $p.Color = $script:rainbowKeys[$script:rng.Next(0, $script:rainbowKeys.Count)]
            $p.G = $script:rng.Next(0, 360)
            $script:grid[$y * $script:w + $x] = 1
            $script:filled++
            $p.Alive = $true
            return $true
        }
    }
    return $false
}

function Clear-Field {
    [Console]::Write("$esc[2J")
    if ($script:grid) { [Array]::Clear($script:grid, 0, $script:grid.Length) }
    $script:filled = 0
    $script:stall = 0
    $script:hudDirty = $true
    foreach ($p in $script:heads) { $p.Q.Clear(); $p.Alive = $false }
}

function Set-PipeCount([int]$n) {
    while ($script:heads.Count -lt $n) { $script:heads.Add((New-PipeObj)) }
    while ($script:heads.Count -gt $n) {
        $p = $script:heads[$script:heads.Count - 1]
        $erase = New-Object System.Text.StringBuilder
        foreach ($e in $p.Q) {                       # tidy up a removed pipe's trail so no ghost cells stay behind
            $script:grid[$e] = 0; $script:filled--
            $ey = [int][Math]::Floor($e / $script:w); $ex = $e % $script:w
            [void]$erase.Append("$esc[$($ey + 1);$($ex + 1)H ")
        }
        if ($erase.Length -gt 0) { [Console]::Write($erase.ToString()) }
        $script:heads.RemoveAt($script:heads.Count - 1)
    }
    $script:hudDirty = $true
}

[Console]::Write("$esc[?25l$esc[2J")
try {
    while ($true) {
        # ---------- input (drain every pending key) ----------
        while ([Console]::KeyAvailable) {
            $k = [Console]::ReadKey($true)
            $kc = $k.KeyChar
            switch ($k.Key) {
                'Q'          { return }
                'Escape'     { return }
                'C'          { $modeIdx  = ($modeIdx + 1) % $colorModes.Count; $hudDirty = $true }
                'S'          { $styleIdx = ($styleIdx + 1) % $styles.Count;    $hudDirty = $true }
                'T'          {
                    $trailIdx = ($trailIdx + 1) % $trailSteps.Count
                    $trailLen = $trailSteps[$trailIdx]
                    if ($trailLen -eq 0) { foreach ($p in $heads) { $p.Q.Clear() } }
                    $hudDirty = $true
                }
                'R'          { Clear-Field }
                'H'          { $showHud = -not $showHud; $hudDirty = $true; if (-not $showHud) { [Console]::Write("$esc[$($h);1H$esc[2K") } }
                'Spacebar'   { $paused = -not $paused; $hudDirty = $true }
                'UpArrow'    { $speedMs = [Math]::Max(5, $speedMs - 5);   $hudDirty = $true }
                'DownArrow'  { $speedMs = [Math]::Min(150, $speedMs + 5); $hudDirty = $true }
                'RightArrow' { $density = [Math]::Min(10, $density + 1); $fixedCount = 0; Set-PipeCount (Get-TargetCount) }
                'LeftArrow'  { $density = [Math]::Max(1, $density - 1);  $fixedCount = 0; Set-PipeCount (Get-TargetCount) }
                default {
                    if     ($kc -eq '+' -or $kc -eq '=') { $speedMs = [Math]::Max(5, $speedMs - 5);   $hudDirty = $true }
                    elseif ($kc -eq '-' -or $kc -eq '_') { $speedMs = [Math]::Min(150, $speedMs + 5); $hudDirty = $true }
                    elseif ($kc -eq ']') { $density = [Math]::Min(10, $density + 1); $fixedCount = 0; Set-PipeCount (Get-TargetCount) }
                    elseif ($kc -eq '[') { $density = [Math]::Max(1, $density - 1);  $fixedCount = 0; Set-PipeCount (Get-TargetCount) }
                    elseif ($kc -ge '0' -and $kc -le '9') {
                        $density = if ($kc -eq '0') { 10 } else { [int][string]$kc }
                        $fixedCount = 0
                        Set-PipeCount (Get-TargetCount)
                    }
                }
            }
        }

        # ---------- resize ----------
        $w  = [Math]::Max(10, [int]$Host.UI.RawUI.WindowSize.Width)
        $h  = [Math]::Max(6,  [int]$Host.UI.RawUI.WindowSize.Height)
        $hh = $h - 1                                   # bottom row is reserved for the HUD
        if ($w -ne $lastW -or $h -ne $lastH) {
            $lastW = $w; $lastH = $h
            $grid = New-Object 'byte[]' ($w * $hh)
            $heads.Clear()
            Set-PipeCount (Get-TargetCount)
            Clear-Field
        }

        # ---------- HUD ----------
        if ($showHud -and $hudDirty) {
            $hudDirty = $false
            $trailTxt = if ($trailLen -eq 0) { "off" } else { "$trailLen" }
            $cntTxt   = if ($fixedCount -gt 0) { "$($heads.Count) pipes" } else { "$($heads.Count) pipes (density $density/10)" }
            $hud = " $cntTxt · $($speedMs)ms · trail $trailTxt · $($styleNames[$styleIdx]) · $($colorModes[$modeIdx])$(if ($paused) { ' · PAUSED' })"
            $keys = "  |  </> density · ^/v speed · C color · S style · T trail · R reset · H hud · Space pause · Q quit"
            if (($hud + $keys).Length -ge $w) { $keys = "" }
            if ($hud.Length -ge $w) { $hud = $hud.Substring(0, $w - 1) }
            [Console]::Write("$esc[$h;1H$esc[2K$hudHi$hud$hudRgb$keys$reset")
        }

        # ---------- simulate ----------
        if (-not $paused) {
            if ($trailLen -eq 0 -and ($filled / [double]($w * $hh)) -gt $fillMax) { Clear-Field }

            $activeMode = $colorModes[$modeIdx]
            $curStyle   = $styles[$styleIdx]
            $isGrad     = $grad.ContainsKey($activeMode)
            $sb         = New-Object System.Text.StringBuilder
            $anyAlive   = $false

            foreach ($p in $heads) {
                if (-not $p.Alive) { [void](Start-Pipe $p); continue }
                $anyAlive = $true
                $old = $p.Dir

                # Preference order: maybe turn, else straight; fall back to anything free
                $t1 = ($old + 1 + 2 * $rng.Next(0, 2)) % 4
                $t2 = ($t1 + 2) % 4
                $order = if ($rng.NextDouble() -lt $curveP) { @($t1, $old, $t2) } else { @($old, $t1, $t2) }

                $newDir = -1
                foreach ($d in $order) {
                    $nx = ($p.X + $dx[$d] + $w) % $w
                    $ny = ($p.Y + $dy[$d] + $hh) % $hh
                    if ($grid[$ny * $w + $nx] -eq 0) { $newDir = $d; break }
                }

                $tone = if ($isGrad) { $grad[$activeMode][[int]$p.G] }
                        elseif ($activeMode -eq "mix") { $palette[$p.Color] }
                        else { $palette[$activeMode] }

                $cell = $p.Y * $w + $p.X
                if ($newDir -ge 0) { $ch = Get-PipeChar $old $newDir $curStyle }
                else               { $ch = Get-PipeChar $old $old $curStyle }     # boxed in: finish with a straight piece, then respawn
                [void]$sb.Append("$esc[$($p.Y + 1);$($p.X + 1)H$tone$ch")

                # Trail mode: forget (erase) cells that fall off the tail
                if ($trailLen -gt 0) {
                    $p.Q.Enqueue($cell)
                    while ($p.Q.Count -gt $trailLen) {
                        $e = $p.Q.Dequeue()
                        $grid[$e] = 0; $filled--
                        $ey = [int][Math]::Floor($e / $w); $ex = $e % $w
                        [void]$sb.Append("$esc[$($ey + 1);$($ex + 1)H ")
                    }
                }

                if ($newDir -lt 0) { $p.Alive = $false; continue }

                $p.Dir = $newDir
                $p.X   = ($p.X + $dx[$newDir] + $w) % $w
                $p.Y   = ($p.Y + $dy[$newDir] + $hh) % $hh
                $p.G   = ($p.G + 3) % 360
                $grid[$p.Y * $w + $p.X] = 1                    # reserve the next cell now so pipes never overlap
                $filled++
            }

            [void]$sb.Append($reset)
            [Console]::Write($sb.ToString())

            # Everything jammed (no pipe could spawn or move) -> fresh canvas
            if ($anyAlive) { $stall = 0 } else { $stall++; if ($stall -ge 12) { Clear-Field } }
        }

        Start-Sleep -Milliseconds $speedMs
    }
} finally {
    [Console]::Write("$esc[2J$esc[H$esc[?25h")
}
