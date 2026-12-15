param(
    [ValidateSet("endless", "cruise", "2p")]
    [string]$Mode = "endless",
    [ValidateSet("emerald", "cyber", "sunset", "lavender")]
    [string]$Theme = "cyber"
)

$esc   = [char]27
$reset = "$esc[0m"
$rand  = [System.Random]::new()

$baseDir = if (-not [string]::IsNullOrWhiteSpace($PSScriptRoot)) { $PSScriptRoot } else { (Get-Location).Path }
$hsFile  = Join-Path $baseDir ".highway_hs.json"
$highScore = 0
if (Test-Path $hsFile) { try { $highScore = [int](Get-Content $hsFile -Raw | ConvertFrom-Json).HighScore } catch {} }
function Save-HighScore([int]$val, [string]$path) { try { [pscustomobject]@{ HighScore = $val } | ConvertTo-Json | Set-Content $path -Encoding UTF8 } catch {} }

$themeOrder = @("emerald", "cyber", "sunset", "lavender")
$themes = @{
    "emerald"  = @{ Name = "Emerald";  P1 = "$esc[38;2;148;226;213m"; P2 = "$esc[38;2;166;227;161m"; Accent = "$esc[38;2;203;166;247m"; Wall = "$esc[38;2;108;112;134m" }
    "cyber"    = @{ Name = "Cyber";    P1 = "$esc[38;2;116;199;236m"; P2 = "$esc[38;2;245;194;231m"; Accent = "$esc[38;2;249;226;175m"; Wall = "$esc[38;2;137;180;250m" }
    "sunset"   = @{ Name = "Sunset";   P1 = "$esc[38;2;249;226;175m"; P2 = "$esc[38;2;250;179;135m"; Accent = "$esc[38;2;243;139;168m"; Wall = "$esc[38;2;235;160;172m" }
    "lavender" = @{ Name = "Lavender"; P1 = "$esc[38;2;180;190;254m"; P2 = "$esc[38;2;245;224;220m"; Accent = "$esc[38;2;203;166;247m"; Wall = "$esc[38;2;147;153;178m" }
}
$themeIdx = [Math]::Max(0, [Array]::IndexOf($themeOrder, $Theme))

$red = "$esc[38;2;243;139;168m"; $yellow = "$esc[38;2;249;226;175m"; $green = "$esc[38;2;166;227;161m"
$sapph = "$esc[38;2;116;199;236m"; $mauve = "$esc[38;2;203;166;247m"; $text = "$esc[38;2;205;214;244m"
$subtext = "$esc[38;2;166;173;200m"; $dim = "$esc[38;2;88;91;112m"

$modeOrder  = @("endless", "cruise", "2p")
$modeLabels = @{ "endless" = "1P ENDLESS"; "cruise" = "1P CHILL CRUISE"; "2p" = "2P SPLIT-LANE DUEL" }
$modeIdx    = [Math]::Max(0, [Array]::IndexOf($modeOrder, $Mode))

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
            $curT = $themes[$themeOrder[$themeIdx]]; $c1 = $curT.P1; $c2 = $curT.P2; $cAcc = $curT.Accent; $cWall = $curT.Wall

            [int]$boxW = 72
            [int]$bx = [Math]::Max(2, [int](($w - $boxW) / 2))
            [int]$by = [Math]::Max(1, [int](($h - 19) / 2))

            $sbM = New-Object System.Text.StringBuilder
            $topB = "+" + ("-" * ($boxW - 2)) + "+"
            [void]$sbM.Append("$esc[$by;${bx}H$cWall$topB$reset")
            for ($r = 1; $r -le 17; $r++) { [void]$sbM.Append("$esc[$($by + $r);${bx}H$cWall|$(" " * ($boxW - 2))|$reset") }
            [void]$sbM.Append("$esc[$($by + 18);${bx}H$cWall$topB$reset")

            Write-Centered $sbM ($by + 1) $w " _   _ _____ ___  _   _   _   _ ___ ____ _   _ __        ___ __   __" "$cAcc _   _ _____ ___  _   _   _   _ ___ ____ _   _ __        ___ __   __"
            Write-Centered $sbM ($by + 2) $w "| \ | | ____/ _ \| \ | | | | | |_ _/ ___| | | |\ \      / / \\ \ / /" "$c1| \ | | ____/ _ \| \ | | | | | |_ _/ ___| | | |\ \      / / \\ \ / /"
            Write-Centered $sbM ($by + 3) $w "|  \| |  _|| | | |  \| | | |_| || | |  _| |_| | \ \ /\ / / _ \\ V / " "$c2|  \| |  _|| | | |  \| | | |_| || | |  _| |_| | \ \ /\ / / _ \\ V / "
            Write-Centered $sbM ($by + 4) $w "| |\  | |__| |_| | |\  | |  _  || | |_| |  _  |  \ V  V / ___ \| |  " "$c1| |\  | |__| |_| | |\  | |  _  || | |_| |  _  |  \ V  V / ___ \| |  "
            Write-Centered $sbM ($by + 5) $w "|_| \_|_____\___/|_| \_| |_| |_|___\____|_| |_|   \_/\_/_/   \_\_|  " "$cAcc|_| \_|_____\___/|_| \_| |_| |_|___\____|_| |_|   \_/\_/_/   \_\_|  "

            $mPlain = ""; $mStyled = ""
            for ($i = 0; $i -lt $modeOrder.Count; $i++) {
                $lbl = $modeLabels[$modeOrder[$i]]
                if ($i -eq $modeIdx) { $mPlain += "[$lbl]  "; $mStyled += "$cAcc[$lbl]$reset  " }
                else { $mPlain += "$lbl  "; $mStyled += "$subtext$lbl$reset  " }
            }
            Write-Centered $sbM ($by + 7) $w $mPlain.TrimEnd() $mStyled.TrimEnd()

            $desc = switch ($modeOrder[$modeIdx]) {
                "endless" { "Smoothly-scaled traffic, Near-Miss bonuses (+25) & Magnet pickups!" }
                "cruise"  { "Relaxed speed cap, extra coins, and forgiving traffic density." }
                "2p"      { "Side-by-side 4-lane highways! First driver to crash loses!" }
            }
            Write-Centered $sbM ($by + 8) $w $desc "$subtext$desc"
            Write-Centered $sbM ($by + 10) $w "Theme [T]: $($curT.Name)   |   1P High Score: $highScore" "$($text)Theme $dim[T]$($text): $c1$($curT.Name)$($text)   |   1P High Score: $yellow$highScore"
            Write-Centered $sbM ($by + 12) $w "Pickups: (`$`$) +50   [S] Shield   [N] Nitro Fuel   [M] Coin Magnet" "$($subtext)Pickups: $yellow(`$`$) +50  $sapph[S] Shield  $green[N] Nitro  $mauve[M] Magnet"
            Write-Centered $sbM ($by + 14) $w "P1: [A/D] Lane + [W] Nitro   |   P2: [Left/Right] Lane + [Up] Nitro" "$c1 P1: [A/D] + [W] Nitro$($subtext)   |   $c2 P2: [Arrows] + [Up] Nitro"
            Write-Centered $sbM ($by + 16) $w "Press [Enter] or [Space] to Race   [Q] Quit" "$green Press [Enter] or [Space] to Race   $dim[Q] Quit"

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
                'T'          { $themeIdx = ($themeIdx + 1) % $themeOrder.Count }
                'Enter'      { $inMenu = $false }
                'Spacebar'   { $inMenu = $false }
            }
        }

        [Console]::Write("$esc[2J")
        $activeMode = $modeOrder[$modeIdx]
        $is2P       = ($activeMode -eq "2p")
        $isCruise   = ($activeMode -eq "cruise")

        [int]$lanes = 4; [int]$rows = 20; [int]$carRow = $rows - 3

        $p1 = @{ Lane = 1; Score = 0; Shield = $false; NitroFuel = 100; NitroUntil = [DateTime]::MinValue; MagnetUntil = [DateTime]::MinValue; Crashed = $false; NearMissTicks = 0 }
        $p2 = @{ Lane = 2; Score = 0; Shield = $false; NitroFuel = 100; NitroUntil = [DateTime]::MinValue; MagnetUntil = [DateTime]::MinValue; Crashed = $false; NearMissTicks = 0 }

        $objs1 = [System.Collections.Generic.List[hashtable]]::new()
        $objs2 = [System.Collections.Generic.List[hashtable]]::new()

        $gameOver = $false; $endBanner = ""; $tick = 0

        while (-not $gameOver) {
            $now = Get-Date; $tick++
            [int]$w = [Math]::Max(74, [int]$Host.UI.RawUI.WindowSize.Width)
            [int]$h = [Math]::Max(24, [int]$Host.UI.RawUI.WindowSize.Height)

            while ([Console]::KeyAvailable) {
                $k = [Console]::ReadKey($true)
                switch ($k.Key) {
                    'Q'          { return }
                    'Escape'     { $inMenu = $true; $gameOver = $true }
                    'T'          { $themeIdx = ($themeIdx + 1) % $themeOrder.Count }
                    'A'          { $p1.Lane = [Math]::Max(0, $p1.Lane - 1) }
                    'D'          { $p1.Lane = [Math]::Min($lanes - 1, $p1.Lane + 1) }
                    'W'          { if ($p1.NitroFuel -ge 40) { $p1.NitroFuel -= 40; $p1.NitroUntil = $now.AddSeconds(2.5) } }
                    'LeftArrow'  { if ($is2P) { $p2.Lane = [Math]::Max(0, $p2.Lane - 1) } else { $p1.Lane = [Math]::Max(0, $p1.Lane - 1) } }
                    'RightArrow' { if ($is2P) { $p2.Lane = [Math]::Min($lanes - 1, $p2.Lane + 1) } else { $p1.Lane = [Math]::Min($lanes - 1, $p1.Lane + 1) } }
                    'UpArrow'    {
                        $tPl = if ($is2P) { $p2 } else { $p1 }
                        if ($tPl.NitroFuel -ge 40) { $tPl.NitroFuel -= 40; $tPl.NitroUntil = $now.AddSeconds(2.5) }
                    }
                }
            }
            if ($inMenu) { break }

            # Fair Traffic Spawner (guarantees open lanes, smooth density ramp)
            [int]$every = if ($isCruise) { 5 } else { [Math]::Max(3, 5 - [int]([Math]::Floor($p1.Score / 2500))) }
            if ($tick % $every -eq 0) {
                [int]$l1 = $rand.Next(0, $lanes)
                # Avoid blocking all 4 lanes near row 0-2
                $blockedLanes = [System.Collections.Generic.HashSet[int]]::new()
                foreach ($o in $objs1) { if ($o.Type -eq "CAR" -and $o.Y -le 2) { [void]$blockedLanes.Add($o.Lane) } }
                $r1 = $rand.NextDouble()
                $t1 = if ($r1 -lt $(if ($isCruise) { 0.52 } else { 0.64 }) -and $blockedLanes.Count -lt 3) { "CAR" }
                      elseif ($r1 -lt 0.84) { "COIN" }
                      elseif ($r1 -lt 0.90) { "S" }
                      elseif ($r1 -lt 0.95) { "N" }
                      else { "M" }
                $objs1.Add(@{ Lane = $l1; Y = 0; Type = $t1; ScoredNM = $false })
                if ($is2P) { $objs2.Add(@{ Lane = $l1; Y = 0; Type = $t1; ScoredNM = $false }) }
            }

            function Update-Road($pl, $objList, $nowTime) {
                $pl.Score += if ($nowTime -lt $pl.NitroUntil) { 4 } else { 2 }
                $pl.NitroFuel = [Math]::Min(100, $pl.NitroFuel + 1)
                if ($pl.NearMissTicks -gt 0) { $pl.NearMissTicks-- }

                for ($i = $objList.Count - 1; $i -ge 0; $i--) {
                    $o = $objList[$i]; $o.Y++
                    $isMag = ($nowTime -lt $pl.MagnetUntil -and $o.Type -eq "COIN" -and [Math]::Abs($o.Lane - $pl.Lane) -le 1)

                    if (($o.Y -eq $carRow -or $o.Y -eq ($carRow + 1)) -and ($o.Lane -eq $pl.Lane -or $isMag)) {
                        switch ($o.Type) {
                            "COIN" { $pl.Score += 50 }
                            "S"    { $pl.Shield = $true }
                            "N"    { $pl.NitroFuel = 100; $pl.NitroUntil = $nowTime.AddSeconds(3) }
                            "M"    { $pl.MagnetUntil = $nowTime.AddSeconds(7) }
                            "CAR"  { if ($pl.Shield) { $pl.Shield = $false } else { $pl.Crashed = $true } }
                        }
                        $objList.RemoveAt($i)
                    } elseif ($o.Type -eq "CAR" -and -not $o.ScoredNM -and $o.Y -eq ($carRow + 1) -and [Math]::Abs($o.Lane - $pl.Lane) -eq 1) {
                        $o.ScoredNM = $true; $pl.Score += 25; $pl.NearMissTicks = 12
                    } elseif ($o.Y -ge $rows) {
                        $objList.RemoveAt($i)
                    }
                }
            }

            Update-Road $p1 $objs1 $now
            if ($is2P) { Update-Road $p2 $objs2 $now }

            if ($is2P) {
                if ($p1.Crashed -and $p2.Crashed) { $gameOver = $true; $endBanner = "BOTH CRASHED! DRAW!" }
                elseif ($p1.Crashed) { $gameOver = $true; $endBanner = "PLAYER 2 WINS THE RACE!" }
                elseif ($p2.Crashed) { $gameOver = $true; $endBanner = "PLAYER 1 WINS THE RACE!" }
            } else {
                if ($p1.Score -gt $highScore) { $highScore = $p1.Score }
                if ($p1.Crashed) { $gameOver = $true; $endBanner = "CRASHED! FINAL SCORE: $($p1.Score)" }
            }

            $curT = $themes[$themeOrder[$themeIdx]]; $c1 = $curT.P1; $c2 = $curT.P2; $cAcc = $curT.Accent; $cWall = $curT.Wall
            [int]$roadW = ($lanes * 6) + 1
            [int]$totalW = if ($is2P) { ($roadW * 2) + 6 } else { $roadW }
            [int]$padLeft = [Math]::Max(2, [int](($w - $totalW) / 2))
            [int]$padTop  = [Math]::Max(1, [int](($h - ($rows + 4)) / 2))

            $sb = New-Object System.Text.StringBuilder
            if ($is2P) {
                [void]$sb.Append("$esc[$padTop;${padLeft}H$esc[2K$c1 P1: $($p1.Score) (N:$($p1.NitroFuel)%)     $c2 P2: $($p2.Score) (N:$($p2.NitroFuel)%)$reset")
            } else {
                $sh1 = if ($p1.Shield) { " $sapph[SHD]" } else { "" }
                $mg1 = if ($now -lt $p1.MagnetUntil) { " $mauve[MAG]" } else { "" }
                $nm1 = if ($p1.NearMissTicks -gt 0) { " $yellow+25 NEAR MISS!" } else { "" }
                [void]$sb.Append("$esc[$padTop;${padLeft}H$esc[2K$cAcc NEON HWY  $($text)Score: $c1$($p1.Score)  $($text)Best: $yellow$highScore  $($green)Nitro:$($p1.NitroFuel)%$sh1$mg1$nm1$reset")
            }

            function Render-RoadRow([int]$r, $pl, $objList, [string]$carCol) {
                $map = @{}; foreach ($o in $objList) { if ($o.Y -eq $r) { $map[$o.Lane] = $o.Type } }
                $dash = if ((($r + $tick) % 2) -eq 0) { "|" } else { " " }
                $out = "$cWall|$reset"
                for ($ln = 0; $ln -lt $lanes; $ln++) {
                    if ($r -eq $carRow -and $ln -eq $pl.Lane) {
                        $cCol = if ($pl.Shield) { $sapph } else { $carCol }
                        $out += " $cCol<^> $reset"
                    } elseif ($map.ContainsKey($ln)) {
                        switch ($map[$ln]) {
                            "CAR"  { $out += " $red[##]$reset" }
                            "COIN" { $out += " $yellow(`$`$)$reset" }
                            "S"    { $out += " $sapph[S] $reset" }
                            "N"    { $out += " $green[N] $reset" }
                            "M"    { $out += " $mauve[M] $reset" }
                        }
                    } else { $out += "     " }
                    if ($ln -lt ($lanes - 1)) { $out += "$dim$dash$reset" }
                }
                return "$out$cWall|$reset"
            }

            for ($r = 0; $r -lt $rows; $r++) {
                $rowStr = Render-RoadRow $r $p1 $objs1 $c1
                if ($is2P) { $rowStr += "      " + (Render-RoadRow $r $p2 $objs2 $c2) }
                [void]$sb.Append("$esc[$($padTop + 2 + $r);${padLeft}H$rowStr")
            }

            $ctrl = if ($is2P) { "[P1: A/D + W Nitro]  [P2: Arrows + Up Nitro]  [T] Theme  [Esc] Menu" } else { "[A/D or Arrows] Lane  [W/Up] Nitro  [T] Theme  [Esc] Menu" }
            [void]$sb.Append("$esc[$($padTop + 2 + $rows);${padLeft}H$esc[2K$dim$ctrl$reset")
            [Console]::Write($sb.ToString())

            # Smooth Asymptotic Speed Curve (gentle ramp, no sudden wall)
            [int]$startMs = if ($isCruise) { 92 } else { 84 }
            [int]$minMs   = if ($isCruise) { 54 } else { 36 }
            [int]$spd     = $minMs + [int](($startMs - $minMs) * [Math]::Exp(-$p1.Score / 3200.0))
            if ($now -lt $p1.NitroUntil) { $spd = [int]($spd * 0.76) }
            Start-Sleep -Milliseconds $spd
        }

        if (-not $inMenu) {
            [int]$mRow = $padTop + 2 + [int]($rows / 2)
            $msg = " $endBanner  [R] Race Again  [Esc] Menu "
            [Console]::Write("$esc[$mRow;$([Math]::Max(2, [int](($w - $msg.Length) / 2)))H$red$msg$reset")
            while ($true) {
                $gk = [Console]::ReadKey($true)
                if ($gk.Key -eq 'Q') { return }
                if ($gk.Key -eq 'Escape') { $inMenu = $true; break }
                if ($gk.Key -eq 'R' -or $gk.Key -eq 'Enter' -or $gk.Key -eq 'Spacebar') { break }
            }
        }
    }
} finally {
    Save-HighScore $highScore $hsFile
    [Console]::Write("$esc[2J$esc[H$esc[?25h")
}