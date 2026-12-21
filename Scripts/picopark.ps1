param(
    [ValidateSet("2p", "1p")]
    [string]$Players = "2p",
    [ValidateSet("standard", "speedrun", "zen")]
    [string]$GameMode = "standard",
    [int]$Level = 1
)

$esc   = [char]27
$reset = "$esc[0m"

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

# Legend (36 cols x 16 rows):
# '#' = Wall  '1'/'2' = Cats  'K' = Key  'D' = Door
# 'B' = Button  '=' = Bridge  '^' = Spikes  'S' = Spring Pad (High Jump)

$levels = @(
    @{ Name = '1: First Steps'; MaxRope = 8; Hint = 'Walk, jump, grab the key, meet at the door.'
        Map = @(
            '####################################',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#           K                      #',
            '#         ######                   #',
            '#                                  #',
            '# 1 2                         D    #',
            '####################################',
            '####################################',
            '####################################'
        ) },
    @{ Name = '2: Mind the Gap'; MaxRope = 8; Hint = 'Jump the spikes together.'
        Map = @(
            '####################################',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '# 1 2               K          D   #',
            '############    ####################',
            '############^^^^####################',
            '####################################'
        ) },
    @{ Name = '3: Up We Go'; MaxRope = 8; Hint = 'Climb the steps.'
        Map = @(
            '####################################',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                   K              #',
            '#                 ######           #',
            '#                                  #',
            '#                                  #',
            '#        ######                    #',
            '#                                  #',
            '# 1 2                          D   #',
            '####################################',
            '####################################',
            '####################################'
        ) },
    @{ Name = '4: The Short Leash'; MaxRope = 7; Hint = 'Stay close or get dragged.'
        Map = @(
            '####################################',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                          K       #',
            '#                       ######     #',
            '#                                  #',
            '# 1 2                            D #',
            '#########   ######   ###############',
            '#########^^^######^^^###############',
            '####################################'
        ) },
    @{ Name = '5: The Wall'; MaxRope = 8; Hint = 'Over it, not through it.'
        Map = @(
            '####################################',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#               #                  #',
            '#               #                  #',
            '# 1 2           #       K       D  #',
            '####################################',
            '####################################',
            '####################################'
        ) },
    @{ Name = '6: Bounce'; MaxRope = 9; Hint = 'Springs [S] launch you high.'
        Map = @(
            '####################################',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                 K                #',
            '#            ########              #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '# 1 2     S                    D   #',
            '####################################',
            '####################################',
            '####################################'
        ) },
    @{ Name = '7: Hold the Door'; MaxRope = 12; Hint = 'One holds [B], one climbs the bridge.'
        Map = @(
            '####################################',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                      K           #',
            '#                   ######         #',
            '#                                  #',
            '#                                  #',
            '#             ====                 #',
            '#                                  #',
            '# 1 2  B                       D   #',
            '####################################',
            '####################################',
            '####################################'
        ) },
    @{ Name = '8: Three Pits'; MaxRope = 8; Hint = 'Rhythm.'
        Map = @(
            '####################################',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '# 1 2                K           D #',
            '########   #####   ######   ########',
            '########^^^#####^^^######^^^########',
            '####################################'
        ) },
    @{ Name = '9: Staircase'; MaxRope = 9; Hint = 'Higher and higher.'
        Map = @(
            '####################################',
            '#                                  #',
            '#                                  #',
            '#                         K        #',
            '#                      ######      #',
            '#                                  #',
            '#                                  #',
            '#              #####               #',
            '#                                  #',
            '#                                  #',
            '#       #####                      #',
            '#                                  #',
            '# 1 2                           D  #',
            '####################################',
            '####################################',
            '####################################'
        ) },
    @{ Name = '10: Stepping Stones'; MaxRope = 9; Hint = 'Don''t look down.'
        Map = @(
            '####################################',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                K                 #',
            '#               ###                #',
            '# 1 2     ###         ###      D   #',
            '########                    ########',
            '########^^^^^^^^^^^^^^^^^^^^########',
            '####################################'
        ) },
    @{ Name = '11: Two Walls'; MaxRope = 8; Hint = 'Hop, hop.'
        Map = @(
            '####################################',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#           #         #            #',
            '#           #         #            #',
            '# 1 2       #    K    #        D   #',
            '####################################',
            '####################################',
            '####################################'
        ) },
    @{ Name = '12: The Long Bridge'; MaxRope = 16; Hint = 'Take turns on [B], one per side.'
        Map = @(
            '####################################',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '# 1 2     B       K      B       D #',
            '############============############',
            '############^^^^^^^^^^^^############',
            '####################################'
        ) },
    @{ Name = '13: Spring Over'; MaxRope = 10; Hint = 'The wall is tall. The spring is taller.'
        Map = @(
            '####################################',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                #                 #',
            '#                #                 #',
            '#                #                 #',
            '#                #                 #',
            '# 1 2       S    #       K      D  #',
            '####################################',
            '####################################',
            '####################################'
        ) },
    @{ Name = '14: Low Ceiling'; MaxRope = 8; Hint = 'Careful jumps.'
        Map = @(
            '####################################',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                    D             #',
            '#       ##################         #',
            '#                                  #',
            '#                                  #',
            '# 1 2                         K    #',
            '##############   ###################',
            '##############^^^###################',
            '####################################'
        ) },
    @{ Name = '15: Attic'; MaxRope = 10; Hint = 'Spring, then climb.'
        Map = @(
            '####################################',
            '#                                  #',
            '#                                  #',
            '#                        K         #',
            '#                    #######       #',
            '#                                  #',
            '#                                  #',
            '#          #######                 #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '# 1 2   S                      D   #',
            '####################################',
            '####################################',
            '####################################'
        ) },
    @{ Name = '16: Spike Ledges'; MaxRope = 9; Hint = 'Red means no.'
        Map = @(
            '####################################',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#               ^^     K           #',
            '#         ################         #',
            '#                                  #',
            '# 1 2                           D  #',
            '####################################',
            '####################################',
            '####################################'
        ) },
    @{ Name = '17: Pillars'; MaxRope = 9; Hint = 'Leap of trust.'
        Map = @(
            '####################################',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#              K                   #',
            '#              ##                  #',
            '#        ##          ##            #',
            '# 1 2                     ####   D #',
            '#######                       ######',
            '#######^^^^^^^^^^^^^^^^^^^^^^^######',
            '####################################'
        ) },
    @{ Name = '18: Elevator'; MaxRope = 14; Hint = '[B] makes a step appear.'
        Map = @(
            '####################################',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                 K                #',
            '#             #######              #',
            '#                                  #',
            '#                                  #',
            '#       ====                       #',
            '#                                  #',
            '# 1 2                 B        D   #',
            '####################################',
            '####################################',
            '####################################'
        ) },
    @{ Name = '19: Zigzag'; MaxRope = 12; Hint = 'Left, right, left.'
        Map = @(
            '####################################',
            '#                                  #',
            '#                                  #',
            '#                          K       #',
            '#                     ########     #',
            '#                                  #',
            '#                                  #',
            '#           #######                #',
            '#                                  #',
            '#                                  #',
            '#                     #######      #',
            '#                                  #',
            '# 1D2                              #',
            '####################################',
            '####################################',
            '####################################'
        ) },
    @{ Name = '20: Double Spring'; MaxRope = 10; Hint = 'Boing. Boing.'
        Map = @(
            '####################################',
            '#                         K        #',
            '#                    ########      #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                S                 #',
            '#          ########                #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '# 1 2   S                       D  #',
            '####################################',
            '####################################',
            '####################################'
        ) },
    @{ Name = '21: Gatehouse'; MaxRope = 9; Hint = 'Over the wall, up to the door.'
        Map = @(
            '####################################',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                             D    #',
            '#                          ######  #',
            '#                                  #',
            '#                     K            #',
            '#             #     #####          #',
            '#             #                    #',
            '# 1 2         #                    #',
            '####################################',
            '####################################',
            '####################################'
        ) },
    @{ Name = '22: Far Shore'; MaxRope = 7; Hint = 'Tight rope, wide pits.'
        Map = @(
            '####################################',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '# 1 2                  K         D #',
            '#######      ###      ###     ######',
            '#######^^^^^^###^^^^^^###^^^^^######',
            '####################################'
        ) },
    @{ Name = '23: Summit'; MaxRope = 10; Hint = 'The key is at the top.'
        Map = @(
            '####################################',
            '#                                  #',
            '#                                  #',
            '#                     K            #',
            '#                   ####           #',
            '#                                  #',
            '#                             D    #',
            '#            ####           ####   #',
            '#                                  #',
            '#                                  #',
            '#     ####                         #',
            '#                                  #',
            '# 1 2                              #',
            '####################################',
            '####################################',
            '####################################'
        ) },
    @{ Name = '24: Grand Finale'; MaxRope = 11; Hint = 'Everything you learned.'
        Map = @(
            '####################################',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                  #',
            '#                                K #',
            '#                      B       #####',
            '#                  ######          #',
            '#                                  #',
            '#                          ===     #',
            '#                                  #',
            '#                                  #',
            '# 1 2           S                D #',
            '#########     ######################',
            '#########^^^^^######################',
            '####################################'
        ) }
)

function Write-Centered([System.Text.StringBuilder]$sb, [int]$row, [int]$winW, [string]$plain, [string]$styled) {
    [int]$col = [Math]::Max(2, [int](($winW - $plain.Length) / 2))
    [void]$sb.Append("$esc[$row;${col}H$styled$reset")
}

$playerOrder = @("2p", "1p")
$playerIdx   = [Math]::Max(0, [Array]::IndexOf($playerOrder, $Players))
$gModeOrder  = @("standard", "speedrun", "zen")
$gModeLabels = @{ "standard" = "STANDARD"; "speedrun" = "SPEEDRUN"; "zen" = "ZEN (NO DEATH)" }
$gModeIdx    = [Math]::Max(0, [Array]::IndexOf($gModeOrder, $GameMode))
$lvlIdx      = [Math]::Max(0, [Math]::Min($levels.Count - 1, $Level - 1))

# Best clear time per stage, saved next to the script
$saveFile = Join-Path $PSScriptRoot ".picopark_best.json"
$best = @{}
try {
    if (Test-Path $saveFile) { (Get-Content $saveFile -Raw | ConvertFrom-Json).PSObject.Properties | ForEach-Object { $best[$_.Name] = [double]$_.Value } }
} catch {}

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

            [int]$boxW = 74
            [int]$bx = [Math]::Max(2, [int](($w - $boxW) / 2))
            [int]$by = [Math]::Max(1, [int](($h - 20) / 2))

            $sbM = New-Object System.Text.StringBuilder
            $topB = "+" + ("-" * ($boxW - 2)) + "+"
            [void]$sbM.Append("$esc[$by;${bx}H$wallCol$topB$reset")
            for ($r = 1; $r -le 18; $r++) {
                [void]$sbM.Append("$esc[$($by + $r);${bx}H$wallCol|$(" " * ($boxW - 2))|$reset")
            }
            [void]$sbM.Append("$esc[$($by + 19);${bx}H$wallCol$topB$reset")

            Write-Centered $sbM ($by + 1) $w "  ____    _  _____   ____   _    ____  _  __ " "$mauve  ____    _  _____   ____   _    ____  _  __ "
            Write-Centered $sbM ($by + 2) $w " / ___|  / \|_   _| |  _ \ / \  |  _ \| |/ / " "$teal / ___|  / \|_   _| |  _ \ / \  |  _ \| |/ / "
            Write-Centered $sbM ($by + 3) $w "| |     / _ \ | |   | |_) / _ \ | |_) | ' /  " "$peach| |     / _ \ | |   | |_) / _ \ | |_) | ' /  "
            Write-Centered $sbM ($by + 4) $w "| |___ / ___ \| |   |  __/ ___ \|  _ <| . \  " "$teal| |___ / ___ \| |   |  __/ ___ \|  _ <| . \  "
            Write-Centered $sbM ($by + 5) $w " \____/_/   \_\_|   |_| /_/   \_\_| \_\_|\_\ " "$mauve \____/_/   \_\_|   |_| /_/   \_\_| \_\_|\_\ "

            $pPlain  = if ($playerIdx -eq 0) { "[1] 2P CO-OP    2  1P SOLO (Tab to Swap)" } else { " 1  2P CO-OP   [2] 1P SOLO (Tab to Swap)" }
            $pStyled = if ($playerIdx -eq 0) { "$mauve[1] 2P CO-OP$reset    $subtext 2  1P SOLO (Tab to Swap)$reset" } else { "$subtext 1  2P CO-OP$reset   $mauve[2] 1P SOLO$reset $subtext(Tab to Swap)$reset" }
            Write-Centered $sbM ($by + 7) $w $pPlain $pStyled

            $gmLbl = $gModeLabels[$gModeOrder[$gModeIdx]]
            Write-Centered $sbM ($by + 9)  $w "Mode [M]: $gmLbl   |   Stage [Up/Dn]: $($levels[$lvlIdx].Name)" "$($text)Mode $dim[M]$($text): $sapph$gmLbl$($text)   |   Stage $dim[Up/Dn]$($text): $yellow$($levels[$lvlIdx].Name)"
            Write-Centered $sbM ($by + 11) $w "Items: [K] Key   [D] Door   [B] Button   [=] Bridge   [S] Spring Pad" "$($subtext)Items: $yellow[K] Key  $green[D] Door  $yellow[B] Button  $green[=] Bridge  $sapph[S] Spring"
            Write-Centered $sbM ($by + 13) $w "Cat 1: [A/D] + [W] Jump   |   Cat 2: [Arrows] + [Up] Jump" "$teal Cat 1: [A/D] + [W] Jump$($subtext)   |   $peach Cat 2: [Arrows] + [Up] Jump"
            Write-Centered $sbM ($by + 15) $w "Zen Mode: +2 Rope Length & Spikes bounce you safely instead of reset!" "$($dim)Zen Mode: +2 Rope Length & Spikes bounce you safely instead of reset!"
            Write-Centered $sbM ($by + 17) $w "Press [Enter] or [Space] to Start   [Q] Quit" "$green Press [Enter] or [Space] to Start   $dim[Q] Quit"

            $bt = if ($best.ContainsKey("$($lvlIdx + 1)")) { "Best: $($best["$($lvlIdx + 1)"].ToString('0.0'))s" } else { "Not cleared yet" }
            Write-Centered $sbM ($by + 18) $w "$bt   |   $($best.Count)/$($levels.Count) cleared" "$subtext$bt   |   $($best.Count)/$($levels.Count) cleared"
            [Console]::Write($sbM.ToString())
            $mk = [Console]::ReadKey($true)
            switch ($mk.Key) {
                'Q'          { return }
                'Escape'     { return }
                'LeftArrow'  { $playerIdx = ($playerIdx + 1) % 2 }
                'RightArrow' { $playerIdx = ($playerIdx + 1) % 2 }
                'D1'         { $playerIdx = 0 }
                'D2'         { $playerIdx = 1 }
                'M'          { $gModeIdx = ($gModeIdx + 1) % $gModeOrder.Count }
                'L'          { $lvlIdx = ($lvlIdx + 1) % $levels.Count }
                'UpArrow'    { $lvlIdx = ($lvlIdx + 1) % $levels.Count }
                'DownArrow'  { $lvlIdx = ($lvlIdx + $levels.Count - 1) % $levels.Count }
                'Enter'      { $inMenu = $false }
                'Spacebar'   { $inMenu = $false }
            }
        }

        $isSolo    = ($playerOrder[$playerIdx] -eq "1p")
        $curGMode  = $gModeOrder[$gModeIdx]
        $isZen     = ($curGMode -eq "zen")
        $isSpeed   = ($curGMode -eq "speedrun")
        $activeCat = 1
        $runStart  = Get-Date

        $reloadLevel = $true
        while ($reloadLevel -and -not $inMenu) {
            [Console]::Write("$esc[2J")
            $curLvl  = $levels[$lvlIdx]
            $rawMap  = $curLvl.Map
            [int]$rows = $rawMap.Count
            [int]$cols = $rawMap[0].Length
            [int]$maxRope = $curLvl.MaxRope + $(if ($isZen) { 2 } else { 0 })

            $grid = [char[,]]::new($rows, $cols)
            [double]$c1X = 2; [double]$c1Y = 2; [double]$c1VY = 0; [int]$c1Coyote = 0
            [double]$c2X = 4; [double]$c2Y = 2; [double]$c2VY = 0; [int]$c2Coyote = 0
            [int]$keyX = -1; [int]$keyY = -1; $hasKey = $false
            [int]$doorX = -1; [int]$doorY = -1
            $buttons = [System.Collections.Generic.List[int]]::new()
            $bridges = [System.Collections.Generic.List[int]]::new()
            $springs = [System.Collections.Generic.HashSet[int]]::new()

            for ($r = 0; $r -lt $rows; $r++) {
                $line = $rawMap[$r]
                for ($c = 0; $c -lt $cols; $c++) {
                    [char]$ch = $line[$c]
                    switch ($ch) {
                        '1' { $c1X = [double]$c; $c1Y = [double]$r; $grid[$r, $c] = ' ' }
                        '2' { $c2X = [double]$c; $c2Y = [double]$r; $grid[$r, $c] = ' ' }
                        'K' { $keyX = $c; $keyY = $r; $grid[$r, $c] = ' ' }
                        'D' { $doorX = $c; $doorY = $r; $grid[$r, $c] = ' ' }
                        'B' { $buttons.Add(($r * 1000) + $c); $grid[$r, $c] = ' ' }
                        '=' { $bridges.Add(($r * 1000) + $c); $grid[$r, $c] = ' ' }
                        'S' { [void]$springs.Add(($r * 1000) + $c); $grid[$r, $c] = ' ' }
                        default { $grid[$r, $c] = $ch }
                    }
                }
            }

            function Test-Solid([int]$gx, [int]$gy, [bool]$bridgeActive) {
                if ($gx -lt 0 -or $gx -ge $cols -or $gy -lt 0 -or $gy -ge $rows) { return $true }
                if ($grid[$gy, $gx] -eq '#') { return $true }
                if ($bridgeActive -and $bridges.Contains(($gy * 1000) + $gx)) { return $true }
                return $false
            }

            $statusMsg = ""
            $levelCleared = $false
            $levelFailed  = $false
            $stageStart   = Get-Date

            while (-not $levelCleared -and -not $levelFailed -and -not $inMenu) {
                [int]$w = [Math]::Max(76, [int]$Host.UI.RawUI.WindowSize.Width)
                [int]$h = [Math]::Max(24, [int]$Host.UI.RawUI.WindowSize.Height)
                [int]$boardW  = $cols * 2
                [int]$padLeft = [Math]::Max(2, [int](($w - ($boardW + 2)) / 2))
                [int]$padTop  = [Math]::Max(1, [int](($h - ($rows + 5)) / 2))

                [double]$move1 = 0.0; [double]$move2 = 0.0
                $jump1 = $false; $jump2 = $false

                while ([Console]::KeyAvailable) {
                    $k = [Console]::ReadKey($true)
                    switch ($k.Key) {
                        'Q'          { return }
                        'Escape'     { $inMenu = $true }
                        'R'          { $levelFailed = $true; $statusMsg = "RESTARTING STAGE..." }
                        'Tab'        { if ($isSolo) { $activeCat = if ($activeCat -eq 1) { 2 } else { 1 } } }
                        'C'          { if ($isSolo) { $activeCat = if ($activeCat -eq 1) { 2 } else { 1 } } }
                        'A'          { if ($isSolo -and $activeCat -eq 2) { $move2 = -1.0 } else { $move1 = -1.0 } }
                        'D'          { if ($isSolo -and $activeCat -eq 2) { $move2 = 1.0 } else { $move1 = 1.0 } }
                        'W'          { if ($isSolo -and $activeCat -eq 2) { $jump2 = $true } else { $jump1 = $true } }
                        'LeftArrow'  { if ($isSolo -and $activeCat -eq 1) { $move1 = -1.0 } else { $move2 = -1.0 } }
                        'RightArrow' { if ($isSolo -and $activeCat -eq 1) { $move1 = 1.0 } else { $move2 = 1.0 } }
                        'UpArrow'    { if ($isSolo -and $activeCat -eq 1) { $jump1 = $true } else { $jump2 = $true } }
                    }
                }
                if ($inMenu -or $levelFailed) { break }

                if ($jump1 -and $c1Coyote -gt 0) { $c1VY = -1.38; $c1Coyote = 0 }
                if ($jump2 -and $c2Coyote -gt 0) { $c2VY = -1.38; $c2Coyote = 0 }

                [int]$g1X = [int][Math]::Round($c1X); [int]$g1Y = [int][Math]::Round($c1Y)
                [int]$g2X = [int][Math]::Round($c2X); [int]$g2Y = [int][Math]::Round($c2Y)
                $bridgeOn = $false
                foreach ($btn in $buttons) {
                    if ($btn -eq (($g1Y * 1000) + $g1X) -or $btn -eq (($g2Y * 1000) + $g2X)) { $bridgeOn = $true; break }
                }

                if ($move1 -ne 0.0 -and -not (Test-Solid ([int][Math]::Round($c1X + $move1)) ([int][Math]::Round($c1Y)) $bridgeOn)) { $c1X += $move1 }
                if ($move2 -ne 0.0 -and -not (Test-Solid ([int][Math]::Round($c2X + $move2)) ([int][Math]::Round($c2Y)) $bridgeOn)) { $c2X += $move2 }

                # Vertical Physics Cat 1
                $c1VY = [Math]::Min(1.2, $c1VY + 0.22)
                [double]$candY1 = $c1Y + $c1VY
                if ($c1VY -gt 0) {
                    if (Test-Solid ([int][Math]::Round($c1X)) ([int][Math]::Ceiling($candY1)) $bridgeOn) {
                        $c1Y = [Math]::Floor($candY1); $c1VY = 0.0; $c1Coyote = 3
                    } else { $c1Y = $candY1; if ($c1Coyote -gt 0) { $c1Coyote-- } }
                } elseif ($c1VY -lt 0) {
                    if (Test-Solid ([int][Math]::Round($c1X)) ([int][Math]::Floor($candY1)) $bridgeOn) {
                        $c1Y = [Math]::Ceiling($candY1); $c1VY = 0.0
                    } else { $c1Y = $candY1 }
                }

                # Vertical Physics Cat 2
                $c2VY = [Math]::Min(1.2, $c2VY + 0.22)
                [double]$candY2 = $c2Y + $c2VY
                if ($c2VY -gt 0) {
                    if (Test-Solid ([int][Math]::Round($c2X)) ([int][Math]::Ceiling($candY2)) $bridgeOn) {
                        $c2Y = [Math]::Floor($candY2); $c2VY = 0.0; $c2Coyote = 3
                    } else { $c2Y = $candY2; if ($c2Coyote -gt 0) { $c2Coyote-- } }
                } elseif ($c2VY -lt 0) {
                    if (Test-Solid ([int][Math]::Round($c2X)) ([int][Math]::Floor($candY2)) $bridgeOn) {
                        $c2Y = [Math]::Ceiling($candY2); $c2VY = 0.0
                    } else { $c2Y = $candY2 }
                }

                # Spring Pads
                if ($springs.Contains(([int][Math]::Round($c1Y) * 1000) + [int][Math]::Round($c1X))) { $c1VY = -1.95; $c1Coyote = 0 }
                if ($springs.Contains(([int][Math]::Round($c2Y) * 1000) + [int][Math]::Round($c2X))) { $c2VY = -1.95; $c2Coyote = 0 }

                # Rope Tether
                [double]$dx = $c2X - $c1X; [double]$dy = $c2Y - $c1Y
                [double]$dist = [Math]::Sqrt(($dx * $dx) + ($dy * $dy))
                if ($dist -gt $maxRope) {
                    [double]$excess = $dist - $maxRope
                    [double]$nx = $dx / $dist; [double]$ny = $dy / $dist
                    [double]$p1X = $c1X + ($nx * $excess * 0.55); [double]$p1Y = $c1Y + ($ny * $excess * 0.55)
                    [double]$p2X = $c2X - ($nx * $excess * 0.55); [double]$p2Y = $c2Y - ($ny * $excess * 0.55)
                    if (-not (Test-Solid ([int][Math]::Round($p1X)) ([int][Math]::Round($p1Y)) $bridgeOn)) {
                        $c1X = $p1X; $c1Y = $p1Y; if ($ny -lt -0.3) { $c1VY = [Math]::Min($c1VY, -0.35) }
                    }
                    if (-not (Test-Solid ([int][Math]::Round($p2X)) ([int][Math]::Round($p2Y)) $bridgeOn)) {
                        $c2X = $p2X; $c2Y = $p2Y; if ($ny -gt 0.3) { $c2VY = [Math]::Min($c2VY, -0.35) }
                    }
                }

                $g1X = [Math]::Max(0, [Math]::Min($cols - 1, [int][Math]::Round($c1X))); $g1Y = [Math]::Max(0, [Math]::Min($rows - 1, [int][Math]::Round($c1Y)))
                $g2X = [Math]::Max(0, [Math]::Min($cols - 1, [int][Math]::Round($c2X))); $g2Y = [Math]::Max(0, [Math]::Min($rows - 1, [int][Math]::Round($c2Y)))

                # Spikes
                if ($grid[$g1Y, $g1X] -eq '^' -or $grid[$g2Y, $g2X] -eq '^') {
                    if ($isZen) {
                        if ($grid[$g1Y, $g1X] -eq '^') { $c1VY = -1.6 }
                        if ($grid[$g2Y, $g2X] -eq '^') { $c2VY = -1.6 }
                    } else {
                        $levelFailed = $true; $statusMsg = "OUCH! HIT SPIKES!"
                    }
                }

                if (-not $hasKey -and (($g1X -eq $keyX -and $g1Y -eq $keyY) -or ($g2X -eq $keyX -and $g2Y -eq $keyY))) { $hasKey = $true }
                if ($hasKey) {
                    $c1At = ([Math]::Abs($g1X - $doorX) -le 1 -and [Math]::Abs($g1Y - $doorY) -le 1)
                    $c2At = ([Math]::Abs($g2X - $doorX) -le 1 -and [Math]::Abs($g2Y - $doorY) -le 1)
                    if ($c1At -and $c2At) { $levelCleared = $true }
                }

                $ropeCells = [System.Collections.Generic.HashSet[int]]::new()
                [int]$steps = [Math]::Max([Math]::Abs($g2X - $g1X), [Math]::Abs($g2Y - $g1Y))
                for ($s = 1; $s -lt $steps; $s++) {
                    [double]$t = $s / [double]$steps
                    [void]$ropeCells.Add(([int][Math]::Round($g1Y + (($g2Y - $g1Y) * $t)) * 1000) + [int][Math]::Round($g1X + (($g2X - $g1X) * $t)))
                }

                $sb = New-Object System.Text.StringBuilder
                $keyTag  = if ($hasKey) { "$green[KEY: OK]" } else { "$yellow[KEY: ?]" }
                $soloTag = if ($isSolo) { "  $mauve[CAT $activeCat]" } else { "" }
                $timeTag = if ($isSpeed) { "  $sapph" + ((Get-Date) - $runStart).TotalSeconds.ToString("0.0") + "s" } elseif ($isZen) { "  $green[ZEN]" } else { "" }
                $ropePct = [Math]::Min(100, [int](($dist / $maxRope) * 100))
                $ropeCol = if ($ropePct -ge 85) { $red } else { $sapph }

                [void]$sb.Append("$esc[$padTop;${padLeft}H$esc[2K$mauve Stage $($curLvl.Name)  $keyTag  $($text)Rope: $ropeCol$ropePct%$soloTag$timeTag$reset")
                [void]$sb.Append("$esc[$($padTop + 1);${padLeft}H$esc[2K$subtext $($curLvl.Hint)$reset")

                for ($r = 0; $r -lt $rows; $r++) {
                    [void]$sb.Append("$esc[$($padTop + 2 + $r);${padLeft}H")
                    for ($c = 0; $c -lt $cols; $c++) {
                        [int]$pk = ($r * 1000) + $c
                        if ($r -eq $g1Y -and $c -eq $g1X) { [void]$sb.Append("$teal=^") }
                        elseif ($r -eq $g2Y -and $c -eq $g2X) { [void]$sb.Append("$peach=^") }
                        elseif (-not $hasKey -and $r -eq $keyY -and $c -eq $keyX) { [void]$sb.Append("$yellow" + "o-") }
                        elseif ($r -eq $doorY -and $c -eq $doorX) { [void]$sb.Append("$(if ($hasKey) { $green } else { $red })[]") }
                        elseif ($buttons.Contains($pk)) { [void]$sb.Append("$(if ($bridgeOn) { $green } else { $yellow })__") }
                        elseif ($bridges.Contains($pk)) { [void]$sb.Append($(if ($bridgeOn) { "$green==" } else { "$dim.." })) }
                        elseif ($springs.Contains($pk)) { [void]$sb.Append("$sapph^^") }
                        elseif ($ropeCells.Contains($pk) -and $grid[$r, $c] -eq ' ') { [void]$sb.Append("$ropeCol~~") }
                        elseif ($grid[$r, $c] -eq '#') { [void]$sb.Append("$wallCol" + [char]0x2588 + [char]0x2588) }
                        elseif ($grid[$r, $c] -eq '^') { [void]$sb.Append("$red/\") }
                        else { [void]$sb.Append("  ") }
                    }
                    [void]$sb.Append($reset)
                }

                $ctrlLine = if ($isSolo) { "[A/D or Arrows] Move  [W/Up] Jump  [Tab/C] Swap Cat  [R] Retry  [Esc] Menu" } else { "[Cat 1: A/D + W]  [Cat 2: Arrows + Up]  [R] Retry  [Esc] Menu  [Q] Quit" }
                [void]$sb.Append("$esc[$($padTop + 2 + $rows);${padLeft}H$esc[2K$dim $ctrlLine$reset")
                [Console]::Write($sb.ToString())
                Start-Sleep -Milliseconds 48
            }

            if ($levelFailed -and -not $inMenu) {
                [int]$mRow = $padTop + 2 + [int]($rows / 2)
                $msg = " $statusMsg  [Space/R] Retry  [Esc] Menu "
                [Console]::Write("$esc[$mRow;$($padLeft + [Math]::Max(2, [int](($boardW - $msg.Length) / 2)))H$red$msg$reset")
                while ($true) {
                    $rk = [Console]::ReadKey($true)
                    if ($rk.Key -eq 'Q') { return }
                    if ($rk.Key -eq 'Escape') { $inMenu = $true; break }
                    if ($rk.Key -eq 'Spacebar' -or $rk.Key -eq 'R' -or $rk.Key -eq 'Enter') { break }
                }
            } elseif ($levelCleared -and -not $inMenu) {
                # Zen runs don't count toward best times
                if (-not $isZen) {
                    $secs = [Math]::Round(((Get-Date) - $stageStart).TotalSeconds, 1)
                    $id = "$($lvlIdx + 1)"
                    if (-not $best.ContainsKey($id) -or $secs -lt $best[$id]) {
                        $best[$id] = $secs
                        try { $best | ConvertTo-Json | Set-Content $saveFile } catch {}
                    }
                }
                [int]$mRow = $padTop + 2 + [int]($rows / 2)
                $msg = if ($lvlIdx -eq ($levels.Count - 1)) { " FINAL STAGE CLEARED!  [Enter] Replay  [Esc] Menu " } else { " STAGE CLEARED!  [Enter/Space] Next Stage  [Esc] Menu " }
                [Console]::Write("$esc[$mRow;$($padLeft + [Math]::Max(2, [int](($boardW - $msg.Length) / 2)))H$green$msg$reset")
                while ($true) {
                    $ck = [Console]::ReadKey($true)
                    if ($ck.Key -eq 'Q') { return }
                    if ($ck.Key -eq 'Escape') { $inMenu = $true; break }
                    if ($ck.Key -eq 'Spacebar' -or $ck.Key -eq 'Enter') { $lvlIdx = ($lvlIdx + 1) % $levels.Count; break }
                }
            }
        }
    }
} finally {
    [Console]::Write("$esc[2J$esc[H$esc[?25h")
}