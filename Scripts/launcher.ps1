<#
.SYNOPSIS
    Fast terminal scripts launcher with cache, live folder watch, search and argument support.
.DESCRIPTION
    Lists every .ps1 in the folder, shows a short description and detected parameters.
    Script headers are parsed once and cached (name + size + timestamp), so later starts
    do not open any script file. Works on Windows PowerShell 5.1 and PowerShell 7+.
.PARAMETER ScriptsDir
    Folder to scan. Defaults to the folder of this script.
.PARAMETER Run
    Skip the menu and run the best matching script directly, e.g.  launcher -Run snake
#>
param(
    [string]$ScriptsDir = $PSScriptRoot,
    [string]$Run = ''
)

$clock = [System.Diagnostics.Stopwatch]::StartNew()

if ([string]::IsNullOrWhiteSpace($ScriptsDir)) { $ScriptsDir = (Get-Location).Path }
$ScriptsDir = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($ScriptsDir)

$selfName = if ($PSCommandPath) { [System.IO.Path]::GetFileName($PSCommandPath) } else { 'launcher.ps1' }
$OIC      = [System.StringComparison]::OrdinalIgnoreCase

# ---------- colors ----------
$esc      = [string][char]27
$CSI      = "$esc["
$EL       = "$esc[2K"
$reset    = "$esc[0m"
$mauve    = "$esc[38;2;203;166;247m"
$teal     = "$esc[38;2;148;226;213m"
$sapphire = "$esc[38;2;116;199;236m"
$peach    = "$esc[38;2;250;179;135m"
$yellow   = "$esc[38;2;249;226;175m"
$green    = "$esc[38;2;166;227;161m"
$text     = "$esc[38;2;205;214;244m"
$subtext  = "$esc[38;2;166;173;200m"
$dim      = "$esc[38;2;88;91;112m"
$selBg    = "$esc[48;2;49;50;68m"

# ---------- known short descriptions (case-insensitive) ----------
$builtIn = @{
    'bomberman.ps1'   = 'Bomberman (1P/2P/AI, 5 maps)'
    'bomberman_2.ps1' = 'Bomberman (1P/2P/AI, 5 maps)'
    'breakout.ps1'    = '7-mode Breakout arcade game'
    'clock.ps1'       = 'Digital clock, Pomodoro & timers'
    'matrix.ps1'      = 'Digital rain screensaver'
    'cmatrix.ps1'     = 'Digital rain screensaver'
    'donut.ps1'       = '3D spinning ASCII torus'
    'fire.ps1'        = 'ASCII fire, ice & plasma effect'
    'garden.ps1'      = '35 animated procedural ASCII trees'
    'tree.ps1'        = '35 animated procedural ASCII trees'
    'trees.ps1'       = '35 animated procedural ASCII trees'
    'bonsai.ps1'      = '35 animated procedural ASCII trees'
    'lavat.ps1'       = 'Metaball lava lamp visualizer'
    'lava.ps1'        = 'Metaball lava lamp visualizer'
    'lavalamp.ps1'    = 'Metaball lava lamp visualizer'
    'life.ps1'        = "Conway's Game of Life"
    'aquarium.ps1'    = 'Animated ASCII aquarium'
    'sysmon.ps1'      = 'Live CPU, RAM & network monitor'
    'weather.ps1'     = 'Weather & 3-day ASCII forecast'
    'typing.ps1'      = 'Typing speed & accuracy test'
    'typingduel.ps1'  = 'Terminal typing duel game'
    'snake.ps1'       = 'Classic Snake with high scores'
    'pipes.ps1'       = '3D pipes screensaver'
    'battleship.ps1'  = 'Naval Battleship strategy game'
    'highway.ps1'     = 'Highway traffic dodging game'
    'picopark.ps1'    = 'Co-op puzzle platformer'
    'tank_arena.ps1'  = 'Tank battle arena game'
}

# ---------- cache (tab separated: name, length, ticks, params, description) ----------
$cacheBase   = if ($env:LOCALAPPDATA) { $env:LOCALAPPDATA } else { [System.IO.Path]::GetTempPath() }
$cacheFile   = [System.IO.Path]::Combine($cacheBase, 'TerminalLauncher', 'cache.tsv')
$cacheHeader = "v3`t$ScriptsDir"

function Import-Cache {
    $map = @{}
    try {
        if ([System.IO.File]::Exists($cacheFile)) {
            $lines = [System.IO.File]::ReadAllLines($cacheFile)
            if ($lines.Length -gt 0 -and $lines[0] -eq $cacheHeader) {
                for ($i = 1; $i -lt $lines.Length; $i++) {
                    $p = $lines[$i].Split("`t")
                    if ($p.Length -ge 5) { $map[$p[0]] = $p }
                }
            }
        }
    } catch { }
    return $map
}

function Save-Cache {
    $map   = @{}
    $lines = [System.Collections.Generic.List[string]]::new()
    $lines.Add($cacheHeader)
    foreach ($e in $catalog) {
        $row = [string[]]@($e.Name, "$($e.Len)", "$($e.Ticks)", $e.Params, $e.Desc)
        $map[$e.Name] = $row
        $lines.Add([string]::Join("`t", $row))
    }
    $script:cache = $map
    try {
        [void][System.IO.Directory]::CreateDirectory([System.IO.Path]::GetDirectoryName($cacheFile))
        [System.IO.File]::WriteAllLines($cacheFile, $lines.ToArray())
    } catch { }
}

# ---------- header parsing (only runs for new or changed files) ----------
function Read-Head([string]$path) {
    $sr = $null
    try {
        $sr = [System.IO.StreamReader]::new($path, $true)
        $sb = [System.Text.StringBuilder]::new(2048)
        for ($i = 0; $i -lt 50; $i++) {
            $l = $sr.ReadLine()
            if ($null -eq $l) { break }
            [void]$sb.Append($l).Append("`n")
        }
        return $sb.ToString()
    } catch {
        return ''
    } finally {
        if ($null -ne $sr) { $sr.Dispose() }
    }
}

function Get-Description([string]$head) {
    if ($head.Length -eq 0) { return '' }
    $m = [regex]::Match($head, '(?im)^[ \t]*#[ \t]*Description[ \t]*:[ \t]*(.+)$')
    if ($m.Success) { return $m.Groups[1].Value.Trim() }

    $m = [regex]::Match($head, '(?i)\.SYNOPSIS[ \t]*\n\s*([^\n]+)')
    if ($m.Success) {
        $v = $m.Groups[1].Value.Trim()
        if ($v.Length -gt 0 -and -not $v.StartsWith('.')) { return $v }
    }

    $m = [regex]::Match($head, '(?s)<#(.*?)#>')
    if ($m.Success) {
        foreach ($line in $m.Groups[1].Value.Split("`n")) {
            $t = $line.Trim()
            if ($t.Length -gt 0 -and -not $t.StartsWith('.')) { return $t }
        }
    }
    return ''
}

# Reads parameter names from the first param( ... ) block, ignoring attributes and defaults.
function Get-ParamNames([string]$head) {
    $m = [regex]::Match($head, '(?im)^[ \t]*param[ \t]*\(')
    if (-not $m.Success) { return '' }
    $n       = $head.Length
    $depth   = 1
    $q       = ''
    $gotName = $false
    $names   = [System.Collections.Generic.List[string]]::new()
    for ($i = $m.Index + $m.Length; $i -lt $n; $i++) {
        $c = $head[$i]
        if ($q -ne '') { if ($c -eq $q) { $q = '' }; continue }
        if ($c -eq '"' -or $c -eq "'") { $q = [string]$c; continue }
        if ($c -eq '#') { while ($i -lt $n -and $head[$i] -ne "`n") { $i++ }; continue }
        if ($c -eq '(' -or $c -eq '[' -or $c -eq '{') { $depth++; continue }
        if ($c -eq ')' -or $c -eq ']' -or $c -eq '}') {
            $depth--
            if ($depth -eq 0) { break }
            continue
        }
        if ($c -eq ',' -and $depth -eq 1) { $gotName = $false; continue }
        if ($c -eq '$' -and $depth -eq 1 -and -not $gotName) {
            $j = $i + 1
            while ($j -lt $n -and ([char]::IsLetterOrDigit($head[$j]) -or $head[$j] -eq '_')) { $j++ }
            if ($j -gt $i + 1) { $names.Add('-' + $head.Substring($i + 1, $j - $i - 1)) }
            $gotName = $true
            $i = $j - 1
        }
    }
    return [string]::Join(' ', $names.ToArray())
}

# ---------- catalog ----------
function Get-ScriptFiles {
    if (-not [System.IO.Directory]::Exists($ScriptsDir)) { return }
    $sorted = [System.Collections.Generic.SortedDictionary[string,System.IO.FileInfo]]::new([System.StringComparer]::OrdinalIgnoreCase)
    foreach ($f in ([System.IO.DirectoryInfo]::new($ScriptsDir)).GetFiles('*.ps1')) {
        if (-not $f.Extension.Equals('.ps1', $OIC)) { continue }
        if ($f.Name.Equals($selfName, $OIC)) { continue }
        $sorted[$f.Name] = $f
    }
    $sorted.Values
}

function Get-Sig($files) {
    $sb = [System.Text.StringBuilder]::new(512)
    foreach ($f in $files) {
        [void]$sb.Append($f.Name).Append(':').Append($f.Length).Append(':').Append($f.LastWriteTimeUtc.Ticks).Append('|')
    }
    return $sb.ToString()
}

function Update-Catalog($files) {
    $list  = [System.Collections.Generic.List[object]]::new()
    $dirty = $false
    foreach ($f in $files) {
        $name  = $f.Name
        $len   = $f.Length
        $ticks = $f.LastWriteTimeUtc.Ticks
        $hit   = $cache[$name]
        if ($null -ne $hit -and $hit[1] -eq "$len" -and $hit[2] -eq "$ticks") {
            $params = $hit[3]
            $desc   = $hit[4]
        } else {
            $dirty  = $true
            $head   = Read-Head $f.FullName
            $params = Get-ParamNames $head
            if ($builtIn.ContainsKey($name)) { $desc = $builtIn[$name] } else { $desc = Get-Description $head }
            if ([string]::IsNullOrWhiteSpace($desc)) {
                $desc = 'PowerShell script (' + [Math]::Round($len / 1KB, 1) + ' KB)'
            }
            $desc = $desc.Replace("`t", ' ').Replace("`r", ' ').Replace("`n", ' ')
        }
        $list.Add([pscustomobject]@{
            Name   = $name
            Path   = $f.FullName
            Len    = $len
            Ticks  = $ticks
            SizeKB = [Math]::Round($len / 1KB, 1)
            Params = $params
            Desc   = $desc
        })
    }
    $script:catalog = $list.ToArray()
    $script:sig     = Get-Sig $files
    if ($dirty -or $cache.Count -ne $list.Count) { Save-Cache }
}

function Update-Visible {
    if ($query -eq '') {
        $script:visible = $catalog
    } else {
        $list = [System.Collections.Generic.List[object]]::new()
        foreach ($e in $catalog) {
            if ($e.Name.IndexOf($query, $OIC) -ge 0 -or $e.Desc.IndexOf($query, $OIC) -ge 0) { $list.Add($e) }
        }
        $script:visible = $list.ToArray()
    }
    $nm = 16
    foreach ($e in $visible) { if ($e.Name.Length + 2 -gt $nm) { $nm = $e.Name.Length + 2 } }
    $script:nameMax = $nm
}

# ---------- state ----------
$cache    = Import-Cache
$catalog  = @()
$visible  = @()
$sig      = ''
$query    = ''
$nameMax  = 16
$searching = $false
$status   = ''
$statusUntil = 0
[int]$sel    = 0
[int]$scroll = 0
[int]$left   = 2
$sbuf     = [System.Text.StringBuilder]::new(4096)

Update-Catalog @(Get-ScriptFiles)
Update-Visible

# ---------- direct run: launcher -Run name ----------
if ($Run -ne '') {
    $want = $Run
    if (-not $want.EndsWith('.ps1', $OIC)) { $want += '.ps1' }
    $hit = $null
    foreach ($e in $catalog) { if ($e.Name.Equals($want, $OIC)) { $hit = $e; break } }
    if ($null -eq $hit) {
        foreach ($e in $catalog) { if ($e.Name.IndexOf($Run, $OIC) -ge 0) { $hit = $e; break } }
    }
    if ($null -ne $hit) { & $hit.Path }
    else { Write-Host "No script matching '$Run' in $ScriptsDir" -ForegroundColor Yellow }
    return
}

# ---------- drawing ----------
function Put([int]$row, [string]$s) {
    [void]$sbuf.Append($CSI).Append($row).Append(';').Append($left).Append('H').Append($EL).Append($s)
}

function Draw {
    $boxW   = [Math]::Min(90, $w - 4)
    $script:left = [Math]::Max(2, [int][Math]::Floor(($w - $boxW) / 2))
    $maxVis = [Math]::Max(4, $h - 9)
    $count  = $visible.Length

    # keep selection and scroll window valid
    if ($count -eq 0) {
        $script:sel = 0; $script:scroll = 0
    } else {
        if ($script:sel -ge $count) { $script:sel = $count - 1 }
        if ($script:sel -lt 0)      { $script:sel = 0 }
        if ($script:sel -lt $script:scroll) { $script:scroll = $script:sel }
        elseif ($script:sel -ge $script:scroll + $maxVis) { $script:scroll = $script:sel - $maxVis + 1 }
        $maxScroll = [Math]::Max(0, $count - $maxVis)
        if ($script:scroll -gt $maxScroll) { $script:scroll = $maxScroll }
    }
    $selNow    = $script:sel
    $scrollNow = $script:scroll

    [void]$sbuf.Clear()

    # title
    $dirShown = $ScriptsDir
    $room = $boxW - 36
    if ($dirShown.Length -gt $room -and $room -gt 8) { $dirShown = '...' + $dirShown.Substring($dirShown.Length - ($room - 3)) }
    $pos = if ($count -gt 0) { "$($selNow + 1)/$count" } else { "0/$($catalog.Length)" }
    Put 2 ($mauve + ' TERMINAL SCRIPTS LAUNCHER  ' + $teal + "[$pos]  " + $dim + "($dirShown)" + $reset)

    # filter line
    if ($searching) {
        Put 3 ($yellow + ' Filter (Enter = keep, Esc = clear): ' + $text + $query + '_' + $reset)
    } elseif ($query -ne '') {
        Put 3 ($subtext + ' Filter: ' + $text + $query + $dim + '   (Esc to clear)' + $reset)
    } else {
        Put 3 ($dim + ('-' * $boxW) + $reset)
    }

    # list
    $listTop = 4
    $nameW   = [Math]::Min($nameMax, [Math]::Max(14, [int]($boxW * 0.4)))
    if ($count -eq 0) {
        for ($vi = 0; $vi -lt $maxVis; $vi++) { Put ($listTop + $vi) '' }
        $msg = if ($catalog.Length -eq 0) { "No .ps1 scripts found in $ScriptsDir" } else { "No scripts match '$query' (Esc to clear)" }
        Put ($listTop + 1) ($peach + ' ' + $msg + $reset)
    } else {
        for ($vi = 0; $vi -lt $maxVis; $vi++) {
            $idx = $scrollNow + $vi
            $row = $listTop + $vi
            if ($idx -ge $count) { Put $row ''; continue }
            $e  = $visible[$idx]
            $nm = $e.Name
            if ($nm.Length -gt $nameW) { $nm = $nm.Substring(0, $nameW - 3) + '...' }
            $ds   = $e.Desc
            $dMax = [Math]::Max(10, $boxW - $nameW - 5)
            if ($ds.Length -gt $dMax) { $ds = $ds.Substring(0, $dMax - 3) + '...' }
            if ($idx -eq $selNow) {
                $plain = ' > ' + $nm.PadRight($nameW) + ' ' + $ds
                Put $row ($selBg + $teal + $plain.PadRight($boxW) + $reset)
            } else {
                Put $row ('   ' + $text + $nm.PadRight($nameW) + ' ' + $subtext + $ds + $reset)
            }
        }
    }

    # detail + footer
    $infoRow = $h - 4
    Put $infoRow ($dim + ('-' * $boxW) + $reset)
    if ($status -ne '') {
        Put ($infoRow + 1) ($green + ' ' + $status + $reset)
    } elseif ($count -gt 0) {
        $e    = $visible[$selNow]
        $head = " $($e.Name) ($($e.SizeKB) KB)"
        if ($e.Params -ne '') {
            $pMax = $boxW - $head.Length - 14
            $pStr = $e.Params
            if ($pStr.Length -gt $pMax -and $pMax -gt 4) { $pStr = $pStr.Substring(0, $pMax - 3) + '...' }
            Put ($infoRow + 1) ($subtext + $head + $dim + '  |  Params: ' + $sapphire + $pStr + $reset)
        } else {
            Put ($infoRow + 1) ($subtext + $head + $reset)
        }
    } else {
        Put ($infoRow + 1) ''
    }

    $controls = if ($searching) {
        ' [Type] Filter  [Up/Dn] Select  [Backspace] Delete  [Enter] Done  [Esc] Clear'
    } else {
        ' [Up/Dn] Select  [Enter] Run  [A] Args  [/] Search  [U] Unblock  [R] Refresh  [Q] Quit'
    }
    if ($controls.Length -gt $boxW) { $controls = $controls.Substring(0, $boxW) }
    Put ($h - 2) ($dim + $controls + $reset)

    [Console]::Write($sbuf.ToString())
}

function Move-Sel([int]$delta, [bool]$wrap) {
    $n = $visible.Length
    if ($n -eq 0) { return }
    $t = $sel + $delta
    if ($wrap) { $t = (($t % $n) + $n) % $n }
    else { if ($t -lt 0) { $t = 0 }; if ($t -ge $n) { $t = $n - 1 } }
    $script:sel = $t
}

function Sync-Catalog([bool]$force) {
    if ($force) { $script:cache = @{} }
    $files = @(Get-ScriptFiles)
    if ($force -or (Get-Sig $files) -ne $sig) {
        Update-Catalog $files
        Update-Visible
        return $true
    }
    return $false
}

function Invoke-Entry($e, [bool]$withArgs) {
    $title = $null
    try { $title = $Host.UI.RawUI.WindowTitle } catch { }
    [Console]::Write("$esc[2J$esc[H$esc[?25h")
    try {
        $argStr = ''
        if ($withArgs) {
            Write-Host "Launch: $($e.Name)" -ForegroundColor Cyan
            if ($e.Params -ne '') { Write-Host "Parameters: $($e.Params)" -ForegroundColor DarkGray }
            $argStr = Read-Host 'Arguments (blank = defaults)'
        }
        if ([string]::IsNullOrWhiteSpace($argStr)) {
            & $e.Path
        } else {
            Invoke-Expression ("& '" + $e.Path.Replace("'", "''") + "' " + $argStr)
        }
    } catch {
        Write-Host "`nError running $($e.Name): $($_.Exception.Message)" -ForegroundColor Red
        Write-Host 'Press any key to return to the launcher...'
        [void][Console]::ReadKey($true)
    }
    [Console]::ResetColor()
    if ($null -ne $title) { try { $Host.UI.RawUI.WindowTitle = $title } catch { } }
    [void](Sync-Catalog $false)
    [Console]::Write("$esc[?25l$esc[2J")
}

# ---------- main loop ----------
$poll   = [System.Diagnostics.Stopwatch]::StartNew()
$lastW  = -1
$lastH  = -1
$redraw = $true
$status = "Ready - $($catalog.Length) scripts in $($clock.ElapsedMilliseconds) ms"
$statusUntil = $clock.ElapsedMilliseconds + 2500

[Console]::Write("$esc[?25l$esc[2J")
try {
    while ($true) {
        # window size
        [int]$w = [Math]::Max(48, [Console]::WindowWidth)
        [int]$h = [Math]::Max(16, [Console]::WindowHeight)
        if ($w -ne $lastW -or $h -ne $lastH) {
            $lastW = $w; $lastH = $h
            [Console]::Write("$esc[2J")
            $redraw = $true
        }

        # live folder watch, every 2 s (one directory listing, no file reads)
        if ($poll.ElapsedMilliseconds -ge 2000) {
            $poll.Restart()
            if (Sync-Catalog $false) {
                $status = "Folder updated ($($catalog.Length) scripts)"
                $statusUntil = $clock.ElapsedMilliseconds + 2500
                $redraw = $true
            }
        }

        # status message expiry
        if ($status -ne '' -and $clock.ElapsedMilliseconds -gt $statusUntil) {
            $status = ''
            $redraw = $true
        }

        if ($redraw) {
            $redraw = $false
            Draw
        }

        if (-not [Console]::KeyAvailable) {
            [System.Threading.Thread]::Sleep(30)
            continue
        }

        $k   = [Console]::ReadKey($true)
        $key = $k.Key
        $redraw = $true

        if ($searching) {
            if ($key -eq 'Enter') {
                $searching = $false
            } elseif ($key -eq 'Escape') {
                $searching = $false; $query = ''; $sel = 0; $scroll = 0
                Update-Visible
            } elseif ($key -eq 'Backspace') {
                if ($query.Length -gt 0) {
                    $query = $query.Substring(0, $query.Length - 1)
                    $sel = 0; $scroll = 0
                    Update-Visible
                }
            } elseif ($key -eq 'UpArrow') {
                Move-Sel -1 $true
            } elseif ($key -eq 'DownArrow') {
                Move-Sel 1 $true
            } elseif ($k.KeyChar -ne [char]0 -and -not [char]::IsControl($k.KeyChar)) {
                $query += $k.KeyChar
                $sel = 0; $scroll = 0
                Update-Visible
            }
            continue
        }

        if     ($key -eq 'UpArrow')   { Move-Sel -1 $true }
        elseif ($key -eq 'DownArrow') { Move-Sel 1 $true }
        elseif ($key -eq 'PageUp')    { Move-Sel (-($h - 9)) $false }
        elseif ($key -eq 'PageDown')  { Move-Sel ($h - 9) $false }
        elseif ($key -eq 'Home')      { $sel = 0 }
        elseif ($key -eq 'End')       { $sel = [Math]::Max(0, $visible.Length - 1) }
        elseif ($key -eq 'Escape') {
            if ($query -ne '') { $query = ''; $sel = 0; $scroll = 0; Update-Visible }
            else { return }
        }
        elseif ($key -eq 'Enter') {
            if ($visible.Length -gt 0) { Invoke-Entry $visible[$sel] $false; $lastW = -1 }
        }
        else {
            switch ($k.KeyChar.ToString().ToLowerInvariant()) {
                'q' { return }
                'k' { Move-Sel -1 $true }
                'j' { Move-Sel 1 $true }
                '/' { $searching = $true }
                'f' { $searching = $true }
                'a' {
                    if ($visible.Length -gt 0) { Invoke-Entry $visible[$sel] $true; $lastW = -1 }
                }
                'r' {
                    [void](Sync-Catalog $true)
                    $status = "Refreshed ($($catalog.Length) scripts)"
                    $statusUntil = $clock.ElapsedMilliseconds + 2000
                    [Console]::Write("$esc[2J")
                }
                'u' {
                    Get-ChildItem -LiteralPath $ScriptsDir -Filter '*.ps1' -File -ErrorAction SilentlyContinue |
                        Unblock-File -ErrorAction SilentlyContinue
                    $status = 'Unblocked all .ps1 files'
                    $statusUntil = $clock.ElapsedMilliseconds + 2000
                }
            }
        }
    }
} finally {
    [Console]::Write("$esc[2J$esc[H$esc[?25h")
}
