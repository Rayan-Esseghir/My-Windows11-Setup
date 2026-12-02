param(
    [ValidateSet("rainbow", "lavender", "teal", "sapphire", "mauve", "rosewater", "green", "peach")]
    [string]$Color = "rainbow",
    [ValidateRange(1, 8)]
    [int]$Pipes = 3,
    [ValidateRange(10, 150)]
    [int]$Speed = 35,
    [ValidateRange(200, 5000)]
    [int]$ResetAfter = 1400
)

$esc   = [char]27
$reset = "$esc[0m"

$colorModes = @("rainbow", "lavender", "teal", "sapphire", "mauve", "rosewater", "green", "peach")
$palette = @{
    "lavender"  = "$esc[38;2;180;190;254m"
    "teal"      = "$esc[38;2;148;226;213m"
    "sapphire"  = "$esc[38;2;116;199;236m"
    "mauve"     = "$esc[38;2;203;166;247m"
    "rosewater" = "$esc[38;2;245;224;220m"
    "green"     = "$esc[38;2;166;227;161m"
    "peach"     = "$esc[38;2;250;179;135m"
}
$rainbowKeys = @("lavender", "teal", "sapphire", "mauve", "rosewater", "green", "peach")

# Pipe styles: 0=Rounded, 1=Heavy, 2=Double
# Order: V, H, TL(down-right), TR(down-left), BL(up-right), BR(up-left)
$styles = @(
    @([char]0x2502, [char]0x2500, [char]0x256D, [char]0x256E, [char]0x2570, [char]0x256F),
    @([char]0x2503, [char]0x2501, [char]0x250F, [char]0x2513, [char]0x2517, [char]0x251B),
    @([char]0x2551, [char]0x2550, [char]0x2554, [char]0x2557, [char]0x255A, [char]0x255D)
)

# Direction: 0=Up, 1=Right, 2=Down, 3=Left
$dx = @(0, 1, 0, -1)
$dy = @(-1, 0, 1, 0)

function Get-PipeChar([int]$oldDir, [int]$newDir, [char[]]$st) {
    if ($oldDir -eq $newDir) {
        if ($oldDir -eq 0 -or $oldDir -eq 2) { return $st[0] } else { return $st[1] }
    }
    if (($oldDir -eq 0 -and $newDir -eq 1) -or ($oldDir -eq 3 -and $newDir -eq 2)) { return $st[2] } # ╭
    if (($oldDir -eq 0 -and $newDir -eq 3) -or ($oldDir -eq 1 -and $newDir -eq 2)) { return $st[3] } # ╮
    if (($oldDir -eq 2 -and $newDir -eq 1) -or ($oldDir -eq 3 -and $newDir -eq 0)) { return $st[4] } # ╰
    return $st[5] # ╯
}

$rng      = New-Object System.Random
$modeIdx  = [Array]::IndexOf($colorModes, $Color)
$styleIdx = 0
$steps    = 0
$lastW    = -1
$lastH    = -1
$heads    = @()

function Reset-Pipes([int]$w, [int]$h) {
    $list = @()
    for ($i = 0; $i -lt $Pipes; $i++) {
        $cKey = $rainbowKeys[$rng.Next(0, $rainbowKeys.Count)]
        $list += [PSCustomObject]@{
            X     = $rng.Next(0, $w)
            Y     = $rng.Next(0, $h)
            Dir   = $rng.Next(0, 4)
            Color = $cKey
        }
    }
    return $list
}

[Console]::Write("$esc[?25l$esc[2J")
try {
    while ($true) {
        if ([Console]::KeyAvailable) {
            $k = [Console]::ReadKey($true)
            if ($k.Key -eq 'Q' -or $k.Key -eq 'Escape') { break }
            if ($k.Key -eq 'C') { $modeIdx = ($modeIdx + 1) % $colorModes.Count }
            if ($k.Key -eq 'S') { $styleIdx = ($styleIdx + 1) % $styles.Count }
            if ($k.Key -eq 'R') { [Console]::Write("$esc[2J"); $steps = 0 }
            if ($k.Key -eq 'UpArrow' -or $k.KeyChar -eq '+') { $Speed = [Math]::Max(10, $Speed - 5) }
            if ($k.Key -eq 'DownArrow' -or $k.KeyChar -eq '-') { $Speed = [Math]::Min(150, $Speed + 5) }
        }

        $w = [Math]::Max(10, $Host.UI.RawUI.WindowSize.Width)
        $h = [Math]::Max(5, $Host.UI.RawUI.WindowSize.Height)

        if ($w -ne $lastW -or $h -ne $lastH) {
            $lastW = $w
            $lastH = $h
            [Console]::Write("$esc[2J")
            $heads = Reset-Pipes $w $h
            $steps = 0
        }

        if ($steps -ge $ResetAfter) {
            [Console]::Write("$esc[2J")
            $steps = 0
        }

        $activeMode = $colorModes[$modeIdx]
        $curStyle   = $styles[$styleIdx]
        $sb         = New-Object System.Text.StringBuilder

        foreach ($p in $heads) {
            $oldDir = $p.Dir
            $newDir = $oldDir

            # 18% chance to turn left or right
            if ($rng.NextDouble() -lt 0.18) {
                $turn = if ($rng.Next(0, 2) -eq 0) { 1 } else { 3 }
                $newDir = ($oldDir + $turn) % 4
            }

            $ch   = Get-PipeChar $oldDir $newDir $curStyle
            $tone = if ($activeMode -eq "rainbow") { $palette[$p.Color] } else { $palette[$activeMode] }

            [void]$sb.Append("$esc[$($p.Y + 1);$($p.X + 1)H$tone$ch")

            $p.Dir = $newDir
            $p.X  += $dx[$newDir]
            $p.Y  += $dy[$newDir]

            # Wrap around edges and pick a new color in rainbow mode
            if ($p.X -lt 0 -or $p.X -ge $w -or $p.Y -lt 0 -or $p.Y -ge $h) {
                $p.X = (($p.X % $w) + $w) % $w
                $p.Y = (($p.Y % $h) + $h) % $h
                $p.Color = $rainbowKeys[$rng.Next(0, $rainbowKeys.Count)]
            }
            $steps++
        }

        [void]$sb.Append($reset)
        [Console]::Write($sb.ToString())
        Start-Sleep -Milliseconds $Speed
    }
} finally {
    [Console]::Write("$esc[2J$esc[H$esc[?25h")
}