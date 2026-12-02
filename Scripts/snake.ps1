param(
    [ValidateSet("classic", "wrap", "obstacles", "blitz", "portal", "2p")]
    [string]$Mode = "classic",
    [ValidateSet("emerald", "cyber", "sunset", "lavender")]
    [string]$Theme = "emerald",
    [ValidateSet("chill", "normal", "hyper")]
    [string]$Speed = "normal"
)

$esc   = [char]27
$reset = "$esc[0m"
$rand  = [System.Random]::new()

$baseDir = if (-not [string]::IsNullOrWhiteSpace($PSScriptRoot)) { $PSScriptRoot } else { (Get-Location).Path }
$hsFile  = Join-Path $baseDir ".snake_hs.json"

$modeOrder = @("classic", "wrap", "obstacles", "blitz", "portal", "2p")
$modeLabels = @{
    "classic"   = "CLASSIC"
    "wrap"      = "WRAP"
    "obstacles" = "OBSTACLES"
    "blitz"     = "BLITZ 60s"
    "portal"    = "PORTALS"
    "2p"        = "2P VERSUS"
}

$scores = @{}
foreach ($m in $modeOrder) { $scores[$m] = 0 }
if (Test-Path $hsFile) {
    try {
        $loaded = Get-Content $hsFile -Raw | ConvertFrom-Json
        if ($null -ne $loaded.HighScore -and [int]$loaded.HighScore -gt 0) { $scores["classic"] = [int]$loaded.HighScore }
        foreach ($m in $modeOrder) {
            if ($null -ne $loaded.$m) { $scores[$m] = [int]$loaded.$m }
        }
    } catch {}
}

function Save-HighScores($scMap, [string]$path) {
    try {
        [pscustomobject]@{
            classic   = $scMap["classic"]
            wrap      = $scMap["wrap"]
            obstacles = $scMap["obstacles"]
            blitz     = $scMap["blitz"]
            portal    = $scMap["portal"]
            "2p"      = $scMap["2p"]
        } | ConvertTo-Json | Set-Content $path -Encoding UTF8
    } catch {}
}

$modeIdx = [Math]::Max(0, [Array]::IndexOf($modeOrder, $Mode))

$speedOrder  = @("chill", "normal", "hyper")
$speedLabels = @{ "chill" = "CHILL"; "normal" = "NORMAL"; "hyper" = "HYPER" }
$speedBaseMs = @{ "chill" = 135; "normal" = 102; "hyper" = 72 }
$speedIdx    = [Math]::Max(0, [Array]::IndexOf($speedOrder, $Speed))

$themeOrder = @("emerald", "cyber", "sunset", "lavender")
$themes = @{
    "emerald"  = @{ Name = "Emerald";  Head = "$esc[38;2;148;226;213m"; Body = "$esc[38;2;166;227;161m"; Accent = "$esc[38;2;203;166;247m"; Wall = "$esc[38;2;108;112;134m" }
    "cyber"    = @{ Name = "Cyber";    Head = "$esc[38;2;116;199;236m"; Body = "$esc[38;2;245;194;231m"; Accent = "$esc[38;2;249;226;175m"; Wall = "$esc[38;2;137;180;250m" }
    "sunset"   = @{ Name = "Sunset";   Head = "$esc[38;2;249;226;175m"; Body = "$esc[38;2;250;179;135m"; Accent = "$esc[38;2;243;139;168m"; Wall = "$esc[38;2;235;160;172m" }
    "lavender" = @{ Name = "Lavender"; Head = "$esc[38;2;245;224;220m"; Body = "$esc[38;2;180;190;254m"; Accent = "$esc[38;2;203;166;247m"; Wall = "$esc[38;2;147;153;178m" }
}
$themeIdx = [Math]::Max(0, [Array]::IndexOf($themeOrder, $Theme))

$red     = "$esc[38;2;243;139;168m"
$yellow  = "$esc[38;2;249;226;175m"
$sapph   = "$esc[38;2;116;199;236m"
$peach   = "$esc[38;2;250;179;135m"
$mauve   = "$esc[38;2;203;166;247m"
$green   = "$esc[38;2;166;227;161m"
$text    = "$esc[38;2;205;214;244m"
$subtext = "$esc[38;2;166;173;200m"
$dim     = "$esc[38;2;88;91;112m"

function New-FreeCoord(
    [System.Collections.Generic.HashSet[int]]$blocked,
    [int]$cMax,
    [int]$rMax,
    [System.Random]$rng
) {
    for ($attempt = 0; $attempt -lt 1000; $attempt++) {
        [int]$fx = $rng.Next(0, $cMax)
        [int]$fy = $rng.Next(0, $rMax)
        [int]$packed = ($fy * 1000) + $fx
        if ($null -eq $blocked -or (-not $blocked.Contains($packed))) {
            return $packed
        }
    }
    return -1
}

function Add-Obstacles(
    [System.Collections.Generic.HashSet[int]]$obsSet,
    [int]$cMax,
    [int]$rMax,
    [int]$safeY,
    [int]$safeX,
    [System.Random]$rng
) {
    [int]$targetCount = [Math]::Max(8, [int](($cMax * $rMax) * 0.05))
    for ($i = 0; $i -lt 500 -and $obsSet.Count -lt $targetCount; $i++) {
        [int]$ox = $rng.Next(1, $cMax - 1)
        [int]$oy = $rng.Next(1, $rMax - 1)
        if ([Math]::Abs($oy - $safeY) -le 1 -and [Math]::Abs($ox - $safeX) -le 7) { continue }
        [void]$obsSet.Add(($oy * 1000) + $ox)
    }
}

function Write-CenteredLine([System.Text.StringBuilder]$sb, [int]$row, [int]$winW, [string]$visibleText, [string]$styledText) {
    [int]$col = [Math]::Max(2, [int](($winW - $visibleText.Length) / 2))
    [void]$sb.Append("$esc[$row;${col}H$styledText$reset")
}

[Console]::Write("$esc[?25l$esc[2J")
try {
    $inTitleScreen = $true

    while ($true) {
        [int]$w = [Math]::Max(68, [int]$Host.UI.RawUI.WindowSize.Width)
        [int]$h = [Math]::Max(22, [int]$Host.UI.RawUI.WindowSize.Height)
        [int]$cols = [Math]::Min(38, [int](($w - 4) / 2))
        [int]$rows = [Math]::Min(22, $h - 5)
        [int]$boardW  = $cols * 2
        [int]$padLeft = [Math]::Max(2, [int](($w - ($boardW + 2)) / 2))
        [int]$padTop  = [Math]::Max(1, [int](($h - ($rows + 4)) / 2))

        # --- START / MODE SELECT SCREEN ---
        while ($inTitleScreen) {
            [int]$w = [Math]::Max(68, [int]$Host.UI.RawUI.WindowSize.Width)
            [int]$h = [Math]::Max(22, [int]$Host.UI.RawUI.WindowSize.Height)
            [Console]::Write("$esc[2J")

            $curT  = $themes[$themeOrder[$themeIdx]]
            $tHead = $curT.Head
            $tBody = $curT.Body
            $tAcc  = $curT.Accent
            $tWall = $curT.Wall

            [int]$boxW = 66
            [int]$bx   = [Math]::Max(2, [int](($w - $boxW) / 2))
            [int]$by   = [Math]::Max(1, [int](($h - 19) / 2))

            $sbMenu = New-Object System.Text.StringBuilder
            $topBox = "+" + ("-" * ($boxW - 2)) + "+"
            [void]$sbMenu.Append("$esc[$by;${bx}H$tWall$topBox$reset")
            for ($br = 1; $br -le 17; $br++) {
                [void]$sbMenu.Append("$esc[$($by + $br);${bx}H$tWall|$(" " * ($boxW - 2))|$reset")
            }
            [void]$sbMenu.Append("$esc[$($by + 18);${bx}H$tWall$topBox$reset")

            # Logo
            Write-CenteredLine $sbMenu ($by + 1) $w " ____  _   _    _    _  _______ " "$tAcc ____  _   _    _    _  _______ "
            Write-CenteredLine $sbMenu ($by + 2) $w "/ ___|| \ | |  / \  | |/ / ____|" "$tHead/ ___|| \ | |  / \  | |/ / ____|"
            Write-CenteredLine $sbMenu ($by + 3) $w "\___ \|  \| | / _ \ | ' /|  _|  " "$tBody\___ \|  \| | / _ \ | ' /|  _|  "
            Write-CenteredLine $sbMenu ($by + 4) $w " ___) | |\  |/ ___ \| . \| |___ " "$tBody ___) | |\  |/ ___ \| . \| |___ "
            Write-CenteredLine $sbMenu ($by + 5) $w "|____/|_| \_/_/   \_\_|\_\_____|" "$tHead|____/|_| \_/_/   \_\_|\_\_____|"

            # Mode Selector
            $modePlain  = ""
            $modeStyled = ""
            for ($idx = 0; $idx -lt $modeOrder.Count; $idx++) {
                $lbl = $modeLabels[$modeOrder[$idx]]
                if ($idx -eq $modeIdx) {
                    $modePlain  += "[$lbl] "
                    $modeStyled += "$tAcc[$lbl]$reset "
                } else {
                    $modePlain  += " $lbl  "
                    $modeStyled += "$subtext $lbl $reset "
                }
            }
            Write-CenteredLine $sbMenu ($by + 7) $w "SELECT MODE (1-6 / Left-Right)" "$text SELECT MODE $dim(1-6 / Left-Right)"
            Write-CenteredLine $sbMenu ($by + 8) $w $modePlain.TrimEnd() $modeStyled.TrimEnd()

            $modeHint = switch ($modeOrder[$modeIdx]) {
                "classic"   { "Classic walled arena with combo streaks & speed scaling." }
                "wrap"      { "No walls! Pass through any edge to exit the opposite side." }
                "obstacles" { "Weave around stone blocks while chasing high combos." }
                "blitz"     { "60-second time attack! Score as much as you can." }
                "portal"    { "Enter Cyan () or Orange [] wormholes to teleport!" }
                "2p"        { "Local 2-Player Versus: P1 (WASD) vs P2 (Arrow Keys)." }
            }
            Write-CenteredLine $sbMenu ($by + 9) $w $modeHint "$subtext$modeHint"

            # Speed & Theme Row
            $spdPlain  = "Speed [S]: "
            $spdStyled = "$($text)Speed $dim[S]$($text): "
            for ($si = 0; $si -lt $speedOrder.Count; $si++) {
                $slbl = $speedLabels[$speedOrder[$si]]
                if ($si -eq $speedIdx) {
                    $spdPlain  += "[$slbl] "
                    $spdStyled += "$yellow[$slbl]$reset "
                } else {
                    $spdPlain  += "$slbl "
                    $spdStyled += "$dim$slbl$reset "
                }
            }
            $optPlain  = "$spdPlain   Theme [T]: $($curT.Name)"
            $optStyled = "$spdStyled   $($text)Theme $dim[T]$($text): $tHead$($curT.Name)"
            Write-CenteredLine $sbMenu ($by + 11) $w $optPlain $optStyled

            # High Score for Selected Mode
            $bestVal   = $scores[$modeOrder[$modeIdx]]
            $bestLabel = $modeLabels[$modeOrder[$modeIdx]]
            Write-CenteredLine $sbMenu ($by + 12) $w "PERSONAL BEST ($bestLabel): $bestVal" "$($text)PERSONAL BEST ($bestLabel): $yellow$bestVal"

            # Legend & Start Prompt
            $legPlain  = "Items: <> +10   ** +30 Bonus   ~~ Slow-Mo   == Trim Tail"
            $legStyled = "$($subtext)Items: $red<> $($text)+10   $yellow** $($text)+30 Bonus   $sapph~~ $($text)Slow-Mo   $green== $($text)Trim Tail"
            Write-CenteredLine $sbMenu ($by + 14) $w $legPlain $legStyled
            Write-CenteredLine $sbMenu ($by + 16) $w "Press [Enter] or [Space] to Start   [Q] Quit" "$tBody Press [Enter] or [Space] to Start   $dim[Q] Quit"

            [Console]::Write($sbMenu.ToString())

            $mk = [Console]::ReadKey($true)
            switch ($mk.Key) {
                'Q'          { return }
                'Escape'     { return }
                'LeftArrow'  { $modeIdx = ($modeIdx - 1 + $modeOrder.Count) % $modeOrder.Count }
                'A'          { $modeIdx = ($modeIdx - 1 + $modeOrder.Count) % $modeOrder.Count }
                'RightArrow' { $modeIdx = ($modeIdx + 1) % $modeOrder.Count }
                'D'          { $modeIdx = ($modeIdx + 1) % $modeOrder.Count }
                'D1'         { $modeIdx = 0 }
                'D2'         { $modeIdx = 1 }
                'D3'         { $modeIdx = 2 }
                'D4'         { $modeIdx = 3 }
                'D5'         { $modeIdx = 4 }
                'D6'         { $modeIdx = 5 }
                'S'          { $speedIdx = ($speedIdx + 1) % $speedOrder.Count }
                'T'          { $themeIdx = ($themeIdx + 1) % $themeOrder.Count }
                'Enter'      { $inTitleScreen = $false }
                'Spacebar'   { $inTitleScreen = $false }
            }
        }

        [Console]::Write("$esc[2J")
        $activeMode  = $modeOrder[$modeIdx]
        $activeSpeed = $speedOrder[$speedIdx]
        $is2P        = ($activeMode -eq "2p")

        # Initialize Player 1
        $snake = [System.Collections.Generic.List[int]]::new()
        [int]$p1X = if ($is2P) { [int]($cols * 0.28) } else { [int]($cols / 2) }
        [int]$p1Y = if ($is2P) { [int]($rows * 0.35) } else { [int]($rows / 2) }
        $snake.Add(($p1Y * 1000) + $p1X)
        $snake.Add(($p1Y * 1000) + ($p1X - 1))
        $snake.Add(($p1Y * 1000) + ($p1X - 2))
        [int]$dx = 1; [int]$dy = 0
        [int]$score = 0
        [int]$combo = 0
        $lastEatTime = Get-Date

        # Initialize Player 2 (for 2P Versus mode)
        $snake2 = [System.Collections.Generic.List[int]]::new()
        [int]$p2X = [int]($cols * 0.72)
        [int]$p2Y = [int]($rows * 0.65)
        [int]$dx2 = -1; [int]$dy2 = 0
        [int]$score2 = 0
        if ($is2P) {
            $snake2.Add(($p2Y * 1000) + $p2X)
            $snake2.Add(($p2Y * 1000) + ($p2X + 1))
            $snake2.Add(($p2Y * 1000) + ($p2X + 2))
        }

        # Always initialize $obstacles as a non-null HashSet
        $obstacles = [System.Collections.Generic.HashSet[int]]::new()
        if ($activeMode -eq "obstacles") {
            Add-Obstacles $obstacles $cols $rows $p1Y $p1X $rand
        }

        [int]$pA1 = -1; [int]$pA2 = -1; [int]$pB1 = -1; [int]$pB2 = -1
        [int]$food = -1; [int]$bonusFood = -1; [int]$slowItem = -1; [int]$trimItem = -1

        function Get-BlockedSet {
            $blk = [System.Collections.Generic.HashSet[int]]::new()
            foreach ($s in $snake)     { [void]$blk.Add($s) }
            foreach ($s in $snake2)    { [void]$blk.Add($s) }
            foreach ($o in $obstacles) { [void]$blk.Add($o) }
            if ($pA1 -ne -1)       { [void]$blk.Add($pA1) }
            if ($pA2 -ne -1)       { [void]$blk.Add($pA2) }
            if ($pB1 -ne -1)       { [void]$blk.Add($pB1) }
            if ($pB2 -ne -1)       { [void]$blk.Add($pB2) }
            if ($food -ne -1)      { [void]$blk.Add($food) }
            if ($bonusFood -ne -1) { [void]$blk.Add($bonusFood) }
            if ($slowItem -ne -1)  { [void]$blk.Add($slowItem) }
            if ($trimItem -ne -1)  { [void]$blk.Add($trimItem) }
            return ,$blk
        }

        if ($activeMode -eq "portal") {
            $pA1 = New-FreeCoord (Get-BlockedSet) $cols $rows $rand
            $pA2 = New-FreeCoord (Get-BlockedSet) $cols $rows $rand
            $pB1 = New-FreeCoord (Get-BlockedSet) $cols $rows $rand
            $pB2 = New-FreeCoord (Get-BlockedSet) $cols $rows $rand
        }

        $food = New-FreeCoord (Get-BlockedSet) $cols $rows $rand
        [int]$bonusTicks = 0
        [int]$slowTicks  = 0
        [int]$trimTicks  = 0
        $slowUntil    = [DateTime]::MinValue
        $blitzStart   = Get-Date
        $lastLoopTime = Get-Date

        $paused = $false
        $gameOver = $false
        $deathReason = "GAME OVER!"

        while (-not $gameOver) {
            $now = Get-Date
            $dt  = $now - $lastLoopTime
            $lastLoopTime = $now

            if ($paused -and $activeMode -eq "blitz") {
                $blitzStart = $blitzStart.Add($dt)
            }

            $p1Turned = $false
            $p2Turned = $false
            while ([Console]::KeyAvailable) {
                $k = [Console]::ReadKey($true)
                switch ($k.Key) {
                    'Q'          { return }
                    'Escape'     { $inTitleScreen = $true; $gameOver = $true }
                    'Spacebar'   { $paused = -not $paused }
                    'P'          { $paused = -not $paused }
                    'T'          { $themeIdx = ($themeIdx + 1) % $themeOrder.Count }
                    'W'          { if (-not $paused -and -not $p1Turned -and $dy -ne 1)  { $dx = 0; $dy = -1; $p1Turned = $true } }
                    'S'          { if (-not $paused -and -not $p1Turned -and $dy -ne -1) { $dx = 0; $dy = 1;  $p1Turned = $true } }
                    'A'          { if (-not $paused -and -not $p1Turned -and $dx -ne 1)  { $dx = -1; $dy = 0; $p1Turned = $true } }
                    'D'          { if (-not $paused -and -not $p1Turned -and $dx -ne -1) { $dx = 1; $dy = 0;  $p1Turned = $true } }
                    'UpArrow'    {
                        if (-not $paused) {
                            if ($is2P) { if (-not $p2Turned -and $dy2 -ne 1) { $dx2 = 0; $dy2 = -1; $p2Turned = $true } }
                            elseif (-not $p1Turned -and $dy -ne 1) { $dx = 0; $dy = -1; $p1Turned = $true }
                        }
                    }
                    'DownArrow'  {
                        if (-not $paused) {
                            if ($is2P) { if (-not $p2Turned -and $dy2 -ne -1) { $dx2 = 0; $dy2 = 1; $p2Turned = $true } }
                            elseif (-not $p1Turned -and $dy -ne -1) { $dx = 0; $dy = 1; $p1Turned = $true }
                        }
                    }
                    'LeftArrow'  {
                        if (-not $paused) {
                            if ($is2P) { if (-not $p2Turned -and $dx2 -ne 1) { $dx2 = -1; $dy2 = 0; $p2Turned = $true } }
                            elseif (-not $p1Turned -and $dx -ne 1) { $dx = -1; $dy = 0; $p1Turned = $true }
                        }
                    }
                    'RightArrow' {
                        if (-not $paused) {
                            if ($is2P) { if (-not $p2Turned -and $dx2 -ne -1) { $dx2 = 1; $dy2 = 0; $p2Turned = $true } }
                            elseif (-not $p1Turned -and $dx -ne -1) { $dx = 1; $dy = 0; $p1Turned = $true }
                        }
                    }
                }
            }

            if ($inTitleScreen) { break }

            [double]$blitzRemain = 60.0
            if ($activeMode -eq "blitz" -and -not $paused) {
                $blitzRemain = [Math]::Max(0.0, 60.0 - ($now - $blitzStart).TotalSeconds)
                if ($blitzRemain -le 0.0) {
                    $gameOver = $true
                    $deathReason = "TIME'S UP!"
                }
            }

            if (-not $paused -and -not $gameOver) {
                [int]$curHead = $snake[0]
                [int]$hx = $curHead % 1000
                [int]$hy = [int][Math]::Floor($curHead / 1000)
                [int]$nx = $hx + $dx
                [int]$ny = $hy + $dy

                if ($activeMode -eq "wrap") {
                    $nx = (($nx % $cols) + $cols) % $cols
                    $ny = (($ny % $rows) + $rows) % $rows
                } elseif ($nx -lt 0 -or $nx -ge $cols -or $ny -lt 0 -or $ny -ge $rows) {
                    $gameOver = $true
                    $deathReason = if ($is2P) { "P2 WINS! (P1 HIT WALL)" } else { "HIT WALL!" }
                }

                if (-not $gameOver -and $activeMode -eq "portal") {
                    [int]$cand = ($ny * 1000) + $nx
                    if ($cand -eq $pA1)     { $nx = $pA2 % 1000; $ny = [int][Math]::Floor($pA2 / 1000) }
                    elseif ($cand -eq $pA2) { $nx = $pA1 % 1000; $ny = [int][Math]::Floor($pA1 / 1000) }
                    elseif ($cand -eq $pB1) { $nx = $pB2 % 1000; $ny = [int][Math]::Floor($pB2 / 1000) }
                    elseif ($cand -eq $pB2) { $nx = $pB1 % 1000; $ny = [int][Math]::Floor($pB1 / 1000) }
                }

                [int]$nx2 = -1; [int]$ny2 = -1
                if ($is2P -and -not $gameOver) {
                    [int]$h2 = $snake2[0]
                    $nx2 = ($h2 % 1000) + $dx2
                    $ny2 = [int][Math]::Floor($h2 / 1000) + $dy2
                    if ($nx2 -lt 0 -or $nx2 -ge $cols -or $ny2 -lt 0 -or $ny2 -ge $rows) {
                        $gameOver = $true
                        $deathReason = "P1 WINS! (P2 HIT WALL)"
                    }
                }

                if (-not $gameOver) {
                    [int]$nextPacked = ($ny * 1000) + $nx
                    if ($obstacles.Contains($nextPacked)) {
                        $gameOver = $true
                        $deathReason = "HIT OBSTACLE!"
                    } else {
                        for ($si = 0; $si -lt ($snake.Count - 1); $si++) {
                            if ($snake[$si] -eq $nextPacked) {
                                $gameOver = $true
                                $deathReason = if ($is2P) { "P2 WINS! (P1 SELF-HIT)" } else { "BIT YOURSELF!" }
                                break
                            }
                        }
                    }

                    if (-not $gameOver -and $is2P) {
                        [int]$nextPacked2 = ($ny2 * 1000) + $nx2
                        if ($nextPacked -eq $nextPacked2) {
                            $gameOver = $true
                            $deathReason = "HEAD-ON DRAW!"
                        } else {
                            foreach ($seg2 in $snake2) {
                                if ($seg2 -eq $nextPacked) { $gameOver = $true; $deathReason = "P2 WINS! (P1 CRASHED)"; break }
                            }
                            if (-not $gameOver) {
                                for ($si2 = 0; $si2 -lt ($snake2.Count - 1); $si2++) {
                                    if ($snake2[$si2] -eq $nextPacked2) { $gameOver = $true; $deathReason = "P1 WINS! (P2 SELF-HIT)"; break }
                                }
                            }
                            if (-not $gameOver) {
                                foreach ($seg1 in $snake) {
                                    if ($seg1 -eq $nextPacked2) { $gameOver = $true; $deathReason = "P1 WINS! (P2 CRASHED)"; break }
                                }
                            }
                        }
                    }
                }

                if (-not $gameOver) {
                    [int]$nextPacked = ($ny * 1000) + $nx
                    $snake.Insert(0, $nextPacked)
                    $p1Ate = $false

                    if ($nextPacked -eq $food) {
                        $p1Ate = $true
                        if (($now - $lastEatTime).TotalSeconds -le 4.5) { $combo++ } else { $combo = 1 }
                        $lastEatTime = $now
                        $score += 10 + ([Math]::Min(5, $combo - 1) * 5)
                        $food = New-FreeCoord (Get-BlockedSet) $cols $rows $rand

                        if ($bonusFood -eq -1 -and $rand.NextDouble() -lt 0.30) {
                            $bonusFood = New-FreeCoord (Get-BlockedSet) $cols $rows $rand
                            $bonusTicks = 55
                        }
                        if ($slowItem -eq -1 -and -not $is2P -and $score -ge 50 -and $rand.NextDouble() -lt 0.22) {
                            $slowItem = New-FreeCoord (Get-BlockedSet) $cols $rows $rand
                            $slowTicks = 60
                        }
                        if ($trimItem -eq -1 -and $snake.Count -ge 10 -and $rand.NextDouble() -lt 0.25) {
                            $trimItem = New-FreeCoord (Get-BlockedSet) $cols $rows $rand
                            $trimTicks = 60
                        }
                    }

                    if ($bonusFood -ne -1 -and $nextPacked -eq $bonusFood) {
                        $score += 30; $bonusFood = -1; $bonusTicks = 0
                    }
                    if ($slowItem -ne -1 -and $nextPacked -eq $slowItem) {
                        $slowUntil = $now.AddSeconds(5); $slowItem = -1; $slowTicks = 0
                    }
                    if ($trimItem -ne -1 -and $nextPacked -eq $trimItem) {
                        $score += 15; $trimItem = -1; $trimTicks = 0
                        for ($tr = 0; $tr -lt 3 -and $snake.Count -gt 3; $tr++) {
                            $snake.RemoveAt($snake.Count - 1)
                        }
                    }

                    if (-not $p1Ate) { $snake.RemoveAt($snake.Count - 1) }

                    if ($is2P) {
                        [int]$nextPacked2 = ($ny2 * 1000) + $nx2
                        $snake2.Insert(0, $nextPacked2)
                        $p2Ate = $false
                        if ($nextPacked2 -eq $food) {
                            $p2Ate = $true
                            $score2 += 10
                            $food = New-FreeCoord (Get-BlockedSet) $cols $rows $rand
                        }
                        if ($bonusFood -ne -1 -and $nextPacked2 -eq $bonusFood) {
                            $score2 += 30; $bonusFood = -1; $bonusTicks = 0
                        }
                        if ($trimItem -ne -1 -and $nextPacked2 -eq $trimItem) {
                            $score2 += 15; $trimItem = -1; $trimTicks = 0
                            for ($tr = 0; $tr -lt 3 -and $snake2.Count -gt 3; $tr++) {
                                $snake2.RemoveAt($snake2.Count - 1)
                            }
                        }
                        if (-not $p2Ate) { $snake2.RemoveAt($snake2.Count - 1) }
                    }

                    if ($bonusFood -ne -1) { $bonusTicks--; if ($bonusTicks -le 0) { $bonusFood = -1 } }
                    if ($slowItem -ne -1)  { $slowTicks--;  if ($slowTicks  -le 0) { $slowItem  = -1 } }
                    if ($trimItem -ne -1)  { $trimTicks--;  if ($trimTicks  -le 0) { $trimItem  = -1 } }

                    [int]$bestCheck = if ($is2P) { [Math]::Max($score, $score2) } else { $score }
                    if ($bestCheck -gt $scores[$activeMode]) {
                        $scores[$activeMode] = $bestCheck
                        Save-HighScores $scores $hsFile
                    }
                }
            }

            # Render Arena
            $curT  = $themes[$themeOrder[$themeIdx]]
            $cHead = $curT.Head
            $cBody = $curT.Body
            $cAcc  = $curT.Accent
            $cWall = $curT.Wall

            [int]$headPacked = $snake[0]
            $bodySet = [System.Collections.Generic.HashSet[int]]::new()
            for ($si = 1; $si -lt $snake.Count; $si++) { [void]$bodySet.Add($snake[$si]) }

            [int]$headPacked2 = if ($is2P -and $snake2.Count -gt 0) { $snake2[0] } else { -1 }
            $bodySet2 = [System.Collections.Generic.HashSet[int]]::new()
            if ($is2P) {
                for ($si2 = 1; $si2 -lt $snake2.Count; $si2++) { [void]$bodySet2.Add($snake2[$si2]) }
            }

            $sb = New-Object System.Text.StringBuilder
            $mLabel = $modeLabels[$activeMode]
            if ($is2P) {
                $pauseStr = if ($paused) { "  $yellow[PAUSED]" } else { "" }
                [void]$sb.Append("$esc[$padTop;${padLeft}H$esc[2K$cAcc$mLabel  $cBody P1(WASD): $score  $peach P2(Arrows): $score2  $($text)Best: $yellow$($scores[$activeMode])$pauseStr$reset")
            } else {
                $comboStr = if ($combo -gt 1) { " $cAcc(x$combo)" } else { "" }
                $blitzStr = if ($activeMode -eq "blitz") { "  $sapph Time: $($blitzRemain.ToString('0.0'))s" } else { "" }
                $slowStr  = if ($now -lt $slowUntil) { "  $sapph[SLOW]" } else { "" }
                $pauseStr = if ($paused) { "  $yellow[PAUSED]" } else { "" }
                [void]$sb.Append("$esc[$padTop;${padLeft}H$esc[2K$cAcc$mLabel  $($text)Score: $cBody$score$comboStr  $($text)Best: $yellow$($scores[$activeMode])$blitzStr$slowStr$pauseStr$reset")
            }

            $hWallChar = if ($activeMode -eq "wrap") { "." } else { "-" }
            $vWallChar = if ($activeMode -eq "wrap") { ":" } else { "|" }
            $topBorder = "+" + ($hWallChar * $boardW) + "+"
            [void]$sb.Append("$esc[$($padTop + 1);${padLeft}H$cWall$topBorder$reset")

            for ($r = 0; $r -lt $rows; $r++) {
                [int]$screenRow = $padTop + 2 + $r
                [void]$sb.Append("$esc[$screenRow;${padLeft}H$cWall$vWallChar$reset")
                [int]$rowBase = $r * 1000
                for ($c = 0; $c -lt $cols; $c++) {
                    [int]$cellPacked = $rowBase + $c
                    if ($cellPacked -eq $headPacked) {
                        [void]$sb.Append("$cHead" + [char]0x2588 + [char]0x2588)
                    } elseif ($is2P -and $cellPacked -eq $headPacked2) {
                        [void]$sb.Append("$yellow" + [char]0x2588 + [char]0x2588)
                    } elseif ($cellPacked -eq $food) {
                        [void]$sb.Append("$red<>")
                    } elseif ($cellPacked -eq $bonusFood) {
                        $bGlyph = if (($bonusTicks % 2) -eq 0) { "**" } else { "++" }
                        [void]$sb.Append("$yellow$bGlyph")
                    } elseif ($cellPacked -eq $slowItem) {
                        [void]$sb.Append("$sapph~~")
                    } elseif ($cellPacked -eq $trimItem) {
                        [void]$sb.Append("$green==")
                    } elseif ($cellPacked -eq $pA1 -or $cellPacked -eq $pA2) {
                        [void]$sb.Append("$sapph()")
                    } elseif ($cellPacked -eq $pB1 -or $cellPacked -eq $pB2) {
                        [void]$sb.Append("$peach[]")
                    } elseif ($obstacles.Contains($cellPacked)) {
                        [void]$sb.Append("$cWall" + [char]0x2592 + [char]0x2592)
                    } elseif ($bodySet.Contains($cellPacked)) {
                        [void]$sb.Append("$cBody" + [char]0x2593 + [char]0x2593)
                    } elseif ($is2P -and $bodySet2.Contains($cellPacked)) {
                        [void]$sb.Append("$peach" + [char]0x2593 + [char]0x2593)
                    } else {
                        [void]$sb.Append("  ")
                    }
                }
                [void]$sb.Append("$cWall$vWallChar$reset")
            }

            [int]$botRow = $padTop + 2 + $rows
            [void]$sb.Append("$esc[$botRow;${padLeft}H$cWall$topBorder$reset")
            $ctrlHint = if ($is2P) { "[P1: WASD] [P2: Arrows]  [Space] Pause  [T] Theme  [Esc] Menu  [Q] Quit" } else { "[Arrows/WASD] Move  [Space] Pause  [T] Theme  [Esc] Menu  [Q] Quit" }
            [void]$sb.Append("$esc[$($botRow + 1);${padLeft}H$esc[2K$dim $ctrlHint$reset")
            [Console]::Write($sb.ToString())

            [int]$startMs   = $speedBaseMs[$activeSpeed]
            [int]$baseSpeed = [Math]::Max(38, $startMs - [int]($score / 7))
            [int]$sleepMs   = if ($now -lt $slowUntil) { [int]($baseSpeed * 1.65) } else { $baseSpeed }
            Start-Sleep -Milliseconds $sleepMs
        }

        if (-not $inTitleScreen) {
            [int]$msgRow = $padTop + 2 + [int]($rows / 2)
            [int]$bannerW = $deathReason.Length + 26
            [int]$msgCol = $padLeft + [Math]::Max(2, [int](($boardW - $bannerW) / 2))
            [Console]::Write("$esc[$msgRow;${msgCol}H$red $deathReason $($text)[R] Retry [M] Menu [Q] Quit $reset")
            while ($true) {
                $gk = [Console]::ReadKey($true)
                if ($gk.Key -eq 'Q') { return }
                if ($gk.Key -eq 'M' -or $gk.Key -eq 'Escape') { $inTitleScreen = $true; break }
                if ($gk.Key -eq 'R' -or $gk.Key -eq 'Enter' -or $gk.Key -eq 'Spacebar') { break }
            }
        }
    }
} finally {
    [Console]::Write("$esc[2J$esc[H$esc[?25h")
}
