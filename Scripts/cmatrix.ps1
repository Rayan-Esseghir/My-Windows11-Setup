param(
    [ValidateSet("green", "lavender", "teal", "sapphire", "mauve", "rosewater", "red", "gold", "rainbow")]
    [string]$Color = "green",
    [ValidateSet("mixed", "katakana", "binary", "hex", "ascii")]
    [string]$Charset = "mixed",
    [ValidateRange(1, 10)]
    [int]$Density = 6,
    [ValidateRange(10, 150)]
    [int]$Speed = 45,             # ms per frame, lower = faster
    [switch]$NoHud
)

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$esc   = [char]27
$reset = "$esc[0m"

# ---------- character sets ----------
$kata = [char[]](0xFF71..0xFF9D)                         # half-width katakana: the real Matrix look, single-cell wide
$charsets = @{
    "mixed"    = [char[]]($kata + $kata + [char[]]'0123456789' + [char[]]':.=*+-<>|')
    "katakana" = $kata
    "binary"   = [char[]]'01'
    "hex"      = [char[]]'0123456789ABCDEF'
    "ascii"    = [char[]]'0123456789ABCDUQDvDUxFShoWWbHougyHjr0tFz3E38fX8e0bnTUpya-P0mXW@#$%&*+=-:<>?/'
}
$charNames = @("mixed", "katakana", "binary", "hex", "ascii")
$charIdx   = [Math]::Max(0, [Array]::IndexOf($charNames, $Charset))
$chars     = $charsets[$charNames[$charIdx]]

# ---------- colors ----------
$colorModes = @("green", "lavender", "teal", "sapphire", "mauve", "rosewater", "red", "gold", "rainbow")
$baseRgb = @{
    "green"     = @(166, 227, 161)
    "lavender"  = @(180, 190, 254)
    "teal"      = @(148, 226, 213)
    "sapphire"  = @(116, 199, 236)
    "mauve"     = @(203, 166, 247)
    "rosewater" = @(245, 224, 220)
    "red"       = @(243, 139, 168)
    "gold"      = @(249, 226, 175)
}
$colorIdx = [Math]::Max(0, [Array]::IndexOf($colorModes, $Color))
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

# Tone value = band*16 + level.  Levels 1..11 are a smooth dark->bright gradient, 12 is the glowing white head.
# Bands only matter in rainbow mode (every stream gets its own hue).
function Build-Tones([string]$mode) {
    $nb = 1
    if ($mode -eq "rainbow") { $nb = 12 }
    $tbl = New-Object 'string[]' ($nb * 16)
    for ($b = 0; $b -lt $nb; $b++) {
        if ($mode -eq "rainbow") { $rgb = Get-HsvRgb ($b * 30) 0.55 1.0 } else { $rgb = $baseRgb[$mode] }
        for ($l = 1; $l -le 11; $l++) {
            $f = 0.10 + 0.90 * (($l - 1) / 10.0)
            $tbl[$b * 16 + $l] = "$esc[38;2;$([int]($rgb[0] * $f));$([int]($rgb[1] * $f));$([int]($rgb[2] * $f))m"
        }
        $hr = [int]($rgb[0] * 0.25 + 255 * 0.75); $hg = [int]($rgb[1] * 0.25 + 255 * 0.75); $hb = [int]($rgb[2] * 0.25 + 255 * 0.75)
        $tbl[$b * 16 + 12] = "$esc[38;2;${hr};${hg};${hb}m"
    }
    return $tbl
}
$toneTbl = Build-Tones $colorModes[$colorIdx]

# ---------- streams ----------
$rng     = New-Object System.Random
$streams = New-Object System.Collections.Generic.List[object]

function New-Stream([int]$maxW, [int]$maxH, [bool]$randomY) {
    $depth  = [Math]::Pow($rng.NextDouble(), 0.8)                 # 0 = far/dim/slow, 1 = near/bright/fast (parallax)
    $maxLen = [Math]::Max(10, [int]($maxH * (0.35 + 0.4 * $depth)))
    $len    = $rng.Next(6, $maxLen)
    $startY = if ($randomY) { [double]$rng.Next(-$maxH, $maxH) } else { [double](-$rng.Next(1, [Math]::Max(4, [int]($maxH / 2)))) }
    $gl     = New-Object char[] ([Math]::Max(1, $maxH))           # one glyph per screen row, so trails stay put while the head passes
    for ($g = 0; $g -lt $gl.Length; $g++) { $gl[$g] = $script:chars[$rng.Next(0, $script:chars.Length)] }
    $cap    = 5 + [int]($depth * 6)
    $band   = 0
    if ($script:colorModes[$script:colorIdx] -eq "rainbow") { $band = $rng.Next(0, 12) }
    [PSCustomObject]@{
        X       = $rng.Next(0, [Math]::Max(1, $maxW))
        Y       = $startY
        Vel     = 0.22 + ($depth * 0.90) + ($rng.NextDouble() * 0.15)
        Len     = $len
        Glyphs  = $gl
        Cap     = $cap
        HeadLvl = $(if ($depth -gt 0.3) { 12 } else { $cap })
        Band    = $band
    }
}

# ---------- state ----------
$clk       = [System.Diagnostics.Stopwatch]::StartNew()
$density   = $Density
$speedMs   = $Speed
$paused    = $false
$hudPinned = $false
$hudUntil  = if ($NoHud) { 0 } else { 5000 }
$hudDirty  = $true
$hudWas    = $false
$lastW = -1; $lastH = -1
$charBuf = $null; $toneBuf = $null; $prevChar = $null; $prevTone = $null
$sb = New-Object System.Text.StringBuilder 65536

function Invalidate-All { for ($i = 0; $i -lt $script:prevTone.Length; $i++) { $script:prevTone[$i] = 255 } }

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
                'C'          {
                    $colorIdx = ($colorIdx + 1) % $colorModes.Count
                    $toneTbl  = Build-Tones $colorModes[$colorIdx]
                    foreach ($s in $streams) { $s.Band = if ($colorModes[$colorIdx] -eq "rainbow") { $rng.Next(0, 12) } else { 0 } }
                    if ($prevTone) { Invalidate-All }
                }
                'G'          { $charIdx = ($charIdx + 1) % $charNames.Count; $chars = $charsets[$charNames[$charIdx]]; $streams.Clear() }
                'Spacebar'   { $paused = -not $paused }
                'R'          { $streams.Clear(); if ($charBuf) { [Array]::Clear($charBuf, 0, $charBuf.Length); [Array]::Clear($toneBuf, 0, $toneBuf.Length); [Array]::Clear($prevChar, 0, $prevChar.Length); [Array]::Clear($prevTone, 0, $prevTone.Length) }; [Console]::Write("$esc[2J") }
                'H'          { $hudPinned = -not $hudPinned }
                'UpArrow'    { $density = [Math]::Min(10, $density + 1) }
                'DownArrow'  { $density = [Math]::Max(1, $density - 1) }
                'RightArrow' { $speedMs = [Math]::Max(10, $speedMs - 5) }
                'LeftArrow'  { $speedMs = [Math]::Min(150, $speedMs + 5) }
                default {
                    if     ($kc -eq '+' -or $kc -eq '=') { $density = [Math]::Min(10, $density + 1) }
                    elseif ($kc -eq '-' -or $kc -eq '_') { $density = [Math]::Max(1, $density - 1) }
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
            $streams.Clear()
            $hudDirty = $true
            [Console]::Write("$esc[2J")
        }

        # ---------- simulate ----------
        if (-not $paused) {
            $target = [Math]::Max(10, [int]($w * $density / 10))
            while ($streams.Count -lt $target) { $streams.Add((New-Stream $w $h ($streams.Count -lt ($target / 2)))) }
            while ($streams.Count -gt $target) { $streams.RemoveAt($streams.Count - 1) }

            [Array]::Clear($charBuf, 0, $charBuf.Length)
            [Array]::Clear($toneBuf, 0, $toneBuf.Length)

            for ($i = 0; $i -lt $streams.Count; $i++) {
                $s = $streams[$i]
                $s.Y += $s.Vel
                $headY = [int][Math]::Floor($s.Y)

                if (($headY - $s.Len) -ge $h) { $streams[$i] = New-Stream $w $h $false; continue }
                if ($s.X -ge $w) { continue }

                # shimmer: the head flickers every frame, and a couple of random trail glyphs mutate
                if ($headY -ge 0 -and $headY -lt $h) { $s.Glyphs[$headY] = $chars[$rng.Next(0, $chars.Length)] }
                if ($rng.NextDouble() -lt 0.35) { $s.Glyphs[$rng.Next(0, $s.Glyphs.Length)] = $chars[$rng.Next(0, $chars.Length)] }

                $segStart = [Math]::Max(0, $headY - ($h - 1))
                $segEnd   = [Math]::Min($s.Len - 1, $headY)
                $bandOff  = $s.Band * 16
                for ($seg = $segStart; $seg -le $segEnd; $seg++) {
                    $py  = $headY - $seg
                    $idx = ($py * $w) + $s.X
                    if ($seg -eq 0) { $lvl = $s.HeadLvl }
                    else { $lvl = 1 + [int][Math]::Floor((1.0 - ($seg / $s.Len)) * ($s.Cap - 1)) }
                    if (($toneBuf[$idx] -band 15) -le $lvl) {
                        $charBuf[$idx] = $s.Glyphs[$py]
                        $toneBuf[$idx] = $bandOff + $lvl
                    }
                }
            }
        }

        # ---------- HUD state ----------
        $hudVisible = $hudPinned -or ($nowMs -lt $hudUntil)
        if ($hudWas -and -not $hudVisible) {                      # HUD just went away: repaint the row it covered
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
            $hud  = " MATRIX · $($colorModes[$colorIdx]) · $($charNames[$charIdx]) · density $density/10 · $($speedMs)ms$(if ($paused) { ' · PAUSED' })"
            $keys = "  |  Up/Dn density · Lt/Rt speed · C color · G charset · Space pause · R reset · H pin · Q quit"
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
