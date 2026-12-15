param(
    [ValidateSet("base", "survival", "2p")]
    [string]$Mode = "base",
    [ValidateSet("emerald", "cyber", "sunset", "lavender")]
    [string]$Theme = "emerald"
)

$esc   = [char]27
$reset = "$esc[0m"
$rand  = [System.Random]::new()

$themeOrder = @("emerald", "cyber", "sunset", "lavender")
$themes = @{
    "emerald"  = @{ Name = "Emerald";  P1 = "$esc[38;2;148;226;213m"; P2 = "$esc[38;2;250;179;135m"; Accent = "$esc[38;2;203;166;247m"; Wall = "$esc[38;2;108;112;134m" }
    "cyber"    = @{ Name = "Cyber";    P1 = "$esc[38;2;116;199;236m"; P2 = "$esc[38;2;245;194;231m"; Accent = "$esc[38;2;249;226;175m"; Wall = "$esc[38;2;137;180;250m" }
    "sunset"   = @{ Name = "Sunset";   P1 = "$esc[38;2;249;226;175m"; P2 = "$esc[38;2;243;139;168m"; Accent = "$esc[38;2;250;179;135m"; Wall = "$esc[38;2;235;160;172m" }
    "lavender" = @{ Name = "Lavender"; P1 = "$esc[38;2;180;190;254m"; P2 = "$esc[38;2;245;224;220m"; Accent = "$esc[38;2;203;166;247m"; Wall = "$esc[38;2;147;153;178m" }
}
$themeIdx = [Math]::Max(0, [Array]::IndexOf($themeOrder, $Theme))

$red = "$esc[38;2;243;139;168m"; $yellow = "$esc[38;2;249;226;175m"; $green = "$esc[38;2;166;227;161m"
$sapph = "$esc[38;2;116;199;236m"; $peach = "$esc[38;2;250;179;135m"; $text = "$esc[38;2;205;214;244m"
$subtext = "$esc[38;2;166;173;200m"; $dim = "$esc[38;2;88;91;112m"

$useAsync = $false
try {
    if ($PSVersionTable.PSEdition -eq 'Desktop' -or $IsWindows) {
        if (-not ("TnkWin2.Keys" -as [type])) { Add-Type -Namespace TnkWin2 -Name Keys -MemberDefinition '[System.Runtime.InteropServices.DllImport("user32.dll")] public static extern short GetAsyncKeyState(int vKey);' }
        $useAsync = $true
    }
} catch { $useAsync = $false }

$modeOrder  = @("base", "survival", "2p")
$modeLabels = @{ "base" = "1P BASE DEFENSE"; "survival" = "1P SURVIVAL"; "2p" = "2P TANK DUEL" }
$modeIdx    = [Math]::Max(0, [Array]::IndexOf($modeOrder, $Mode))
$arenaNames = @("Classic Fortress", "Crossfire Maze", "Steel Bunker", "Open Plains")
$arenaIdx   = 0

function Write-Centered([System.Text.StringBuilder]$sb, [int]$row, [int]$winW, [string]$plain, [string]$styled) {
    [int]$col = [Math]::Max(2, [int](($winW - $plain.Length) / 2))
    [void]$sb.Append("$esc[$row;${col}H$styled$reset")
}

[Console]::Write("$esc[?25l$esc[2J")
try {
    $inMenu = $true
    while ($true) {
        [int]$w = [Math]::Max(74, [int]$Host.UI.RawUI.WindowSize.Width)
        [int]$h = [Math]::Max(24, [int]$Host.UI.RawUI.WindowSize.Height)

        while ($inMenu) {
            [Console]::Write("$esc[2J")
            $curT = $themes[$themeOrder[$themeIdx]]
            $c1 = $curT.P1; $c2 = $curT.P2; $cAcc = $curT.Accent; $cWall = $curT.Wall

            [int]$boxW = 72
            [int]$bx = [Math]::Max(2, [int](($w - $boxW) / 2))
            [int]$by = [Math]::Max(1, [int](($h - 19) / 2))

            $sbM = New-Object System.Text.StringBuilder
            $topB = "+" + ("-" * ($boxW - 2)) + "+"
            [void]$sbM.Append("$esc[$by;${bx}H$cWall$topB$reset")
            for ($r = 1; $r -le 17; $r++) { [void]$sbM.Append("$esc[$($by + $r);${bx}H$cWall|$(" " * ($boxW - 2))|$reset") }
            [void]$sbM.Append("$esc[$($by + 18);${bx}H$cWall$topB$reset")

            Write-Centered $sbM ($by + 1) $w " _____ _   _  _ _  __    _   ___ ___ _  _   _   " "$cAcc _____ _   _  _ _  __    _   ___ ___ _  _   _   "
            Write-Centered $sbM ($by + 2) $w "|_   _/_\ | \| | |/ /   /_\ | _ \ __| \| | /_\  " "$c1|_   _/_\ | \| | |/ /   /_\ | _ \ __| \| | /_\  "
            Write-Centered $sbM ($by + 3) $w "  | |/ _ \| .`` | ' <   / _ \|   / _|| .`` |/ _ \ " "$c2  | |/ _ \| .`` | ' <   / _ \|   / _|| .`` |/ _ \ "
            Write-Centered $sbM ($by + 4) $w "  |_/_/ \_\_|\_|_|\_\ /_/ \_\_|_\___|_|\_/_/ \_\" "$c1  |_/_/ \_\_|\_|_|\_\ /_/ \_\_|_\___|_|\_/_/ \_\"

            $mPlain = ""; $mStyled = ""
            for ($i = 0; $i -lt $modeOrder.Count; $i++) {
                $lbl = $modeLabels[$modeOrder[$i]]
                if ($i -eq $modeIdx) { $mPlain += "[$lbl]  "; $mStyled += "$cAcc[$lbl]$reset  " }
                else { $mPlain += "$lbl  "; $mStyled += "$subtext$lbl$reset  " }
            }
            Write-Centered $sbM ($by + 7) $w $mPlain.TrimEnd() $mStyled.TrimEnd()

            $desc = switch ($modeOrder[$modeIdx]) {
                "base"     { "Protect your Eagle Base [/\] across rotating arenas!" }
                "survival" { "No base to guard - survive endless smoothly-scaled waves!" }
                "2p"       { "1v1 Tactical Arena: Blast through walls & destroy your rival!" }
            }
            Write-Centered $sbM ($by + 8) $w $desc "$subtext$desc"
            Write-Centered $sbM ($by + 10) $w "Arena [A/L]: $($arenaNames[$arenaIdx])   |   Theme [T]: $($curT.Name)" "$($text)Arena $dim[L]$($text): $yellow$($arenaNames[$arenaIdx])$($text)   |   Theme $dim[T]$($text): $c1$($curT.Name)"
            Write-Centered $sbM ($by + 12) $w "Crates: [S] Shield   [P] Piercing   [+] Rapid Fire   [H] +1 HP Repair" "$($subtext)Crates: $sapph[S] Shield  $red[P] Pierce  $yellow[+] Rapid  $green[H] Repair"
            Write-Centered $sbM ($by + 14) $w "P1: [WASD] + [Space/F] Fire   |   P2: [Arrows] + [Enter/M] Fire" "$c1 P1: [WASD] + [Space/F]$($subtext)   |   $c2 P2: [Arrows] + [Enter/M]"
            Write-Centered $sbM ($by + 16) $w "Press [Enter] or [Space] to Deploy   [Q] Quit" "$green Press [Enter] or [Space] to Deploy   $dim[Q] Quit"

            [Console]::Write($sbM.ToString())
            $mk = [Console]::ReadKey($true)
            switch ($mk.Key) {
                'Q'          { return }
                'Escape'     { return }
                'LeftArrow'  { $modeIdx = ($modeIdx - 1 + $modeOrder.Count) % $modeOrder.Count }
                'RightArrow' { $modeIdx = ($modeIdx + 1) % $modeOrder.Count }
                'D1'         { $modeIdx = 0 }
                'D2'         { $modeIdx = 1 }
                'D3'         { $modeIdx = 2 }
                'L'          { $arenaIdx = ($arenaIdx + 1) % $arenaNames.Count }
                'T'          { $themeIdx = ($themeIdx + 1) % $themeOrder.Count }
                'Enter'      { $inMenu = $false }
                'Spacebar'   { $inMenu = $false }
            }
        }

        [Console]::Write("$esc[2J")
        $activeMode = $modeOrder[$modeIdx]
        $is2P       = ($activeMode -eq "2p")
        $hasBase    = ($activeMode -eq "base")

        [int]$cols = 31; [int]$rows = 21; [int]$boardW = $cols * 2
        [int]$padLeft = [Math]::Max(2, [int](($w - ($boardW + 2)) / 2))
        [int]$padTop  = [Math]::Max(1, [int](($h - ($rows + 4)) / 2))

        $bricks = @{}; $steel = [System.Collections.Generic.HashSet[int]]::new(); $trees = [System.Collections.Generic.HashSet[int]]::new()

        function Build-Arena([int]$layoutId) {
            $bricks.Clear(); $steel.Clear(); $trees.Clear()
            switch ($layoutId % 4) {
                0 { # Classic Fortress
                    for ($r = 3; $r -lt $rows - 2; $r += 3) {
                        for ($c = 2; $c -le [int]($cols / 2); $c++) {
                            if (($c % 4) -eq 3) { continue }
                            $roll = $rand.NextDouble()
                            foreach ($cc in @($c, ($cols - 1 - $c))) {
                                [int]$pk = ($r * 1000) + $cc
                                if ($roll -lt 0.15) { [void]$steel.Add($pk) }
                                elseif ($roll -lt 0.80) { $bricks[$pk] = 2 }
                                elseif ($roll -lt 0.90) { [void]$trees.Add($pk) }
                            }
                        }
                    }
                }
                1 { # Crossfire Maze
                    for ($r = 2; $r -lt $rows - 2; $r++) {
                        if ($r -eq 10) { continue }
                        foreach ($cc in @(7, 15, 23)) {
                            if (($r % 3) -ne 0) { $bricks[($r * 1000) + $cc] = 2 }
                        }
                    }
                    foreach ($c in @(4,5,11,12,18,19,25,26)) { [void]$trees.Add((10 * 1000) + $c) }
                    foreach ($c in @(9, 21)) { [void]$steel.Add((6 * 1000) + $c); [void]$steel.Add((14 * 1000) + $c) }
                }
                2 { # Steel Bunker
                    for ($c = 6; $c -le 24; $c++) {
                        if ($c -ge 13 -and $c -le 17) { continue }
                        [void]$steel.Add((6 * 1000) + $c); [void]$steel.Add((14 * 1000) + $c)
                    }
                    for ($r = 7; $r -le 13; $r++) { $bricks[($r * 1000) + 10] = 2; $bricks[($r * 1000) + 20] = 2 }
                    for ($c = 13; $c -le 17; $c++) { [void]$trees.Add((10 * 1000) + $c) }
                }
                3 { # Open Plains
                    for ($i = 0; $i -lt 36; $i++) {
                        [int]$rx = $rand.Next(2, $cols - 2); [int]$ry = $rand.Next(3, $rows - 3)
                        [int]$pk = ($ry * 1000) + $rx
                        if ($i -lt 16) { [void]$trees.Add($pk) } else { $bricks[$pk] = 2 }
                    }
                }
            }
            # Clear spawns
            foreach ($clr in @(@(1,1),@(1,2),@(2,1),@(1,($cols-2)),@(1,($cols-3)),@(2,($cols-2)),@(($rows-2),4),@(($rows-2),5),@(($rows-3),4),@(($rows-2),($cols-5)),@(($rows-2),($cols-6)))) {
                [int]$cpk = ($clr[0] * 1000) + $clr[1]; $bricks.Remove($cpk); [void]$steel.Remove($cpk)
            }
            if ($hasBase) {
                [int]$bx = [int]($cols / 2); [int]$by = $rows - 1
                foreach ($wOff in @(@(-1,0),@(-1,-1),@(0,-1),@(1,-1),@(1,0))) {
                    [int]$wpk = (($by + $wOff[1]) * 1000) + ($bx + $wOff[0])
                    [void]$steel.Remove($wpk); $bricks[$wpk] = 2
                }
            }
        }
        Build-Arena $arenaIdx

        $p1 = @{ X = 4; Y = $rows - 2; Dir = 0; HP = 4; LastShot = [DateTime]::MinValue; LastMove = [DateTime]::MinValue; ShieldUntil = [DateTime]::MinValue; PierceUntil = [DateTime]::MinValue; RapidUntil = [DateTime]::MinValue }
        $p2 = @{ X = $cols - 5; Y = if ($is2P) { 1 } else { $rows - 2 }; Dir = 2; HP = 4; LastShot = [DateTime]::MinValue; LastMove = [DateTime]::MinValue; ShieldUntil = [DateTime]::MinValue; PierceUntil = [DateTime]::MinValue; RapidUntil = [DateTime]::MinValue }

        $enemies = [System.Collections.Generic.List[hashtable]]::new()
        $bullets = [System.Collections.Generic.List[hashtable]]::new()
        $crates  = [System.Collections.Generic.List[hashtable]]::new()

        [int]$wave = 1; [int]$score = 0; [int]$enemiesToSpawn = 4
        $baseAlive = $true; [int]$baseX = [int]($cols / 2); [int]$baseY = $rows - 1

        function Test-Blocked([int]$tx, [int]$ty) {
            if ($tx -lt 0 -or $tx -ge $cols -or $ty -lt 0 -or $ty -ge $rows) { return $true }
            [int]$pk = ($ty * 1000) + $tx
            if ($steel.Contains($pk) -or $bricks.ContainsKey($pk)) { return $true }
            if ($hasBase -and $tx -eq $baseX -and $ty -eq $baseY) { return $true }
            return $false
        }

        function Try-Move($t, [int]$dir, $nowT) {
            $t.Dir = $dir
            if (($nowT - $t.LastMove).TotalMilliseconds -lt 105) { return }
            $mx = 0; $my = 0
            switch ($dir) { 0 { $my = -1 } 1 { $mx = 1 } 2 { $my = 1 } 3 { $mx = -1 } }
            [int]$nx = $t.X + $mx; [int]$ny = $t.Y + $my
            if (Test-Blocked $nx $ny) { return }
            if ($nx -eq $p1.X -and $ny -eq $p1.Y -and $t -ne $p1) { return }
            if ($is2P -and $nx -eq $p2.X -and $ny -eq $p2.Y -and $t -ne $p2) { return }
            foreach ($e in $enemies) { if ($e.X -eq $nx -and $e.Y -eq $ny -and $e -ne $t) { return } }
            $t.X = $nx; $t.Y = $ny; $t.LastMove = $nowT
        }

        function Fire-Tank($tnk, [int]$ownerId, $nowTime) {
            [int]$cdMs = if ($nowTime -lt $tnk.RapidUntil) { 210 } else { 440 }
            if (($nowTime - $tnk.LastShot).TotalMilliseconds -lt $cdMs) { return }
            $tnk.LastShot = $nowTime
            $dx = 0; $dy = 0
            switch ($tnk.Dir) { 0 { $dy = -1 } 1 { $dx = 1 } 2 { $dy = 1 } 3 { $dx = -1 } }
            $bullets.Add(@{ X = $tnk.X + $dx; Y = $tnk.Y + $dy; DX = $dx; DY = $dy; Owner = $ownerId; Pierce = ($nowTime -lt $tnk.PierceUntil) })
        }

        function Test-VK([int]$vk) { return ([TnkWin2.Keys]::GetAsyncKeyState($vk) -lt 0) }
        function Poll-Input($nowT) {
            $d = -1
            if ((Test-VK 0x57) -or (-not $is2P -and (Test-VK 0x26))) { $d = 0 }
            elseif ((Test-VK 0x44) -or (-not $is2P -and (Test-VK 0x27))) { $d = 1 }
            elseif ((Test-VK 0x53) -or (-not $is2P -and (Test-VK 0x28))) { $d = 2 }
            elseif ((Test-VK 0x41) -or (-not $is2P -and (Test-VK 0x25))) { $d = 3 }
            if ($d -ge 0) { Try-Move $p1 $d $nowT }
            if ((Test-VK 0x20) -or (Test-VK 0x46) -or (-not $is2P -and (Test-VK 0x0D))) { Fire-Tank $p1 1 $nowT }
            if ($is2P) {
                $d = -1
                if (Test-VK 0x26) { $d = 0 } elseif (Test-VK 0x27) { $d = 1 } elseif (Test-VK 0x28) { $d = 2 } elseif (Test-VK 0x25) { $d = 3 }
                if ($d -ge 0) { Try-Move $p2 $d $nowT }
                if ((Test-VK 0x0D) -or (Test-VK 0x4D)) { Fire-Tank $p2 2 $nowT }
            }
        }

        $paused = $false; $gameOver = $false; $endBanner = ""; $lastSpawn = Get-Date; $tickCount = 0

        while (-not $gameOver) {
            $now = Get-Date; $tickCount++
            if ($useAsync -and -not $paused) { Poll-Input $now }
            while ([Console]::KeyAvailable) {
                $k = [Console]::ReadKey($true)
                switch ($k.Key) {
                    'Q'          { return }
                    'Escape'     { $inMenu = $true; $gameOver = $true }
                    'P'          { $paused = -not $paused }
                    'T'          { $themeIdx = ($themeIdx + 1) % $themeOrder.Count }
                    'W'          { if (-not $paused -and -not $useAsync) { Try-Move $p1 0 $now } }
                    'D'          { if (-not $paused -and -not $useAsync) { Try-Move $p1 1 $now } }
                    'S'          { if (-not $paused -and -not $useAsync) { Try-Move $p1 2 $now } }
                    'A'          { if (-not $paused -and -not $useAsync) { Try-Move $p1 3 $now } }
                    'Spacebar'   { if (-not $paused -and -not $useAsync) { Fire-Tank $p1 1 $now } }
                    'F'          { if (-not $paused -and -not $useAsync) { Fire-Tank $p1 1 $now } }
                    'UpArrow'    { if (-not $paused -and -not $useAsync) { Try-Move $(if ($is2P) { $p2 } else { $p1 }) 0 $now } }
                    'RightArrow' { if (-not $paused -and -not $useAsync) { Try-Move $(if ($is2P) { $p2 } else { $p1 }) 1 $now } }
                    'DownArrow'  { if (-not $paused -and -not $useAsync) { Try-Move $(if ($is2P) { $p2 } else { $p1 }) 2 $now } }
                    'LeftArrow'  { if (-not $paused -and -not $useAsync) { Try-Move $(if ($is2P) { $p2 } else { $p1 }) 3 $now } }
                    'Enter'      { if (-not $paused -and -not $useAsync) { if ($is2P) { Fire-Tank $p2 2 $now } else { Fire-Tank $p1 1 $now } } }
                    'M'          { if (-not $paused -and -not $useAsync -and $is2P) { Fire-Tank $p2 2 $now } }
                }
            }
            if ($inMenu) { break }

            if (-not $paused) {
                # Smoothly scaled enemy spawning
                [double]$spawnDelay = [Math]::Max(1.4, 2.8 - ($wave * 0.15))
                [int]$maxActive = [Math]::Min(5, 2 + [int]($wave / 2))
                if (-not $is2P -and $enemiesToSpawn -gt 0 -and $enemies.Count -lt $maxActive -and ($now - $lastSpawn).TotalSeconds -ge $spawnDelay) {
                    $spawnCols = @(1, [int]($cols / 2), ($cols - 2))
                    $sx = $spawnCols[$rand.Next(0, $spawnCols.Count)]
                    if (-not (Test-Blocked $sx 1)) {
                        [double]$armorChance = [Math]::Min(0.50, ($wave - 1) * 0.08)
                        $enemies.Add(@{ X = $sx; Y = 1; Dir = 2; HP = if ($rand.NextDouble() -lt $armorChance) { 2 } else { 1 } })
                        $enemiesToSpawn--; $lastSpawn = $now
                    }
                }

                for ($ci = $crates.Count - 1; $ci -ge 0; $ci--) {
                    $cr = $crates[$ci]; $picker = $null
                    if ($cr.X -eq $p1.X -and $cr.Y -eq $p1.Y) { $picker = $p1 }
                    elseif ($is2P -and $cr.X -eq $p2.X -and $cr.Y -eq $p2.Y) { $picker = $p2 }
                    if ($null -ne $picker) {
                        switch ($cr.Type) {
                            "S" { $picker.ShieldUntil = $now.AddSeconds(10) }
                            "P" { $picker.PierceUntil = $now.AddSeconds(10) }
                            "+" { $picker.RapidUntil  = $now.AddSeconds(10) }
                            "H" { $picker.HP = [Math]::Min(5, $picker.HP + 1) }
                        }
                        $score += 50; $crates.RemoveAt($ci)
                    }
                }

                # Smoothly scaled AI speed (starts at every 5 ticks, caps at every 3 ticks)
                [int]$aiMod = [Math]::Max(3, 5 - [int]($wave / 3))
                [double]$fireChance = [Math]::Min(0.36, 0.18 + ($wave * 0.025))
                if (-not $is2P -and ($tickCount % $aiMod -eq 0)) {
                    foreach ($en in $enemies) {
                        if ($rand.NextDouble() -lt 0.25) { $en.Dir = $(if ($rand.NextDouble() -lt 0.5) { 2 } else { $rand.Next(0, 4) }) }
                        $edx = 0; $edy = 0
                        switch ($en.Dir) { 0 { $edy = -1 } 1 { $edx = 1 } 2 { $edy = 1 } 3 { $edx = -1 } }
                        [int]$nx = $en.X + $edx; [int]$ny = $en.Y + $edy
                        $occ = $false
                        foreach ($o in $enemies) { if ($o -ne $en -and $o.X -eq $nx -and $o.Y -eq $ny) { $occ = $true } }
                        if (-not $occ -and -not (Test-Blocked $nx $ny) -and -not ($nx -eq $p1.X -and $ny -eq $p1.Y)) { $en.X = $nx; $en.Y = $ny }
                        else { $en.Dir = $rand.Next(0, 4) }
                        switch ($en.Dir) { 0 { $edx = 0; $edy = -1 } 1 { $edx = 1; $edy = 0 } 2 { $edx = 0; $edy = 1 } 3 { $edx = -1; $edy = 0 } }
                        if ($rand.NextDouble() -lt $fireChance) { $bullets.Add(@{ X = $en.X + $edx; Y = $en.Y + $edy; DX = $edx; DY = $edy; Owner = 3; Pierce = $false }) }
                    }
                }

                for ($bi = $bullets.Count - 1; $bi -ge 0; $bi--) {
                    $b = $bullets[$bi]
                    if ($b.X -lt 0 -or $b.X -ge $cols -or $b.Y -lt 0 -or $b.Y -ge $rows) { $bullets.RemoveAt($bi); continue }
                    [int]$bpk = ($b.Y * 1000) + $b.X; $consumed = $false

                    if ($hasBase -and $b.X -eq $baseX -and $b.Y -eq $baseY) { $baseAlive = $false; $gameOver = $true; $endBanner = "BASE DESTROYED! SCORE: $score"; $consumed = $true }
                    elseif ($steel.Contains($bpk)) { if ($b.Pierce) { [void]$steel.Remove($bpk) }; $consumed = $true }
                    elseif ($bricks.ContainsKey($bpk)) {
                        if ($b.Pierce) { $bricks.Remove($bpk) }
                        else { [int]$hp = $bricks[$bpk] - 1; if ($hp -le 0) { $bricks.Remove($bpk) } else { $bricks[$bpk] = $hp }; $consumed = $true }
                        if (-not $bricks.ContainsKey($bpk) -and $crates.Count -lt 3 -and $rand.NextDouble() -lt 0.14) {
                            $cTypes = @("S","P","+","H"); $crates.Add(@{ X = $b.X; Y = $b.Y; Type = $cTypes[$rand.Next(0, 4)] })
                        }
                    }
                    elseif ($b.Owner -ne 1 -and $b.X -eq $p1.X -and $b.Y -eq $p1.Y) {
                        $consumed = $true
                        if ($now -ge $p1.ShieldUntil) { $p1.HP--; if ($p1.HP -le 0) { $gameOver = $true; $endBanner = if ($is2P) { "PLAYER 2 WINS!" } else { "TANK DESTROYED! SCORE: $score" } } }
                    }
                    elseif ($is2P -and $b.Owner -ne 2 -and $b.X -eq $p2.X -and $b.Y -eq $p2.Y) {
                        $consumed = $true
                        if ($now -ge $p2.ShieldUntil) { $p2.HP--; if ($p2.HP -le 0) { $gameOver = $true; $endBanner = "PLAYER 1 WINS!" } }
                    }
                    elseif (-not $is2P -and $b.Owner -eq 1) {
                        for ($ei = $enemies.Count - 1; $ei -ge 0; $ei--) {
                            $en = $enemies[$ei]
                            if ($b.X -eq $en.X -and $b.Y -eq $en.Y) {
                                $consumed = $true; $en.HP--
                                if ($en.HP -le 0) {
                                    $enemies.RemoveAt($ei); $score += 100
                                    if ($crates.Count -lt 3 -and $rand.NextDouble() -lt 0.35) {
                                        $cTypes = @("S","P","+","H"); $crates.Add(@{ X = $en.X; Y = $en.Y; Type = $cTypes[$rand.Next(0, 4)] })
                                    }
                                }
                                break
                            }
                        }
                    }

                    if ($consumed) { $bullets.RemoveAt($bi) } else { $b.X += $b.DX; $b.Y += $b.DY }
                }

                if (-not $is2P -and -not $gameOver -and $enemiesToSpawn -eq 0 -and $enemies.Count -eq 0) {
                    $wave++; $enemiesToSpawn = 3 + $wave; $score += 200
                    $bullets.Clear(); Build-Arena ($arenaIdx + $wave - 1)
                }
            }

            $curT = $themes[$themeOrder[$themeIdx]]; $c1 = $curT.P1; $c2 = $curT.P2; $cAcc = $curT.Accent; $cWall = $curT.Wall
            $sb = New-Object System.Text.StringBuilder
            if ($is2P) {
                [void]$sb.Append("$esc[$padTop;${padLeft}H$esc[2K$cAcc TANK DUEL  $c1 P1 HP: $($p1.HP)   $c2 P2 HP: $($p2.HP)$reset")
            } else {
                [void]$sb.Append("$esc[$padTop;${padLeft}H$esc[2K$cAcc WAVE $wave  $($text)Score: $c1$score  $($text)HP: $red$($p1.HP)  $($text)Left: $yellow$($enemiesToSpawn + $enemies.Count)$reset")
            }

            $topB = "+" + ("-" * $boardW) + "+"
            [void]$sb.Append("$esc[$($padTop + 1);${padLeft}H$cWall$topB$reset")

            $bMap = @{}; foreach ($b in $bullets) { $bMap[($b.Y * 1000) + $b.X] = $b }
            $eMap = @{}; foreach ($en in $enemies) { $eMap[($en.Y * 1000) + $en.X] = $en }
            $cMap = @{}; foreach ($cr in $crates) { $cMap[($cr.Y * 1000) + $cr.X] = $cr.Type }
            $dirGlyphs = @("^^", ">>", "vv", "<<")

            for ($r = 0; $r -lt $rows; $r++) {
                [void]$sb.Append("$esc[$($padTop + 2 + $r);${padLeft}H$cWall|$reset")
                [int]$rBase = $r * 1000
                for ($c = 0; $c -lt $cols; $c++) {
                    [int]$pk = $rBase + $c
                    if ($trees.Contains($pk) -and -not ($r -eq $p1.Y -and $c -eq $p1.X)) { [void]$sb.Append("$green&&") }
                    elseif ($r -eq $p1.Y -and $c -eq $p1.X) { [void]$sb.Append("$(if ($now -lt $p1.ShieldUntil) { $sapph } else { $c1 })$($dirGlyphs[$p1.Dir])") }
                    elseif ($is2P -and $r -eq $p2.Y -and $c -eq $p2.X) { [void]$sb.Append("$(if ($now -lt $p2.ShieldUntil) { $sapph } else { $c2 })$($dirGlyphs[$p2.Dir])") }
                    elseif ($eMap.ContainsKey($pk)) { $eObj = $eMap[$pk]; [void]$sb.Append("$(if ($eObj.HP -ge 2) { $red } else { $yellow })$($dirGlyphs[$eObj.Dir])") }
                    elseif ($bMap.ContainsKey($pk)) { $bObj = $bMap[$pk]; [void]$sb.Append("$(if ($bObj.Pierce) { $red } elseif ($bObj.Owner -eq 3) { $peach } else { $yellow })**") }
                    elseif ($cMap.ContainsKey($pk)) { [void]$sb.Append("$(if ($cMap[$pk] -eq 'H') { $green } else { $sapph })$($cMap[$pk])*") }
                    elseif ($hasBase -and $r -eq $baseY -and $c -eq $baseX) { [void]$sb.Append($(if ($baseAlive) { "$yellow/\" } else { "$red" + "XX" })) }
                    elseif ($steel.Contains($pk)) { [void]$sb.Append("$cWall" + [char]0x2588 + [char]0x2588) }
                    elseif ($bricks.ContainsKey($pk)) { [void]$sb.Append($(if ($bricks[$pk] -ge 2) { "$peach" + [char]0x2592 + [char]0x2592 } else { "$dim" + [char]0x2591 + [char]0x2591 })) }
                    else { [void]$sb.Append("  ") }
                }
                [void]$sb.Append("$cWall|$reset")
            }
            [void]$sb.Append("$esc[$($padTop + 2 + $rows);${padLeft}H$cWall$topB$reset")
            [void]$sb.Append("$esc[$($padTop + 3 + $rows);${padLeft}H$esc[2K$dim [WASD/Arrows] Move  [Space/Enter] Fire  [P] Pause  [T] Theme  [Esc] Menu$reset")
            [Console]::Write($sb.ToString())
            Start-Sleep -Milliseconds 55
        }

        if (-not $inMenu) {
            [int]$mRow = $padTop + 2 + [int]($rows / 2)
            $msg = " $endBanner  [R] Play Again  [Esc] Menu "
            [Console]::Write("$esc[$mRow;$($padLeft + [Math]::Max(2, [int](($boardW - $msg.Length) / 2)))H$red$msg$reset")
            while ($true) {
                $gk = [Console]::ReadKey($true)
                if ($gk.Key -eq 'Q') { return }
                if ($gk.Key -eq 'Escape') { $inMenu = $true; break }
                if ($gk.Key -eq 'R' -or $gk.Key -eq 'Enter' -or $gk.Key -eq 'Spacebar') { break }
            }
        }
    }
} finally {
    [Console]::Write("$esc[2J$esc[H$esc[?25h")
}