param(
    [ValidateRange(2, 24)][int]$Blobs = 8,
    [ValidateRange(10, 60)][int]$Fps = 30
)

# The per-pixel math runs in compiled C#, which is far faster than a PowerShell loop.
if (-not ('LavaGoat' -as [type])) {
    Add-Type -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.Text;

public class LavaGoat {
    class Blob { public double X, Y, VX, VY, R, Heat, Phase; }
    readonly List<Blob> blobs = new List<Blob>();
    readonly Random rng = new Random();
    int w = 80, h = 48;
    double time;

    // background, edge, middle, core (RGB)
    static readonly int[][] Themes = {
        new[] { 24,12,28,  190,45,90,   250,120,80,  255,225,150 },
        new[] { 16,12,32,  110,60,190,  230,100,200, 255,215,245 },
        new[] { 4,16,30,   20,90,170,   30,190,200,  200,255,235 },
        new[] { 10,22,14,  40,110,60,   150,210,80,  250,245,170 },
        new[] { 18,4,2,    150,20,0,    255,110,0,   255,240,120 },
        new[] { 10,10,12,  70,70,80,    170,170,185, 255,255,255 },
        new[] { 12,12,18,  0,0,0,       0,0,0,       0,0,0 }
    };
    public static readonly string[] Names = { "Sunset", "Nebula", "Ocean", "Matcha", "Magma", "Mono", "Rainbow" };

    public int Count { get { return blobs.Count; } }

    double Next(double a, double b) { return a + rng.NextDouble() * (b - a); }

    public void Add() {
        if (blobs.Count >= 24) return;
        blobs.Add(new Blob { X = Next(0, w), Y = Next(0, h), R = Next(0.07, 0.13),
                             Heat = Next(0, 1), Phase = Next(0, 6.28) });
    }
    public void Remove() { if (blobs.Count > 2) blobs.RemoveAt(blobs.Count - 1); }

    public void Resize(int nw, int nh) {
        foreach (var b in blobs) { b.X *= (double)nw / w; b.Y *= (double)nh / h; }
        w = nw; h = nh;
    }

    // Hot wax rises, cools at the top, then sinks again.
    public void Step(double dt) {
        time += dt;
        foreach (var b in blobs) {
            double depth = b.Y / h;
            b.Heat = Math.Max(0, Math.Min(1, b.Heat + (depth - 0.5) * dt * 0.45));
            b.VY += (0.5 - b.Heat) * h * 0.12 * dt;
            b.VX += Math.Sin(time * 0.6 + b.Phase) * w * 0.02 * dt;
            double drag = Math.Exp(-0.8 * dt);
            b.VX *= drag; b.VY *= drag;
            b.X += b.VX * dt; b.Y += b.VY * dt;
            if (b.X < 2) { b.X = 2; b.VX = Math.Abs(b.VX); }
            if (b.X > w - 2) { b.X = w - 2; b.VX = -Math.Abs(b.VX); }
            if (b.Y < 1) { b.Y = 1; b.VY = Math.Abs(b.VY) * 0.3; }
            if (b.Y > h - 1) { b.Y = h - 1; b.VY = -Math.Abs(b.VY) * 0.3; }
        }
    }

    static int Mix(int a, int b, double t) { return (int)(a + (b - a) * t); }

    static int Hue(double deg, double v) {
        int c = 0;
        for (int i = 0; i < 3; i++) {
            double x = 0.55 + 0.45 * Math.Cos((deg - i * 120) * Math.PI / 180);
            c = (c << 8) | (int)Math.Min(255, 255 * x * v);
        }
        return c;
    }

    int Pixel(int x, int y, int theme) {
        double f = 0, size = Math.Min(w * 0.6, h);
        foreach (var b in blobs) {
            double r = Math.Max(2.0, b.R * size);
            double dx = (x - b.X) * 0.85, dy = y - b.Y;
            f += r * r / (dx * dx + dy * dy + 0.5);
        }
        // molten pool at the bottom and a small cap at the top
        double floor = h * 0.07 * (1 + 0.25 * Math.Sin(x * 0.12 + time));
        double d = h - y, c = y + 1;
        f += floor * floor / (d * d) + h * h * 0.0006 / (c * c);

        int[] p = Themes[theme];
        bool rainbow = theme == Themes.Length - 1;
        double hue = time * 25 + x * 1.5 + y * 2.0;
        if (f < 1) {
            double glow = Math.Max(0, f - 0.35) / 0.65;
            glow *= glow * 0.55;
            int edge = rainbow ? Hue(hue, 0.7) : (p[3] << 16) | (p[4] << 8) | p[5];
            return (Mix(p[0], edge >> 16, glow) << 16)
                 | (Mix(p[1], (edge >> 8) & 255, glow) << 8)
                 | Mix(p[2], edge & 255, glow);
        }
        double t = Math.Min(1, (f - 1) / 1.8);
        if (rainbow) return Hue(hue + t * 60, 0.75 + 0.25 * t);
        int lo = t < 0.5 ? 3 : 6;
        double u = t < 0.5 ? t * 2 : (t - 0.5) * 2;
        return (Mix(p[lo], p[lo + 3], u) << 16)
             | (Mix(p[lo + 1], p[lo + 4], u) << 8)
             | Mix(p[lo + 2], p[lo + 5], u);
    }

    static void Color(StringBuilder sb, int layer, int c) {
        sb.Append("\u001b[").Append(layer).Append(";2;").Append(c >> 16).Append(';')
          .Append((c >> 8) & 255).Append(';').Append(c & 255).Append('m');
    }

    // Each character cell holds two pixels: foreground is the top, background the bottom.
    public string Render(int theme) {
        var sb = new StringBuilder(w * h * 12);
        for (int row = 0; row < h / 2; row++) {
            sb.Append("\u001b[").Append(row + 1).Append(";1H");
            int fg = -1, bg = -1;
            for (int x = 0; x < w; x++) {
                int top = Pixel(x, row * 2, theme), bot = Pixel(x, row * 2 + 1, theme);
                if (top != fg) { Color(sb, 38, top); fg = top; }
                if (bot != bg) { Color(sb, 48, bot); bg = bot; }
                sb.Append('\u2580');
            }
            sb.Append("\u001b[0m");
        }
        return sb.ToString();
    }
}
'@
}

# Legacy Windows consoles need ANSI escape support switched on.
if ($env:OS -eq 'Windows_NT') {
    if (-not ('LavaConsole' -as [type])) {
        Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class LavaConsole {
    [DllImport("kernel32.dll")] static extern IntPtr GetStdHandle(int n);
    [DllImport("kernel32.dll")] static extern bool GetConsoleMode(IntPtr h, out uint m);
    [DllImport("kernel32.dll")] static extern bool SetConsoleMode(IntPtr h, uint m);
    public static void EnableAnsi() {
        IntPtr h = GetStdHandle(-11); uint m;
        if (GetConsoleMode(h, out m)) SetConsoleMode(h, m | 4);
    }
}
'@
    }
    [LavaConsole]::EnableAnsi()
}

$esc = [char]27
$oldEncoding = [Console]::OutputEncoding
[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)

$lamp = [LavaGoat]::new()
for ($i = 0; $i -lt $Blobs; $i++) { $lamp.Add() }

$theme = 0
$speed = 1.0
$paused = $false
$hud = $true
$size = ''
$clock = [System.Diagnostics.Stopwatch]::StartNew()
$last = 0.0

[Console]::Write("$esc[?1049h$esc[?25l")
try {
    :main while ($true) {
        $start = $clock.Elapsed.TotalSeconds

        while ([Console]::KeyAvailable) {
            $k = [Console]::ReadKey($true)
            if ($k.Key -eq 'Escape') { break main }
            if ($k.Key -eq 'UpArrow') { $speed = [Math]::Min(4.0, $speed * 1.25) }
            if ($k.Key -eq 'DownArrow') { $speed = [Math]::Max(0.25, $speed / 1.25) }
            switch ([string]$k.KeyChar) {
                'q' { break main }
                'c' { $theme = ($theme + 1) % [LavaGoat]::Names.Count }
                '+' { $lamp.Add() }
                '=' { $lamp.Add() }
                '-' { $lamp.Remove() }
                ' ' { $paused = -not $paused }
                'h' { $hud = -not $hud; $size = '' }
            }
        }

        $w = [Math]::Max(20, [Console]::WindowWidth)
        $rows = [Math]::Max(10, [Console]::WindowHeight)
        if ($hud) { $rows-- }
        if ("$w x $rows" -ne $size) {
            $size = "$w x $rows"
            $lamp.Resize($w, $rows * 2)
            [Console]::Write("$esc[0m$esc[2J")
        }

        $dt = [Math]::Min(0.1, $start - $last)
        $last = $start
        if (-not $paused) { $lamp.Step($dt * $speed * 2) }

        $frame = $lamp.Render($theme)
        if ($hud) {
            $text = " $([LavaGoat]::Names[$theme]) | $($lamp.Count) blobs | x$($speed.ToString('0.00')) | [C] theme [+/-] blobs [Up/Down] speed [Space] pause [H] hide [Q] quit"
            if ($text.Length -ge $w) { $text = $text.Substring(0, $w - 1) }
            $frame += "$esc[$($rows + 1);1H$esc[2K$esc[38;2;127;132;156m$text$esc[0m"
        }
        [Console]::Write($frame)

        $wait = [int](1000 * (1.0 / $Fps - ($clock.Elapsed.TotalSeconds - $start)))
        if ($wait -gt 0) { Start-Sleep -Milliseconds $wait }
    }
} finally {
    [Console]::Write("$esc[0m$esc[?25h$esc[?1049l")
    [Console]::OutputEncoding = $oldEncoding
}
