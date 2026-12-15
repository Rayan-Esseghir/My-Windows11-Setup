param(
    [ValidateSet("1p", "2p")]
    [string]$Mode = "1p"
)

$esc   = [char]27
$reset = "$esc[0m"
$rand  = [System.Random]::new()

$mauve   = "$esc[38;2;203;166;247m"
$teal    = "$esc[38;2;148;226;213m"
$peach   = "$esc[38;2;250;179;135m"
$yellow  = "$esc[38;2;249;226;175m"
$green   = "$esc[38;2;166;227;161m"
$red     = "$esc[38;2;243;139;168m"
$sapph   = "$esc[38;2;116;199;236m"
$wallCol = "$esc[38;2;108;112;134m"
$text    = "$esc[38;2;205;214;244m"
$subtext = "$esc[38;2;166;173;200m"
$dim     = "$esc[38;2;88;91;112m"

function Write-Centered([System.Text.StringBuilder]$sb, [int]$row, [int]$winW, [string]$plain, [string]$styled) {
    [int]$col = [Math]::Max(2, [int](($winW - $plain.Length) / 2))
    [void]$sb.Append("$esc[$row;${col}H$styled$reset")
}

$modeOrder = @("1p", "2p")
$modeIdx   = [Math]::Max(0, [Array]::IndexOf($modeOrder, $Mode))

[Console]::Write("$esc[?25l$esc[2J")
try {
    $inMenu = $true
    while ($true) {
        [int]$w = [Math]::Max(76, [int]$Host.UI.RawUI.WindowSize.Width)
        [int]$h = [Math]::Max(24, [int]$Host.UI.RawUI.WindowSize.Height)

        while ($inMenu) {
            [int]$w = [Math]::Max(76, [int]$Host.UI.RawUI.WindowSize.Width)
            [int]$h = [Math]::Max(24, [int]$Host.UI.RawUI.WindowSize.Height)
            [Console]::Write("$esc[2J")

            [int]$boxW = 72
            [int]$bx = [Math]::Max(2, [int](($w - $boxW) / 2))
            [int]$by = [Math]::Max(1, [int](($h - 18) / 2))

            $sbM = New-Object System.Text.StringBuilder
            $topB = "+" + ("-" * ($boxW - 2)) + "+"
            [void]$sbM.Append("$esc[$by;${bx}H$wallCol$topB$reset")
            for ($r = 1; $r -le 16; $r++) {
                [void]$sbM.Append("$esc[$($by + $r);${bx}H$wallCol|$(" " * ($boxW - 2))|$reset")
            }
            [void]$sbM.Append("$esc[$($by + 17);${bx}H$wallCol$topB$reset")

            Write-Centered $sbM ($by + 1) $w " ____    _  _____ _____ _     _____ ____  _   _ ___ ____  " "$mauve ____    _  _____ _____ _     _____ ____  _   _ ___ ____  "
            Write-Centered $sbM ($by + 2) $w "| __ )  / \|_   _|_   _| |   | ____/ ___|| | | |_ _|  _ \ " "$sapph| __ )  / \|_   _|_   _| |   | ____/ ___|| | | |_ _|  _ \ "
            Write-Centered $sbM ($by + 3) $w "|  _ \ / _ \ | |   | | | |   |  _| \___ \| |_| || || |_) |" "$teal|  _ \ / _ \ | |   | | | |   |  _| \___ \| |_| || || |_) |"
            Write-Centered $sbM ($by + 4) $w "| |_) / ___ \| |   | | | |___| |___ ___) |  _  || ||  __/ " "$sapph| |_) / ___ \| |   | | | |___| |___ ___) |  _  || ||  __/ "
            Write-Centered $sbM ($by + 5) $w "|____/_/   \_\_|   |_| |_____|_____|____/|_| |_|___|_|    " "$mauve|____/_/   \_\_|   |_| |_____|_____|____/|_| |_|___|_|    "

            $mPlain  = if ($modeIdx -eq 0) { "[1] 1P VS SMART AI    2  2P PASS & PLAY" } else { " 1  1P VS SMART AI   [2] 2P PASS & PLAY" }
            $mStyled = if ($modeIdx -eq 0) { "$mauve[1] 1P VS SMART AI$reset    $subtext 2  2P PASS & PLAY$reset" } else { "$subtext 1  1P VS SMART AI$reset   $mauve[2] 2P PASS & PLAY$reset" }
            Write-Centered $sbM ($by + 7) $w $mPlain $mStyled

            $desc = if ($modeIdx -eq 0) {
                "Command your 5-ship fleet against a hunt-and-target naval AI!"
            } else {
                "Local Pass & Play with privacy handoff screens between turns!"
            }
            Write-Centered $sbM ($by + 8) $w $desc "$subtext$desc"

            Write-Centered $sbM ($by + 10) $w "Tactical Strikes: [1] Cannon (1x1)   [2] 3x3 Radar Scan   [3] 3-Tile Airstrike" "$($subtext)Tactical Strikes: $yellow[1] $($text)Cannon   $sapph[2] $($text)3x3 Radar   $red[3] $($text)3-Tile Airstrike"
            Write-Centered $sbM ($by + 12) $w "Controls: [Arrows/WASD] Aim Cursor   [Enter/Space] Fire   [Esc] Menu" "$($subtext)Controls: $teal[Arrows/WASD]$($subtext) Aim   $green[Enter/Space]$($subtext) Fire   $dim[Esc]$($subtext) Menu"
            Write-Centered $sbM ($by + 15) $w "Press [Enter] or [Space] to Deploy Fleet   [Q] Quit" "$green Press [Enter] or [Space] to Deploy Fleet   $dim[Q] Quit"

            [Console]::Write($sbM.ToString())

            $mk = [Console]::ReadKey($true)
            switch ($mk.Key) {
                'Q'          { return }
                'Escape'     { return }
                'LeftArrow'  { $modeIdx = ($modeIdx + 1) % 2 }
                'RightArrow' { $modeIdx = ($modeIdx + 1) % 2 }
                'D1'         { $modeIdx = 0 }
                'D2'         { $modeIdx = 1 }
                'Enter'      { $inMenu = $false }
                'Spacebar'   { $inMenu = $false }
            }
        }

        [Console]::Write("$esc[2J")
        $activeMode = $modeOrder[$modeIdx]
        $is2P = ($activeMode -eq "2p")

        $fleetLengths = @(5, 4, 3, 3, 2)

        function New-FleetState {
            $ships = [System.Collections.Generic.HashSet[int]]::new()
            $fleet = [System.Collections.Generic.List[object]]::new()
            foreach ($len in $fleetLengths) {
                $placed = $false
                for ($att = 0; $att -lt 300 -and -not $placed; $att++) {
                    $horiz = ($rand.Next(0, 2) -eq 0)
                    [int]$sx = if ($horiz) { $rand.Next(0, 10 - $len + 1) } else { $rand.Next(0, 10) }
                    [int]$sy = if ($horiz) { $rand.Next(0, 10) } else { $rand.Next(0, 10 - $len + 1) }
                    $ok = $true
                    for ($i = 0; $i -lt $len; $i++) {
                        [int]$cx = if ($horiz) { $sx + $i } else { $sx }
                        [int]$cy = if ($horiz) { $sy } else { $sy + $i }
                        if ($ships.Contains(($cy * 10) + $cx)) { $ok = $false; break }
                    }
                    if ($ok) {
                        for ($i = 0; $i -lt $len; $i++) {
                            [int]$cx = if ($horiz) { $sx + $i } else { $sx }
                            [int]$cy = if ($horiz) { $sy } else { $sy + $i }
                            [void]$ships.Add(($cy * 10) + $cx)
                        }
                        $cells = @(); for ($i = 0; $i -lt $len; $i++) { $cells += $(if ($horiz) { ($sy * 10) + $sx + $i } else { (($sy + $i) * 10) + $sx }) }
                        $fleet.Add($cells)
                        $placed = $true
                    }
                }
            }
            return @{
                Fleet  = $fleet
                SunkN  = 0
                Ships  = $ships
                Hits   = [System.Collections.Generic.HashSet[int]]::new()
                Misses = [System.Collections.Generic.HashSet[int]]::new()
                Scans  = [System.Collections.Generic.HashSet[int]]::new()
                RadarLeft = 1
                StrikeLeft = 1
            }
        }

        $f1 = New-FleetState
        $f2 = New-FleetState

        $aiTargets = [System.Collections.Generic.List[int]]::new()
        $turn = 1
        [int]$curX = 4; [int]$curY = 4
        [int]$weapon = 1 # 1=Cannon, 2=Radar, 3=Airstrike
        $statusLine = "Select coordinates and fire!"
        $gameOver = $false
        $winnerMsg = ""

        function Check-Sunk($def) {
            [int]$n = 0
            foreach ($sh in $def.Fleet) {
                if ($sh.Count -eq 0) { continue }
                $all = $true
                foreach ($c in $sh) { if (-not $def.Hits.Contains($c)) { $all = $false; break } }
                if ($all) { $n++ }
            }
            $new = $n - $def.SunkN
            $def.SunkN = $n
            return $new
        }

        function Fire-At($defender, [int]$tx, [int]$ty, [int]$wpn, $attacker) {
            if ($wpn -eq 2 -and $attacker.RadarLeft -gt 0) {
                $attacker.RadarLeft--
                [int]$found = 0
                for ($dy = -1; $dy -le 1; $dy++) {
                    for ($dx = -1; $dx -le 1; $dx++) {
                        [int]$rx = $tx + $dx; [int]$ry = $ty + $dy
                        if ($rx -ge 0 -and $rx -lt 10 -and $ry -ge 0 -and $ry -lt 10) {
                            [int]$pk = ($ry * 10) + $rx
                            [void]$defender.Scans.Add($pk)
                            if ($defender.Ships.Contains($pk)) { $found++ }
                        }
                    }
                }
                return "RADAR SCAN: Detected $found ship segment(s) in 3x3 sector!"
            } elseif ($wpn -eq 3 -and $attacker.StrikeLeft -gt 0) {
                $attacker.StrikeLeft--
                [int]$hits = 0
                for ($dx = -1; $dx -le 1; $dx++) {
                    [int]$rx = $tx + $dx
                    if ($rx -ge 0 -and $rx -lt 10) {
                        [int]$pk = ($ty * 10) + $rx
                        if ($defender.Ships.Contains($pk)) { if ($defender.Hits.Add($pk)) { $hits++ } }
                        else { [void]$defender.Misses.Add($pk) }
                    }
                }
                $sk = Check-Sunk $defender; return "AIRSTRIKE: Scored $hits direct hit(s)!" + $(if ($sk -gt 0) { " SHIP SUNK!" } else { "" })
            } else {
                [int]$pk = ($ty * 10) + $tx
                if ($defender.Hits.Contains($pk) -or $defender.Misses.Contains($pk)) { return "ALREADY FIRED THERE!" }
                if ($defender.Ships.Contains($pk)) {
                    [void]$defender.Hits.Add($pk)
                    if ((Check-Sunk $defender) -gt 0) { return "DIRECT HIT! YOU SUNK A SHIP!" }
                    return "DIRECT HIT!"
                } else {
                    [void]$defender.Misses.Add($pk)
                    return "SPLASH! MISS."
                }
            }
        }

        while (-not $gameOver) {
            [int]$w = [Math]::Max(76, [int]$Host.UI.RawUI.WindowSize.Width)
            [int]$h = [Math]::Max(24, [int]$Host.UI.RawUI.WindowSize.Height)

            $myFleet  = if ($turn -eq 1) { $f1 } else { $f2 }
            $enFleet  = if ($turn -eq 1) { $f2 } else { $f1 }
            $pTitle   = if ($turn -eq 1) { "PLAYER 1" } else { "PLAYER 2" }
            $pCol     = if ($turn -eq 1) { $teal } else { $peach }

            [int]$gridW = 24
            [int]$totalW = ($gridW * 2) + 8
            [int]$padLeft = [Math]::Max(2, [int](($w - $totalW) / 2))
            [int]$padTop  = [Math]::Max(1, [int](($h - 17) / 2))

            $sb = New-Object System.Text.StringBuilder
            [int]$enRem = $enFleet.Ships.Count - $enFleet.Hits.Count
            [int]$myRem = $myFleet.Ships.Count - $myFleet.Hits.Count
            $wpnLabel = switch ($weapon) { 1 { "CANNON (1x1)" } 2 { "RADAR (3x3)" } 3 { "AIRSTRIKE (3x1)" } }

            [void]$sb.Append("$esc[$padTop;${padLeft}H$esc[2K$pCol $pTitle  $($text)Your Hull: $green$myRem  $($text)Enemy Hull: $red$enRem  $($text)Weapon: $yellow$wpnLabel$reset")
            [void]$sb.Append("$esc[$($padTop + 1);${padLeft}H$esc[2K$subtext $statusLine$reset")

            [void]$sb.Append("$esc[$($padTop + 3);${padLeft}H$teal   YOUR FLEET               $red   ENEMY WATERS (TARGET)$reset")
            $colHdr = "   A B C D E F G H I J "
            [void]$sb.Append("$esc[$($padTop + 4);${padLeft}H$dim$colHdr       $colHdr$reset")

            for ($r = 0; $r -lt 10; $r++) {
                [int]$scrRow = $padTop + 5 + $r
                $rNum = ($r + 1).ToString().PadLeft(2)

                # Left Grid: Own Fleet
                $leftStr = "$dim$rNum $reset"
                for ($c = 0; $c -lt 10; $c++) {
                    [int]$pk = ($r * 10) + $c
                    if ($myFleet.Hits.Contains($pk)) { $leftStr += "${red}XX" }
                    elseif ($myFleet.Ships.Contains($pk)) { $leftStr += "$teal##" }
                    elseif ($myFleet.Misses.Contains($pk)) { $leftStr += "$dim.." }
                    else { $leftStr += "$sapph~~" }
                }

                # Right Grid: Enemy Waters
                $rightStr = "$dim$rNum $reset"
                for ($c = 0; $c -lt 10; $c++) {
                    [int]$pk = ($r * 10) + $c
                    $isCur = ($r -eq $curY -and $c -eq $curX)
                    if ($isCur) {
                        $rightStr += "$yellow[]"
                    } elseif ($enFleet.Hits.Contains($pk)) {
                        $rightStr += "${red}XX"
                    } elseif ($enFleet.Misses.Contains($pk)) {
                        $rightStr += "$dim.."
                    } elseif ($enFleet.Scans.Contains($pk)) {
                        if ($enFleet.Ships.Contains($pk)) { $rightStr += "$yellow??" }
                        else { $rightStr += "$dim--" }
                    } else {
                        $rightStr += "$sapph~~"
                    }
                }

                [void]$sb.Append("$esc[$scrRow;${padLeft}H$leftStr$reset       $rightStr$reset")
            }

            [int]$footRow = $padTop + 16
            [void]$sb.Append("$esc[$footRow;${padLeft}H$esc[2K$dim [Arrows/WASD] Aim  [1] Cannon  [2] Radar($($myFleet.RadarLeft))  [3] Strike($($myFleet.StrikeLeft))  [Enter] Fire  [Esc] Menu$reset")
            [Console]::Write($sb.ToString())

            $k = [Console]::ReadKey($true)
            switch ($k.Key) {
                'Q'          { return }
                'Escape'     { $inMenu = $true; $gameOver = $true }
                'UpArrow'    { $curY = ($curY + 9) % 10 }
                'W'          { $curY = ($curY + 9) % 10 }
                'DownArrow'  { $curY = ($curY + 1) % 10 }
                'S'          { $curY = ($curY + 1) % 10 }
                'LeftArrow'  { $curX = ($curX + 9) % 10 }
                'A'          { $curX = ($curX + 9) % 10 }
                'RightArrow' { $curX = ($curX + 1) % 10 }
                'D'          { $curX = ($curX + 1) % 10 }
                'D1'         { $weapon = 1 }
                'D2'         { if ($myFleet.RadarLeft -gt 0) { $weapon = 2 } }
                'D3'         { if ($myFleet.StrikeLeft -gt 0) { $weapon = 3 } }
                'Enter'      {
                    $res = Fire-At $enFleet $curX $curY $weapon $myFleet
                    if ($res -eq "ALREADY FIRED THERE!") {
                        $statusLine = $res
                    } else {
                        $statusLine = "$pTitle -> $res"
                        $weapon = 1
                        if ($enFleet.Hits.Count -ge $enFleet.Ships.Count) {
                            $gameOver = $true
                            $winnerMsg = "$pTitle SANK THE ENEMY FLEET! VICTORY!"
                        } elseif (-not $is2P) {
                            # Smart AI Turn
                            [int]$aiPick = -1
                            while ($aiTargets.Count -gt 0) {
                                $cand = $aiTargets[0]
                                $aiTargets.RemoveAt(0)
                                if (-not $f1.Hits.Contains($cand) -and -not $f1.Misses.Contains($cand)) {
                                    $aiPick = $cand; break
                                }
                            }
                            if ($aiPick -eq -1) {
                                for ($att = 0; $att -lt 200; $att++) {
                                    [int]$rx = $rand.Next(0, 10); [int]$ry = $rand.Next(0, 10)
                                    [int]$cpk = ($ry * 10) + $rx
                                    if (($att -lt 120 -and (($rx + $ry) % 2) -ne 0)) { continue }
                                    if (-not $f1.Hits.Contains($cpk) -and -not $f1.Misses.Contains($cpk)) { $aiPick = $cpk; break }
                                }
                            }
                            if ($aiPick -ne -1) {
                                if ($f1.Ships.Contains($aiPick)) {
                                    [void]$f1.Hits.Add($aiPick)
                                    $statusLine += "  |  AI HIT YOUR SHIP!"
                                    if ((Check-Sunk $f1) -gt 0) { $statusLine += " IT SANK A SHIP!"; $aiTargets.Clear() }
                                    [int]$ax = $aiPick % 10; [int]$ay = [int][Math]::Floor($aiPick / 10)
                                    foreach ($adj in @(@(0,-1), @(1,0), @(0,1), @(-1,0))) {
                                        [int]$nx = $ax + $adj[0]; [int]$ny = $ay + $adj[1]
                                        if ($nx -ge 0 -and $nx -lt 10 -and $ny -ge 0 -and $ny -lt 10) {
                                            $aiTargets.Add(($ny * 10) + $nx)
                                        }
                                    }
                                } else {
                                    [void]$f1.Misses.Add($aiPick)
                                    $statusLine += "  |  AI MISSED."
                                }
                            }
                            if ($f1.Hits.Count -ge $f1.Ships.Count) {
                                $gameOver = $true
                                $winnerMsg = "ENEMY AI SANK YOUR FLEET! DEFEAT!"
                            }
                        } else {
                            # 2P Privacy Handoff
                            $turn = if ($turn -eq 1) { 2 } else { 1 }
                            $nextName = if ($turn -eq 1) { "PLAYER 1" } else { "PLAYER 2" }
                            [Console]::Write("$esc[2J")
                            $sbH = New-Object System.Text.StringBuilder
                            Write-Centered $sbH ([int]($h / 2) - 1) $w "$statusLine" "$yellow $statusLine"
                            Write-Centered $sbH ([int]($h / 2) + 1) $w "Pass keyboard to $nextName and press [Enter]..." "$mauve Pass keyboard to $nextName and press [Enter]..."
                            [Console]::Write($sbH.ToString())
                            while ($true) {
                                $hk = [Console]::ReadKey($true)
                                if ($hk.Key -eq 'Escape') { $inMenu = $true; $gameOver = $true; break }
                                if ($hk.Key -eq 'Enter') { [Console]::Write("$esc[2J"); break }
                            }
                        }
                    }
                }
            }
        }

        if (-not $inMenu) {
            [Console]::Write("$esc[2J")
            $sbW = New-Object System.Text.StringBuilder
            Write-Centered $sbW ([int]($h / 2) - 1) $w $winnerMsg "$green$winnerMsg"
            Write-Centered $sbW ([int]($h / 2) + 1) $w "Press [Enter] to Play Again   [Esc] Menu" "$subtext Press [Enter] to Play Again   $dim[Esc] Menu"
            [Console]::Write($sbW.ToString())
            while ($true) {
                $ek = [Console]::ReadKey($true)
                if ($ek.Key -eq 'Q') { return }
                if ($ek.Key -eq 'Escape') { $inMenu = $true; break }
                if ($ek.Key -eq 'Enter') { break }
            }
        }
    }
} finally {
    [Console]::Write("$esc[2J$esc[H$esc[?25h")
}
