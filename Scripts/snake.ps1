param(
    [ValidateSet("classic", "wrap", "obstacles", "blitz", "portal", "fever", "zen", "2p")]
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

$modeOrder = @("classic", "wrap", "obstacles", "blitz", "portal", "fever", "zen", "2p")
$modeLabels = @{
    "classic" = "CLASSIC"; "wrap" = "WRAP"; "obstacles" = "OBSTACLES"; "blitz" = "BLITZ 60s"
    "portal" = "PORTALS"; "fever" = "FEVER"; "zen" = "ZEN"; "2p" = "2P VERSUS"
}

$scores = @{}
foreach ($m in $modeOrder) { $scores[$m] = 0 }
if (Test-Path $hsFile) {
    try {
        $loaded = Get-Content $hsFile -Raw | ConvertFrom-Json
        foreach ($m in $modeOrder) { if ($null -ne $loaded.$m) { $scores[$m] = [int]$loaded.$m } }
    } catch {}
}

function Save-HighScores($scMap, [string]$path) {
    try { [pscustomobject]$scMap | ConvertTo-Json | Set-Content $path -Encoding UTF8 } catch {}
}

$modeIdx     = [Math]::Max(0, [Array]::IndexOf($modeOrder, $Mode))
$speedOrder  = @("chill", "normal", "hyper")
$speedLabels = @{ "chill" = "CHILL"; "normal" = "NORMAL"; "hyper" = "HYPER" }
$speedBaseMs = @{ "chill" = 140; "normal" = 108; "hyper" = 78 }
$speedMinMs  = @{ "chill" = 78;  "normal" = 54;  "hyper" = 40 }
$speedIdx    = [Math]::Max(0, [Array]::IndexOf($speedOrder, $Speed))

$themeOrder = @("emerald", "cyber", "sunset", "lavender")
$themes = @{
    "emerald"  = @{ Name = "Emerald";  Head = "$esc[38;2;148;226;213m"; Body = "$esc[38;2;166;227;161m"; Accent = "$esc[38;2;203;166;247m"; Wall = "$esc[38;2;108;112;134m" }
    "cyber"    = @{ Name = "Cyber";    Head = "$esc[38;2;116;199;236m"; Body = "$esc[38;2;245;194;231m"; Accent = "$esc[38;2;249;226;175m"; Wall = "$esc[38;2;137;180;250m" }
    "sunset"   = @{ Name = "Sunset";   Head = "$esc[38;2;249;226;175m"; Body = "$esc[38;2;250;179;135m"; Accent = "$esc[38;2;243;139;168m"; Wall = "$esc[38;2;235;160;172m" }
    "lavender" = @{ Name = "Lavender"; Head = "$esc[38;2;245;224;220m"; Body = "$esc[38;2;180;190;254m"; Accent = "$esc[38;2;203;166;247m"; Wall = "$esc[38;2;147;153;178m" }
}
$themeIdx = [Math]::Max(0, [Array]::IndexOf($themeOrder, $Theme))

$red = "$esc[38;2;243;139;168m"; $yellow = "$esc[38;2;249;226;175m"; $sapph = "$esc[38;2;116;199;236m"
$peach = "$esc[38;2;250;179;135m"; $green = "$esc[38;2;166;227;161m"; $text = "$esc[38;2;205;214;244m"
$subtext = "$esc[38;2;166;173;200m"; $dim = "$esc[38;2;88;91;112m"

function New-FreeCoord([System.Collections.Generic.HashSet[int]]$blocked, [int]$cMax, [int]$rMax, [System.Random]$rng) {
    for ($a = 0; $a -lt 1000; $a++) {
        [int]$pk = ($rng.Next(0, $rMax) * 1000) + $rng.Next(0, $cMax)
        if ($null -eq $blocked -or (-not $blocked.Contains($pk))) { return $pk }
    }
    return -1
}

function Write-CenteredLine([System.Text.StringBuilder]$sb, [int]$row, [int]$winW, [string]$plain, [string]$styled) {
    [int]$col = [Math]::Max(2, [int](($winW - $plain.Length) / 2))
    [void]$sb.Append("$esc[$row;${col}H$styled$reset")
}

[Console]::Write("$esc[?25l$esc[2J")
try {
    $inTitleScreen = $true
    while ($true) {
        [int]$w = [Math]::Max(72, [int]$Host.UI.RawUI.WindowSize.Width)
        [int]$h = [Math]::Max(22, [int]$Host.UI.RawUI.WindowSize.Height)
        [int]$cols = [Math]::Min(38, [int](($w - 4) / 2))
        [int]$rows = [Math]::Min(22, $h - 5)
        [int]$boardW  = $cols * 2
        [int]$padLeft = [Math]::Max(2, [int](($w - ($boardW + 2)) / 2))
        [int]$padTop  = [Math]::Max(1, [int](($h - ($rows + 4)) / 2))

        while ($inTitleScreen) {
            [Console]::Write("$esc[2J")
            $curT = $themes[$themeOrder[$themeIdx]]
            $tHead = $curT.Head; $tBody = $curT.Body; $tAcc = $curT.Accent; $tWall = $curT.Wall

            [int]$boxW = 70
            [int]$bx = [Math]::Max(2, [int](($w - $boxW) / 2))
            [int]$by = [Math]::Max(1, [int](($h - 19) / 2))

            $sbM = New-Object System.Text.StringBuilder
            $topBox = "+" + ("-" * ($boxW - 2)) + "+"
            [void]$sbM.Append("$esc[$by;${bx}H$tWall$topBox$reset")
            for ($br = 1; $br -le 17; $br++) { [void]$sbM.Append("$esc[$($by + $br);${bx}H$tWall|$(" " * ($boxW - 2))|$reset") }
            [void]$sbM.Append("$esc[$($by + 18);${bx}H$tWall$topBox$reset")

            Write-CenteredLine $sbM ($by + 1) $w " ____  _   _    _    _  _______ " "$tAcc ____  _   _    _    _  _______ "
            Write-CenteredLine $sbM ($by + 2) $w "/ ___|| \ | |  / \  | |/ / ____|" "$tHead/ ___|| \ | |  / \  | |/ / ____|"
            Write-CenteredLine $sbM ($by + 3) $w "\___ \|  \| | / _ \ | ' /|  _|  " "$tBody\___ \|  \| | / _ \ | ' /|  _|  "
            Write-CenteredLine $sbM ($by + 4) $w " ___) | |\  |/ ___ \| . \| |___ " "$tBody ___) | |\  |/ ___ \| . \| |___ "
            Write-CenteredLine $sbM ($by + 5) $w "|____/|_| \_/_/   \_\_|\_\_____|" "$tHead|____/|_| \_/_/   \_\_|\_\_____|"

            $mPlain = ""; $mStyled = ""
            for ($idx = 0; $idx -lt $modeOrder.Count; $idx++) {
                $lbl = $modeLabels[$modeOrder[$idx]]
                if ($idx -eq $modeIdx) { $mPlain += "[$lbl] "; $mStyled += "$tAcc[$lbl]$reset " }
                else { $mPlain += "$lbl "; $mStyled += "$dim$lbl$reset " }
            }
            Write-CenteredLine $sbM ($by + 7) $w "SELECT MODE (Left/Right)" "$text SELECT MODE $dim(Left/Right)"
            Write-CenteredLine $sbM ($by + 8) $w $mPlain.TrimEnd() $mStyled.TrimEnd()

            $modeHint = switch ($modeOrder[$modeIdx]) {
                "classic"   { "Classic arena with smooth exponential speed scaling." }
                "wrap"      { "No walls! Wrap around any edge seamlessly." }
                "obstacles" { "Weave around stone blocks while chasing combos." }
                "blitz"     { "60-second time attack! Score as much as you can." }
                "portal"    { "Enter Cyan () or Orange [] wormholes to teleport!" }
                "fever"     { "3 apples on screen at once - chain huge combos!" }
                "zen"       { "No death! Walls wrap & biting yourself just trims your tail." }
                "2p"        { "Local 2P Versus: P1 (WASD) vs P2 (Arrow Keys)." }
            }
            Write-CenteredLine $sbM ($by + 9) $w $modeHint "$subtext$modeHint"

            $sLbl = $speedLabels[$speedOrder[$speedIdx]]
            Write-CenteredLine $sbM ($by + 11) $w "Speed [S]: $sLbl   |   Theme [T]: $($curT.Name)" "$($text)Speed $dim[S]$($text): $yellow$sLbl$($text)   |   Theme $dim[T]$($text): $tHead$($curT.Name)"
            Write-CenteredLine $sbM ($by + 12) $w "PERSONAL BEST ($($modeLabels[$modeOrder[$modeIdx]])): $($scores[$modeOrder[$modeIdx]])" "$($text)PERSONAL BEST ($($modeLabels[$modeOrder[$modeIdx]])): $yellow$($scores[$modeOrder[$modeIdx]])"
            Write-CenteredLine $sbM ($by + 14) $w "Items: <> +10   ** +30 Bonus   ~~ Slow-Mo   == Trim Tail" "$($subtext)Items: $red<> $($text)+10   $yellow** $($text)+30   $sapph~~ $($text)Slow-Mo   $green== $($text)Trim"
            Write-CenteredLine $sbM ($by + 16) $w "Press [Enter] or [Space] to Start   [Q] Quit" "$tBody Press [Enter] or [Space] to Start   $dim[Q] Quit"

            [Console]::Write($sbM.ToString())
            $mk = [Console]::ReadKey($true)
            switch ($mk.Key) {
                'Q'          { return }
                'Escape'     { return }
                'LeftArrow'  { $modeIdx = ($modeIdx - 1 + $modeOrder.Count) % $modeOrder.Count }
                'A'          { $modeIdx = ($modeIdx - 1 + $modeOrder.Count) % $modeOrder.Count }
                'RightArrow' { $modeIdx = ($modeIdx + 1) % $modeOrder.Count }
                'D'          { $modeIdx = ($modeIdx + 1) % $modeOrder.Count }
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
        $isZen       = ($activeMode -eq "zen")
        $isWrap      = ($activeMode -eq "wrap" -or $isZen)

        $snake = [System.Collections.Generic.List[int]]::new()
        [int]$p1X = if ($is2P) { [int]($cols * 0.28) } else { [int]($cols / 2) }
        [int]$p1Y = if ($is2P) { [int]($rows * 0.35) } else { [int]($rows / 2) }
        $snake.Add(($p1Y * 1000) + $p1X); $snake.Add(($p1Y * 1000) + ($p1X - 1)); $snake.Add(($p1Y * 1000) + ($p1X - 2))
        [int]$dx = 1; [int]$dy = 0; [int]$score = 0; [int]$combo = 0; $lastEatTime = Get-Date
        $p1Queue = [System.Collections.Generic.Queue[int[]]]::new()

        $snake2 = [System.Collections.Generic.List[int]]::new()
        [int]$p2X = [int]($cols * 0.72); [int]$p2Y = [int]($rows * 0.65); [int]$dx2 = -1; [int]$dy2 = 0; [int]$score2 = 0
        $p2Queue = [System.Collections.Generic.Queue[int[]]]::new()
        if ($is2P) {
            $snake2.Add(($p2Y * 1000) + $p2X); $snake2.Add(($p2Y * 1000) + ($p2X + 1)); $snake2.Add(($p2Y * 1000) + ($p2X + 2))
        }

        $obstacles = [System.Collections.Generic.HashSet[int]]::new()
        if ($activeMode -eq "obstacles") {
            [int]$target = [Math]::Max(8, [int](($cols * $rows) * 0.045))
            for ($i = 0; $i -lt 500 -and $obstacles.Count -lt $target; $i++) {
                [int]$ox = $rand.Next(1, $cols - 1); [int]$oy = $rand.Next(1, $rows - 1)
                if ([Math]::Abs($oy - $p1Y) -le 1 -and [Math]::Abs($ox - $p1X) -le 7) { continue }
                [void]$obstacles.Add(($oy * 1000) + $ox)
            }
        }

        [int]$pA1 = -1; [int]$pA2 = -1; [int]$pB1 = -1; [int]$pB2 = -1
        $foods = [System.Collections.Generic.HashSet[int]]::new()
        [int]$bonusFood = -1; [int]$slowItem = -1; [int]$trimItem = -1

        function Get-BlockedSet {
            $blk = [System.Collections.Generic.HashSet[int]]::new()
            foreach ($s in $snake)     { [void]$blk.Add($s) }
            foreach ($s in $snake2)    { [void]$blk.Add($s) }
            foreach ($o in $obstacles) { [void]$blk.Add($o) }
            foreach ($f in $foods)     { [void]$blk.Add($f) }
            foreach ($x in @($pA1,$pA2,$pB1,$pB2,$bonusFood,$slowItem,$trimItem)) { if ($x -ne -1) { [void]$blk.Add($x) } }
            return ,$blk
        }

        if ($activeMode -eq "portal") {
            $pA1 = New-FreeCoord (Get-BlockedSet) $cols $rows $rand; $pA2 = New-FreeCoord (Get-BlockedSet) $cols $rows $rand
            $pB1 = New-FreeCoord (Get-BlockedSet) $cols $rows $rand; $pB2 = New-FreeCoord (Get-BlockedSet) $cols $rows $rand
        }

        [int]$foodTarget = if ($activeMode -eq "fever") { 3 } else { 1 }
        while ($foods.Count -lt $foodTarget) { $nf = New-FreeCoord (Get-BlockedSet) $cols $rows $rand; if ($nf -ne -1) { [void]$foods.Add($nf) } }

        [int]$bonusTicks = 0; [int]$slowTicks = 0; [int]$trimTicks = 0
        $slowUntil = [DateTime]::MinValue; $blitzStart = Get-Date; $lastLoopTime = Get-Date
        $paused = $false; $gameOver = $false; $deathReason = "GAME OVER!"

        function Enqueue-Dir($q, [int]$curDX, [int]$curDY, [int]$newDX, [int]$newDY) {
            if ($q.Count -ge 2) { return }
            $refDX = $curDX; $refDY = $curDY
            if ($q.Count -eq 1) { $arr = $q.ToArray(); $refDX = $arr[0][0]; $refDY = $arr[0][1] }
            if (($newDX + $refDX) -ne 0 -or ($newDY + $refDY) -ne 0) { $q.Enqueue([int[]]@($newDX, $newDY)) }
        }

        while (-not $gameOver) {
            $now = Get-Date; $dt = $now - $lastLoopTime; $lastLoopTime = $now
            if ($paused -and $activeMode -eq "blitz") { $blitzStart = $blitzStart.Add($dt) }

            while ([Console]::KeyAvailable) {
                $k = [Console]::ReadKey($true)
                switch ($k.Key) {
                    'Q'          { return }
                    'Escape'     { $inTitleScreen = $true; $gameOver = $true }
                    'Spacebar'   { $paused = -not $paused }
                    'P'          { $paused = -not $paused }
                    'T'          { $themeIdx = ($themeIdx + 1) % $themeOrder.Count }
                    'W'          { if (-not $paused) { Enqueue-Dir $p1Queue $dx $dy 0 -1 } }
                    'S'          { if (-not $paused) { Enqueue-Dir $p1Queue $dx $dy 0 1 } }
                    'A'          { if (-not $paused) { Enqueue-Dir $p1Queue $dx $dy -1 0 } }
                    'D'          { if (-not $paused) { Enqueue-Dir $p1Queue $dx $dy 1 0 } }
                    'UpArrow'    { if (-not $paused) { if ($is2P) { Enqueue-Dir $p2Queue $dx2 $dy2 0 -1 } else { Enqueue-Dir $p1Queue $dx $dy 0 -1 } } }
                    'DownArrow'  { if (-not $paused) { if ($is2P) { Enqueue-Dir $p2Queue $dx2 $dy2 0 1 }  else { Enqueue-Dir $p1Queue $dx $dy 0 1 } } }
                    'LeftArrow'  { if (-not $paused) { if ($is2P) { Enqueue-Dir $p2Queue $dx2 $dy2 -1 0 } else { Enqueue-Dir $p1Queue $dx $dy -1 0 } } }
                    'RightArrow' { if (-not $paused) { if ($is2P) { Enqueue-Dir $p2Queue $dx2 $dy2 1 0 }  else { Enqueue-Dir $p1Queue $dx $dy 1 0 } } }
                }
            }
            if ($inTitleScreen) { break }

            [double]$blitzRemain = 60.0
            if ($activeMode -eq "blitz" -and -not $paused) {
                $blitzRemain = [Math]::Max(0.0, 60.0 - ($now - $blitzStart).TotalSeconds)
                if ($blitzRemain -le 0.0) { $gameOver = $true; $deathReason = "TIME'S UP!" }
            }

            if (-not $paused -and -not $gameOver) {
                if ($p1Queue.Count -gt 0) { $nd = $p1Queue.Dequeue(); $dx = $nd[0]; $dy = $nd[1] }
                if ($is2P -and $p2Queue.Count -gt 0) { $nd2 = $p2Queue.Dequeue(); $dx2 = $nd2[0]; $dy2 = $nd2[1] }

                [int]$hx = $snake[0] % 1000; [int]$hy = [int][Math]::Floor($snake[0] / 1000)
                [int]$nx = $hx + $dx; [int]$ny = $hy + $dy

                if ($isWrap) { $nx = (($nx % $cols) + $cols) % $cols; $ny = (($ny % $rows) + $rows) % $rows }
                elseif ($nx -lt 0 -or $nx -ge $cols -or $ny -lt 0 -or $ny -ge $rows) {
                    $gameOver = $true; $deathReason = if ($is2P) { "P2 WINS! (P1 HIT WALL)" } else { "HIT WALL!" }
                }

                if (-not $gameOver -and $activeMode -eq "portal") {
                    [int]$cand = ($ny * 1000) + $nx
                    if ($cand -eq $pA1) { $nx = $pA2 % 1000; $ny = [int][Math]::Floor($pA2 / 1000) }
                    elseif ($cand -eq $pA2) { $nx = $pA1 % 1000; $ny = [int][Math]::Floor($pA1 / 1000) }
                    elseif ($cand -eq $pB1) { $nx = $pB2 % 1000; $ny = [int][Math]::Floor($pB2 / 1000) }
                    elseif ($cand -eq $pB2) { $nx = $pB1 % 1000; $ny = [int][Math]::Floor($pB1 / 1000) }
                }

                [int]$nx2 = -1; [int]$ny2 = -1
                if ($is2P -and -not $gameOver) {
                    $nx2 = ($snake2[0] % 1000) + $dx2; $ny2 = [int][Math]::Floor($snake2[0] / 1000) + $dy2
                    if ($nx2 -lt 0 -or $nx2 -ge $cols -or $ny2 -lt 0 -or $ny2 -ge $rows) { $gameOver = $true; $deathReason = "P1 WINS! (P2 HIT WALL)" }
                }

                if (-not $gameOver) {
                    [int]$nextPacked = ($ny * 1000) + $nx
                    if ($obstacles.Contains($nextPacked)) { $gameOver = $true; $deathReason = "HIT OBSTACLE!" }
                    else {
                        for ($si = 0; $si -lt ($snake.Count - 1); $si++) {
                            if ($snake[$si] -eq $nextPacked) {
                                if ($isZen) {
                                    $snake.RemoveRange($si, $snake.Count - $si); $combo = 0; break
                                } else {
                                    $gameOver = $true; $deathReason = if ($is2P) { "P2 WINS! (P1 SELF-HIT)" } else { "BIT YOURSELF!" }; break
                                }
                            }
                        }
                    }

                    if (-not $gameOver -and $is2P) {
                        [int]$nextPacked2 = ($ny2 * 1000) + $nx2
                        if ($nextPacked -eq $nextPacked2) { $gameOver = $true; $deathReason = "HEAD-ON DRAW!" }
                        else {
                            foreach ($seg2 in $snake2) { if ($seg2 -eq $nextPacked) { $gameOver = $true; $deathReason = "P2 WINS!"; break } }
                            if (-not $gameOver) { for ($si2 = 0; $si2 -lt ($snake2.Count - 1); $si2++) { if ($snake2[$si2] -eq $nextPacked2) { $gameOver = $true; $deathReason = "P1 WINS!"; break } } }
                            if (-not $gameOver) { foreach ($seg1 in $snake) { if ($seg1 -eq $nextPacked2) { $gameOver = $true; $deathReason = "P1 WINS!"; break } } }
                        }
                    }
                }

                if (-not $gameOver) {
                    [int]$nextPacked = ($ny * 1000) + $nx
                    $snake.Insert(0, $nextPacked)
                    $p1Ate = $false
                    if ($foods.Contains($nextPacked)) {
                        $p1Ate = $true; [void]$foods.Remove($nextPacked)
                        if (($now - $lastEatTime).TotalSeconds -le 4.5) { $combo++ } else { $combo = 1 }
                        $lastEatTime = $now
                        $score += 10 + ([Math]::Min(5, $combo - 1) * 5)
                        $nf = New-FreeCoord (Get-BlockedSet) $cols $rows $rand; if ($nf -ne -1) { [void]$foods.Add($nf) }
                        if ($bonusFood -eq -1 -and $rand.NextDouble() -lt 0.28) { $bonusFood = New-FreeCoord (Get-BlockedSet) $cols $rows $rand; $bonusTicks = 55 }
                        if ($slowItem -eq -1 -and -not $is2P -and $score -ge 50 -and $rand.NextDouble() -lt 0.22) { $slowItem = New-FreeCoord (Get-BlockedSet) $cols $rows $rand; $slowTicks = 60 }
                        if ($trimItem -eq -1 -and $snake.Count -ge 10 -and $rand.NextDouble() -lt 0.25) { $trimItem = New-FreeCoord (Get-BlockedSet) $cols $rows $rand; $trimTicks = 60 }
                    }
                    if ($bonusFood -ne -1 -and $nextPacked -eq $bonusFood) { $score += 30; $bonusFood = -1 }
                    if ($slowItem -ne -1 -and $nextPacked -eq $slowItem) { $slowUntil = $now.AddSeconds(5); $slowItem = -1 }
                    if ($trimItem -ne -1 -and $nextPacked -eq $trimItem) {
                        $score += 15; $trimItem = -1
                        for ($tr = 0; $tr -lt 3 -and $snake.Count -gt 3; $tr++) { $snake.RemoveAt($snake.Count - 1) }
                    }
                    if (-not $p1Ate) { $snake.RemoveAt($snake.Count - 1) }

                    if ($is2P) {
                        [int]$nextPacked2 = ($ny2 * 1000) + $nx2
                        $snake2.Insert(0, $nextPacked2); $p2Ate = $false
                        if ($foods.Contains($nextPacked2)) { $p2Ate = $true; [void]$foods.Remove($nextPacked2); $score2 += 10; $nf = New-FreeCoord (Get-BlockedSet) $cols $rows $rand; if ($nf -ne -1) { [void]$foods.Add($nf) } }
                        if ($bonusFood -ne -1 -and $nextPacked2 -eq $bonusFood) { $score2 += 30; $bonusFood = -1 }
                        if ($trimItem -ne -1 -and $nextPacked2 -eq $trimItem) { $score2 += 15; $trimItem = -1; for ($tr = 0; $tr -lt 3 -and $snake2.Count -gt 3; $tr++) { $snake2.RemoveAt($snake2.Count - 1) } }
                        if (-not $p2Ate) { $snake2.RemoveAt($snake2.Count - 1) }
                    }

                    if ($bonusFood -ne -1) { $bonusTicks--; if ($bonusTicks -le 0) { $bonusFood = -1 } }
                    if ($slowItem -ne -1)  { $slowTicks--;  if ($slowTicks  -le 0) { $slowItem  = -1 } }
                    if ($trimItem -ne -1)  { $trimTicks--;  if ($trimTicks  -le 0) { $trimItem  = -1 } }

                    [int]$bestCheck = if ($is2P) { [Math]::Max($score, $score2) } else { $score }
                    if ($bestCheck -gt $scores[$activeMode]) { $scores[$activeMode] = $bestCheck; Save-HighScores $scores $hsFile }
                }
            }

            $curT = $themes[$themeOrder[$themeIdx]]
            $cHead = $curT.Head; $cBody = $curT.Body; $cAcc = $curT.Accent; $cWall = $curT.Wall
            $bodySet = [System.Collections.Generic.HashSet[int]]::new()
            for ($si = 1; $si -lt $snake.Count; $si++) { [void]$bodySet.Add($snake[$si]) }
            $bodySet2 = [System.Collections.Generic.HashSet[int]]::new()
            if ($is2P) { for ($si2 = 1; $si2 -lt $snake2.Count; $si2++) { [void]$bodySet2.Add($snake2[$si2]) } }

            $sb = New-Object System.Text.StringBuilder
            $mLabel = $modeLabels[$activeMode]
            if ($is2P) {
                [void]$sb.Append("$esc[$padTop;${padLeft}H$esc[2K$cAcc$mLabel  $cBody P1: $score  $peach P2: $score2  $($text)Best: $yellow$($scores[$activeMode])$reset")
            } else {
                $comboStr = if ($combo -gt 1) { " $cAcc(x$combo)" } else { "" }
                $blitzStr = if ($activeMode -eq "blitz") { "  $sapph Time: $($blitzRemain.ToString('0.0'))s" } else { "" }
                $slowStr  = if ($now -lt $slowUntil) { "  $sapph[SLOW]" } else { "" }
                $pauseStr = if ($paused) { "  $yellow[PAUSED]" } else { "" }
                [void]$sb.Append("$esc[$padTop;${padLeft}H$esc[2K$cAcc$mLabel  $($text)Score: $cBody$score$comboStr  $($text)Best: $yellow$($scores[$activeMode])$blitzStr$slowStr$pauseStr$reset")
            }

            $hWall = if ($isWrap) { "." } else { "-" }; $vWall = if ($isWrap) { ":" } else { "|" }
            $topB = "+" + ($hWall * $boardW) + "+"
            [void]$sb.Append("$esc[$($padTop + 1);${padLeft}H$cWall$topB$reset")

            for ($r = 0; $r -lt $rows; $r++) {
                [void]$sb.Append("$esc[$($padTop + 2 + $r);${padLeft}H$cWall$vWall$reset")
                [int]$rBase = $r * 1000
                for ($c = 0; $c -lt $cols; $c++) {
                    [int]$pk = $rBase + $c
                    if ($pk -eq $snake[0]) { [void]$sb.Append("$cHead" + [char]0x2588 + [char]0x2588) }
                    elseif ($is2P -and $snake2.Count -gt 0 -and $pk -eq $snake2[0]) { [void]$sb.Append("$yellow" + [char]0x2588 + [char]0x2588) }
                    elseif ($foods.Contains($pk)) { [void]$sb.Append("$red<>") }
                    elseif ($pk -eq $bonusFood) { [void]$sb.Append("$yellow$(if (($bonusTicks % 2) -eq 0) { '**' } else { '++' })") }
                    elseif ($pk -eq $slowItem) { [void]$sb.Append("$sapph~~") }
                    elseif ($pk -eq $trimItem) { [void]$sb.Append("$green==") }
                    elseif ($pk -eq $pA1 -or $pk -eq $pA2) { [void]$sb.Append("$sapph()") }
                    elseif ($pk -eq $pB1 -or $pk -eq $pB2) { [void]$sb.Append("$peach[]") }
                    elseif ($obstacles.Contains($pk)) { [void]$sb.Append("$cWall" + [char]0x2592 + [char]0x2592) }
                    elseif ($bodySet.Contains($pk)) { [void]$sb.Append("$cBody" + [char]0x2593 + [char]0x2593) }
                    elseif ($is2P -and $bodySet2.Contains($pk)) { [void]$sb.Append("$peach" + [char]0x2593 + [char]0x2593) }
                    else { [void]$sb.Append("  ") }
                }
                [void]$sb.Append("$cWall$vWall$reset")
            }
            [void]$sb.Append("$esc[$($padTop + 2 + $rows);${padLeft}H$cWall$topB$reset")
            [void]$sb.Append("$esc[$($padTop + 3 + $rows);${padLeft}H$esc[2K$dim [WASD/Arrows] Move  [Space] Pause  [T] Theme  [Esc] Menu  [Q] Quit$reset")
            [Console]::Write($sb.ToString())

            # Smooth Asymptotic Difficulty Curve (never jumps suddenly)
            [int]$startMs = $speedBaseMs[$activeSpeed]
            [int]$minMs   = $speedMinMs[$activeSpeed]
            [double]$drop = ($startMs - $minMs) * (1.0 - [Math]::Exp(-$score / 480.0))
            [int]$baseSpd = [int]($startMs - $drop)
            [int]$sleepMs = if ($now -lt $slowUntil) { [int]($baseSpd * 1.65) } else { $baseSpd }
            Start-Sleep -Milliseconds $sleepMs
        }

        if (-not $inTitleScreen) {
            [int]$msgRow = $padTop + 2 + [int]($rows / 2)
            $msg = " $deathReason  [R] Retry  [M] Menu  [Q] Quit "
            [Console]::Write("$esc[$msgRow;$($padLeft + [Math]::Max(2, [int](($boardW - $msg.Length) / 2)))H$red$msg$reset")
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