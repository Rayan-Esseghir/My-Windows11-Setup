param(
    [ValidateSet("1p", "2p")]
    [string]$Mode = "1p",
    [ValidateSet("english", "code")]
    [string]$Deck = "code"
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

$wordDecks = @{
    "english" = @(
        "terminal", "keyboard", "velocity", "phantom", "nebula", "crimson", "horizon", "quantum",
        "gravity", "eclipse", "thunder", "diamond", "emerald", "cypress", "lantern", "compass",
        "cascade", "fortress", "obsidian", "catalyst", "spectrum", "dynamo", "zenith", "vortex",
        "glacier", "falcon", "summit", "cipher", "beacon", "mirage", "cobalt", "aurora"
    )
    "code" = @(
        "function", "pipeline", "variable", "foreach", "hashtable", "arraylist", "parameter",
        "namespace", "exception", "trycatch", "powershell", "encoding", "unicode", "terminal",
        "gitcommit", "gitpush", "checkout", "branches", "boolean", "integer", "string", "console",
        "stopwatch", "async", "await", "compile", "runtime", "registry", "profile", "module"
    )
}

$modeOrder = @("1p", "2p")
$modeIdx   = [Math]::Max(0, [Array]::IndexOf($modeOrder, $Mode))
$deckOrder = @("code", "english")
$deckIdx   = [Math]::Max(0, [Array]::IndexOf($deckOrder, $Deck))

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
            [int]$w = [Math]::Max(74, [int]$Host.UI.RawUI.WindowSize.Width)
            [int]$h = [Math]::Max(24, [int]$Host.UI.RawUI.WindowSize.Height)
            [Console]::Write("$esc[2J")

            [int]$boxW = 70
            [int]$bx = [Math]::Max(2, [int](($w - $boxW) / 2))
            [int]$by = [Math]::Max(1, [int](($h - 18) / 2))

            $sbM = New-Object System.Text.StringBuilder
            $topB = "+" + ("-" * ($boxW - 2)) + "+"
            [void]$sbM.Append("$esc[$by;${bx}H$wallCol$topB$reset")
            for ($r = 1; $r -le 16; $r++) {
                [void]$sbM.Append("$esc[$($by + $r);${bx}H$wallCol|$(" " * ($boxW - 2))|$reset")
            }
            [void]$sbM.Append("$esc[$($by + 17);${bx}H$wallCol$topB$reset")

            Write-Centered $sbM ($by + 1) $w " _______   ______ ___ _   _  ____   ____  _   _ _____ _     " "$mauve _______   ______ ___ _   _  ____   ____  _   _ _____ _     "
            Write-Centered $sbM ($by + 2) $w "|_   _\ \ / /  _ \_ _| \ | |/ ___| |  _ \| | | | ____| |    " "$teal|_   _\ \ / /  _ \_ _| \ | |/ ___| |  _ \| | | | ____| |    "
            Write-Centered $sbM ($by + 3) $w "  | |  \ V /| |_) | ||  \| | |  _  | | | | | | |  _| | |    " "$peach  | |  \ V /| |_) | ||  \| | |  _  | | | | | | |  _| | |    "
            Write-Centered $sbM ($by + 4) $w "  | |   | | |  __/| || |\  | |_| | | |_| | |_| | |___| |___ " "$teal  | |   | | |  __/| || |\  | |_| | | |_| | |_| | |___| |___ "
            Write-Centered $sbM ($by + 5) $w "  |_|   |_| |_|  |___|_| \_|\____| |____/ \___/|_____|_____|" "$mauve  |_|   |_| |_|  |___|_| \_|\____| |____/ \___/|_____|_____|"

            $mPlain  = if ($modeIdx -eq 0) { "[1] 1P LASER DEFENDER    2  2P 30s HEAD-TO-HEAD DUEL" } else { " 1  1P LASER DEFENDER   [2] 2P 30s HEAD-TO-HEAD DUEL" }
            $mStyled = if ($modeIdx -eq 0) { "$mauve[1] 1P LASER DEFENDER$reset    $subtext 2  2P 30s HEAD-TO-HEAD DUEL$reset" } else { "$subtext 1  1P LASER DEFENDER$reset   $mauve[2] 2P 30s HEAD-TO-HEAD DUEL$reset" }
            Write-Centered $sbM ($by + 7) $w $mPlain $mStyled

            $desc = if ($modeIdx -eq 0) {
                "Zap falling words with your laser before they breach the firewall!"
            } else {
                "P1 & P2 race the exact same 30-second word deck! Highest WPM wins!"
            }
            Write-Centered $sbM ($by + 8) $w $desc "$subtext$desc"

            $dName = $deckOrder[$deckIdx].ToUpper()
            Write-Centered $sbM ($by + 10) $w "Word Deck [Tab]: $dName   (Code / English)" "$($text)Word Deck $dim[Tab]$($text): $yellow$dName   $dim(Code / English)"
            Write-Centered $sbM ($by + 12) $w "Type any word to lock on & zap!  [Backspace] Clear  [Esc] Quit" "$($subtext)Type any word to lock on & zap!  $teal[Backspace]$($subtext) Clear  $dim[Esc]$($subtext) Quit"
            Write-Centered $sbM ($by + 15) $w "Press [Enter] or [Space] to Start   [Esc] Quit" "$green Press [Enter] or [Space] to Start   $dim[Esc] Quit"

            [Console]::Write($sbM.ToString())

            $mk = [Console]::ReadKey($true)
            switch ($mk.Key) {
                'Escape'     { return }
                'LeftArrow'  { $modeIdx = ($modeIdx + 1) % 2 }
                'RightArrow' { $modeIdx = ($modeIdx + 1) % 2 }
                'D1'         { $modeIdx = 0 }
                'D2'         { $modeIdx = 1 }
                'Tab'        { $deckIdx = ($deckIdx + 1) % 2 }
                'Enter'      { $inMenu = $false }
                'Spacebar'   { $inMenu = $false }
            }
        }

        [Console]::Write("$esc[2J")
        $activeMode = $modeOrder[$modeIdx]
        $wordsPool  = $wordDecks[$deckOrder[$deckIdx]]

        if ($activeMode -eq "1p") {
            # --- 1P LASER DEFENDER ---
            [int]$cols = 62
            [int]$rows = 18
            [int]$padLeft = [Math]::Max(2, [int](($w - ($cols + 2)) / 2))
            [int]$padTop  = [Math]::Max(1, [int](($h - ($rows + 5)) / 2))

            $falling = [System.Collections.Generic.List[hashtable]]::new() # @{ Word; X; Y }
            $typed   = ""
            [int]$score = 0
            [int]$lives = 5
            [int]$zapped = 0
            $startTime = Get-Date
            $lastSpawn = [DateTime]::MinValue
            $lastDrop  = Get-Date
            $gameOver  = $false

            while (-not $gameOver) {
                $now = Get-Date
                while ([Console]::KeyAvailable) {
                    $k = [Console]::ReadKey($true)
                    if ($k.Key -eq 'Escape') { $inMenu = $true; $gameOver = $true }
                    elseif ($k.Key -eq 'Backspace') {
                        if ($typed.Length -gt 0) { $typed = $typed.Substring(0, $typed.Length - 1) }
                    } elseif ($k.Key -eq 'Spacebar' -or $k.Key -eq 'Enter') {
                        $typed = ""
                    } elseif ($k.KeyChar -ge 33 -and $k.KeyChar -le 126) {
                        $typed += [char]::ToLower($k.KeyChar)
                        # Check exact match
                        for ($fi = $falling.Count - 1; $fi -ge 0; $fi--) {
                            if ($falling[$fi].Word -eq $typed) {
                                $score += ($typed.Length * 10)
                                $zapped++
                                $falling.RemoveAt($fi)
                                $typed = ""
                                break
                            }
                        }
                    }
                }

                if ($inMenu) { break }

                [double]$spawnInterval = [Math]::Max(0.85, 2.1 - ($zapped * 0.04))
                if (($now - $lastSpawn).TotalSeconds -ge $spawnInterval -and $falling.Count -lt 7) {
                    $wTxt = $wordsPool[$rand.Next(0, $wordsPool.Count)]
                    [int]$wx = $rand.Next(1, [Math]::Max(2, $cols - $wTxt.Length - 1))
                    $falling.Add(@{ Word = $wTxt; X = $wx; Y = 0 })
                    $lastSpawn = $now
                }

                [double]$dropInterval = [Math]::Max(0.22, 0.58 - ($zapped * 0.012))
                if (($now - $lastDrop).TotalSeconds -ge $dropInterval) {
                    $lastDrop = $now
                    for ($fi = $falling.Count - 1; $fi -ge 0; $fi--) {
                        $falling[$fi].Y++
                        if ($falling[$fi].Y -ge ($rows - 1)) {
                            $lives--
                            if ($falling[$fi].Word.StartsWith($typed)) { $typed = "" }
                            $falling.RemoveAt($fi)
                            if ($lives -le 0) { $gameOver = $true }
                        }
                    }
                }

                # Render
                [double]$mins = [Math]::Max(0.05, ($now - $startTime).TotalMinutes)
                [int]$wpm = [int](($score / 50.0) / $mins)

                $sb = New-Object System.Text.StringBuilder
                [void]$sb.Append("$esc[$padTop;${padLeft}H$esc[2K$mauve LASER DEFENDER  $($text)Score: $teal$score  $($text)WPM: $yellow$wpm  $($text)Shields: $red$lives$reset")
                $topB = "+" + ("-" * $cols) + "+"
                [void]$sb.Append("$esc[$($padTop + 1);${padLeft}H$wallCol$topB$reset")

                for ($r = 0; $r -lt $rows; $r++) {
                    [int]$scrRow = $padTop + 2 + $r
                    [void]$sb.Append("$esc[$scrRow;${padLeft}H$wallCol|$(" " * $cols)|$reset")
                }

                foreach ($fw in $falling) {
                    [int]$wRow = $padTop + 2 + $fw.Y
                    [int]$wCol = $padLeft + 1 + $fw.X
                    if ($typed.Length -gt 0 -and $fw.Word.StartsWith($typed)) {
                        $matchedPart = $fw.Word.Substring(0, $typed.Length)
                        $restPart    = $fw.Word.Substring($typed.Length)
                        [void]$sb.Append("$esc[$wRow;${wCol}H$green$matchedPart$yellow$restPart$reset")
                    } else {
                        $wColr = if ($fw.Y -ge ($rows - 4)) { $red } else { $text }
                        [void]$sb.Append("$esc[$wRow;${wCol}H$wColr$($fw.Word)$reset")
                    }
                }

                [int]$botRow = $padTop + 2 + $rows
                [void]$sb.Append("$esc[$botRow;${padLeft}H$wallCol$topB$reset")
                [void]$sb.Append("$esc[$($botRow + 1);${padLeft}H$esc[2K$teal LASER LOCK > $yellow$typed$dim_$reset")
                [Console]::Write($sb.ToString())

                Start-Sleep -Milliseconds 35
            }

            if (-not $inMenu) {
                [int]$mRow = $padTop + 2 + [int]($rows / 2)
                $msg = " FIREWALL BREACHED! SCORE: $score  [Enter] Retry  [Esc] Menu "
                [int]$mCol = $padLeft + [Math]::Max(2, [int](($cols - $msg.Length) / 2))
                [Console]::Write("$esc[$mRow;${mCol}H$red$msg$reset")
                while ($true) {
                    $gk = [Console]::ReadKey($true)
                    if ($gk.Key -eq 'Escape') { $inMenu = $true; break }
                    if ($gk.Key -eq 'Enter') { break }
                }
            }
        } else {
            # --- 2P 30s HEAD-TO-HEAD TYPING SPRINT ---
            # Shared 40-word shuffled queue so both players face the exact same words
            $sharedQueue = [System.Collections.Generic.List[string]]::new()
            for ($i = 0; $i -lt 45; $i++) {
                $sharedQueue.Add($wordsPool[$rand.Next(0, $wordsPool.Count)])
            }

            $results = @( @{ WPM = 0; Words = 0; Errors = 0 }, @{ WPM = 0; Words = 0; Errors = 0 } )

            for ($pIdx = 0; $pIdx -lt 2 -and -not $inMenu; $pIdx++) {
                $pName = if ($pIdx -eq 0) { "PLAYER 1" } else { "PLAYER 2" }
                $pCol  = if ($pIdx -eq 0) { $teal } else { $peach }

                # Ready prompt
                [Console]::Write("$esc[2J")
                $sbR = New-Object System.Text.StringBuilder
                Write-Centered $sbR ([int]($h / 2) - 1) $w "$pName — GET READY FOR YOUR 30s SPRINT!" "$pCol $pName — GET READY FOR YOUR 30s SPRINT!"
                Write-Centered $sbR ([int]($h / 2) + 1) $w "Press [Enter] when hands are on the keyboard..." "$subtext Press [Enter] when hands are on the keyboard..."
                [Console]::Write($sbR.ToString())
                while ($true) {
                    $rk = [Console]::ReadKey($true)
                    if ($rk.Key -eq 'Escape') { $inMenu = $true; break }
                    if ($rk.Key -eq 'Enter') { break }
                }
                if ($inMenu) { break }

                [Console]::Write("$esc[2J")
                [int]$qIdx = 0
                $typed = ""
                [int]$charsOk = 0
                [int]$errs = 0
                $tStart = Get-Date

                while ($true) {
                    $now = Get-Date
                    [double]$remain = 30.0 - ($now - $tStart).TotalSeconds
                    if ($remain -le 0.0) { break }

                    $targetWord = $sharedQueue[$qIdx % $sharedQueue.Count]

                    while ([Console]::KeyAvailable) {
                        $k = [Console]::ReadKey($true)
                        if ($k.Key -eq 'Escape') { $inMenu = $true; break }
                        elseif ($k.Key -eq 'Backspace') {
                            if ($typed.Length -gt 0) { $typed = $typed.Substring(0, $typed.Length - 1) }
                        } elseif ($k.KeyChar -ge 33 -and $k.KeyChar -le 126) {
                            $ch = [char]::ToLower($k.KeyChar)
                            $cand = $typed + $ch
                            if ($targetWord.StartsWith($cand)) {
                                $typed = $cand
                                $charsOk++
                                if ($typed -eq $targetWord) {
                                    $qIdx++
                                    $typed = ""
                                    $targetWord = $sharedQueue[$qIdx % $sharedQueue.Count]
                                }
                            } else {
                                $errs++
                            }
                        }
                    }
                    if ($inMenu) { break }

                    [double]$elapsedMin = [Math]::Max(0.02, (30.0 - $remain) / 60.0)
                    [int]$curWpm = [int](($charsOk / 5.0) / $elapsedMin)

                    $sbT = New-Object System.Text.StringBuilder
                    [int]$midY = [int]($h / 2)
                    Write-Centered $sbT ($midY - 4) $w "$pName SPRINT   |   Time: $($remain.ToString('0.0'))s   |   WPM: $curWpm" "$pCol $pName SPRINT   $dim|   $($text)Time: $yellow$($remain.ToString('0.0'))s   $dim|   $($text)WPM: $green$curWpm"

                    $donePart = $targetWord.Substring(0, $typed.Length)
                    $leftPart = $targetWord.Substring($typed.Length)
                    $next1 = $sharedQueue[($qIdx + 1) % $sharedQueue.Count]
                    $next2 = $sharedQueue[($qIdx + 2) % $sharedQueue.Count]

                    Write-Centered $sbT ($midY - 1) $w "TARGET: $targetWord" "$($subtext)TARGET: $green$donePart$yellow$leftPart"
                    Write-Centered $sbT ($midY + 1) $w "NEXT:   $next1   $next2" "$dim NEXT:   $subtext$next1   $dim$next2"
                    Write-Centered $sbT ($midY + 3) $w "Words Completed: $qIdx   |   Misstrokes: $errs" "$($text)Words Completed: $teal$qIdx   $dim|   $($text)Misstrokes: $red$errs"
                    [Console]::Write($sbT.ToString())

                    Start-Sleep -Milliseconds 35
                }

                $results[$pIdx] = @{
                    WPM = [int](($charsOk / 5.0) / 0.5)
                    Words = $qIdx
                    Errors = $errs
                }
            }

            if (-not $inMenu) {
                [Console]::Write("$esc[2J")
                $r1 = $results[0]; $r2 = $results[1]
                $winner = if ($r1.WPM -gt $r2.WPM) { "PLAYER 1 WINS!" } elseif ($r2.WPM -gt $r1.WPM) { "PLAYER 2 WINS!" } else { "TIE GAME!" }
                $sbRes = New-Object System.Text.StringBuilder
                [int]$midY = [int]($h / 2)
                Write-Centered $sbRes ($midY - 3) $w "=== 2P TYPING DUEL RESULTS ===" "$mauve=== 2P TYPING DUEL RESULTS ==="
                Write-Centered $sbRes ($midY - 1) $w "PLAYER 1:  $($r1.WPM) WPM  ($($r1.Words) words, $($r1.Errors) errors)" "$teal PLAYER 1:  $($r1.WPM) WPM  $subtext($($r1.Words) words, $($r1.Errors) errors)"
                Write-Centered $sbRes ($midY + 1) $w "PLAYER 2:  $($r2.WPM) WPM  ($($r2.Words) words, $($r2.Errors) errors)" "$peach PLAYER 2:  $($r2.WPM) WPM  $subtext($($r2.Words) words, $($r2.Errors) errors)"
                Write-Centered $sbRes ($midY + 3) $w $winner "$yellow$winner"
                Write-Centered $sbRes ($midY + 5) $w "Press [Enter] for Rematch   [Esc] Menu" "$green Press [Enter] for Rematch   $dim[Esc] Menu"
                [Console]::Write($sbRes.ToString())

                while ($true) {
                    $ek = [Console]::ReadKey($true)
                    if ($ek.Key -eq 'Escape') { $inMenu = $true; break }
                    if ($ek.Key -eq 'Enter') { break }
                }
            }
        }
    }
} finally {
    [Console]::Write("$esc[2J$esc[H$esc[?25h")
}
