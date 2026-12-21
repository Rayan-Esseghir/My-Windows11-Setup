param(
    [string]$City = "Algiers",
    [switch]$Fahrenheit
)

[Console]::OutputEncoding = [Text.Encoding]::UTF8
$esc = [char]27
$reset = "$esc[0m"
function RGB($r, $g, $b) { "$esc[38;2;$r;$g;${b}m" }
$yellow = RGB 249 226 175; $sapphire = RGB 116 199 236; $teal = RGB 148 226 213
$mauve  = RGB 203 166 247; $peach    = RGB 250 179 135; $green = RGB 166 227 161
$red    = RGB 243 139 168; $text     = RGB 205 214 244; $subtext = RGB 166 173 200
$dim    = RGB 88 91 112;   $blue     = RGB 137 180 250
$useF = [bool]$Fahrenheit
$refreshMinutes = 10

function Get-WindCompass([double]$deg) {
    $dirs = "N","NNE","NE","ENE","E","ESE","SE","SSE","S","SSW","SW","WSW","W","WNW","NW","NNW"
    $dirs[[int][Math]::Round(($deg % 360) / 22.5) % 16]
}

# Colour follows how warm it actually feels
function Get-TempColor([double]$t) {
    if ($useF) { $t = ($t - 32) / 1.8 }
    if ($t -lt 5) { $blue } elseif ($t -lt 14) { $sapphire } elseif ($t -lt 20) { $teal }
    elseif ($t -lt 26) { $green } elseif ($t -lt 31) { $yellow } elseif ($t -lt 36) { $peach } else { $red }
}

function Get-Sky([int]$code, [int]$isDay = 1) {
    if     ($code -eq 0)  { if ($isDay) { $k="sun";  $d="Clear Sky";    $col=$yellow } else { $k="moon"; $d="Clear Night"; $col=$mauve } }
    elseif ($code -le 2)  { $k="partly"; $d=@("Mainly Clear","Partly Cloudy")[$code-1]; $col=$yellow; if (-not $isDay) { $col=$mauve } }
    elseif ($code -eq 3)  { $k="cloud";  $d="Overcast";       $col=$subtext }
    elseif ($code -le 48) { $k="fog";    $d="Fog";            $col=$subtext }
    elseif ($code -le 57) { $k="drizzle";$d="Drizzle";        $col=$teal }
    elseif ($code -in 66,67) { $k="rain";$d="Freezing Rain";  $col=$blue }
    elseif ($code -in 65,82) { $k="rain";$d="Heavy Rain";     $col=$blue }
    elseif ($code -le 67) { $k="rain";   $d="Rain";           $col=$sapphire }
    elseif ($code -le 77) { $k="snow";   $d="Snowfall";       $col=$text }
    elseif ($code -le 82) { $k="rain";   $d="Rain Showers";   $col=$sapphire }
    elseif ($code -le 86) { $k="snow";   $d="Snow Showers";   $col=$text }
    else                  { $k="storm";  $d="Thunderstorm";   $col=$red }
    @{ Kind=$k; Desc=$d; Color=$col }
}

# Five rows, 13 columns, animated by frame number
function Get-Art([string]$kind, [int]$f) {
    $cloud = "     .--.    ", "  .-(    ).  ", " (___.__)__) "
    $p = $f % 2
    switch ($kind) {
        "sun"     { if ($p) { "    \   /    ","     .-.     ","  - (   ) -  ","     ``-'     ","    /   \    " }
                    else    { "      |      ","   `` .-. '   ","  - (   ) -  ","   . ``-' .   ","      |      " } }
        "moon"    { $s = @("*","+",".")[$f % 3]
                    "     _.._  $s ","   .' .-'``   ","  /  /    $s  ","  |  |       ","   \ '.__    " }
        "partly"  { "   \  /      ",' _ /"".-.    ',"   \_(   ).  ","   /(___(__) ","             " }
        "cloud"   { $pad = " " * $p; "             ", "$pad    .--.    ", "$pad .-(    ).  ", "$pad(___.__)__) ", "             " }
        "fog"     { if ($p) { "             "," _ - _ - _ - ","  _ - _ - _  "," _ - _ - _ - ","             " }
                    else    { "             ","  _ - _ - _  "," _ - _ - _ - ","  _ - _ - _  ","             " } }
        "drizzle" { $cloud; @("   '  '  '   ","  '  '  '    ")[$p]; @("  '  '  '    ","   '  '  '   ")[$p] }
        "rain"    { $cloud; @("  / / / / /  "," / / / / /   ")[$p]; @(" / / / / /   ","  / / / / /  ")[$p] }
        "snow"    { $cloud; @("  *  .  *  . "," .  *  .  *  ")[$p]; @(" .  *  .  *  ","  *  .  *  . ")[$p] }
        "storm"   { $cloud; if ($f % 4 -eq 0) { "    /_ /_    ","   /  /      " } else { "  ' ' ' ' '  "," ' ' ' ' '   " } }
    }
}

function Get-Spark($values, [double]$min, [double]$max) {
    $blocks = [char[]](0x2581..0x2588)
    $span = [Math]::Max($max - $min, 0.001)
    foreach ($v in $values) {
        $i = [int][Math]::Floor((([double]$v - $min) / $span) * 7.999)
        [string]$blocks[[Math]::Max(0, [Math]::Min(7, $i))] * 2
    }
}

function Get-Forecast([string]$query) {
    $enc = [uri]::EscapeDataString($query)
    $geo = Invoke-RestMethod "https://geocoding-api.open-meteo.com/v1/search?name=$enc&count=1&language=en&format=json" -TimeoutSec 10
    if (-not $geo.results) { throw "City '$query' not found." }
    $loc = $geo.results[0]
    $pos = "latitude=$($loc.latitude)&longitude=$($loc.longitude)&timezone=auto"
    $units = ""; if ($useF) { $units = "&temperature_unit=fahrenheit&wind_speed_unit=mph" }
    $cur = "temperature_2m,relative_humidity_2m,apparent_temperature,dew_point_2m,is_day,weather_code,cloud_cover,surface_pressure,wind_speed_10m,wind_direction_10m,wind_gusts_10m"
    $hourly = "temperature_2m,precipitation_probability,weather_code,is_day"
    $daily = "weather_code,temperature_2m_max,temperature_2m_min,sunrise,sunset,uv_index_max,precipitation_sum,precipitation_probability_max,wind_speed_10m_max"
    $wx = Invoke-RestMethod "https://api.open-meteo.com/v1/forecast?$pos&current=$cur&hourly=$hourly&daily=$daily&forecast_days=6$units" -TimeoutSec 10
    $air = $null
    try { $air = (Invoke-RestMethod "https://air-quality-api.open-meteo.com/v1/air-quality?$pos&current=european_aqi,pm2_5,pm10,dust" -TimeoutSec 8).current } catch { }
    @{ Loc = $loc; Wx = $wx; Air = $air; At = Get-Date }
}

function Show-Dashboard($res, [string]$status) {
    $loc = $res.Loc; $cur = $res.Wx.current; $hr = $res.Wx.hourly; $day = $res.Wx.daily; $air = $res.Air
    $u = "$([char]0x00B0)C"; $spd = "km/h"
    if ($useF) { $u = "$([char]0x00B0)F"; $spd = "mph" }
    $rule = $dim + ([string][char]0x2500 * 74)
    $sky = Get-Sky $cur.weather_code $cur.is_day
    $place = (@($loc.name, $loc.admin1, $loc.country) | Where-Object { $_ } | Select-Object -Unique) -join ", "

    $uv = [double]$day.uv_index_max[0]
    $uvCol = if ($uv -ge 8) { $red } elseif ($uv -ge 5) { $peach } else { $green }
    $airLine = "${subtext}Air quality: unavailable"
    if ($air -and $null -ne $air.european_aqi) {
        $a = $air.european_aqi
        if     ($a -le 20) { $an="Good";      $ac=$green }  elseif ($a -le 40)  { $an="Fair";      $ac=$teal }
        elseif ($a -le 60) { $an="Moderate";  $ac=$yellow } elseif ($a -le 80)  { $an="Poor";      $ac=$peach }
        elseif ($a -le 100){ $an="Very Poor"; $ac=$red }    else                { $an="Extreme";   $ac=$mauve }
        $airLine = "${subtext}Air: $ac$an ($a)  ${subtext}PM2.5: $text$($air.pm2_5)  ${subtext}PM10: $text$($air.pm10)  ${subtext}Dust: $text$($air.dust)"
    }

    # One practical tip, most urgent first
    $rainToday = $day.precipitation_probability_max[0]
    $tip = if     ($sky.Kind -eq "storm") { "Storm around: stay indoors if you can." }
           elseif ($rainToday -ge 60)     { "Take an umbrella today." }
           elseif ($air -and $air.european_aqi -gt 80) { "Air is bad: go easy outdoors." }
           elseif ($uv -ge 6 -and $cur.is_day) { "Strong sun: wear sunscreen." }
           else { "Nothing to worry about. Enjoy your day." }

    $info = @(
        "$(Get-TempColor $cur.temperature_2m)$($cur.temperature_2m)$u  ${subtext}feels $(Get-TempColor $cur.apparent_temperature)$($cur.apparent_temperature)$u   $($sky.Color)$($sky.Desc)",
        "${subtext}Humidity: $text$($cur.relative_humidity_2m)%  ${subtext}Dew: $text$($cur.dew_point_2m)$u  ${subtext}Clouds: $text$($cur.cloud_cover)%",
        "${subtext}Wind: $text$($cur.wind_speed_10m) $spd $(Get-WindCompass $cur.wind_direction_10m) ${subtext}(gusts $($cur.wind_gusts_10m))  $text$($cur.surface_pressure) hPa",
        "${subtext}Sun: $yellow$(([datetime]$day.sunrise[0]).ToString('HH:mm')) $dim-> $peach$(([datetime]$day.sunset[0]).ToString('HH:mm'))  ${subtext}UV: $uvCol$uv  ${subtext}Rain: $sapphire$($day.precipitation_sum[0]) mm",
        $airLine
    )
    $now = [datetime]$cur.time
    $start = 0
    while ($start -lt $hr.time.Count - 25 -and [datetime]$hr.time[$start] -le $now) { $start++ }
    $temps = $hr.temperature_2m[$start..($start+23)]
    $rains = $hr.precipitation_probability[$start..($start+23)]
    $m = $temps | Measure-Object -Minimum -Maximum
    $tempBar = ""; $i = 0
    foreach ($b in (Get-Spark $temps $m.Minimum $m.Maximum)) { $tempBar += (Get-TempColor $temps[$i]) + $b; $i++ }
    $rainBar = $sapphire + ((Get-Spark $rains 0 100) -join "")
    $hours = ""
    for ($i = 0; $i -lt 24; $i += 4) { $hours += ([datetime]$hr.time[$start+$i]).ToString("HH:mm").PadRight(8) }

    $lines = @(
        "",
        "${mauve}WEATHER $dim| $text$place  $dim$($now.ToString('ddd HH:mm')) $($res.Wx.timezone_abbreviation)",
        $rule, ""
    )
    $lines += $info | ForEach-Object { (" " * 16) + $_ }
    $lines += "", "$green> $text$tip", "", "${teal}NEXT 24 HOURS", $rule,
        "${subtext}Temp  $tempBar  $(Get-TempColor $m.Maximum)$([Math]::Round($m.Maximum,1))$u high",
        "${subtext}Rain  $rainBar  $sapphire$(($rains | Measure-Object -Maximum).Maximum)% peak",
        "$dim      $hours", "", "${teal}5-DAY OUTLOOK", $rule

    $lo = ($day.temperature_2m_min[1..5] | Measure-Object -Minimum).Minimum
    $hi = ($day.temperature_2m_max[1..5] | Measure-Object -Maximum).Maximum
    $scale = 18 / [Math]::Max($hi - $lo, 1)
    for ($d = 1; $d -le 5; $d++) {
        $s = Get-Sky $day.weather_code[$d]
        $min = $day.temperature_2m_min[$d]; $max = $day.temperature_2m_max[$d]
        $left = [int](($min - $lo) * $scale); $len = [Math]::Max(1, [int](($max - $min) * $scale))
        $bar = (" " * $left) + (Get-TempColor $max) + ([string][char]0x2501 * $len) + (" " * [Math]::Max(0, 19 - $left - $len))
        $lines += "$text{0,-11}{1}{2,-14}{3}{4,5:N1} {5} {6}{7,5:N1}  {8}{9,3}% rain" -f `
            ([datetime]$day.time[$d]).ToString("ddd dd"), $s.Color, $s.Desc, (Get-TempColor $min), $min, $bar,
            (Get-TempColor $max), $max, $sapphire, $day.precipitation_probability_max[$d]
    }
    $lines += "", "$dim[R] Refresh  [C] City  [U] $([char]0x00B0)C/$([char]0x00B0)F  [Q] Quit", "$dim$status"

    $out = "$esc[H"
    foreach ($l in $lines) { $out += "  $l$reset$esc[K`n" }
    [Console]::Write("$out$esc[J")
}

function Show-Art($res, [int]$frame) {
    $sky = Get-Sky $res.Wx.current.weather_code $res.Wx.current.is_day
    $art = @(Get-Art $sky.Kind $frame)
    $out = ""
    for ($i = 0; $i -lt 5; $i++) { $out += "$esc[$(5+$i);3H$($sky.Color)$($art[$i])$reset" }
    [Console]::Write($out)
}

$res = $null
$reload = $true
$frame = 0
$status = ""
$nextFetch = Get-Date
[Console]::Write("$esc[?1049h$esc[?25l$esc[2J")
try {
    while ($true) {
        if ($reload -or (Get-Date) -ge $nextFetch) {
            [Console]::Write("$esc[H$esc[K  ${teal}Fetching $text$City$teal...$reset")
            try {
                $res = Get-Forecast $City
                $status = "Updated $($res.At.ToString('HH:mm')), auto-refresh every $refreshMinutes min"
                $nextFetch = (Get-Date).AddMinutes($refreshMinutes)
                [Console]::Write("$esc[2J")
                Show-Dashboard $res $status
            } catch {
                $nextFetch = (Get-Date).AddMinutes(1)
                $msg = $_.Exception.Message
                [Console]::Write("$esc[2J")
                if ($res) {
                    # keep the last good forecast on screen
                    $City = $res.Loc.name
                    Show-Dashboard $res "${peach}Error: $msg (showing $($res.At.ToString('HH:mm')) data)"
                } else {
                    [Console]::Write("$esc[2;3H${peach}Error: $msg$esc[4;3H${subtext}[C] another city  [R] retry  [Q] quit$reset")
                }
            }
            $reload = $false
        }

        if ($res) { Show-Art $res $frame; $frame = ($frame + 1) % 12 }
        Start-Sleep -Milliseconds 350

        if ([Console]::KeyAvailable) {
            switch ([Console]::ReadKey($true).Key) {
                { $_ -in 'Q','Escape' } { return }
                'R' { $reload = $true }
                'U' { $useF = -not $useF; $res = $null; $reload = $true }
                'C' {
                    [Console]::Write("$esc[2J$esc[2;3H$esc[?25h${teal}Enter city name: $text")
                    $new = [Console]::ReadLine()
                    [Console]::Write("$esc[?25l")
                    if (-not [string]::IsNullOrWhiteSpace($new)) { $City = $new.Trim() }
                    $reload = $true
                }
            }
        }
    }
} finally {
    [Console]::Write("$reset$esc[?25h$esc[?1049l")
}
