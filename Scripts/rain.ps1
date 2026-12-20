param(
    [ValidateSet("lavender", "teal", "sapphire", "mauve", "rosewater", "text", "peach", "green")]
    [string]$Color = "lavender",
    [ValidateRange(1, 10)]
    [int]$Density = 5,
    [ValidateRange(10, 150)]
    [int]$Speed = 50,             # ms per frame, lower = faster
    [ValidateRange(-3, 3)]
    [double]$Wind = 0,            # -3 (hard left) .. 3 (hard right)
    [switch]$Gusts,               # wind varies on its own
    [switch]$NoSnow,
    [switch]$NoFlash,
    [switch]$NoHud
)

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$esc       = [char]27
$cHeadV    = [char]0x2502
$cBrightV  = [char]0x2503
$cMidV     = [char]0x2506
$cTail     = [char]'.'
$snowChars = @([char]'*', [char]0x2022, [char]0x00B7, [char]0x00B7)

$softOrder = @("lavender", "teal", "sapphire", "mauve", "rosewater", "text", "peach", "green")
$headRgb = @{
    "lavender"  = "$esc[38;2;180;190;254m"
    "teal"      = "$esc[38;2;148;226;213m"
    "sapphire"  = "$esc[38;2;116;199;236m"
    "mauve"     = "$esc[38;2;203;166;247m"
    "rosewater" = "$esc[38;2;245;224;220m"
    "text"      = "$esc[38;2;205;214;244m"
    "peach"     = "$esc[38;2;250;179;135m"
    "green"     = "$esc[38;2;166;227;161m"
}
$reset = "$esc[0m"
# Tone table: 1 tail, 2 mid, 3 accent (set per color), 4 splash, 5 bright, 6 snow hi, 7 snow lo, 8 bolt core, 9 bolt glow
$toneTbl = @(
    $reset,
    "$esc[38;2;88;91;112m",
    "$esc[38;2;147;153;178m",
    $headRgb[$Color],
    "$esc[38;2;127;132;156m",
    "$esc[38;2;205;214;244m",
    "$esc[38;2;245;224;220m",
    "$esc[38;2;166;173;200m",
    "$esc[38;2;255;250;225m",
    "$esc[38;2;180;190;254m"
)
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

# ---------- state ----------
$clk         = [System.Diagnostics.Stopwatch]::StartNew()
$colorIdx    = [Math]::Max(0, [Array]::IndexOf($softOrder, $Color))
$showSnow    = -not $NoSnow
$allowFlash  = -not $NoFlash
$density     = $Density
$speedMs     = $Speed
$wind        = [double]$Wind
$windTarget  = [double]$Wind
$gusts       = [bool]$Gusts
$paused      = $false
$flashFrames = 0
$boltCells   = New-Object System.Collections.Generic.List[object]
$rng         = New-Object System.Random
$drops       = New-Object System.Collections.Generic.List[object]
$flakes      = New-Object System.Collections.Generic.List[object]
$ripples     = New-Object System.Collections.Generic.List[object]
$bits        = New-Object System.Collections.Generic.List[object]    # little droplets that bounce off the ground
$hudPinned   = $false
$hudUntil    = if ($NoHud) { 0 } else { 5000 }
$hudDirty    = $true
$hudWas      = $false

function New-Drop([int]$maxW, [int]$maxH, [bool]$randomY) {
    $depth  = $rng.NextDouble()                                 # far drops: slow, short, dim.  near drops: fast, long, bright.
    $startY = if ($randomY) { [double]$rng.Next(-$maxH, $maxH) } else { [double](-$rng.Next(1, [Math]::Max(4, [int]($maxH / 2)))) }
    [PSCustomObject]@{
        X       = [double]$rng.Next(0, [Math]::Max(1, $maxW))
        Y       = $startY
        Vel     = 0.40 + ($depth * 0.95)
        Len     = 2 + [int]($depth * 5)
        Near    = ($depth -gt 0.4)
        Glint   = 0
        Splash  = $false
    }
}

function New-Flake([int]$maxW, [int]$maxH, [bool]$randomY) {
    $startY = if ($randomY) { [double]$rng.Next(0, [Math]::Max(1, $maxH)) } else { -1.0 }
    $gIdx   = $rng.Next(0, $snowChars.Count)
    [PSCustomObject]@{
        X      = [double]$rng.Next(0, [Math]::Max(1, $maxW))
        Y      = $startY
        Vel    = 0.16 + ($rng.NextDouble() * 0.20)
        Phase  = $rng.NextDouble() * 6.28
        Drift  = 0.06 + ($rng.NextDouble() * 0.08)
        Glyph  = $snowChars[$gIdx]
        Bright = ($gIdx -le 1)
    }
}

function New-Bolt([int]$maxW, [int]$maxH) {
    $cells = New-Object System.Collections.Generic.List[object]
    if ($maxW -lt 8 -or $maxH -lt 6) { return $cells }
    $bx   = $rng.Next(3, $maxW - 3)
    $endY = $rng.Next([Math]::Max(4, [int]($maxH * 0.50)), [Math]::Max(5, [int]($maxH * 0.92)))
    for ($by = 0; $by -le $endY; $by++) {
        $step  = $rng.Next(-1, 2)
        $bx    = [Math]::Max(1, [Math]::Min($maxW - 2, $bx + $step))
        $glyph = if ($step -lt 0) { [char]'/' } elseif ($step -gt 0) { [char]'\' } else { [char]'|' }
        $cells.Add([PSCustomObject]@{ X = $bx; Y = $by; Glyph = $glyph; Main = $true })
        if ($by -gt 2 -and $by -lt ($endY - 3) -and ($rng.NextDouble() -lt 0.15)) {
            $forkX   = $bx
            $forkDir = if ($rng.Next(0, 2) -eq 0) { -1 } else { 1 }
            $forkLen = $rng.Next(3, [Math]::Max(4, [int]($maxH * 0.28)))
            for ($fy = $by + 1; $fy -le [Math]::Min($maxH - 2, $by + $forkLen); $fy++) {
                $fStep  = if ($rng.NextDouble() -lt 0.65) { $forkDir } else { 0 }
                $forkX  = [Math]::Max(1, [Math]::Min($maxW - 2, $forkX + $fStep))
                $fGlyph = if ($fStep -lt 0) { [char]'/' } elseif ($fStep -gt 0) { [char]'\' } else { [char]'|' }
                $cells.Add([PSCustomObject]@{ X = $forkX; Y = $fy; Glyph = $fGlyph; Main = $false })
            }
        }
    }
    return $cells
}

function Invalidate-All { for ($i = 0; $i -lt $script:prevTone.Length; $i++) { $script:prevTone[$i] = 255 } }

$lastW = -1; $lastH = -1
$charBuf = $null; $toneBuf = $null; $prevChar = $null; $prevTone = $null
$sb = New-Object System.Text.StringBuilder 65536

[Console]::Write("$esc[?25l$esc[2J")
try {
    while ($true) {
        $nowMs = $clk.ElapsedMilliseconds
        $forceStrike = $false

        # ---------- input ----------
        while ([Console]::KeyAvailable) {
            $k = [Console]::ReadKey($true); $kc = $k.KeyChar; $touched = $true
            switch ($k.Key) {
                'Q'          { return }
                'Escape'     { return }
                'C'          { $colorIdx = ($colorIdx + 1) % $softOrder.Count; $toneTbl[3] = $headRgb[$softOrder[$colorIdx]]; if ($prevTone) { Invalidate-All } }
                'S'          { $showSnow = -not $showSnow }
                'L'          { $allowFlash = -not $allowFlash; $flashFrames = 0 }
                'F'          { $forceStrike = $true }
                'P'          { $paused = -not $paused }
                'H'          { $hudPinned = -not $hudPinned }
                'W'          { $gusts = -not $gusts; if (-not $gusts) { $windTarget = 0 } }
                'UpArrow'    { $density = [Math]::Min(10, $density + 1) }
                'DownArrow'  { $density = [Math]::Max(1, $density - 1) }
                'RightArrow' { $gusts = $false; $windTarget = [Math]::Min(3.0, $windTarget + 0.5) }
                'LeftArrow'  { $gusts = $false; $windTarget = [Math]::Max(-3.0, $windTarget - 0.5) }
                'Spacebar'   { $forceStrike = $true }
                default {
                    if     ($kc -eq '+' -or $kc -eq '=') { $density = [Math]::Min(10, $density + 1) }
                    elseif ($kc -eq '-' -or $kc -eq '_') { $density = [Math]::Max(1, $density - 1) }
                    elseif ($kc -eq ']') { $speedMs = [Math]::Max(10, $speedMs - 5) }
                    elseif ($kc -eq '[') { $speedMs = [Math]::Min(150, $speedMs + 5) }
                    else   { $touched = $false }
                }
            }
            if ($touched) { $hudDirty = $true; if (-not $NoHud) { $hudUntil = $nowMs + 4000 } }
        }

        # ---------- resize ----------
        $w = [Math]::Max(10, [int]$Host.UI.RawUI.WindowSize.Width)
        $h = [Math]::Max(5,  [int]$Host.UI.RawUI.WindowSize.Height)
        if ($w -ne $lastW -or $h -ne $lastH) {
            $lastW = $w; $lastH = $h
            $charBuf  = New-Object char[] ($w * $h)
            $toneBuf  = New-Object byte[] ($w * $h)
            $prevChar = New-Object char[] ($w * $h)
            $prevTone = New-Object byte[] ($w * $h)
            $drops.Clear(); $flakes.Clear(); $ripples.Clear(); $bits.Clear()
            $flashFrames = 0
            $hudDirty = $true
            [Console]::Write("$esc[2J")
        }

        if (-not $paused) {
            # ---------- wind (smoothed, optionally gusting) ----------
            if ($gusts) {
                $tt = $nowMs / 1000.0
                $windTarget = 2.2 * [Math]::Sin($tt * 0.11) * (0.65 + 0.35 * [Math]::Sin($tt * 0.37))
            }
            $wind += ($windTarget - $wind) * 0.06

            $targetDrops = [Math]::Max(8, [int]($w * $density / 12))
            while ($drops.Count -lt $targetDrops) { $drops.Add((New-Drop $w $h ($drops.Count -lt ($targetDrops / 2)))) }
            while ($drops.Count -gt $targetDrops) { $drops.RemoveAt($drops.Count - 1) }

            $targetFlakes = if ($showSnow) { [Math]::Max(4, [int]($w * $density / 30)) } else { 0 }
            while ($flakes.Count -lt $targetFlakes) { $flakes.Add((New-Flake $w $h $true)) }
            while ($flakes.Count -gt $targetFlakes) { $flakes.RemoveAt($flakes.Count - 1) }

            if ($forceStrike -or ($flashFrames -le 0 -and $allowFlash -and ($rng.NextDouble() -lt 0.012))) {
                $flashFrames = 6
                $boltCells   = New-Bolt $w $h
            }
            $isFlashPeak = ($flashFrames -eq 6 -or $flashFrames -eq 5 -or $flashFrames -eq 3)

            [Array]::Clear($charBuf, 0, $charBuf.Length)
            [Array]::Clear($toneBuf, 0, $toneBuf.Length)

            # Ripples: a small ring that spreads along the ground
            for ($i = $ripples.Count - 1; $i -ge 0; $i--) {
                $rp = $ripples[$i]
                $rp.Age++
                if ($rp.Age -gt 3) { $ripples.RemoveAt($i); continue }
                $rowBase = ($h - 1) * $w
                switch ($rp.Age) {
                    0 { $cells = @(,@(0, [char]'.')) }
                    1 { $cells = @(,@(0, [char]'o')) }
                    2 { $cells = @(@(-1, [char]'-'), @(1, [char]'-')) }
                    default { $cells = @(@(-2, [char]'.'), @(2, [char]'.')) }
                }
                foreach ($cell in $cells) {
                    $rx = $rp.X + $cell[0]
                    if ($rx -ge 0 -and $rx -lt $w) { $charBuf[$rowBase + $rx] = $cell[1]; $toneBuf[$rowBase + $rx] = if ($rp.Age -ge 3) { 1 } else { 4 } }
                }
            }

            # Bouncing droplets
            for ($i = $bits.Count - 1; $i -ge 0; $i--) {
                $bt = $bits[$i]
                $bt.X += $bt.VX; $bt.Y += $bt.VY; $bt.VY += 0.14
                if ($bt.Y -ge ($h - 0.5) -and $bt.VY -gt 0) { $bits.RemoveAt($i); continue }
                $bx = [int][Math]::Round($bt.X); $by = [int][Math]::Floor($bt.Y)
                if ($bx -ge 0 -and $bx -lt $w -and $by -ge 0 -and $by -lt $h) {
                    $charBuf[$by * $w + $bx] = [char]"'"
                    $toneBuf[$by * $w + $bx] = 4
                }
            }

            # Snowflakes
            for ($i = 0; $i -lt $flakes.Count; $i++) {
                $f = $flakes[$i]
                $f.Y += $f.Vel
                $f.X += ($wind * 0.25)
                $f.Phase += $f.Drift
                if ($f.Y -ge $h) { $flakes[$i] = New-Flake $w $h $false; continue }
                $py = [int][Math]::Floor($f.Y)
                $rawX = [int][Math]::Round($f.X + ([Math]::Sin($f.Phase) * 1.5))
                $px = (($rawX % $w) + $w) % $w
                if ($py -ge 0 -and $py -lt $h) {
                    $idx = ($py * $w) + $px
                    $charBuf[$idx] = $f.Glyph
                    $toneBuf[$idx] = if ($f.Bright -or $isFlashPeak) { 6 } else { 7 }
                }
            }

            # Raindrops (glyph slants with the wind)
            if     ($wind -gt 0.6)  { $cHead = [char]'\'; $cBright = [char]'\'; $cMid = [char]'\' }
            elseif ($wind -lt -0.6) { $cHead = [char]'/'; $cBright = [char]'/'; $cMid = [char]'/' }
            else                    { $cHead = $cHeadV;   $cBright = $cBrightV; $cMid = $cMidV }

            for ($i = 0; $i -lt $drops.Count; $i++) {
                $d = $drops[$i]
                $d.Y += $d.Vel
                $d.X += ($wind * $d.Vel * 0.45)
                if ($d.Glint -gt 0) { $d.Glint-- }
                elseif ($rng.NextDouble() -lt 0.007) { $d.Glint = $rng.Next(2, 5) }

                $headY = [int][Math]::Floor($d.Y)

                # Splash the moment the head touches the ground (not when the tail finally leaves)
                if (-not $d.Splash -and $headY -ge ($h - 1)) {
                    $d.Splash = $true
                    if ($d.Near -or $rng.NextDouble() -lt 0.4) {
                        $sx = (([int][Math]::Floor($d.X) % $w) + $w) % $w
                        $ripples.Add([PSCustomObject]@{ X = $sx; Age = -1 })
                        if ($bits.Count -lt 250) {
                            $n = $rng.Next(0, 3)
                            for ($b = 0; $b -lt $n; $b++) {
                                $bits.Add([PSCustomObject]@{ X = [double]$sx; Y = [double]($h - 1); VX = (($rng.NextDouble() - 0.5) * 0.9) + ($wind * 0.15); VY = -(0.35 + $rng.NextDouble() * 0.55) })
                            }
                        }
                    }
                }
                if (($headY - $d.Len) -ge $h) { $drops[$i] = New-Drop $w $h $false; continue }

                $isShining = ($d.Glint -gt 0) -or $isFlashPeak
                for ($seg = 0; $seg -lt $d.Len; $seg++) {
                    $py = $headY - $seg
                    if ($py -lt 0 -or $py -ge $h) { continue }
                    $px = (([int][Math]::Floor($d.X - ($wind * $seg * 0.45)) % $w) + $w) % $w
                    $idx = ($py * $w) + $px

                    if ($seg -eq 0) {
                        $charBuf[$idx] = if ($isShining) { $cBright } else { $cHead }
                        $toneBuf[$idx] = if ($isShining) { 5 } elseif ($d.Near) { 3 } else { 2 }
                    } elseif ($seg -lt ($d.Len - 1)) {
                        if ($toneBuf[$idx] -lt 2 -or $toneBuf[$idx] -ge 6) {
                            $charBuf[$idx] = $cMid
                            $toneBuf[$idx] = if ($isFlashPeak) { 5 } elseif ($d.Near) { 2 } else { 1 }
                        }
                    } else {
                        if ($toneBuf[$idx] -lt 1 -or $toneBuf[$idx] -ge 6) {
                            $charBuf[$idx] = $cTail
                            $toneBuf[$idx] = if ($isFlashPeak) { 3 } else { 1 }
                        }
                    }
                }
            }

            # Lightning bolt overlay
            if ($flashFrames -gt 0) {
                foreach ($bc in $boltCells) {
                    if ($bc.X -ge 0 -and $bc.X -lt $w -and $bc.Y -ge 0 -and $bc.Y -lt $h) {
                        if (-not $bc.Main -and -not $isFlashPeak) { continue }
                        $idx = ($bc.Y * $w) + $bc.X
                        $charBuf[$idx] = $bc.Glyph
                        $toneBuf[$idx] = if ($isFlashPeak -and $bc.Main) { 8 } else { 9 }
                    }
                }
                $flashFrames--
            }
        }

        # ---------- HUD state ----------
        $hudVisible = $hudPinned -or ($nowMs -lt $hudUntil)
        if ($hudWas -and -not $hudVisible) {
            for ($c = 0; $c -lt $w; $c++) { $prevTone[($h - 1) * $w + $c] = 255 }
        }
        $hudWas = $hudVisible
        $rows = if ($hudVisible) { $h - 1 } else { $h }

        # ---------- render (only cells that changed) ----------
        [void]$sb.Clear()
        if ($fastDiff) {
            [void]$sb.Append([TermFrameDiff]::Run($charBuf, $toneBuf, $prevChar, $prevTone, $w, $rows, [string[]]$toneTbl))
        } else {
            $curTone = -1
            for ($r = 0; $r -lt $rows; $r++) {
                $off = $r * $w
                $run = $false
                for ($c = 0; $c -lt $w; $c++) {
                    $i = $off + $c
                    $t = [int]$toneBuf[$i]; $ch = $charBuf[$i]
                    if ($t -eq $prevTone[$i] -and $ch -ceq $prevChar[$i]) { $run = $false; continue }
                    $prevTone[$i] = $t; $prevChar[$i] = $ch
                    if (-not $run) { [void]$sb.Append("$esc[$($r + 1);$($c + 1)H"); $run = $true }
                    if ($t -eq 0) { [void]$sb.Append(' ') }
                    else {
                        if ($t -ne $curTone) { [void]$sb.Append($toneTbl[$t]); $curTone = $t }
                        [void]$sb.Append($ch)
                    }
                }
            }
        }
        if ($hudVisible -and $hudDirty) {
            $hudDirty = $false
            $windTxt = if ($gusts) { "gusts" } else { $windTarget.ToString("0.0") }
            $hud  = " RAIN · $($softOrder[$colorIdx]) · density $density/10 · wind $windTxt · $($speedMs)ms · snow $(if ($showSnow) { 'on' } else { 'off' }) · bolts $(if ($allowFlash) { 'on' } else { 'off' })$(if ($paused) { ' · PAUSED' })"
            $keys = "  |  Up/Dn density · Lt/Rt wind · [ ] speed · W gusts · F strike · C S L P H Q"
            if (($hud + $keys).Length -ge $w) { $keys = "" }
            if ($hud.Length -ge $w) { $hud = $hud.Substring(0, $w - 1) }
            [void]$sb.Append("$esc[$h;1H$esc[2K$hudHi$hud$hudLo$keys")
        }
        [void]$sb.Append($reset)
        [Console]::Write($sb.ToString())
        Start-Sleep -Milliseconds $speedMs
    }
} finally {
    [Console]::Write("$esc[2J$esc[H$esc[?25h")
}
