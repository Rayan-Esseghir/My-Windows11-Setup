$esc = [char]27
$reset = "$esc[0m"
$green    = "$esc[38;2;166;227;161m"
$red      = "$esc[48;2;243;139;168m$esc[38;2;30;30;46m"
$cursorBg = "$esc[48;2;180;190;254m$esc[38;2;30;30;46m"
$mauve    = "$esc[38;2;203;166;247m"
$teal     = "$esc[38;2;148;226;213m"
$yellow   = "$esc[38;2;249;226;175m"
$text     = "$esc[38;2;205;214;244m"
$subtext  = "$esc[38;2;166;173;200m"
$dim      = "$esc[38;2;108;112;134m"

$pbFile = Join-Path $PSScriptRoot ".typing_pb.json"
$bestWpm = 0.0
if (Test-Path $pbFile) {
    try { $bestWpm = [double](Get-Content $pbFile -Raw | ConvertFrom-Json).BestWpm } catch { $bestWpm = 0.0 }
}

$words = @(
    "the","be","to","of","and","in","that","have","it","for","not","on","with","he","as","you","do","at",
    "this","but","his","by","from","they","we","say","her","she","or","an","will","my","one","all","would",
    "there","their","what","so","up","out","if","about","who","get","which","go","me","when","make","can",
    "like","time","no","just","him","know","take","people","into","year","your","good","some","could","them",
    "see","other","than","then","now","look","only","come","its","over","think","also","back","after","use",
    "two","how","our","work","first","well","way","even","new","want","because","any","these","give","day",
    "code","system","window","script","terminal","fast","keyboard","focus","build","clean","server","cloud",
    "memory","screen","pixel","binary","matrix","stream","modern","design","simple","power","shell","logic"
)
$rand = [System.Random]::new()

function New-Prompt([int]$wordCount = 28) {
    $picked = for ($i = 0; $i -lt $wordCount; $i++) { $words[$rand.Next($words.Count)] }
    return ($picked -join " ")
}

[Console]::Write("$esc[?25l$esc[2J")
try {
    while ($true) {
        $target = New-Prompt 26
        $typed = ""
        $startTime = $null
        $totalKeystrokes = 0
        $errors = 0
        [Console]::Write("$esc[2J")

        while ($true) {
            [int]$w = [Math]::Max(40, [int]$Host.UI.RawUI.WindowSize.Width)
            [int]$h = [Math]::Max(14, [int]$Host.UI.RawUI.WindowSize.Height)
            [int]$boxW = [Math]::Min(74, $w - 6)
            [int]$left = [Math]::Max(3, [int](($w - $boxW) / 2))
            [int]$top  = [Math]::Max(3, [int](($h - 10) / 2))

            [double]$elapsedSec = if ($null -ne $startTime) { [Math]::Max(0.2, ((Get-Date) - $startTime).TotalSeconds) } else { 0.0 }
            [int]$correctChars = 0
            for ($i = 0; $i -lt $typed.Length; $i++) {
                if ($typed[$i] -eq $target[$i]) { $correctChars++ }
            }
            [double]$wpm = if ($elapsedSec -gt 0) { [Math]::Round(($correctChars / 5.0) / ($elapsedSec / 60.0), 1) } else { 0.0 }
            [double]$acc = if ($totalKeystrokes -gt 0) { [Math]::Round((($totalKeystrokes - $errors) / $totalKeystrokes) * 100.0, 1) } else { 100.0 }

            $sb = New-Object System.Text.StringBuilder
            [void]$sb.Append("$esc[$top;${left}H$esc[2K$mauve TYPING TEST   $teal WPM: $text$($wpm.ToString('0.0'))   $teal ACC: $text$($acc.ToString('0.0'))%   $yellow PB: $($bestWpm.ToString('0.0')) WPM$reset")
            [void]$sb.Append("$esc[$($top + 1);${left}H$esc[2K$dim" + ("-" * $boxW) + "$reset")

            # Word-wrap target text cleanly into lines of max $boxW
            $lines = [System.Collections.Generic.List[string]]::new()
            $curLine = ""
            foreach ($word in $target.Split(' ')) {
                if ($curLine.Length -eq 0) { $curLine = $word }
                elseif (($curLine.Length + 1 + $word.Length) -le $boxW) { $curLine += " " + $word }
                else { $lines.Add($curLine); $curLine = $word }
            }
            if ($curLine.Length -gt 0) { $lines.Add($curLine) }

            # Reconstruct exact char indices across wrapped lines
            [int]$charIdx = 0
            for ($li = 0; $li -lt $lines.Count; $li++) {
                [int]$row = $top + 3 + $li
                [void]$sb.Append("$esc[$row;${left}H$esc[2K")
                $lineStr = $lines[$li]
                for ($ci = 0; $ci -lt $lineStr.Length; $ci++) {
                    $ch = $lineStr[$ci]
                    if ($charIdx -lt $typed.Length) {
                        if ($typed[$charIdx] -eq $ch) {
                            [void]$sb.Append("$green$ch$reset")
                        } else {
                            $dispErr = if ($ch -eq ' ') { '_' } else { $ch }
                            [void]$sb.Append("$red$dispErr$reset")
                        }
                    } elseif ($charIdx -eq $typed.Length) {
                        [void]$sb.Append("$cursorBg$ch$reset")
                    } else {
                        [void]$sb.Append("$subtext$ch$reset")
                    }
                    $charIdx++
                }
                # Account for the space between wrapped lines
                if ($li -lt ($lines.Count - 1)) {
                    if ($charIdx -eq $typed.Length) {
                        [void]$sb.Append("$cursorBg $reset")
                    }
                    $charIdx++
                }
            }

            [int]$footRow = $top + 4 + $lines.Count
            [void]$sb.Append("$esc[$footRow;${left}H$esc[2K$dim" + ("-" * $boxW) + "$reset")
            [void]$sb.Append("$esc[$($footRow + 1);${left}H$esc[2K$dim Start typing to begin  |  [Tab] New Words  [Esc] Quit$reset")
            [Console]::Write($sb.ToString())

            if ($typed.Length -ge $target.Length) {
                $isNewPb = $false
                if ($wpm -gt $bestWpm -and $acc -ge 80.0) {
                    $bestWpm = $wpm
                    $isNewPb = $true
                    @{ BestWpm = $bestWpm } | ConvertTo-Json | Set-Content $pbFile -Encoding UTF8
                }
                $pbMsg = if ($isNewPb) { "$yellow NEW PERSONAL BEST! " } else { "" }
                [Console]::Write("$esc[$($footRow + 1);${left}H$esc[2K$pbMsg$green Done! $text$($wpm.ToString('0.0')) WPM ($($acc.ToString('0.0'))% acc)  $dim|  [Enter/Tab] Next  [Esc] Quit$reset")
                while ($true) {
                    $endK = [Console]::ReadKey($true)
                    if ($endK.Key -eq 'Escape') { return }
                    if ($endK.Key -eq 'Enter' -or $endK.Key -eq 'Tab') { break }
                }
                break
            }

            $k = [Console]::ReadKey($true)
            if ($k.Key -eq 'Escape') { return }
            if ($k.Key -eq 'Tab') { break }
            if ($k.Key -eq 'Backspace') {
                if ($typed.Length -gt 0) {
                    $typed = $typed.Substring(0, $typed.Length - 1)
                }
            } elseif ($k.KeyChar -ge [char]32 -and $k.KeyChar -le [char]126) {
                if ($null -eq $startTime) { $startTime = Get-Date }
                $totalKeystrokes++
                if ($k.KeyChar -ne $target[$typed.Length]) { $errors++ }
                $typed += $k.KeyChar
            }
        }
    }
} finally {
    [Console]::Write("$esc[2J$esc[H$esc[?25h")
}
