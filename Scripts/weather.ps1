param(
    [string]$City = "Algiers"
)

$esc = [char]27
$reset = "$esc[0m"
$yellow   = "$esc[38;2;249;226;175m"
$sapphire = "$esc[38;2;116;199;236m"
$teal     = "$esc[38;2;148;226;213m"
$mauve    = "$esc[38;2;203;166;247m"
$peach    = "$esc[38;2;250;179;135m"
$green    = "$esc[38;2;166;227;161m"
$red      = "$esc[38;2;243;139;168m"
$text     = "$esc[38;2;205;214;244m"
$subtext  = "$esc[38;2;166;173;200m"
$dim      = "$esc[38;2;88;91;112m"

function Get-WindCompass([double]$deg) {
    $dirs = @("N","NNE","NE","ENE","E","ESE","SE","SSE","S","SSW","SW","WSW","W","WNW","NW","NNW")
    [int]$idx = [int][Math]::Round((($deg % 360) / 22.5)) % 16
    return $dirs[$idx]
}

function Get-WeatherArt([int]$code, [int]$isDay = 1) {
    if ($code -eq 0) {
        if ($isDay -eq 0) {
            return @{
                Desc = "Clear Night"; Short = "Clear"; Color = $mauve
                Art = @(
                    "     _.._    ",
                    "   .' .-'`   ",
                    "  /  /       ",
                    "  |  |       ",
                    "   \ '.__    "
                )
            }
        }
        return @{
            Desc = "Clear Sky"; Short = "Clear"; Color = $yellow
            Art = @(
                "    \   /    ",
                "     .-.     ",
                "  - (   ) -  ",
                "     `-'     ",
                "    /   \    "
            )
        }
    } elseif ($code -in 1, 2) {
        return @{
            Desc = if ($code -eq 1) { "Mainly Clear" } else { "Partly Cloudy" }
            Short = "Pt.Cloudy"; Color = $yellow
            Art = @(
                "   \  /      ",
                " _ /`"`".-.    ",
                "   \_(   ).  ",
                "   /(___(__) ",
                "             "
            )
        }
    } elseif ($code -in 3, 45, 48) {
        return @{
            Desc = if ($code -eq 3) { "Overcast" } else { "Fog / Mist" }
            Short = if ($code -eq 3) { "Overcast" } else { "Foggy" }
            Color = $subtext
            Art = @(
                "             ",
                "     .--.    ",
                "  .-(    ).  ",
                " (___.__)__) ",
                "             "
            )
        }
    } elseif ($code -in 51, 53, 55, 56, 57) {
        return @{
            Desc = "Drizzle"; Short = "Drizzle"; Color = $teal
            Art = @(
                "     .--.    ",
                "  .-(    ).  ",
                " (___.__)__) ",
                "   '  '  '   ",
                "  '  '  '    "
            )
        }
    } elseif ($code -in 61, 63, 65, 66, 67, 80, 81, 82) {
        return @{
            Desc = if ($code -in 65, 82) { "Heavy Rain" } else { "Rain Showers" }
            Short = "Rain"; Color = $sapphire
            Art = @(
                "     .--.    ",
                "  .-(    ).  ",
                " (___.__)__) ",
                "  ' ' ' ' '  ",
                " ' ' ' ' '   "
            )
        }
    } elseif ($code -in 71, 73, 75, 77, 85, 86) {
        return @{
            Desc = "Snowfall"; Short = "Snow"; Color = $teal
            Art = @(
                "     .--.    ",
                "  .-(    ).  ",
                " (___.__)__) ",
                "  *  *  *  * ",
                " *  *  *  *  "
            )
        }
    } else {
        return @{
            Desc = "Thunderstorm"; Short = "Storm"; Color = $red
            Art = @(
                "     .--.    ",
                "  .-(    ).  ",
                " (___.__)__) ",
                "    /_ /_    ",
                "   /  /      "
            )
        }
    }
}

function Fetch-Weather([string]$queryCity) {
    $encCity = [uri]::EscapeDataString($queryCity)
    $geoUrl = "https://geocoding-api.open-meteo.com/v1/search?name=$encCity&count=1&language=en&format=json"
    $geo = Invoke-RestMethod -Uri $geoUrl -TimeoutSec 10
    if (-not $geo.results -or $geo.results.Count -eq 0) {
        throw "City '$queryCity' not found."
    }
    $loc = $geo.results[0]
    $lat = $loc.latitude
    $lon = $loc.longitude

    $curVars   = "temperature_2m,relative_humidity_2m,apparent_temperature,dew_point_2m,is_day,precipitation,weather_code,cloud_cover,surface_pressure,wind_speed_10m,wind_direction_10m,wind_gusts_10m"
    $hourVars  = "temperature_2m,precipitation_probability,weather_code"
    $dailyVars = "weather_code,temperature_2m_max,temperature_2m_min,sunrise,sunset,uv_index_max,precipitation_sum,precipitation_probability_max,wind_speed_10m_max"

    $wxUrl = "https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lon&current=$curVars&hourly=$hourVars&daily=$dailyVars&timezone=auto&forecast_days=6"
    $wx = Invoke-RestMethod -Uri $wxUrl -TimeoutSec 10
    return @{ Location = $loc; Data = $wx }
}

[Console]::Write("$esc[?25l$esc[2J")
try {
    while ($true) {
        [Console]::Write("$esc[2J$esc[2;3H$teal Fetching detailed forecast for $text$City$teal...$reset")
        try {
            $res = Fetch-Weather $City
            $loc = $res.Location
            $cur = $res.Data.current
            $hr  = $res.Data.hourly
            $day = $res.Data.daily
            $info = Get-WeatherArt ([int]$cur.weather_code) ([int]$cur.is_day)
            $windDir = Get-WindCompass ([double]$cur.wind_direction_10m)

            [Console]::Write("$esc[2J")
            $sb = New-Object System.Text.StringBuilder
            $region = if ($loc.admin1) { "$($loc.admin1), $($loc.country)" } else { "$($loc.country)" }
            $place = "$($loc.name), $region"
            $elevStr = if ($null -ne $loc.elevation) { " | Elev: $($loc.elevation)m" } else { "" }
            [void]$sb.Append("$esc[2;3H$mauve WEATHER $dim| $text$place $dim($($loc.latitude), $($loc.longitude)$elevStr)$reset")
            [void]$sb.Append("$esc[3;3H$dim" + ("-" * 74) + "$reset")

            # ASCII Art + Core Current Metrics
            for ($i = 0; $i -lt 5; $i++) {
                [int]$r = 5 + $i
                [void]$sb.Append("$esc[$r;3H$($info.Color)$($info.Art[$i])$reset")
            }

            $sunrise = ([datetime]::Parse($day.sunrise[0])).ToString("HH:mm")
            $sunset  = ([datetime]::Parse($day.sunset[0])).ToString("HH:mm")
            $uvNow   = $day.uv_index_max[0]
            $uvCol   = if ($uvNow -ge 8) { $red } elseif ($uvNow -ge 5) { $peach } else { $green }

            [void]$sb.Append("$esc[5;19H$peach$($cur.temperature_2m) C  $subtext(Feels like $text$($cur.apparent_temperature) C$subtext)   $($info.Color)$($info.Desc)$reset")
            [void]$sb.Append("$esc[6;19H$subtext Humidity: $text$($cur.relative_humidity_2m)%   $subtext Dew Point: $text$($cur.dew_point_2m) C   $subtext Clouds: $text$($cur.cloud_cover)%$reset")
            [void]$sb.Append("$esc[7;19H$subtext Wind: $text$($cur.wind_speed_10m) km/h $windDir $subtext(Gusts $text$($cur.wind_gusts_10m) km/h$subtext)   $subtext Pressure: $text$($cur.surface_pressure) hPa$reset")
            [void]$sb.Append("$esc[8;19H$subtext Sunrise: $yellow$sunrise   $subtext Sunset: $peach$sunset   $subtext Max UV: $uvCol$uvNow   $subtext Rain Today: $sapphire$($day.precipitation_sum[0]) mm$reset")
            [void]$sb.Append("$esc[9;19H$dim Local Time: $($cur.time.Replace('T',' ')) ($($res.Data.timezone_abbreviation))$reset")

            # Next Hours Strip (every 3 hours across next 18 hours)
            [void]$sb.Append("$esc[11;3H$teal UPCOMING HOURS$reset")
            [void]$sb.Append("$esc[12;3H$dim" + ("-" * 74) + "$reset")

            $curIsoPrefix = $cur.time.Substring(0, 13)
            [int]$startHrIdx = 0
            for ($hi = 0; $hi -lt $hr.time.Count; $hi++) {
                if ($hr.time[$hi].StartsWith($curIsoPrefix)) { $startHrIdx = $hi + 1; break }
            }

            $hrLineTime = "$esc[13;3H$subtext"
            $hrLineCond = "$esc[14;3H"
            $hrLineTemp = "$esc[15;3H$text"
            $hrLineRain = "$esc[16;3H$sapphire"

            for ($slot = 0; $slot -lt 6; $slot++) {
                [int]$idx = $startHrIdx + ($slot * 3)
                if ($idx -lt $hr.time.Count) {
                    $hTime = ([datetime]::Parse($hr.time[$idx])).ToString("HH:mm")
                    $hInfo = Get-WeatherArt ([int]$hr.weather_code[$idx]) 1
                    $hTemp = "{0,4:N1}C" -f $hr.temperature_2m[$idx]
                    $hRain = "Rain {0,2}%" -f $hr.precipitation_probability[$idx]

                    $hrLineTime += $hTime.PadRight(12)
                    $hrLineCond += "$($hInfo.Color)$($hInfo.Short.PadRight(12))"
                    $hrLineTemp += "$text$($hTemp.PadRight(12))"
                    $hrLineRain += "$sapphire$($hRain.PadRight(12))"
                }
            }
            [void]$sb.Append("$hrLineTime$reset")
            [void]$sb.Append("$hrLineCond$reset")
            [void]$sb.Append("$hrLineTemp$reset")
            [void]$sb.Append("$hrLineRain$reset")

            # 5-Day Forecast Table
            [void]$sb.Append("$esc[18;3H$teal 5-DAY OUTLOOK$reset")
            [void]$sb.Append("$esc[19;3H$dim" + ("-" * 74) + "$reset")

            for ($d = 1; $d -le 5; $d++) {
                [int]$row = 19 + $d
                $dtObj = [datetime]::Parse($day.time[$d])
                $dName = $dtObj.ToString("ddd, MMM dd")
                $dInfo = Get-WeatherArt ([int]$day.weather_code[$d]) 1
                $tMin  = "{0,4:N1}" -f $day.temperature_2m_min[$d]
                $tMax  = "{0,4:N1}" -f $day.temperature_2m_max[$d]
                $rainP = "{0,3}" -f $day.precipitation_probability_max[$d]
                $wMax  = "{0,4:N0}" -f $day.wind_speed_10m_max[$d]
                $dUv   = "{0,3:N1}" -f $day.uv_index_max[$d]
                [void]$sb.Append("$esc[$row;3H$text$dName  $($dInfo.Color)$($dInfo.Desc.PadRight(14)) $sapphire$tMin C $dim-> $peach$tMax C  $subtext Rain:$sapphire$rainP%  $subtext Wind:$text$wMax km/h  $subtext UV:$yellow$dUv$reset")
            }

            [void]$sb.Append("$esc[26;3H$dim [R] Refresh   [C] Change City   [Q] Quit$reset")
            [Console]::Write($sb.ToString())
        } catch {
            [Console]::Write("$esc[2J$esc[2;3H$peach Error: $($_.Exception.Message)$esc[4;3H$subtext Press [C] to enter another city, [R] to retry, or [Q] to quit.$reset")
        }

        while ($true) {
            $k = [Console]::ReadKey($true)
            if ($k.Key -eq 'Q' -or $k.Key -eq 'Escape') { return }
            if ($k.Key -eq 'R') { break }
            if ($k.Key -eq 'C') {
                [Console]::Write("$esc[27;3H$esc[2K$esc[?25h$teal Enter city name: $text")
                $newCity = [Console]::ReadLine()
                [Console]::Write("$esc[?25l")
                if (-not [string]::IsNullOrWhiteSpace($newCity)) {
                    $City = $newCity.Trim()
                }
                break
            }
        }
    }
} finally {
    [Console]::Write("$esc[2J$esc[H$esc[?25h")
}
