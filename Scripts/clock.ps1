param(
    [ValidateSet("lavender", "rosewater", "teal", "mauve", "sapphire", "peach", "green", "yellow", "text")]
    [string]$Color = "lavender",
    [ValidateSet("block", "slim", "outline")]
    [string]$Font = "block",
    [int]$PomodoroMinutes = 25,
    [int]$BreakMinutes = 5,
    [string]$WorldZone = "UTC",
    [switch]$Seconds,
    [switch]$Hour12,
    [switch]$NoDate,
    [switch]$Blink,
    [switch]$Minimal
)

$esc = [char]27

# Three clean 5-row digit fonts (strictly fixed-width per glyph so digits never jitter)
$b = [string][char]0x2588
$fonts = @{
    "block" = @{
        '0' = @("$b$b$b$b$b$b", "$b$b  $b$b", "$b$b  $b$b", "$b$b  $b$b", "$b$b$b$b$b$b")
        '1' = @("    $b$b", "    $b$b", "    $b$b", "    $b$b", "    $b$b")
        '2' = @("$b$b$b$b$b$b", "    $b$b", "$b$b$b$b$b$b", "$b$b    ", "$b$b$b$b$b$b")
        '3' = @("$b$b$b$b$b$b", "    $b$b", "$b$b$b$b$b$b", "    $b$b", "$b$b$b$b$b$b")
        '4' = @("$b$b  $b$b", "$b$b  $b$b", "$b$b$b$b$b$b", "    $b$b", "    $b$b")
        '5' = @("$b$b$b$b$b$b", "$b$b    ", "$b$b$b$b$b$b", "    $b$b", "$b$b$b$b$b$b")
        '6' = @("$b$b$b$b$b$b", "$b$b    ", "$b$b$b$b$b$b", "$b$b  $b$b", "$b$b$b$b$b$b")
        '7' = @("$b$b$b$b$b$b", "    $b$b", "    $b$b", "    $b$b", "    $b$b")
        '8' = @("$b$b$b$b$b$b", "$b$b  $b$b", "$b$b$b$b$b$b", "$b$b  $b$b", "$b$b$b$b$b$b")
        '9' = @("$b$b$b$b$b$b", "$b$b  $b$b", "$b$b$b$b$b$b", "    $b$b", "$b$b$b$b$b$b")
        ':' = @("  ", "$b$b", "  ", "$b$b", "  ")
        '.' = @("  ", "  ", "  ", "  ", "$b$b")
        ' ' = @("  ", "  ", "  ", "  ", "  ")
    }
    "slim" = @{
        '0' = @("┏━━━┓", "┃   ┃", "┃   ┃", "┃   ┃", "┗━━━┛")
        '1' = @("  ━━┓", "    ┃", "    ┃", "    ┃", "    ╹")
        '2' = @("┏━━━┓", "    ┃", "┏━━━┛", "┃    ", "┗━━━┛")
        '3' = @("┏━━━┓", "    ┃", " ━━━┫", "    ┃", "┗━━━┛")
        '4' = @("╻   ╻", "┃   ┃", "┗━━━┫", "    ┃", "    ╹")
        '5' = @("┏━━━┓", "┃    ", "┗━━━┓", "    ┃", "┗━━━┛")
        '6' = @("┏━━━┓", "┃    ", "┣━━━┓", "┃   ┃", "┗━━━┛")
        '7' = @("┏━━━┓", "    ┃", "    ┃", "    ┃", "    ╹")
        '8' = @("┏━━━┓", "┃   ┃", "┣━━━┫", "┃   ┃", "┗━━━┛")
        '9' = @("┏━━━┓", "┃   ┃", "┗━━━┫", "    ┃", "┗━━━┛")
        ':' = @(" ", "●", " ", "●", " ")
        '.' = @(" ", " ", " ", " ", "●")
        ' ' = @(" ", " ", " ", " ", " ")
    }
    "outline" = @{
        '0' = @("╔════╗", "║    ║", "║    ║", "║    ║", "╚════╝")
        '1' = @("   ═╗ ", "    ║ ", "    ║ ", "    ║ ", "   ═╩═")
        '2' = @("╔════╗", "     ║", "╔════╝", "║     ", "╚════╝")
        '3' = @("╔════╗", "     ║", " ════╣", "     ║", "╚════╝")
        '4' = @("╗    ╗", "║    ║", "╚════╣", "     ║", "     ╝")
        '5' = @("╔════╗", "║     ", "╚════╗", "     ║", "╚════╝")
        '6' = @("╔════╗", "║     ", "╠════╗", "║    ║", "╚════╝")
        '7' = @("╔════╗", "     ║", "     ║", "     ║", "     ╝")
        '8' = @("╔════╗", "║    ║", "╠════╣", "║    ║", "╚════╝")
        '9' = @("╔════╗", "║    ║", "╚════╣", "     ║", "╚════╝")
        ':' = @("  ", "[]", "  ", "[]", "  ")
        '.' = @("  ", "  ", "  ", "  ", "[]")
        ' ' = @("  ", "  ", "  ", "  ", "  ")
    }
}

$fontOrder = @("block", "slim", "outline")
$fontIdx   = [Math]::Max(0, [Array]::IndexOf($fontOrder, $Font))

$softOrder = @("lavender", "rosewater", "teal", "mauve", "sapphire", "peach", "green", "yellow", "text")
$softRgb = @{
    "lavender"  = "$esc[38;2;180;190;254m"
    "rosewater" = "$esc[38;2;245;224;220m"
    "teal"      = "$esc[38;2;148;226;213m"
    "mauve"     = "$esc[38;2;203;166;247m"
    "sapphire"  = "$esc[38;2;116;199;236m"
    "peach"     = "$esc[38;2;250;179;135m"
    "green"     = "$esc[38;2;166;227;161m"
    "yellow"    = "$esc[38;2;249;226;175m"
    "text"      = "$esc[38;2;205;214;244m"
}
$subtextRgb = "$esc[38;2;166;173;200m"
$dimRgb     = "$esc[38;2;88;91;112m"
$greenRgb   = "$esc[38;2;166;227;161m"
$redRgb     = "$esc[38;2;243;139;168m"
$reset      = "$esc[0m"

# World clock zones list (cycles with W)
$worldZones = @(
    @{ Label = "UTC";      Id = "UTC" },
    @{ Label = "New York"; Id = "Eastern Standard Time" },
    @{ Label = "London";   Id = "GMT Standard Time" },
    @{ Label = "Paris";    Id = "Romance Standard Time" },
    @{ Label = "Tokyo";    Id = "Tokyo Standard Time" },
    @{ Label = "Dubai";    Id = "Arabian Standard Time" }
)
$worldIdx = 0
for ($i = 0; $i -lt $worldZones.Count; $i++) {
    if ($worldZones[$i].Label -ieq $WorldZone -or $worldZones[$i].Id -ieq $WorldZone) {
        $worldIdx = $i; break
    }
}

$colorIdx   = [Math]::Max(0, [Array]::IndexOf($softOrder, $Color))
$showSec    = [bool]$Seconds
$use12h     = [bool]$Hour12
$showDate   = -not $NoDate
$blinkCol   = [bool]$Blink
$showHelp   = -not $Minimal
$showBar    = -not $Minimal
$showWorld  = $false

# Modes: "clock", "pomodoro", "stopwatch", "countdown"
$mode          = "clock"
$pomoIsBreak   = $false
$pomoRunning   = $false
$pomoSessions  = 0
$pomoWorkMins  = [Math]::Max(1, [Math]::Min(180, $PomodoroMinutes))
$pomoBreakMins = [Math]::Max(1, [Math]::Min(60, $BreakMinutes))
$pomoTotal     = [TimeSpan]::FromMinutes($pomoWorkMins)
$pomoRemain    = $pomoTotal

$swRunning   = $false
$swElapsed   = [TimeSpan]::Zero
$swLaps      = [System.Collections.Generic.List[string]]::new()
$swLapN      = 0                      # total laps ever taken (the list below is capped, the counter is not)
$swLastLap   = [TimeSpan]::Zero       # elapsed time at the previous lap, used for split times
$maxLaps     = 5

$cdMinutes   = 10
$cdTotal     = [TimeSpan]::FromMinutes($cdMinutes)
$cdRemain    = $cdTotal
$cdRunning   = $false

$clk         = [System.Diagnostics.Stopwatch]::StartNew()   # monotonic clock: immune to DST / system time changes
$lastElapsed = $clk.Elapsed
$lastContentW = -1
$lastW       = -1
$lastH       = -1
$lastState   = ""

# Floors everything (the old code used [int] casts, which ROUND: 950ms became tenth "10", 59.6 min became minute 60...)
function Format-Stopwatch([TimeSpan]$t, [bool]$tenths = $true) {
    $tn = [int][Math]::Floor($t.Milliseconds / 100)
    $hrs = [int][Math]::Floor($t.TotalHours)
    if ($hrs -gt 0) {
        if ($tenths) { return "{0}:{1:D2}:{2:D2}.{3}" -f $hrs, $t.Minutes, $t.Seconds, $tn }
        return "{0}:{1:D2}:{2:D2}" -f $hrs, $t.Minutes, $t.Seconds
    }
    if ($tenths) { return "{0:D2}:{1:D2}.{2}" -f $t.Minutes, $t.Seconds, $tn }
    return "{0:D2}:{1:D2}" -f $t.Minutes, $t.Seconds
}

function Adjust-PomodoroMinutes([int]$deltaMins) {
    if (-not $script:pomoIsBreak) {
        $script:pomoWorkMins = [Math]::Max(1, [Math]::Min(180, $script:pomoWorkMins + $deltaMins))
        $script:pomoTotal    = [TimeSpan]::FromMinutes($script:pomoWorkMins)
        $newRem              = $script:pomoRemain.Add([TimeSpan]::FromMinutes($deltaMins))
        if ($newRem.TotalSeconds -lt 60) { $newRem = [TimeSpan]::FromMinutes(1) }
        if ($newRem -gt $script:pomoTotal) { $newRem = $script:pomoTotal }
        $script:pomoRemain   = if ($script:pomoRunning) { $newRem } else { $script:pomoTotal }
    } else {
        $script:pomoBreakMins = [Math]::Max(1, [Math]::Min(60, $script:pomoBreakMins + $deltaMins))
        $script:pomoTotal     = [TimeSpan]::FromMinutes($script:pomoBreakMins)
        $newRem               = $script:pomoRemain.Add([TimeSpan]::FromMinutes($deltaMins))
        if ($newRem.TotalSeconds -lt 60) { $newRem = [TimeSpan]::FromMinutes(1) }
        if ($newRem -gt $script:pomoTotal) { $newRem = $script:pomoTotal }
        $script:pomoRemain    = if ($script:pomoRunning) { $newRem } else { $script:pomoTotal }
    }
    $script:lastW = -1
}

function Set-PomodoroPreset([int]$workM, [int]$breakM) {
    $script:pomoWorkMins  = $workM
    $script:pomoBreakMins = $breakM
    $script:pomoIsBreak   = $false
    $script:pomoRunning   = $false
    $script:pomoTotal     = [TimeSpan]::FromMinutes($workM)
    $script:pomoRemain    = $script:pomoTotal
    $script:lastW         = -1
}

[Console]::Write("$esc[?25l$esc[2J")
try {
    while ($true) {
        $nowDt = Get-Date
        $curElapsed = $clk.Elapsed
        $delta = $curElapsed - $lastElapsed
        $lastElapsed = $curElapsed

        # Update active timers. They tick in EVERY mode, so a stopwatch started and then
        # hidden behind the clock view keeps counting instead of silently freezing.
        if ($pomoRunning) {
            $pomoRemain -= $delta
            if ($pomoRemain.TotalSeconds -le 0) {
                [Console]::Write("`a")
                if (-not $pomoIsBreak) {
                    $pomoSessions++
                    $pomoIsBreak = $true
                    $pomoTotal   = [TimeSpan]::FromMinutes($pomoBreakMins)
                    $pomoRemain  = $pomoTotal
                } else {
                    $pomoIsBreak = $false
                    $pomoTotal   = [TimeSpan]::FromMinutes($pomoWorkMins)
                    $pomoRemain  = $pomoTotal
                }
                $pomoRunning = $false
                $lastW = -1
            }
        }
        if ($swRunning) {
            $swElapsed += $delta
        }
        if ($cdRunning) {
            $cdRemain -= $delta
            if ($cdRemain.TotalSeconds -le 0) {
                $cdRemain = [TimeSpan]::Zero
                $cdRunning = $false
                [Console]::Write("`a")
            }
        }

        if ([Console]::KeyAvailable) {
            $k = [Console]::ReadKey($true)
            switch ($k.Key) {
                'Q'         { return }
                'Escape'    { return }
                'C'         { $colorIdx = ($colorIdx + 1) % $softOrder.Count }
                'F'         { $fontIdx  = ($fontIdx + 1) % $fontOrder.Count; $lastW = -1 }
                'S'         { $showSec  = -not $showSec; $lastW = -1 }
                'T'         { $use12h   = -not $use12h; $lastW = -1 }
                'D'         { $showDate = -not $showDate; $lastW = -1 }
                'B'         { $blinkCol = -not $blinkCol }
                'G'         { $showBar  = -not $showBar; $lastW = -1 }
                'W'         {
                    if (-not $showWorld) { $showWorld = $true }
                    else {
                        $worldIdx = ($worldIdx + 1) % $worldZones.Count
                        if ($worldIdx -eq 0) { $showWorld = $false }
                    }
                    $lastW = -1
                }
                'H'         { $showHelp = -not $showHelp; $lastW = -1 }
                'M'         {
                    $zen = ($showHelp -or $showBar -or $showDate)
                    $showHelp = -not $zen
                    $showBar  = -not $zen
                    $showDate = -not $zen
                    $lastW = -1
                }
                'P'         {
                    if ($mode -ne "pomodoro") {
                        $mode = "pomodoro"; $pomoRunning = $true
                    } else {
                        $pomoRunning = -not $pomoRunning
                    }
                    $lastW = -1
                }
                'K'         {
                    if ($mode -ne "stopwatch") {
                        $mode = "stopwatch"; $swRunning = $true
                    } else {
                        $swRunning = -not $swRunning
                    }
                    $lastW = -1
                }
                'N'         {
                    if ($mode -ne "countdown") {
                        $mode = "countdown"; $cdRunning = $true
                    } else {
                        $cdRunning = -not $cdRunning
                    }
                    $lastW = -1
                }
                'Spacebar'  {
                    if ($mode -eq "pomodoro")      { $pomoRunning = -not $pomoRunning }
                    elseif ($mode -eq "stopwatch") { $swRunning   = -not $swRunning }
                    elseif ($mode -eq "countdown") { $cdRunning   = -not $cdRunning }
                }
                'L'         {
                    if ($mode -eq "stopwatch") {
                        if ($swElapsed.TotalMilliseconds -gt 0) {
                            $swLapN++
                            $split = $swElapsed - $swLastLap
                            $swLastLap = $swElapsed
                            $swLaps.Insert(0, ("Lap {0,2}   {1}   (+{2})" -f $swLapN, (Format-Stopwatch $swElapsed), (Format-Stopwatch $split)))
                            while ($swLaps.Count -gt $maxLaps) { $swLaps.RemoveAt($swLaps.Count - 1) }
                            $lastW = -1
                        }
                    }
                }
                # Pomodoro & Countdown time controls (work both paused and running!)
                'UpArrow'   {
                    if ($mode -eq "pomodoro")      { Adjust-PomodoroMinutes 5 }
                    elseif ($mode -eq "countdown") {
                        $cdMinutes = [Math]::Min(180, $cdMinutes + 1)
                        $cdTotal = [TimeSpan]::FromMinutes($cdMinutes)
                        $cdRemain = if ($cdRunning) { $cdRemain.Add([TimeSpan]::FromMinutes(1)) } else { $cdTotal }
                        $lastW = -1
                    }
                }
                'DownArrow' {
                    if ($mode -eq "pomodoro")      { Adjust-PomodoroMinutes -5 }
                    elseif ($mode -eq "countdown") {
                        $cdMinutes = [Math]::Max(1, $cdMinutes - 1)
                        $cdTotal = [TimeSpan]::FromMinutes($cdMinutes)
                        $cdRemain = if ($cdRunning) { [TimeSpan]::FromSeconds([Math]::Max(60, $cdRemain.TotalSeconds - 60)) } else { $cdTotal }
                        $lastW = -1
                    }
                }
                'RightArrow' {
                    if ($mode -eq "pomodoro") { Adjust-PomodoroMinutes 1 }
                }
                'LeftArrow' {
                    if ($mode -eq "pomodoro") { Adjust-PomodoroMinutes -1 }
                }
                'OemPlus'   {
                    if ($mode -eq "pomodoro")      { Adjust-PomodoroMinutes 1 }
                    elseif ($mode -eq "countdown") {
                        $cdMinutes = [Math]::Min(180, $cdMinutes + 1)
                        $cdTotal = [TimeSpan]::FromMinutes($cdMinutes)
                        $cdRemain = if ($cdRunning) { $cdRemain.Add([TimeSpan]::FromMinutes(1)) } else { $cdTotal }
                        $lastW = -1
                    }
                }
                'OemMinus'  {
                    if ($mode -eq "pomodoro")      { Adjust-PomodoroMinutes -1 }
                    elseif ($mode -eq "countdown") {
                        $cdMinutes = [Math]::Max(1, $cdMinutes - 1)
                        $cdTotal = [TimeSpan]::FromMinutes($cdMinutes)
                        $cdRemain = if ($cdRunning) { [TimeSpan]::FromSeconds([Math]::Max(60, $cdRemain.TotalSeconds - 60)) } else { $cdTotal }
                        $lastW = -1
                    }
                }
                # Quick Pomodoro Presets: 1 (25/5), 2 (50/10), 3 (90/15) & Phase Switch (Tab)
                'D1'        { if ($mode -eq "pomodoro") { Set-PomodoroPreset 25 5 } }
                'D2'        { if ($mode -eq "pomodoro") { Set-PomodoroPreset 50 10 } }
                'D3'        { if ($mode -eq "pomodoro") { Set-PomodoroPreset 90 15 } }
                'Tab'       {
                    if ($mode -eq "pomodoro") {
                        $pomoIsBreak = -not $pomoIsBreak
                        $pomoRunning = $false
                        $pomoTotal   = [TimeSpan]::FromMinutes($(if ($pomoIsBreak) { $pomoBreakMins } else { $pomoWorkMins }))
                        $pomoRemain  = $pomoTotal
                        $lastW = -1
                    }
                }
                'R'         {
                    if ($mode -eq "pomodoro") {
                        $pomoTotal  = [TimeSpan]::FromMinutes($(if ($pomoIsBreak) { $pomoBreakMins } else { $pomoWorkMins }))
                        $pomoRemain = $pomoTotal
                        $pomoRunning = $false
                        $lastW = -1
                    } elseif ($mode -eq "stopwatch") {
                        $swElapsed = [TimeSpan]::Zero; $swRunning = $false; $swLaps.Clear(); $swLapN = 0; $swLastLap = [TimeSpan]::Zero; $lastW = -1
                    } elseif ($mode -eq "countdown") {
                        $cdRemain = $cdTotal; $cdRunning = $false; $lastW = -1
                    }
                }
                'X'         { $mode = "clock"; $lastW = -1 }
            }
            $lastState = ""
        }

        $w = [Math]::Max(24, [int]$Host.UI.RawUI.WindowSize.Width)
        $h = [Math]::Max(12, [int]$Host.UI.RawUI.WindowSize.Height)
        if ($w -ne $lastW -or $h -ne $lastH) {
            [Console]::Write("$esc[2J")
            $lastW = $w; $lastH = $h; $lastState = ""
        }

        $statusTag = ""
        $progress  = 0.0

        switch ($mode) {
            "pomodoro" {
                $mins = [int][Math]::Floor($pomoRemain.TotalMinutes)
                $secs = $pomoRemain.Seconds
                $rawTime = "{0:D2}:{1:D2}" -f $mins, $secs
                $progress = 1.0 - ($pomoRemain.TotalSeconds / [Math]::Max(1, $pomoTotal.TotalSeconds))
                $phase = if ($pomoIsBreak) { "BREAK ($($pomoBreakMins)m)" } else { "FOCUS ($($pomoWorkMins)m)" }
                $stateWord = if ($pomoRunning) { "RUNNING" } else { "PAUSED" }
                $statusTag = "POMODORO · $phase · $stateWord · Done: $pomoSessions"
            }
            "stopwatch" {
                $rawTime = Format-Stopwatch $swElapsed
                $progress = ($swElapsed.Seconds + ($swElapsed.Milliseconds / 1000.0)) / 60.0
                $stateWord = if ($swRunning) { "RUNNING" } else { "PAUSED" }
                $statusTag = "STOPWATCH · $stateWord · Laps: $swLapN"
            }
            "countdown" {
                $mins = [int][Math]::Floor($cdRemain.TotalMinutes)
                $secs = $cdRemain.Seconds
                $rawTime = "{0:D2}:{1:D2}" -f $mins, $secs
                $progress = 1.0 - ($cdRemain.TotalSeconds / [Math]::Max(1, $cdTotal.TotalSeconds))
                $statusTag = if ($cdRemain.TotalSeconds -le 0) { "TIMER DONE! (R to reset, X for clock)" }
                             elseif ($cdRunning) { "TIMER ($($cdMinutes)m) · RUNNING" }
                             else { "TIMER ($($cdMinutes)m) · PAUSED (Up/Down +/-1m)" }
            }
            default {
                $fmt = if ($use12h) { if ($showSec) { "hh:mm:ss" } else { "hh:mm" } } else { if ($showSec) { "HH:mm:ss" } else { "HH:mm" } }
                $rawTime = $nowDt.ToString($fmt)
                $progress = ($nowDt.Second + ($nowDt.Millisecond / 1000.0)) / 60.0
            }
        }

        # In clock view, show any timers that are still running in the background
        $bgTag = ""
        if ($mode -eq "clock") {
            $bg = @()
            if ($swRunning) { $bg += "SW " + (Format-Stopwatch $swElapsed $false) }
            if ($cdRunning) { $bg += ("TIMER {0:D2}:{1:D2}" -f [int][Math]::Floor($cdRemain.TotalMinutes), $cdRemain.Seconds) }
            if ($pomoRunning) { $bg += ("POMO {0:D2}:{1:D2}" -f [int][Math]::Floor($pomoRemain.TotalMinutes), $pomoRemain.Seconds) }
            if ($bg.Count -gt 0) { $bgTag = $bg -join "  ·  " }
        }

        $hideCol = $blinkCol -and (($nowDt.Second % 2) -eq 1)
        $dispNow = if ($hideCol) { $rawTime.Replace(':', ' ') } else { $rawTime }

        $cal = [System.Globalization.CultureInfo]::InvariantCulture.Calendar
        $weekNum = $cal.GetWeekOfYear($nowDt, [System.Globalization.CalendarWeekRule]::FirstFourDayWeek, [DayOfWeek]::Monday)
        $ampm = if ($use12h -and $mode -eq "clock") { " · " + $nowDt.ToString("tt") } else { "" }
        $dateStr = $nowDt.ToString("dddd, MMM dd, yyyy") + $ampm + "  ·  W$weekNum · Day $($nowDt.DayOfYear)"

        # Optional secondary world clock line
        $worldStr = ""
        if ($showWorld) {
            try {
                $wz = $worldZones[$worldIdx]
                $tz = [System.TimeZoneInfo]::FindSystemTimeZoneById($wz.Id)
                $wTime = [System.TimeZoneInfo]::ConvertTime($nowDt, $tz)
                $wFmt = if ($use12h) { "hh:mm tt" } else { "HH:mm" }
                $worldStr = "$($wz.Label): $($wTime.ToString($wFmt)) ($($wTime.ToString('ddd')))"
            } catch {
                $worldStr = "World Clock: UTC $($nowDt.ToUniversalTime().ToString('HH:mm'))"
            }
        }

        $curGlyphs = $fonts[$fontOrder[$fontIdx]]
        $lines = for ($row = 0; $row -lt 5; $row++) {
            ($dispNow.ToCharArray() | ForEach-Object { $curGlyphs[[string]$_][$row] }) -join "  "
        }
        $contentW = $lines[0].Length
        if ($contentW -ne $lastContentW) {      # digits got wider/narrower (e.g. 59:59.9 -> 1:00:00.0): wipe leftovers
            [Console]::Write("$esc[2J")
            $lastContentW = $contentW; $lastState = ""
        }
        $lapLines = @(if ($mode -eq "stopwatch") { $swLaps })
        $filledChars = [int][Math]::Round($progress * $contentW)
        $filledChars = [Math]::Max(0, [Math]::Min($contentW, $filledChars))

        $state = "$dispNow|$dateStr|$worldStr|$filledChars|$colorIdx|$fontIdx|$showDate|$showBar|$mode|$statusTag|$showHelp|$bgTag|$($lapLines -join '~')"
        if ($state -ne $lastState) {
            $lastState = $state
            $isDone = ($mode -eq "countdown" -and $cdRemain.TotalSeconds -le 0)
            $tone = if ($isDone) { $greenRgb } elseif ($mode -eq "pomodoro" -and $pomoIsBreak) { $greenRgb } else { $softRgb[$softOrder[$colorIdx]] }

            $totalH  = 5 + $(if ($showBar) { 2 } else { 0 }) + $(if ($showDate -or $mode -ne "clock") { 2 } else { 0 }) + $(if ($mode -eq "clock" -and $bgTag -ne "") { 2 } else { 0 }) + $(if ($showWorld) { 2 } else { 0 }) + $(if ($lapLines.Count -gt 0) { $lapLines.Count + 1 } else { 0 })
            $padLeft = [Math]::Max(0, [int](($w - $contentW) / 2))
            $padTop  = [Math]::Max(2, [int](($h - $totalH) / 2))

            $sb = New-Object System.Text.StringBuilder

            # 1. Digits
            [void]$sb.Append($tone)
            for ($i = 0; $i -lt 5; $i++) {
                [void]$sb.Append("$esc[$($padTop + $i);$($padLeft + 1)H$($lines[$i])")
            }

            [int]$nextRow = $padTop + 6

            # 2. Progress bar
            if ($showBar) {
                $barFilled = ([string][char]0x2501) * $filledChars
                $barEmpty  = ([string][char]0x2500) * ($contentW - $filledChars)
                [void]$sb.Append("$esc[$nextRow;$($padLeft + 1)H$tone$barFilled$dimRgb$barEmpty")
                $nextRow += 2
            }

            # 3. Date or Mode status
            $subLine = if ($mode -ne "clock") { $statusTag } elseif ($showDate) { $dateStr } else { "" }
            if ($subLine.Length -gt ($w - 8)) { $subLine = $subLine.Substring(0, [Math]::Max(1, $w - 9)) + "…" }
            $subTone = if ($mode -ne "clock") {
                if ($isDone -or ($mode -eq "pomodoro" -and $pomoIsBreak)) { $greenRgb }
                elseif (($mode -eq "pomodoro" -and $pomoRunning) -or ($mode -eq "stopwatch" -and $swRunning) -or ($mode -eq "countdown" -and $cdRunning)) { $subtextRgb }
                else { $redRgb }
            } else { $subtextRgb }

            if ($subLine -ne "") {
                $paddedSub = "   $subLine   "
                $dLeft = [Math]::Max(1, [int](($w - $paddedSub.Length) / 2) + 1)
                [void]$sb.Append("$subTone$esc[$nextRow;1H$esc[2K$esc[$nextRow;${dLeft}H$paddedSub")
                $nextRow += 2
            }

            # 3b. Background timers (clock view only)
            if ($mode -eq "clock" -and $bgTag -ne "") {
                $paddedBg = "   $bgTag   "
                $bLeft = [Math]::Max(1, [int](($w - $paddedBg.Length) / 2) + 1)
                [void]$sb.Append("$greenRgb$esc[${nextRow};1H$esc[2K$esc[$nextRow;${bLeft}H$paddedBg")
                $nextRow += 2
            }

            # 3c. Lap list (stopwatch view): newest first, split times in brackets
            if ($lapLines.Count -gt 0) {
                $lapTone = $subtextRgb
                for ($li = 0; $li -lt $lapLines.Count; $li++) {
                    $lt = $lapLines[$li]
                    $lLeft = [Math]::Max(1, [int](($w - $lt.Length) / 2) + 1)
                    $col = if ($li -eq 0) { $tone } else { $lapTone }
                    [void]$sb.Append("$col$esc[$($nextRow + $li);1H$esc[2K$esc[$($nextRow + $li);${lLeft}H$lt")
                }
                $nextRow += $lapLines.Count + 1
            }

            # 4. World clock line
            if ($showWorld -and $worldStr -ne "") {
                $paddedW = "   $worldStr   "
                $wLeft = [Math]::Max(1, [int](($w - $paddedW.Length) / 2) + 1)
                [void]$sb.Append("$dimRgb$esc[$nextRow;${wLeft}H$paddedW")
            }

            # 5. Bottom shortcut bar
            if ($showHelp -and $h -gt ($padTop + $totalH + 2)) {
                $help = switch ($mode) {
                    "pomodoro"  { "Space pause · Up/Dn +/-5m · Lt/Rt +/-1m · 1/2/3 presets · Tab break · R reset · X clock · Q quit" }
                    "stopwatch" { "Space start/pause · L lap · R reset · X clock (keeps running) · F font · C color · Q quit" }
                    "countdown" { "Space start/pause · Up/Dn +/-1m · R reset · X clock · F font · C color · Q quit" }
                    default     { "P pomodoro · K stopwatch · N timer · W world · F font · C color · S sec · T 12/24h · M zen · Q quit" }
                }
                if ($help.Length -lt ($w - 2)) {
                    $hLeft = [Math]::Max(1, [int](($w - $help.Length) / 2) + 1)
                    [void]$sb.Append("$dimRgb$esc[$($h - 1);${hLeft}H$help")
                }
            }

            [void]$sb.Append($reset)
            [Console]::Write($sb.ToString())
        }
        Start-Sleep -Milliseconds $(if ($mode -eq "stopwatch" -and $swRunning) { 30 } else { 80 })
    }
} finally {
    [Console]::Write("$esc[2J$esc[H$esc[?25h")
}
