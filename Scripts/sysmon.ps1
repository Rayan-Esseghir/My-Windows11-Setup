param([ValidateRange(250,5000)][int]$IntervalMs = 1000)

$esc = [char]27
$reset = "$esc[0m"
function Fg($r,$g,$b) { "$([char]27)[38;2;$r;$g;${b}m" }
$mauve = Fg 203 166 247; $blue = Fg 116 199 236; $teal = Fg 148 226 213
$peach = Fg 250 179 135; $green = Fg 166 227 161; $red = Fg 243 139 168
$text = Fg 205 214 244; $sub = Fg 166 173 200; $dim = Fg 88 91 112
$sparks = @(" ") + (0x2581..0x2588 | ForEach-Object { [string][char]$_ })

function Get-Level([double]$pct) {
    if ($pct -ge 85) { $red } elseif ($pct -ge 65) { $peach } else { $green }
}
function Get-Meter([double]$pct, [int]$width) {
    $fill = [int][Math]::Round([Math]::Max(0.0, [Math]::Min(100.0, $pct)) / 100 * $width)
    (Get-Level $pct) + ([string][char]0x2588 * $fill) + $dim + ([string][char]0x2591 * ($width - $fill))
}
function Get-Spark($list, [double]$max, [int]$width) {
    $start = [Math]::Max(0, $list.Count - $width)
    $out = " " * ($width - ($list.Count - $start))
    for ($i = $start; $i -lt $list.Count; $i++) {
        $out += $sparks[[int][Math]::Round([Math]::Min(1.0, $list[$i] / $max) * 8)]
    }
    $out
}
function Format-Rate([double]$n) {
    if ($n -ge 1MB) { "{0,6:N1} MB/s" -f ($n / 1MB) }
    elseif ($n -ge 1KB) { "{0,6:N1} KB/s" -f ($n / 1KB) }
    else { "{0,6:N0}  B/s" -f $n }
}
function Add-Sample($list, [double]$v) {
    $list.Add($v)
    while ($list.Count -gt 300) { $list.RemoveAt(0) }
}
# Cut to the window width, ignoring color codes, so lines never wrap
function Limit-Line([string]$line, [int]$width) {
    $out = New-Object Text.StringBuilder
    $seen = 0
    foreach ($m in [regex]::Matches($line, "\x1b\[[0-9;]*m|.")) {
        if ($m.Length -eq 1) { if ($seen -ge $width) { break }; $seen++ }
        [void]$out.Append($m.Value)
    }
    $out.ToString()
}

$cpuName = (Get-CimInstance Win32_Processor | Select-Object -First 1).Name.Trim()
$boot = (Get-CimInstance Win32_OperatingSystem).LastBootUpTime
$cores = [Environment]::ProcessorCount
$cpuHist = [Collections.Generic.List[double]]::new()
$ramHist = [Collections.Generic.List[double]]::new()
$rxHist  = [Collections.Generic.List[double]]::new()
$txHist  = [Collections.Generic.List[double]]::new()
$prevNet = @{}; $prevProc = @{}
$clock = [Diagnostics.Stopwatch]::StartNew()
$prevTime = 0.0
$sortBy = "Cpu"; $paused = $false; $quit = $false
$lastSize = ""

$oldEncoding = [Console]::OutputEncoding
[Console]::OutputEncoding = [Text.Encoding]::UTF8
[Console]::Write("$esc[?1049h$esc[?25l")
try {
    while (-not $quit) {
        $now = $clock.Elapsed.TotalSeconds
        $dt = [Math]::Max(0.1, $now - $prevTime); $prevTime = $now

        # CIM class names work on any Windows display language
        $cpuAll = Get-CimInstance Win32_PerfFormattedData_PerfOS_Processor
        $cpu = [double]($cpuAll | Where-Object Name -eq '_Total').PercentProcessorTime
        $perCore = $cpuAll | Where-Object Name -ne '_Total' | Sort-Object { [int]$_.Name }

        $os = Get-CimInstance Win32_OperatingSystem
        $ramTot = $os.TotalVisibleMemorySize / 1MB
        $ramUsed = $ramTot - $os.FreePhysicalMemory / 1MB
        $ram = $ramUsed / $ramTot * 100

        # Per adapter, so one connecting or dropping causes no fake spike
        $rx = 0.0; $tx = 0.0; $curNet = @{}
        foreach ($ni in [Net.NetworkInformation.NetworkInterface]::GetAllNetworkInterfaces()) {
            if ($ni.OperationalStatus -ne 'Up' -or $ni.NetworkInterfaceType -in 'Loopback','Tunnel') { continue }
            try { $s = $ni.GetIPStatistics() } catch { continue }
            $curNet[$ni.Id] = @($s.BytesReceived, $s.BytesSent)
            if ($prevNet.ContainsKey($ni.Id)) {
                $rx += [Math]::Max(0, $s.BytesReceived - $prevNet[$ni.Id][0]) / $dt
                $tx += [Math]::Max(0, $s.BytesSent - $prevNet[$ni.Id][1]) / $dt
            }
        }
        $prevNet = $curNet

        $curProc = @{}
        $procs = foreach ($p in Get-Process) {
            if ($p.Id -eq 0) { continue }
            $secs = [double]$p.CPU
            $curProc[$p.Id] = $secs
            $use = 0.0
            if ($prevProc.ContainsKey($p.Id)) { $use = [Math]::Max(0.0, $secs - $prevProc[$p.Id]) / $dt / $cores * 100 }
            [pscustomobject]@{ Name = $p.ProcessName; Id = $p.Id; Cpu = $use; Mem = $p.WorkingSet64 }
        }
        $prevProc = $curProc

        Add-Sample $cpuHist $cpu; Add-Sample $ramHist $ram
        Add-Sample $rxHist $rx;   Add-Sample $txHist $tx
        $maxNet = [Math]::Max(10240.0, ($rxHist + $txHist | Measure-Object -Maximum).Maximum)

        # Draw, then wait; redraw at once on a key press or resize
        $next = $clock.Elapsed.TotalMilliseconds + $IntervalMs
        do {
            $w = [Math]::Max(40, $Host.UI.RawUI.WindowSize.Width)
            $h = [Math]::Max(14, $Host.UI.RawUI.WindowSize.Height)
            if ("$w x $h" -ne $lastSize) { [Console]::Write("$esc[2J"); $lastSize = "$w x $h" }
            $inner = $w - 3
            $meter = [Math]::Max(10, [int]($inner * 0.3))
            $spark = [Math]::Max(0, $inner - $meter - 33)
            $hr = $dim + ([string][char]0x2500 * $inner)
            $up = (Get-Date) - $boot
            $state = if ($paused) { "$peach PAUSED" } else { "" }

            $lines = @(
                "$mauve SYSMON $dim| $text$env:COMPUTERNAME $dim| ${sub}Up $($up.Days)d $($up.Hours)h $($up.Minutes)m $dim| $sub$(Get-Date -Format HH:mm:ss)$state",
                "$dim $cpuName",
                $hr,
                ("$blue CPU  $text{0,5:N1}%  " -f $cpu) + (Get-Meter $cpu $meter) + "  $blue" + (Get-Spark $cpuHist 100 $spark),
                ("$teal RAM  $text{0,5:N1}%  " -f $ram) + (Get-Meter $ram $meter) + "  $teal" + (Get-Spark $ramHist 100 $spark) + (" $sub{0:N1}/{1:N1} GB" -f $ramUsed, $ramTot)
            )
            $coreLine = "$sub CORES "
            foreach ($core in $perCore) {
                $v = [double]$core.PercentProcessorTime
                $coreLine += (Get-Level $v) + $sparks[[Math]::Max(1, [int][Math]::Round($v / 100 * 8))]
            }
            $lines += $coreLine, $hr
            foreach ($d in [IO.DriveInfo]::GetDrives()) {
                if ($d.DriveType -ne 'Fixed' -or -not $d.IsReady -or $d.TotalSize -le 0) { continue }
                $used = $d.TotalSize - $d.TotalFreeSpace
                $pct = $used / $d.TotalSize * 100
                $lines += ("$peach DISK $text{0,5:N1}%  " -f $pct) + (Get-Meter $pct $meter) + ("  $sub{0:N0}/{1:N0} GB ({2})" -f ($used / 1GB), ($d.TotalSize / 1GB), $d.Name.TrimEnd('\'))
            }
            $netW = [Math]::Max(6, $inner - 24)
            $lines += $hr
            $lines += "$green DOWN $text$(Format-Rate $rx)  $green$(Get-Spark $rxHist $maxNet $netW)"
            $lines += "$mauve UP   $text$(Format-Rate $tx)  $mauve$(Get-Spark $txHist $maxNet $netW)"
            $lines += $hr

            $rows = $h - $lines.Count - 2
            if ($rows -gt 0) {
                $lines += "$sub    PID   CPU%     MEM MB  PROCESS (by $sortBy)"
                $procs | Sort-Object $sortBy -Descending | Select-Object -First $rows | ForEach-Object {
                    $lines += ("$text{0,7}  {1,5:N1}  {2,9:N0}  " -f $_.Id, $_.Cpu, ($_.Mem / 1MB)) + $_.Name
                }
            }
            $footer = "$dim ${IntervalMs}ms | [Up/Down] Faster/Slower [C] CPU sort [M] Memory sort [Space] Pause [Q] Quit"

            $sb = New-Object Text.StringBuilder
            for ($i = 0; $i -lt $h - 1; $i++) {
                $line = if ($i -lt $lines.Count) { Limit-Line $lines[$i] ($w - 2) } else { "" }
                [void]$sb.Append("$esc[$($i + 1);1H$reset$esc[2K $line")
            }
            [void]$sb.Append("$esc[$h;1H$reset$esc[2K $(Limit-Line $footer ($w - 2))$reset")
            [Console]::Write($sb.ToString())

            $redraw = $false
            while (-not $redraw -and ($paused -or $clock.Elapsed.TotalMilliseconds -lt $next)) {
                while ([Console]::KeyAvailable) {
                    $redraw = $true
                    switch ([Console]::ReadKey($true).Key) {
                        { $_ -in 'Q','Escape' } { $quit = $true }
                        'C'         { $sortBy = "Cpu" }
                        'M'         { $sortBy = "Mem" }
                        'Spacebar'  { $paused = -not $paused }
                        'UpArrow'   { $IntervalMs = [Math]::Max(250, $IntervalMs - 250) }
                        'DownArrow' { $IntervalMs = [Math]::Min(5000, $IntervalMs + 250) }
                    }
                }
                if ("$($Host.UI.RawUI.WindowSize.Width)" -ne "$w") { $redraw = $true }
                Start-Sleep -Milliseconds 40
            }
        } while (-not $quit -and ($paused -or $clock.Elapsed.TotalMilliseconds -lt $next))
    }
} finally {
    [Console]::Write("$reset$esc[?25h$esc[?1049l")
    [Console]::OutputEncoding = $oldEncoding
}
