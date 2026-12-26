# start-wm.ps1 - start komorebi, whkd, masir and YASB as fast as possible.
# Safe to run more than once: anything already running is skipped.
# Log: %LOCALAPPDATA%\start-wm.log

$ErrorActionPreference = "SilentlyContinue"
$log = Join-Path $env:LOCALAPPDATA "start-wm.log"
$sw  = [Diagnostics.Stopwatch]::StartNew()
function Log($m) { "{0,5:N1}s  {1}" -f $sw.Elapsed.TotalSeconds, $m | Add-Content $log }
function Up($n)  { [bool](Get-Process $n -ErrorAction SilentlyContinue) }
function WaitUp($n, $sec) {
    $end = (Get-Date).AddSeconds($sec)
    while ((Get-Date) -lt $end) {
        if (Up $n) { return $true }
        Start-Sleep -Milliseconds 100
    }
    return (Up $n)
}
# Find yasbc for any YASB version or install method (MSI, Scoop, WinGet, Chocolatey)
function Find-Yasbc {
    $msi = Join-Path $env:ProgramFiles "YASB\yasbc.exe"
    if (Test-Path $msi) { return $msi }
    $cmd = Get-Command yasbc -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($cmd) { return $cmd.Source }
    $scoop = Join-Path $env:USERPROFILE "scoop\shims\yasbc.exe"
    if (Test-Path $scoop) { return $scoop }
    return $null
}
function Start-Yasb {
    if ($yasbc) { Start-Process $yasbc -ArgumentList "start" -WindowStyle Hidden }
}
Set-Content $log "start-wm begin"
$yasbc = Find-Yasbc
if ($yasbc) { Log "using $yasbc" } else { Log "FAILED: yasbc not found, is YASB installed?" }

# 0. Wait only for Explorer (no fixed delays)
$end = (Get-Date).AddSeconds(30)
while (-not (Up explorer) -and (Get-Date) -lt $end) { Start-Sleep -Milliseconds 100 }
Log "shell ready"

# 1. Launch everything at once, hidden, without waiting
if (-not (Up komorebi)) { Start-Process komorebi -WindowStyle Hidden }
if (-not (Up whkd))     { Start-Process whkd     -WindowStyle Hidden }
if (-not (Up masir))    { Start-Process masir    -WindowStyle Hidden }

# Fallback: if komorebi did not appear, use the official command
if (-not (WaitUp komorebi 5)) {
    Log "komorebi missing, using komorebic start"
    Start-Process komorebic -ArgumentList "start", "--whkd" -WindowStyle Hidden
}

# 2. Wait until komorebi answers, then start the bar
$end = (Get-Date).AddSeconds(15)
while ((Get-Date) -lt $end) {
    komorebic state *> $null
    if ($LASTEXITCODE -eq 0) { Log "komorebi answers"; break }
    Start-Sleep -Milliseconds 150
}
if (-not (Up yasb)) { Start-Yasb }

# 3. Check everything, retry YASB once
if ($yasbc -and -not (WaitUp yasb 10)) {
    Log "yasb missing, retrying"
    Start-Yasb
}
foreach ($n in "komorebi", "whkd", "masir", "yasb") {
    if (WaitUp $n 10) { Log "$n up" } else { Log "FAILED: $n" }
}
Log "done"
