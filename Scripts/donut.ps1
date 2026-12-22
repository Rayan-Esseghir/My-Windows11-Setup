param(
    [ValidateSet("mauve","teal","peach","lavender","red","green","yellow","rainbow")]
    [string]$Color = "mauve",
    [ValidateRange(0.25,3.0)][double]$Speed = 1.0,
    [ValidateSet("donut","planet","goat","knot","cube")]
    [string]$Shape = "donut"
)

# Renderer is compiled C#: far faster than looping in PowerShell
if (-not ('GoatShapes' -as [type])) {
Add-Type -TypeDefinition @'
using System;
using System.Text;
using System.Collections.Generic;
public static class GoatShapes {
    struct P { public double x, y, z, nx, ny, nz; public int c; }
    static Dictionary<string, List<P>> cache = new Dictionary<string, List<P>>();
    static List<P> pts;
    // color 0 = theme color; the rest come from the fastfetch planet palette
    static int[] pal = { 0, 0xCDD6F4, 0xF2CDCD, 0xF5C2E7, 0xF5E0DC, 0xF9E2AF, 0xA6E3A1, 0x94E2D5, 0x89DCEB, 0x74C7EC, 0xF38BA8, 0x7F849C };
    const double TAU = Math.PI * 2;

    static void Add(double x, double y, double z, double nx, double ny, double nz, int c) {
        double m = Math.Sqrt(nx * nx + ny * ny + nz * nz);
        P p; p.x = x; p.y = y; p.z = z; p.nx = nx / m; p.ny = ny / m; p.nz = nz / m; p.c = c;
        pts.Add(p);
    }
    static void Ball(double x, double y, double z, double rx, double ry, double rz, int c) {
        double big = Math.Max(rx, Math.Max(ry, rz));
        int n = (int)(16000 * big * big) + 60;
        for (int k = 0; k < n; k++) {
            double v = 1 - 2 * (k + 0.5) / n, q = Math.Sqrt(1 - v * v), a = k * 2.39996;
            double ux = q * Math.Cos(a), uz = q * Math.Sin(a);
            int col = c;
            if (c < 0) { // planet surface
                double land = Math.Sin(4 * ux + 2 * v) + Math.Sin(5 * v - 3 * uz) + Math.Sin(6 * uz + 3 * ux);
                col = Math.Abs(v) > 0.87 ? 1 : land > 0.7 ? 6 : land > 0.4 ? 7 : 9;
            }
            Add(x + rx * ux, y + ry * v, z + rz * uz, ux / rx, v / ry, uz / rz, col);
        }
    }
    static void Tube(double ax, double ay, double az, double bx, double by, double bz, double r0, double r1, int c) {
        for (int k = 0; k <= 24; k++) {
            double t = k / 24.0, r = r0 + (r1 - r0) * t;
            Ball(ax + (bx - ax) * t, ay + (by - ay) * t, az + (bz - az) * t, r, r, r, c);
        }
    }
    static void Goat() {
        Ball(0, 0, 0, 1.3, 0.75, 0.65, 1);
        Tube(0.9, 0.3, 0, 1.5, 1.15, 0, 0.38, 0.28, 1);
        Ball(1.7, 1.35, 0, 0.45, 0.35, 0.32, 1);
        Tube(1.9, 1.3, 0, 2.3, 1.0, 0, 0.24, 0.16, 4);
        Tube(2.1, 0.95, 0, 2.0, 0.45, 0, 0.12, 0.02, 2);   // beard
        Tube(-1.2, 0.3, 0, -1.6, 0.85, 0, 0.14, 0.05, 1);  // tail
        for (int s = -1; s <= 1; s += 2) {
            Tube(1.6, 1.6, .15 * s, 1.45, 2.15, .25 * s, .13, .10, 5);   // horns
            Tube(1.45, 2.15, .25 * s, 1.05, 2.35, .36 * s, .10, .07, 5);
            Tube(1.05, 2.35, .36 * s, .7, 2.15, .45 * s, .07, .03, 5);
            Tube(1.55, 1.45, .3 * s, 1.3, 1.3, .75 * s, .11, .04, 2);    // ears
            Ball(1.95, 1.47, .29 * s, .07, .07, .07, 10);                // eyes
            Tube(.8, -.3, .35 * s, .9, -1.7, .38 * s, .2, .09, 1);       // front legs
            Tube(-.85, -.3, .35 * s, -1.05, -1.0, .38 * s, .25, .13, 1); // back legs
            Tube(-1.05, -1.0, .38 * s, -.85, -1.7, .38 * s, .13, .09, 1);
            Ball(.9, -1.75, .38 * s, .13, .1, .13, 11);                  // hooves
            Ball(-.85, -1.75, .38 * s, .13, .1, .13, 11);
        }
        for (int i = 0; i < pts.Count; i++) { // center it
            P p = pts[i]; p.x = (p.x - 0.3) * 1.3; p.y = (p.y - 0.3) * 1.3; p.z *= 1.3; pts[i] = p;
        }
    }
    static void Planet() {
        Ball(0, 0, 0, 1.6, 1.6, 1.6, -1);
        for (double r = 2.15; r < 3.0; r += 0.02) {
            if (r > 2.55 && r < 2.65) continue; // ring gap
            for (double a = 0; a < TAU; a += 0.025 / r)
                Add(r * Math.Cos(a), 0, r * Math.Sin(a), 0, 1, 0, r < 2.55 ? 5 : 3);
        }
    }
    static void Donut() {
        for (double j = 0; j < TAU; j += 0.025)
            for (double i = 0; i < TAU; i += 0.012) {
                double cj = Math.Cos(j), sj = Math.Sin(j), ci = Math.Cos(i), si = Math.Sin(i);
                Add((2 + cj) * ci, (2 + cj) * si, sj, cj * ci, cj * si, sj, 0);
            }
    }
    static double[] Curve(double t) { // trefoil knot
        return new double[] { (Math.Sin(t) + 2 * Math.Sin(2 * t)) * 0.8, (Math.Cos(t) - 2 * Math.Cos(2 * t)) * 0.8, -Math.Sin(3 * t) * 0.8 };
    }
    static void Knot() {
        for (double t = 0; t < TAU; t += 0.006) {
            double[] p = Curve(t), q = Curve(t + 0.001);
            double tx = q[0] - p[0], ty = q[1] - p[1], tz = q[2] - p[2];
            double ux = ty, uy = -tx, um = Math.Sqrt(ux * ux + uy * uy); ux /= um; uy /= um;
            double tm = Math.Sqrt(tx * tx + ty * ty + tz * tz); tx /= tm; ty /= tm; tz /= tm;
            double vx = -tz * uy, vy = tz * ux, vz = tx * uy - ty * ux;
            for (double a = 0; a < TAU; a += 0.07) {
                double c = Math.Cos(a), s = Math.Sin(a);
                double nx = c * ux + s * vx, ny = c * uy + s * vy, nz = s * vz;
                Add(p[0] + 0.45 * nx, p[1] + 0.45 * ny, p[2] + 0.45 * nz, nx, ny, nz, 0);
            }
        }
    }
    static void Cube() {
        const double k = 1.6;
        for (double u = -k; u <= k; u += 0.025)
            for (double v = -k; v <= k; v += 0.025) {
                Add(u, v, k, 0, 0, 1, 0); Add(u, v, -k, 0, 0, -1, 0);
                Add(k, u, v, 1, 0, 0, 0); Add(-k, u, v, -1, 0, 0, 0);
                Add(u, k, v, 0, 1, 0, 0); Add(u, -k, v, 0, -1, 0, 0);
            }
    }
    public static string Render(string name, int w, int h, double a, double b, int cr, int cg, int cb, bool rainbow) {
        if (!cache.TryGetValue(name, out pts)) {
            pts = new List<P>();
            if (name == "goat") Goat(); else if (name == "planet") Planet(); else if (name == "knot") Knot(); else if (name == "cube") Cube(); else Donut();
            cache[name] = pts;
        }
        bool upright = name == "goat" || name == "planet";
        // rows of the rotation: spin (yaw) then tilt for upright shapes, tumble for the rest
        double yaw = upright ? a * 0.7 : b, pitch = upright ? (name == "goat" ? 0.2 : 0.42) : a;
        double roll = name == "planet" ? 0.3 : 0;
        double cy = Math.Cos(yaw), sy = Math.Sin(yaw), cp = Math.Cos(pitch), sp = Math.Sin(pitch), cz = Math.Cos(roll), sz = Math.Sin(roll);
        char[] buf = new char[w * h];
        int[] col = new int[w * h];
        double[] zb = new double[w * h];
        double scale = Math.Min(w * 0.62, h * 1.25);
        foreach (P p in pts) {
            double x1 = p.x * cy + p.z * sy, z1 = -p.x * sy + p.z * cy;
            double y2 = p.y * cp - z1 * sp, z2 = p.y * sp + z1 * cp;
            double x3 = x1 * cz - y2 * sz, y3 = x1 * sz + y2 * cz;
            double d = 1 / (z2 + 5.5);
            int x = (int)(w / 2.0 + scale * d * x3 * 1.15), y = (int)(h / 2.0 - scale * 0.575 * d * y3);
            if (x < 0 || x >= w || y < 0 || y >= h) continue;
            int o = x + w * y;
            if (d <= zb[o]) continue;
            zb[o] = d;
            double n1 = p.nx * cy + p.nz * sy, m1 = -p.nx * sy + p.nz * cy;
            double n2 = p.ny * cp - m1 * sp, m2 = p.ny * sp + m1 * cp;
            double lx = n1 * cz - n2 * sz, ly = n1 * sz + n2 * cz;
            double l = -0.4 * lx + 0.6 * ly - 0.7 * m2; // light: upper left, front
            if (name == "planet" && p.y == 0 && p.ny == 1) l = Math.Abs(l);
            int k = Math.Max(0, Math.Min(11, (int)(l * 11.5)));
            buf[o] = ".,-~:;=!*#$@"[k];
            double r = cr, g = cg, bl = cb;
            if (p.c > 0) { r = pal[p.c] >> 16; g = (pal[p.c] >> 8) & 255; bl = pal[p.c] & 255; }
            if (rainbow) {
                double hue = Math.Atan2(p.y, p.x) + p.z;
                r = 185 + 70 * Math.Cos(hue); g = 185 + 70 * Math.Cos(hue - 2.094); bl = 185 + 70 * Math.Cos(hue + 2.094);
            }
            double f = 0.4 + 0.6 * k / 11.0;
            col[o] = ((int)(r * f) << 16) | ((int)(g * f) << 8) | (int)(bl * f);
        }
        StringBuilder sb = new StringBuilder(w * h * 4);
        for (int y = 0; y < h; y++) {
            sb.Append("\x1b[").Append(y + 1).Append(";1H");
            int last = -1;
            for (int x = 0; x < w; x++) {
                int o = x + w * y;
                if (zb[o] == 0) { sb.Append(' '); continue; }
                int c = col[o];
                if (c != last) { sb.Append("\x1b[38;2;").Append(c >> 16).Append(';').Append((c >> 8) & 255).Append(';').Append(c & 255).Append('m'); last = c; }
                sb.Append(buf[o]);
            }
        }
        return sb.ToString();
    }
}
'@
}

$esc = [char]27
$names = "mauve","teal","peach","lavender","red","green","yellow","rainbow"
$rgb = @(203,166,247), @(148,226,213), @(250,179,135), @(180,190,254), @(243,139,168), @(166,227,161), @(249,226,175), @(255,255,255)
$cIdx = [Array]::IndexOf($names, $Color.ToLower())
$paused = $false
$shapes = "donut","planet","goat","knot","cube"
$sIdx = [Array]::IndexOf($shapes, $Shape.ToLower())
$angA = 0.0; $angB = 0.0
$lastSize = ""
$clock = [Diagnostics.Stopwatch]::StartNew()
$prev = 0.0; $fps = 30.0

[Console]::Write("$esc[?1049h$esc[?25l")
try {
    while ($true) {
        while ([Console]::KeyAvailable) {
            switch ([Console]::ReadKey($true).Key) {
                { $_ -in 'Q','Escape' } { return }
                'S'        { $sIdx = ($sIdx + 1) % $shapes.Count }
                'C'        { $cIdx = ($cIdx + 1) % $names.Count }
                'Spacebar' { $paused = -not $paused }
                { $_ -in 'UpArrow','OemPlus','Add' }        { $Speed = [Math]::Min(3.0, $Speed + 0.25) }
                { $_ -in 'DownArrow','OemMinus','Subtract' } { $Speed = [Math]::Max(0.25, $Speed - 0.25) }
            }
        }

        $now = $clock.Elapsed.TotalSeconds
        $dt = $now - $prev; $prev = $now
        if ($dt -gt 0) { $fps = 0.9 * $fps + 0.1 / $dt }
        if (-not $paused) {
            $angA += 1.4 * $Speed * $dt
            $angB += 0.7 * $Speed * $dt
        }

        $w = [Math]::Max(20, $Host.UI.RawUI.WindowSize.Width)
        $h = [Math]::Max(10, $Host.UI.RawUI.WindowSize.Height - 1)
        if ("$w x $h" -ne $lastSize) { [Console]::Write("$esc[2J"); $lastSize = "$w x $h" }

        $c = $rgb[$cIdx]
        $frame = [GoatShapes]::Render($shapes[$sIdx], $w, $h, $angA, $angB, $c[0], $c[1], $c[2], ($names[$cIdx] -eq "rainbow"))
        $state = if ($paused) { "PAUSED" } else { "{0:N0} fps" -f $fps }
        $status = "$($shapes[$sIdx]) | $($names[$cIdx]) | $($Speed.ToString('0.00'))x | $state | [Up/Down] Speed [S] Shape [C] Color [Space] Pause [Q] Quit"
        if ($status.Length -ge $w) { $status = $status.Substring(0, $w - 1) }
        [Console]::Write("$frame$esc[$($h + 1);1H$esc[2K$esc[38;2;108;112;134m$status$esc[0m")
        Start-Sleep -Milliseconds 15
    }
} finally {
    [Console]::Write("$esc[0m$esc[?25h$esc[?1049l")
}
