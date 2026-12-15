param(
    [ValidateSet("2p", "ai", "1p")]
    [string]$Mode = "2p",
    [ValidateSet("emerald", "cyber", "sunset", "lavender")]
    [string]$Theme = "sunset"
)

$esc   = [char]27
$reset = "$esc[0m"
$rand  = [System.Random]::new()

$themeOrder = @("emerald", "cyber", "sunset", "lavender")
$themes = @{
    "emerald"  = @{ Name = "Emerald";  P1 = "$esc[38;2;148;226;213m"; P2 = "$esc[38;2;166;227;161m"; Accent = "$esc[38;2;203;166;247m"; Wall = "$esc[38;2;108;112;134m" }
    "cyber"    = @{ Name = "Cyber";    P1 = "$esc[38;2;116;199;236m"; P2 = "$esc[38;2;245;194;231m"; Accent = "$esc[38;2;249;226;175m"; Wall = "$esc[38;2;137;180;250m" }
    "sunset"   = @{ Name = "Sunset";   P1 = "$esc[38;2;249;226;175m"; P2 = "$esc[38;2;250;179;135m"; Accent = "$esc[38;2;243;139;168m"; Wall = "$esc[38;2;235;160;172m" }
    "lavender" = @{ Name = "Lavender"; P1 = "$esc[38;2;180;190;254m"; P2 = "$esc[38;2;245;224;220m"; Accent = "$esc[38;2;203;166;247m"; Wall = "$esc[38;2;147;153;178m" }
}
$themeIdx = [Math]::Max(0, [Array]::IndexOf($themeOrder, $Theme))

$red     = "$esc[38;2;243;139;168m"
$yellow  = "$esc[38;2;249;226;175m"
$green   = "$esc[38;2;166;227;161m"
$sapph   = "$esc[38;2;116;199;236m"
$peach   = "$esc[38;2;250;179;135m"
$mauve   = "$esc[38;2;203;166;247m"
$text    = "$esc[38;2;205;214;244m"
$subtext = "$esc[38;2;166;173;200m"
$dim     = "$esc[38;2;88;91;112m"

$modeOrder  = @("2p", "ai", "1p")
$modeLabels = @{ "2p" = "2P BATTLE"; "ai" = "1P VS AI"; "1p" = "1P MONSTER HUNT" }
$modeIdx    = [Math]::Max(0, [Array]::IndexOf($modeOrder, $Mode))

$mapOrder  = @("classic", "warp", "ice", "factory", "tnt")
$mapLabels = @{
    "classic" = "Classic Grid"
    "warp"    = "Warp Chambers"
    "ice"     = "Ice Cavern"
    "factory" = "Conveyor Factory"
    "tnt"     = "TNT Fortress"
}
$mapIdx = 0

function Write-Centered([System.Text.StringBuilder]$sb, [int]$row, [int]$winW, [string]$plain, [string]$styled) {
    [int]$col = [Math]::Max(2, [int](($winW - $plain.Length) / 2))
    [void]$sb.Append("$esc[$row;${col}H$styled$reset")
}

function Get-SpiralPath([int]$cols, [int]$rows) {
    $list = [System.Collections.Generic.List[int]]::new()
    [int]$top = 0; [int]$bot = $rows - 1; [int]$left = 0; [int]$right = $cols - 1
    while ($top -le $bot -and $left -le $right) {
        for ($c = $left; $c -le $right; $c++) { $list.Add(($top * 1000) + $c) }
        $top++
        for ($r = $top; $r -le $bot; $r++) { $list.Add(($r * 1000) + $right) }
        $right--
        if ($top -le $bot) {
            for ($c = $right; $c -ge $left; $c--) { $list.Add(($bot * 1000) + $c) }
            $bot--
        }
        if ($left -le $right) {
            for ($r = $bot; $r -ge $top; $r--) { $list.Add(($r * 1000) + $left) }
            $left++
        }
    }
    return ,$list
}

[Console]::Write("$esc[?25l$esc[2J")
try {
    $inMenu = $true
    $p1Wins = 0; $p2Wins = 0; $stage = 1; $score = 0

    while ($true) {
        [int]$w = [Math]::Max(76, [int]$Host.UI.RawUI.WindowSize.Width)
        [int]$h = [Math]::Max(24, [int]$Host.UI.RawUI.WindowSize.Height)

        while ($inMenu) {
            [int]$w = [Math]::Max(76, [int]$Host.UI.RawUI.WindowSize.Width)
            [int]$h = [Math]::Max(24, [int]$Host.UI.RawUI.WindowSize.Height)
            [Console]::Write("$esc[2J")

            $curT = $themes[$themeOrder[$themeIdx]]
            $c1 = $curT.P1; $c2 = $curT.P2; $cAcc = $curT.Accent; $cWall = $curT.Wall

            [int]$boxW = 74
            [int]$bx = [Math]::Max(2, [int](($w - $boxW) / 2))
            [int]$by = [Math]::Max(1, [int](($h - 21) / 2))

            $sbM = New-Object System.Text.StringBuilder
            $topB = "+" + ("-" * ($boxW - 2)) + "+"
            [void]$sbM.Append("$esc[$by;${bx}H$cWall$topB$reset")
            for ($r = 1; $r -le 19; $r++) {
                [void]$sbM.Append("$esc[$($by + $r);${bx}H$cWall|$(" " * ($boxW - 2))|$reset")
            }
            [void]$sbM.Append("$esc[$($by + 20);${bx}H$cWall$topB$reset")

            Write-Centered $sbM ($by + 1) $w " ____   ___  __  __ ____  _____ ____  __  __    _    _   _ " "$cAcc ____   ___  __  __ ____  _____ ____  __  __    _    _   _ "
            Write-Centered $sbM ($by + 2) $w "| __ ) / _ \|  \/  | __ )| ____|  _ \|  \/  |  / \  | \ | |" "$c1| __ ) / _ \|  \/  | __ )| ____|  _ \|  \/  |  / \  | \ | |"
            Write-Centered $sbM ($by + 3) $w "|  _ \| | | | |\/| |  _ \|  _| | |_) | |\/| | / _ \ |  \| |" "$c2|  _ \| | | | |\/| |  _ \|  _| | |_) | |\/| | / _ \ |  \| |"
            Write-Centered $sbM ($by + 4) $w "| |_) | |_| | |  | | |_) | |___|  _ <| |  | |/ ___ \| |\  |" "$c1| |_) | |_| | |  | | |_) | |___|  _ <| |  | |/ ___ \| |\  |"
            Write-Centered $sbM ($by + 5) $w "|____/ \___/|_|  |_|____/|_____|_| \_\_|  |_/_/   \_\_| \_|" "$cAcc|____/ \___/|_|  |_|____/|_____|_| \_\_|  |_/_/   \_\_| \_|"

            $mPlain = ""; $mStyled = ""
            for ($i = 0; $i -lt $modeOrder.Count; $i++) {
                $lbl = $modeLabels[$modeOrder[$i]]
                if ($i -eq $modeIdx) { $mPlain += "[$lbl]  "; $mStyled += "$cAcc[$lbl]$reset  " }
                else { $mPlain += "$lbl  "; $mStyled += "$subtext$lbl$reset  " }
            }
            Write-Centered $sbM ($by + 7) $w $mPlain.TrimEnd() $mStyled.TrimEnd()

            $curMapKey = $mapOrder[$mapIdx]
            $mapDesc = switch ($curMapKey) {
                "classic" { "Balanced pillars, crates & TNT barrels." }
                "warp"    { "Teleporter pads () warp players & kicked bombs across the map!" }
                "ice"     { "Slippery ice ~~ makes you slide until hitting a wall or crate!" }
                "factory" { "Conveyor belts >> << ^^ vv push players & bombs automatically!" }
                "tnt"     { "Loaded with chain-reaction TNT barrels OO for massive blasts!" }
            }
            Write-Centered $sbM ($by + 9)  $w "Territory [M]: $($mapLabels[$curMapKey])   |   Theme [T]: $($curT.Name)" "$($text)Territory $dim[M]$($text): $yellow$($mapLabels[$curMapKey])$($text)   |   Theme $dim[T]$($text): $c1$($curT.Name)"
            Write-Centered $sbM ($by + 10) $w $mapDesc "$subtext$mapDesc"
            Write-Centered $sbM ($by + 12) $w "Items: +B Bomb +R Rng +K Kick +S Shld +D Det +P Pierce +M Mega" "$($subtext)Items: $sapph+B$($text) $red+R$($text) $yellow+K$($text) $green+S$($text) $mauve+D$($text) $peach+P$($text) $red+M"
            Write-Centered $sbM ($by + 14) $w "P1: [WASD] + [Space] Bomb + [E] Det  |  P2: [Arrows] + [Enter] + [M]" "$c1 P1: [WASD]+[Space]+[E]$($subtext)  |  $c2 P2: [Arrows]+[Enter]+[M]"
            Write-Centered $sbM ($by + 16) $w "TNT Barrels [OO] explode on contact with any blast!" "$($dim)TNT Barrels [OO] explode on contact with any blast!"
            Write-Centered $sbM ($by + 18) $w "Press [Enter] or [Space] to Start   [Q] Quit" "$green Press [Enter] or [Space] to Start   $dim[Q] Quit"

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
                'M'          { $mapIdx = ($mapIdx + 1) % $mapOrder.Count }
                'T'          { $themeIdx = ($themeIdx + 1) % $themeOrder.Count }
                'Enter'      { $inMenu = $false; $p1Wins = 0; $p2Wins = 0; $stage = 1; $score = 0 }
                'Spacebar'   { $inMenu = $false; $p1Wins = 0; $p2Wins = 0; $stage = 1; $score = 0 }
            }
        }

        [Console]::Write("$esc[2J")
        $activeMode = $modeOrder[$modeIdx]
        $activeMap  = $mapOrder[$mapIdx]
        $is2P   = ($activeMode -eq "2p")
        $isAI   = ($activeMode -eq "ai")
        $isDuel = ($is2P -or $isAI)

        [int]$cols = 23
        [int]$rows = 15
        [int]$boardW  = $cols * 2
        [int]$padLeft = [Math]::Max(2, [int](($w - ($boardW + 2)) / 2))
        [int]$padTop  = [Math]::Max(1, [int](($h - ($rows + 4)) / 2))

        $pillars     = [System.Collections.Generic.HashSet[int]]::new()
        $crates      = [System.Collections.Generic.HashSet[int]]::new()
        $barrels     = [System.Collections.Generic.HashSet[int]]::new()
        $iceTiles    = [System.Collections.Generic.HashSet[int]]::new()
        $conveyors   = @{} # pk -> @(dx, dy, glyph)
        $portals     = @{} # pk -> destPk
        $hiddenItems = @{}

        # Build Territory Layout
        for ($r = 0; $r -lt $rows; $r++) {
            for ($c = 0; $c -lt $cols; $c++) {
                [int]$pk = ($r * 1000) + $c
                $isPillar = $false
                switch ($activeMap) {
                    "classic" { if (($r % 2 -eq 1) -and ($c % 2 -eq 1)) { $isPillar = $true } }
                    "warp"    { if (($r % 2 -eq 1) -and ($c % 2 -eq 1) -and -not ($r -eq 7 -and ($c -eq 5 -or $c -eq 17))) { $isPillar = $true } }
                    "ice"     {
                        if (($r % 3 -eq 1) -and ($c % 3 -eq 1)) { $isPillar = $true }
                        elseif ($r -ge 2 -and $r -le ($rows - 3) -and $c -ge 2 -and $c -le ($cols - 3)) { [void]$iceTiles.Add($pk) }
                    }
                    "factory" {
                        if (($r % 2 -eq 1) -and ($c % 2 -eq 1) -and $r -ne 7 -and $c -ne 11) { $isPillar = $true }
                    }
                    "tnt"     {
                        if (($r % 2 -eq 1) -and ($c % 2 -eq 1) -and (($r + $c) % 4 -eq 2)) { $isPillar = $true }
                    }
                }
                if ($isPillar) { [void]$pillars.Add($pk) }
            }
        }

        # Territory-specific Mechanisms
        if ($activeMap -eq "warp") {
            $pA1 = (2 * 1000) + 20; $pA2 = (12 * 1000) + 2
            $pB1 = (2 * 1000) + 2;  $pB2 = (12 * 1000) + 20
            $portals[$pA1] = $pA2; $portals[$pA2] = $pA1
            $portals[$pB1] = $pB2; $portals[$pB2] = $pB1
            foreach ($pp in $portals.Keys) { [void]$pillars.Remove($pp) }
        }
        if ($activeMap -eq "factory") {
            for ($c = 3; $c -le 19; $c++) {
                if ($c -lt 11) { $conveyors[(7 * 1000) + $c] = @(1, 0, ">>") }
                elseif ($c -gt 11) { $conveyors[(7 * 1000) + $c] = @(-1, 0, "<<") }
            }
            for ($r = 2; $r -le 12; $r++) {
                if ($r -lt 7) { $conveyors[($r * 1000) + 11] = @(0, 1, "vv") }
                elseif ($r -gt 7) { $conveyors[($r * 1000) + 11] = @(0, -1, "^^") }
            }
            foreach ($cp in $conveyors.Keys) { [void]$pillars.Remove($cp) }
        }

        # Populate Crates & TNT Barrels
        [double]$crateChance = if ($activeMap -eq "tnt") { 0.44 } elseif ($activeMap -eq "ice") { 0.42 } else { 0.50 }
        [double]$tntChance   = if ($activeMap -eq "tnt") { 0.14 } else { 0.04 }
        for ($r = 0; $r -lt $rows; $r++) {
            for ($c = 0; $c -lt $cols; $c++) {
                [int]$pk = ($r * 1000) + $c
                if ($pillars.Contains($pk) -or $portals.ContainsKey($pk) -or $conveyors.ContainsKey($pk)) { continue }
                $nearP1 = ($r -le 1 -and $c -le 1)
                $nearP2 = ($r -ge ($rows - 2) -and $c -ge ($cols - 2))
                if ($nearP1 -or $nearP2) { continue }
                $roll = $rand.NextDouble()
                if ($roll -lt $tntChance) { [void]$barrels.Add($pk) }
                elseif ($roll -lt ($tntChance + $crateChance)) { [void]$crates.Add($pk) }
            }
        }

        $crateArr = @($crates)
        if ($crateArr.Count -gt 0) {
            if (-not $isDuel) {
                $exitPk = $crateArr[$rand.Next(0, $crateArr.Count)]
                $hiddenItems[$exitPk] = "EXIT"
            }
            $uPool = @("B", "B", "R", "R", "K", "S", "D", "P", "M")
            foreach ($cpk in $crateArr) {
                if (-not $hiddenItems.ContainsKey($cpk) -and $rand.NextDouble() -lt 0.30) {
                    $hiddenItems[$cpk] = $uPool[$rand.Next(0, $uPool.Count)]
                }
            }
        }

        $p1 = @{ X = 0; Y = 0; MaxBombs = 1; Range = 2; CanKick = $false; Shield = $false; Remote = $false; Pierce = $false; Mega = $false; Invuln = 0; WarpCD = 0; Alive = $true }
        $p2 = @{ X = $cols - 1; Y = $rows - 1; MaxBombs = 1; Range = 2; CanKick = $false; Shield = $false; Remote = $false; Pierce = $false; Mega = $false; Invuln = 0; WarpCD = 0; Alive = $isDuel }

        $monsters = [System.Collections.Generic.List[hashtable]]::new()
        if (-not $isDuel) {
            [int]$mCount = [Math]::Min(10, 4 + $stage)
            for ($m = 0; $m -lt $mCount; $m++) {
                for ($att = 0; $att -lt 100; $att++) {
                    [int]$mx = $rand.Next(3, $cols); [int]$my = $rand.Next(3, $rows)
                    [int]$mpk = ($my * 1000) + $mx
                    if (-not $pillars.Contains($mpk) -and -not $crates.Contains($mpk) -and -not $barrels.Contains($mpk)) {
                        $monsters.Add(@{ X = $mx; Y = $my; Dir = $rand.Next(0, 4); Chaser = ($m -lt [int]($stage / 2)) })
                        break
                    }
                }
            }
        }

        $bombs      = [System.Collections.Generic.List[hashtable]]::new()
        $explosions = [System.Collections.Generic.List[hashtable]]::new()
        $revealed   = @{}
        $spiralPath = Get-SpiralPath $cols $rows
        [int]$spiralIdx = 0

        function Test-SolidTile([int]$tx, [int]$ty) {
            if ($tx -lt 0 -or $tx -ge $cols -or $ty -lt 0 -or $ty -ge $rows) { return $true }
            [int]$tpk = ($ty * 1000) + $tx
            if ($pillars.Contains($tpk) -or $crates.Contains($tpk) -or $barrels.Contains($tpk)) { return $true }
            return $false
        }

        function Has-BombAt([int]$tx, [int]$ty) {
            foreach ($bm in $bombs) { if ($bm.X -eq $tx -and $bm.Y -eq $ty) { return $true } }
            return $false
        }

        function Place-Bomb($pl, [int]$ownerId) {
            if (-not $pl.Alive) { return }
            [int]$activeCnt = 0
            foreach ($bm in $bombs) { if ($bm.Owner -eq $ownerId) { $activeCnt++ } }
            if ($activeCnt -ge $pl.MaxBombs) { return }
            if (Has-BombAt $pl.X $pl.Y) { return }
            $bombs.Add(@{ X = $pl.X; Y = $pl.Y; Owner = $ownerId; Range = $pl.Range; Pierce = $pl.Pierce; Mega = $pl.Mega; Timer = 38; DX = 0; DY = 0 })
        }

        function Trigger-Remote($pl, [int]$ownerId) {
            if (-not $pl.Remote) { return }
            foreach ($bm in $bombs) { if ($bm.Owner -eq $ownerId -and $bm.Timer -gt 1) { $bm.Timer = 1 } }
        }

        function Apply-Pickup($pl, [int]$pk) {
            if ($revealed.ContainsKey($pk)) {
                $ut = $revealed[$pk]
                if ($ut -ne "EXIT") {
                    switch ($ut) {
                        "B" { $pl.MaxBombs = [Math]::Min(6, $pl.MaxBombs + 1) }
                        "R" { $pl.Range    = [Math]::Min(8, $pl.Range + 1) }
                        "K" { $pl.CanKick  = $true }
                        "S" { $pl.Shield   = $true }
                        "D" { $pl.Remote   = $true }
                        "P" { $pl.Pierce   = $true }
                        "M" { $pl.Mega     = $true }
                    }
                    $score += 50
                    $revealed.Remove($pk)
                }
            }
        }

        function Try-MovePlayer($pl, [int]$dx, [int]$dy) {
            if (-not $pl.Alive) { return }
            [int]$nx = $pl.X + $dx; [int]$ny = $pl.Y + $dy
            if (Test-SolidTile $nx $ny) { return }
            foreach ($bm in $bombs) {
                if ($bm.X -eq $nx -and $bm.Y -eq $ny) {
                    if ($pl.CanKick) { $bm.DX = $dx; $bm.DY = $dy }
                    return
                }
            }
            $pl.X = $nx; $pl.Y = $ny
            [int]$npk = ($ny * 1000) + $nx
            Apply-Pickup $pl $npk

            # Ice sliding (slide up to 3 extra tiles if on ice)
            [int]$slide = 0
            while ($iceTiles.Contains(($pl.Y * 1000) + $pl.X) -and $slide -lt 3) {
                [int]$sx = $pl.X + $dx; [int]$sy = $pl.Y + $dy
                if ((Test-SolidTile $sx $sy) -or (Has-BombAt $sx $sy)) { break }
                $pl.X = $sx; $pl.Y = $sy
                Apply-Pickup $pl (($pl.Y * 1000) + $pl.X)
                $slide++
            }

            # Teleporter pad
            [int]$curPk = ($pl.Y * 1000) + $pl.X
            if ($pl.WarpCD -le 0 -and $portals.ContainsKey($curPk)) {
                [int]$dest = $portals[$curPk]
                $pl.X = $dest % 1000; $pl.Y = [int][Math]::Floor($dest / 1000)
                $pl.WarpCD = 12
            }
        }

        function Detonate-At([int]$cx, [int]$cy, [int]$range, [bool]$pierce, [bool]$mega) {
            $explosions.Add(@{ X = $cx; Y = $cy; Timer = 10 })
            if ($mega) {
                for ($ox = -1; $ox -le 1; $ox++) {
                    for ($oy = -1; $oy -le 1; $oy++) {
                        [int]$mx = $cx + $ox; [int]$my = $cy + $oy
                        if ($mx -ge 0 -and $mx -lt $cols -and $my -ge 0 -and $my -lt $rows) {
                            [int]$mpk = ($my * 1000) + $mx
                            if (-not $pillars.Contains($mpk)) {
                                $explosions.Add(@{ X = $mx; Y = $my; Timer = 10 })
                                if ($crates.Contains($mpk)) {
                                    [void]$crates.Remove($mpk); $score += 10
                                    if ($hiddenItems.ContainsKey($mpk)) { $revealed[$mpk] = $hiddenItems[$mpk]; $hiddenItems.Remove($mpk) }
                                }
                            }
                        }
                    }
                }
            }
            foreach ($dir in @(@(0,-1), @(1,0), @(0,1), @(-1,0))) {
                for ($step = 1; $step -le $range; $step++) {
                    [int]$ex = $cx + ($dir[0] * $step); [int]$ey = $cy + ($dir[1] * $step)
                    if ($ex -lt 0 -or $ex -ge $cols -or $ey -lt 0 -or $ey -ge $rows) { break }
                    [int]$epk = ($ey * 1000) + $ex
                    if ($pillars.Contains($epk)) { break }
                    $explosions.Add(@{ X = $ex; Y = $ey; Timer = 10 })
                    foreach ($otherB in $bombs) {
                        if ($otherB.X -eq $ex -and $otherB.Y -eq $ey -and $otherB.Timer -gt 1) { $otherB.Timer = 1 }
                    }
                    if ($barrels.Contains($epk)) {
                        [void]$barrels.Remove($epk)
                        Detonate-At $ex $ey 3 $false $false
                        break
                    }
                    if ($crates.Contains($epk)) {
                        [void]$crates.Remove($epk); $score += 10
                        if ($hiddenItems.ContainsKey($epk)) { $revealed[$epk] = $hiddenItems[$epk]; $hiddenItems.Remove($epk) }
                        if (-not $pierce) { break }
                    }
                }
            }
        }

        # --- SMART BFS AI ---
        function Get-DangerSet($extraBomb) {
            $dSet = [System.Collections.Generic.HashSet[int]]::new()
            foreach ($ex in $explosions) { [void]$dSet.Add(($ex.Y * 1000) + $ex.X) }
            $allBombs = [System.Collections.Generic.List[hashtable]]::new()
            foreach ($bm in $bombs) { $allBombs.Add($bm) }
            if ($null -ne $extraBomb) { $allBombs.Add($extraBomb) }
            foreach ($bm in $allBombs) {
                [void]$dSet.Add(($bm.Y * 1000) + $bm.X)
                if ($bm.Mega) {
                    for ($ox = -1; $ox -le 1; $ox++) {
                        for ($oy = -1; $oy -le 1; $oy++) {
                            [int]$mx = $bm.X + $ox; [int]$my = $bm.Y + $oy
                            if ($mx -ge 0 -and $mx -lt $cols -and $my -ge 0 -and $my -lt $rows) { [void]$dSet.Add(($my * 1000) + $mx) }
                        }
                    }
                }
                foreach ($dir in @(@(0,-1), @(1,0), @(0,1), @(-1,0))) {
                    for ($step = 1; $step -le $bm.Range; $step++) {
                        [int]$ex = $bm.X + ($dir[0] * $step); [int]$ey = $bm.Y + ($dir[1] * $step)
                        if ($ex -lt 0 -or $ex -ge $cols -or $ey -lt 0 -or $ey -ge $rows) { break }
                        [int]$epk = ($ey * 1000) + $ex
                        if ($pillars.Contains($epk)) { break }
                        [void]$dSet.Add($epk)
                        if (($crates.Contains($epk) -or $barrels.Contains($epk)) -and (-not $bm.Pierce)) { break }
                    }
                }
            }
            return ,$dSet
        }

        function Find-SafeStep([int]$startX, [int]$startY, $dangerSet, [int]$maxDepth) {
            $q = [System.Collections.Generic.Queue[int[]]]::new()
            $vis = [System.Collections.Generic.HashSet[int]]::new()
            [void]$vis.Add(($startY * 1000) + $startX)
            foreach ($d in @(@(0,-1), @(1,0), @(0,1), @(-1,0))) {
                [int]$nx = $startX + $d[0]; [int]$ny = $startY + $d[1]
                if ((Test-SolidTile $nx $ny) -or (Has-BombAt $nx $ny)) { continue }
                [int]$npk = ($ny * 1000) + $nx
                [void]$vis.Add($npk)
                $q.Enqueue([int[]]@($nx, $ny, $d[0], $d[1], 1))
            }
            while ($q.Count -gt 0) {
                $cur = $q.Dequeue()
                [int]$cx = $cur[0]; [int]$cy = $cur[1]; [int]$fDX = $cur[2]; [int]$fDY = $cur[3]; [int]$dep = $cur[4]
                if (-not $dangerSet.Contains(($cy * 1000) + $cx)) { return @($fDX, $fDY) }
                if ($dep -ge $maxDepth) { continue }
                foreach ($d in @(@(0,-1), @(1,0), @(0,1), @(-1,0))) {
                    [int]$nx = $cx + $d[0]; [int]$ny = $cy + $d[1]
                    if ((Test-SolidTile $nx $ny) -or (Has-BombAt $nx $ny)) { continue }
                    [int]$npk = ($ny * 1000) + $nx
                    if ($vis.Contains($npk)) { continue }
                    [void]$vis.Add($npk)
                    $q.Enqueue([int[]]@($nx, $ny, $fDX, $fDY, ($dep + 1)))
                }
            }
            return $null
        }

        function Step-AI {
            if (-not $p2.Alive) { return }
            $danger = Get-DangerSet $null
            [int]$curPk = ($p2.Y * 1000) + $p2.X

            # 1. If standing in danger, immediately follow BFS escape route
            if ($danger.Contains($curPk)) {
                $escStep = Find-SafeStep $p2.X $p2.Y $danger 6
                if ($null -ne $escStep) { Try-MovePlayer $p2 $escStep[0] $escStep[1] }
                return
            }

            # 2. Check if next to P1, a crate, or a TNT barrel -> only plant if BFS confirms escape!
            $hasTarget = ([Math]::Abs($p1.X - $p2.X) + [Math]::Abs($p1.Y - $p2.Y)) -le 2
            if (-not $hasTarget) {
                foreach ($d in @(@(0,-1), @(1,0), @(0,1), @(-1,0))) {
                    [int]$tpk = (($p2.Y + $d[1]) * 1000) + ($p2.X + $d[0])
                    if ($crates.Contains($tpk) -or $barrels.Contains($tpk)) { $hasTarget = $true; break }
                }
            }
            if ($hasTarget -and (-not (Has-BombAt $p2.X $p2.Y)) -and $rand.NextDouble() -lt 0.45) {
                $hypo = @{ X = $p2.X; Y = $p2.Y; Range = $p2.Range; Pierce = $p2.Pierce; Mega = $p2.Mega }
                $futureDanger = Get-DangerSet $hypo
                $canEscape = Find-SafeStep $p2.X $p2.Y $futureDanger 5
                if ($null -ne $canEscape) {
                    Place-Bomb $p2 2
                    return
                }
            }

            # 3. Grab adjacent safe powerup, otherwise move safely toward P1
            $bestDir = $null; $bestScore = 9999
            foreach ($d in @(@(0,-1), @(1,0), @(0,1), @(-1,0))) {
                [int]$nx = $p2.X + $d[0]; [int]$ny = $p2.Y + $d[1]
                if ((Test-SolidTile $nx $ny) -or (Has-BombAt $nx $ny)) { continue }
                [int]$npk = ($ny * 1000) + $nx
                if ($danger.Contains($npk)) { continue }
                if ($revealed.ContainsKey($npk)) { Try-MovePlayer $p2 $d[0] $d[1]; return }
                [int]$dist = [Math]::Abs($nx - $p1.X) + [Math]::Abs($ny - $p1.Y) + $rand.Next(0, 3)
                if ($dist -lt $bestScore) { $bestScore = $dist; $bestDir = $d }
            }
            if ($null -ne $bestDir) { Try-MovePlayer $p2 $bestDir[0] $bestDir[1] }
        }

        function Hit-Player($pl) {
            if ($pl.Invuln -gt 0) { return }
            if ($pl.Shield) { $pl.Shield = $false; $pl.Invuln = 25 }
            else { $pl.Alive = $false }
        }

        $paused = $false; $gameOver = $false; $endBanner = ""; $stageCleared = $false
        $tick = 0; $roundStart = Get-Date

        while (-not $gameOver) {
            while ([Console]::KeyAvailable) {
                $k = [Console]::ReadKey($true)
                switch ($k.Key) {
                    'Q'          { return }
                    'Escape'     { $inMenu = $true; $gameOver = $true }
                    'P'          { $paused = -not $paused }
                    'T'          { $themeIdx = ($themeIdx + 1) % $themeOrder.Count }
                    'W'          { if (-not $paused) { Try-MovePlayer $p1 0 -1 } }
                    'S'          { if (-not $paused) { Try-MovePlayer $p1 0 1 } }
                    'A'          { if (-not $paused) { Try-MovePlayer $p1 -1 0 } }
                    'D'          { if (-not $paused) { Try-MovePlayer $p1 1 0 } }
                    'Spacebar'   { if (-not $paused) { Place-Bomb $p1 1 } }
                    'E'          { if (-not $paused) { Trigger-Remote $p1 1 } }
                    'UpArrow'    { if (-not $paused) { if ($is2P) { Try-MovePlayer $p2 0 -1 } else { Try-MovePlayer $p1 0 -1 } } }
                    'DownArrow'  { if (-not $paused) { if ($is2P) { Try-MovePlayer $p2 0 1 }  else { Try-MovePlayer $p1 0 1 } } }
                    'LeftArrow'  { if (-not $paused) { if ($is2P) { Try-MovePlayer $p2 -1 0 } else { Try-MovePlayer $p1 -1 0 } } }
                    'RightArrow' { if (-not $paused) { if ($is2P) { Try-MovePlayer $p2 1 0 }  else { Try-MovePlayer $p1 1 0 } } }
                    'Enter'      { if (-not $paused) { if ($is2P) { Place-Bomb $p2 2 } else { Place-Bomb $p1 1 } } }
                    'M'          { if (-not $paused) { if ($is2P) { Trigger-Remote $p2 2 } else { Trigger-Remote $p1 1 } } }
                }
            }
            if ($inMenu) { break }

            if (-not $paused) {
                $tick++
                if ($p1.Invuln -gt 0) { $p1.Invuln-- }
                if ($p2.Invuln -gt 0) { $p2.Invuln-- }
                if ($p1.WarpCD -gt 0) { $p1.WarpCD-- }
                if ($p2.WarpCD -gt 0) { $p2.WarpCD-- }

                # Conveyor Belts push players & bombs
                if ($conveyors.Count -gt 0 -and ($tick % 5 -eq 0)) {
                    foreach ($pl in @($p1, $p2)) {
                        if (-not $pl.Alive) { continue }
                        [int]$ppk = ($pl.Y * 1000) + $pl.X
                        if ($conveyors.ContainsKey($ppk)) {
                            $cv = $conveyors[$ppk]
                            Try-MovePlayer $pl $cv[0] $cv[1]
                        }
                    }
                    foreach ($bm in $bombs) {
                        [int]$bpk = ($bm.Y * 1000) + $bm.X
                        if ($conveyors.ContainsKey($bpk)) {
                            $cv = $conveyors[$bpk]
                            [int]$nx = $bm.X + $cv[0]; [int]$ny = $bm.Y + $cv[1]
                            if (-not (Test-SolidTile $nx $ny)) { $bm.X = $nx; $bm.Y = $ny }
                        }
                    }
                }

                # Sudden Death (2P & AI after 45s)
                [double]$elapsed = ((Get-Date) - $roundStart).TotalSeconds
                $suddenDeath = ($isDuel -and $elapsed -ge 45.0)
                if ($suddenDeath -and ($tick % 4 -eq 0) -and $spiralIdx -lt $spiralPath.Count) {
                    [int]$spk = $spiralPath[$spiralIdx]; $spiralIdx++
                    [void]$pillars.Add($spk); [void]$crates.Remove($spk); [void]$barrels.Remove($spk); $revealed.Remove($spk)
                    if ((($p1.Y * 1000) + $p1.X) -eq $spk) { $p1.Alive = $false }
                    if ($isDuel -and (($p2.Y * 1000) + $p2.X) -eq $spk) { $p2.Alive = $false }
                }

                # Smart AI Step
                if ($isAI -and ($tick % 4 -eq 0)) { Step-AI }

                # Update Bombs
                for ($bi = $bombs.Count - 1; $bi -ge 0; $bi--) {
                    $bm = $bombs[$bi]
                    if (($bm.DX -ne 0 -or $bm.DY -ne 0) -and ($tick % 2 -eq 0)) {
                        [int]$bx2 = $bm.X + $bm.DX; [int]$by2 = $bm.Y + $bm.DY
                        if (-not (Test-SolidTile $bx2 $by2)) {
                            $bm.X = $bx2; $bm.Y = $by2
                            [int]$bpk2 = ($by2 * 1000) + $bx2
                            if ($portals.ContainsKey($bpk2)) {
                                [int]$dest = $portals[$bpk2]
                                $bm.X = $dest % 1000; $bm.Y = [int][Math]::Floor($dest / 1000)
                                $bm.DX = 0; $bm.DY = 0
                            }
                        } else { $bm.DX = 0; $bm.DY = 0 }
                    }
                    $bm.Timer--
                    if ($bm.Timer -le 0) {
                        Detonate-At $bm.X $bm.Y $bm.Range $bm.Pierce $bm.Mega
                        $bombs.RemoveAt($bi)
                    }
                }

                # Move Monsters (1P)
                if (-not $isDuel -and ($tick % 6 -eq 0)) {
                    foreach ($m in $monsters) {
                        if ($m.Chaser -and $rand.NextDouble() -lt 0.65) {
                            if ([Math]::Abs($p1.X - $m.X) -ge [Math]::Abs($p1.Y - $m.Y)) { $m.Dir = if ($p1.X -gt $m.X) { 1 } else { 3 } }
                            else { $m.Dir = if ($p1.Y -gt $m.Y) { 2 } else { 0 } }
                        } elseif ($rand.NextDouble() -lt 0.3) { $m.Dir = $rand.Next(0, 4) }
                        $dx = 0; $dy = 0
                        switch ($m.Dir) { 0 { $dy = -1 } 1 { $dx = 1 } 2 { $dy = 1 } 3 { $dx = -1 } }
                        [int]$nx = $m.X + $dx; [int]$ny = $m.Y + $dy
                        if (-not (Test-SolidTile $nx $ny)) { $m.X = $nx; $m.Y = $ny }
                        else { $m.Dir = $rand.Next(0, 4) }
                        if ($m.X -eq $p1.X -and $m.Y -eq $p1.Y) { Hit-Player $p1 }
                    }
                }

                # Update Explosions & Check Hits
                $expSet = [System.Collections.Generic.HashSet[int]]::new()
                for ($ei = $explosions.Count - 1; $ei -ge 0; $ei--) {
                    $ex = $explosions[$ei]
                    [void]$expSet.Add(($ex.Y * 1000) + $ex.X)
                    $ex.Timer--
                    if ($ex.Timer -le 0) { $explosions.RemoveAt($ei) }
                }

                if ($expSet.Contains(($p1.Y * 1000) + $p1.X)) { Hit-Player $p1 }
                if ($isDuel -and $expSet.Contains(($p2.Y * 1000) + $p2.X)) { Hit-Player $p2 }

                if ($isDuel) {
                    if (-not $p1.Alive -and -not $p2.Alive) { $gameOver = $true; $endBanner = "DOUBLE KO! DRAW!" }
                    elseif (-not $p1.Alive) {
                        $p2Wins++; $gameOver = $true
                        $rival = if ($isAI) { "AI" } else { "P2" }
                        $endBanner = if ($p2Wins -ge 2) { "$rival WINS THE MATCH ($p1Wins-$p2Wins)!" } else { "$rival WINS ROUND ($p1Wins-$p2Wins)!" }
                    } elseif (-not $p2.Alive) {
                        $p1Wins++; $gameOver = $true
                        $endBanner = if ($p1Wins -ge 2) { "P1 WINS THE MATCH ($p1Wins-$p2Wins)!" } else { "P1 WINS ROUND ($p1Wins-$p2Wins)!" }
                    }
                } else {
                    if (-not $p1.Alive) { $gameOver = $true; $endBanner = "GAME OVER! SCORE: $score" }
                    for ($mi = $monsters.Count - 1; $mi -ge 0; $mi--) {
                        $m = $monsters[$mi]
                        if ($expSet.Contains(($m.Y * 1000) + $m.X)) { $monsters.RemoveAt($mi); $score += 100 }
                    }
                    [int]$p1pk = ($p1.Y * 1000) + $p1.X
                    if ($monsters.Count -eq 0 -and $revealed.ContainsKey($p1pk) -and $revealed[$p1pk] -eq "EXIT") {
                        $stageCleared = $true; $gameOver = $true; $score += 300
                        $endBanner = "STAGE $stage CLEARED! SCORE: $score"
                    }
                }
            }

            # --- RENDER ---
            $curT = $themes[$themeOrder[$themeIdx]]
            $c1 = $curT.P1; $c2 = $curT.P2; $cAcc = $curT.Accent; $cWall = $curT.Wall

            $sb = New-Object System.Text.StringBuilder
            $pauseTag = if ($paused) { " $yellow[PAUSED]" } else { "" }
            if ($isDuel) {
                $sdTag = if ($suddenDeath) { " $red[SUDDEN DEATH]" } else { " $dim" + [int]([Math]::Max(0, 45 - $elapsed)) + "s" }
                $rLbl = if ($isAI) { "AI" } else { "P2" }
                [void]$sb.Append("$esc[$padTop;${padLeft}H$esc[2K$cAcc $($mapLabels[$activeMap])  $p1Wins-$p2Wins  $c1 P1(B:$($p1.MaxBombs) R:$($p1.Range))  $c2 $rLbl(B:$($p2.MaxBombs) R:$($p2.Range))$sdTag$pauseTag$reset")
            } else {
                [void]$sb.Append("$esc[$padTop;${padLeft}H$esc[2K$cAcc STAGE $stage ($($mapLabels[$activeMap]))  $($text)Score: $yellow$score  $($text)Ghosts: $red$($monsters.Count)$pauseTag$reset")
            }

            $topB = "+" + ("-" * $boardW) + "+"
            [void]$sb.Append("$esc[$($padTop + 1);${padLeft}H$cWall$topB$reset")

            $bombMap = @{}; foreach ($bm in $bombs) { $bombMap[($bm.Y * 1000) + $bm.X] = $bm }
            $monMap  = @{}; foreach ($m in $monsters) { $monMap[($m.Y * 1000) + $m.X] = $m }

            for ($r = 0; $r -lt $rows; $r++) {
                [int]$scrRow = $padTop + 2 + $r
                [void]$sb.Append("$esc[$scrRow;${padLeft}H$cWall|$reset")
                [int]$rBase = $r * 1000
                for ($c = 0; $c -lt $cols; $c++) {
                    [int]$pk = $rBase + $c
                    if ($expSet -and $expSet.Contains($pk)) { [void]$sb.Append("$red**") }
                    elseif ($p1.Alive -and $r -eq $p1.Y -and $c -eq $p1.X) { [void]$sb.Append("$(if ($p1.Shield) { $green } else { $c1 })@1") }
                    elseif ($isDuel -and $p2.Alive -and $r -eq $p2.Y -and $c -eq $p2.X) { [void]$sb.Append("$(if ($p2.Shield) { $green } else { $c2 })$(if ($isAI) { 'AI' } else { '@2' })") }
                    elseif ($bombMap.ContainsKey($pk)) {
                        [int]$sec = [Math]::Max(1, [int][Math]::Ceiling($bombMap[$pk].Timer / 13.0))
                        [void]$sb.Append("$yellow" + "o$sec")
                    }
                    elseif ($monMap.ContainsKey($pk)) {
                        if ($monMap[$pk].Chaser) { [void]$sb.Append("$red@@") } else { [void]$sb.Append("$mauve" + "oo") }
                    }
                    elseif ($pillars.Contains($pk)) { [void]$sb.Append("$cWall" + [char]0x2588 + [char]0x2588) }
                    elseif ($barrels.Contains($pk)) { [void]$sb.Append("$red" + "OO") }
                    elseif ($crates.Contains($pk)) { [void]$sb.Append("$peach" + [char]0x2592 + [char]0x2592) }
                    elseif ($revealed.ContainsKey($pk)) {
                        $rv = $revealed[$pk]
                        if ($rv -eq "EXIT") { [void]$sb.Append("$green[]") }
                        else { [void]$sb.Append("$sapph+$rv") }
                    }
                    elseif ($portals.ContainsKey($pk)) { [void]$sb.Append("$sapph()") }
                    elseif ($conveyors.ContainsKey($pk)) { [void]$sb.Append("$yellow$($conveyors[$pk][2])") }
                    elseif ($iceTiles.Contains($pk)) { [void]$sb.Append("$sapph~~") }
                    else { [void]$sb.Append("  ") }
                }
                [void]$sb.Append("$cWall|$reset")
            }

            [int]$botRow = $padTop + 2 + $rows
            [void]$sb.Append("$esc[$botRow;${padLeft}H$cWall$topB$reset")
            $ctrl = if ($is2P) { "[P1: WASD+Space+E] [P2: Arrows+Enter+M] [P] Pause [T] Theme [Esc] Menu" } else { "[WASD/Arrows] Move [Space] Bomb [E] Detonate [P] Pause [T] Theme [Esc] Menu" }
            [void]$sb.Append("$esc[$($botRow + 1);${padLeft}H$esc[2K$dim $ctrl$reset")
            [Console]::Write($sb.ToString())

            Start-Sleep -Milliseconds 50
        }

        if (-not $inMenu) {
            [int]$mRow = $padTop + 2 + [int]($rows / 2)
            $nextTxt = if ($stageCleared) { "[Enter] Next Stage" } elseif ($isDuel -and ($p1Wins -ge 2 -or $p2Wins -ge 2)) { "[Enter] New Match" } else { "[Enter] Next Round" }
            $msg = " $endBanner  $nextTxt  [Esc] Menu "
            [int]$mCol = $padLeft + [Math]::Max(2, [int](($boardW - $msg.Length) / 2))
            [Console]::Write("$esc[$mRow;${mCol}H$yellow$msg$reset")
            while ($true) {
                $gk = [Console]::ReadKey($true)
                if ($gk.Key -eq 'Q') { return }
                if ($gk.Key -eq 'Escape') { $inMenu = $true; break }
                if ($gk.Key -eq 'R' -or $gk.Key -eq 'Enter' -or $gk.Key -eq 'Spacebar') {
                    if ($stageCleared) { $stage++; $mapIdx = ($mapIdx + 1) % $mapOrder.Count }
                    elseif (-not $isDuel) { $stage = 1; $score = 0 }
                    elseif ($p1Wins -ge 2 -or $p2Wins -ge 2) { $p1Wins = 0; $p2Wins = 0 }
                    break
                }
            }
        }
    }
} finally {
    [Console]::Write("$esc[2J$esc[H$esc[?25h")
}