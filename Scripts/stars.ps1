param(
    [ValidateRange(0, 3000)]
    [int]$Stars = 0,              # 0 = auto, scales with window size (change live with [ and ])
    [ValidateRange(0.25, 4.0)]
    [double]$Speed = 1.0,
    [ValidateSet("aurora", "ocean", "rose", "ember", "mono", "rainbow")]
    [string]$Palette = "aurora",
    [switch]$NoBackdrop,
    [switch]$NoHud
)

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$esc   = [char]27
$reset = "$esc[0m"
$hudHi = "$esc[38;2;166;173;200m"
$hudLo = "$esc[38;2;88;91;112m"

# ---------- fast frame diff (C#); falls back to a pure-PowerShell loop if Add-Type is unavailable ----------
$fastDiff = $false
try {
    if (-not ('TermFrameDiff' -as [type])) {
        Add-Type -ErrorAction Stop -TypeDefinition @"
using System.Text;
public static class TermFrameDiff {
    public static string Run(char[] ch, byte[] tn, char[] pch, byte[] ptn, int w, int rows, string[] tbl) {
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
                if (!run) { sb.Append((char)27).Append('[').Append(r + 1).Append(';').Append(c + 1).Append('H'); run = true; }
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

# ---------- palettes: 4 shades each (far/dim, mid, near/bright, white-hot) ----------
$palNames = @("aurora", "ocean", "rose", "ember", "mono", "rainbow")
$palDefs = @{
    "aurora" = @(@(108, 112, 134), @(180, 190, 254), @(205, 214, 244), @(245, 245, 255))
    "ocean"  = @(@(88, 91, 112),   @(116, 199, 236), @(148, 226, 213), @(235, 250, 255))
    "rose"   = @(@(108, 112, 134), @(245, 194, 231), @(245, 224, 220), @(255, 245, 250))
    "ember"  = @(@(108, 100, 110), @(250, 179, 135), @(249, 226, 175), @(255, 250, 235))
    "mono"   = @(@(69, 71, 90),    @(127, 132, 156), @(186, 194, 222), @(245, 245, 255))
}
$palIdx = [Math]::Max(0, [Array]::IndexOf($palNames, $Palette))

function Get-HsvRgb([double]$h, [double]$s, [double]$v) {
    $c  = $v * $s
    $hp = ((($h % 360) + 360) % 360) / 60.0
    $x  = $c * (1 - [Math]::Abs(($hp % 2) - 1))
    $m  = $v - $c
    if     ($hp -lt 1) { $r = $c; $g = $x; $b = 0 }
    elseif ($hp -lt 2) { $r = $x; $g = $c; $b = 0 }
    elseif ($hp -lt 3) { $r = 0;  $g = $c; $b = $x }
    elseif ($hp -lt 4) { $r = 0;  $g = $x; $b = $c }
    elseif ($hp -lt 5) { $r = $x; $g = 0;  $b = $c }
    else               { $r = $c; $g = 0;  $b = $x }
    return @([int](($r + $m) * 255), [int](($g + $m) * 255), [int](($b + $m) * 255))
}

# Color value v (>= 1) = 1 + band*4 + shade.  Bands are only used by the rainbow palette (each star gets its own hue).
function Build-Table([string]$name) {
    $nb = 1
    if ($name -eq "rainbow") { $nb = 12 }
    $tbl = New-Object 'string[]' (1 + $nb * 4)
    for ($b = 0; $b -lt $nb; $b++) {
        for ($s = 0; $s -lt 4; $s++) {
            if ($name -eq "rainbow") {
                $sat = @(0.50, 0.55, 0.45, 0.12)[$s]; $val = @(0.45, 0.75, 1.0, 1.0)[$s]
                $rgb = Get-HsvRgb ($b * 30) $sat $val
            } else { $rgb = $palDefs[$name][$s] }
            $tbl[1 + $b * 4 + $s] = "$esc[38;2;$($rgb[0]);$($rgb[1]);$($rgb[2])m"
        }
    }
    return $tbl
}
$colTbl = Build-Table $palNames[$palIdx]

# ---------- state ----------
$clk        = [System.Diagnostics.Stopwatch]::StartNew()
$rand       = [System.Random]::new()
$starList   = New-Object System.Collections.Generic.List[object]
$bgStars    = New-Object System.Collections.Generic.List[object]
$comets     = New-Object System.Collections.Generic.List[object]
$manualStars = $Stars                 # 0 = auto
$targetSpeed = $Speed
$curSpeed    = $Speed
$hyper       = $false
$trailMode   = 1                      # 0 off, 1 auto (grows with speed), 2 long
$trailNames  = @("off", "auto", "long")
$showBackdrop = -not $NoBackdrop
$paused      = $false
$camX = 0.0; $camY = 0.0; $camTX = 0.0; $camTY = 0.0
$hudPinned   = $false
$hudUntil    = if ($NoHud) { 0 } else { 5000 }
$hudDirty    = $true
$hudWas      = $false
$lastW = -1; $lastH = -1
$charBuf = $null; $colBuf = $null; $prevChar = $null; $prevCol = $null
$sb = New-Object System.Text.StringBuilder 65536

function New-Star([bool]$randomZ) {
    [PSCustomObject]@{
        X    = ($rand.NextDouble() * 2.0 - 1.0) * 40.0
        Y    = ($rand.NextDouble() * 2.0 - 1.0) * 25.0
        Z    = if ($randomZ) { $rand.NextDouble() * 40.0 + 1.0 } else { 40.0 }
        Band = $rand.Next(0, 12)
    }
}

function Get-LineGlyph([int]$dx, [int]$dy) {
    $vx = [Math]::Abs($dx); $vy = [Math]::Abs($dy) * 2          # terminal cells are ~2x taller than wide
    if ($vx -gt (2 * $vy)) { return [char]'-' }
    if ($vy -gt (2 * $vx)) { return [char]'|' }
    if (($dx * $dy) -gt 0) { return [char]'\' } else { return [char]'/' }
}

# Put a glyph in a cell unless something brighter is already there
function Set-Cell([int]$x, [int]$y, [char]$ch, [int]$band, [int]$shade) {
    if ($x -lt 0 -or $x -ge $script:w -or $y -lt 0 -or $y -ge $script:h) { return }
    $idx = $y * $script:w + $x
    $old = [int]$script:colBuf[$idx]
    if ($old -ne 0 -and (($old - 1) % 4) -gt $shade) { return }
    if ($script:tableBands -eq 1) { $band = 0 }
    $script:charBuf[$idx] = $ch
    $script:colBuf[$idx]  = 1 + $band * 4 + $shade
}
$tableBands = 1
if ($palNames[$palIdx] -eq "rainbow") { $tableBands = 12 }

[Console]::Write("$esc[?25l$esc[2J")
try {
    while ($true) {
        $nowMs = $clk.ElapsedMilliseconds

        # ---------- input ----------
        while ([Console]::KeyAvailable) {
            $k = [Console]::ReadKey($true); $kc = $k.KeyChar; $touched = $true
            switch ($k.Key) {
                'Q'          { return }
                'Escape'     { return }
                'UpArrow'    { $Speed = [Math]::Min(4.0, $Speed + 0.25); $targetSpeed = $Speed }
                'DownArrow'  { $Speed = [Math]::Max(0.25, $Speed - 0.25); $targetSpeed = $Speed }
                'RightArrow' { $camTX = [Math]::Min($lastW * 0.40, $camTX + 4) }
                'LeftArrow'  { $camTX = [Math]::Max(-$lastW * 0.40, $camTX - 4) }
                'PageUp'     { $camTY = [Math]::Max(-$lastH * 0.40, $camTY - 2) }
                'PageDown'   { $camTY = [Math]::Min($lastH * 0.40, $camTY + 2) }
                'Home'       { $camTX = 0.0; $camTY = 0.0 }
                'Spacebar'   { $hyper = -not $hyper }
                'W'          { $trailMode = ($trailMode + 1) % 3 }
                'B'          { $showBackdrop = -not $showBackdrop }
                'P'          { $paused = -not $paused }
                'H'          { $hudPinned = -not $hudPinned }
                'C'          {
                    $palIdx = ($palIdx + 1) % $palNames.Count
                    $colTbl = Build-Table $palNames[$palIdx]
                    $tableBands = if ($palNames[$palIdx] -eq "rainbow") { 12 } else { 1 }
                    if ($prevCol) { for ($i = 0; $i -lt $prevCol.Length; $i++) { $prevCol[$i] = 255 } }
                }
                default {
                    if     ($kc -eq ']' -or $kc -eq '+' -or $kc -eq '=') { $base = if ($manualStars -gt 0) { $manualStars } else { $starList.Count }; $manualStars = [Math]::Min(3000, [int]($base * 1.25) + 5) }
                    elseif ($kc -eq '[' -or $kc -eq '-' -or $kc -eq '_') { $base = if ($manualStars -gt 0) { $manualStars } else { $starList.Count }; $manualStars = [Math]::Max(20, [int]($base * 0.8)) }
                    elseif ($kc -eq '0') { $camTX = 0.0; $camTY = 0.0 }
                    else   { $touched = $false }
                }
            }
            if ($touched) { $hudDirty = $true; if (-not $NoHud) { $hudUntil = $nowMs + 4000 } }
        }

        # ---------- resize ----------
        $w = [Math]::Max(20, [int]$Host.UI.RawUI.WindowSize.Width)
        $h = [Math]::Max(10, [int]$Host.UI.RawUI.WindowSize.Height)
        if ($w -ne $lastW -or $h -ne $lastH) {
            $lastW = $w; $lastH = $h
            $charBuf  = New-Object char[] ($w * $h)
            $colBuf   = New-Object byte[] ($w * $h)
            $prevChar = New-Object char[] ($w * $h)
            $prevCol  = New-Object byte[] ($w * $h)
            $bgStars.Clear(); $comets.Clear()
            $nbg = [int]($w * $h / 55)
            for ($i = 0; $i -lt $nbg; $i++) {
                $bgStars.Add([PSCustomObject]@{ X = $rand.Next(0, $w); Y = $rand.Next(0, $h); Phase = $rand.NextDouble() * 6.28; Rate = 0.04 + $rand.NextDouble() * 0.10; Big = ($rand.NextDouble() -lt 0.08); Band = $rand.Next(0, 12) })
            }
            $hudDirty = $true
            [Console]::Write("$esc[2J")
        }

        # ---------- star count (auto or manual) ----------
        $wantStars = if ($manualStars -gt 0) { $manualStars } else { [Math]::Max(80, [Math]::Min(1200, [int]($w * $h / 22))) }
        while ($starList.Count -lt $wantStars) { $starList.Add((New-Star $true)) }
        while ($starList.Count -gt $wantStars) { $starList.RemoveAt($starList.Count - 1) }

        if (-not $paused) {
            [Array]::Clear($charBuf, 0, $charBuf.Length)
            [Array]::Clear($colBuf, 0, $colBuf.Length)

            # smooth speed (hyperdrive ramps up/down) and camera steering
            $targetSpeed = if ($hyper) { 4.5 } else { $Speed }
            $curSpeed += ($targetSpeed - $curSpeed) * 0.09
            $camX += ($camTX - $camX) * 0.12
            $camY += ($camTY - $camY) * 0.12
            $cx = $w / 2.0 + $camX
            $cy = $h / 2.0 + $camY
            $tt = $nowMs / 1000.0

            # backdrop: distant twinkling stars that never move
            if ($showBackdrop) {
                foreach ($bs in $bgStars) {
                    $tw = [Math]::Sin($tt * $bs.Rate * 6.0 + $bs.Phase)
                    if ($tw -lt -0.25) { continue }
                    $shade = if ($tw -gt 0.6) { 1 } else { 0 }
                    $glyph = if ($bs.Big -and $tw -gt 0.35) { [char]'+' } elseif ($tw -gt 0.1) { [char]'.' } else { [char]0x00B7 }
                    Set-Cell $bs.X $bs.Y $glyph $bs.Band $shade
                }
            }

            # shooting stars
            if (-not $hyper -and $rand.NextDouble() -lt 0.006 -and $comets.Count -lt 3) {
                $dir = if ($rand.Next(0, 2) -eq 0) { 1 } else { -1 }
                $comets.Add([PSCustomObject]@{ X = [double]$rand.Next(0, $w); Y = [double]$rand.Next(0, [Math]::Max(1, [int]($h / 3))); VX = $dir * (1.3 + $rand.NextDouble() * 1.2); VY = 0.35 + $rand.NextDouble() * 0.45; Band = $rand.Next(0, 12) })
            }
            for ($i = $comets.Count - 1; $i -ge 0; $i--) {
                $cm = $comets[$i]
                $cm.X += $cm.VX; $cm.Y += $cm.VY
                if ($cm.X -lt -12 -or $cm.X -gt ($w + 12) -or $cm.Y -gt ($h + 2)) { $comets.RemoveAt($i); continue }
                $g = Get-LineGlyph ([int][Math]::Sign($cm.VX)) ([int][Math]::Sign($cm.VY))
                for ($t = 6; $t -ge 1; $t--) {
                    $sh = if ($t -le 2) { 2 } elseif ($t -le 4) { 1 } else { 0 }
                    Set-Cell ([int][Math]::Round($cm.X - $cm.VX * $t * 0.8)) ([int][Math]::Round($cm.Y - $cm.VY * $t * 0.8)) $g $cm.Band $sh
                }
                Set-Cell ([int][Math]::Round($cm.X)) ([int][Math]::Round($cm.Y)) ([char]'*') $cm.Band 3
            }

            # trail length factor: grows with speed in auto mode, always long in hyperdrive
            $dz = 0.65 * $curSpeed
            $tf = switch ($trailMode) {
                0 { 0.0 }
                1 { [Math]::Max(0.0, [Math]::Min(4.0, ($curSpeed - 1.0) * 1.6)) }
                default { 2.5 }
            }
            if ($hyper -and $trailMode -ne 0) { $tf = [Math]::Max($tf, 4.0) }

            foreach ($st in $starList) {
                $z0 = $st.Z
                $st.Z -= $dz
                if ($st.Z -le 0.5) { $n = New-Star $false; $st.X = $n.X; $st.Y = $n.Y; $st.Z = 40.0; $st.Band = $n.Band; continue }

                $sx = [int][Math]::Round(($st.X / $st.Z) * ($w * 0.45) + $cx)
                $sy = [int][Math]::Round(($st.Y / $st.Z) * ($h * 0.45) + $cy)

                if ($sx -lt 0 -or $sx -ge $w -or $sy -lt 0 -or $sy -ge $h) {   # flew off-screen: it never comes back, so recycle it now
                    $n = New-Star $false; $st.X = $n.X; $st.Y = $n.Y; $st.Z = 40.0; $st.Band = $n.Band
                    continue
                }

                # warp streak: a line from where the star was to where it is now
                if ($tf -gt 0.3 -and $st.Z -lt 30) {
                    $zp = [Math]::Min(40.0, $z0 + $dz * $tf * 2.0)
                    $px = [int][Math]::Round(($st.X / $zp) * ($w * 0.45) + $cx)
                    $py = [int][Math]::Round(($st.Y / $zp) * ($h * 0.45) + $cy)
                    $ddx = $px - $sx; $ddy = $py - $sy
                    $steps = [Math]::Min(22, [Math]::Max([Math]::Abs($ddx), [Math]::Abs($ddy)))
                    if ($steps -ge 2) {
                        $lg = Get-LineGlyph $ddx $ddy
                        for ($s = 1; $s -le $steps; $s++) {
                            $f = $s / [double]$steps
                            $sh = if ($f -lt 0.4) { 1 } else { 0 }
                            Set-Cell ([int][Math]::Round($sx + $ddx * $f)) ([int][Math]::Round($sy + $ddy * $f)) $lg $st.Band $sh
                        }
                    }
                }

                if     ($st.Z -gt 26) { Set-Cell $sx $sy ([char]'.') $st.Band 0 }
                elseif ($st.Z -gt 14) { Set-Cell $sx $sy ([char]'+') $st.Band 1 }
                elseif ($st.Z -gt 6)  { Set-Cell $sx $sy ([char]'*') $st.Band 2 }
                else                  { Set-Cell $sx $sy ([char]'*') $st.Band 3 }
            }
        }

        # ---------- HUD state ----------
        $hudVisible = $hudPinned -or ($nowMs -lt $hudUntil)
        if ($hudWas -and -not $hudVisible) {
            for ($c = 0; $c -lt $w; $c++) { $prevCol[($h - 1) * $w + $c] = 255 }
        }
        $hudWas = $hudVisible
        $rows = if ($hudVisible) { $h - 1 } else { $h }

        # ---------- render (only cells that changed) ----------
        [void]$sb.Clear()
        if ($fastDiff) {
            [void]$sb.Append([TermFrameDiff]::Run($charBuf, $colBuf, $prevChar, $prevCol, $w, $rows, [string[]]$colTbl))
        } else {
            $curCol = -1
            for ($r = 0; $r -lt $rows; $r++) {
                $off = $r * $w
                $run = $false
                for ($c = 0; $c -lt $w; $c++) {
                    $i = $off + $c
                    $v = [int]$colBuf[$i]; $ch = $charBuf[$i]
                    if ($v -eq $prevCol[$i] -and $ch -ceq $prevChar[$i]) { $run = $false; continue }
                    $prevCol[$i] = $v; $prevChar[$i] = $ch
                    if (-not $run) { [void]$sb.Append("$esc[$($r + 1);$($c + 1)H"); $run = $true }
                    if ($v -eq 0) { [void]$sb.Append(' ') }
                    else {
                        if ($v -ne $curCol) { [void]$sb.Append($colTbl[$v]); $curCol = $v }
                        [void]$sb.Append($ch)
                    }
                }
            }
        }
        if ($hudVisible -and $hudDirty) {
            $hudDirty = $false
            $manTxt = if ($manualStars -gt 0) { "$($starList.Count) stars" } else { "$($starList.Count) stars (auto)" }
            $hud  = " STARS · warp $($curSpeed.ToString('0.00'))x$(if ($hyper) { ' HYPERDRIVE' }) · $manTxt · $($palNames[$palIdx]) · trails $($trailNames[$trailMode])$(if ($paused) { ' · PAUSED' })"
            $keys = "  |  Up/Dn speed · Lt/Rt/PgUp/PgDn steer · [ ] stars · Space hyper · W trails · C B P H Q"
            if (($hud + $keys).Length -ge $w) { $keys = "" }
            if ($hud.Length -ge $w) { $hud = $hud.Substring(0, $w - 1) }
            [void]$sb.Append("$esc[$h;1H$esc[2K$hudHi$hud$hudLo$keys")
        }
        [void]$sb.Append($reset)
        [Console]::Write($sb.ToString())
        Start-Sleep -Milliseconds 30
    }
} finally {
    [Console]::Write("$esc[2J$esc[H$esc[?25h")
}
