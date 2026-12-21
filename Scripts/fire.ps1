<#
  fire.ps1 - truecolor terminal fire
  Keys: C palette | A auto show | Up/Down flame height | Left/Right wind | 0 calm
        B burst | Space pause | H toggle help | Q/Esc quit
#>
param(
    [ValidateSet("fire", "ice", "plasma", "toxic", "royal")]
    [string]$Palette = "fire",
    [ValidateRange(10, 120)]
    [int]$Speed = 30          # target milliseconds per frame
)

# The per-pixel work is compiled C#, which is far faster than a PowerShell loop
if (-not ('GoatFireV2' -as [type])) {
Add-Type -TypeDefinition @'
using System;
using System.Text;

public class GoatFireV2 {
    Random rng = new Random();
    float[] heat; int w, h;
    float[] sx = new float[160], sy = new float[160], life = new float[160];
    int[][] lut = new int[256][];

    public void SetPalette(int[] stops) {   // flat list of r,g,b
        int n = stops.Length / 3;
        for (int i = 0; i < 256; i++) {
            float p = i / 255f * (n - 1);
            int a = Math.Min((int)p, n - 2);
            float t = p - a;
            lut[i] = new int[3];
            for (int c = 0; c < 3; c++)
                lut[i][c] = (int)(stops[a*3+c] + (stops[a*3+3+c] - stops[a*3+c]) * t);
        }
    }

    public void Resize(int width, int rows) {
        w = width; h = rows * 2;            // two pixels per character cell
        heat = new float[w * (h + 1)];
        Array.Clear(life, 0, life.Length);
    }

    public void Step(double height, int wind, bool burst) {
        int b = h * w;
        for (int x = 0; x < w; x++)
            heat[b+x] = (burst || rng.NextDouble() < 0.70) ? 1f : (float)rng.NextDouble() * 0.4f;

        float cool = (float)(1.0 / (h * height));
        for (int y = 0; y < h; y++)
            for (int x = 0; x < w; x++) {
                int src = x + rng.Next(-1, 2) - (rng.Next(4) < Math.Abs(wind) ? Math.Sign(wind) : 0);
                src = ((src % w) + w) % w;
                float v = heat[(y+1)*w + src] - (float)rng.NextDouble() * 2f * cool;
                heat[y*w + x] = v > 0 ? v : 0;
            }

        // Rising embers
        for (int i = 0; i < life.Length; i++) {
            if (life[i] <= 0) {
                if (rng.NextDouble() < (burst ? 0.6 : 0.01)) {
                    sx[i] = rng.Next(w); sy[i] = h - 2; life[i] = 0.6f + (float)rng.NextDouble() * 0.4f;
                }
                continue;
            }
            sy[i] -= 0.6f + (float)rng.NextDouble();
            sx[i] += (float)(rng.NextDouble() - 0.5) * 2f + wind * 0.3f;
            life[i] -= 0.025f;
            int px = (int)sx[i], py = (int)sy[i];
            if (px < 0 || px >= w || py < 0) { life[i] = 0; continue; }
            heat[py*w + px] = Math.Max(heat[py*w + px], life[i]);
        }
    }

    string Rgb(int i) { return lut[i][0] + ";" + lut[i][1] + ";" + lut[i][2]; }

    public string Render(int skip) {
        StringBuilder sb = new StringBuilder(w * h * 12);
        for (int row = skip; row < h / 2; row++) {
            sb.Append("\x1b[").Append(row + 1).Append(";1H\x1b[0m");
            int fg = -1, bg = -1;           // -1 = terminal default
            int cols = (row == h / 2 - 1) ? w - 1 : w;   // last cell can scroll the screen
            for (int x = 0; x < cols; x++) {
                int t = (int)(Math.Min(1f, heat[row*2*w + x]) * 255);
                int u = (int)(Math.Min(1f, heat[(row*2+1)*w + x]) * 255);
                bool top = t > 12, bot = u > 12;
                int nf = fg, nb = -1; char ch = ' ';
                if (top) { ch = '\u2580'; nf = t; if (bot) nb = u; }
                else if (bot) { ch = '\u2584'; nf = u; }
                if (nb != bg) {
                    if (nb < 0) sb.Append("\x1b[49m");
                    else sb.Append("\x1b[48;2;").Append(Rgb(nb)).Append('m');
                    bg = nb;
                }
                if (nf != fg) { sb.Append("\x1b[38;2;").Append(Rgb(nf)).Append('m'); fg = nf; }
                sb.Append(ch);
            }
        }
        sb.Append("\x1b[0m");
        return sb.ToString();
    }
}
'@
}

$esc = [char]27
$names = @("fire", "ice", "plasma", "toxic", "royal")
$stops = @{
    fire   = [int[]](20,0,0,  120,10,0,  220,50,0,  255,130,0,  255,210,50,  255,255,220)
    ice    = [int[]](0,5,25,  0,30,110,  0,90,200,  40,170,240,  150,230,255,  245,255,255)
    plasma = [int[]](15,0,30,  70,0,120,  160,20,170,  240,60,150,  255,150,200,  255,235,255)
    toxic  = [int[]](0,15,0,  0,60,10,  20,130,20,  80,210,20,  190,255,60,  245,255,210)
    royal  = [int[]](10,5,30,  35,20,100,  90,40,160,  190,90,120,  250,190,60,  255,250,220)
}

$fire = New-Object GoatFireV2
$idx = [Array]::IndexOf($names, $Palette.ToLower())
$fire.SetPalette($stops[$names[$idx]])
$height = 0.75; $wind = 0; $burst = 0; $paused = $false; $help = $true
$lastW = 0; $lastH = 0
$auto = $false; $tick = 0; $gust = 0; $fps = 0
$clock = [Diagnostics.Stopwatch]::StartNew()
$oldEncoding = [Console]::OutputEncoding

try {
    [Console]::OutputEncoding = [Text.Encoding]::UTF8
    [Console]::Write("$esc[?1049h$esc[?25l$esc[2J")   # alternate screen keeps your scrollback
    while ($true) {
        $clock.Restart()
        $quit = $false
        while ([Console]::KeyAvailable) {
            switch ([Console]::ReadKey($true).Key.ToString()) {
                'Q'          { $quit = $true }
                'Escape'     { $quit = $true }
                'C'          { $idx = ($idx + 1) % $names.Count; $fire.SetPalette($stops[$names[$idx]]) }
                'UpArrow'    { $height = [Math]::Min(1.5, $height + 0.1) }
                'DownArrow'  { $height = [Math]::Max(0.2, $height - 0.1) }
                'LeftArrow'  { $wind = [Math]::Max(-3, $wind - 1) }
                'RightArrow' { $wind = [Math]::Min(3, $wind + 1) }
                'D0'         { $wind = 0 }
                'B'          { $burst = 12 }
                'Spacebar'   { $paused = -not $paused }
                'H'          { $help = -not $help }
                'A'          { $auto = -not $auto }
            }
        }
        if ($quit) { break }

        $w = [Math]::Max(10, [Console]::WindowWidth)
        $h = [Math]::Max(6, [Console]::WindowHeight)
        if ($w -ne $lastW -or $h -ne $lastH) {
            $lastW = $w; $lastH = $h
            $fire.Resize($w, $h)
            [Console]::Write("$esc[2J")
        }

        if (-not $paused) {
            if ($auto) {      # show mode: random gusts and bursts, rotating colors
                $tick++
                if ($tick % 45 -eq 0)  { $gust = Get-Random -Minimum -2 -Maximum 3 }
                if ($tick % 130 -eq 0) { $burst = 8 }
                if ($tick % 300 -eq 0) { $idx = ($idx + 1) % $names.Count; $fire.SetPalette($stops[$names[$idx]]) }
            }
            $fire.Step($height, $(if ($auto) { $gust } else { $wind }), ($burst -gt 0))
            if ($burst -gt 0) { $burst-- }
        }
        $frame = $fire.Render([int]$help)    # the status bar gets its own row
        if ($help) {
            $text = " $($names[$idx]) | $fps fps | C color | arrows height/wind | B burst | A auto$(if ($auto) { ' ON' }) | Space pause | H hide | Q quit"
            $text = $text.PadRight($w).Substring(0, $w)
            $frame = "$esc[1;1H$esc[0m$esc[7m$text$esc[0m" + $frame
        }
        $frame = "$esc[?2026h" + $frame + "$esc[?2026l"   # draw the frame all at once (no tearing)
        [Console]::Write($frame)
        Start-Sleep -Milliseconds ([int][Math]::Max(1, $Speed - $clock.ElapsedMilliseconds))
        $fps = [int](1000 / [Math]::Max(1, $clock.ElapsedMilliseconds))
    }
} finally {
    [Console]::Write("$esc[0m$esc[?25h$esc[?1049l")
    [Console]::OutputEncoding = $oldEncoding
}
