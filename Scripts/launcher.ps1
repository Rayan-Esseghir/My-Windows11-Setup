<#
.SYNOPSIS
    Fast Terminal Scripts Launcher with auto-discovery, search, and argument support.
.DESCRIPTION
    Instantly discovers all .ps1 scripts in the target folder using .NET I/O,
    extracts concise descriptions, and launches scripts interactively.
    Compatible with Windows PowerShell 5.1 and PowerShell 7+.
#>
param(
    [string]$ScriptsDir = $PSScriptRoot
)

if ([string]::IsNullOrWhiteSpace($ScriptsDir)) { $ScriptsDir = (Get-Location).Path }

$esc      = [char]27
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

# Short, punchy fallback descriptions for known scripts (case-insensitive)
$builtInDescriptions = @{
    "bomberman.ps1"   = "Bomberman (1P/2P/AI, 5 maps)"
    "bomberman_2.ps1" = "Bomberman (1P/2P/AI, 5 maps)"
    "breakout.ps1"    = "7-mode Breakout arcade game"
    "clock.ps1"       = "Digital clock, Pomodoro & timers"
    "matrix.ps1"      = "Digital rain screensaver"
    "cmatrix.ps1"     = "Digital rain screensaver"
    "donut.ps1"       = "3D spinning ASCII torus"
    "fire.ps1"        = "ASCII fire, ice & plasma effect"
    "garden.ps1"      = "35 animated procedural ASCII trees"
    "tree.ps1"        = "35 animated procedural ASCII trees"
    "trees.ps1"       = "35 animated procedural ASCII trees"
    "bonsai.ps1"      = "35 animated procedural ASCII trees"
    "lavat.ps1"       = "Metaball lava lamp visualizer"
    "lava.ps1"        = "Metaball lava lamp visualizer"
    "lavalamp.ps1"    = "Metaball lava lamp visualizer"
    "life.ps1"        = "Conway's Game of Life"
    "aquarium.ps1"    = "Animated ASCII aquarium"
    "sysmon.ps1"      = "Live CPU, RAM & network monitor"
    "weather.ps1"     = "Weather & 3-day ASCII forecast"
    "typing.ps1"      = "Typing speed & accuracy test"
    "typingduel.ps1"  = "Terminal typing duel game"
    "snake.ps1"       = "Classic Snake with high scores"
    "pipes.ps1"       = "3D pipes screensaver"
    "battleship.ps1"  = "Naval Battleship strategy game"
    "highway.ps1"     = "Highway traffic dodging game"
    "picopark.ps1"    = "Co-op puzzle platformer"
    "tank_arena.ps1"  = "Tank battle arena game"
}

$rxDesc     = [regex]::new('(?im)^\s*#\s*Description\s*:\s*(.+)$', [System.Text.RegularExpressions.RegexOptions]::Compiled)
$rxSynopsis = [regex]::new('(?is)\.SYNOPSIS\s*\r?\n\s*([^\r\n]+)', [System.Text.RegularExpressions.RegexOptions]::Compiled)
$rxBlock    = [regex]::new('(?s)^\s*<#(.*?)#>', [System.Text.RegularExpressions.RegexOptions]::Compiled)
$rxParam    = [regex]::new('(?is)param\s*\((.*?)\)', [System.Text.RegularExpressions.RegexOptions]::Compiled)
$rxVar      = [regex]::new('\$([A-Za-z_][A-Za-z0-9_]*)', [System.Text.RegularExpressions.RegexOptions]::Compiled)

function Read-ScriptHead([string]$path, [int]$maxLines = 45) {
    $sb = [System.Text.StringBuilder]::new(1024)
    $sr = $null
    try {
        $sr = [System.IO.StreamReader]::new($path)
        for ($i = 0; $i -lt $maxLines -and -not $sr.EndOfStream; $i++) {
            [void]$sb.AppendLine($sr.ReadLine())
        }
    } catch {
        return ""
    } finally {
        if ($null -ne $sr) { $sr.Dispose() }
    }
    return $sb.ToString()
}

function Get-ScriptMetadata([System.IO.FileInfo]$file) {
    $key    = $file.Name.ToLowerInvariant()
    $desc   = ""
    $params = [System.Collections.ArrayList]::new()
    $head   = Read-ScriptHead $file.FullName 45

    if (-not [string]::IsNullOrWhiteSpace($head)) {
        # Prefer built-in short description if available; otherwise parse header comments
        if ($builtInDescriptions.ContainsKey($key)) {
            $desc = $builtInDescriptions[$key]
        } else {
            $m = $rxDesc.Match($head)
            if ($m.Success) {
                $desc = $m.Groups[1].Value.Trim()
            } else {
                $m = $rxSynopsis.Match($head)
                if ($m.Success) {
                    $desc = $m.Groups[1].Value.Trim()
                } else {
                    $m = $rxBlock.Match($head)
                    if ($m.Success) {
                        foreach ($bl in ($m.Groups[1].Value -split "\r?\n")) {
                            $clean = $bl.Trim()
                            if ($clean.Length -gt 0 -and -not $clean.StartsWith('.')) {
                                $desc = $clean
                                break
                            }
                        }
                    }
                }
            }
        }

        $pmBlock = $rxParam.Match($head)
        if ($pmBlock.Success) {
            $seen = @{}
            foreach ($pm in $rxVar.Matches($pmBlock.Groups[1].Value)) {
                $pName = "-" + $pm.Groups[1].Value
                if (-not $seen.ContainsKey($pName)) {
                    $seen[$pName] = $true
                    [void]$params.Add($pName)
                }
            }
        }
    } elseif ($builtInDescriptions.ContainsKey($key)) {
        $desc = $builtInDescriptions[$key]
    }

    $sizeKb = [Math]::Round($file.Length / 1KB, 1)
    if ([string]::IsNullOrWhiteSpace($desc)) {
        $desc = "PowerShell script ($sizeKb KB)"
    }

    return [PSCustomObject]@{
        File        = $file
        Name        = $file.Name
        FullName    = $file.FullName
        SizeKB      = $sizeKb
        Description = $desc
        Params      = ($params -join " ")
    }
}

function Get-ScriptCatalog([string]$dir) {
    $selfName = if (-not [string]::IsNullOrWhiteSpace($PSCommandPath)) {
        [System.IO.Path]::GetFileName($PSCommandPath)
    } else {
        "launcher.ps1"
    }

    if (-not [System.IO.Directory]::Exists($dir)) { return ,([object[]]@()) }

    $di    = [System.IO.DirectoryInfo]::new($dir)
    $files = $di.GetFiles("*.ps1")
    [Array]::Sort($files, [Comparison[System.IO.FileInfo]]{
        param($a, $b)
        [string]::Compare($a.Name, $b.Name, [StringComparison]::OrdinalIgnoreCase)
    })

    $list = [System.Collections.ArrayList]::new($files.Length)
    foreach ($f in $files) {
        if (-not $f.Name.Equals($selfName, [StringComparison]::OrdinalIgnoreCase)) {
            [void]$list.Add((Get-ScriptMetadata $f))
        }
    }
    return ,([object[]]$list.ToArray())
}

function Get-DirSignature([string]$dir) {
    if (-not [System.IO.Directory]::Exists($dir)) { return "" }
    $di    = [System.IO.DirectoryInfo]::new($dir)
    $files = $di.GetFiles("*.ps1")
    $sb    = [System.Text.StringBuilder]::new($files.Length * 32)
    foreach ($f in $files) {
        [void]$sb.Append($f.Name).Append(':').Append($f.Length).Append(':').Append($f.LastWriteTimeUtc.Ticks).Append('|')
    }
    return $sb.ToString()
}

function Get-FilteredScripts {
    param(
        [object[]]$Catalog,
        [string]$Query
    )
    if ($null -eq $Catalog -or $Catalog.Count -eq 0) { return ,([object[]]@()) }
    if ([string]::IsNullOrWhiteSpace($Query)) { return ,([object[]]$Catalog) }
    $q = $Query.Trim().ToLowerInvariant()
    $matched = [System.Collections.ArrayList]::new()
    foreach ($item in $Catalog) {
        if ($item.Name.ToLowerInvariant().Contains($q) -or $item.Description.ToLowerInvariant().Contains($q)) {
            [void]$matched.Add($item)
        }
    }
    return ,([object[]]$matched.ToArray())
}

$catalog      = Get-ScriptCatalog $ScriptsDir
$dirSig       = Get-DirSignature $ScriptsDir
$filterText   = ""
$inSearch     = $false
$statusMsg    = ""
$statusUntil  = [DateTime]::MinValue
[int]$selIdx  = 0
[int]$lastW   = -1
[int]$lastH   = -1
$needsRedraw  = $true
$lastPoll     = Get-Date

[Console]::Write("$esc[?25l$esc[2J")
try {
    while ($true) {
        # Live-watch for newly added, edited, or deleted .ps1 files every 2s
        $now = Get-Date
        if (($now - $lastPoll).TotalMilliseconds -ge 2000) {
            $lastPoll = $now
            $newSig = Get-DirSignature $ScriptsDir
            if ($newSig -ne $dirSig) {
                $dirSig  = $newSig
                $catalog = Get-ScriptCatalog $ScriptsDir
                $statusMsg   = "Folder updated ($($catalog.Count) scripts)"
                $statusUntil = $now.AddSeconds(2.5)
                $needsRedraw = $true
            }
        }

        if ($statusMsg -ne "" -and $now -gt $statusUntil) {
            $statusMsg   = ""
            $needsRedraw = $true
        }

        [int]$w = [Math]::Max(48, [int]$Host.UI.RawUI.WindowSize.Width)
        [int]$h = [Math]::Max(16, [int]$Host.UI.RawUI.WindowSize.Height)
        if ($w -ne $lastW -or $h -ne $lastH) {
            $lastW = $w; $lastH = $h
            [Console]::Write("$esc[2J")
            $needsRedraw = $true
        }

        $visibleScripts = Get-FilteredScripts -Catalog $catalog -Query $filterText

        if ($needsRedraw) {
            $needsRedraw = $false
            [int]$boxW = [Math]::Min(82, $w - 4)
            [int]$left = [Math]::Max(2, [int](($w - $boxW) / 2))
            [int]$top  = 2

            # Dynamic filename column width
            [int]$nameColW = 16
            foreach ($sc in $visibleScripts) {
                if (($sc.Name.Length + 2) -gt $nameColW) { $nameColW = $sc.Name.Length + 2 }
            }
            $nameColW = [Math]::Min($nameColW, [Math]::Max(14, [int]($boxW * 0.34)))

            $sb = [System.Text.StringBuilder]::new(2048)
            $countTag = "$($visibleScripts.Count)/$($catalog.Count)"
            [void]$sb.Append("$esc[$top;${left}H$esc[2K$mauve TERMINAL SCRIPTS LAUNCHER  $teal[$countTag]  $dim($ScriptsDir)$reset")

            if ($inSearch -or $filterText -ne "") {
                $cursorCh = if ($inSearch) { "_" } else { "" }
                $searchPrefix = if ($inSearch) { "$yellow Filter (Enter/Esc): " } else { "$subtext Filter: " }
                [void]$sb.Append("$esc[$($top + 1);${left}H$esc[2K$searchPrefix$text$filterText$cursorCh$reset")
            } else {
                [void]$sb.Append("$esc[$($top + 1);${left}H$esc[2K$dim" + ("-" * $boxW) + "$reset")
            }

            [int]$listTop    = $top + 2
            [int]$maxVisible = [Math]::Max(4, $h - 9)

            if ($visibleScripts.Count -eq 0) {
                for ($vi = 0; $vi -lt $maxVisible; $vi++) {
                    [void]$sb.Append("$esc[$($listTop + $vi);${left}H$esc[2K")
                }
                $emptyMsg = if ($catalog.Count -eq 0) {
                    "No .ps1 scripts found in $ScriptsDir"
                } else {
                    "No scripts match '$filterText' (press Esc to clear)"
                }
                [void]$sb.Append("$esc[$($listTop + 1);${left}H$esc[2K$peach $emptyMsg$reset")
            } else {
                $selIdx = [Math]::Max(0, [Math]::Min($visibleScripts.Count - 1, $selIdx))
                [int]$scrollTop = 0
                if ($selIdx -ge $maxVisible) { $scrollTop = $selIdx - $maxVisible + 1 }

                for ($vi = 0; $vi -lt $maxVisible; $vi++) {
                    [int]$idx = $scrollTop + $vi
                    [int]$row = $listTop + $vi
                    [void]$sb.Append("$esc[$row;${left}H$esc[2K")
                    if ($idx -lt $visibleScripts.Count) {
                        $item = $visibleScripts[$idx]
                        $dispName = $item.Name
                        if ($dispName.Length -gt ($nameColW - 1)) {
                            $dispName = $dispName.Substring(0, $nameColW - 4) + "..."
                        }
                        [int]$maxDesc = [Math]::Max(10, $boxW - $nameColW - 5)
                        $desc = $item.Description
                        if ($desc.Length -gt $maxDesc) {
                            $desc = $desc.Substring(0, $maxDesc - 3) + "..."
                        }

                        if ($idx -eq $selIdx) {
                            $lineText = " > $($dispName.PadRight($nameColW)) $desc"
                            [void]$sb.Append("$selBg$teal$($lineText.PadRight($boxW))$reset")
                        } else {
                            [void]$sb.Append("   $text$($dispName.PadRight($nameColW)) $subtext$desc$reset")
                        }
                    }
                }
            }

            # Detail & Footer area
            [int]$infoRow = $h - 4
            [void]$sb.Append("$esc[$infoRow;${left}H$esc[2K$dim" + ("-" * $boxW) + "$reset")

            if ($statusMsg -ne "") {
                [void]$sb.Append("$esc[$($infoRow + 1);${left}H$esc[2K$green $statusMsg$reset")
            } elseif ($visibleScripts.Count -gt 0) {
                $sel = $visibleScripts[$selIdx]
                $paramInfo = if ($sel.Params -ne "") { "  $dim|  Params: $sapphire$($sel.Params)" } else { "" }
                $detailLine = " $($sel.Name) ($($sel.SizeKB) KB)$paramInfo"
                [void]$sb.Append("$esc[$($infoRow + 1);${left}H$esc[2K$subtext$detailLine$reset")
            } else {
                [void]$sb.Append("$esc[$($infoRow + 1);${left}H$esc[2K")
            }

            [int]$footRow = $h - 2
            $controls = if ($inSearch) {
                " [Type] Filter   [Backspace] Delete   [Enter] Done   [Esc] Clear Filter"
            } else {
                " [Up/Dn] Select  [Enter] Run  [A] Run w/ Args  [/] Search  [U] Unblock  [R] Refresh  [Q] Quit"
            }
            if ($controls.Length -gt $boxW) { $controls = $controls.Substring(0, $boxW) }
            [void]$sb.Append("$esc[$footRow;${left}H$esc[2K$dim$controls$reset")

            [Console]::Write($sb.ToString())
        }

        if (-not [Console]::KeyAvailable) {
            Start-Sleep -Milliseconds 35
            continue
        }

        $k = [Console]::ReadKey($true)
        $needsRedraw = $true

        # Search input mode
        if ($inSearch) {
            switch ($k.Key) {
                'Enter'     { $inSearch = $false }
                'Escape'    { $inSearch = $false; $filterText = ""; $selIdx = 0 }
                'Backspace' {
                    if ($filterText.Length -gt 0) {
                        $filterText = $filterText.Substring(0, $filterText.Length - 1)
                        $selIdx = 0
                    }
                }
                default {
                    if ($k.KeyChar -ge [char]32 -and $k.KeyChar -le [char]126) {
                        $filterText += $k.KeyChar
                        $selIdx = 0
                    }
                }
            }
            continue
        }

        # Normal navigation mode
        switch ($k.Key) {
            'Q' { return }
            'Escape' {
                if ($filterText -ne "") { $filterText = ""; $selIdx = 0 }
                else { return }
            }
            'UpArrow'   { if ($visibleScripts.Count -gt 0) { $selIdx = ($selIdx - 1 + $visibleScripts.Count) % $visibleScripts.Count } }
            'K'         { if ($visibleScripts.Count -gt 0) { $selIdx = ($selIdx - 1 + $visibleScripts.Count) % $visibleScripts.Count } }
            'DownArrow' { if ($visibleScripts.Count -gt 0) { $selIdx = ($selIdx + 1) % $visibleScripts.Count } }
            'J'         { if ($visibleScripts.Count -gt 0) { $selIdx = ($selIdx + 1) % $visibleScripts.Count } }
            'Oem2'      { $inSearch = $true }
            'F'         { $inSearch = $true }
            'R' {
                $catalog     = Get-ScriptCatalog $ScriptsDir
                $dirSig      = Get-DirSignature $ScriptsDir
                $statusMsg   = "Refreshed ($($catalog.Count) scripts)"
                $statusUntil = (Get-Date).AddSeconds(2)
                [Console]::Write("$esc[2J")
            }
            'U' {
                Get-ChildItem -Path $ScriptsDir -Filter "*.ps1" -File -ErrorAction SilentlyContinue |
                    Unblock-File -ErrorAction SilentlyContinue
                $statusMsg   = "Unblocked all .ps1 files"
                $statusUntil = (Get-Date).AddSeconds(2)
            }
            'A' {
                if ($visibleScripts.Count -gt 0) {
                    $chosen = $visibleScripts[$selIdx]
                    [Console]::Write("$esc[2J$esc[H$esc[?25h")
                    Write-Host "Launch: $($chosen.Name)" -ForegroundColor Cyan
                    if ($chosen.Params -ne "") {
                        Write-Host "Detected parameters: $($chosen.Params)" -ForegroundColor DarkGray
                    }
                    $argStr = Read-Host "Arguments (leave blank for defaults)"
                    try {
                        if ([string]::IsNullOrWhiteSpace($argStr)) {
                            & $chosen.FullName
                        } else {
                            $argTokens = [System.Management.Automation.PSParser]::Tokenize($argStr, [ref]$null)
                            $splatArgs = @()
                            foreach ($tok in $argTokens) { $splatArgs += $tok.Content }
                            & $chosen.FullName @splatArgs
                        }
                    } catch {
                        Write-Host "`nError running $($chosen.Name): $($_.Exception.Message)" -ForegroundColor Red
                        Write-Host "Press any key to return to launcher..."
                        $null = [Console]::ReadKey($true)
                    }
                    $catalog = Get-ScriptCatalog $ScriptsDir
                    $dirSig  = Get-DirSignature $ScriptsDir
                    [Console]::Write("$esc[?25l$esc[2J")
                }
            }
            'Enter' {
                if ($visibleScripts.Count -gt 0) {
                    $chosen = $visibleScripts[$selIdx]
                    [Console]::Write("$esc[2J$esc[H$esc[?25h")
                    try {
                        & $chosen.FullName
                    } catch {
                        Write-Host "`nError running $($chosen.Name): $($_.Exception.Message)" -ForegroundColor Red
                        Write-Host "Press any key to return to launcher..."
                        $null = [Console]::ReadKey($true)
                    }
                    $catalog = Get-ScriptCatalog $ScriptsDir
                    $dirSig  = Get-DirSignature $ScriptsDir
                    [Console]::Write("$esc[?25l$esc[2J")
                }
            }
        }
    }
} finally {
    [Console]::Write("$esc[2J$esc[H$esc[?25h")
}
