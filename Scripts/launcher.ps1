<#
.SYNOPSIS
    Dynamic Terminal Scripts Launcher with auto-discovery, live refresh, search, and argument support.
.DESCRIPTION
    Automatically discovers all .ps1 scripts in the target folder (including newly added ones),
    extracts descriptions from script headers (.SYNOPSIS, # Description:, or comment blocks),
    and lets you filter, inspect parameters, unblock, and launch scripts interactively.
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

# Built-in fallback descriptions for known scripts (case-insensitive)
$builtInDescriptions = @{
    "bomberman.ps1"   = "2P/AI/1P Bomberman with 5 maps, TNT barrels, power-ups & Sudden Death"
    "bomberman_2.ps1" = "2P/AI/1P Bomberman with 5 maps, TNT barrels, power-ups & Sudden Death"
    "breakout.ps1"    = "7-mode Breakout (Classic, Endless, Blitz, Chaos, Co-op, Versus, CPU)"
    "clock.ps1"       = "Oversized digital clock, Pomodoro, stopwatch, countdown & world time"
    "matrix.ps1"      = "Digital rain screensaver with 6 colors & adjustable density/speed"
    "cmatrix.ps1"     = "Digital rain screensaver with 6 colors & adjustable density/speed"
    "donut.ps1"       = "3D spinning ASCII torus with variable speed & Catppuccin colors"
    "fire.ps1"        = "Animated ASCII fire, ice & plasma heat-propagation effect"
    "garden.ps1"      = "35 procedurally grown animated ASCII trees with day/night & weather"
    "tree.ps1"        = "35 procedurally grown animated ASCII trees with day/night & weather"
    "trees.ps1"       = "35 procedurally grown animated ASCII trees with day/night & weather"
    "bonsai.ps1"      = "35 procedurally grown animated ASCII trees with day/night & weather"
    "lavat.ps1"       = "Smooth metaball lava lamp with 4 color themes & adjustable blobs"
    "lava.ps1"        = "Smooth metaball lava lamp with 4 color themes & adjustable blobs"
    "lavalamp.ps1"    = "Smooth metaball lava lamp with 4 color themes & adjustable blobs"
    "life.ps1"        = "Conway's Game of Life with glider guns, pulsars & interactive drawing"
    "aquarium.ps1"    = "Animated ASCII aquarium with feeding, bubbles & color themes"
    "sysmon.ps1"      = "Live CPU, RAM, disk & network sparkline monitor"
    "weather.ps1"     = "Current conditions & 3-day forecast with ASCII weather art"
    "typing.ps1"      = "Terminal typing speed & accuracy test with personal best tracking"
    "typingduel.ps1"  = "Terminal typing duel game"
    "snake.ps1"       = "Classic terminal Snake game with persistent high score"
    "pipes.ps1"       = "3D box-drawing pipes screensaver"
    "battleship.ps1"  = "Terminal Battleship naval strategy game"
    "highway.ps1"     = "Terminal highway dodging arcade game"
    "picopark.ps1"    = "Terminal cooperative puzzle-platformer"
    "tank_arena.ps1"  = "Terminal tank battle arena game"
}

function Get-ScriptMetadata([System.IO.FileInfo]$file) {
    $desc   = ""
    $params = @()
    $head   = ""

    try {
        $lines = Get-Content -Path $file.FullName -TotalCount 60 -ErrorAction Stop
        $head  = ($lines -join "`n")
    } catch {
        $head = ""
    }

    if (-not [string]::IsNullOrWhiteSpace($head)) {
        # 1. Explicit "# Description: ..." comment anywhere in the top 60 lines
        if ($head -match '(?im)^\s*#\s*Description\s*:\s*(.+)$') {
            $desc = $Matches[1].Trim()
        }
        # 2. PowerShell comment-based help ".SYNOPSIS"
        elseif ($head -match '(?is)\.SYNOPSIS\s*\r?\n\s*([^\r\n]+)') {
            $desc = $Matches[1].Trim()
        }
        # 3. First meaningful line inside a leading <# ... #> block comment
        elseif ($head -match '(?s)^\s*<#(.*?)#>') {
            $blockLines = $Matches[1] -split "\r?\n"
            foreach ($bl in $blockLines) {
                $clean = $bl.Trim()
                if ($clean.Length -gt 0 -and -not $clean.StartsWith('.')) {
                    $desc = $clean
                    break
                }
            }
        }

        # Extract parameter names from param(...) block (lightweight regex, no execution)
        if ($head -match '(?is)param\s*\((.*?)\)') {
            $pBlock = $Matches[1]
            $pMatches = [regex]::Matches($pBlock, '\$([A-Za-z_][A-Za-z0-9_]*)')
            $seen = @{}
            foreach ($pm in $pMatches) {
                $pName = "-" + $pm.Groups[1].Value
                if (-not $seen.ContainsKey($pName)) {
                    $seen[$pName] = $true
                    $params += $pName
                }
            }
        }
    }

    # 4. Fallback to built-in description dictionary
    $key = $file.Name.ToLowerInvariant()
    if ([string]::IsNullOrWhiteSpace($desc) -and $builtInDescriptions.ContainsKey($key)) {
        $desc = $builtInDescriptions[$key]
    }

    # 5. Final fallback for any brand-new script without comments
    $sizeKb = [Math]::Round($file.Length / 1KB, 1)
    if ([string]::IsNullOrWhiteSpace($desc)) {
        if ($params.Count -gt 0) {
            $desc = "PowerShell script ($sizeKb KB) | Params: $($params -join ', ')"
        } else {
            $desc = "PowerShell script ($sizeKb KB)"
        }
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

    $files = @(Get-ChildItem -Path $dir -Filter "*.ps1" -File -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -ine $selfName } |
        Sort-Object Name)

    $result = @()
    foreach ($f in $files) {
        $result += (Get-ScriptMetadata $f)
    }
    return ,([object[]]$result)
}

function Get-DirSignature([string]$dir) {
    $items = @(Get-ChildItem -Path $dir -Filter "*.ps1" -File -ErrorAction SilentlyContinue | Sort-Object Name)
    return (($items | ForEach-Object { "$($_.Name):$($_.Length):$($_.LastWriteTimeUtc.Ticks)" }) -join "|")
}

function Get-FilteredScripts {
    param(
        [object[]]$Catalog,
        [string]$Query
    )
    if ($null -eq $Catalog -or $Catalog.Count -eq 0) { return ,([object[]]@()) }
    if ([string]::IsNullOrWhiteSpace($Query)) { return ,([object[]]$Catalog) }
    $q = $Query.Trim().ToLowerInvariant()
    $matched = @($Catalog | Where-Object {
        $_.Name.ToLowerInvariant().Contains($q) -or
        $_.Description.ToLowerInvariant().Contains($q)
    })
    return ,([object[]]$matched)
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
        # Live-watch for newly added, edited, or deleted .ps1 files every 1.5s
        $now = Get-Date
        if (($now - $lastPoll).TotalMilliseconds -ge 1500) {
            $lastPoll = $now
            $newSig = Get-DirSignature $ScriptsDir
            if ($newSig -ne $dirSig) {
                $dirSig  = $newSig
                $catalog = Get-ScriptCatalog $ScriptsDir
                $statusMsg   = "Detected folder change - script list updated ($($catalog.Count) scripts)"
                $statusUntil = $now.AddSeconds(3)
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
            [int]$boxW = [Math]::Min(86, $w - 4)
            [int]$left = [Math]::Max(2, [int](($w - $boxW) / 2))
            [int]$top  = 2

            # Dynamic filename column width so long script names fit cleanly
            [int]$nameColW = 16
            foreach ($sc in $visibleScripts) {
                if (($sc.Name.Length + 2) -gt $nameColW) { $nameColW = $sc.Name.Length + 2 }
            }
            $nameColW = [Math]::Min($nameColW, [Math]::Max(14, [int]($boxW * 0.34)))

            $sb = New-Object System.Text.StringBuilder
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
                    "No .ps1 scripts found in $ScriptsDir (drop any .ps1 file here!)"
                } else {
                    "No scripts match filter '$filterText' (press Esc to clear)"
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
            Start-Sleep -Milliseconds 50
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
            'Oem2'      { $inSearch = $true } # '/' key
            'F'         { $inSearch = $true }
            'R' {
                $catalog     = Get-ScriptCatalog $ScriptsDir
                $dirSig      = Get-DirSignature $ScriptsDir
                $statusMsg   = "Refreshed: $($catalog.Count) scripts found."
                $statusUntil = (Get-Date).AddSeconds(2.5)
                [Console]::Write("$esc[2J")
            }
            'U' {
                Get-ChildItem -Path $ScriptsDir -Filter "*.ps1" -File -ErrorAction SilentlyContinue |
                    Unblock-File -ErrorAction SilentlyContinue
                $statusMsg   = "Unblocked all .ps1 files in $ScriptsDir"
                $statusUntil = (Get-Date).AddSeconds(2.5)
            }
            'A' {
                if ($visibleScripts.Count -gt 0) {
                    $chosen = $visibleScripts[$selIdx]
                    Unblock-File -Path $chosen.FullName -ErrorAction SilentlyContinue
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
                            # Parse arguments cleanly and invoke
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
                    # Re-scan after returning in case scripts changed
                    $catalog = Get-ScriptCatalog $ScriptsDir
                    $dirSig  = Get-DirSignature $ScriptsDir
                    [Console]::Write("$esc[?25l$esc[2J")
                }
            }
            'Enter' {
                if ($visibleScripts.Count -gt 0) {
                    $chosen = $visibleScripts[$selIdx]
                    Unblock-File -Path $chosen.FullName -ErrorAction SilentlyContinue
                    [Console]::Write("$esc[2J$esc[H$esc[?25h")
                    try {
                        & $chosen.FullName
                    } catch {
                        Write-Host "`nError running $($chosen.Name): $($_.Exception.Message)" -ForegroundColor Red
                        Write-Host "Press any key to return to launcher..."
                        $null = [Console]::ReadKey($true)
                    }
                    # Re-scan after returning in case scripts changed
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
