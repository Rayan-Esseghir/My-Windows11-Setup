param(
    [int]$IntervalMs = 1000
)

$esc = [char]27
$reset = "$esc[0m"
$mauve    = "$esc[38;2;203;166;247m"
$sapphire = "$esc[38;2;116;199;236m"
$teal     = "$esc[38;2;148;226;213m"
$peach    = "$esc[38;2;250;179;135m"
$green    = "$esc[38;2;166;227;161m"
$red      = "$esc[38;2;243;139;168m"
$text     = "$esc[38;2;205;214;244m"
$subtext  = "$esc[38;2;166;173;200m"
$dim      = "$esc[38;2;88;91;112m"

$sparks = @(" ", [char]0x2581, [char]0x2582, [char]0x2583, [char]0x2584, [char]0x2585, [char]0x2586, [char]0x2587, [char]0x2588)

function Get-Sparkline($valList, [double]$maxVal, [int]$width, [string]$color) {
    if ($width -le 0) { return "" }
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.Append($color)
    [int]$cnt = $valList.Count
    [int]$start = [Math]::Max(0, $cnt - $width)
    [int]$pad = $width - ($cnt - $start)
    if ($pad -gt 0) { [void]$sb.Append("$dim" + ("." * $pad) + "$color") }
    for ($i = $start; $i -lt $cnt; $i++) {
        [double]$v = [double]$valList[$i]
        $ratio = if ($maxVal -gt 0) { [Math]::Max(0.0, [Math]::Min(1.0, $v / $maxVal)) } else { 0.0 }
        [int]$idx = [int][Math]::Round($ratio * 8)
        [void]$sb.Append($sparks[$idx])
    }
    return $sb.ToString()
}

function Get-Meter([double]$pct, [int]$width) {
    if ($width -lt 4) { return "" }
    $clamped = [Math]::Max(0.0, [Math]::Min(100.0, $pct))
    [int]$fill = [int][Math]::Round(($clamped / 100.0) * $width)
    $col = if ($clamped -ge 85) { $red } elseif ($clamped -ge 65) { $peach } else { $green }
    $fStr = ([string][char]0x2588) * $fill
    $eStr = ([string][char]0x2591) * ($width - $fill)
    return "$col$fStr$dim$eStr$reset"
}

function Format-Rate([double]$bytesPerSec) {
    if ($bytesPerSec -ge 1MB) { return "{0,6:N1} MB/s" -f ($bytesPerSec / 1MB) }
    if ($bytesPerSec -ge 1KB) { return "{0,6:N1} KB/s" -f ($bytesPerSec / 1KB) }
    return "{0,6:N0}  B/s" -f $bytesPerSec
}

function Push-Sample($list, [double]$val, [int]$maxLen = 120) {
    $list.Add($val)
    while ($list.Count -gt $maxLen) { $list.RemoveAt(0) }
}

# Initialize PerformanceCounters with safe fallbacks
$cpuCounter = $null
try {
    $cpuCounter = New-Object System.Diagnostics.PerformanceCounter("Processor", "% Processor Time", "_Total")
    $null = $cpuCounter.NextValue()
} catch { $cpuCounter = $null }

$memAvailCounter = $null
try {
    $memAvailCounter = New-Object System.Diagnostics.PerformanceCounter("Memory", "Available MBytes")
    $null = $memAvailCounter.NextValue()
} catch { $memAvailCounter = $null }

$osInfo = Get-CimInstance Win32_OperatingSystem
$cpuName = (Get-CimInstance Win32_Processor | Select-Object -First 1 -ExpandProperty Name).Trim()
[double]$totalRamGB = [Math]::Round($osInfo.TotalVisibleMemorySize / 1MB, 1)
$bootTime = $osInfo.LastBootUpTime

function Get-NetBytes {
    [long]$rx = 0; [long]$tx = 0
    try {
        foreach ($ni in [System.Net.NetworkInformation.NetworkInterface]::GetAllNetworkInterfaces()) {
            if ($ni.OperationalStatus -eq 'Up' -and $ni.NetworkInterfaceType -ne 'Loopback') {
                $stats = $ni.GetIPStatistics()
                $rx += $stats.BytesReceived
                $tx += $stats.BytesSent
            }
        }
    } catch {}
    return [long[]]@($rx, $tx)
}

$cpuHist = [System.Collections.Generic.List[double]]::new()
$ramHist = [System.Collections.Generic.List[double]]::new()
$rxHist  = [System.Collections.Generic.List[double]]::new()
$txHist  = [System.Collections.Generic.List[double]]::new()

$prevNet = Get-NetBytes
$prevTime = Get-Date
$lastW = -1; $lastH = -1

[Console]::Write("$esc[?25l$esc[2J")
try {
    while ($true) {
        while ([Console]::KeyAvailable) {
            $k = [Console]::ReadKey($true)
            switch ($k.Key) {
                'Q'         { return }
                'Escape'    { return }
                'UpArrow'   { $IntervalMs = [Math]::Max(250, $IntervalMs - 250) }
                'DownArrow' { $IntervalMs = [Math]::Min(5000, $IntervalMs + 250) }
            }
        }

        [int]$w = [Math]::Max(40, [int]$Host.UI.RawUI.WindowSize.Width)
        [int]$h = [Math]::Max(14, [int]$Host.UI.RawUI.WindowSize.Height)
        if ($w -ne $lastW -or $h -ne $lastH) {
            [Console]::Write("$esc[2J")
            $lastW = $w; $lastH = $h
        }

        $now = Get-Date
        [double]$dt = [Math]::Max(0.1, ($now - $prevTime).TotalSeconds)
        $prevTime = $now

        # CPU %
        [double]$cpuPct = 0.0
        if ($null -ne $cpuCounter) {
            try { $cpuPct = [Math]::Round([double]$cpuCounter.NextValue(), 1) } catch { $cpuPct = 0.0 }
        } else {
            $avgLoad = (Get-CimInstance Win32_Processor | Measure-Object -Property LoadPercentage -Average).Average
            $cpuPct = if ($null -ne $avgLoad) { [Math]::Round([double]$avgLoad, 1) } else { 0.0 }
        }

        # RAM %
        [double]$freeRamGB = 0.0
        if ($null -ne $memAvailCounter) {
            try { $freeRamGB = [Math]::Round(([double]$memAvailCounter.NextValue()) / 1024.0, 1) } catch {}
        } else {
            $osNow = Get-CimInstance Win32_OperatingSystem
            $freeRamGB = [Math]::Round($osNow.FreePhysicalMemory / 1MB, 1)
        }
        [double]$usedRamGB = [Math]::Max(0.0, [Math]::Round($totalRamGB - $freeRamGB, 1))
        [double]$ramPct = if ($totalRamGB -gt 0) { [Math]::Round(($usedRamGB / $totalRamGB) * 100.0, 1) } else { 0.0 }

        # Network throughput
        [long[]]$curNet = Get-NetBytes
        [double]$rxRate = [Math]::Max(0.0, ($curNet[0] - $prevNet[0]) / $dt)
        [double]$txRate = [Math]::Max(0.0, ($curNet[1] - $prevNet[1]) / $dt)
        $prevNet = $curNet

        Push-Sample $cpuHist $cpuPct
        Push-Sample $ramHist $ramPct
        Push-Sample $rxHist  $rxRate
        Push-Sample $txHist  $txRate

        [double]$maxNet = 10240.0
        foreach ($v in $rxHist) { if ($v -gt $maxNet) { $maxNet = $v } }
        foreach ($v in $txHist) { if ($v -gt $maxNet) { $maxNet = $v } }

        # Disk C:
        $drive = Get-PSDrive -Name C -ErrorAction SilentlyContinue
        [double]$diskUsedGB = if ($drive) { [Math]::Round($drive.Used / 1GB, 1) } else { 0.0 }
        [double]$diskTotGB  = if ($drive) { [Math]::Round(($drive.Used + $drive.Free) / 1GB, 1) } else { 1.0 }
        [double]$diskPct    = [Math]::Round(($diskUsedGB / [Math]::Max(1.0, $diskTotGB)) * 100.0, 1)

        # Uptime
        $up = $now - $bootTime
        $upStr = "{0}d {1:D2}h {2:D2}m" -f $up.Days, $up.Hours, $up.Minutes

        [int]$innerW = $w - 4
        [int]$meterW = [Math]::Max(10, [int]($innerW * 0.36))
        [int]$sparkW = [Math]::Max(6, $innerW - $meterW - 34)

        $sb = New-Object System.Text.StringBuilder
        $hr = "$dim" + ("-" * $innerW) + "$reset"

        $title = "$mauve SYSMON $dim| $text$($env:COMPUTERNAME) $dim| $subtext Up: $upStr $dim| $subtext$($now.ToString('HH:mm:ss'))"
        $shortCpu = if ($cpuName.Length -gt $innerW) { $cpuName.Substring(0, $innerW) } else { $cpuName }

        $lines = @(
            $title,
            "$dim $shortCpu",
            $hr,
            ("$sapphire CPU  $text{0,5:N1}%  " -f $cpuPct) + (Get-Meter $cpuPct $meterW) + "  " + (Get-Sparkline $cpuHist 100.0 $sparkW $sapphire),
            ("$teal RAM  $text{0,5:N1}%  " -f $ramPct) + (Get-Meter $ramPct $meterW) + "  " + (Get-Sparkline $ramHist 100.0 $sparkW $teal) + " $subtext($usedRamGB/$totalRamGB GB)",
            ("$peach DISK $text{0,5:N1}%  " -f $diskPct) + (Get-Meter $diskPct $meterW) + "  $subtext$diskUsedGB / $diskTotGB GB (C:)",
            $hr,
            ("$green NET DOWN $text" + (Format-Rate $rxRate) + "  " + (Get-Sparkline $rxHist $maxNet ([Math]::Max(6, $innerW - 24)) $green)),
            ("$mauve NET UP   $text" + (Format-Rate $txRate) + "  " + (Get-Sparkline $txHist $maxNet ([Math]::Max(6, $innerW - 24)) $mauve)),
            $hr,
            "$dim Refresh: $($IntervalMs)ms  |  [Up/Down] Speed  [Q] Quit$reset"
        )

        for ($i = 0; $i -lt $lines.Count -and $i -lt $h; $i++) {
            [int]$rowNum = $i + 1
            [void]$sb.Append("$esc[$rowNum;2H$esc[2K$($lines[$i])$reset")
        }

        [Console]::Write($sb.ToString())
        Start-Sleep -Milliseconds $IntervalMs
    }
} finally {
    [Console]::Write("$esc[2J$esc[H$esc[?25h")
}
