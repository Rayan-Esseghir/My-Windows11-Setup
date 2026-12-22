param(
    [ValidateSet("random", "oak", "bonsai", "pine", "palm", "willow", "desert", "bamboo", "baobab", "maple", "crystal", "cherry", "redwood", "mangrove", "wisteria", "cypress", "birch", "banyan", "jacaranda", "joshua", "dragonblood", "ginkgo", "olive", "eucalyptus", "cedar", "sycamore", "banana", "dogwood", "aspen", "spruce", "monkeypuzzle", "almond", "fig", "mahogany", "acacia", "poplar", "apple", "orange", "pear", "plum", "lemon", "peach", "pothos", "spiderplant", "monstera", "fiddleleaf", "peace lily", "snake plant", "rubber plant", "zz plant", "jade", "aloe", "daffodil", "iris", "daisy", "marigold", "petunia", "zinnia", "hydrangea", "peony", "violet", "orchid")]
    [string]$Type = "oak",
    [ValidateSet("trees", "fruit", "house", "flowers")]
    [string]$Category,                 # start in one group of plants (ignored if -Type is given)
    [ValidateSet("green", "sakura", "autumn", "lavender", "teal", "citrus", "golden")]
    [string]$Color = "green",
    [ValidateSet("auto", "day", "night")]
    [string]$Time = "auto",           # auto = a full sunrise -> sunset -> moonrise cycle every 4 minutes
    [ValidateSet("clear", "rain", "snow", "storm")]
    [string]$Weather = "clear",
    [ValidateRange(0, 4)]
    [double]$GrowSpeed = 1.0,         # 0 = instant, 2 = twice as fast, 0.5 = half speed
    [ValidateRange(0, 10)]
    [int]$Flora = 5,                  # flowers, plants and pond life: 0 = none, 10 = jungle
    [switch]$Night,
    [switch]$Loop,                    # slideshow: grows a different random tree every ~30s
    [switch]$NoBackground,            # skip the sky/ground background colors
    [switch]$NoHud
);

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8;

$esc        = [char]27;
$reset      = "$esc[0m";
$wood       = "$esc[38;2;180;142;115m";
$woodHi     = "$esc[38;2;214;178;148m";
$bark       = "$esc[38;2;130;95;72m";
$barkDark   = "$esc[38;2;88;62;46m";
$redWood    = "$esc[38;2;175;88;68m";
$redWoodHi  = "$esc[38;2;212;118;92m";
$redWoodDk  = "$esc[38;2;118;54;42m";
$birchWhite = "$esc[38;2;235;238;245m";
$birchGray  = "$esc[38;2;166;173;200m";
$birchMark  = "$esc[38;2;69;71;90m";
$oliveBark  = "$esc[38;2;152;148;134m";
$oliveBarkD = "$esc[38;2;108;104;94m";
$oliveLeaf  = "$esc[38;2;164;194;148m";
$oliveLeafH = "$esc[38;2;204;224;192m";
$oliveLeafD = "$esc[38;2;118;148;106m";
$potRim     = "$esc[38;2;186;194;222m";
$potBody    = "$esc[38;2;137;180;250m";
$potShade   = "$esc[38;2;116;130;178m";
$soil       = "$esc[38;2;108;112;134m";
$sand       = "$esc[38;2;249;226;175m";
$sandDark   = "$esc[38;2;218;188;132m";
$water      = "$esc[38;2;116;199;236m";
$waterHi    = "$esc[38;2;180;235;255m";
$grass      = "$esc[38;2;166;227;161m";
$grassDark  = "$esc[38;2;116;184;118m";
$stone      = "$esc[38;2;147;153;178m";
$stoneDark  = "$esc[38;2;108;112;134m";
$mesa       = "$esc[38;2;235;160;172m";
$mesaDark   = "$esc[38;2;185;115;128m";
$sunCore    = "$esc[38;2;255;245;190m";
$sunMid     = "$esc[38;2;249;226;175m";
$sunRay     = "$esc[38;2;250;179;135m";
$moonCol    = "$esc[38;2;245;224;220m";
$starCol    = "$esc[38;2;180;190;254m";
$cloudCol   = "$esc[38;2;205;214;244m";
$flowerRed  = "$esc[38;2;243;139;168m";
$flowerYel  = "$esc[38;2;249;226;175m";
$flowerPur  = "$esc[38;2;203;166;247m";
$flowerOrg  = "$esc[38;2;250;165;110m";
$flowerMag  = "$esc[38;2;220;120;230m";
$flowerBlue = "$esc[38;2;120;170;255m";
$flowerPink = "$esc[38;2;255;130;190m";
$flowerWhite= "$esc[38;2;240;240;245m";
$flowerDark = "$esc[38;2;80;50;120m";
$flowerGrn  = "$esc[38;2;150;225;150m";
$flowerAmbr = "$esc[38;2;255;185;70m";
$flyCol     = "$esc[38;2;249;226;175m";
$snowCol    = "$esc[38;2;235;240;255m";
$bambooCol  = "$esc[38;2;148;226;213m";
$bambooHi   = "$esc[38;2;202;245;196m";
$bambooDark = "$esc[38;2;92;158;138m";
$mapleMain  = "$esc[38;2;243;139;168m";
$mapleHi    = "$esc[38;2;250;179;135m";
$mapleDark  = "$esc[38;2;185;95;118m";
$crysMain   = "$esc[38;2;180;190;254m";
$crysHi     = "$esc[38;2;245;194;231m";
$crysDark   = "$esc[38;2;116;199;236m";
$sakuraMain = "$esc[38;2;245;194;231m";
$sakuraHi   = "$esc[38;2;255;230;248m";
$sakuraDark = "$esc[38;2;214;145;198m";
$wistMain   = "$esc[38;2;203;166;247m";
$wistHi     = "$esc[38;2;235;210;255m";
$wistDark   = "$esc[38;2;148;112;198m";
$cypMain    = "$esc[38;2;116;184;118m";
$cypHi      = "$esc[38;2;166;227;161m";
$cypDark    = "$esc[38;2;78;132;84m";
$ginkgoMain = "$esc[38;2;249;226;175m";
$ginkgoHi   = "$esc[38;2;255;248;210m";
$ginkgoDark = "$esc[38;2;222;182;108m";
$eucMain    = "$esc[38;2;148;226;213m";
$eucHi      = "$esc[38;2;195;248;240m";
$eucDark    = "$esc[38;2;102;178;168m";
$hudDim     = "$esc[38;2;127;132;156m";

$cPipe  = [char]124;
$cSlash = [char]47;
$cBack  = [char]92;
$sPipe3 = ([string]$cPipe * 3);

$typeOrder = @(
    "oak", "bonsai", "pine", "palm", "willow",
    "desert", "bamboo", "baobab", "maple", "crystal",
    "cherry", "redwood", "mangrove", "wisteria", "cypress",
    "birch", "banyan", "jacaranda", "joshua", "dragonblood",
    "ginkgo", "olive", "eucalyptus", "cedar", "sycamore",
    "banana", "dogwood", "aspen", "spruce", "monkeypuzzle",
    "almond", "fig", "mahogany", "acacia", "poplar",
    "apple", "orange", "pear", "plum", "lemon", "peach", "pothos", "spiderplant", "monstera", "fiddleleaf", "peace lily", "snake plant", "rubber plant", "zz plant", "jade", "aloe", "daffodil", "iris", "daisy", "marigold", "petunia", "zinnia", "hydrangea", "peony", "violet", "orchid"
);
$leafOrder = @("green", "sakura", "autumn", "lavender", "teal", "citrus", "golden");

$leafMain = @{
    "green"    = "$esc[38;2;166;227;161m";
    "sakura"   = "$esc[38;2;245;194;231m";
    "autumn"   = "$esc[38;2;250;179;135m";
    "lavender" = "$esc[38;2;180;190;254m";
    "teal"     = "$esc[38;2;148;226;213m";
    "citrus"   = "$esc[38;2;180;240;120m";
    "golden"   = "$esc[38;2;255;210;110m";
};
$leafDark = @{
    "green"    = "$esc[38;2;116;184;118m";
    "sakura"   = "$esc[38;2;214;145;198m";
    "autumn"   = "$esc[38;2;215;130;90m";
    "lavender" = "$esc[38;2;132;144;214m";
    "teal"     = "$esc[38;2;102;178;168m";
    "citrus"   = "$esc[38;2;130;180;80m";
    "golden"   = "$esc[38;2;220;160;60m";
};
$leafHi = @{
    "green"    = "$esc[38;2;202;245;196m";
    "sakura"   = "$esc[38;2;255;224;245m";
    "autumn"   = "$esc[38;2;249;226;175m";
    "lavender" = "$esc[38;2;215;222;255m";
    "teal"     = "$esc[38;2;195;248;240m";
    "citrus"   = "$esc[38;2;235;255;170m";
    "golden"   = "$esc[38;2;255;240;170m";
};

$rng        = New-Object -TypeName System.Random;
$typeIdx    = [Array]::IndexOf($typeOrder, $Type);
if ($typeIdx -lt 0) { $typeIdx = (New-Object System.Random).Next(0, $typeOrder.Count); }
$colorIdx   = [Array]::IndexOf($leafOrder, $Color);
$isNight    = [bool]$Night;
$autoLoop   = [bool]$Loop;
$windActive = $true;
$showHud    = (-not $NoHud);
$leaves     = @('@', '#', 'O', '&', '*');

$cloudDark  = "$esc[38;2;120;128;152m";
$rainCol    = "$esc[38;2;150;186;240m";
$birdCol    = "$esc[38;2;240;240;232m";
$shootCol   = "$esc[38;2;255;250;225m";
$boltCore   = "$esc[38;2;255;250;225m";
$boltGlow   = "$esc[38;2;180;190;254m";
$hudHi      = "$esc[38;2;166;173;200m";
$flowerPink = "$esc[38;2;245;194;231m";
$flowerOrg  = "$esc[38;2;250;179;135m";
$flowerWhite= "$esc[38;2;240;244;255m";
$flowerBlue = "$esc[38;2;137;180;250m";
$flowerMag  = "$esc[38;2;220;110;210m";
$flowerNight= "$esc[38;2;98;106;146m";
$lavCol     = "$esc[38;2;190;150;245m";
$lavLight   = "$esc[38;2;225;200;255m";
$sunflY     = "$esc[38;2;252;205;70m";
$sunflC     = "$esc[38;2;140;92;52m";
$fernCol    = "$esc[38;2;120;210;140m";
$fernDark   = "$esc[38;2;78;158;108m";
$reedCol    = "$esc[38;2;132;200;120m";
$cattailCol = "$esc[38;2;160;104;70m";
$padCol     = "$esc[38;2;100;205;130m";
$padDark    = "$esc[38;2;62;150;96m";
$waterNight = "$esc[38;2;62;92;156m";
$shroomCap  = "$esc[38;2;238;92;104m";
$shroomStem = "$esc[38;2;236;226;210m";
$cactusCol  = "$esc[38;2;120;205;140m";
$cactusDark = "$esc[38;2;80;156;104m";
$agaveCol   = "$esc[38;2;130;196;184m";
$dryCol     = "$esc[38;2;176;142;92m";
# planets
$planetRed    = "$esc[38;2;220;90;90m";
$planetRedHi  = "$esc[38;2;255;140;140m";
$planetBlue   = "$esc[38;2;110;160;240m";
$planetBlueHi = "$esc[38;2;170;210;255m";
$planetGreen  = "$esc[38;2;130;200;130m";
$planetGreenHi= "$esc[38;2;190;255;190m";
$planetRing   = "$esc[38;2;220;200;150m";
$planetNight  = "$esc[38;2;70;70;110m";
# fruit
$fruitRed     = "$esc[38;2;235;60;80m";
$fruitRedHi   = "$esc[38;2;255;120;140m";
$fruitOrange  = "$esc[38;2;255;150;70m";
$fruitOrangeHi= "$esc[38;2;255;190;110m";
$fruitLeaf    = "$esc[38;2;110;190;90m";
# fruit symbols (unicode for a GOAT look, not plain ascii)
$symApple     = '◉';
$symAppleHi   = '●';
$symOrange    = '●';
$symOrangeHi  = '●';
$symPear      = '●';
$symPearHi    = '●';
$symPlum      = '●';
$symPlumHi    = '●';
$symLemon     = '◆';
$symLemonHi   = '◆';
$symPeach     = '●';
$symPeachHi   = '●';
$symCherry    = '●';
$symCherryHi  = '●';
$symBanana    = '◉';
$symBananaHi  = '●';
# night flowers
$nightBloom   = "$esc[38;2;200;140;255m";
$nightGlow    = "$esc[38;2;230;180;255m";
# house plant colors
$houseGreen   = "$esc[38;2;140;200;120m";
$houseDark    = "$esc[38;2;90;150;80m";
$vineCol      = "$esc[38;2;100;160;100m";
$sandyTypes = @("desert", "baobab", "joshua", "dragonblood", "eucalyptus", "acacia", "palm");
$floraLevels = @(0, 2, 5, 8, 10);
$waterTypes = @("palm", "mangrove");
$bloomCols  = @($flowerRed, $flowerYel, $flowerPur, $flowerPink, $flowerOrg, $flowerWhite, $flowerBlue, $flowerMag);
$grassKinds = @("bloom", "bloom", "bloom", "bloom", "tulip", "tulip", "poppy", "bluebell", "lavender", "sunflower", "rose", "fern", "fern", "mushroom", "tallgrass", "tallgrass", "tallgrass", "nightbloom", "nightbloom", "moonflower", "lunablossom", "ghostflower", "nightglow", "willowherb", "willowherb", "silverleaf", "silverleaf", "stargazer", "stargazer", "daffodil", "iris", "daisy", "marigold", "petunia", "zinnia", "hydrangea", "peony", "violet", "orchid");
$sandKinds  = @("cactus", "cactus", "agave", "agave", "shrub", "shrub", "desertflower", "desertflower", "stones", "suncup", "suncup", "sandbloom", "sandbloom", "dunecactus");

$script:clk        = [System.Diagnostics.Stopwatch]::StartNew();
$script:cycleMs    = 240000;
$script:timeMode   = if ($Night) { 2 } else { [Array]::IndexOf(@("auto", "day", "night"), $Time) };
$script:weatherIdx = [Array]::IndexOf(@("clear", "rain", "snow", "storm"), $Weather);
$script:overcast   = if (($Weather -eq "rain") -or ($Weather -eq "storm")) { 0.62 } elseif ($Weather -eq "snow") { 0.40 } else { 0.0 };
$script:flash      = 0;
$script:floraLevel = $Flora;
$script:snowCover  = 0.0;
$script:hudBg      = "";
$script:ponds      = New-Object -TypeName 'System.Collections.Generic.List[object]';
$script:bugs       = New-Object -TypeName 'System.Collections.Generic.List[object]';
$script:occ        = New-Object -TypeName 'System.Collections.Generic.HashSet[int]';
$script:bolt       = $null;
$script:windLevel  = 1;
$script:windMul    = @(0.0, 1.0, 1.8, 3.0);
$script:growLevels = @(1.0, 2.0, 4.0, 0.0, 0.5);
$script:growScale  = $GrowSpeed;
$script:growing    = $false;
$script:instantNow = $false;
$script:instantOnce = $false;
$script:pending    = "";
$script:loopDeadline = 0;
$script:bgOn       = (-not $NoBackground);
$script:hudInfoCache = "";
$script:prevCh     = $null;
$script:prevCol    = $null;
$script:rowBg      = $null;
$script:rowBgPrev  = $null;
$script:birds      = New-Object -TypeName 'System.Collections.Generic.List[object]';
$script:flies      = New-Object -TypeName 'System.Collections.Generic.List[object]';
$script:wxParts    = New-Object -TypeName 'System.Collections.Generic.List[object]';
$script:shoot      = $null;
$script:sb         = New-Object -TypeName System.Text.StringBuilder -ArgumentList 65536;

# Sky keyframes: phase, then top RGB, then horizon RGB. Phase 0-0.5 = sun up, 0.5-1 = moon up.
$script:skyKeys = @(
    @(0.00,  76,  70, 130,  250, 160, 130),
    @(0.07,  60, 100, 170,  160, 190, 225),
    @(0.25,  48, 100, 175,  130, 185, 230),
    @(0.42,  55, 100, 170,  170, 190, 215),
    @(0.50,  70,  55, 120,  245, 130, 105),
    @(0.57,  26,  24,  64,   95,  55,  95),
    @(0.66,  10,  12,  32,   22,  26,  58),
    @(0.90,  10,  12,  32,   26,  28,  62),
    @(0.96,  30,  28,  72,  120,  70, 100),
    @(1.00,  76,  70, 130,  250, 160, 130)
);

$script:w        = 80;
$script:h        = 24;
$script:baseCh   = $null;
$script:baseCol  = $null;
$script:frameCh  = $null;
$script:frameCol = $null;

$script:particles  = New-Object -TypeName 'System.Collections.Generic.List[object]';
$script:vines      = New-Object -TypeName 'System.Collections.Generic.List[object]';
$script:flowers    = New-Object -TypeName 'System.Collections.Generic.List[object]';
$script:clouds     = New-Object -TypeName 'System.Collections.Generic.List[object]';
$script:stars      = New-Object -TypeName 'System.Collections.Generic.List[object]';
$script:planets    = New-Object -TypeName 'System.Collections.Generic.List[object]';
$script:waveRow    = -1;
$script:waveLeft1  = 0;
$script:waveLeft2  = 0;
$script:waveRight1 = 0;
$script:waveRight2 = 0;
$script:sunX       = -1;
$script:sunY       = -1;

# ---------- fast frame diff (C#); falls back to pure PowerShell if Add-Type is unavailable ----------
$script:fastDiff = $false;
try {
    if (-not ('GardenFrameDiff' -as [type])) {
        Add-Type -ErrorAction Stop -TypeDefinition @"
using System.Text;
public static class GardenFrameDiff {
    public static string Run(char[] ch, string[] col, char[] pch, string[] pcol, int w, int rows, string[] rowBg) {
        StringBuilder sb = new StringBuilder(8192);
        string cur = "";
        for (int r = 0; r < rows; r++) {
            int off = r * w;
            bool run = false;
            for (int c = 0; c < w; c++) {
                int i = off + c;
                char x = ch[i];
                string cc = (x == ' ') ? "" : col[i];
                if (cc == null) cc = "";
                if (x == pch[i] && cc == pcol[i]) { run = false; continue; }
                pch[i] = x; pcol[i] = cc;
                if (!run) {
                    sb.Append((char)27).Append('[').Append(r + 1).Append(';').Append(c + 1).Append('H');
                    sb.Append(rowBg[r]);
                    run = true;
                }
                if (x == ' ') { sb.Append(' '); }
                else {
                    if (cc != cur) { sb.Append(cc.Length == 0 ? "\u001b[39m" : cc); cur = cc; }
                    sb.Append(x);
                }
            }
        }
        return sb.ToString();
    }
    public static void InvalidateRow(char[] pch, string[] pcol, int w, int r) {
        for (int c = 0; c < w; c++) { pch[r * w + c] = '\0'; pcol[r * w + c] = null; }
    }
}
"@
    }
    $script:fastDiff = $true;
} catch { $script:fastDiff = $false; }

function Invalidate-Row([int]$r) {
    if ($script:fastDiff) { [GardenFrameDiff]::InvalidateRow($script:prevCh, $script:prevCol, $script:w, $r); return; }
    $off = ($r * $script:w);
    for ($c = 0; ($c -lt $script:w); $c++) { $script:prevCh[($off + $c)] = [char]0; $script:prevCol[($off + $c)] = $null; }
}

function Invalidate-All {
    for ($r = 0; ($r -lt ($script:h - 1)); $r++) { Invalidate-Row $r; }
}

function Get-DiffString([int]$rows) {
    if ($script:fastDiff) {
        return [GardenFrameDiff]::Run($script:frameCh, $script:frameCol, $script:prevCh, $script:prevCol, $script:w, $rows, $script:rowBg);
    }
    $sbl = New-Object -TypeName System.Text.StringBuilder;
    $cur = "";
    for ($r = 0; ($r -lt $rows); $r++) {
        $off = ($r * $script:w); $run = $false;
        for ($c = 0; ($c -lt $script:w); $c++) {
            $i = ($off + $c);
            $x = $script:frameCh[$i];
            $cc = if ($x -eq ' ') { "" } else { [string]$script:frameCol[$i] };
            if (($x -ceq $script:prevCh[$i]) -and ($cc -ceq $script:prevCol[$i])) { $run = $false; continue; }
            $script:prevCh[$i] = $x; $script:prevCol[$i] = $cc;
            if (-not $run) { [void]$sbl.Append("$esc[$($r + 1);$($c + 1)H"); [void]$sbl.Append($script:rowBg[$r]); $run = $true; }
            if ($x -eq ' ') { [void]$sbl.Append(' '); }
            else {
                if ($cc -ne $cur) { if ($cc.Length -eq 0) { [void]$sbl.Append("$esc[39m"); } else { [void]$sbl.Append($cc); }; $cur = $cc; }
                [void]$sbl.Append($x);
            }
        }
    }
    return $sbl.ToString();
}

function Next-Idx([int]$idx, [int]$count) {
    $n = ($idx + 1);
    if ($n -ge $count) { return 0; }
    return $n;
}

function Prev-Idx([int]$idx, [int]$count) {
    $n = ($idx - 1);
    if ($n -lt 0) { return ($count - 1); }
    return $n;
}

function Init-Canvas {
    $nw = [Math]::Max(52, [int]$Host.UI.RawUI.WindowSize.Width);
    $nh = [Math]::Max(22, [int]$Host.UI.RawUI.WindowSize.Height);
    $resized = (($nw -ne $script:w) -or ($nh -ne $script:h) -or ($null -eq $script:baseCh) -or ($null -eq $script:prevCh));
    $script:w = $nw;
    $script:h = $nh;
    $size = ($script:w * $script:h);
    $script:baseCh   = [Array]::CreateInstance([char], $size);
    $script:baseCol  = [Array]::CreateInstance([string], $size);
    $script:frameCh  = [Array]::CreateInstance([char], $size);
    $script:frameCol = [Array]::CreateInstance([string], $size);
    for ($i = 0; ($i -lt $size); $i++) {
        $script:baseCh[$i]  = ' ';
        $script:baseCol[$i] = "";
    }
    $script:particles.Clear();
    $script:vines.Clear();
    $script:flowers.Clear();
    $script:ponds.Clear();
    $script:bugs.Clear();
    $script:occ.Clear();
    $script:clouds.Clear();
    $script:stars.Clear();
    $script:planets.Clear();
    $script:birds.Clear();
    $script:flies.Clear();
    $script:shoot = $null;
    $script:waveRow = -1;
    $script:sunX    = -1;
    $script:sunY    = -1;
    if ($resized) {
        $script:prevCh    = [Array]::CreateInstance([char], $size);
        $script:prevCol   = [Array]::CreateInstance([string], $size);
        $script:rowBg     = [Array]::CreateInstance([string], ($script:h - 1));
        $script:rowBgPrev = [Array]::CreateInstance([string], ($script:h - 1));
        $script:wxParts.Clear();
        [Console]::Write("$esc[0m$esc[2J");
    }
}

function Set-BaseCell([int]$x, [int]$y, [char]$ch, [string]$col) {
    if (($x -ge 0) -and ($x -lt $script:w) -and ($y -ge 0) -and ($y -lt ($script:h - 1))) {
        $idx = (($y * $script:w) + $x);
        $script:baseCh[$idx]  = $ch;
        $script:baseCol[$idx] = $col;
    }
}

function Get-BaseCh([int]$x, [int]$y) {
    if (($x -ge 0) -and ($x -lt $script:w) -and ($y -ge 0) -and ($y -lt ($script:h - 1))) {
        return $script:baseCh[(($y * $script:w) + $x)];
    }
    return ' ';
}

function Set-BaseText([int]$x, [int]$y, [string]$text, [string]$col) {
    for ($i = 0; ($i -lt $text.Length); $i++) {
        Set-BaseCell ($x + $i) $y $text[$i] $col;
    }
}

function Set-AnimCell([int]$x, [int]$y, [char]$ch, [string]$col) {
    if (($x -ge 0) -and ($x -lt $script:w) -and ($y -ge 0) -and ($y -lt ($script:h - 1))) {
        $idx = (($y * $script:w) + $x);
        $script:frameCh[$idx]  = $ch;
        $script:frameCol[$idx] = $col;
    }
}

function Set-AnimText([int]$x, [int]$y, [string]$text, [string]$col) {
    for ($i = 0; ($i -lt $text.Length); $i++) {
        Set-AnimCell ($x + $i) $y $text[$i] $col;
    }
}

function Get-Sky([double]$p) {
    $k = $script:skyKeys;
    $o = New-Object 'double[]' 6;
    for ($i = 0; ($i -lt ($k.Count - 1)); $i++) {
        if (($p -ge $k[$i][0]) -and ($p -le $k[($i + 1)][0])) {
            $t = (($p - $k[$i][0]) / ($k[($i + 1)][0] - $k[$i][0]));
            for ($j = 0; ($j -lt 6); $j++) { $o[$j] = ($k[$i][($j + 1)] + (($k[($i + 1)][($j + 1)] - $k[$i][($j + 1)]) * $t)); }
            return ,$o;
        }
    }
    for ($j = 0; ($j -lt 6); $j++) { $o[$j] = $k[0][($j + 1)]; }
    return ,$o;
}

function Get-Nightness([double]$p) {
    if ($p -lt 0.50) { return 0.0; }
    if ($p -lt 0.58) { return (($p - 0.50) / 0.08); }
    if ($p -lt 0.92) { return 1.0; }
    return (1.0 - (($p - 0.92) / 0.08));
}

function Bg-Esc([double]$r, [double]$g, [double]$b) {
    $ri = [int][Math]::Max(0, [Math]::Min(255, $r));
    $gi = [int][Math]::Max(0, [Math]::Min(255, $g));
    $bi = [int][Math]::Max(0, [Math]::Min(255, $b));
    return "$esc[48;2;${ri};${gi};${bi}m";
}

function New-Bolt([int]$maxW, [int]$maxH) {
    $cells = New-Object System.Collections.Generic.List[object];
    if (($maxW -lt 12) -or ($maxH -lt 10)) { return $cells; }
    $bx   = $rng.Next(5, ($maxW - 5));
    $endY = $rng.Next([int]($maxH * 0.45), [int]($maxH * 0.78));
    for ($by = 1; ($by -le $endY); $by++) {
        $step  = $rng.Next(-1, 2);
        $bx    = [Math]::Max(1, [Math]::Min(($maxW - 2), ($bx + $step)));
        $glyph = if ($step -lt 0) { [char]'/' } elseif ($step -gt 0) { [char]'\' } else { [char]'|' };
        $cells.Add([PSCustomObject]@{ X = $bx; Y = $by; G = $glyph; Main = $true });
        if (($by -gt 3) -and ($by -lt ($endY - 3)) -and ($rng.NextDouble() -lt 0.14)) {
            $fx = $bx; $fd = if ($rng.Next(0, 2) -eq 0) { -1 } else { 1 };
            $fl = $rng.Next(3, 7);
            for ($fy = ($by + 1); ($fy -le ($by + $fl)); $fy++) {
                $fs = if ($rng.NextDouble() -lt 0.65) { $fd } else { 0 };
                $fx = [Math]::Max(1, [Math]::Min(($maxW - 2), ($fx + $fs)));
                $fg = if ($fs -lt 0) { [char]'/' } elseif ($fs -gt 0) { [char]'\' } else { [char]'|' };
                $cells.Add([PSCustomObject]@{ X = $fx; Y = $fy; G = $fg; Main = $false });
            }
        }
    }
    return $cells;
}

function Set-SkyCell([int]$x, [int]$y, [char]$ch, [string]$col) {
    if ((Get-BaseCh $x $y) -eq ' ') { Set-AnimCell $x $y $ch $col; }
}
function Set-SkyText([int]$x, [int]$y, [string]$text, [string]$col) {
    for ($i = 0; ($i -lt $text.Length); $i++) { Set-SkyCell ($x + $i) $y $text[$i] $col; }
}

function Render-Sun([int]$tick) {
    if ($script:sunX -lt 0) { return; }
    $sx = $script:sunX;
    $sy = $script:sunY;
    $pulse = ((($tick -shr 2) -band 1) -eq 0);

    Set-SkyText ($sx - 2) ($sy - 1) ".---." $sunMid;
    Set-SkyText ($sx - 3) $sy       "( (O) )" $sunCore;
    Set-SkyText ($sx - 2) ($sy + 1) "'---'" $sunMid;

    if ($pulse) {
        Set-SkyCell $sx       ($sy - 3) $cPipe  $sunRay;
        Set-SkyCell $sx       ($sy - 2) $cPipe  $sunMid;
        Set-SkyCell $sx       ($sy + 2) $cPipe  $sunMid;
        Set-SkyCell $sx       ($sy + 3) $cPipe  $sunRay;
        Set-SkyCell ($sx - 5) $sy       '-'     $sunRay;
        Set-SkyCell ($sx - 4) $sy       '-'     $sunMid;
        Set-SkyCell ($sx + 4) $sy       '-'     $sunMid;
        Set-SkyCell ($sx + 5) $sy       '-'     $sunRay;
        Set-SkyCell ($sx - 4) ($sy - 2) $cBack  $sunRay;
        Set-SkyCell ($sx + 4) ($sy - 2) $cSlash $sunRay;
        Set-SkyCell ($sx - 4) ($sy + 2) $cSlash $sunRay;
        Set-SkyCell ($sx + 4) ($sy + 2) $cBack  $sunRay;
    } else {
        Set-SkyCell $sx       ($sy - 2) ':'     $sunRay;
        Set-SkyCell $sx       ($sy + 2) ':'     $sunRay;
        Set-SkyCell ($sx - 4) $sy       '='     $sunRay;
        Set-SkyCell ($sx + 4) $sy       '='     $sunRay;
        Set-SkyCell ($sx - 3) ($sy - 2) '.'     $sunMid;
        Set-SkyCell ($sx + 3) ($sy - 2) '.'     $sunMid;
        Set-SkyCell ($sx - 3) ($sy + 2) "'"     $sunMid;
        Set-SkyCell ($sx + 3) ($sy + 2) "'"     $sunMid;
        Set-SkyCell ($sx - 5) ($sy - 1) '.'     $sunRay;
        Set-SkyCell ($sx + 5) ($sy - 1) '.'     $sunRay;
        Set-SkyCell ($sx - 5) ($sy + 1) '.'     $sunRay;
        Set-SkyCell ($sx + 5) ($sy + 1) '.'     $sunRay;
    }
}

function Render-Frame([int]$tick) {
    if ($script:growing -and (($script:growScale -le 0) -or $script:instantNow)) { return; }
    $w = $script:w; $h = $script:h;
    $nowMs = $script:clk.ElapsedMilliseconds;
    $wm    = $script:windMul[$script:windLevel];
    $wx    = $script:weatherIdx;

    # ----- time of day -----
    $mode = $script:timeMode;
    if ($mode -eq 0)     { $p = ((($nowMs / [double]$script:cycleMs) + 0.06) % 1.0); }
    elseif ($mode -eq 1) { $p = 0.25; }
    else                 { $p = 0.75; }
    $nightness = Get-Nightness $p;
    $isNight   = ($nightness -gt 0.5);

    # ----- weather state -----
    $ovTarget = if (($wx -eq 1) -or ($wx -eq 3)) { 0.62 } elseif ($wx -eq 2) { 0.40 } else { 0.0 };
    $script:overcast += (($ovTarget - $script:overcast) * 0.04);
    $ov = $script:overcast;
    if (($script:flash -le 0) -and ($wx -eq 3) -and ($rng.NextDouble() -lt 0.006)) {
        $script:flash = 6;
        $script:bolt  = New-Bolt $w $h;
    }
    $flashK = ($script:flash / 6.0);

    # ----- sky colors and per-row background -----
    $sky = Get-Sky $p;
    $grayTop = 66 * (1.0 - (0.6 * $nightness));
    for ($j = 0; ($j -lt 6); $j++) {
        $gv = $grayTop + (8 * ($j % 3));
        $sky[$j] = (($sky[$j] * (1.0 - $ov)) + ($gv * $ov)) + (95.0 * $flashK);
    }
    # the sky gradient now runs all the way down to the grass line (the row the plants stand on);
    # only the grass row and the HUD row below it get a ground colour
    $groundStart = ($h - 2);
    $gSandy = ($sandyTypes -contains $typeOrder[$typeIdx]);
    $snowTarget = if ($wx -eq 2) { 1.0 } else { 0.0 };
    $script:snowCover += (($snowTarget - $script:snowCover) * 0.01);
    $snowK = $script:snowCover;
    $gd = 1.0 - (0.65 * $nightness);
    if ($gSandy) { $grdR = 108; $grdG = 90; $grdB = 58; $soiR = 74; $soiG = 60; $soiB = 40; }
    else         { $grdR = 36;  $grdG = 68; $grdB = 42; $soiR = 42; $soiG = 34; $soiB = 30; }
    $grdR = (($grdR * (1.0 - $snowK)) + (205 * $snowK));
    $grdG = (($grdG * (1.0 - $snowK)) + (212 * $snowK));
    $grdB = (($grdB * (1.0 - $snowK)) + (226 * $snowK));
    $soiR = (($soiR * (1.0 - $snowK)) + (170 * $snowK));
    $soiG = (($soiG * (1.0 - $snowK)) + (178 * $snowK));
    $soiB = (($soiB * (1.0 - $snowK)) + (194 * $snowK));
    $script:hudBg = if ($script:bgOn) { Bg-Esc (($soiR * $gd) + (70 * $flashK)) (($soiG * $gd) + (70 * $flashK)) (($soiB * $gd) + (70 * $flashK)) } else { "" };
    for ($r = 0; ($r -lt ($h - 1)); $r++) {
        if (-not $script:bgOn) { $new = ""; }
        elseif ($r -ge $groundStart) {
            $new = Bg-Esc (($grdR * $gd) + (70 * $flashK)) (($grdG * $gd) + (70 * $flashK)) (($grdB * $gd) + (70 * $flashK));
        } else {
            $f = ($r / [double][Math]::Max(1, ($groundStart - 1)));
            $new = Bg-Esc ($sky[0] + (($sky[3] - $sky[0]) * $f)) ($sky[1] + (($sky[4] - $sky[1]) * $f)) ($sky[2] + (($sky[5] - $sky[2]) * $f));
        }
        $script:rowBg[$r] = $new;
        if ($new -ne $script:rowBgPrev[$r]) { Invalidate-Row $r; $script:rowBgPrev[$r] = $new; }
    }

    [Array]::Copy($script:baseCh,  $script:frameCh,  $script:baseCh.Length);
    [Array]::Copy($script:baseCol, $script:frameCol, $script:baseCol.Length);

    # ----- stars fade in at dusk -----
    if ($nightness -gt 0.02) {
        $lim = [int]($script:stars.Count * $nightness);
        for ($s = 0; ($s -lt $lim); $s++) {
            $st = $script:stars[$s];
            if ((Get-BaseCh $st.X $st.Y) -eq ' ') {
                $twinkle = ((($tick + $st.Phase) -band 7) -lt 5);
                $ch = if ($twinkle) { $st.Ch } else { '.' };
                Set-AnimCell $st.X $st.Y $ch $starCol;
            }
        }
    }

    # ----- sun and moon travel across the sky -----
    $hy = ($h - 7);
    if ($ov -lt 0.55) {
        if ($p -lt 0.5) {
            $u = ($p / 0.5);
            $script:sunX = [int](10 + ($u * ($w - 20)));
            $script:sunY = [int]($hy - ([Math]::Sin([Math]::PI * $u) * ($hy - 4)));
            if ($script:sunY -le ($h - 7)) { Render-Sun $tick; }
        } else {
            $u = (($p - 0.5) / 0.5);
            $mx = [int](10 + ($u * ($w - 20)));
            $my = [int]($hy - ([Math]::Sin([Math]::PI * $u) * ($hy - 4)));
            Set-SkyText ($mx - 3) ($my - 1) " .---." $moonCol;
            Set-SkyText ($mx - 3) $my       "(  (  " $moonCol;
            Set-SkyText ($mx - 3) ($my + 1) " '---'" $moonCol;
        }
    }

    # ----- clouds (extra, darker ones roll in with bad weather) -----
    $showCount = if ($ov -gt 0.2) { $script:clouds.Count } else { 3 };
    $cCol = if ($ov -gt 0.3) { $cloudDark } else { $cloudCol };
    if (($nightness -lt 0.6) -or ($ov -gt 0.2)) {
        for ($c = 0; ($c -lt $showCount); $c++) {
            $cl = $script:clouds[$c];
            if ($windActive) {
                $cl.Acc += (0.25 * $wm);
                if ($cl.Acc -ge 1.0) {
                    $cl.X += [int][Math]::Floor($cl.Acc);
                    $cl.Acc -= [Math]::Floor($cl.Acc);
                    if ($cl.X -ge $w) { $cl.X = (-$cl.Text.Length); }
                }
            }
            for ($i = 0; ($i -lt $cl.Text.Length); $i++) {
                $px = ($cl.X + $i);
                if (($px -ge 0) -and ($px -lt $w) -and ((Get-BaseCh $px $cl.Y) -eq ' ') -and ($cl.Text[$i] -ne ' ')) {
                    Set-AnimCell $px $cl.Y $cl.Text[$i] $cCol;
                }
            }
        }
    }

    # ----- ambient life: birds by day, shooting stars and fireflies by night -----
    if (($nightness -lt 0.25) -and ($ov -lt 0.3) -and ($script:birds.Count -eq 0) -and ($rng.NextDouble() -lt 0.006)) {
        $dir = if ($rng.Next(0, 2) -eq 0) { 1 } else { -1 };
        $script:birds.Add([PSCustomObject]@{
            X = if ($dir -eq 1) { -6.0 } else { [double]($w + 6) };
            Y = [double]$rng.Next(3, [Math]::Max(5, [int]($h * 0.35)));
            VX = ($dir * (0.45 + ($rng.NextDouble() * 0.4)));
            N = $rng.Next(3, 7); Dir = $dir; Ph = $rng.Next(0, 4);
        });
    }
    for ($b = ($script:birds.Count - 1); ($b -ge 0); $b--) {
        $bd = $script:birds[$b];
        $bd.X += ($bd.VX * (0.6 + (0.4 * $wm)));
        if (($bd.X -lt -14) -or ($bd.X -gt ($w + 14))) { $script:birds.RemoveAt($b); continue; }
        for ($m = 0; ($m -lt $bd.N); $m++) {
            $half = [int](($m + 1) / 2);
            $dyy  = if (($m -band 1) -eq 1) { $half } else { (-$half) };
            if ($m -eq 0) { $dyy = 0; $half = 0; }
            $bx = [int]($bd.X - ($bd.Dir * $half * 2));
            $by = [int]([Math]::Round($bd.Y + $dyy + ([Math]::Sin(($nowMs / 600.0) + $m) * 0.4)));
            if ((Get-BaseCh $bx $by) -eq ' ') {
                $g = if ((($tick + $bd.Ph + $m) -band 3) -lt 2) { 'v' } else { '^' };
                Set-AnimCell $bx $by $g $birdCol;
            }
        }
    }

    if (($nightness -gt 0.85) -and ($ov -lt 0.3) -and ($null -eq $script:shoot) -and ($rng.NextDouble() -lt 0.008)) {
        $sd = if ($rng.Next(0, 2) -eq 0) { 1 } else { -1 };
        $script:shoot = [PSCustomObject]@{
            X = [double]$rng.Next(8, ($w - 8)); Y = [double]$rng.Next(1, [Math]::Max(3, [int]($h * 0.3)));
            VX = ($sd * (1.5 + ($rng.NextDouble() * 0.8))); VY = (0.45 + ($rng.NextDouble() * 0.35));
        };
    }
    if ($null -ne $script:shoot) {
        $ss = $script:shoot;
        $ss.X += $ss.VX; $ss.Y += $ss.VY;
        if (($ss.X -lt -4) -or ($ss.X -gt ($w + 4)) -or ($ss.Y -gt ($h * 0.7))) { $script:shoot = $null; }
        else {
            for ($t = 6; ($t -ge 1); $t--) {
                $tx = [int]([Math]::Round($ss.X - ($ss.VX * $t * 0.7))); $ty = [int]([Math]::Round($ss.Y - ($ss.VY * $t * 0.7)));
                if ((Get-BaseCh $tx $ty) -eq ' ') { Set-AnimCell $tx $ty $(if ($t -le 2) { '+' } else { '.' }) $starCol; }
            }
            Set-AnimCell ([int][Math]::Round($ss.X)) ([int][Math]::Round($ss.Y)) '*' $shootCol;
        }
    }

    if (($nightness -gt 0.55) -and ($ov -lt 0.35)) {
        for ($f = 0; ($f -lt $script:flies.Count); $f++) {
            $fy = $script:flies[$f];
            if ($windActive) {
                if ($rng.NextDouble() -lt 0.3) { $fy.VX = ($rng.Next(-1, 2) * 0.5); }
                if ($rng.NextDouble() -lt 0.3) { $fy.VY = ($rng.Next(-1, 2) * 0.3); }
                $fy.X += $fy.VX; $fy.Y += $fy.VY;
                if ($fy.X -lt 2) { $fy.X = 2.0; } elseif ($fy.X -gt ($w - 3)) { $fy.X = [double]($w - 3); }
                if ($fy.Y -lt ($h * 0.45)) { $fy.Y = ($h * 0.45); } elseif ($fy.Y -gt ($h - 5)) { $fy.Y = [double]($h - 5); }
            }
            $fx = [int][Math]::Round($fy.X); $fyy = [int][Math]::Round($fy.Y);
            if ((((($tick + $fy.Ph) -band 7)) -lt 6) -and ((Get-BaseCh $fx $fyy) -eq ' ')) { Set-AnimCell $fx $fyy '*' $flyCol; }
        }
    }

    # ----- water, flowers, vines (original animations) -----
    if ($script:waveRow -ge 0) {
        $wChars = @('~', '-', '~', '_');
        for ($x = $script:waveLeft1; ($x -le $script:waveLeft2); $x++) {
            $ch = $wChars[(($x + $tick) -band 3)];
            $col = if ((($x + $tick) -band 3) -eq 0) { $waterHi } else { $water };
            Set-AnimCell $x $script:waveRow $ch $col;
        }
        for ($x = $script:waveRight1; ($x -le $script:waveRight2); $x++) {
            $ch = $wChars[(($x + $tick + 1) -band 3)];
            $col = if ((($x + $tick) -band 3) -eq 1) { $waterHi } else { $water };
            Set-AnimCell $x $script:waveRow $ch $col;
        }
    }

    for ($f = 0; ($f -lt $script:flowers.Count); $f++) {
        $fl = $script:flowers[$f];
        # Night plants only show at night
        $isNightPlant = $null -ne $fl.Kind -and ($fl.Kind -eq "nightbloom" -or $fl.Kind -eq "moonflower" -or $fl.Kind -eq "lunablossom" -or $fl.Kind -eq "ghostflower" -or $fl.Kind -eq "nightglow" -or $fl.Kind -eq "willowherb" -or $fl.Kind -eq "stargazer" -or $fl.Kind -eq "silverleaf");
        if ($isNightPlant -and ($nightness -le 0.5)) {
            continue;
        }
        $sway = if ($windActive -and ((($tick + $fl.Phase) -band 7) -ge 4)) { 1 } else { 0 };
        $fcol = if ($nightness -gt 0.6) { $flowerNight } else { $fl.Col };
        Set-AnimCell ($fl.X + $sway) $fl.Y $fl.Top $fcol;
        Set-AnimCell $fl.X ($fl.Y + 1) $cPipe $grassDark;
    }

    # ----- ponds: shimmering water -----
    for ($pn = 0; ($pn -lt $script:ponds.Count); $pn++) {
        $pd = $script:ponds[$pn];
        for ($px = $pd.X0; ($px -le $pd.X1); $px++) {
            if ((Get-BaseCh $px $pd.Y) -eq '~') {
                $wk = (($px + $tick) -band 7);
                $wch = if ($wk -lt 2) { '-' } else { '~' };
                $wcol = if ($nightness -gt 0.6) { $waterNight } elseif ($wk -eq 0) { $waterHi } else { $water };
                Set-AnimCell $px $pd.Y $wch $wcol;
            }
        }
    }

    # ----- butterflies and bees over the flower beds (daytime, dry weather) -----
    if (($nightness -lt 0.5) -and ($wx -ne 1) -and ($wx -ne 3) -and ($script:bugs.Count -gt 0)) {
        $gy = ($h - 3);
        for ($bn = 0; ($bn -lt $script:bugs.Count); $bn++) {
            $bug = $script:bugs[$bn];
            if ($rng.NextDouble() -lt 0.22) {
                $bug.VX = (($rng.NextDouble() - 0.5) * 1.4);
                $bug.VY = (($rng.NextDouble() - 0.5) * 0.7);
            }
            $bug.X += $bug.VX;
            $bug.Y += $bug.VY;
            if ($bug.X -lt 2)        { $bug.X = 2;        $bug.VX = [Math]::Abs($bug.VX); }
            if ($bug.X -gt ($w - 3)) { $bug.X = ($w - 3); $bug.VX = (-[Math]::Abs($bug.VX)); }
            if ($bug.Y -lt ($gy - 9)) { $bug.Y = ($gy - 9); $bug.VY = [Math]::Abs($bug.VY); }
            if ($bug.Y -gt ($gy - 1)) { $bug.Y = ($gy - 1); $bug.VY = (-[Math]::Abs($bug.VY)); }
            $bx = [int][Math]::Round($bug.X);
            $bgy = [int][Math]::Round($bug.Y);
            if ((Get-BaseCh $bx $bgy) -eq ' ') {
                $bch = if ($bug.Kind -eq 1) { '.' } elseif ((($tick + $bug.Ph) -band 1) -eq 0) { 'w' } else { 'v' };
                Set-AnimCell $bx $bgy $bch $bug.Col;
            }
        }
    }

    if ($script:vines.Count -gt 0) {
        $key   = $leafOrder[$colorIdx];
        $cMain = if ($typeOrder[$typeIdx] -eq "wisteria") { $wistMain } else { $leafMain[$key] };
        $cDark = if ($typeOrder[$typeIdx] -eq "wisteria") { $wistDark } else { $leafDark[$key] };
        $cHi   = if ($typeOrder[$typeIdx] -eq "wisteria") { $wistHi }   else { $leafHi[$key] };
        for ($v = 0; ($v -lt $script:vines.Count); $v++) {
            $vn = $script:vines[$v];
            $drift = 0;
            if ($windActive) {
                $phase = (($tick + $vn.Phase) -band 15);
                if ($phase -ge 10) { $drift = 1; }
                elseif (($phase -ge 5) -and ($phase -le 7)) { $drift = -1; }
                if (($wm -gt 2) -and ($drift -ne 0)) { $drift *= 2; }
            }
            for ($step = 0; ($step -lt $vn.Len); $step++) {
                $offsetX = if ($step -gt ($vn.Len / 2)) { $drift } else { 0 };
                $ch  = if ($step -eq ($vn.Len - 1)) { $vn.TipCh } elseif (($step -band 1) -eq 0) { $vn.MidCh } else { ':' };
                $col = if ($vn.ColOverride -ne "") { $vn.ColOverride }
                       elseif ($step -eq ($vn.Len - 1)) { $cHi }
                       elseif ($step -lt ($vn.Len / 2)) { $cMain }
                       else { $cDark };
                Set-AnimCell ($vn.X + $offsetX) ($vn.Y + $step) $ch $col;
            }
        }
    }

    # ----- tree particles: petals, leaves, butterflies, fireflies, snow, gulls (original, now wind-scaled) -----
    for ($p2 = 0; ($p2 -lt $script:particles.Count); $p2++) {
        $pt = $script:particles[$p2];
        if ($windActive) {
            $pt.X += ($pt.VX * $wm);
            $pt.Y += ($pt.VY * $wm);
            if (($pt.Kind -eq "butterfly") -or ($pt.Kind -eq "firefly") -or ($pt.Kind -eq "sparkle")) {
                if ($rng.NextDouble() -lt 0.25) { $pt.VX = ($rng.Next(-1, 2) * 0.6); }
                if ($rng.NextDouble() -lt 0.25) { $pt.VY = ($rng.Next(-1, 2) * 0.35); }
                if ($pt.Y -lt 3) { $pt.VY = 0.3; }
                if ($pt.Y -gt ($h - 5)) { $pt.VY = -0.3; }
            }
            if ($pt.X -lt 1) { $pt.X = ($w - 2); }
            if ($pt.X -ge ($w - 1)) { $pt.X = 1; }
            if ($pt.Y -ge ($h - 3)) {
                if (($pt.Kind -eq "snow") -or ($pt.Kind -eq "petal") -or ($pt.Kind -eq "leaf")) {
                    $pt.Y = 2;
                    $pt.X = $rng.Next(2, ($w - 2));
                }
            }
        }
        $ix = [int][Math]::Round($pt.X);
        $iy = [int][Math]::Round($pt.Y);
        if ((Get-BaseCh $ix $iy) -eq ' ') {
            if ($pt.Kind -eq "butterfly") {
                $wing = if ((($tick + $pt.Phase) -band 1) -eq 0) { 'w' } else { 'v' };
                Set-AnimCell $ix $iy $wing $pt.Col;
            } elseif ($pt.Kind -eq "seagull") {
                $flap = if ((($tick + $pt.Phase) -band 3) -lt 2) { 'v' } else { '~' };
                Set-AnimCell $ix $iy $flap $cloudCol;
            } elseif ($pt.Kind -eq "firefly") {
                if ((($tick + $pt.Phase) -band 3) -ne 0) { Set-AnimCell $ix $iy '*' $flyCol; }
            } elseif ($pt.Kind -eq "sparkle") {
                $sp = if ((($tick + $pt.Phase) -band 3) -eq 0) { '+' } elseif ((($tick + $pt.Phase) -band 1) -eq 0) { '*' } else { '.' };
                Set-AnimCell $ix $iy $sp $pt.Col;
            } else {
                Set-AnimCell $ix $iy $pt.Ch $pt.Col;
            }
        }
    }

    # ----- weather: rain / snow / storm -----
    $wTarget = if ($wx -eq 1) { [int](($w * $h) / 50) } elseif ($wx -eq 3) { [int](($w * $h) / 34) } elseif ($wx -eq 2) { [int](($w * $h) / 70) } else { 0 };
    while ($script:wxParts.Count -gt $wTarget) { $script:wxParts.RemoveAt($script:wxParts.Count - 1); }
    while ($script:wxParts.Count -lt $wTarget) {
        $script:wxParts.Add([PSCustomObject]@{ X = $rng.NextDouble() * $w; Y = $rng.NextDouble() * ($h - 3); V = (0.9 + ($rng.NextDouble() * 0.7)); Ph = $rng.NextDouble() * 6.28; });
    }
    if ($wTarget -gt 0) {
        $bch = $script:baseCh; $fch = $script:frameCh; $fco = $script:frameCol;
        $gy = ($h - 3);
        $isSnow = ($wx -eq 2);
        $slant = ($wm * 0.22);
        $rg = if ($slant -gt 0.2) { [char]'\' } else { [char]'|' };
        $sway = ($wm * 0.12);
        $sinT = $nowMs / 700.0;
        for ($i = 0; ($i -lt $script:wxParts.Count); $i++) {
            $d = $script:wxParts[$i];
            if ($isSnow) {
                $d.Y += ($d.V * 0.28);
                $d.X += ($sway + ([Math]::Sin($sinT + $d.Ph) * 0.18));
            } else {
                $d.Y += $d.V;
                $d.X += $slant;
            }
            if ($d.X -ge $w) { $d.X -= $w; } elseif ($d.X -lt 0) { $d.X += $w; }
            $ix = [int]$d.X; $iy = [int]$d.Y;
            if ($iy -ge $gy) {
                if ((-not $isSnow) -and ($ix -lt $w)) {
                    $gi = (($gy * $w) + $ix);
                    if ($bch[$gi] -eq ' ') { $fch[$gi] = [char]'.'; $fco[$gi] = $rainCol; }
                }
                $d.Y = 0.0; $d.X = $rng.NextDouble() * $w;
                continue;
            }
            if (($ix -ge $w) -or ($iy -lt 0)) { continue; }
            $gi = (($iy * $w) + $ix);
            if ($bch[$gi] -eq ' ') {
                if ($isSnow) { $fch[$gi] = $(if ($d.V -gt 1.3) { [char]'*' } else { [char]'.' }); $fco[$gi] = $snowCol; }
                else { $fch[$gi] = $rg; $fco[$gi] = $rainCol; }
            }
        }
    }

    # ----- lightning -----
    if ($script:flash -gt 0) {
        if (($script:flash -ge 3) -and ($null -ne $script:bolt)) {
            foreach ($bc in $script:bolt) {
                if ($bc.Main -or ($script:flash -ge 5)) { Set-AnimCell $bc.X $bc.Y $bc.G $(if ($bc.Main) { $boltCore } else { $boltGlow }); }
            }
        }
        $script:flash--;
    }

    # ----- render only what changed -----
    $maxRow = ($h - 1);
    $sbo = $script:sb;
    [void]$sbo.Clear();
    [void]$sbo.Append((Get-DiffString $maxRow));
    [void]$sbo.Append($reset);

    $tName = $typeOrder[$typeIdx].ToUpper();
    if ($script:showHud) {
        $tLabel = if ($mode -eq 1) { "Day" } elseif ($mode -eq 2) { "Night" } else {
            $nm = if (($p -lt 0.08) -or ($p -ge 0.94)) { "Dawn" } elseif ($p -lt 0.44) { "Day" } elseif ($p -lt 0.58) { "Dusk" } else { "Night" };
            "$nm~"
        };
        $wName = @("clear", "rain", "snow", "storm")[$wx];
        $gName = if ($script:growScale -le 0) { "instant" } else { "$($script:growScale)x" };
        $wName2 = @("off", "light", "breeze", "gale")[$script:windLevel];
        $loopTag = if ($autoLoop) { " | loop" } else { "" };
        $ci = Get-Category $typeIdx;
        $pos = [Array]::IndexOf($catLists[$ci], $typeOrder[$typeIdx]) + 1;
        $info = " $($catNames[$ci]) > $tName $pos/$($catLists[$ci].Count) | $($leafOrder[$colorIdx]) | $tLabel | $wName | wind $wName2 | grow $gName | flora $($script:floraLevel)$loopTag";
        $info = " I=keys |" + $info;
        $keys = "";
        foreach ($hint in @(
            "   M menu  T/P plant  N decorate  A/Z all/no decos  R regrow  C color  D time  E weather  W wind  G growth  F flora  L loop  K bg  H hide  Q quit",
            "   M menu  T/P plant  N decorate  A/Z all/no decos  R regrow  L loop  Q quit",
            "   M menu  N decorate  A/Z decos  Q quit",
            "  M menu  Q quit")) {
            if (($info.Length + $hint.Length) -lt $w) { $keys = $hint; break; }
        }
        if ($info.Length -ge $w) { $info = $info.Substring(0, ($w - 1)); }
        [void]$sbo.Append("$esc[$h;1H$($script:hudBg)$hudHi$info$hudDim$keys$esc[K$reset");
    } else {
        [void]$sbo.Append("$esc[$h;1H$reset$($script:hudBg)$esc[K$reset");
    }
    [Console]::Write($sbo.ToString());
}

function Build-Sky {
    $cloudShapes = @(" .--(  )--. ", " .-(    )-. ", "  .(  ).  ", " .--(     )--. ", "  .-(   )-.  ", " .(      ). ");
    for ($i = 0; ($i -lt 6); $i++) {
        $script:clouds.Add([PSCustomObject]@{
            X    = $rng.Next(3, [Math]::Max(10, ($script:w - 24)));
            Y    = (2 + ($i * 2) - $(if ($i -ge 3) { 1 } else { 0 }));
            Text = $cloudShapes[$i];
            Acc  = 0.0;
        });
    }
    $starCount = [Math]::Min(70, [int](($script:w * $script:h) / 60));
    $sChars = @('*', '.');
    for ($i = 0; ($i -lt $starCount); $i++) {
        $script:stars.Add([PSCustomObject]@{
            X     = $rng.Next(2, ($script:w - 2));
            Y     = $rng.Next(1, [Math]::Max(4, [int]($script:h * 0.5)));
            Ch    = $sChars[$rng.Next(0, $sChars.Count)];
            Phase = $rng.Next(0, 8);
        });
    }
    for ($i = 0; ($i -lt 14); $i++) {
        $script:flies.Add([PSCustomObject]@{
            X  = [double]$rng.Next(3, ($script:w - 3));
            Y  = [double]$rng.Next([int]($script:h * 0.5), ($script:h - 5));
            VX = 0.0; VY = 0.0; Ph = $rng.Next(0, 8);
        });
    }
}

# ---------- plant groups and the browser menu ----------
$catNames = @("Trees", "Fruit", "House plants", "Flowers");
$fruitTypes = @("apple", "orange", "pear", "plum", "lemon", "peach", "almond", "fig");
$houseTypes = @("pothos", "spiderplant", "monstera", "fiddleleaf", "peace lily", "snake plant", "rubber plant", "zz plant", "jade", "aloe");
$flowerTypes = @("daffodil", "iris", "daisy", "marigold", "petunia", "zinnia", "hydrangea", "peony", "violet", "orchid");
$catLists = @(
    @($typeOrder | Where-Object { ($fruitTypes + $houseTypes + $flowerTypes) -notcontains $_ } | Sort-Object),
    @($fruitTypes | Sort-Object),
    @($houseTypes | Sort-Object),
    @($flowerTypes | Sort-Object)
);

function Get-Category([int]$idx) {
    for ($c = 0; $c -lt $catLists.Count; $c++) { if ($catLists[$c] -contains $typeOrder[$idx]) { return $c; } }
    return 0;
}

# next/previous plant inside the current group
function Step-Plant([int]$step) {
    $list = $catLists[(Get-Category $script:typeIdx)];
    $i = [Array]::IndexOf($list, $typeOrder[$script:typeIdx]);
    $i = ($i + $step + $list.Count) % $list.Count;
    $script:typeIdx = [Array]::IndexOf($typeOrder, $list[$i]);
}

function Select-Category([int]$c) {
    $script:typeIdx = [Array]::IndexOf($typeOrder, $catLists[$c][0]);
}

# full-screen browser: Left/Right/Up/Down move, Tab or 1-4 switch group, Enter grows, Esc goes back
function Show-Menu {
    $cat = Get-Category $script:typeIdx;
    $sel = [Array]::IndexOf($catLists[$cat], $typeOrder[$script:typeIdx]);
    $redraw = $true;
    $lastSize = "";
    while ($true) {
        $win = $Host.UI.RawUI.WindowSize;
        $size = "$($win.Width)x$($win.Height)";
        if ($size -ne $lastSize) { $lastSize = $size; $redraw = $true; }
        $list = $catLists[$cat];
        $cols = [int][Math]::Max(1, [Math]::Min(4, [Math]::Floor(($win.Width - 2) / 20)));
        $rows = [int][Math]::Ceiling($list.Count / [double]$cols);
        if ($redraw) {
            $out = "$reset$esc[2J$esc[1;3H$($grass)MY GARDEN$reset$esc[3;3H";
            for ($c = 0; $c -lt $catNames.Count; $c++) {
                $label = "$($c + 1) $($catNames[$c])";
                if ($c -eq $cat) { $out += "$esc[7m$grass $label $reset "; } else { $out += "$hudDim $label $reset "; }
            }
            for ($i = 0; $i -lt $list.Count; $i++) {
                $row = 5 + [int][Math]::Floor($i / $cols);
                $col = 3 + (($i % $cols) * 20);
                $name = (" " + $list[$i]).PadRight(18);
                if ($i -eq $sel) { $out += "$esc[$row;$($col)H$esc[7m$flowerYel$name$reset"; }
                else { $out += "$esc[$row;$($col)H$hudHi$name$reset"; }
            }
            $out += "$esc[$($win.Height);3H$($hudDim)arrows move  Tab/1-4 group  Enter grow  Esc back$reset";
            [Console]::Write($out);
            $redraw = $false;
        }
        if (-not [Console]::KeyAvailable) { Start-Sleep -Milliseconds 40; continue; }
        $key = [string][Console]::ReadKey($true).Key;
        $redraw = $true;
        if ($key -match '^(D|NumPad)([1-4])$') { $cat = [int]$Matches[2] - 1; $sel = 0; continue; }
        if (($key -eq 'Escape') -or ($key -eq 'M') -or ($key -eq 'Q')) { $script:instantOnce = $true; break; }
        if ($key -eq 'Enter') { $script:typeIdx = [Array]::IndexOf($typeOrder, $list[$sel]); break; }
        switch ($key) {
            'Tab'        { $cat = ($cat + 1) % $catNames.Count; $sel = 0; }
            'LeftArrow'  { $sel = ($sel - 1 + $list.Count) % $list.Count; }
            'RightArrow' { $sel = ($sel + 1) % $list.Count; }
            'UpArrow'    { if ($sel -ge $cols) { $sel -= $cols; } }
            'DownArrow'  { if (($sel + $cols) -lt $list.Count) { $sel += $cols; } }
        }
    }
    $script:prevCh = $null;   # forces a full repaint of the garden
    return "regrow";
}

# ---------- input (shared by the main loop and the in-growth abort check) ----------
function Process-Key($k) {
    switch ($k.Key) {
        'Q'      { return "quit"; }
        'Escape' { return "quit"; }
        'R'      { return "regrow"; }
        'T'      { Step-Plant 1; return "regrow"; }
        'P'      { Step-Plant -1; return "regrow"; }
        'RightArrow' { Step-Plant 1; return "regrow"; }
        'LeftArrow'  { Step-Plant -1; return "regrow"; }
        'M'      { return (Show-Menu); }
        'I'      { return (Show-Help); }
        'F1'     { return (Show-Help); }
        'N'      { if ((Get-Category $script:typeIdx) -le 1) { return (Show-Decor); } return "none"; }
        { @("A", "Z") -contains $_ } {
            if ((Get-Category $script:typeIdx) -gt 1) { return "none"; }
            foreach ($n in @(Get-DecoList $typeOrder[$script:typeIdx])) { $script:deco[$n] = ([string]$k.Key -eq "A"); }
            return (Update-Same);
        }
        { [string]$_ -match '^(D|NumPad)[1-4]$' } { Select-Category ([int][string]([string]$k.Key)[-1].ToString() - 1); return "regrow"; }
        'X'      { $script:typeIdx = $rng.Next(0, $typeOrder.Count); return "regrow"; }
        'C'      { $script:colorIdx = Next-Idx $script:colorIdx $leafOrder.Count; return "regrow"; }
        'D'      { $script:timeMode = (($script:timeMode + 1) % 3); return "none"; }
        'E'      { $script:weatherIdx = (($script:weatherIdx + 1) % 4); return "none"; }
        'W'      { $script:windLevel = (($script:windLevel + 1) % 4); $script:windActive = ($script:windLevel -gt 0); return "none"; }
        'G'      {
            $gi = [Array]::IndexOf($script:growLevels, $script:growScale);
            $script:growScale = $script:growLevels[((($gi + 1) % $script:growLevels.Count))];
            return "none";
        }
        'F'      {
            $fi = [Array]::IndexOf($floraLevels, $script:floraLevel);
            $script:floraLevel = $floraLevels[((($fi + 1) % $floraLevels.Count))];
            $script:instantOnce = $true;
            return "regrow";
        }
        'K'      { $script:bgOn = -not $script:bgOn; return "none"; }
        'H'      { $script:showHud = -not $script:showHud; return "none"; }
        'L'      { $script:autoLoop = -not $script:autoLoop; $script:loopDeadline = ($script:clk.ElapsedMilliseconds + 30000); return "none"; }
    }
    return "none";
}

# Called all through tree growth. Harmless keys (wind, weather, HUD...) apply instantly and growth carries on;
# keys that change the tree abort growth cleanly and are re-run by the main loop (no more half-grown trees).
function Test-Abort {
    if ($script:pending -ne "") { return $true; }
    while ([Console]::KeyAvailable) {
        $k = [Console]::ReadKey($true);
        $act = Process-Key $k;
        if ($act -ne "none") { $script:pending = $act; return $true; }
    }
    return $false;
}

function Grow-Delay([int]$ms) {
    if (($script:growScale -le 0) -or $script:instantNow) { return; }
    Start-Sleep -Milliseconds ([Math]::Max(1, [int]($ms / $script:growScale)));
}

function Draw-TrunkSegment([int]$x, [int]$y, [int]$thick, [int]$stepX) {
    if ($thick -ge 5) {
        Set-BaseCell ($x - 3) $y '('    $barkDark;
        Set-BaseCell ($x - 2) $y $cPipe  $bark;
        Set-BaseCell ($x - 1) $y $cPipe  $wood;
        Set-BaseCell $x       $y $cPipe  $woodHi;
        Set-BaseCell ($x + 1) $y $cPipe  $wood;
        Set-BaseCell ($x + 2) $y $cPipe  $bark;
        Set-BaseCell ($x + 3) $y ')'    $barkDark;
    } elseif ($thick -eq 4) {
        Set-BaseCell ($x - 2) $y '('    $barkDark;
        Set-BaseCell ($x - 1) $y $cPipe  $wood;
        Set-BaseCell $x       $y $cPipe  $woodHi;
        Set-BaseCell ($x + 1) $y $cPipe  $bark;
        Set-BaseCell ($x + 2) $y ')'    $barkDark;
    } elseif ($thick -eq 3) {
        Set-BaseCell ($x - 1) $y $cPipe $bark;
        Set-BaseCell $x       $y $cPipe $woodHi;
        Set-BaseCell ($x + 1) $y $cPipe $bark;
    } elseif ($thick -eq 2) {
        $c1 = if ($stepX -lt 0) { $cBack } elseif ($stepX -gt 0) { $cSlash } else { $cPipe };
        Set-BaseCell $x       $y $c1 $bark;
        Set-BaseCell ($x + 1) $y $c1 $wood;
    } else {
        $c1 = if ($stepX -lt 0) { $cBack } elseif ($stepX -gt 0) { $cSlash } else { $cPipe };
        Set-BaseCell $x $y $c1 $wood;
    }
}

function Draw-CustomTrunk([int]$x, [int]$y, [int]$thick, [int]$stepX, [string]$cEdge, [string]$cMid, [string]$cCore) {
    if ($thick -ge 4) {
        Set-BaseCell ($x - 2) $y '('    $cEdge;
        Set-BaseCell ($x - 1) $y $cPipe  $cMid;
        Set-BaseCell $x       $y $cPipe  $cCore;
        Set-BaseCell ($x + 1) $y $cPipe  $cMid;
        Set-BaseCell ($x + 2) $y ')'    $cEdge;
    } elseif ($thick -eq 3) {
        Set-BaseCell ($x - 1) $y $cPipe $cEdge;
        Set-BaseCell $x       $y $cPipe $cCore;
        Set-BaseCell ($x + 1) $y $cPipe $cMid;
    } elseif ($thick -eq 2) {
        $c1 = if ($stepX -lt 0) { $cBack } elseif ($stepX -gt 0) { $cSlash } else { $cPipe };
        Set-BaseCell $x       $y $c1 $cEdge;
        Set-BaseCell ($x + 1) $y $c1 $cCore;
    } else {
        $c1 = if ($stepX -lt 0) { $cBack } elseif ($stepX -gt 0) { $cSlash } else { $cPipe };
        Set-BaseCell $x $y $c1 $cMid;
    }
}

function Draw-LeafCluster([int]$cx, [int]$cy, [int]$rx, [int]$ry, [bool]$flatBottom, [string]$cMain, [string]$cDark, [string]$cHi) {
    $yMin = (-$ry);
    $yMax = if ($flatBottom) { 0 } else { $ry };
    for ($dy = $yMin; ($dy -le $yMax); $dy++) {
        for ($dx = (-$rx); ($dx -le $rx); $dx++) {
            $nx = ($dx / [double][Math]::Max(1, $rx));
            $ny = ($dy / [double][Math]::Max(1, $ry));
            $dist = (($nx * $nx) + ($ny * $ny));
            if ($dist -le 1.05) {
                $edgeKeep = if ($dist -gt 0.78) { 0.74 } else { 0.96 };
                if ($rng.NextDouble() -lt $edgeKeep) {
                    $ch  = $leaves[$rng.Next(0, $leaves.Count)];
                    $col = if (($dy -eq $yMin) -and ($dist -lt 0.65)) { $cHi }
                           elseif (($dy -ge 0) -or ($dist -gt 0.72)) { $cDark }
                           else { $cMain };
                    Set-BaseCell ($cx + $dx) ($cy + $dy) $ch $col;
                }
            }
        }
    }
}

function Populate-Meadow([int]$cx, [int]$by, [int]$gw) {
    $gStart = ($cx - [int]($gw / 2));
    for ($i = 0; ($i -lt $gw); $i++) {
        $ch  = if (($i -band 3) -eq 0) { '"' } elseif (($i -band 1) -eq 0) { '~' } else { '_' };
        $col = if (($i -band 2) -eq 0) { $grass } else { $grassDark };
        Set-BaseCell ($gStart + $i) ($by + 1) $ch $col;
    }

    Set-BaseText ($cx - [int]($gw * 0.35)) $by "._." $stone;
    Set-BaseText ($cx + [int]($gw * 0.33)) $by "(o)" $stoneDark;
    Set-BaseText ($cx + [int]($gw * 0.23)) $by "o"   $flowerRed;
    Set-BaseText ($cx - [int]($gw * 0.21)) $by ".o." $flowerYel;

    $fCols = @($flowerRed, $flowerYel, $flowerPur);
    $fTops = @('*', '@', 'o');
    for ($i = 0; ($i -lt 7); $i++) {
        $offset = $rng.Next((-[int]($gw * 0.44)), [int]($gw * 0.44));
        if ([Math]::Abs($offset) -gt 7) {
            $script:flowers.Add([PSCustomObject]@{
                X     = ($cx + $offset);
                Y     = ($by - 1);
                Top   = $fTops[$rng.Next(0, $fTops.Count)];
                Col   = $fCols[$rng.Next(0, $fCols.Count)];
                Phase = $rng.Next(0, 8);
            });
        }
    }
}

function Populate-Savanna([int]$cx, [int]$by, [int]$gw) {
    $gStart = ($cx - [int]($gw / 2));
    for ($i = 0; ($i -lt $gw); $i++) {
        $ch  = if (($i -band 2) -eq 0) { '"' } else { '_' };
        $col = if (($i -band 3) -eq 0) { $sand } else { $sandDark };
        Set-BaseCell ($gStart + $i) ($by + 1) $ch $col;
    }
    Set-BaseText ($cx - [int]($gw * 0.34)) $by "(___)" $stone;
    Set-BaseText ($cx + [int]($gw * 0.30)) $by "(o_)"  $stoneDark;
}


# =====================================================================
# FLORA: full-width ground, flowers, plants and a pond with water plants
# =====================================================================

function Add-C($list, [int]$dx, [int]$dy, $ch, $col) {
    [void]$list.Add(@($dx, $dy, [string]$ch, [string]$col));
}

# Builds one plant as a list of (dx, dy, char, colour) cells (dy 0 = the row the plants stand on, negative = up).
# Blank cells reserve space. Head = a flower head that sways in the wind (drawn by the per-frame overlay).
function New-PlantCells([string]$kind) {
    $cells = New-Object -TypeName 'System.Collections.Generic.List[object]';
    $head  = $null;
    $bc    = $bloomCols[$rng.Next(0, $bloomCols.Count)];
    switch ($kind) {
        "bloom" {
            $hh = $rng.Next(1, 4);
            $tops = @('*', '@', 'o');
            $head = [PSCustomObject]@{ Dx = 0; Dy = (-$hh); Ch = $tops[$rng.Next(0, 3)]; Col = $bc };
            for ($i = 0; ($i -lt ($hh - 1)); $i++) { Add-C $cells 0 (-$i) '|' $grassDark; }
            if ($hh -ge 2) { Add-C $cells (1 - (2 * $rng.Next(0, 2))) 0 $(if ($rng.Next(0, 2) -eq 0) { '/' } else { '\' }) $grass; }
        }
        "tulip" {
            $tc = @($flowerRed, $flowerPink, $flowerOrg, $flowerYel, $flowerMag);
            $head = [PSCustomObject]@{ Dx = 0; Dy = -2; Ch = 'Y'; Col = $tc[$rng.Next(0, $tc.Count)] };
            Add-C $cells 0 0 '|' $grassDark;
            Add-C $cells -1 0 '/' $grass;
            Add-C $cells 1 0 '\' $grass;
        }
        "poppy" {
            $head = [PSCustomObject]@{ Dx = 0; Dy = -2; Ch = '*'; Col = $flowerRed };
            Add-C $cells 0 0 '|' $grassDark;
            Add-C $cells 1 0 '\' $grass;
        }
        "bluebell" {
            $head = [PSCustomObject]@{ Dx = 0; Dy = -3; Ch = 'n'; Col = $flowerBlue };
            Add-C $cells 0 0 '|' $grassDark;
            Add-C $cells 0 -1 '|' $grassDark;
            Add-C $cells 1 -2 'n' $flowerBlue;
            Add-C $cells -1 0 '/' $grass;
        }
        "lavender" {
            $hs = @(3, 4, 3);
            for ($s = 0; ($s -lt 3); $s++) {
                $dx = ($s - 1);
                $hgt = ($hs[$s] + $rng.Next(0, 2));
                Add-C $cells $dx 0 '|' $grassDark;
                for ($i = 1; ($i -lt $hgt); $i++) {
                    $lc = if (($i -band 1) -eq 0) { $lavCol } else { $lavLight };
                    $lch = if ($i -eq ($hgt - 1)) { ';' } else { '!' };
                    Add-C $cells $dx (-$i) $lch $lc;
                }
            }
        }
        "sunflower" {
            for ($i = 0; ($i -le 3); $i++) { Add-C $cells 0 (-$i) '|' $grassDark; }
            Add-C $cells -1 -1 '/' $grass;
            Add-C $cells 1 -2 '\' $grass;
            Add-C $cells -1 -4 '(' $sunflY;
            Add-C $cells 0 -4 '@' $sunflC;
            Add-C $cells 1 -4 ')' $sunflY;
            Add-C $cells -1 -5 '\' $sunflY;
            Add-C $cells 0 -5 '|' $sunflY;
            Add-C $cells 1 -5 '/' $sunflY;
        }
        "rose" {
            $c1 = $bloomCols[$rng.Next(0, $bloomCols.Count)];
            $c2 = $bloomCols[$rng.Next(0, $bloomCols.Count)];
            Add-C $cells -2 0 '(' $grassDark;
            Add-C $cells -1 0 '#' $grass;
            Add-C $cells 0 0 '&' $grassDark;
            Add-C $cells 1 0 '#' $grass;
            Add-C $cells 2 0 ')' $grassDark;
            Add-C $cells -1 -1 'o' $c1;
            Add-C $cells 0 -1 '&' $grass;
            Add-C $cells 1 -1 '@' $c2;
        }
        "fern" {
            Add-C $cells -2 -1 '\' $fernCol;
            Add-C $cells 0 -1 '|' $fernCol;
            Add-C $cells 2 -1 '/' $fernCol;
            Add-C $cells -1 0 '\' $fernDark;
            Add-C $cells 0 0 '|' $fernDark;
            Add-C $cells 1 0 '/' $fernDark;
        }
        "mushroom" {
            Add-C $cells 0 0 '|' $shroomStem;
            Add-C $cells -1 -1 '(' $shroomCap;
            Add-C $cells 0 -1 '@' $shroomStem;
            Add-C $cells 1 -1 ')' $shroomCap;
        }
        "tallgrass" {
            for ($dx = -1; ($dx -le 1); $dx++) {
                $hgt = $rng.Next(1, 4);
                $gc = if ($rng.Next(0, 2) -eq 0) { $grass } else { $grassDark };
                for ($i = 0; ($i -lt $hgt); $i++) {
                    $gch = if ($i -eq ($hgt - 1)) { if ($dx -lt 0) { '/' } elseif ($dx -gt 0) { '\' } else { '|' } } else { '|' };
                    Add-C $cells $dx (-$i) $gch $gc;
                }
            }
        }
        "cactus" {
            for ($i = 0; ($i -le 3); $i++) { Add-C $cells 0 (-$i) '|' $cactusCol; }
            Add-C $cells -1 -2 '(' $cactusDark;
            Add-C $cells 1 -1 ')' $cactusDark;
            if ($rng.Next(0, 2) -eq 0) { Add-C $cells 0 -4 '*' $flowerPink; }
        }
        "agave" {
            Add-C $cells -2 -1 '\' $agaveCol;
            Add-C $cells 0 -1 '|' $agaveCol;
            Add-C $cells 2 -1 '/' $agaveCol;
            Add-C $cells -1 0 '\' $cactusDark;
            Add-C $cells 0 0 '|' $cactusDark;
            Add-C $cells 1 0 '/' $cactusDark;
        }
        "shrub" {
            Add-C $cells -1 0 ',' $dryCol;
            Add-C $cells 0 0 ';' $dryCol;
            Add-C $cells 1 0 ',' $dryCol;
            Add-C $cells 0 -1 '"' $sandDark;
        }
        "desertflower" {
            $dc = @($flowerOrg, $flowerPink, $flowerYel);
            $head = [PSCustomObject]@{ Dx = 0; Dy = -2; Ch = '*'; Col = $dc[$rng.Next(0, 3)] };
            Add-C $cells 0 0 '|' $cactusDark;
            Add-C $cells 1 0 '\' $cactusCol;
        }
        "stones" {
            Add-C $cells 0 0 'o' $stone;
            Add-C $cells 1 0 '.' $stoneDark;
        }
        "reed" {
            $hgt = $rng.Next(2, 5);
            for ($i = 0; ($i -lt ($hgt - 1)); $i++) { Add-C $cells 0 (-$i) '|' $reedCol; }
            $head = [PSCustomObject]@{ Dx = 0; Dy = (-$hgt); Ch = $(if ($rng.Next(0, 3) -eq 0) { '/' } else { '8' }); Col = $(if ($rng.Next(0, 3) -eq 0) { $reedCol } else { $cattailCol }) };
        }
        # ---- night plants (open / brighten at night, close or fade by day) ----
        "nightbloom" {
            $head = [PSCustomObject]@{ Dx = 0; Dy = -2; Ch = '*'; Col = $nightBloom; Kind = "nightbloom" };
            Add-C $cells 0 0 '|' $grassDark;
            Add-C $cells 1 0 '\' $grassDark;
        }
        "moonflower" {
            $head = [PSCustomObject]@{ Dx = 0; Dy = -3; Ch = '@'; Col = $nightGlow; Kind = "moonflower" };
            Add-C $cells 0 0 '|' $grassDark;
            Add-C $cells -1 0 '/' $grassDark;
            Add-C $cells 1 0 '\' $grassDark;
        }
        "lunablossom" {
            $head = [PSCustomObject]@{ Dx = 0; Dy = -2; Ch = 'o'; Col = $nightBloom; Kind = "lunablossom" };
            Add-C $cells 0 0 '|' $grassDark;
            Add-C $cells -1 0 '(' $grassDark;
            Add-C $cells 1 0 ')' $grassDark;
        }
        "ghostflower" {
            $head = [PSCustomObject]@{ Dx = 0; Dy = -2; Ch = '.'; Col = $nightGlow; Kind = "ghostflower" };
            Add-C $cells 0 0 '|' $grassDark;
        }
        "nightglow" {
            $head = [PSCustomObject]@{ Dx = 0; Dy = -3; Ch = '*'; Col = $nightGlow; Kind = "nightglow" };
            Add-C $cells 0 0 '|' $grassDark;
            Add-C $cells 0 -1 '|' $grassDark;
            Add-C $cells 1 -2 '*' $nightBloom;
            Add-C $cells -1 -2 '*' $nightBloom;
        }
        "willowherb" {
            $hgt = $rng.Next(3, 5);
            for ($i = 0; ($i -lt $hgt); $i++) { Add-C $cells 0 (-$i) '|' $grassDark; }
            $head = [PSCustomObject]@{ Dx = 0; Dy = (-$hgt); Ch = '+'; Col = $nightBloom; Kind = "willowherb" };
        }
        "silverleaf" {
            $head = [PSCustomObject]@{ Dx = 0; Dy = -1; Ch = '"'; Col = $lavLight; Kind = "silverleaf" };
            Add-C $cells -1 0 ',' $lavLight;
            Add-C $cells 0 0 '|' $lavCol;
            Add-C $cells 1 0 ',' $lavLight;
        }
        "stargazer" {
            $head = [PSCustomObject]@{ Dx = 0; Dy = -3; Ch = '@'; Col = $nightGlow; Kind = "stargazer" };
            Add-C $cells 0 0 '|' $grassDark;
            Add-C $cells -1 0 '/' $grassDark;
            Add-C $cells 1 0 '\' $grassDark;
            Add-C $cells -1 -1 '.' $nightBloom;
            Add-C $cells 1 -1 '.' $nightBloom;
        }
        # ---- desert day-bloomers ----
        "suncup" {
            $dc = @($flowerOrg, $flowerYel, $flowerPink);
            $head = [PSCustomObject]@{ Dx = 0; Dy = -2; Ch = '*'; Col = $dc[$rng.Next(0, 3)] };
            Add-C $cells 0 0 '|' $cactusDark;
            Add-C $cells 1 0 '\' $cactusCol;
        }
        "sandbloom" {
            $head = [PSCustomObject]@{ Dx = 0; Dy = -1; Ch = 'o'; Col = $flowerPink };
            Add-C $cells 0 0 ',' $dryCol;
            Add-C $cells 1 0 '.' $stoneDark;
        }
        "dunecactus" {
            for ($i = 0; ($i -le 2); $i++) { Add-C $cells 0 (-$i) '|' $cactusCol; }
            Add-C $cells -1 -1 '(' $cactusDark;
            Add-C $cells 1 -1 ')' $cactusDark;
            if ($rng.Next(0, 2) -eq 0) { Add-C $cells 0 -3 '*' $flowerPink; }
        }
        # ---- water plants (pond rims and floating pads) ----
        "cattail" {
            $hgt = $rng.Next(3, 6);
            for ($i = 0; ($i -lt $hgt); $i++) { Add-C $cells 0 (-$i) '|' $reedCol; }
            $head = [PSCustomObject]@{ Dx = 0; Dy = (-$hgt); Ch = 'T'; Col = $cattailCol };
            Add-C $cells -1 0 '[' $cattailCol;
            Add-C $cells 1 0 ']' $cattailCol;
        }
        "lotus" {
            $head = [PSCustomObject]@{ Dx = 0; Dy = -1; Ch = '@'; Col = $flowerPink };
            Add-C $cells -1 0 '(' $padDark;
            Add-C $cells 0 0 '_' $padCol;
            Add-C $cells 1 0 ')' $padDark;
        }
        "daffodil" {
            $head = [PSCustomObject]@{ Dx = 0; Dy = -2; Ch = 'Y'; Col = $flowerYel; Kind = "daffodil" };
            Add-C $cells 0 0 '|' $grassDark;
            Add-C $cells -2 -2 '(' $flowerOrg;
            Add-C $cells -1 -2 ')' $flowerOrg;
            Add-C $cells 1 -2 '(' $flowerOrg;
            Add-C $cells 2 -2 ')' $flowerOrg;
            Add-C $cells -1 -1 '(' $flowerOrg;
            Add-C $cells 1 -1 ')' $flowerOrg;
            Add-C $cells 0 -1 '@' $flowerOrg;
        }
        "iris" {
            $head = [PSCustomObject]@{ Dx = 0; Dy = -3; Ch = '|'; Col = $flowerPur; Kind = "iris" };
            Add-C $cells 0 0 '|' $grassDark;
            Add-C $cells -2 -1 '(' $flowerPur;
            Add-C $cells -1 -1 ')' $flowerPur;
            Add-C $cells 1 -1 '(' $flowerPur;
            Add-C $cells 2 -1 ')' $flowerPur;
            Add-C $cells -1 -3 '/' $flowerPur;
            Add-C $cells 1 -3 '\' $flowerPur;
        }
        "daisy" {
            $head = [PSCustomObject]@{ Dx = 0; Dy = -2; Ch = '@'; Col = $flowerOrg; Kind = "daisy" };
            Add-C $cells 0 0 '|' $grassDark;
            Add-C $cells -2 -2 '"' $flowerWhite;
            Add-C $cells -1 -3 '"' $flowerWhite;
            Add-C $cells 0 -3 '"' $flowerWhite;
            Add-C $cells 1 -3 '"' $flowerWhite;
            Add-C $cells 2 -2 '"' $flowerWhite;
            Add-C $cells 2 -1 '"' $flowerWhite;
            Add-C $cells 1 0 '"' $flowerWhite;
            Add-C $cells 0 1 '"' $flowerWhite;
            Add-C $cells -1 0 '"' $flowerWhite;
            Add-C $cells -2 -1 '"' $flowerWhite;
            Add-C $cells -1 -2 '.' $flowerOrg;
            Add-C $cells 1 -2 '.' $flowerOrg;
        }
        "marigold" {
            $head = [PSCustomObject]@{ Dx = 0; Dy = -1; Ch = '&'; Col = $flowerYel; Kind = "marigold" };
            Add-C $cells 0 0 '|' $grassDark;
            Add-C $cells -2 -2 'o' $flowerOrg;
            Add-C $cells -1 -3 'o' $flowerOrg;
            Add-C $cells 0 -3 'o' $flowerOrg;
            Add-C $cells 1 -3 'o' $flowerOrg;
            Add-C $cells 2 -2 'o' $flowerOrg;
            Add-C $cells 2 -1 'o' $flowerOrg;
            Add-C $cells 1 0 'o' $flowerOrg;
            Add-C $cells 0 1 'o' $flowerOrg;
            Add-C $cells -1 0 'o' $flowerOrg;
            Add-C $cells -2 -1 'o' $flowerOrg;
            Add-C $cells -1 -1 '@' $flowerYel;
            Add-C $cells 1 -1 '@' $flowerYel;
        }
        "petunia" {
            $head = [PSCustomObject]@{ Dx = 0; Dy = -2; Ch = '@'; Col = $flowerMag; Kind = "petunia" };
            Add-C $cells 0 0 '|' $grassDark;
            Add-C $cells -2 -2 '(' $flowerMag;
            Add-C $cells 2 -2 ')' $flowerMag;
            Add-C $cells -1 -1 '/' $flowerMag;
            Add-C $cells 1 -1 '\' $flowerMag;
            Add-C $cells 0 -1 '@' $flowerMag;
            Add-C $cells -1 0 'o' $flowerPur;
            Add-C $cells 1 0 'o' $flowerPur;
        }
        "zinnia" {
            $head = [PSCustomObject]@{ Dx = 0; Dy = -3; Ch = '&'; Col = $flowerRed; Kind = "zinnia" };
            Add-C $cells 0 0 '|' $grassDark;
            Add-C $cells -2 -2 'o' $flowerPink;
            Add-C $cells 2 -2 'o' $flowerPink;
            Add-C $cells -2 0 'o' $flowerPink;
            Add-C $cells 2 0 'o' $flowerPink;
            Add-C $cells -1 -3 '.' $flowerRed;
            Add-C $cells 0 -3 '.' $flowerRed;
            Add-C $cells 1 -3 '.' $flowerRed;
            Add-C $cells -1 1 '.' $flowerRed;
            Add-C $cells 0 1 '.' $flowerRed;
            Add-C $cells 1 1 '.' $flowerRed;
            Add-C $cells -1 -1 '@' $flowerRed;
            Add-C $cells 1 -1 '@' $flowerRed;
        }
        "hydrangea" {
            $head = [PSCustomObject]@{ Dx = 0; Dy = -2; Ch = '&'; Col = $flowerPur; Kind = "hydrangea" };
            Add-C $cells 0 0 '|' $grassDark;
            Add-C $cells -2 -2 '.' $flowerBlue;
            Add-C $cells -1 -2 '.' $flowerBlue;
            Add-C $cells 0 -2 '.' $flowerBlue;
            Add-C $cells 1 -2 '.' $flowerBlue;
            Add-C $cells 2 -2 '.' $flowerBlue;
            Add-C $cells -2 -1 '.' $flowerBlue;
            Add-C $cells -1 -1 '.' $flowerBlue;
            Add-C $cells 1 -1 '.' $flowerBlue;
            Add-C $cells 2 -1 '.' $flowerBlue;
            Add-C $cells -2 0 '.' $flowerBlue;
            Add-C $cells -1 0 '.' $flowerBlue;
            Add-C $cells 1 0 '.' $flowerBlue;
            Add-C $cells 2 0 '.' $flowerBlue;
            Add-C $cells -1 1 '.' $flowerBlue;
            Add-C $cells 0 1 '.' $flowerBlue;
            Add-C $cells 1 1 '.' $flowerBlue;
            Add-C $cells -1 -2 '@' $flowerPur;
            Add-C $cells 1 -2 '@' $flowerPur;
        }
        "peony" {
            $head = [PSCustomObject]@{ Dx = 0; Dy = -1; Ch = '&'; Col = $flowerMag; Kind = "peony" };
            Add-C $cells 0 0 '|' $grassDark;
            Add-C $cells -3 -1 'o' $flowerPink;
            Add-C $cells -2 -2 'o' $flowerPink;
            Add-C $cells -1 -3 'o' $flowerPink;
            Add-C $cells 0 -3 'o' $flowerPink;
            Add-C $cells 1 -3 'o' $flowerPink;
            Add-C $cells 2 -2 'o' $flowerPink;
            Add-C $cells 3 -1 'o' $flowerPink;
            Add-C $cells -3 0 'o' $flowerPink;
            Add-C $cells -2 0 'o' $flowerPink;
            Add-C $cells 2 0 'o' $flowerPink;
            Add-C $cells 3 0 'o' $flowerPink;
            Add-C $cells -2 1 'o' $flowerPink;
            Add-C $cells -1 2 'o' $flowerPink;
            Add-C $cells 0 2 'o' $flowerPink;
            Add-C $cells 1 2 'o' $flowerPink;
            Add-C $cells 2 1 'o' $flowerPink;
            Add-C $cells -1 -1 '@' $flowerMag;
            Add-C $cells 1 -1 '@' $flowerMag;
        }
        "violet" {
            $head = [PSCustomObject]@{ Dx = 0; Dy = -2; Ch = '@'; Col = $flowerPur; Kind = "violet" };
            Add-C $cells 0 0 '|' $grassDark;
            Add-C $cells -1 -1 '(' $flowerPur;
            Add-C $cells 1 -1 ')' $flowerPur;
            Add-C $cells 0 -2 '@' $flowerPur;
            Add-C $cells 0 0 '&' $flowerPur;
            Add-C $cells -1 0 '.' $flowerDark;
            Add-C $cells 1 0 '.' $flowerDark;
        }
        "orchid" {
            $head = [PSCustomObject]@{ Dx = 0; Dy = -2; Ch = '@'; Col = $flowerOrg; Kind = "orchid" };
            Add-C $cells 0 0 '|' $grassDark;
            Add-C $cells -2 -1 '(' $flowerMag;
            Add-C $cells 2 -1 ')' $flowerMag;
            Add-C $cells -1 -2 '/' $flowerMag;
            Add-C $cells 1 -2 '\' $flowerMag;
            Add-C $cells 0 -2 '@' $flowerOrg;
            Add-C $cells 0 -1 'Y' $flowerPur;
            Add-C $cells -1 0 'o' $flowerMag;
            Add-C $cells 1 0 'o' $flowerMag;
        }
    }
    if ($null -ne $head) {
        Add-C $cells $head.Dx $head.Dy ' ' "";
        Add-C $cells $head.Dx ($head.Dy + 1) ' ' "";
    }
    return [PSCustomObject]@{ Cells = $cells; Head = $head };
}

function Test-Cells($cells, [int]$x, [int]$y) {
    foreach ($c in $cells) {
        $cx2 = ($x + $c[0]); $cy2 = ($y + $c[1]);
        if (($cx2 -lt 1) -or ($cx2 -ge ($script:w - 1)) -or ($cy2 -lt 3) -or ($cy2 -ge ($script:h - 2))) { return $false; }
        if ((Get-BaseCh $cx2 $cy2) -ne ' ') { return $false; }
        if ($script:occ.Contains([int](($cy2 * $script:w) + $cx2))) { return $false; }
    }
    return $true;
}

function Paint-Plant($pl, [int]$x, [int]$y) {
    foreach ($c in $pl.Cells) {
        $cx2 = ($x + $c[0]); $cy2 = ($y + $c[1]);
        [void]$script:occ.Add([int](($cy2 * $script:w) + $cx2));
        if ($c[2] -ne ' ') { Set-BaseCell $cx2 $cy2 $c[2] $c[3]; }
    }
    if ($null -ne $pl.Head) {
        $hd = $pl.Head;
        $script:flowers.Add([PSCustomObject]@{
            X = ($x + $hd.Dx); Y = ($y + $hd.Dy); Top = $hd.Ch; Col = $hd.Col; Phase = $rng.Next(0, 8);
        });
    }
}

# Fills the whole ground row edge to edge (before the tree is grown, so trees draw over it).
function Add-Ground {
    $by = ($script:h - 3);
    $sandy = ($sandyTypes -contains $typeOrder[$typeIdx]);
    if ($waterTypes -contains $typeOrder[$typeIdx]) {
        for ($x = 0; $x -lt $script:w; $x++) { Set-BaseCell $x ($by + 1) '~' $water; }
        return;
    }
    for ($x = 0; ($x -lt $script:w); $x++) {
        $r = $rng.NextDouble();
        if ($sandy) {
            $ch  = if ($r -lt 0.50) { '.' } elseif ($r -lt 0.80) { '_' } elseif ($r -lt 0.93) { ':' } else { '"' };
            $col = if ($rng.Next(0, 2) -eq 0) { $sand } else { $sandDark };
        } else {
            $ch  = if ($r -lt 0.34) { '"' } elseif ($r -lt 0.58) { '~' } elseif ($r -lt 0.80) { '_' } elseif ($r -lt 0.92) { ',' } else { "'" };
            $col = if ($rng.Next(0, 3) -eq 0) { $grass } else { $grassDark };
        }
        Set-BaseCell $x ($by + 1) $ch $col;
    }
}

function Add-Pond([int]$by) {
    $w = $script:w;
    $cx = [int]($w / 2);
    $avail = ($cx - 14 - 3);
    if ($avail -lt 9) { return; }
    $pw = [Math]::Min(24, $avail);
    $left = ($rng.Next(0, 2) -eq 0);
    $off = $rng.Next(0, ($avail - $pw + 1));
    $x0 = if ($left) { (3 + $off) } else { ($w - 4 - $pw - $off) };
    $x1 = ($x0 + $pw - 1);
    for ($x = $x0; ($x -le $x1); $x++) {
        $wc = if ((($x + $rng.Next(0, 2)) -band 1) -eq 0) { $water } else { $waterHi };
        Set-BaseCell $x ($by + 1) '~' $wc;
    }
    [void]$script:ponds.Add([PSCustomObject]@{ X0 = $x0; X1 = $x1; Y = ($by + 1) });
    # keep ordinary plants off the water, then plant reeds and cattails around the rim
    for ($x = ($x0 - 1); ($x -le ($x1 + 1)); $x++) {
        for ($dy = 0; ($dy -ge -5); $dy--) { [void]$script:occ.Add([int]((($by + $dy) * $w) + $x)); }
    }
    $rimX = @($x0, ($x0 + 1), ($x1 - 1), $x1, ($x0 + 3), ($x1 - 3));
    foreach ($rx in $rimX) {
        if ($rng.NextDouble() -lt 0.8) {
            $kind = if ($rng.Next(0, 2) -eq 0) { "reed" } else { "cattail" };
            $pl = New-PlantCells $kind;
            $okc = $true;
            foreach ($c in $pl.Cells) { if ((Get-BaseCh ($rx + $c[0]) ($by + $c[1])) -ne ' ') { $okc = $false; } }
            if ($okc) {
                foreach ($c in $pl.Cells) { if ($c[2] -ne ' ') { Set-BaseCell ($rx + $c[0]) ($by + $c[1]) $c[2] $c[3]; } }
                if ($null -ne $pl.Head) { $script:flowers.Add([PSCustomObject]@{ X = ($rx + $pl.Head.Dx); Y = ($by + $pl.Head.Dy); Top = $pl.Head.Ch; Col = $pl.Head.Col; Phase = $rng.Next(0, 8) }); }
            }
        }
    }
    # lily pads (with the odd lotus flower) floating on the water
    $lx = ($x0 + 3);
    while ($lx -le ($x1 - 3)) {
        Set-BaseCell ($lx - 1) ($by + 1) '(' $padDark;
        Set-BaseCell $lx       ($by + 1) '_' $padCol;
        Set-BaseCell ($lx + 1) ($by + 1) ')' $padDark;
        if (($rng.NextDouble() -lt 0.65) -and ((Get-BaseCh $lx $by) -eq ' ')) {
            $lc = if ($rng.Next(0, 2) -eq 0) { $flowerPink } else { $flowerWhite };
            Set-BaseCell $lx $by '*' $lc;
            if (($rng.NextDouble() -lt 0.25)) {
                $pl = New-PlantCells "lotus";
                foreach ($c in $pl.Cells) { if ($c[2] -ne ' ') { Set-BaseCell ($lx + $c[0]) ($by + $c[1]) $c[2] $c[3]; } }
                if ($null -ne $pl.Head) { Set-AnimCell ($lx + $pl.Head.Dx) ($by + $pl.Head.Dy) $pl.Head.Ch $pl.Head.Col; }
            }
        }
        $lx += $rng.Next(4, 7);
    }
}

function Add-Flora {
    $lvl = $script:floraLevel;
    if (($lvl -le 0) -or ($waterTypes -contains $typeOrder[$typeIdx])) { return; }
    $w = $script:w;
    $by = ($script:h - 3);
    $tname = $typeOrder[$typeIdx];
    $sandy = ($sandyTypes -contains $tname);
    $script:occ.Clear();

    if ((-not $sandy) -and ($tname -ne "bonsai") -and ($script:waveRow -lt 0) -and ($lvl -ge 3)) { Add-Pond $by; }

    $count = [int]($w * $lvl / 18.0);
    if ($sandy) { $count = [int]($count * 0.45); }
    $kinds  = if ($sandy) { $sandKinds } else { $grassKinds };
    $tries  = ($count * 4);
    $placed = 0;
    for ($t = 0; (($t -lt $tries) -and ($placed -lt $count)); $t++) {
        $x = $rng.Next(2, ($w - 2));
        $pl = New-PlantCells $kinds[$rng.Next(0, $kinds.Count)];
        if (-not (Test-Cells $pl.Cells $x $by)) { continue; }
        Paint-Plant $pl $x $by;
        $placed++;
        if (($placed % 4) -eq 0) {
            if (Test-Abort) { return; }
            Render-Frame $placed;
            Grow-Delay 25;
        }
    }

    # grass tufts and little stones fill whatever is left of the ground line
    $tuft = if ($sandy) { 0.05 } else { [Math]::Min(0.4, (0.05 + (0.04 * $lvl))) };
    for ($x = 1; ($x -lt ($w - 1)); $x++) {
        if ((Get-BaseCh $x $by) -ne ' ') { continue; }
        if ($script:occ.Contains([int](($by * $w) + $x))) { continue; }
        if ($rng.NextDouble() -lt $tuft) {
            $r = $rng.NextDouble();
            if ($sandy) { Set-BaseCell $x $by '"' $sandDark; }
            elseif ($r -lt 0.08) { Set-BaseCell $x $by '.' $stoneDark; }
            else {
                $tch = if ($r -lt 0.55) { '"' } elseif ($r -lt 0.8) { ',' } else { "'" };
                $tcol = if ($rng.Next(0, 2) -eq 0) { $grass } else { $grassDark };
                Set-BaseCell $x $by $tch $tcol;
            }
        }
    }

    # butterflies and bees
    $nb = [Math]::Max(2, [int]($w * $lvl / 110.0));
    for ($i = 0; ($i -lt $nb); $i++) {
        $kind = if ($rng.Next(0, 4) -eq 0) { 1 } else { 0 };
        $bcol = if ($kind -eq 1) { $sunflY } else { $bloomCols[$rng.Next(0, $bloomCols.Count)] };
        $script:bugs.Add([PSCustomObject]@{
            X = [double]$rng.Next(3, ($w - 3)); Y = [double]($by - $rng.Next(1, 7));
            VX = 0.0; VY = 0.0; Kind = $kind; Col = $bcol; Ph = $rng.Next(0, 4);
        });
    }
}

# =====================================================================
# 1-15: ORIGINAL TREES
# =====================================================================

function Grow-Oak([bool]$isBonsai) {
    $cx    = [int]($script:w / 2);
    $key   = $leafOrder[$colorIdx];
    $cMain = $leafMain[$key];
    $cDark = $leafDark[$key];
    $cHi   = $leafHi[$key];

    if ($isBonsai) {
        $by = ($script:h - 6);
        Set-BaseText ($cx - 20) ($by + 1) ".:==========================:." $potRim;
        Set-BaseText ($cx - 19) ($by + 2) ($cBack + "                            " + $cSlash)                  $potBody;
        Set-BaseText ($cx - 19) ($by + 3) ($cBack + "____________________________" + $cSlash)                   $potShade;
        Set-BaseText ($cx - 17) ($by + 4) "[===]                  [===]"                               $soil;
        Set-BaseText ($cx - 18) ($by + 5) " ^^   ^^   ^^   ^^   ^^ "                                 $potBody;
        Set-BaseText ($cx - 13) $by ".:*~*:." $grass;
        Set-BaseText ($cx + 6)  $by ".:*~*:." $grassDark;
        Set-BaseText ($cx - 3)  $by ($cSlash + "_||_" + $cBack) $bark;

        $trunkH = [Math]::Max(5, [int]($script:h * 0.24));
        $boughL = [Math]::Max(7, [int]($script:h * 0.30));
        $startT = 3;
    } else {
        $by = ($script:h - 3);
        $gw = [Math]::Min(($script:w - 6), 66);
        Populate-Meadow $cx $by $gw;
        Set-BaseText ($cx - 6) $by ($cSlash + "__" + $cSlash + $sPipe3 + $cPipe + $cBack + "__" + $cBack) $barkDark;

        $trunkH = [Math]::Max(6, [int]($script:h * 0.28));
        $boughL = [Math]::Max(9, [int]($script:h * 0.38));
        $startT = 5;
    }

    Render-Frame 0;

    $curX = $cx;
    $curY = ($by - 1);
    $sway = if ($rng.Next(0, 2) -eq 0) { -1 } else { 1 };

    for ($s = 0; ($s -lt $trunkH); $s++) {
        if (Test-Abort) { return; }
        $stepX = if (($s -band 1) -eq 0) { $sway } else { 0 };
        if ($rng.NextDouble() -lt 0.25) { $sway = (-$sway); }
        $curX += $stepX;
        $tNow = if ($s -lt ($trunkH * 0.45)) { $startT } else { [Math]::Max(2, ($startT - 1)) };
        Draw-TrunkSegment $curX $curY $tNow $stepX;
        if (($s -eq 2) -and (-not $isBonsai)) {
            Set-BaseCell $curX $curY '0' $barkDark;
        }
        $curY--;
        Render-Frame $s;
        Grow-Delay 15;
    }

    $tips  = New-Object -TypeName 'System.Collections.Generic.List[object]';
    $nodes = New-Object -TypeName 'System.Collections.Generic.List[object]';

    $dirs = @(-1, 0, 1);
    for ($dIdx = 0; ($dIdx -lt $dirs.Count); $dIdx++) {
        $tips.Add([PSCustomObject]@{
            X     = ($curX + $dirs[$dIdx]);
            Y     = $curY;
            Life  = ($boughL + $rng.Next(-1, 3));
            Dir   = $dirs[$dIdx];
            Thick = [Math]::Max(1, ($startT - 3));
        });
    }

    $tick = $trunkH;
    while ($tips.Count -gt 0) {
        if (Test-Abort) { return; }
        for ($i = ($tips.Count - 1); ($i -ge 0); $i--) {
            $t = $tips[$i];
            $t.Life--;

            if (($t.Life -le 0) -or ($t.Y -le 3)) {
                $nodes.Add([PSCustomObject]@{ X = $t.X; Y = $t.Y });
                $tips.RemoveAt($i);
                continue;
            }

            $roll = $rng.NextDouble();
            $stepX = if ($t.Dir -lt 0) {
                if ($roll -lt 0.62) { -1 } elseif ($roll -lt 0.90) { 0 } else { 1 };
            } elseif ($t.Dir -gt 0) {
                if ($roll -lt 0.62) { 1 } elseif ($roll -lt 0.90) { 0 } else { -1 };
            } else {
                $rng.Next(-1, 2);
            };

            $stepY = if ($isBonsai) {
                if ($rng.NextDouble() -lt 0.56) { 1 } else { 0 };
            } else {
                if ($rng.NextDouble() -lt 0.78) { 1 } else { 0 };
            };

            $t.X += $stepX;
            $t.Y -= $stepY;
            Draw-TrunkSegment $t.X $t.Y $t.Thick $stepX;

            if (($t.Life -gt 3) -and ($tips.Count -lt 15) -and ($rng.NextDouble() -lt 0.22)) {
                $forkDir = if ($t.Dir -eq 0) { if ($rng.Next(0, 2) -eq 0) { -1 } else { 1 } } else { (-$t.Dir) };
                $tips.Add([PSCustomObject]@{
                    X     = $t.X;
                    Y     = $t.Y;
                    Life  = [Math]::Max(3, [int]($t.Life * 0.76));
                    Dir   = $forkDir;
                    Thick = 1;
                });
            }
        }
        $tick++;
        Render-Frame $tick;
        Grow-Delay 15;
    }

    for ($n = 0; ($n -lt $nodes.Count); $n++) {
        if (Test-Abort) { return; }
        $nd = $nodes[$n];
        $rx = $rng.Next(5, 8);
        $ry = if ($isBonsai) { 2 } else { 3 };
        Draw-LeafCluster $nd.X $nd.Y $rx $ry $isBonsai $cMain $cDark $cHi;
        $tick++;
        Render-Frame $tick;
        Grow-Delay 20;
    }

    if ((-not $isBonsai) -and ($nodes.Count -gt 0)) {
        $n0 = $nodes[0];
        Set-BaseText ($n0.X - 1) ($n0.Y + 1) ($cBack + "_" + $cSlash) $wood;
        Set-BaseCell $n0.X ($n0.Y + 1) 'o' $flowerYel;
    }

    $pKind = if ($isBonsai -or ($key -eq "sakura")) { "petal" } else { "butterfly" };
    $bCols = @($flowerYel, $flowerPur, $flowerRed, $cHi);
    for ($p = 0; ($p -lt 6); $p++) {
        $script:particles.Add([PSCustomObject]@{
            Kind  = $pKind;
            X     = [double]$rng.Next(4, ($script:w - 4));
            Y     = [double]$rng.Next(3, ($script:h - 6));
            VX    = if ($pKind -eq "petal") { 0.35 } else { ($rng.Next(-1, 2) * 0.5) };
            VY    = if ($pKind -eq "petal") { 0.28 } else { 0.0 };
            Ch    = if ($pKind -eq "petal") { ',' } else { 'w' };
            Col   = if ($pKind -eq "petal") { $cMain } else { $bCols[$rng.Next(0, $bCols.Count)] };
            Phase = $rng.Next(0, 8);
        });
    }
}

function Grow-Pine {
    $cx    = [int]($script:w / 2);
    $by    = ($script:h - 3);
    $key   = $leafOrder[$colorIdx];
    $cMain = $leafMain[$key];
    $cDark = $leafDark[$key];
    $cHi   = $leafHi[$key];

    $mLeft  = ($cx - [Math]::Min(28, [int]($script:w * 0.38)));
    $mRight = ($cx + [Math]::Min(16, [int]($script:w * 0.22)));
    for ($my = 0; ($my -lt 7); $my++) {
        $y = ($by - 6 + $my);
        $col = if ($my -lt 2) { $snowCol } else { $stoneDark };
        Set-BaseText ($mLeft - $my)  $y ($cSlash + ("^" * ($my * 2)) + $cBack) $col;
        Set-BaseText ($mRight - $my) $y ($cSlash + ("^" * ($my * 2)) + $cBack) $col;
    }

    $gw = [Math]::Min(($script:w - 6), 56);
    $gStart = ($cx - [int]($gw / 2));
    for ($i = 0; ($i -lt $gw); $i++) {
        $ch = if (($i -band 2) -eq 0) { '~' } else { '.' };
        Set-BaseCell ($gStart + $i) ($by + 1) $ch $grassDark;
    }
    Set-BaseText ($cx - 4) $by ($cSlash + "_" + $sPipe3 + $cPipe + "_" + $cBack) $barkDark;

    $treeH  = [Math]::Max(15, [int]($script:h * 0.78));
    $trunkH = [Math]::Max(3, [int]($treeH * 0.20));
    $topY   = [Math]::Max(2, ($by - $treeH));

    for ($y = $by; ($y -gt ($by - $trunkH)); $y--) {
        if (Test-Abort) { return; }
        Set-BaseText ($cx - 1) $y $sPipe3 $bark;
        Render-Frame 0;
        Grow-Delay 15;
    }

    $boughStart = ($by - $trunkH);
    $boughH     = [Math]::Max(10, ($boughStart - $topY));
    $maxHalfW   = [Math]::Min(21, [int]($script:w / 3));

    for ($step = 0; ($step -le $boughH); $step++) {
        if (Test-Abort) { return; }
        $y         = ($boughStart - $step);
        $progress  = ($step / [double]$boughH);
        $tierMod   = ($step -band 3);
        $tierBoost = if ($tierMod -eq 0) { 2 } elseif ($tierMod -eq 1) { 1 } else { 0 };
        $halfW     = [Math]::Max(1, [int](((1.0 - $progress) * $maxHalfW) + $tierBoost));

        for ($dx = (-$halfW); ($dx -le $halfW); $dx++) {
            $ch = if ($dx -eq (-$halfW)) { $cSlash }
                  elseif ($dx -eq $halfW) { $cBack }
                  elseif (($dx -eq 0) -and ($step -lt ($boughH - 1))) { $cPipe }
                  else { $leaves[$rng.Next(0, $leaves.Count)] };
            $col = if ($tierMod -eq 0) { $cHi }
                   elseif ([Math]::Abs($dx) -ge ($halfW - 1)) { $cMain }
                   else { $cDark };
            Set-BaseCell ($cx + $dx) $y $ch $col;
        }
        if (($tierMod -eq 0) -and ($halfW -ge 5) -and ($step -lt ($boughH - 3))) {
            Set-BaseCell ($cx - $halfW + 2) ($y + 1) '8' $wood;
            Set-BaseCell ($cx + $halfW - 2) ($y + 1) '8' $wood;
        }
        Render-Frame $step;
        Grow-Delay 18;
    }
    Set-BaseCell $cx ($topY - 1) '^' $cHi;

    for ($p = 0; ($p -lt 14); $p++) {
        $script:particles.Add([PSCustomObject]@{
            Kind  = "snow";
            X     = [double]$rng.Next(2, ($script:w - 2));
            Y     = [double]$rng.Next(1, ($script:h - 4));
            VX    = 0.15;
            VY    = (0.22 + ($rng.NextDouble() * 0.15));
            Ch    = if (($p -band 1) -eq 0) { '*' } else { '.' };
            Col   = $snowCol;
            Phase = $rng.Next(0, 8);
        });
    }
}

function Grow-Palm {
    $cx    = [int]($script:w / 2);
    $by    = ($script:h - 3);
    $key   = $leafOrder[$colorIdx];
    $cMain = $leafMain[$key];
    $cDark = $leafDark[$key];
    $cHi   = $leafHi[$key];

    $islandL = ($cx - 14);
    $islandR = ($cx + 14);
    $script:waveRow    = ($by + 1);
    $script:waveLeft1  = 0;
    $script:waveLeft2  = ($islandL - 1);
    $script:waveRight1 = ($islandR + 1);
    $script:waveRight2 = ($script:w - 1);

    Set-BaseText $islandL ($by + 1) ".----=================----." $sand;
    Set-BaseText ($cx - 10) $by     ".---=============---."       $sandDark;
    Set-BaseText ($cx - 8)  $by     "v(o)v"                       $flowerRed;
    Set-BaseText ($cx + 6)  $by     "*"                           $flowerYel;
    Render-Frame 0;

    $trunkH = [Math]::Max(12, [int]($script:h * 0.65));
    $lean   = if ($rng.Next(0, 2) -eq 0) { 1 } else { -1 };
    $curX   = $cx;
    $curY   = ($by - 1);
    $accX   = 0.0;

    for ($s = 0; ($s -lt $trunkH); $s++) {
        if (Test-Abort) { return; }
        $accX += ([Math]::Sin(($s / [double]$trunkH) * 1.5) * 0.48 * $lean);
        if ($accX -ge 1.0)  { $curX += 1; $accX -= 1.0; }
        if ($accX -le -1.0) { $curX -= 1; $accX += 1.0; }

        $seg = if (($s -band 1) -eq 0) { "()" } else { ([string]$cPipe * 2) };
        $col = if (($s -band 1) -eq 0) { $woodHi } else { $bark };
        Set-BaseText $curX $curY $seg $col;
        $curY--;
        if ($curY -le 5) { break; }
        Render-Frame $s;
        Grow-Delay 15;
    }

    $topX = $curX;
    $topY = ($curY + 1);
    Set-BaseText ($topX - 1) ($topY + 1) "oOo" $barkDark;

    $angles   = @(-2.85, -2.45, -2.05, -1.65, -1.25, -0.85, -0.45, -0.15);
    $frondLen = [Math]::Min(15, [int]($script:w / 4));

    for ($aIdx = 0; ($aIdx -lt $angles.Count); $aIdx++) {
        if (Test-Abort) { return; }
        $ang = $angles[$aIdx];
        $fx  = [double]$topX;
        $fy  = [double]$topY;
        $vx  = ([Math]::Cos($ang) * 1.28);
        $vy  = ([Math]::Sin($ang) * 0.85);

        for ($d = 0; ($d -lt $frondLen); $d++) {
            $fx += $vx;
            $fy += $vy;
            $vy += 0.13;
            $ix = [int][Math]::Round($fx);
            $iy = [int][Math]::Round($fy);

            $spineCh = if ($vx -lt -0.25) { $cSlash } elseif ($vx -gt 0.25) { $cBack } else { '-' };
            Set-BaseCell $ix $iy $spineCh $cHi;

            if ($d -gt 1) {
                $leafCh = if ($vx -lt 0) { $cSlash } else { $cBack };
                if ((Get-BaseCh $ix ($iy + 1)) -eq ' ') {
                    Set-BaseCell $ix ($iy + 1) $leafCh $cMain;
                }
                if (($d -gt 3) -and ((Get-BaseCh $ix ($iy + 2)) -eq ' ') -and (($d -band 1) -eq 0)) {
                    Set-BaseCell $ix ($iy + 2) ',' $cDark;
                }
            }
            Render-Frame $d;
            Grow-Delay 8;
        }
    }

    for ($g = 0; ($g -lt 3); $g++) {
        $script:particles.Add([PSCustomObject]@{
            Kind  = "seagull";
            X     = [double]$rng.Next(6, ($script:w - 6));
            Y     = [double]$rng.Next(2, 6);
            VX    = (0.35 + ($g * 0.1));
            VY    = 0.0;
            Ch    = 'v';
            Col   = $cloudCol;
            Phase = ($g * 2);
        });
    }
}

function Grow-Willow {
    $cx    = [int]($script:w / 2);
    $by    = ($script:h - 3);
    $key   = $leafOrder[$colorIdx];
    $cMain = $leafMain[$key];
    $cDark = $leafDark[$key];
    $cHi   = $leafHi[$key];

    $gw = [Math]::Min(($script:w - 6), 62);
    $gStart = ($cx - [int]($gw / 2));
    Set-BaseText $gStart ($by + 1) ("~" * [int]($gw * 0.35)) $grass;
    Set-BaseText ($cx - 7) ($by + 1) ".---~~~~~~~~~~~---." $water;
    Set-BaseText ($cx - 2) ($by + 1) "(@)" $flowerRed;
    Set-BaseText ($cx + 13) ($by + 1) ("~" * [int]($gw * 0.35)) $grass;
    Set-BaseText ($cx - 6) $by ($cSlash + "__" + $cSlash + $sPipe3 + $cPipe + $cBack + "__" + $cBack) $barkDark;

    $trunkH = [Math]::Max(6, [int]($script:h * 0.32));
    $curY   = ($by - 1);
    for ($s = 0; ($s -lt $trunkH); $s++) {
        if (Test-Abort) { return; }
        Draw-TrunkSegment $cx $curY 4 0;
        $curY--;
        Render-Frame $s;
        Grow-Delay 15;
    }

    $crownW = [Math]::Min(24, [int]($script:w / 3));
    $crownH = [Math]::Max(4, [int]($script:h * 0.18));

    for ($dy = 0; ($dy -ge (-$crownH)); $dy--) {
        $progress = ([Math]::Abs($dy) / [double][Math]::Max(1, $crownH));
        $halfW = [Math]::Max(3, [int]($crownW * (1.0 - ($progress * 0.65))));
        for ($dx = (-$halfW); ($dx -le $halfW); $dx++) {
            $ch  = $leaves[$rng.Next(0, $leaves.Count)];
            $col = if ($dy -eq (-$crownH)) { $cHi } elseif ($dy -eq 0) { $cDark } else { $cMain };
            Set-BaseCell ($cx + $dx) ($curY + $dy) $ch $col;
            if (($dy -eq 0) -and (($dx -band 1) -eq 0)) {
                $script:vines.Add([PSCustomObject]@{
                    X           = ($cx + $dx);
                    Y           = ($curY + 1);
                    Len         = $rng.Next([Math]::Max(4, [int]($trunkH * 0.65)), [Math]::Max(6, [int]($trunkH * 1.15)));
                    Phase       = $rng.Next(0, 16);
                    MidCh       = $cPipe;
                    TipCh       = '.';
                    ColOverride = "";
                });
            }
        }
    }
    Render-Frame 0;

    for ($f = 0; ($f -lt 10); $f++) {
        $script:particles.Add([PSCustomObject]@{
            Kind  = "firefly";
            X     = [double]$rng.Next([Math]::Max(2, ($cx - $crownW)), [Math]::Min(($script:w - 3), ($cx + $crownW)));
            Y     = [double]$rng.Next([Math]::Max(3, ($curY - 2)), ($by - 1));
            VX    = ($rng.Next(-1, 2) * 0.35);
            VY    = ($rng.Next(-1, 2) * 0.25);
            Ch    = '*';
            Col   = $flyCol;
            Phase = $rng.Next(0, 8);
        });
    }
}

function Grow-Desert {
    $cx    = [int]($script:w / 2);
    $by    = ($script:h - 3);
    $key   = $leafOrder[$colorIdx];
    $cMain = $leafMain[$key];
    $cDark = $leafDark[$key];
    $cHi   = $leafHi[$key];

    $m1 = [Math]::Max(4, ($cx - 28));
    $m2 = [Math]::Min(($script:w - 22), ($cx + 10));
    Set-BaseText $m1 ($by - 5) "  .-----------.  " $mesa;
    Set-BaseText $m1 ($by - 4) (" " + $cSlash + "             " + $cBack + " ") $mesa;
    Set-BaseText $m1 ($by - 3) ($cSlash + "_______________" + $cBack) $mesaDark;

    Set-BaseText $m2 ($by - 4) "  .---------.  " $mesaDark;
    Set-BaseText $m2 ($by - 3) (" " + $cSlash + "           " + $cBack + " ") $mesaDark;
    Set-BaseText $m2 ($by - 2) ($cSlash + "_____________" + $cBack) $mesaDark;

    $gw = [Math]::Min(($script:w - 4), 66);
    Populate-Savanna $cx $by $gw;
    Render-Frame 0;

    $cacH = [Math]::Max(11, [int]($script:h * 0.62));
    $topY = ($by - $cacH);
    Set-BaseText ($cx - 2) ($topY - 1) ".---." $cHi;

    for ($y = $by; ($y -ge $topY); $y--) {
        if (Test-Abort) { return; }
        Set-BaseCell ($cx - 2) $y '('    $cMain;
        Set-BaseCell ($cx - 1) $y $cPipe  $cDark;
        Set-BaseCell $cx       $y $cPipe  $cHi;
        Set-BaseCell ($cx + 1) $y $cPipe  $cDark;
        Set-BaseCell ($cx + 2) $y ')'    $cMain;
        Render-Frame ($by - $y);
        Grow-Delay 15;
    }

    Set-BaseText ($cx - 1) ($topY - 2) "*@*" $flowerRed;

    $lArmY = ($by - [int]($cacH * 0.45));
    $lArmH = [Math]::Max(4, [int]($cacH * 0.35));
    for ($dx = 3; ($dx -le 7); $dx++) {
        Set-BaseCell ($cx - $dx) $lArmY       '_' $cMain;
        Set-BaseCell ($cx - $dx) ($lArmY + 1) '_' $cDark;
    }
    for ($dy = 0; ($dy -lt $lArmH); $dy++) {
        if (Test-Abort) { return; }
        $ay = ($lArmY - $dy);
        Set-BaseCell ($cx - 8) $ay '('    $cMain;
        Set-BaseCell ($cx - 7) $ay $cPipe  $cHi;
        Set-BaseCell ($cx - 6) $ay ')'    $cDark;
        Render-Frame $dy;
        Grow-Delay 15;
    }
    Set-BaseText ($cx - 8) ($lArmY - $lArmH)     ".-." $cHi;
    Set-BaseCell ($cx - 7) ($lArmY - $lArmH - 1) '*'   $flowerYel;

    $rArmY = ($by - [int]($cacH * 0.58));
    $rArmH = [Math]::Max(4, [int]($cacH * 0.38));
    for ($dx = 3; ($dx -le 7); $dx++) {
        Set-BaseCell ($cx + $dx) $rArmY       '_' $cMain;
        Set-BaseCell ($cx + $dx) ($rArmY + 1) '_' $cDark;
    }
    for ($dy = 0; ($dy -lt $rArmH); $dy++) {
        if (Test-Abort) { return; }
        $ay = ($rArmY - $dy);
        Set-BaseCell ($cx + 6) $ay '('    $cDark;
        Set-BaseCell ($cx + 7) $ay $cPipe  $cHi;
        Set-BaseCell ($cx + 8) $ay ')'    $cMain;
        Render-Frame $dy;
        Grow-Delay 15;
    }
    Set-BaseText ($cx + 6) ($rArmY - $rArmH)     ".-." $cHi;
    Set-BaseCell ($cx + 7) ($rArmY - $rArmH - 1) '*'   $flowerRed;

    $px = ($cx + 12);
    Set-BaseText $px $by       "(###)" $cDark;
    Set-BaseText ($px + 1) ($by - 1) "(#)" $cMain;
    Set-BaseCell ($px + 2) ($by - 2) '@' $flowerYel;
}

function Grow-Bamboo {
    $cx = [int]($script:w / 2);
    $by = ($script:h - 3);

    $gw = [Math]::Min(($script:w - 6), 54);
    $gStart = ($cx - [int]($gw / 2));
    for ($i = 0; ($i -lt $gw); $i++) {
        $ch  = if (($i -band 3) -eq 0) { 'o' } elseif (($i -band 1) -eq 0) { '_' } else { '.' };
        $col = if (($i -band 2) -eq 0) { $stone } else { $grassDark };
        Set-BaseCell ($gStart + $i) ($by + 1) $ch $col;
    }
    Set-BaseText ($cx - 19) $by "(__)"  $stoneDark;
    Set-BaseText ($cx + 16) $by "(._.)" $stone;
    Render-Frame 0;

    $stalks = @(
        @{ DX = -12; H = [Math]::Max(10, [int]($script:h * 0.56)); W = 2 },
        @{ DX = -6;  H = [Math]::Max(14, [int]($script:h * 0.74)); W = 3 },
        @{ DX = 0;   H = [Math]::Max(16, [int]($script:h * 0.82)); W = 3 },
        @{ DX = 7;   H = [Math]::Max(13, [int]($script:h * 0.68)); W = 2 },
        @{ DX = 13;  H = [Math]::Max(9,  [int]($script:h * 0.50)); W = 2 }
    );

    $maxH = [Math]::Max(16, [int]($script:h * 0.82));
    for ($step = 0; ($step -le $maxH); $step++) {
        if (Test-Abort) { return; }
        for ($sIdx = 0; ($sIdx -lt $stalks.Count); $sIdx++) {
            $st = $stalks[$sIdx];
            if ($step -le $st.H) {
                $sx = ($cx + $st.DX);
                $sy = ($by - $step);
                if ($sy -le 2) { continue; }
                $isJoint = ((($step + $sIdx) -band 3) -eq 0);
                if ($st.W -eq 3) {
                    if ($isJoint) {
                        Set-BaseText ($sx - 1) $sy "===" $bambooHi;
                    } else {
                        Set-BaseCell ($sx - 1) $sy $cPipe $bambooDark;
                        Set-BaseCell $sx       $sy $cPipe $bambooCol;
                        Set-BaseCell ($sx + 1) $sy $cPipe $bambooDark;
                    }
                } else {
                    if ($isJoint) {
                        Set-BaseText $sx $sy "==" $bambooHi;
                    } else {
                        Set-BaseCell $sx       $sy $cPipe $bambooCol;
                        Set-BaseCell ($sx + 1) $sy $cPipe $bambooDark;
                    }
                }

                if ($isJoint -and ($step -gt 3)) {
                    $dir = if ((($step + $sIdx) -band 1) -eq 0) { 1 } else { -1 };
                    $lx  = ($sx + ($dir * 2));
                    $ch1 = if ($dir -gt 0) { $cSlash } else { $cBack };
                    Set-BaseCell $lx       ($sy - 1) $ch1 $bambooHi;
                    Set-BaseCell ($lx + $dir) ($sy - 1) '~' $bambooCol;
                    Set-BaseCell ($lx + ($dir * 2)) $sy '~' $bambooDark;
                }
            }
        }
        Render-Frame $step;
        Grow-Delay 15;
    }

    for ($p = 0; ($p -lt 6); $p++) {
        $script:particles.Add([PSCustomObject]@{
            Kind  = "leaf";
            X     = [double]$rng.Next(6, ($script:w - 6));
            Y     = [double]$rng.Next(2, ($script:h - 6));
            VX    = 0.25;
            VY    = 0.20;
            Ch    = '~';
            Col   = $bambooHi;
            Phase = $rng.Next(0, 8);
        });
    }
}

function Grow-Baobab {
    $cx    = [int]($script:w / 2);
    $by    = ($script:h - 3);
    $key   = $leafOrder[$colorIdx];
    $cMain = $leafMain[$key];
    $cDark = $leafDark[$key];
    $cHi   = $leafHi[$key];

    $gw = [Math]::Min(($script:w - 4), 66);
    Populate-Savanna $cx $by $gw;
    Set-BaseText ($cx - 8) $by ($cSlash + "___" + $cSlash + $sPipe3 + $sPipe3 + $cBack + "___" + $cBack) $barkDark;
    Render-Frame 0;

    $trunkH = [Math]::Max(9, [int]($script:h * 0.44));
    for ($s = 0; ($s -lt $trunkH); $s++) {
        if (Test-Abort) { return; }
        $y = ($by - 1 - $s);
        $halfW = if ($s -lt 2) { 5 } elseif ($s -lt ($trunkH - 2)) { 4 } else { 5 };
        for ($dx = (-$halfW); ($dx -le $halfW); $dx++) {
            $ch  = if ($dx -eq (-$halfW)) { '(' } elseif ($dx -eq $halfW) { ')' } else { $cPipe };
            $col = if ([Math]::Abs($dx) -ge ($halfW - 1)) { $barkDark }
                   elseif ([Math]::Abs($dx) -le 1) { $woodHi }
                   else { $wood };
            Set-BaseCell ($cx + $dx) $y $ch $col;
        }
        Render-Frame $s;
        Grow-Delay 15;
    }

    $topY = ($by - 1 - $trunkH);
    $crownOffsets = @(-14, -7, 0, 7, 14);
    for ($i = 0; ($i -lt $crownOffsets.Count); $i++) {
        if (Test-Abort) { return; }
        $bx = ($cx + $crownOffsets[$i]);
        $byOff = ($topY - ($rng.Next(1, 4)));
        Set-BaseText ($bx - 1) ($topY) ($cSlash + $cPipe + $cBack) $bark;
        Draw-LeafCluster $bx $byOff 7 2 $true $cMain $cDark $cHi;
        Render-Frame ($trunkH + $i);
        Grow-Delay 25;
    }
}

function Grow-Maple {
    $cx = [int]($script:w / 2);
    $by = ($script:h - 3);

    $gw = [Math]::Min(($script:w - 6), 64);
    Populate-Meadow $cx $by $gw;
    Set-BaseText ($cx - 5) $by ($cSlash + "_" + $cSlash + $sPipe3 + $cPipe + $cBack + "_" + $cBack) $barkDark;
    Render-Frame 0;

    $trunkH = [Math]::Max(6, [int]($script:h * 0.28));
    $curX   = $cx;
    $curY   = ($by - 1);
    for ($s = 0; ($s -lt $trunkH); $s++) {
        if (Test-Abort) { return; }
        $stepX = if (($s -band 1) -eq 0) { 1 } else { -1 };
        $curX += $stepX;
        Draw-TrunkSegment $curX $curY 4 $stepX;
        $curY--;
        Render-Frame $s;
        Grow-Delay 15;
    }

    $tips  = New-Object -TypeName 'System.Collections.Generic.List[object]';
    $nodes = New-Object -TypeName 'System.Collections.Generic.List[object]';
    $dirs  = @(-1, 0, 1);
    $boughL = [Math]::Max(8, [int]($script:h * 0.36));

    for ($dIdx = 0; ($dIdx -lt $dirs.Count); $dIdx++) {
        $tips.Add([PSCustomObject]@{
            X     = ($curX + $dirs[$dIdx]);
            Y     = $curY;
            Life  = $boughL;
            Dir   = $dirs[$dIdx];
            Thick = 2;
        });
    }

    while ($tips.Count -gt 0) {
        if (Test-Abort) { return; }
        for ($i = ($tips.Count - 1); ($i -ge 0); $i--) {
            $t = $tips[$i];
            $t.Life--;
            if (($t.Life -le 0) -or ($t.Y -le 3)) {
                $nodes.Add([PSCustomObject]@{ X = $t.X; Y = $t.Y });
                $tips.RemoveAt($i);
                continue;
            }
            $stepX = [Math]::Max(-1, [Math]::Min(1, ($t.Dir + $rng.Next(-1, 2))));
            $t.X += $stepX;
            $t.Y -= if ($rng.NextDouble() -lt 0.78) { 1 } else { 0 };
            Draw-TrunkSegment $t.X $t.Y $t.Thick $stepX;

            if (($t.Life -gt 3) -and ($tips.Count -lt 14) -and ($rng.NextDouble() -lt 0.22)) {
                $tips.Add([PSCustomObject]@{
                    X     = $t.X;
                    Y     = $t.Y;
                    Life  = [Math]::Max(3, [int]($t.Life * 0.75));
                    Dir   = (-$t.Dir);
                    Thick = 1;
                });
            }
        }
        Render-Frame 0;
        Grow-Delay 15;
    }

    for ($n = 0; ($n -lt $nodes.Count); $n++) {
        if (Test-Abort) { return; }
        $nd = $nodes[$n];
        Draw-LeafCluster $nd.X $nd.Y $rng.Next(5, 8) 3 $false $mapleMain $mapleDark $mapleHi;
        Render-Frame $n;
        Grow-Delay 20;
    }

    for ($p = 0; ($p -lt 8); $p++) {
        $script:particles.Add([PSCustomObject]@{
            Kind  = "leaf";
            X     = [double]$rng.Next(4, ($script:w - 4));
            Y     = [double]$rng.Next(2, ($script:h - 6));
            VX    = 0.35;
            VY    = 0.28;
            Ch    = '*';
            Col   = if (($p -band 1) -eq 0) { $mapleMain } else { $mapleHi };
            Phase = $rng.Next(0, 8);
        });
    }
}

function Grow-Crystal {
    $cx = [int]($script:w / 2);
    $by = ($script:h - 3);

    $gw = [Math]::Min(($script:w - 4), 64);
    $gStart = ($cx - [int]($gw / 2));
    for ($i = 0; ($i -lt $gw); $i++) {
        $ch  = if (($i -band 2) -eq 0) { '^' } else { '_' };
        $col = if (($i -band 3) -eq 0) { $crysDark } else { $stoneDark };
        Set-BaseCell ($gStart + $i) ($by + 1) $ch $col;
    }
    Set-BaseText ($cx - 7) $by ($cSlash + "___" + $cSlash + $sPipe3 + $cPipe + $cBack + "___" + $cBack) $crysDark;
    Render-Frame 0;

    $trunkH = [Math]::Max(7, [int]($script:h * 0.30));
    $curY   = ($by - 1);
    for ($s = 0; ($s -lt $trunkH); $s++) {
        if (Test-Abort) { return; }
        Set-BaseCell ($cx - 1) $curY $cSlash $crysDark;
        Set-BaseCell $cx       $curY $cPipe  $crysHi;
        Set-BaseCell ($cx + 1) $curY $cBack  $crysMain;
        $curY--;
        Render-Frame $s;
        Grow-Delay 15;
    }

    $shards = @(
        @{ DX = 0;   DY = -5; R = 4 },
        @{ DX = -9;  DY = -2; R = 3 },
        @{ DX = 9;   DY = -2; R = 3 },
        @{ DX = -15; DY = 1;  R = 2 },
        @{ DX = 15;  DY = 1;  R = 2 }
    );

    for ($sIdx = 0; ($sIdx -lt $shards.Count); $sIdx++) {
        if (Test-Abort) { return; }
        $sh = $shards[$sIdx];
        $sx = ($cx + $sh.DX);
        $sy = ($curY + $sh.DY);
        $r  = $sh.R;

        for ($dy = (-$r); ($dy -le $r); $dy++) {
            $span = ($r - [Math]::Abs($dy));
            for ($dx = (-$span); ($dx -le $span); $dx++) {
                $ch = if ([Math]::Abs($dx) -eq $span) {
                    if ($dy -lt 0) { if ($dx -lt 0) { $cSlash } else { $cBack } }
                    elseif ($dy -gt 0) { if ($dx -lt 0) { $cBack } else { $cSlash } }
                    else { '<' };
                } elseif ($dx -eq 0) {
                    $cPipe;
                } else {
                    '+';
                };
                $col = if ($dy -lt 0) { $crysHi } elseif ($dx -lt 0) { $crysMain } else { $crysDark };
                Set-BaseCell ($sx + $dx) ($sy + $dy) $ch $col;
            }
        }
        Render-Frame ($trunkH + $sIdx);
        Grow-Delay 35;
    }

    for ($p = 0; ($p -lt 12); $p++) {
        $script:particles.Add([PSCustomObject]@{
            Kind  = "sparkle";
            X     = [double]$rng.Next(4, ($script:w - 4));
            Y     = [double]$rng.Next(3, ($script:h - 5));
            VX    = ($rng.Next(-1, 2) * 0.25);
            VY    = ($rng.Next(-1, 2) * 0.20);
            Ch    = '+';
            Col   = if (($p -band 1) -eq 0) { $crysHi } else { $crysDark };
            Phase = $rng.Next(0, 8);
        });
    }
}

function Grow-Cherry {
    $cx = [int]($script:w / 2);
    $by = ($script:h - 3);

    $gw = [Math]::Min(($script:w - 6), 64);
    $gStart = ($cx - [int]($gw / 2));
    for ($i = 0; ($i -lt $gw); $i++) {
        $ch  = if (($i -band 2) -eq 0) { ',' } elseif (($i -band 3) -eq 0) { '*' } else { '~' };
        $col = if (($i -band 2) -eq 0) { $sakuraMain } else { $grassDark };
        Set-BaseCell ($gStart + $i) ($by + 1) $ch $col;
    }

    $lx = ($cx - [Math]::Min(18, [int]($gw * 0.32)));
    Set-BaseText $lx ($by - 3) " .^. " $stone;
    Set-BaseText $lx ($by - 2) "[*+*]" $flowerYel;
    Set-BaseText $lx ($by - 1) " | | " $stoneDark;
    Set-BaseText $lx $by       "[===]" $stone;

    Set-BaseText ($cx - 5) $by ($cSlash + "_" + $cSlash + $sPipe3 + $cPipe + $cBack + "_" + $cBack) $barkDark;
    Render-Frame 0;

    $trunkH = [Math]::Max(6, [int]($script:h * 0.28));
    $curX   = $cx;
    $curY   = ($by - 1);
    for ($s = 0; ($s -lt $trunkH); $s++) {
        if (Test-Abort) { return; }
        $stepX = if (($s -band 1) -eq 0) { -1 } else { 0 };
        $curX += $stepX;
        Draw-TrunkSegment $curX $curY 4 $stepX;
        $curY--;
        Render-Frame $s;
        Grow-Delay 15;
    }

    $tips  = New-Object -TypeName 'System.Collections.Generic.List[object]';
    $nodes = New-Object -TypeName 'System.Collections.Generic.List[object]';
    $dirs  = @(-1, 0, 1);
    $boughL = [Math]::Max(9, [int]($script:h * 0.38));

    for ($dIdx = 0; ($dIdx -lt $dirs.Count); $dIdx++) {
        $tips.Add([PSCustomObject]@{
            X     = ($curX + $dirs[$dIdx]);
            Y     = $curY;
            Life  = $boughL;
            Dir   = $dirs[$dIdx];
            Thick = 2;
        });
    }

    while ($tips.Count -gt 0) {
        if (Test-Abort) { return; }
        for ($i = ($tips.Count - 1); ($i -ge 0); $i--) {
            $t = $tips[$i];
            $t.Life--;
            if (($t.Life -le 0) -or ($t.Y -le 3)) {
                $nodes.Add([PSCustomObject]@{ X = $t.X; Y = $t.Y });
                $tips.RemoveAt($i);
                continue;
            }
            $stepX = [Math]::Max(-1, [Math]::Min(1, ($t.Dir + $rng.Next(-1, 2))));
            $t.X += $stepX;
            $t.Y -= if ($rng.NextDouble() -lt 0.72) { 1 } else { 0 };
            Draw-TrunkSegment $t.X $t.Y $t.Thick $stepX;

            if (($t.Life -gt 3) -and ($tips.Count -lt 15) -and ($rng.NextDouble() -lt 0.24)) {
                $tips.Add([PSCustomObject]@{
                    X     = $t.X;
                    Y     = $t.Y;
                    Life  = [Math]::Max(3, [int]($t.Life * 0.76));
                    Dir   = (-$t.Dir);
                    Thick = 1;
                });
            }
        }
        Render-Frame 0;
        Grow-Delay 15;
    }

    for ($n = 0; ($n -lt $nodes.Count); $n++) {
        if (Test-Abort) { return; }
        $nd = $nodes[$n];
        Draw-LeafCluster $nd.X $nd.Y $rng.Next(6, 9) 3 $false $sakuraMain $sakuraDark $sakuraHi;
        Render-Frame $n;
        Grow-Delay 20;
    }
    # Cherries hanging among the blossoms
    for ($n = 0; ($n -lt $nodes.Count); $n++) {
        if (Test-Abort) { return; }
        $nd = $nodes[$n];
        $fr = $rng.NextDouble();
        $ch = if ($fr -lt 0.6) { $symCherry } elseif ($fr -lt 0.8) { $symCherryHi } else { '●' };
        $fx = $nd.X + $rng.Next(-4, 5);
        $fy = $nd.Y + $rng.Next(-3, 2);
        Set-BaseCell $fx $fy $ch $fruitRed;
        Set-BaseCell ($fx + 1) $fy $symCherryHi $fruitRedHi;
        Render-Frame $n;
        Grow-Delay 6;
    }

    for ($p = 0; ($p -lt 14); $p++) {
        $script:particles.Add([PSCustomObject]@{
            Kind  = "petal";
            X     = [double]$rng.Next(3, ($script:w - 3));
            Y     = [double]$rng.Next(2, ($script:h - 5));
            VX    = (0.30 + ($rng.NextDouble() * 0.25));
            VY    = (0.22 + ($rng.NextDouble() * 0.15));
            Ch    = if (($p -band 1) -eq 0) { ',' } else { '*' };
            Col   = if (($p -band 2) -eq 0) { $sakuraHi } else { $sakuraMain };
            Phase = $rng.Next(0, 8);
        });
    }
}

function Grow-Redwood {
    $cx    = [int]($script:w / 2);
    $by    = ($script:h - 3);
    $key   = $leafOrder[$colorIdx];
    $cMain = $leafMain[$key];
    $cDark = $leafDark[$key];
    $cHi   = $leafHi[$key];

    $gw = [Math]::Min(($script:w - 4), 66);
    $gStart = ($cx - [int]($gw / 2));
    for ($i = 0; ($i -lt $gw); $i++) {
        $ch  = if (($i -band 2) -eq 0) { '"' } else { '~' };
        $col = if (($i -band 3) -eq 0) { $grass } else { $grassDark };
        Set-BaseCell ($gStart + $i) ($by + 1) $ch $col;
    }
    Set-BaseText ($cx - 16) $by ($cSlash + $cPipe + $cBack) $grass;
    Set-BaseText ($cx + 14) $by ($cSlash + $cPipe + $cBack) $grass;
    Set-BaseText ($cx - 8)  $by ($cSlash + "___" + $cSlash + $sPipe3 + $sPipe3 + $cBack + "___" + $cBack) $redWoodDk;
    Render-Frame 0;

    $treeH = [Math]::Max(16, [int]($script:h * 0.84));
    $topY  = [Math]::Max(2, ($by - $treeH));
    for ($y = $by; ($y -ge $topY); $y--) {
        if (Test-Abort) { return; }
        $prog = (($by - $y) / [double]$treeH);
        $hw = if ($prog -lt 0.25) { 4 } elseif ($prog -lt 0.70) { 3 } else { 2 };
        for ($dx = (-$hw); ($dx -le $hw); $dx++) {
            $ch  = if ($dx -eq (-$hw)) { '(' } elseif ($dx -eq $hw) { ')' } else { $cPipe };
            $col = if ([Math]::Abs($dx) -ge ($hw - 1)) { $redWoodDk }
                   elseif ($dx -eq 0) { $redWoodHi }
                   else { $redWood };
            Set-BaseCell ($cx + $dx) $y $ch $col;
        }
        Render-Frame ($by - $y);
        Grow-Delay 12;
    }

    $boughStart = ($by - [int]($treeH * 0.42));
    for ($y = $boughStart; ($y -ge $topY); $y -= 2) {
        if (Test-Abort) { return; }
        $prog  = (($boughStart - $y) / [double][Math]::Max(1, ($boughStart - $topY)));
        $halfW = [Math]::Max(3, [int]((1.0 - ($prog * 0.78)) * [Math]::Min(22, [int]($script:w / 3))));
        for ($dx = (-$halfW); ($dx -le $halfW); $dx++) {
            if ([Math]::Abs($dx) -gt 1) {
                $ch  = $leaves[$rng.Next(0, $leaves.Count)];
                $col = if ([Math]::Abs($dx) -ge ($halfW - 2)) { $cHi } elseif (($y -band 2) -eq 0) { $cMain } else { $cDark };
                Set-BaseCell ($cx + $dx) $y $ch $col;
                if (($rng.NextDouble() -lt 0.55) -and ($y -lt $boughStart)) {
                    Set-BaseCell ($cx + $dx) ($y + 1) $ch $cDark;
                }
            }
        }
        Render-Frame $y;
        Grow-Delay 20;
    }
    Set-BaseCell $cx ($topY - 1) '^' $cHi;
}

function Grow-Mangrove {
    $cx    = [int]($script:w / 2);
    $by    = ($script:h - 3);
    $key   = $leafOrder[$colorIdx];
    $cMain = $leafMain[$key];
    $cDark = $leafDark[$key];
    $cHi   = $leafHi[$key];

    $gw = [Math]::Min(($script:w - 4), 66);
    $gStart = ($cx - [int]($gw / 2));
    $script:waveRow    = ($by + 1);
    $script:waveLeft1  = 0;
    $script:waveLeft2  = ($cx - 1);
    $script:waveRight1 = $cx;
    $script:waveRight2 = ($script:w - 1);
    Render-Frame 0;

    $rootH = [Math]::Max(5, [int]($script:h * 0.22));
    $archY = ($by - $rootH);
    $offsets = @(-9, -6, -3, 0, 3, 6, 9);
    for ($step = 0; ($step -le $rootH); $step++) {
        if (Test-Abort) { return; }
        $y = ($by - $step);
        $shrink = ($step / [double]$rootH);
        for ($i = 0; ($i -lt $offsets.Count); $i++) {
            $rx = ($cx + [int][Math]::Round($offsets[$i] * (1.0 - ($shrink * 0.72))));
            $ch = if ($offsets[$i] -lt 0) { $cSlash } elseif ($offsets[$i] -gt 0) { $cBack } else { $cPipe };
            $col = if (($i -band 1) -eq 0) { $wood } else { $bark };
            Set-BaseCell $rx $y $ch $col;
        }
        Render-Frame $step;
        Grow-Delay 18;
    }

    $trunkH = [Math]::Max(4, [int]($script:h * 0.16));
    $curY   = ($archY - 1);
    for ($s = 0; ($s -lt $trunkH); $s++) {
        if (Test-Abort) { return; }
        Draw-TrunkSegment $cx $curY 4 0;
        $curY--;
        Render-Frame ($rootH + $s);
        Grow-Delay 18;
    }

    $pads = @(
        @{ DX = -12; DY = 0;  RX = 7; RY = 3 },
        @{ DX = 12;  DY = 0;  RX = 7; RY = 3 },
        @{ DX = -6;  DY = -2; RX = 8; RY = 3 },
        @{ DX = 6;   DY = -2; RX = 8; RY = 3 },
        @{ DX = 0;   DY = -4; RX = 9; RY = 3 }
    );
    for ($i = 0; ($i -lt $pads.Count); $i++) {
        if (Test-Abort) { return; }
        $pd = $pads[$i];
        Draw-LeafCluster ($cx + $pd.DX) ($curY + $pd.DY) $pd.RX $pd.RY $false $cMain $cDark $cHi;
        Render-Frame $i;
        Grow-Delay 25;
    }

    for ($f = 0; ($f -lt 8); $f++) {
        $script:particles.Add([PSCustomObject]@{
            Kind  = "firefly";
            X     = [double]$rng.Next(($cx - 18), ($cx + 18));
            Y     = [double]$rng.Next(($curY - 2), ($by - 1));
            VX    = ($rng.Next(-1, 2) * 0.35);
            VY    = ($rng.Next(-1, 2) * 0.25);
            Ch    = '*';
            Col   = $flyCol;
            Phase = $rng.Next(0, 8);
        });
    }
}

function Grow-Wisteria {
    $cx = [int]($script:w / 2);
    $by = ($script:h - 3);

    $gw = [Math]::Min(($script:w - 6), 62);
    Populate-Meadow $cx $by $gw;
    Set-BaseText ($cx - 6) $by ($cSlash + "__" + $cSlash + $sPipe3 + $cPipe + $cBack + "__" + $cBack) $barkDark;
    Render-Frame 0;

    $trunkH = [Math]::Max(6, [int]($script:h * 0.32));
    $curY   = ($by - 1);
    for ($s = 0; ($s -lt $trunkH); $s++) {
        if (Test-Abort) { return; }
        $sw = if (($s -band 1) -eq 0) { 1 } else { 0 };
        Draw-TrunkSegment ($cx + $sw) $curY 4 $sw;
        $curY--;
        Render-Frame $s;
        Grow-Delay 15;
    }

    $crownW = [Math]::Min(25, [int]($script:w / 3));
    $crownH = [Math]::Max(4, [int]($script:h * 0.16));

    for ($dy = 0; ($dy -ge (-$crownH)); $dy--) {
        $progress = ([Math]::Abs($dy) / [double][Math]::Max(1, $crownH));
        $halfW = [Math]::Max(4, [int]($crownW * (1.0 - ($progress * 0.60))));
        for ($dx = (-$halfW); ($dx -le $halfW); $dx++) {
            $ch  = $leaves[$rng.Next(0, $leaves.Count)];
            $col = if ($dy -eq (-$crownH)) { $wistHi } elseif ($dy -eq 0) { $wistDark } else { $wistMain };
            Set-BaseCell ($cx + $dx) ($curY + $dy) $ch $col;
            if (($dy -eq 0) -and (($dx -band 1) -eq 0) -and ([Math]::Abs($dx) -gt 2)) {
                $script:vines.Add([PSCustomObject]@{
                    X           = ($cx + $dx);
                    Y           = ($curY + 1);
                    Len         = $rng.Next([Math]::Max(4, [int]($trunkH * 0.65)), [Math]::Max(7, [int]($trunkH * 1.15)));
                    Phase       = $rng.Next(0, 16);
                    MidCh       = '*';
                    TipCh       = 'v';
                    ColOverride = "";
                });
            }
        }
    }
    Render-Frame 0;

    for ($p = 0; ($p -lt 10); $p++) {
        $script:particles.Add([PSCustomObject]@{
            Kind  = "petal";
            X     = [double]$rng.Next(4, ($script:w - 4));
            Y     = [double]$rng.Next(3, ($script:h - 5));
            VX    = 0.28;
            VY    = 0.22;
            Ch    = '*';
            Col   = if (($p -band 1) -eq 0) { $wistHi } else { $wistMain };
            Phase = $rng.Next(0, 8);
        });
    }
}

function Grow-Cypress {
    $cx = [int]($script:w / 2);
    $by = ($script:h - 3);

    $gw = [Math]::Min(($script:w - 6), 56);
    $gStart = ($cx - [int]($gw / 2));
    for ($i = 0; ($i -lt $gw); $i++) {
        $ch  = if (($i -band 3) -eq 0) { '=' } else { '_' };
        $col = if (($i -band 2) -eq 0) { $stone } else { $grassDark };
        Set-BaseCell ($gStart + $i) ($by + 1) $ch $col;
    }

    $trees = @(
        @{ DX = -14; H = [Math]::Max(10, [int]($script:h * 0.50)); MaxW = 2 },
        @{ DX = 0;   H = [Math]::Max(16, [int]($script:h * 0.80)); MaxW = 4 },
        @{ DX = 14;  H = [Math]::Max(11, [int]($script:h * 0.55)); MaxW = 2 }
    );

    for ($tIdx = 0; ($tIdx -lt $trees.Count); $tIdx++) {
        if (Test-Abort) { return; }
        $tr = $trees[$tIdx];
        $tx = ($cx + $tr.DX);
        Set-BaseText ($tx - 1) $by $sPipe3 $barkDark;
        Set-BaseText ($tx - 1) ($by - 1) $sPipe3 $bark;

        $folStart = ($by - 2);
        $folH     = ($tr.H - 2);
        for ($step = 0; ($step -le $folH); $step++) {
            if (Test-Abort) { return; }
            $y = ($folStart - $step);
            if ($y -le 2) { break; }
            $prog = ($step / [double][Math]::Max(1, $folH));
            $hw = if ($prog -lt 0.15) { [Math]::Max(1, ($tr.MaxW - 1)) }
                  elseif ($prog -lt 0.55) { $tr.MaxW }
                  else { [Math]::Max(0, [int]($tr.MaxW * (1.0 - (($prog - 0.55) / 0.45)))) };

            for ($dx = (-$hw); ($dx -le $hw); $dx++) {
                $ch  = if ($hw -eq 0) { '^' } elseif ($dx -eq (-$hw)) { $cSlash } elseif ($dx -eq $hw) { $cBack } else { $leaves[$rng.Next(0, $leaves.Count)] };
                $col = if ($dx -lt 0) { $cypHi } elseif ($dx -eq 0) { $cypMain } else { $cypDark };
                Set-BaseCell ($tx + $dx) $y $ch $col;
            }
            if ($tIdx -eq 1) {
                Render-Frame $step;
                Grow-Delay 14;
            }
        }
    }
    Render-Frame 0;
}

# =====================================================================
# 16-35: 20 NEW TREES
# =====================================================================

function Grow-Birch {
    $cx    = [int]($script:w / 2);
    $by    = ($script:h - 3);
    $key   = $leafOrder[$colorIdx];
    $cMain = $leafMain[$key];
    $cDark = $leafDark[$key];
    $cHi   = $leafHi[$key];

    $gw = [Math]::Min(($script:w - 6), 62);
    Populate-Meadow $cx $by $gw;
    Render-Frame 0;

    $offsets = @(-7, 0, 8);
    $heights = @(
        [Math]::Max(10, [int]($script:h * 0.52)),
        [Math]::Max(13, [int]($script:h * 0.66)),
        [Math]::Max(9,  [int]($script:h * 0.48))
    );

    for ($t = 0; ($t -lt 3); $t++) {
        if (Test-Abort) { return; }
        $bx = ($cx + $offsets[$t]);
        $th = $heights[$t];
        $curX = $bx;
        for ($s = 0; ($s -lt $th); $s++) {
            $y = ($by - $s);
            if ($y -le 3) { break; }
            if (($s -band 3) -eq 0) { $curX += if ($t -eq 0) { -1 } elseif ($t -eq 2) { 1 } else { 0 }; }
            Set-BaseCell $curX       $y $cPipe $birchWhite;
            Set-BaseCell ($curX + 1) $y $cPipe $birchGray;
            if (($s -band 2) -eq 1) { Set-BaseCell $curX $y '=' $birchMark; }
            if ($t -eq 1) { Render-Frame $s; Grow-Delay 14; }
        }
        $topY = [Math]::Max(4, ($by - $th));
        Draw-LeafCluster ($curX - 3) ($topY + 1) 5 2 $false $cMain $cDark $cHi;
        Draw-LeafCluster ($curX + 4) ($topY + 1) 5 2 $false $cMain $cDark $cHi;
        Draw-LeafCluster $curX       ($topY - 1) 6 3 $false $cMain $cDark $cHi;
    }
    Render-Frame 0;

    for ($p = 0; ($p -lt 6); $p++) {
        $script:particles.Add([PSCustomObject]@{
            Kind = "butterfly"; X = [double]$rng.Next(4, ($script:w - 4)); Y = [double]$rng.Next(3, ($script:h - 5));
            VX = ($rng.Next(-1, 2) * 0.45); VY = 0.0; Ch = 'w'; Col = $flowerYel; Phase = $rng.Next(0, 8);
        });
    }
}

function Grow-Banyan {
    $cx    = [int]($script:w / 2);
    $by    = ($script:h - 3);
    $key   = $leafOrder[$colorIdx];
    $cMain = $leafMain[$key];
    $cDark = $leafDark[$key];
    $cHi   = $leafHi[$key];

    $gw = [Math]::Min(($script:w - 4), 68);
    Populate-Meadow $cx $by $gw;
    Set-BaseText ($cx - 9) $by ($cSlash + "____" + $cSlash + $sPipe3 + $sPipe3 + $cBack + "____" + $cBack) $barkDark;
    Render-Frame 0;

    $trunkH = [Math]::Max(7, [int]($script:h * 0.34));
    $curY   = ($by - 1);
    for ($s = 0; ($s -lt $trunkH); $s++) {
        if (Test-Abort) { return; }
        Draw-TrunkSegment $cx $curY 5 0;
        $curY--;
        Render-Frame $s;
        Grow-Delay 16;
    }

    # Wide horizontal boughs
    $boughW = [Math]::Min(24, [int]($script:w / 3));
    for ($dx = (-$boughW); ($dx -le $boughW); $dx++) {
        Set-BaseCell ($cx + $dx) $curY '=' $bark;
        if (([Math]::Abs($dx) -gt 5) -and (([Math]::Abs($dx) -band 3) -eq 0)) {
            # Aerial prop roots reaching ground
            for ($ry = ($curY + 1); ($ry -le $by); $ry++) {
                Set-BaseCell ($cx + $dx) $ry $cPipe $wood;
            }
        }
    }

    $pads = @(
        @{ DX = -16; DY = -1; RX = 8; RY = 3 },
        @{ DX = 16;  DY = -1; RX = 8; RY = 3 },
        @{ DX = -8;  DY = -3; RX = 9; RY = 3 },
        @{ DX = 8;   DY = -3; RX = 9; RY = 3 },
        @{ DX = 0;   DY = -5; RX = 10; RY = 3 }
    );
    for ($i = 0; ($i -lt $pads.Count); $i++) {
        if (Test-Abort) { return; }
        $pd = $pads[$i];
        Draw-LeafCluster ($cx + $pd.DX) ($curY + $pd.DY) $pd.RX $pd.RY $false $cMain $cDark $cHi;
        Render-Frame $i;
        Grow-Delay 25;
    }
}

function Grow-Jacaranda {
    $cx = [int]($script:w / 2);
    $by = ($script:h - 3);

    # Purple petal carpet
    $gw = [Math]::Min(($script:w - 6), 64);
    $gStart = ($cx - [int]($gw / 2));
    for ($i = 0; ($i -lt $gw); $i++) {
        $ch  = if (($i -band 1) -eq 0) { '*' } else { '~' };
        $col = if (($i -band 2) -eq 0) { $wistMain } else { $grassDark };
        Set-BaseCell ($gStart + $i) ($by + 1) $ch $col;
    }
    Set-BaseText ($cx - 6) $by ($cSlash + "__" + $cSlash + $sPipe3 + $cPipe + $cBack + "__" + $cBack) $barkDark;
    Render-Frame 0;

    $trunkH = [Math]::Max(6, [int]($script:h * 0.28));
    $curX   = $cx;
    $curY   = ($by - 1);
    for ($s = 0; ($s -lt $trunkH); $s++) {
        if (Test-Abort) { return; }
        $stepX = if (($s -band 1) -eq 0) { 1 } else { 0 };
        $curX += $stepX;
        Draw-TrunkSegment $curX $curY 4 $stepX;
        $curY--;
        Render-Frame $s;
        Grow-Delay 15;
    }

    $umbrella = @(
        @{ DX = -14; DY = 0;  RX = 7; RY = 2 },
        @{ DX = 14;  DY = 0;  RX = 7; RY = 2 },
        @{ DX = -7;  DY = -2; RX = 8; RY = 3 },
        @{ DX = 7;   DY = -2; RX = 8; RY = 3 },
        @{ DX = 0;   DY = -4; RX = 9; RY = 3 }
    );
    for ($i = 0; ($i -lt $umbrella.Count); $i++) {
        if (Test-Abort) { return; }
        $u = $umbrella[$i];
        Draw-LeafCluster ($curX + $u.DX) ($curY + $u.DY) $u.RX $u.RY $false $wistMain $wistDark $wistHi;
        Render-Frame $i;
        Grow-Delay 25;
    }

    for ($p = 0; ($p -lt 12); $p++) {
        $script:particles.Add([PSCustomObject]@{
            Kind = "petal"; X = [double]$rng.Next(4, ($script:w - 4)); Y = [double]$rng.Next(2, ($script:h - 5));
            VX = 0.30; VY = 0.24; Ch = '*'; Col = if (($p -band 1) -eq 0) { $wistHi } else { $wistMain }; Phase = $rng.Next(0, 8);
        });
    }
}

function Grow-Joshua {
    $cx = [int]($script:w / 2);
    $by = ($script:h - 3);

    $gw = [Math]::Min(($script:w - 4), 66);
    Populate-Savanna $cx $by $gw;
    Set-BaseText ($cx - 4) $by ($cSlash + "_" + $sPipe3 + "_" + $cBack) $barkDark;
    Render-Frame 0;

    # Main trunk
    $trunkH = [Math]::Max(6, [int]($script:h * 0.28));
    $curY   = ($by - 1);
    for ($s = 0; ($s -lt $trunkH); $s++) {
        if (Test-Abort) { return; }
        Draw-TrunkSegment $cx $curY 3 0;
        $curY--;
        Render-Frame $s;
        Grow-Delay 15;
    }

    # Angular forked limbs with spiky yucca rosettes
    $limbs = @(
        @{ Points = @( @(-1,-1), @(-3,-2), @(-5,-3), @(-6,-5), @(-6,-7) ) },
        @{ Points = @( @(1,-1),  @(3,-2),  @(5,-3),  @(7,-5),  @(7,-7) ) },
        @{ Points = @( @(0,-1),  @(-1,-3), @(-2,-5), @(-2,-7) ) },
        @{ Points = @( @(1,-2),  @(2,-4),  @(3,-6),  @(3,-8) ) }
    );

    for ($l = 0; ($l -lt $limbs.Count); $l++) {
        if (Test-Abort) { return; }
        $pts = $limbs[$l].Points;
        $lx = $cx; $ly = $curY;
        for ($p = 0; ($p -lt $pts.Count); $p++) {
            $lx = ($cx + $pts[$p][0]);
            $ly = ($curY + $pts[$p][1]);
            Set-BaseText ($lx - 1) $ly "||" $wood;
            Render-Frame ($trunkH + $p);
            Grow-Delay 14;
        }
        # Spiky yucca rosette
        Set-BaseText ($lx - 2) ($ly - 1) ($cBack + $cSlash + $cPipe + $cSlash + $cBack) $grass;
        Set-BaseText ($lx - 3) $ly       ("-" + $cBack + "*" + $cSlash + "-") $grassDark;
        Set-BaseCell $lx ($ly - 2) '^' $flowerYel;
    }
    Render-Frame 0;
}

function Grow-DragonBlood {
    $cx = [int]($script:w / 2);
    $by = ($script:h - 3);

    $gw = [Math]::Min(($script:w - 4), 62);
    Populate-Savanna $cx $by $gw;
    Set-BaseText ($cx - 5) $by ($cSlash + "_" + $sPipe3 + $cPipe + "_" + $cBack) $redWoodDk;
    Render-Frame 0;

    $trunkH = [Math]::Max(6, [int]($script:h * 0.28));
    $curY   = ($by - 1);
    for ($s = 0; ($s -lt $trunkH); $s++) {
        if (Test-Abort) { return; }
        Draw-CustomTrunk $cx $curY 4 0 $redWoodDk $redWood $redWoodHi;
        $curY--;
        Render-Frame $s;
        Grow-Delay 16;
    }

    # Symmetrical bifurcating umbrella branches
    $spreadW = [Math]::Min(18, [int]($script:w / 4));
    for ($step = 1; ($step -le 5); $step++) {
        if (Test-Abort) { return; }
        $y = ($curY - $step);
        $span = [int](($step / 5.0) * $spreadW);
        Set-BaseCell ($cx - $span) $y $cBack  $redWoodHi;
        Set-BaseCell ($cx + $span) $y $cSlash $redWoodHi;
        if ($step -ge 3) {
            $mid = [int]($span * 0.45);
            Set-BaseCell ($cx - $mid) $y $cSlash $redWood;
            Set-BaseCell ($cx + $mid) $y $cBack  $redWood;
        }
        Render-Frame ($trunkH + $step);
        Grow-Delay 18;
    }

    # Dense flat-bottomed dome mushroom cap
    $capY = ($curY - 6);
    $capW = ($spreadW + 3);
    Draw-LeafCluster $cx $capY $capW 4 $true $cypMain $cypDark $cypHi;
    Render-Frame 0;
}

function Grow-Ginkgo {
    $cx = [int]($script:w / 2);
    $by = ($script:h - 3);

    # Golden fan-leaf carpet
    $gw = [Math]::Min(($script:w - 6), 64);
    $gStart = ($cx - [int]($gw / 2));
    for ($i = 0; ($i -lt $gw); $i++) {
        $ch  = if (($i -band 1) -eq 0) { 'v' } else { '~' };
        $col = if (($i -band 2) -eq 0) { $ginkgoMain } else { $grassDark };
        Set-BaseCell ($gStart + $i) ($by + 1) $ch $col;
    }
    Set-BaseText ($cx - 5) $by ($cSlash + "_" + $cSlash + $sPipe3 + $cPipe + $cBack + "_" + $cBack) $barkDark;
    Render-Frame 0;

    $trunkH = [Math]::Max(6, [int]($script:h * 0.30));
    $curY   = ($by - 1);
    for ($s = 0; ($s -lt $trunkH); $s++) {
        if (Test-Abort) { return; }
        Draw-TrunkSegment $cx $curY 4 0;
        $curY--;
        Render-Frame $s;
        Grow-Delay 15;
    }

    $clusters = @(
        @{ DX = -10; DY = -1; RX = 6; RY = 3 },
        @{ DX = 10;  DY = -1; RX = 6; RY = 3 },
        @{ DX = -5;  DY = -4; RX = 7; RY = 3 },
        @{ DX = 5;   DY = -4; RX = 7; RY = 3 },
        @{ DX = 0;   DY = -7; RX = 6; RY = 3 }
    );
    for ($i = 0; ($i -lt $clusters.Count); $i++) {
        if (Test-Abort) { return; }
        $cl = $clusters[$i];
        Draw-LeafCluster ($cx + $cl.DX) ($curY + $cl.DY) $cl.RX $cl.RY $false $ginkgoMain $ginkgoDark $ginkgoHi;
        Render-Frame $i;
        Grow-Delay 22;
    }

    for ($p = 0; ($p -lt 10); $p++) {
        $script:particles.Add([PSCustomObject]@{
            Kind = "leaf"; X = [double]$rng.Next(4, ($script:w - 4)); Y = [double]$rng.Next(2, ($script:h - 5));
            VX = 0.32; VY = 0.25; Ch = 'v'; Col = if (($p -band 1) -eq 0) { $ginkgoHi } else { $ginkgoMain }; Phase = $rng.Next(0, 8);
        });
    }
}

function Grow-Olive {
    $cx = [int]($script:w / 2);
    $by = ($script:h - 3);

    $gw = [Math]::Min(($script:w - 6), 60);
    $gStart = ($cx - [int]($gw / 2));
    for ($i = 0; ($i -lt $gw); $i++) {
        $ch  = if (($i -band 3) -eq 0) { 'o' } else { '_' };
        $col = if (($i -band 2) -eq 0) { $stone } else { $grassDark };
        Set-BaseCell ($gStart + $i) ($by + 1) $ch $col;
    }
    Set-BaseText ($cx - 6) $by ($cSlash + "__" + $cSlash + $sPipe3 + $cPipe + $cBack + "__" + $cBack) $oliveBarkD;
    Render-Frame 0;

    # Gnarled twisted pale-grey trunk
    $trunkH = [Math]::Max(6, [int]($script:h * 0.26));
    $curX   = $cx;
    $curY   = ($by - 1);
    for ($s = 0; ($s -lt $trunkH); $s++) {
        if (Test-Abort) { return; }
        $stepX = if (($s -band 1) -eq 0) { 1 } else { -1 };
        $curX += $stepX;
        Draw-CustomTrunk $curX $curY 4 $stepX $oliveBarkD $oliveBark $birchGray;
        $curY--;
        Render-Frame $s;
        Grow-Delay 16;
    }

    $pads = @(
        @{ DX = -11; DY = 0;  RX = 6; RY = 2 },
        @{ DX = 11;  DY = 0;  RX = 6; RY = 2 },
        @{ DX = -5;  DY = -2; RX = 7; RY = 3 },
        @{ DX = 5;   DY = -2; RX = 7; RY = 3 },
        @{ DX = 0;   DY = -4; RX = 7; RY = 2 }
    );
    for ($i = 0; ($i -lt $pads.Count); $i++) {
        if (Test-Abort) { return; }
        $pd = $pads[$i];
        Draw-LeafCluster ($curX + $pd.DX) ($curY + $pd.DY) $pd.RX $pd.RY $false $oliveLeaf $oliveLeafD $oliveLeafH;
        Render-Frame $i;
        Grow-Delay 22;
    }
}

function Grow-Eucalyptus {
    $cx = [int]($script:w / 2);
    $by = ($script:h - 3);

    $gw = [Math]::Min(($script:w - 6), 62);
    Populate-Savanna $cx $by $gw;
    Set-BaseText ($cx - 5) $by ($cSlash + "_" + $cSlash + $sPipe3 + $cPipe + $cBack + "_" + $cBack) $birchGray;
    Render-Frame 0;

    # Smooth shedding pale trunk
    $trunkH = [Math]::Max(8, [int]($script:h * 0.36));
    $curX   = $cx;
    $curY   = ($by - 1);
    for ($s = 0; ($s -lt $trunkH); $s++) {
        if (Test-Abort) { return; }
        $stepX = if (($s -band 2) -eq 0) { 1 } else { 0 };
        $curX += $stepX;
        Draw-CustomTrunk $curX $curY 3 $stepX $birchGray $woodHi $birchWhite;
        $curY--;
        Render-Frame $s;
        Grow-Delay 15;
    }

    $clouds = @(
        @{ DX = -9; DY = 0;  RX = 5; RY = 2 },
        @{ DX = 8;  DY = -1; RX = 5; RY = 2 },
        @{ DX = -3; DY = -3; RX = 6; RY = 3 },
        @{ DX = 4;  DY = -4; RX = 6; RY = 2 }
    );
    for ($i = 0; ($i -lt $clouds.Count); $i++) {
        if (Test-Abort) { return; }
        $cl = $clouds[$i];
        Draw-LeafCluster ($curX + $cl.DX) ($curY + $cl.DY) $cl.RX $cl.RY $false $eucMain $eucDark $eucHi;
        Render-Frame $i;
        Grow-Delay 22;
    }
}

function Grow-Cedar {
    $cx    = [int]($script:w / 2);
    $by    = ($script:h - 3);
    $key   = $leafOrder[$colorIdx];
    $cMain = $leafMain[$key];
    $cDark = $leafDark[$key];
    $cHi   = $leafHi[$key];

    $gw = [Math]::Min(($script:w - 6), 62);
    Populate-Meadow $cx $by $gw;
    Set-BaseText ($cx - 6) $by ($cSlash + "__" + $cSlash + $sPipe3 + $cPipe + $cBack + "__" + $cBack) $barkDark;
    Render-Frame 0;

    $trunkH = [Math]::Max(13, [int]($script:h * 0.68));
    $topY   = [Math]::Max(3, ($by - $trunkH));
    for ($y = $by; ($y -ge $topY); $y--) {
        if (Test-Abort) { return; }
        Draw-TrunkSegment $cx $y 3 0;
        Render-Frame ($by - $y);
        Grow-Delay 14;
    }

    # Wide horizontal Cedar of Lebanon tiers
    $tiers = @(
        @{ DY = 0;  RX = 17; RY = 2 },
        @{ DY = 3;  RX = 14; RY = 2 },
        @{ DY = 6;  RX = 11; RY = 2 },
        @{ DY = 9;  RX = 8;  RY = 1 }
    );
    for ($i = 0; ($i -lt $tiers.Count); $i++) {
        if (Test-Abort) { return; }
        $tr = $tiers[$i];
        Draw-LeafCluster $cx ($topY + 9 - $tr.DY) $tr.RX $tr.RY $true $cMain $cDark $cHi;
        Render-Frame $i;
        Grow-Delay 28;
    }
}

function Grow-Sycamore {
    $cx    = [int]($script:w / 2);
    $by    = ($script:h - 3);
    $key   = $leafOrder[$colorIdx];
    $cMain = $leafMain[$key];
    $cDark = $leafDark[$key];
    $cHi   = $leafHi[$key];

    $gw = [Math]::Min(($script:w - 6), 64);
    Populate-Meadow $cx $by $gw;
    Set-BaseText ($cx - 6) $by ($cSlash + "__" + $cSlash + $sPipe3 + $cPipe + $cBack + "__" + $cBack) $oliveBarkD;
    Render-Frame 0;

    # Mottled cream/brown trunk
    $trunkH = [Math]::Max(6, [int]($script:h * 0.28));
    $curY   = ($by - 1);
    for ($s = 0; ($s -lt $trunkH); $s++) {
        if (Test-Abort) { return; }
        Draw-CustomTrunk $cx $curY 4 0 $bark $birchGray $birchWhite;
        $curY--;
        Render-Frame $s;
        Grow-Delay 15;
    }

    $lobes = @(
        @{ DX = -12; DY = 0;  RX = 7; RY = 3 },
        @{ DX = 12;  DY = 0;  RX = 7; RY = 3 },
        @{ DX = -6;  DY = -3; RX = 8; RY = 3 },
        @{ DX = 6;   DY = -3; RX = 8; RY = 3 },
        @{ DX = 0;   DY = -5; RX = 8; RY = 3 }
    );
    for ($i = 0; ($i -lt $lobes.Count); $i++) {
        if (Test-Abort) { return; }
        $lb = $lobes[$i];
        Draw-LeafCluster ($cx + $lb.DX) ($curY + $lb.DY) $lb.RX $lb.RY $false $cMain $cDark $cHi;
        Render-Frame $i;
        Grow-Delay 22;
    }
}

function Grow-Banana {
    $cx = [int]($script:w / 2);
    $by = ($script:h - 3);

    $gw = [Math]::Min(($script:w - 6), 60);
    Populate-Meadow $cx $by $gw;
    Render-Frame 0;

    # Thick green herbaceous pseudostem
    $stemH = [Math]::Max(8, [int]($script:h * 0.42));
    $curY  = ($by - 1);
    for ($s = 0; ($s -lt $stemH); $s++) {
        if (Test-Abort) { return; }
        Set-BaseCell ($cx - 1) $curY '('   $grassDark;
        Set-BaseCell $cx       $curY $cPipe $grass;
        Set-BaseCell ($cx + 1) $curY ')'   $grassDark;
        $curY--;
        Render-Frame $s;
        Grow-Delay 15;
    }

    # Hanging bunches of yellow bananas spread around the stem
    $bunchAngles = @(
        @{ x = 2; y = 2; a = -1 }, @{ x = 2; y = 3; a = -1 },
        @{ x = -4; y = 2; a = 1 }, @{ x = -4; y = 3; a = 1 },
        @{ x = -1; y = -1; a = -1 }, @{ x = 1; y = 1; a = 1 },
        @{ x = 4; y = 4; a = -1 }, @{ x = -4; y = 4; a = 1 },
        @{ x = 2; y = -3; a = -1 }, @{ x = -3; y = -2; a = 1 }
    );
    foreach ($b in $bunchAngles) {
        if ($b.a -eq -1) {
            Set-BaseText ($cx + $b.x) ($curY + $b.y) ")))" $flowerYel;
            Set-BaseCell ($cx + $b.x - 1) ($curY + $b.y + 1) $symBanana $sunflY;
        } else {
            Set-BaseText ($cx + $b.x) ($curY + $b.y) "(((" $sunRay;
            Set-BaseCell ($cx + $b.x + 4) ($curY + $b.y + 1) $symBananaHi $flowerYel;
        }
    }

    # Broad arching paddle leaves
    $angles = @(-2.75, -2.25, -1.75, -1.35, -0.85, -0.35);
    $len    = [Math]::Min(14, [int]($script:w / 4));
    for ($aIdx = 0; ($aIdx -lt $angles.Count); $aIdx++) {
        if (Test-Abort) { return; }
        $ang = $angles[$aIdx];
        $fx = [double]$cx; $fy = [double]$curY;
        $vx = ([Math]::Cos($ang) * 1.25); $vy = ([Math]::Sin($ang) * 0.82);
        for ($d = 0; ($d -lt $len); $d++) {
            $fx += $vx; $fy += $vy; $vy += 0.14;
            $ix = [int][Math]::Round($fx); $iy = [int][Math]::Round($fy);
            Set-BaseCell $ix $iy '=' $grass;
            Set-BaseCell $ix ($iy + 1) '#' $grassDark;
            Render-Frame $d;
            Grow-Delay 8;
        }
    }
}

function Grow-Dogwood {
    $cx = [int]($script:w / 2);
    $by = ($script:h - 3);

    $gw = [Math]::Min(($script:w - 6), 62);
    Populate-Meadow $cx $by $gw;
    Set-BaseText ($cx - 4) $by ($cSlash + "_" + $sPipe3 + "_" + $cBack) $barkDark;
    Render-Frame 0;

    $trunkH = [Math]::Max(5, [int]($script:h * 0.24));
    $curY   = ($by - 1);
    for ($s = 0; ($s -lt $trunkH); $s++) {
        if (Test-Abort) { return; }
        Draw-TrunkSegment $cx $curY 3 0;
        $curY--;
        Render-Frame $s;
        Grow-Delay 15;
    }

    # Horizontal tiers of white & pink star blossoms
    $tiers = @(
        @{ DX = -10; DY = 0;  RX = 6; RY = 2 },
        @{ DX = 10;  DY = 0;  RX = 6; RY = 2 },
        @{ DX = -5;  DY = -3; RX = 7; RY = 2 },
        @{ DX = 5;   DY = -3; RX = 7; RY = 2 },
        @{ DX = 0;   DY = -5; RX = 6; RY = 2 }
    );
    for ($i = 0; ($i -lt $tiers.Count); $i++) {
        if (Test-Abort) { return; }
        $tr = $tiers[$i];
        Draw-LeafCluster ($cx + $tr.DX) ($curY + $tr.DY) $tr.RX $tr.RY $true $birchWhite $sakuraMain $sakuraHi;
        Render-Frame $i;
        Grow-Delay 22;
    }
}

function Grow-Aspen {
    $cx = [int]($script:w / 2);
    $by = ($script:h - 3);

    $gw = [Math]::Min(($script:w - 6), 64);
    Populate-Meadow $cx $by $gw;
    Render-Frame 0;

    # Quaking aspen grove (4 slender white trunks with golden autumn crowns)
    $offsets = @(-11, -4, 4, 11);
    $heights = @(
        [Math]::Max(11, [int]($script:h * 0.56)),
        [Math]::Max(14, [int]($script:h * 0.72)),
        [Math]::Max(13, [int]($script:h * 0.66)),
        [Math]::Max(10, [int]($script:h * 0.50))
    );

    for ($t = 0; ($t -lt 4); $t++) {
        if (Test-Abort) { return; }
        $ax = ($cx + $offsets[$t]);
        $th = $heights[$t];
        for ($s = 0; ($s -lt $th); $s++) {
            $y = ($by - $s);
            if ($y -le 3) { break; }
            Set-BaseCell $ax $y $cPipe $birchWhite;
            if (($s -band 2) -eq 0) { Set-BaseCell ($ax + 1) $y ':' $birchMark; }
        }
        $topY = [Math]::Max(4, ($by - $th));
        Draw-LeafCluster $ax $topY 4 4 $false $ginkgoMain $ginkgoDark $ginkgoHi;
        Render-Frame $t;
        Grow-Delay 25;
    }

    for ($p = 0; ($p -lt 10); $p++) {
        $script:particles.Add([PSCustomObject]@{
            Kind = "leaf"; X = [double]$rng.Next(4, ($script:w - 4)); Y = [double]$rng.Next(2, ($script:h - 5));
            VX = 0.35; VY = 0.25; Ch = '*'; Col = $ginkgoHi; Phase = $rng.Next(0, 8);
        });
    }
}

function Grow-Spruce {
    $cx    = [int]($script:w / 2);
    $by    = ($script:h - 3);
    $key   = $leafOrder[$colorIdx];
    $cMain = $leafMain[$key];
    $cDark = $leafDark[$key];
    $cHi   = $leafHi[$key];

    $gw = [Math]::Min(($script:w - 6), 58);
    $gStart = ($cx - [int]($gw / 2));
    for ($i = 0; ($i -lt $gw); $i++) {
        $ch = if (($i -band 1) -eq 0) { '*' } else { '_' };
        Set-BaseCell ($gStart + $i) ($by + 1) $ch $snowCol;
    }
    Set-BaseText ($cx - 3) $by ($cSlash + $sPipe3 + $cBack) $barkDark;

    $treeH  = [Math]::Max(16, [int]($script:h * 0.82));
    $trunkH = 3;
    $topY   = [Math]::Max(2, ($by - $treeH));
    for ($y = $by; ($y -gt ($by - $trunkH)); $y--) {
        Set-BaseText ($cx - 1) $y $sPipe3 $bark;
    }

    # Narrow, steep spire with snow-dusted tips
    $boughStart = ($by - $trunkH);
    $boughH     = [Math]::Max(11, ($boughStart - $topY));
    $maxHalfW   = [Math]::Min(14, [int]($script:w / 4));

    for ($step = 0; ($step -le $boughH); $step++) {
        if (Test-Abort) { return; }
        $y     = ($boughStart - $step);
        $prog  = ($step / [double]$boughH);
        $halfW = [Math]::Max(1, [int]((1.0 - $prog) * $maxHalfW));
        for ($dx = (-$halfW); ($dx -le $halfW); $dx++) {
            $isTip = ([Math]::Abs($dx) -eq $halfW);
            $ch    = if ($dx -eq (-$halfW)) { $cSlash } elseif ($dx -eq $halfW) { $cBack } else { '#' };
            $col   = if ($isTip) { $snowCol } elseif (($step -band 1) -eq 0) { $cMain } else { $cDark };
            Set-BaseCell ($cx + $dx) $y $ch $col;
        }
        Render-Frame $step;
        Grow-Delay 16;
    }
    Set-BaseCell $cx ($topY - 1) '*' $snowCol;

    for ($p = 0; ($p -lt 14); $p++) {
        $script:particles.Add([PSCustomObject]@{
            Kind = "snow"; X = [double]$rng.Next(2, ($script:w - 2)); Y = [double]$rng.Next(1, ($script:h - 4));
            VX = 0.15; VY = 0.25; Ch = '*'; Col = $snowCol; Phase = $rng.Next(0, 8);
        });
    }
}

function Grow-MonkeyPuzzle {
    $cx    = [int]($script:w / 2);
    $by    = ($script:h - 3);
    $key   = $leafOrder[$colorIdx];
    $cMain = $leafMain[$key];
    $cDark = $leafDark[$key];
    $cHi   = $leafHi[$key];

    $gw = [Math]::Min(($script:w - 6), 60);
    Populate-Meadow $cx $by $gw;
    Set-BaseText ($cx - 4) $by ($cSlash + "_" + $sPipe3 + "_" + $cBack) $barkDark;
    Render-Frame 0;

    $treeH = [Math]::Max(14, [int]($script:h * 0.74));
    $topY  = [Math]::Max(3, ($by - $treeH));
    for ($y = $by; ($y -ge $topY); $y--) {
        if (Test-Abort) { return; }
        Draw-TrunkSegment $cx $y 3 0;
        Render-Frame ($by - $y);
        Grow-Delay 14;
    }

    # Upswept prehistoric reptile-like branches
    $whorls = @(
        @{ DY = 6; Span = 13 },
        @{ DY = 4; Span = 11 },
        @{ DY = 2; Span = 8  },
        @{ DY = 0; Span = 5  }
    );
    for ($wIdx = 0; ($wIdx -lt $whorls.Count); $wIdx++) {
        if (Test-Abort) { return; }
        $wh = $whorls[$wIdx];
        $wy = ($topY + $wh.DY);
        for ($dx = 2; ($dx -le $wh.Span); $dx++) {
            $lift = [int](($dx * $dx) / [double]($wh.Span * 2.2));
            Set-BaseCell ($cx - $dx) ($wy - $lift) '#' $cMain;
            Set-BaseCell ($cx + $dx) ($wy - $lift) '#' $cMain;
            Set-BaseCell ($cx - $dx) ($wy - $lift - 1) '^' $cHi;
            Set-BaseCell ($cx + $dx) ($wy - $lift - 1) '^' $cHi;
        }
        Render-Frame $wIdx;
        Grow-Delay 25;
    }
    Draw-LeafCluster $cx ($topY - 1) 4 2 $false $cHi $cMain $cDark;
}

function Grow-Almond {
    $cx = [int]($script:w / 2);
    $by = ($script:h - 3);

    $gw = [Math]::Min(($script:w - 6), 62);
    Populate-Meadow $cx $by $gw;
    Set-BaseText ($cx - 5) $by ($cSlash + "_" + $cSlash + $sPipe3 + $cPipe + $cBack + "_" + $cBack) $barkDark;
    Render-Frame 0;

    $trunkH = [Math]::Max(6, [int]($script:h * 0.28));
    $curY   = ($by - 1);
    for ($s = 0; ($s -lt $trunkH); $s++) {
        if (Test-Abort) { return; }
        Draw-TrunkSegment $cx $curY 4 0;
        $curY--;
        Render-Frame $s;
        Grow-Delay 15;
    }

    # Clouds of white & blush-pink spring almond blossoms
    $puffs = @(
        @{ DX = -11; DY = 0;  RX = 6; RY = 3 },
        @{ DX = 11;  DY = 0;  RX = 6; RY = 3 },
        @{ DX = -5;  DY = -3; RX = 7; RY = 3 },
        @{ DX = 5;   DY = -3; RX = 7; RY = 3 },
        @{ DX = 0;   DY = -5; RX = 7; RY = 3 }
    );
    for ($i = 0; ($i -lt $puffs.Count); $i++) {
        if (Test-Abort) { return; }
        $pf = $puffs[$i];
        Draw-LeafCluster ($cx + $pf.DX) ($curY + $pf.DY) $pf.RX $pf.RY $false $birchWhite $sakuraMain $sakuraHi;
        Render-Frame $i;
        Grow-Delay 22;
    }

    for ($p = 0; ($p -lt 10); $p++) {
        $script:particles.Add([PSCustomObject]@{
            Kind = "petal"; X = [double]$rng.Next(4, ($script:w - 4)); Y = [double]$rng.Next(2, ($script:h - 5));
            VX = 0.28; VY = 0.20; Ch = ','; Col = $birchWhite; Phase = $rng.Next(0, 8);
        });
    }
}

function Grow-Fig {
    $cx    = [int]($script:w / 2);
    $by    = ($script:h - 3);
    $key   = $leafOrder[$colorIdx];
    $cMain = $leafMain[$key];
    $cDark = $leafDark[$key];
    $cHi   = $leafHi[$key];

    $gw = [Math]::Min(($script:w - 6), 64);
    Populate-Meadow $cx $by $gw;

    # Buttress roots spreading wide
    Set-BaseText ($cx - 9) $by ($cSlash + "____" + $cSlash + $sPipe3 + $sPipe3 + $cBack + "____" + $cBack) $barkDark;
    Set-BaseText ($cx - 6) ($by - 1) ($cSlash + "__" + $sPipe3 + $sPipe3 + "__" + $cBack) $bark;
    Render-Frame 0;

    $trunkH = [Math]::Max(6, [int]($script:h * 0.28));
    $curY   = ($by - 2);
    for ($s = 0; ($s -lt $trunkH); $s++) {
        if (Test-Abort) { return; }
        Draw-TrunkSegment $cx $curY 5 0;
        $curY--;
        Render-Frame $s;
        Grow-Delay 15;
    }

    $pads = @(
        @{ DX = -13; DY = 0;  RX = 7; RY = 3 },
        @{ DX = 13;  DY = 0;  RX = 7; RY = 3 },
        @{ DX = -6;  DY = -3; RX = 8; RY = 3 },
        @{ DX = 6;   DY = -3; RX = 8; RY = 3 },
        @{ DX = 0;   DY = -5; RX = 9; RY = 3 }
    );
    for ($i = 0; ($i -lt $pads.Count); $i++) {
        if (Test-Abort) { return; }
        $pd = $pads[$i];
        Draw-LeafCluster ($cx + $pd.DX) ($curY + $pd.DY) $pd.RX $pd.RY $false $cMain $cDark $cHi;
        Render-Frame $i;
        Grow-Delay 22;
    }

    # Hanging purple figs
    Set-BaseCell ($cx - 8) ($curY + 2) 'o' $flowerPur;
    Set-BaseCell ($cx - 3) ($curY + 1) 'o' $flowerPur;
    Set-BaseCell ($cx + 5) ($curY + 2) 'o' $flowerPur;
    Set-BaseCell ($cx + 10) ($curY + 1) 'o' $flowerPur;
}

function Grow-Mahogany {
    $cx    = [int]($script:w / 2);
    $by    = ($script:h - 3);
    $key   = $leafOrder[$colorIdx];
    $cMain = $leafMain[$key];
    $cDark = $leafDark[$key];
    $cHi   = $leafHi[$key];

    $gw = [Math]::Min(($script:w - 6), 66);
    Populate-Meadow $cx $by $gw;
    Set-BaseText ($cx - 7) $by ($cSlash + "___" + $cSlash + $sPipe3 + $cPipe + $cBack + "___" + $cBack) $redWoodDk;
    Render-Frame 0;

    # Tall reddish-brown rainforest column
    $trunkH = [Math]::Max(9, [int]($script:h * 0.42));
    $curY   = ($by - 1);
    for ($s = 0; ($s -lt $trunkH); $s++) {
        if (Test-Abort) { return; }
        Draw-CustomTrunk $cx $curY 4 0 $redWoodDk $redWood $redWoodHi;
        $curY--;
        Render-Frame $s;
        Grow-Delay 15;
    }

    $pads = @(
        @{ DX = -14; DY = 0;  RX = 7; RY = 2 },
        @{ DX = 14;  DY = 0;  RX = 7; RY = 2 },
        @{ DX = -7;  DY = -2; RX = 8; RY = 3 },
        @{ DX = 7;   DY = -2; RX = 8; RY = 3 },
        @{ DX = 0;   DY = -4; RX = 9; RY = 3 }
    );
    for ($i = 0; ($i -lt $pads.Count); $i++) {
        if (Test-Abort) { return; }
        $pd = $pads[$i];
        Draw-LeafCluster ($cx + $pd.DX) ($curY + $pd.DY) $pd.RX $pd.RY $false $cMain $cDark $cHi;
        Render-Frame $i;
        Grow-Delay 22;
    }
}

function Grow-Acacia {
    $cx = [int]($script:w / 2);
    $by = ($script:h - 3);

    $gw = [Math]::Min(($script:w - 4), 68);
    Populate-Savanna $cx $by $gw;
    Set-BaseText ($cx - 5) $by ($cSlash + "_" + $sPipe3 + $cPipe + "_" + $cBack) $barkDark;
    Render-Frame 0;

    $trunkH = [Math]::Max(7, [int]($script:h * 0.34));
    $curY   = ($by - 1);
    for ($s = 0; ($s -lt $trunkH); $s++) {
        if (Test-Abort) { return; }
        Draw-TrunkSegment $cx $curY 3 0;
        $curY--;
        Render-Frame $s;
        Grow-Delay 15;
    }

    # Wide V-shaped branches
    for ($step = 1; ($step -le 4); $step++) {
        $y = ($curY - $step);
        Set-BaseCell ($cx - ($step * 3)) $y $cBack  $bark;
        Set-BaseCell ($cx + ($step * 3)) $y $cSlash $bark;
    }

    # Iconic razor-flat Serengeti umbrella canopy
    $canY = ($curY - 5);
    $canW = [Math]::Min(24, [int]($script:w / 3));
    Draw-LeafCluster $cx $canY $canW 3 $true $cypMain $cypDark $cypHi;
    Render-Frame 0;
}

function Grow-Poplar {
    $cx    = [int]($script:w / 2);
    $by    = ($script:h - 3);
    $key   = $leafOrder[$colorIdx];
    $cMain = $leafMain[$key];
    $cDark = $leafDark[$key];
    $cHi   = $leafHi[$key];

    $gw = [Math]::Min(($script:w - 6), 60);
    Populate-Meadow $cx $by $gw;
    Set-BaseText ($cx - 4) $by ($cSlash + "_" + $sPipe3 + "_" + $cBack) $barkDark;
    Render-Frame 0;

    $treeH  = [Math]::Max(16, [int]($script:h * 0.82));
    $trunkH = 3;
    $topY   = [Math]::Max(2, ($by - $treeH));
    for ($y = $by; ($y -gt ($by - $trunkH)); $y--) {
        Set-BaseText ($cx - 1) $y $sPipe3 $bark;
    }

    # Tall columnar Lombardy poplar silhouette
    $folStart = ($by - $trunkH);
    $folH     = [Math]::Max(11, ($folStart - $topY));
    for ($step = 0; ($step -le $folH); $step++) {
        if (Test-Abort) { return; }
        $y    = ($folStart - $step);
        $prog = ($step / [double]$folH);
        $hw   = if ($prog -lt 0.2) { 3 } elseif ($prog -lt 0.7) { 4 } elseif ($prog -lt 0.9) { 2 } else { 1 };
        for ($dx = (-$hw); ($dx -le $hw); $dx++) {
            $ch  = if ($dx -eq (-$hw)) { '(' } elseif ($dx -eq $hw) { ')' } else { $leaves[$rng.Next(0, $leaves.Count)] };
            $col = if ($dx -lt 0) { $cHi } elseif ($dx -eq 0) { $cMain } else { $cDark };
            Set-BaseCell ($cx + $dx) $y $ch $col;
        }
        Render-Frame $step;
        Grow-Delay 14;
    }
    Set-BaseCell $cx ($topY - 1) '^' $cHi;
}

# ---- Apple tree: trunk + branching canopy + red apples ----
function Grow-Apple {
    $cx    = [int]($script:w / 2);
    $by    = ($script:h - 3);
    $key   = $leafOrder[$colorIdx];
    $cMain = $leafMain[$key];
    $cDark = $leafDark[$key];
    $cHi   = $leafHi[$key];

    $gw = [Math]::Min(($script:w - 6), 62);
    Populate-Meadow $cx $by $gw;
    Set-BaseText ($cx - 5) $by ($cSlash + "_" + $cSlash + $sPipe3 + $cPipe + $cBack + "_" + $cBack) $barkDark;
    Render-Frame 0;

    $trunkH = [Math]::Max(6, [int]($script:h * 0.28));
    $curX   = $cx;
    $curY   = ($by - 1);
    for ($s = 0; ($s -lt $trunkH); $s++) {
        if (Test-Abort) { return; }
        $stepX = if (($s -band 1) -eq 0) { -1 } else { 0 };
        $curX += $stepX;
        Draw-TrunkSegment $curX $curY 4 $stepX;
        $curY--;
        Render-Frame $s;
        Grow-Delay 15;
    }

    $tips  = New-Object -TypeName 'System.Collections.Generic.List[object]';
    $nodes = New-Object -TypeName 'System.Collections.Generic.List[object]';
    $dirs  = @(-1, 0, 1);
    $boughL = [Math]::Max(9, [int]($script:h * 0.38));

    for ($dIdx = 0; ($dIdx -lt $dirs.Count); $dIdx++) {
        $tips.Add([PSCustomObject]@{
            X     = ($curX + $dirs[$dIdx]);
            Y     = $curY;
            Life  = $boughL;
            Dir   = $dirs[$dIdx];
            Thick = 2;
        });
    }

    while ($tips.Count -gt 0) {
        if (Test-Abort) { return; }
        for ($i = ($tips.Count - 1); ($i -ge 0); $i--) {
            $t = $tips[$i];
            $t.Life--;
            if (($t.Life -le 0) -or ($t.Y -le 3)) {
                $nodes.Add([PSCustomObject]@{ X = $t.X; Y = $t.Y });
                $tips.RemoveAt($i);
                continue;
            }
            $stepX = [Math]::Max(-1, [Math]::Min(1, ($t.Dir + $rng.Next(-1, 2))));
            $t.X += $stepX;
            $t.Y -= if ($rng.NextDouble() -lt 0.72) { 1 } else { 0 };
            Draw-TrunkSegment $t.X $t.Y $t.Thick $stepX;

            if (($t.Life -gt 3) -and ($tips.Count -lt 15) -and ($rng.NextDouble() -lt 0.24)) {
                $tips.Add([PSCustomObject]@{
                    X     = $t.X;
                    Y     = $t.Y;
                    Life  = [Math]::Max(3, [int]($t.Life * 0.76));
                    Dir   = (-$t.Dir);
                    Thick = 1;
                });
            }
        }
        Render-Frame 0;
        Grow-Delay 15;
    }

    # Red apples hanging among the leaf clusters
    # Draw all leaf clusters first so fruits stay visible on top
    for ($n = 0; ($n -lt $nodes.Count); $n++) {
        if (Test-Abort) { return; }
        $nd = $nodes[$n];
        Draw-LeafCluster $nd.X $nd.Y $rng.Next(6, 9) 3 $false $cMain $cDark $cHi;
        Render-Frame $n;
        Grow-Delay 20;
    }
    # Place apples spread across every cluster, drawn on top so leaves never hide them
    for ($n = 0; ($n -lt $nodes.Count); $n++) {
        if (Test-Abort) { return; }
        $nd = $nodes[$n];
        $fr = $rng.NextDouble();
        $ch = if ($fr -lt 0.6) { $symApple } elseif ($fr -lt 0.8) { $symAppleHi } else { '●' };
        $fx = $nd.X + $rng.Next(-4, 5);
        $fy = $nd.Y + $rng.Next(-3, 2);
        Set-BaseCell $fx $fy $ch $fruitRed;
        Set-BaseCell ($fx + 1) $fy $symAppleHi $fruitRedHi;
        Render-Frame $n;
        Grow-Delay 6;
    }

    for ($p = 0; ($p -lt 14); $p++) {
        $script:particles.Add([PSCustomObject]@{
            Kind  = "petal";
            X     = [double]$rng.Next(3, ($script:w - 3));
            Y     = [double]$rng.Next(2, ($script:h - 5));
            VX    = (0.30 + ($rng.NextDouble() * 0.25));
            VY    = (0.22 + ($rng.NextDouble() * 0.15));
            Ch    = if (($p -band 1) -eq 0) { ',' } else { '*' };
            Col   = if (($p -band 2) -eq 0) { $fruitRedHi } else { $fruitRed };
            Phase = $rng.Next(0, 8);
        });
    }
}

# ---- Orange tree: orange fruit among green/citrus canopy ----
function Grow-Orange {
    $cx    = [int]($script:w / 2);
    $by    = ($script:h - 3);
    $key   = $leafOrder[$colorIdx];
    $cMain = $leafMain[$key];
    $cDark = $leafDark[$key];
    $cHi   = $leafHi[$key];

    $gw = [Math]::Min(($script:w - 6), 62);
    Populate-Meadow $cx $by $gw;
    Set-BaseText ($cx - 5) $by ($cSlash + "_" + $cSlash + $sPipe3 + $cPipe + $cBack + "_" + $cBack) $barkDark;
    Render-Frame 0;

    $trunkH = [Math]::Max(6, [int]($script:h * 0.28));
    $curX   = $cx;
    $curY   = ($by - 1);
    for ($s = 0; ($s -lt $trunkH); $s++) {
        if (Test-Abort) { return; }
        $stepX = if (($s -band 1) -eq 0) { -1 } else { 0 };
        $curX += $stepX;
        Draw-TrunkSegment $curX $curY 4 $stepX;
        $curY--;
        Render-Frame $s;
        Grow-Delay 15;
    }

    $tips  = New-Object -TypeName 'System.Collections.Generic.List[object]';
    $nodes = New-Object -TypeName 'System.Collections.Generic.List[object]';
    $dirs  = @(-1, 0, 1);
    $boughL = [Math]::Max(9, [int]($script:h * 0.38));

    for ($dIdx = 0; ($dIdx -lt $dirs.Count); $dIdx++) {
        $tips.Add([PSCustomObject]@{
            X     = ($curX + $dirs[$dIdx]);
            Y     = $curY;
            Life  = $boughL;
            Dir   = $dirs[$dIdx];
            Thick = 2;
        });
    }

    while ($tips.Count -gt 0) {
        if (Test-Abort) { return; }
        for ($i = ($tips.Count - 1); ($i -ge 0); $i--) {
            $t = $tips[$i];
            $t.Life--;
            if (($t.Life -le 0) -or ($t.Y -le 3)) {
                $nodes.Add([PSCustomObject]@{ X = $t.X; Y = $t.Y });
                $tips.RemoveAt($i);
                continue;
            }
            $stepX = [Math]::Max(-1, [Math]::Min(1, ($t.Dir + $rng.Next(-1, 2))));
            $t.X += $stepX;
            $t.Y -= if ($rng.NextDouble() -lt 0.72) { 1 } else { 0 };
            Draw-TrunkSegment $t.X $t.Y $t.Thick $stepX;

            if (($t.Life -gt 3) -and ($tips.Count -lt 15) -and ($rng.NextDouble() -lt 0.24)) {
                $tips.Add([PSCustomObject]@{
                    X     = $t.X;
                    Y     = $t.Y;
                    Life  = [Math]::Max(3, [int]($t.Life * 0.76));
                    Dir   = (-$t.Dir);
                    Thick = 1;
                });
            }
        }
        Render-Frame 0;
        Grow-Delay 15;
    }

    # Oranges hanging among the leaf clusters
    # Draw all leaf clusters first so fruits stay visible on top
    for ($n = 0; ($n -lt $nodes.Count); $n++) {
        if (Test-Abort) { return; }
        $nd = $nodes[$n];
        Draw-LeafCluster $nd.X $nd.Y $rng.Next(6, 9) 3 $false $cMain $cDark $cHi;
        Render-Frame $n;
        Grow-Delay 20;
    }
    # Place oranges spread across every cluster, drawn on top so leaves never hide them
    for ($n = 0; ($n -lt $nodes.Count); $n++) {
        if (Test-Abort) { return; }
        $nd = $nodes[$n];
        $fr = $rng.NextDouble();
        $ch = if ($fr -lt 0.6) { $symOrange } elseif ($fr -lt 0.8) { $symOrangeHi } else { '●' };
        $fx = $nd.X + $rng.Next(-4, 5);
        $fy = $nd.Y + $rng.Next(-3, 2);
        Set-BaseCell $fx $fy $ch $fruitOrange;
        Set-BaseCell ($fx + 1) $fy $symOrangeHi $fruitOrangeHi;
        Render-Frame $n;
        Grow-Delay 6;
    }

    for ($p = 0; ($p -lt 14); $p++) {
        $script:particles.Add([PSCustomObject]@{
            Kind  = "petal";
            X     = [double]$rng.Next(3, ($script:w - 3));
            Y     = [double]$rng.Next(2, ($script:h - 5));
            VX    = (0.30 + ($rng.NextDouble() * 0.25));
            VY    = (0.22 + ($rng.NextDouble() * 0.15));
            Ch    = if (($p -band 1) -eq 0) { ',' } else { '*' };
            Col   = if (($p -band 2) -eq 0) { $fruitOrangeHi } else { $fruitOrange };
            Phase = $rng.Next(0, 8);
        });
    }
}

# ---- Pear tree: greenish-yellow pears ----
function Grow-Pear {
    $cx    = [int]($script:w / 2);
    $by    = ($script:h - 3);
    $key   = $leafOrder[$colorIdx];
    $cMain = $leafMain[$key];
    $cDark = $leafDark[$key];
    $cHi   = $leafHi[$key];

    $gw = [Math]::Min(($script:w - 6), 62);
    Populate-Meadow $cx $by $gw;
    Set-BaseText ($cx - 5) $by ($cSlash + "_" + $cSlash + $sPipe3 + $cPipe + $cBack + "_" + $cBack) $barkDark;
    Render-Frame 0;

    $trunkH = [Math]::Max(6, [int]($script:h * 0.28));
    $curX   = $cx;
    $curY   = ($by - 1);
    for ($s = 0; ($s -lt $trunkH); $s++) {
        if (Test-Abort) { return; }
        $stepX = if (($s -band 1) -eq 0) { -1 } else { 0 };
        $curX += $stepX;
        Draw-TrunkSegment $curX $curY 4 $stepX;
        $curY--;
        Render-Frame $s;
        Grow-Delay 15;
    }

    $tips  = New-Object -TypeName 'System.Collections.Generic.List[object]';
    $nodes = New-Object -TypeName 'System.Collections.Generic.List[object]';
    $dirs  = @(-1, 0, 1);
    $boughL = [Math]::Max(9, [int]($script:h * 0.38));

    for ($dIdx = 0; ($dIdx -lt $dirs.Count); $dIdx++) {
        $tips.Add([PSCustomObject]@{
            X     = ($curX + $dirs[$dIdx]);
            Y     = $curY;
            Life  = $boughL;
            Dir   = $dirs[$dIdx];
            Thick = 2;
        });
    }

    while ($tips.Count -gt 0) {
        if (Test-Abort) { return; }
        for ($i = ($tips.Count - 1); ($i -ge 0); $i--) {
            $t = $tips[$i];
            $t.Life--;
            if (($t.Life -le 0) -or ($t.Y -le 3)) {
                $nodes.Add([PSCustomObject]@{ X = $t.X; Y = $t.Y });
                $tips.RemoveAt($i);
                continue;
            }
            $stepX = [Math]::Max(-1, [Math]::Min(1, ($t.Dir + $rng.Next(-1, 2))));
            $t.X += $stepX;
            $t.Y -= if ($rng.NextDouble() -lt 0.72) { 1 } else { 0 };
            Draw-TrunkSegment $t.X $t.Y $t.Thick $stepX;

            if (($t.Life -gt 3) -and ($tips.Count -lt 15) -and ($rng.NextDouble() -lt 0.24)) {
                $tips.Add([PSCustomObject]@{
                    X     = $t.X;
                    Y     = $t.Y;
                    Life  = [Math]::Max(3, [int]($t.Life * 0.76));
                    Dir   = (-$t.Dir);
                    Thick = 1;
                });
            }
        }
        Render-Frame 0;
        Grow-Delay 15;
    }

    # Pears hanging among the leaf clusters
    # Draw all leaf clusters first so fruits stay visible on top
    for ($n = 0; ($n -lt $nodes.Count); $n++) {
        if (Test-Abort) { return; }
        $nd = $nodes[$n];
        Draw-LeafCluster $nd.X $nd.Y $rng.Next(6, 9) 3 $false $cMain $cDark $cHi;
        Render-Frame $n;
        Grow-Delay 20;
    }
    # Place pears spread across every cluster, drawn on top so leaves never hide them
    for ($n = 0; ($n -lt $nodes.Count); $n++) {
        if (Test-Abort) { return; }
        $nd = $nodes[$n];
        $fr = $rng.NextDouble();
        $ch = if ($fr -lt 0.6) { $symPear } elseif ($fr -lt 0.8) { $symPearHi } else { '●' };
        $fx = $nd.X + $rng.Next(-4, 5);
        $fy = $nd.Y + $rng.Next(-3, 2);
        Set-BaseCell $fx $fy $ch $fruitOrange;
        Set-BaseCell ($fx + 1) $fy $symPearHi $fruitOrangeHi;
        Render-Frame $n;
        Grow-Delay 6;
    }

    for ($p = 0; ($p -lt 14); $p++) {
        $script:particles.Add([PSCustomObject]@{
            Kind  = "petal";
            X     = [double]$rng.Next(3, ($script:w - 3));
            Y     = [double]$rng.Next(2, ($script:h - 5));
            VX    = (0.30 + ($rng.NextDouble() * 0.25));
            VY    = (0.22 + ($rng.NextDouble() * 0.15));
            Ch    = if (($p -band 1) -eq 0) { ',' } else { '*' };
            Col   = if (($p -band 2) -eq 0) { $fruitOrangeHi } else { $fruitOrange };
            Phase = $rng.Next(0, 8);
        });
    }
}

# ---- Plum tree: deep purple plums ----
function Grow-Plum {
    $cx    = [int]($script:w / 2);
    $by    = ($script:h - 3);
    $key   = $leafOrder[$colorIdx];
    $cMain = $leafMain[$key];
    $cDark = $leafDark[$key];
    $cHi   = $leafHi[$key];

    $gw = [Math]::Min(($script:w - 6), 62);
    Populate-Meadow $cx $by $gw;
    Set-BaseText ($cx - 5) $by ($cSlash + "_" + $cSlash + $sPipe3 + $cPipe + $cBack + "_" + $cBack) $barkDark;
    Render-Frame 0;

    $trunkH = [Math]::Max(6, [int]($script:h * 0.28));
    $curX   = $cx;
    $curY   = ($by - 1);
    for ($s = 0; ($s -lt $trunkH); $s++) {
        if (Test-Abort) { return; }
        $stepX = if (($s -band 1) -eq 0) { -1 } else { 0 };
        $curX += $stepX;
        Draw-TrunkSegment $curX $curY 4 $stepX;
        $curY--;
        Render-Frame $s;
        Grow-Delay 15;
    }

    $tips  = New-Object -TypeName 'System.Collections.Generic.List[object]';
    $nodes = New-Object -TypeName 'System.Collections.Generic.List[object]';
    $dirs  = @(-1, 0, 1);
    $boughL = [Math]::Max(9, [int]($script:h * 0.38));

    for ($dIdx = 0; ($dIdx -lt $dirs.Count); $dIdx++) {
        $tips.Add([PSCustomObject]@{
            X     = ($curX + $dirs[$dIdx]);
            Y     = $curY;
            Life  = $boughL;
            Dir   = $dirs[$dIdx];
            Thick = 2;
        });
    }

    while ($tips.Count -gt 0) {
        if (Test-Abort) { return; }
        for ($i = ($tips.Count - 1); ($i -ge 0); $i--) {
            $t = $tips[$i];
            $t.Life--;
            if (($t.Life -le 0) -or ($t.Y -le 3)) {
                $nodes.Add([PSCustomObject]@{ X = $t.X; Y = $t.Y });
                $tips.RemoveAt($i);
                continue;
            }
            $stepX = [Math]::Max(-1, [Math]::Min(1, ($t.Dir + $rng.Next(-1, 2))));
            $t.X += $stepX;
            $t.Y -= if ($rng.NextDouble() -lt 0.72) { 1 } else { 0 };
            Draw-TrunkSegment $t.X $t.Y $t.Thick $stepX;

            if (($t.Life -gt 3) -and ($tips.Count -lt 15) -and ($rng.NextDouble() -lt 0.24)) {
                $tips.Add([PSCustomObject]@{
                    X     = $t.X;
                    Y     = $t.Y;
                    Life  = [Math]::Max(3, [int]($t.Life * 0.76));
                    Dir   = (-$t.Dir);
                    Thick = 1;
                });
            }
        }
        Render-Frame 0;
        Grow-Delay 15;
    }

    # Plums hanging among the leaf clusters
    # Draw all leaf clusters first so fruits stay visible on top
    for ($n = 0; ($n -lt $nodes.Count); $n++) {
        if (Test-Abort) { return; }
        $nd = $nodes[$n];
        Draw-LeafCluster $nd.X $nd.Y $rng.Next(6, 9) 3 $false $cMain $cDark $cHi;
        Render-Frame $n;
        Grow-Delay 20;
    }
    # Place plums spread across every cluster, drawn on top so leaves never hide them
    for ($n = 0; ($n -lt $nodes.Count); $n++) {
        if (Test-Abort) { return; }
        $nd = $nodes[$n];
        $fr = $rng.NextDouble();
        $ch = if ($fr -lt 0.6) { $symPlum } elseif ($fr -lt 0.8) { $symPlumHi } else { '●' };
        $fx = $nd.X + $rng.Next(-4, 5);
        $fy = $nd.Y + $rng.Next(-3, 2);
        Set-BaseCell $fx $fy $ch $fruitRed;
        Set-BaseCell ($fx + 1) $fy $symPlumHi $fruitRedHi;
        Render-Frame $n;
        Grow-Delay 6;
    }

    for ($p = 0; ($p -lt 14); $p++) {
        $script:particles.Add([PSCustomObject]@{
            Kind  = "petal";
            X     = [double]$rng.Next(3, ($script:w - 3));
            Y     = [double]$rng.Next(2, ($script:h - 5));
            VX    = (0.30 + ($rng.NextDouble() * 0.25));
            VY    = (0.22 + ($rng.NextDouble() * 0.15));
            Ch    = if (($p -band 1) -eq 0) { ',' } else { '*' };
            Col   = if (($p -band 2) -eq 0) { $flowerMag } else { $flowerPur };
            Phase = $rng.Next(0, 8);
        });
    }
}

# ---- Lemon tree: bright yellow lemons ----
function Grow-Lemon {
    $cx    = [int]($script:w / 2);
    $by    = ($script:h - 3);
    $key   = $leafOrder[$colorIdx];
    $cMain = $leafMain[$key];
    $cDark = $leafDark[$key];
    $cHi   = $leafHi[$key];

    $gw = [Math]::Min(($script:w - 6), 62);
    Populate-Meadow $cx $by $gw;
    Set-BaseText ($cx - 5) $by ($cSlash + "_" + $cSlash + $sPipe3 + $cPipe + $cBack + "_" + $cBack) $barkDark;
    Render-Frame 0;

    $trunkH = [Math]::Max(6, [int]($script:h * 0.28));
    $curX   = $cx;
    $curY   = ($by - 1);
    for ($s = 0; ($s -lt $trunkH); $s++) {
        if (Test-Abort) { return; }
        $stepX = if (($s -band 1) -eq 0) { -1 } else { 0 };
        $curX += $stepX;
        Draw-TrunkSegment $curX $curY 4 $stepX;
        $curY--;
        Render-Frame $s;
        Grow-Delay 15;
    }

    $tips  = New-Object -TypeName 'System.Collections.Generic.List[object]';
    $nodes = New-Object -TypeName 'System.Collections.Generic.List[object]';
    $dirs  = @(-1, 0, 1);
    $boughL = [Math]::Max(9, [int]($script:h * 0.38));

    for ($dIdx = 0; ($dIdx -lt $dirs.Count); $dIdx++) {
        $tips.Add([PSCustomObject]@{
            X     = ($curX + $dirs[$dIdx]);
            Y     = $curY;
            Life  = $boughL;
            Dir   = $dirs[$dIdx];
            Thick = 2;
        });
    }

    while ($tips.Count -gt 0) {
        if (Test-Abort) { return; }
        for ($i = ($tips.Count - 1); ($i -ge 0); $i--) {
            $t = $tips[$i];
            $t.Life--;
            if (($t.Life -le 0) -or ($t.Y -le 3)) {
                $nodes.Add([PSCustomObject]@{ X = $t.X; Y = $t.Y });
                $tips.RemoveAt($i);
                continue;
            }
            $stepX = [Math]::Max(-1, [Math]::Min(1, ($t.Dir + $rng.Next(-1, 2))));
            $t.X += $stepX;
            $t.Y -= if ($rng.NextDouble() -lt 0.72) { 1 } else { 0 };
            Draw-TrunkSegment $t.X $t.Y $t.Thick $stepX;

            if (($t.Life -gt 3) -and ($tips.Count -lt 15) -and ($rng.NextDouble() -lt 0.24)) {
                $tips.Add([PSCustomObject]@{
                    X     = $t.X;
                    Y     = $t.Y;
                    Life  = [Math]::Max(3, [int]($t.Life * 0.76));
                    Dir   = (-$t.Dir);
                    Thick = 1;
                });
            }
        }
        Render-Frame 0;
        Grow-Delay 15;
    }

    # Lemons hanging among the leaf clusters
    # Draw all leaf clusters first so fruits stay visible on top
    for ($n = 0; ($n -lt $nodes.Count); $n++) {
        if (Test-Abort) { return; }
        $nd = $nodes[$n];
        Draw-LeafCluster $nd.X $nd.Y $rng.Next(6, 9) 3 $false $cMain $cDark $cHi;
        Render-Frame $n;
        Grow-Delay 20;
    }
    # Place lemons spread across every cluster, drawn on top so leaves never hide them
    for ($n = 0; ($n -lt $nodes.Count); $n++) {
        if (Test-Abort) { return; }
        $nd = $nodes[$n];
        $fr = $rng.NextDouble();
        $ch = if ($fr -lt 0.6) { $symLemon } elseif ($fr -lt 0.8) { $symLemonHi } else { '◆' };
        $fx = $nd.X + $rng.Next(-4, 5);
        $fy = $nd.Y + $rng.Next(-3, 2);
        Set-BaseCell $fx $fy $ch $flowerYel;
        Set-BaseCell ($fx + 1) $fy $symLemonHi $sunflY;
        Render-Frame $n;
        Grow-Delay 6;
    }

    for ($p = 0; ($p -lt 14); $p++) {
        $script:particles.Add([PSCustomObject]@{
            Kind  = "petal";
            X     = [double]$rng.Next(3, ($script:w - 3));
            Y     = [double]$rng.Next(2, ($script:h - 5));
            VX    = (0.30 + ($rng.NextDouble() * 0.25));
            VY    = (0.22 + ($rng.NextDouble() * 0.15));
            Ch    = if (($p -band 1) -eq 0) { ',' } else { '*' };
            Col   = if (($p -band 2) -eq 0) { $sunflY } else { $flowerYel };
            Phase = $rng.Next(0, 8);
        });
    }
}

# ---- Peach tree: soft pink peaches ----
function Grow-Peach {
    $cx    = [int]($script:w / 2);
    $by    = ($script:h - 3);
    $key   = $leafOrder[$colorIdx];
    $cMain = $leafMain[$key];
    $cDark = $leafDark[$key];
    $cHi   = $leafHi[$key];

    $gw = [Math]::Min(($script:w - 6), 62);
    Populate-Meadow $cx $by $gw;
    Set-BaseText ($cx - 5) $by ($cSlash + "_" + $cSlash + $sPipe3 + $cPipe + $cBack + "_" + $cBack) $barkDark;
    Render-Frame 0;

    $trunkH = [Math]::Max(6, [int]($script:h * 0.28));
    $curX   = $cx;
    $curY   = ($by - 1);
    for ($s = 0; ($s -lt $trunkH); $s++) {
        if (Test-Abort) { return; }
        $stepX = if (($s -band 1) -eq 0) { -1 } else { 0 };
        $curX += $stepX;
        Draw-TrunkSegment $curX $curY 4 $stepX;
        $curY--;
        Render-Frame $s;
        Grow-Delay 15;
    }

    $tips  = New-Object -TypeName 'System.Collections.Generic.List[object]';
    $nodes = New-Object -TypeName 'System.Collections.Generic.List[object]';
    $dirs  = @(-1, 0, 1);
    $boughL = [Math]::Max(9, [int]($script:h * 0.38));

    for ($dIdx = 0; ($dIdx -lt $dirs.Count); $dIdx++) {
        $tips.Add([PSCustomObject]@{
            X     = ($curX + $dirs[$dIdx]);
            Y     = $curY;
            Life  = $boughL;
            Dir   = $dirs[$dIdx];
            Thick = 2;
        });
    }

    while ($tips.Count -gt 0) {
        if (Test-Abort) { return; }
        for ($i = ($tips.Count - 1); ($i -ge 0); $i--) {
            $t = $tips[$i];
            $t.Life--;
            if (($t.Life -le 0) -or ($t.Y -le 3)) {
                $nodes.Add([PSCustomObject]@{ X = $t.X; Y = $t.Y });
                $tips.RemoveAt($i);
                continue;
            }
            $stepX = [Math]::Max(-1, [Math]::Min(1, ($t.Dir + $rng.Next(-1, 2))));
            $t.X += $stepX;
            $t.Y -= if ($rng.NextDouble() -lt 0.72) { 1 } else { 0 };
            Draw-TrunkSegment $t.X $t.Y $t.Thick $stepX;

            if (($t.Life -gt 3) -and ($tips.Count -lt 15) -and ($rng.NextDouble() -lt 0.24)) {
                $tips.Add([PSCustomObject]@{
                    X     = $t.X;
                    Y     = $t.Y;
                    Life  = [Math]::Max(3, [int]($t.Life * 0.76));
                    Dir   = (-$t.Dir);
                    Thick = 1;
                });
            }
        }
        Render-Frame 0;
        Grow-Delay 15;
    }

    # Peaches hanging among the leaf clusters
    # Draw all leaf clusters first so fruits stay visible on top
    for ($n = 0; ($n -lt $nodes.Count); $n++) {
        if (Test-Abort) { return; }
        $nd = $nodes[$n];
        Draw-LeafCluster $nd.X $nd.Y $rng.Next(6, 9) 3 $false $cMain $cDark $cHi;
        Render-Frame $n;
        Grow-Delay 20;
    }
    # Place peaches spread across every cluster, drawn on top so leaves never hide them
    for ($n = 0; ($n -lt $nodes.Count); $n++) {
        if (Test-Abort) { return; }
        $nd = $nodes[$n];
        $fr = $rng.NextDouble();
        $ch = if ($fr -lt 0.6) { $symPeach } elseif ($fr -lt 0.8) { $symPeachHi } else { '●' };
        $fx = $nd.X + $rng.Next(-4, 5);
        $fy = $nd.Y + $rng.Next(-3, 2);
        Set-BaseCell $fx $fy $ch $flowerPink;
        Set-BaseCell ($fx + 1) $fy $symPeachHi $fruitRedHi;
        Render-Frame $n;
        Grow-Delay 6;
    }

    for ($p = 0; ($p -lt 14); $p++) {
        $script:particles.Add([PSCustomObject]@{
            Kind  = "petal";
            X     = [double]$rng.Next(3, ($script:w - 3));
            Y     = [double]$rng.Next(2, ($script:h - 5));
            VX    = (0.30 + ($rng.NextDouble() * 0.25));
            VY    = (0.22 + ($rng.NextDouble() * 0.15));
            Ch    = if (($p -band 1) -eq 0) { ',' } else { '*' };
            Col   = if (($p -band 2) -eq 0) { $fruitRedHi } else { $flowerPink };
            Phase = $rng.Next(0, 8);
        });
    }
}

# =====================================================================
# HOUSE PLANTS: big, solid, potted. Sizes follow the window.
# Cells are about 2:1, so horizontal distances are doubled.
# =====================================================================

# pot plus soil; returns the soil row and the free height/half-width for foliage
function New-Pot([string]$col, [string]$rim) {
    $cx = [int]($script:w / 2);
    $by = ($script:h - 3);
    $ph = [int][Math]::Max(4, [Math]::Floor($by * 0.20));
    $half = [int][Math]::Min($ph * 2, [Math]::Floor($script:w / 4));
    $top = $by - $ph + 1;
    for ($i = 0; $i -lt $ph; $i++) {
        $y = $by - $i;
        $hw = $half - [int][Math]::Floor(($ph - 1 - $i) * 0.7);
        $c = $col; if ($i -eq ($ph - 1)) { $hw = $half + 1; $c = $rim; }
        for ($x = -$hw; $x -le $hw; $x++) {
            $ch = [char]'█';
            if (($x -gt ($hw * 0.55)) -and ($i -lt ($ph - 1))) { $ch = [char]'▓'; }
            if (($i -eq [int]($ph / 2)) -and ((($x + 100) % 4) -eq 0)) { $ch = [char]'◆'; }
            $cc = $c; if ($ch -eq [char]'◆') { $cc = $rim; }
            Set-BaseCell ($cx + $x) $y $ch $cc;
        }
        Render-Frame 0; Grow-Delay 25;
    }
    for ($x = -$half + 1; $x -le ($half - 1); $x++) { Set-BaseCell ($cx + $x) ($top - 1) '▄' $barkDark; }
    $H = $top - 3;
    return [PSCustomObject]@{ X = $cx; Y = ($top - 2); H = $H; W = [int][Math]::Min($H * 1.5, ($script:w / 2) - 3) };
}

# curved line from (x0,y0) to (x2,y2) bending towards (x1,y1); thickness tapers to the tip
function Add-Curve($x0, $y0, $x1, $y1, $x2, $y2, [int]$thick, [string]$col) {
    $n = [int]([Math]::Abs($x2 - $x0) + [Math]::Abs($y2 - $y0) + [Math]::Abs($y1 - $y0)) + 2;
    for ($i = 0; $i -le $n; $i++) {
        $t = $i / [double]$n; $m = 1.0 - $t;
        $x = [int][Math]::Round(($m * $m * $x0) + (2 * $m * $t * $x1) + ($t * $t * $x2));
        $y = [int][Math]::Round(($m * $m * $y0) + (2 * $m * $t * $y1) + ($t * $t * $y2));
        $k = [int][Math]::Ceiling($thick * $m);
        if ($k -le 1) { Set-BaseCell $x $y '█' $col; }
        else { for ($j = 0; $j -lt $k; $j++) { Set-BaseCell ($x + $j - [int]($k / 2)) $y '█' $col; } }
    }
}

# filled oval leaf starting at (x,y), pointing at angle deg (-90 = up), with a midrib.
# shape: "oval", "split" (monstera cuts)
function Add-Leaf($x, $y, [double]$deg, [double]$len, [double]$wid, [string]$col, [string]$rib, [string]$shape = "oval") {
    $a = $deg * [Math]::PI / 180.0;
    $c = [Math]::Cos($a); $s = [Math]::Sin($a);
    $r = [int][Math]::Ceiling($len);
    for ($dy = -$r; $dy -le $r; $dy++) {
        for ($dx = -2 * $r; $dx -le (2 * $r); $dx++) {
            $u = $dx / 2.0;
            $along = (($u * $c) + ($dy * $s)) / $len;
            $across = (($dy * $c) - ($u * $s)) / $wid;
            $e = (4 * ($along - 0.5) * ($along - 0.5)) + ($across * $across);
            if ($e -gt 1.0) { continue; }
            $gap = (($shape -eq "split") -and ([Math]::Abs($across) -gt 0.35) -and ((([Math]::Abs($along * 4.5 - [Math]::Abs($across))) % 1.0) -lt 0.22));
            if ($gap) { continue; }
            $ch = '█'; $cc = $col;
            if (([Math]::Abs($across) * $wid) -lt 0.45) { $ch = '▓'; $cc = $rib; }
            Set-BaseCell ([int]$x + $dx) ([int]$y + $dy) $ch $cc;
        }
    }
    Render-Frame 0; Grow-Delay 45;
}

function Grow-Monstera {
    $p = New-Pot $redWood $redWoodHi;
    $l = $p.H * 0.42;
    foreach ($q in @(@(0.0, 0.62, -90), @(-0.55, 0.48, -160), @(0.55, 0.50, -20), @(-0.35, 0.20, 165), @(0.35, 0.18, 15), @(-0.15, 0.40, -125), @(0.18, 0.35, -55))) {
        if (Test-Abort) { return; }
        $tx = $p.X + [int]($q[0] * $p.W); $ty = $p.Y - [int]($q[1] * $p.H);
        Add-Curve $p.X $p.Y $p.X $ty $tx $ty 1 $houseDark;
        Add-Leaf $tx $ty $q[2] $l ($l * 0.42) $houseGreen $houseDark "split";
    }
}

function Grow-FiddleLeaf {
    $p = New-Pot $birchGray $birchWhite;
    Add-Curve $p.X $p.Y ($p.X + 2) ($p.Y - $p.H / 2) $p.X ($p.Y - $p.H * 0.75) 3 $bark;
    $l = [Math]::Max(3.0, $p.H * 0.28);
    for ($i = 0; $i -lt 8; $i++) {
        if (Test-Abort) { return; }
        $side = if ($i % 2) { 1 } else { -1 };
        $y = $p.Y - [int]($p.H * (0.20 + $i * 0.075));
        Add-Leaf ($p.X + $side) $y $(if ($side -gt 0) { -20 - $i * 3 } else { -160 + $i * 3 }) $l ($l * 0.40) $(if ($i % 3) { $cypMain } else { $cypHi }) $cypDark;
    }
    Add-Leaf $p.X ($p.Y - [int]($p.H * 0.72)) -90 $l ($l * 0.38) $cypHi $cypDark;
}

function Grow-RubberPlant {
    $p = New-Pot $sand $sandDark;
    Add-Curve $p.X $p.Y $p.X ($p.Y - $p.H / 2) ($p.X - 1) ($p.Y - $p.H * 0.78) 2 $barkDark;
    $l = [Math]::Max(3.0, $p.H * 0.26);
    for ($i = 0; $i -lt 8; $i++) {
        if (Test-Abort) { return; }
        $side = if ($i % 2) { 1 } else { -1 };
        $y = $p.Y - [int]($p.H * (0.14 + $i * 0.085));
        Add-Leaf ($p.X + $side) $y $(if ($side -gt 0) { -28 } else { -152 }) $l ($l * 0.34) $cypDark $redWoodHi;
    }
    Add-Leaf $p.X ($p.Y - [int]($p.H * 0.76)) -90 ($l * 0.9) ($l * 0.2) $redWood $redWoodHi;
}

function Grow-PeaceLily {
    $p = New-Pot $potBody $potRim;
    $l = $p.H * 0.55;
    foreach ($a in @(-168, -12, -145, -35, -122, -58, -100, -80)) {
        if (Test-Abort) { return; }
        Add-Leaf $p.X $p.Y $a $l ($l * 0.17) $(if ($a % 5) { $houseGreen } else { $cypMain }) $houseDark;
    }
    foreach ($q in @(@(-0.30, 0.82), @(0.05, 0.98), @(0.36, 0.72))) {
        $tx = $p.X + [int]($q[0] * $p.W); $ty = $p.Y - [int]($q[1] * $p.H);
        Add-Curve $p.X $p.Y $p.X ($ty + 3) $tx $ty 1 $houseDark;
        Add-Leaf $tx ($ty + 2) -90 ([Math]::Max(4.0, $p.H * 0.24)) ([Math]::Max(1.6, $p.H * 0.09)) $flowerWhite $flowerYel;
    }
}

function Grow-SnakePlant {
    $p = New-Pot $stone $birchWhite;
    $i = 0;
    foreach ($q in @(@(-0.42, 0.62), @(0.44, 0.58), @(-0.25, 0.85), @(0.27, 0.80), @(0.02, 1.0), @(-0.10, 0.55), @(0.13, 0.48))) {
        if (Test-Abort) { return; }
        $tx = $p.X + [int]($q[0] * $p.W); $ty = $p.Y - [int]($q[1] * $p.H);
        $mx = $p.X + [int]($q[0] * $p.W * 0.45); $my = ($p.Y + $ty) / 2;
        Add-Curve $p.X $p.Y $mx $my $tx $ty 7 $sunflY;
        Add-Curve $p.X $p.Y $mx $my $tx $ty 5 $(if ($i % 2) { $cypMain } else { $cypDark });
        $i++; Render-Frame 0; Grow-Delay 70;
    }
}

function Grow-Aloe {
    $p = New-Pot $mesaDark $mesa;
    foreach ($q in @(@(-0.85, 0.30), @(0.85, 0.30), @(-0.65, 0.60), @(0.65, 0.62), @(-0.35, 0.85), @(0.35, 0.82), @(0.0, 0.95), @(-0.20, 0.45), @(0.22, 0.42))) {
        if (Test-Abort) { return; }
        $tx = $p.X + [int]($q[0] * $p.W); $ty = $p.Y - [int]($q[1] * $p.H);
        $mx = $p.X + [int]($q[0] * $p.W * 0.35); $my = $p.Y - [int]($q[1] * $p.H * 0.45);
        Add-Curve $p.X $p.Y $mx $my $tx $ty 6 $agaveCol;
        Add-Curve $p.X $p.Y $mx $my $tx $ty 2 $bambooHi;
        Render-Frame 0; Grow-Delay 60;
    }
}

function Grow-SpiderPlant {
    $p = New-Pot $flowerPur $wistHi;
    for ($i = 0; $i -lt 18; $i++) {
        if (Test-Abort) { return; }
        $f = -1.0 + (2.0 * $i / 17.0);
        $tx = $p.X + [int]($f * $p.W);
        $peak = $p.Y - [int]($p.H * (1.5 - [Math]::Abs($f) * 0.5));
        $ty = $p.Y - [int]($p.H * (0.55 - [Math]::Abs($f) * 0.5));
        $mx = $p.X + [int]($f * $p.W * 0.4);
        Add-Curve $p.X $p.Y $mx $peak $tx $ty 3 $(if ($i % 2) { $houseGreen } else { $bambooHi });
        Render-Frame 0; Grow-Delay 35;
    }
    foreach ($s in @(-1, 1)) { Set-BaseText ($p.X + $s * ($p.W - 3) - 1) ($p.Y + 1) '\|/' $houseGreen; Set-BaseText ($p.X + $s * ($p.W - 3) - 1) ($p.Y + 2) '/|\' $houseDark; }
}

function Grow-Pothos {
    $p = New-Pot $bambooDark $bambooCol;
    $l = [Math]::Max(2.5, $p.H * 0.17);
    $n = 0;
    foreach ($q in @(@(-0.9, 0.10), @(0.9, 0.05), @(-0.7, 0.55), @(0.72, 0.60), @(-0.38, 0.85), @(0.35, 0.88), @(0.0, 0.70))) {
        if (Test-Abort) { return; }
        $tx = $p.X + [int]($q[0] * $p.W); $ty = $p.Y - [int]($q[1] * $p.H);
        $mx = $p.X + [int]($q[0] * $p.W * 0.5); $my = $p.Y - [int](($q[1] + 0.3) * $p.H);
        Add-Curve $p.X $p.Y $mx $my $tx $ty 1 $houseDark;
        foreach ($t in @(0.4, 0.7, 1.0)) {
            $m = 1 - $t;
            $x = ($m * $m * $p.X) + (2 * $m * $t * $mx) + ($t * $t * $tx);
            $y = ($m * $m * $p.Y) + (2 * $m * $t * $my) + ($t * $t * $ty);
            $n++;
            Add-Leaf ([int]$x) ([int]$y) $(if ($q[0] -lt 0) { 150 - ($n % 3) * 30 } else { 30 + ($n % 3) * 30 }) $l ($l * 0.45) $(if ($n % 3) { $houseGreen } else { $bambooHi }) $sunflY;
        }
    }
}

function Grow-ZZPlant {
    $p = New-Pot $hudDim $birchGray;
    $l = [Math]::Max(2.5, $p.H * 0.14);
    foreach ($q in @(@(-0.75, 0.60), @(0.75, 0.63), @(-0.42, 0.88), @(0.40, 0.92), @(0.0, 0.96))) {
        if (Test-Abort) { return; }
        $tx = $p.X + [int]($q[0] * $p.W); $ty = $p.Y - [int]($q[1] * $p.H);
        $mx = $p.X + [int]($q[0] * $p.W * 0.2); $my = $p.Y - [int]($q[1] * $p.H * 0.7);
        Add-Curve $p.X $p.Y $mx $my $tx $ty 2 $cypDark;
        foreach ($t in @(0.35, 0.55, 0.75, 0.95)) {
            $m = 1 - $t;
            $x = [int](($m * $m * $p.X) + (2 * $m * $t * $mx) + ($t * $t * $tx));
            $y = [int](($m * $m * $p.Y) + (2 * $m * $t * $my) + ($t * $t * $ty));
            Add-Leaf $x $y -25 $l ($l * 0.38) $cypHi $cypMain;
            Add-Leaf $x $y -155 $l ($l * 0.38) $cypMain $cypDark;
        }
    }
}

function Grow-Jade {
    $p = New-Pot $redWoodDk $redWood;
    Add-Curve $p.X $p.Y $p.X ($p.Y - $p.H * 0.2) $p.X ($p.Y - $p.H * 0.35) 5 $oliveBark;
    $l = [Math]::Max(2.5, $p.H * 0.15);
    foreach ($q in @(@(-0.60, 0.50), @(0.62, 0.52), @(-0.35, 0.75), @(0.33, 0.78), @(0.0, 0.85), @(-0.15, 0.55), @(0.18, 0.55))) {
        if (Test-Abort) { return; }
        $tx = $p.X + [int]($q[0] * $p.W); $ty = $p.Y - [int]($q[1] * $p.H);
        Add-Curve $p.X ($p.Y - $p.H * 0.3) $p.X $ty $tx $ty 3 $oliveBarkD;
        foreach ($a in @(10, 170, -45, -135, -90)) { Add-Leaf $tx $ty $a $l ($l * 0.5) $(if ($a -lt 0) { $cypHi } else { $cypMain }) $mapleMain; }
    }
}

# =====================================================================
# FLOWERS: solid heads. Every cell inside a petal is filled, so there are
# no gaps at any window size. u/v are head-relative (-1..1, v down).
# =====================================================================

function Test-Petal([double]$u, [double]$v, [double]$deg, [double]$dist, [double]$len, [double]$wid) {
    $a = $deg * [Math]::PI / 180.0;
    $c = [Math]::Cos($a); $s = [Math]::Sin($a);
    $along  = (($u * $c) + ($v * $s) - $dist) / $len;
    $across = (($v * $c) - ($u * $s)) / $wid;
    return ((($along * $along) + ($across * $across)) -le 1.0);
}

# returns @(char, colour) for one point of a flower head, or $null for empty air
function Get-BloomCell([string]$kind, [double]$u, [double]$v) {
    $d = [Math]::Sqrt(($u * $u) + ($v * $v));
    $t = [Math]::Atan2($v, $u);
    switch ($kind) {
        "daffodil" {
            if ($d -lt 0.16) { return @('▓', $flowerAmbr); }
            if ($d -lt 0.38) { if ($d -gt 0.29) { return @('▓', $flowerOrg); } return @('█', $flowerOrg); }
            foreach ($a in @(-90, -30, 30, 90, 150, 210)) {
                if (Test-Petal $u $v $a 0.56 0.44 0.27) { if ($d -gt 0.8) { return @('▓', $flowerYel); } return @('█', $flowerYel); }
            }
        }
        "iris" {
            if ((Test-Petal $u $v 90 0.36 0.30 0.07) -or (Test-Petal $u $v 162 0.34 0.22 0.06) -or (Test-Petal $u $v 18 0.34 0.22 0.06)) { return @('▓', $flowerYel); }
            foreach ($a in @(90, 162, 18)) { if (Test-Petal $u $v $a 0.55 0.45 0.25) { return @('█', $flowerPur); } }
            foreach ($a in @(-90, -138, -42)) { if (Test-Petal $u $v $a 0.50 0.48 0.20) { return @('█', $flowerBlue); } }
            if ($d -lt 0.18) { return @('▓', $flowerBlue); }
        }
        "daisy" {
            if ($d -lt 0.30) { if (($d -lt 0.18)) { return @('▓', $flowerAmbr); } return @('█', $flowerYel); }
            for ($i = 0; $i -lt 14; $i++) {
                if (Test-Petal $u $v ($i * 360 / 14) 0.62 0.38 0.11) { return @('█', $flowerWhite); }
            }
            if ($d -lt 0.55) { return @('▒', $flowerWhite); }
        }
        "marigold" {
            $edge = 0.90 + (0.09 * [Math]::Cos(14 * $t));
            if ($d -le $edge) {
                $ring = [int][Math]::Floor(($d * 7) + (0.5 * [Math]::Sin(9 * $t)));
                if ($d -lt 0.14) { return @('▓', $flowerYel); }
                if ($ring % 2) { return @('▓', $flowerAmbr); }
                return @('█', $flowerOrg);
            }
        }
        "petunia" {
            $edge = 0.86 + (0.12 * [Math]::Cos(5 * ($t + ([Math]::PI / 2))));
            if ($d -le $edge) {
                if ($d -lt 0.10) { return @('█', $flowerYel); }
                if ($d -lt 0.30) { return @('▓', $flowerDark); }
                if (([Math]::Cos(5 * ($t + ([Math]::PI / 2))) -gt 0.96) -and ($d -lt 0.72)) { return @('▓', $flowerPur); }
                return @('█', $flowerMag);
            }
        }
        "zinnia" {
            if ($d -lt 0.20) { return @('▓', $flowerYel); }
            if ($d -le (0.48 + (0.07 * [Math]::Cos(10 * $t)))) { return @('█', $flowerOrg); }
            if ($d -le (0.72 + (0.08 * [Math]::Cos(13 * $t)))) { return @('▓', $flowerRed); }
            if ($d -le (0.90 + (0.10 * [Math]::Cos(16 * $t)))) { return @('█', $flowerPink); }
        }
        "hydrangea" {
            if ($d -le (0.94 + (0.06 * [Math]::Sin(11 * $t)))) {
                $cell = [Math]::Floor(($u + 1) * 5) + (2 * [Math]::Floor(($v + 1) * 5));
                $pick = [int]($cell % 3);
                if ($pick -eq 0) { return @('█', $flowerBlue); }
                if ($pick -eq 1) { return @('▓', $flowerPur); }
                return @('▓', $flowerBlue);
            }
        }
        "peony" {
            if ($d -le (0.92 + (0.08 * [Math]::Cos(8 * $t)))) {
                if ($d -lt 0.14) { return @('▓', $flowerYel); }
                $band = [int][Math]::Floor(($d * 6) + (0.6 * [Math]::Sin((6 * $t) + ($d * 9))));
                if ($band % 2) { return @('▓', $flowerMag); }
                return @('█', $flowerPink);
            }
        }
        "violet" {
            if ($d -lt 0.12) { return @('█', $flowerYel); }
            if (($d -lt 0.42) -and ($v -gt 0) -and ([Math]::Abs($u) -lt ($v * 0.45))) { return @('▓', $flowerDark); }
            foreach ($a in @(-125, -55, 165, 15, 90)) { if (Test-Petal $u $v $a 0.47 0.47 0.31) { return @('█', $flowerPur); } }
        }
        "orchid" {
            if ($d -lt 0.11) { return @('█', $flowerYel); }
            if (Test-Petal $u $v 90 0.40 0.36 0.24) { if ($d -gt 0.55) { return @('█', $flowerMag); } return @('▓', $flowerOrg); }
            if ((Test-Petal $u $v 180 0.52 0.46 0.36) -or (Test-Petal $u $v 0 0.52 0.46 0.36)) { if ($d -lt 0.45) { return @('▓', $flowerPink); } return @('█', $flowerPink); }
            foreach ($a in @(-90, 132, 48)) { if (Test-Petal $u $v $a 0.54 0.44 0.19) { return @('█', $flowerWhite); } }
        }
    }
    return $null;
}

function Grow-Flower([string]$kind) {
    $cx = [int]($script:w / 2);
    $by = ($script:h - 3);
    # R = head radius in rows; cells are about twice as tall as wide
    $R = [int][Math]::Max(5, [Math]::Min([Math]::Floor($by * 0.30), [Math]::Floor(($script:w - 6) / 4)));
    $cy = $R + 2;

    for ($y = $by; $y -ge $cy; $y--) {
        if (Test-Abort) { return; }
        Set-BaseCell $cx $y '█' $grassDark;
        Set-BaseCell ($cx + 1) $y '▌' $grassDark;
        Render-Frame 0; Grow-Delay 12;
    }
    # two solid, tapering leaves below the head
    $len = [int][Math]::Max(5, $R * 1.4);
    foreach ($side in @(-1, 1)) {
        if (Test-Abort) { return; }
        $baseY = $by - 1;
        if ($side -eq 1) { $baseY = $by - 3; }
        for ($k = 1; $k -le $len; $k++) {
            $f = $k / [double]$len;
            $x = $cx + ($side * $k);
            if ($side -eq 1) { $x++; }
            $y = $baseY - [int][Math]::Round($f * $R * 0.55);
            $thick = [int][Math]::Round([Math]::Sin($f * [Math]::PI) * $R * 0.22);
            for ($j = 0; $j -le $thick; $j++) { Set-BaseCell $x ($y - $j) '█' $flowerGrn; }
            Set-BaseCell $x ($y + 1) '▀' $grassDark;
            Render-Frame 0; Grow-Delay 8;
        }
    }
    # the bloom opens from the centre outwards
    $cells = New-Object -TypeName 'System.Collections.Generic.List[object]';
    for ($dy = -$R; $dy -le $R; $dy++) {
        for ($dx = -2 * $R; $dx -le (2 * $R); $dx++) {
            $u = $dx / (2.0 * $R); $v = $dy / [double]$R;
            $c = Get-BloomCell $kind $u $v;
            if ($null -ne $c) {
                $ring = [int][Math]::Floor([Math]::Sqrt(($u * $u) + ($v * $v)) * 8);
                $cells.Add([PSCustomObject]@{ X = ($cx + $dx); Y = ($cy + $dy); Ch = $c[0]; Col = $c[1]; Ring = $ring });
            }
        }
    }
    for ($ring = 0; $ring -le 12; $ring++) {
        if (Test-Abort) { return; }
        foreach ($c in $cells) { if ($c.Ring -eq $ring) { Set-BaseCell $c.X $c.Y $c.Ch $c.Col; } }
        Render-Frame 0; Grow-Delay 70;
    }
    $petal = $cells[$cells.Count - 1].Col;
    for ($p = 0; $p -lt 16; $p++) {
        $script:particles.Add([PSCustomObject]@{ Kind = "petal"; X = [double]$rng.Next(3, ($script:w - 3)); Y = [double]$rng.Next(3, ($script:h - 5)); VX = 0.18; VY = 0.0; Ch = '•'; Col = $petal; Phase = $rng.Next(0, 8); });
    }
}

# ---------- extra detail layered on every tree after it grows ----------
function Get-Shade([string]$col, [double]$f) {
    if ($col -notmatch '38;2;(\d+);(\d+);(\d+)') { return $col; }
    $v = @(1..3 | ForEach-Object { [int][Math]::Min(255, [int]$Matches[$_] * $f) });
    return "$esc[38;2;$($v[0]);$($v[1]);$($v[2])m";
}

# name -> label; everything starts switched on
$decoNames = @{
    swing = "Swing"; nest = "Bird nest"; blossoms = "Blossoms"; fallen = "Fallen leaves"; roots = "Roots";
    lanterns = "Hanging lanterns"; bench = "Garden bench"; treehouse = "Tree house"; lights = "Festive lights";
    gifts = "Gift boxes"; ladder = "Picking ladder"; basket = "Fruit basket"; tent = "Camping tent";
    campfire = "Campfire"; owl = "Owl"; panda = "Panda"; hammock = "Hammock"; boat = "Little boat"; sparkles = "Magic sparkles"
};
$script:deco = @{};
foreach ($n in $decoNames.Keys) { $script:deco[$n] = $true; }

# which decorations suit which tree
function Get-DecoList([string]$tree) {
    if ($tree -eq "palm")     { return @("hammock", "boat", "lanterns"); }
    if ($tree -eq "mangrove") { return @("boat", "owl", "lanterns", "nest"); }
    $extra = @("bench", "owl");
    if (@("oak", "banyan", "sycamore", "mahogany", "baobab", "redwood", "fig") -contains $tree) { $extra = @("treehouse", "owl", "tent"); }
    elseif (@("pine", "spruce", "cedar", "cypress", "monkeypuzzle") -contains $tree) { $extra = @("lights", "gifts", "owl"); }
    elseif (@("cherry", "maple", "wisteria", "jacaranda", "ginkgo", "dogwood", "bonsai", "willow") -contains $tree) { $extra = @("lanterns", "bench"); }
    elseif ($fruitTypes -contains $tree) { $extra = @("ladder", "basket", "bench"); }
    elseif (@("desert", "joshua", "acacia", "dragonblood", "olive", "eucalyptus") -contains $tree) { $extra = @("campfire", "tent"); }
    elseif ($tree -eq "bamboo") { $extra = @("panda", "lanterns"); }
    elseif ($tree -eq "crystal") { $extra = @("sparkles", "lanterns"); }
    return @(@("swing") + $extra + @("nest", "blossoms", "fallen", "roots"));
}

function Test-Deco([string]$name) {
    return (((Get-DecoList $typeOrder[$typeIdx]) -contains $name) -and $script:deco[$name]);
}

# puts a ground object in the free spot closest to the trunk; returns $false if there is no room
function Add-Sprite([string[]]$lines, [string]$col, [int]$prefer) {
    $sw = ($lines | Measure-Object -Property Length -Maximum).Maximum;
    $top = $script:h - 3 - $lines.Count + 1;
    $cx = [int]($script:w / 2);
    for ($off = 7; $off -lt $cx; $off++) {
        foreach ($side in @($prefer, -$prefer)) {
            $x = $cx + ($side * $off);
            if ($side -lt 0) { $x -= $sw; }
            if (($x -lt 1) -or (($x + $sw) -ge ($script:w - 1))) { continue; }
            $free = $true;
            for ($j = 0; ($j -lt $lines.Count) -and $free; $j++) {
                for ($i = -1; $i -le $sw; $i++) { if ((Get-BaseCh ($x + $i) ($top + $j)) -ne ' ') { $free = $false; break; } }
            }
            if (-not $free) { continue; }
            for ($j = 0; $j -lt $lines.Count; $j++) {
                for ($i = 0; $i -lt $lines[$j].Length; $i++) { if ($lines[$j][$i] -ne ' ') { Set-BaseCell ($x + $i) ($top + $j) $lines[$j][$i] $col; } }
            }
            return $true;
        }
    }
    return $false;
}

function Add-TreeDetails($before) {
    $w = $script:w; $by = $script:h - 3;
    $leafSet = "@#O&*";
    $canopy = New-Object -TypeName 'System.Collections.Generic.List[object]';
    $crown = New-Object -TypeName 'System.Collections.Generic.List[object]';
    $lo = $w; $hi = -1; $topY = $by; $topX = [int]($w / 2);
    for ($y = 1; $y -le $by; $y++) {
        for ($x = 0; $x -lt $w; $x++) {
            $i = $y * $w + $x;
            $ch = $script:baseCh[$i];
            if (($ch -ceq $before[$i]) -or ($ch -eq ' ')) { continue; }
            if ($y -lt $topY) { $topY = $y; $topX = $x; }
            if ($y -lt ($by - 3)) { $crown.Add(@($x, $y, $script:baseCol[$i])); }
            if ($leafSet.IndexOf($ch) -ge 0) { $canopy.Add(@($x, $y, $script:baseCol[$i])); }
            if ($y -ge ($by - 1)) { if ($x -lt $lo) { $lo = $x; } if ($x -gt $hi) { $hi = $x; } }
        }
    }
    # light from above: bright crown edge, shadowed underside
    foreach ($c in $canopy) {
        $x = $c[0]; $y = $c[1];
        if ((Get-BaseCh $x ($y - 1)) -eq ' ') { Set-BaseCell $x $y (Get-BaseCh $x $y) (Get-Shade $c[2] 1.25); }
        elseif ((Get-BaseCh $x ($y + 1)) -eq ' ') { Set-BaseCell $x $y (Get-BaseCh $x $y) (Get-Shade $c[2] 0.68); }
    }
    if ($crown.Count -eq 0) { return; }

    if ((Test-Deco "roots") -and ($hi -ge $lo) -and (($hi - $lo) -lt ($w / 2))) {
        for ($k = 1; $k -le 3; $k++) {
            $l = [char]'▂'; $r = [char]'▂'; if ($k -eq 1) { $l = [char]'▟'; $r = [char]'▙'; }
            if ((Get-BaseCh ($lo - $k) $by) -eq ' ') { Set-BaseCell ($lo - $k) $by $l $bark; }
            if ((Get-BaseCh ($hi + $k) $by) -eq ' ') { Set-BaseCell ($hi + $k) $by $r $bark; }
        }
    }

    if (Test-Deco "treehouse") {
        $mx = [int]($w / 2); if ($hi -ge $lo) { $mx = [int](($lo + $hi) / 2); }
        $hy = $by - [int][Math]::Max(7, ($by - $topY) * 0.42);
        Set-BaseText ($mx - 4) ($hy - 3) '  /▲▲\  ' $redWoodHi;
        Set-BaseText ($mx - 4) ($hy - 2) ' /▲▲▲▲\ ' $redWood;
        Set-BaseText ($mx - 4) ($hy - 1) ' │▣  ▯│ ' $woodHi;
        Set-BaseText ($mx - 4) $hy '▀▀▀▀▀▀▀▀' $wood;
        for ($y = $hy + 1; $y -le $by; $y++) { Set-BaseText ($mx + 4) $y '╟╢' $sandDark; }
    }

    if (Test-Deco "swing") {
        $done = $false;
        foreach ($c in $crown) {
            $x = $c[0]; $y = $c[1];
            if (($by - $y) -lt 6) { continue; }
            $free = $true;
            for ($yy = $y + 1; ($yy -le $by) -and $free; $yy++) { for ($dx = -1; $dx -le 5; $dx++) { if ((Get-BaseCh ($x + $dx) $yy) -ne ' ') { $free = $false; break; } } }
            if (-not $free) { continue; }
            for ($yy = $y + 1; $yy -lt ($by - 2); $yy++) { Set-BaseCell $x $yy ([char]'│') $sandDark; Set-BaseCell ($x + 4) $yy ([char]'│') $sandDark; }
            Set-BaseText $x ($by - 2) '╘═══╛' $woodHi;
            $done = $true; break;
        }
        # no free branch: stand a swing frame on the ground instead
        if (-not $done) { [void](Add-Sprite @('┌───────┐', '│ │   │ │', '│ │   │ │', '│ ╘═══╛ │', '┘       └') $woodHi 1); }
    }

    if (Test-Deco "lanterns") {
        $hung = New-Object -TypeName 'System.Collections.Generic.List[int]';
        for ($n = 0; ($n -lt 300) -and ($hung.Count -lt 5); $n++) {
            $c = $crown[$rng.Next(0, $crown.Count)];
            $x = $c[0]; $y = $c[1];
            if (($y + 3) -ge $by) { continue; }
            if (((Get-BaseCh $x ($y + 1)) -ne ' ') -or ((Get-BaseCh $x ($y + 2)) -ne ' ')) { continue; }
            if (@($hung | Where-Object { [Math]::Abs($_ - $x) -lt 4 }).Count) { continue; }
            Set-BaseCell $x ($y + 1) ([char]'│') $sandDark;
            Set-BaseText ($x - 1) ($y + 2) '(▓)' $fruitOrange;
            $hung.Add($x);
        }
    }

    if (Test-Deco "lights") {
        $cols = @($fruitRed, $flowerYel, $flowerBlue, $flowerMag);
        for ($n = 0; $n -lt [Math]::Min(30, [int]($crown.Count / 6)); $n++) {
            $c = $crown[$rng.Next(0, $crown.Count)];
            Set-BaseCell $c[0] $c[1] ([char]'●') $cols[$n % 4];
        }
        Set-BaseCell $topX ([Math]::Max(1, $topY - 1)) ([char]'★') $flowerYel;
    }

    if (Test-Deco "fallen") {
        for ($n = 0; $n -lt 14; $n++) {
            $c = $crown[$rng.Next(0, $crown.Count)];
            if ((Get-BaseCh $c[0] $by) -eq ' ') { Set-BaseCell $c[0] $by ([char]',') (Get-Shade $c[2] 0.85); }
        }
    }
    foreach ($d in @(@("blossoms", '✿', 12), @("sparkles", '✦', 20))) {
        if (Test-Deco $d[0]) {
            for ($n = 0; $n -lt [Math]::Min($d[2], [Math]::Max(4, [int]($crown.Count / 20))); $n++) {
                $c = $crown[$rng.Next(0, $crown.Count)];
                Set-BaseCell $c[0] $c[1] ([char]$d[1]) (Get-Shade $c[2] 1.4);
            }
        }
    }
    if (Test-Deco "nest") { $c = $crown[$rng.Next([int]($crown.Count / 2), $crown.Count)]; Set-BaseText ($c[0] - 2) $c[1] '\°°°/' $sandDark; }
    if (Test-Deco "owl")  { $c = $crown[$rng.Next(0, $crown.Count)]; Set-BaseText ($c[0] - 2) $c[1] '(O,O)' $sunflY; }

    if (Test-Deco "hammock")  { [void](Add-Sprite @('│             │', '│\▁▁▁▁▁▁▁▁▁▁▁/│', '│  ▔▔▔▔▔▔▔▔▔  │') $sand -1); }
    if (Test-Deco "boat")     { [void](Add-Sprite @('     |\     ', '     |_\    ', ' \▀▀▀▀▀▀▀▀/ ') $woodHi 1); }
    if (Test-Deco "tent")     { [void](Add-Sprite @('    /\    ', '   /  \   ', '  / /\ \  ', ' /_/  \_\ ') $flowerOrg -1); }
    if (Test-Deco "campfire") { [void](Add-Sprite @('  )  ', ' (▲) ', ' ╳╳╳ ') $fruitOrangeHi 1); }
    if (Test-Deco "bench")    { [void](Add-Sprite @('┌───────┐', '╞═══════╡', '│       │') $woodHi -1); }
    if (Test-Deco "ladder")   { [void](Add-Sprite @('╟──╢', '╟──╢', '╟──╢', '╟──╢', '╟──╢', '╟──╢') $sand 1); }
    if (Test-Deco "basket")   { [void](Add-Sprite @(' ●●● ', '\▓▓▓/') $fruitRed -1); }
    if (Test-Deco "gifts")    { [void](Add-Sprite @('  ∞       ', ' ▐█▌   ∞  ', ' ▐█▌ ▐███▌') $fruitRed 1); }
    if (Test-Deco "panda")    { [void](Add-Sprite @(' ●▄▄● ', '(•ᴥ•) ', '▐█  █▌') $flowerWhite -1); }
    Render-Frame 0;
}

# decoration panel: number keys add/remove, Enter or Esc returns to the tree
function Show-Decor {
    $list = @(Get-DecoList $typeOrder[$script:typeIdx]);
    $keys = "123456789";
    while ($true) {
        $out = "$reset$esc[2J$esc[1;3H$($grass)DECORATE: $($typeOrder[$script:typeIdx].ToUpper())$reset";
        for ($i = 0; $i -lt $list.Count; $i++) {
            $mark = "[ ]"; $col = $hudDim;
            if ($script:deco[$list[$i]]) { $mark = "[■]"; $col = $flowerYel; }
            $out += "$esc[$($i + 3);3H$col $($keys[$i])  $mark $($decoNames[$list[$i]])$reset";
        }
        $out += "$esc[$($list.Count + 4);3H$($hudDim)1-$($list.Count) add/remove   A all   Z none   Enter done$reset";
        [Console]::Write($out);
        $k = [Console]::ReadKey($true);
        $key = [string]$k.Key;
        if (@("Enter", "Escape", "N", "Q") -contains $key) { break; }
        if ($key -eq "A") { foreach ($n in $list) { $script:deco[$n] = $true; } }
        if ($key -eq "Z") { foreach ($n in $list) { $script:deco[$n] = $false; } }
        $i = $keys.IndexOf($k.KeyChar);
        if ($key -match '^NumPad([1-9])$') { $i = [int]$Matches[1] - 1; }
        if (($i -ge 0) -and ($i -lt $list.Count)) { $script:deco[$list[$i]] = -not $script:deco[$list[$i]]; }
    }
    return (Update-Same);
}

# full list of shortcuts; any key returns to the same tree
function Show-Help {
    $rows = @(
        "M          plant menu", "1-4        jump to Trees / Fruit / House / Flowers", "T P arrows next / previous plant",
        "X          random plant", "R          regrow", "N          choose decorations", "A / Z      add all / remove all decorations",
        "C          leaf color", "D          day / night", "E          weather", "W          wind", "G          growth speed",
        "F          amount of flowers", "L          loop (slideshow)", "K          background", "H          hide bottom bar", "Q / Esc    quit");
    $out = "$reset$esc[2J$esc[1;3H$($grass)SHORTCUTS$reset";
    for ($i = 0; $i -lt $rows.Count; $i++) { $out += "$esc[$($i + 3);3H$hudHi$($rows[$i])$reset"; }
    $out += "$esc[$($rows.Count + 4);3H$($hudDim)press any key to go back$reset";
    [Console]::Write($out);
    [void][Console]::ReadKey($true);
    return (Update-Same);
}

# redraw the very same tree (same random seed), instantly
function Update-Same {
    $script:keepSeed = $true;
    $script:instantOnce = $true;
    $script:prevCh = $null;
    return "regrow";
}

function Grow-Current {
    if (-not $script:keepSeed) { $script:seed = (New-Object System.Random).Next(); }
    $script:keepSeed = $false;
    $script:rng = New-Object System.Random($script:seed);
    Init-Canvas;
    Build-Sky;
    Add-Ground;
    $script:instantNow  = $script:instantOnce;
    $script:instantOnce = $false;
    $script:growing     = $true;
    try {
        $before = $script:baseCh.Clone();
        switch ($typeOrder[$typeIdx]) {
            "oak"          { Grow-Oak $false; }
            "bonsai"       { Grow-Oak $true; }
            "pine"         { Grow-Pine; }
            "palm"         { Grow-Palm; }
            "willow"       { Grow-Willow; }
            "desert"       { Grow-Desert; }
            "bamboo"       { Grow-Bamboo; }
            "baobab"       { Grow-Baobab; }
            "maple"        { Grow-Maple; }
            "crystal"      { Grow-Crystal; }
            "cherry"       { Grow-Cherry; }
            "redwood"      { Grow-Redwood; }
            "mangrove"     { Grow-Mangrove; }
            "wisteria"     { Grow-Wisteria; }
            "cypress"      { Grow-Cypress; }
            "birch"        { Grow-Birch; }
            "banyan"       { Grow-Banyan; }
            "jacaranda"    { Grow-Jacaranda; }
            "joshua"       { Grow-Joshua; }
            "dragonblood"  { Grow-DragonBlood; }
            "ginkgo"       { Grow-Ginkgo; }
            "olive"        { Grow-Olive; }
            "eucalyptus"   { Grow-Eucalyptus; }
            "cedar"        { Grow-Cedar; }
            "sycamore"     { Grow-Sycamore; }
            "banana"       { Grow-Banana; }
            "dogwood"      { Grow-Dogwood; }
            "aspen"        { Grow-Aspen; }
            "spruce"       { Grow-Spruce; }
            "monkeypuzzle" { Grow-MonkeyPuzzle; }
            "almond"       { Grow-Almond; }
            "fig"          { Grow-Fig; }
            "mahogany"     { Grow-Mahogany; }
            "acacia"       { Grow-Acacia; }
            "poplar"       { Grow-Poplar; }
            "apple"        { Grow-Apple; }
            "orange"       { Grow-Orange; }
            "pear"         { Grow-Pear; }
            "plum"         { Grow-Plum; }
            "lemon"        { Grow-Lemon; }
            "peach"        { Grow-Peach; }
            "pothos"       { Grow-Pothos; }
            "spiderplant"  { Grow-SpiderPlant; }
            "monstera"     { Grow-Monstera; }
            "fiddleleaf"   { Grow-FiddleLeaf; }
            "peace lily"   { Grow-PeaceLily; }
            "snake plant"  { Grow-SnakePlant; }
            "rubber plant" { Grow-RubberPlant; }
            "zz plant"     { Grow-ZZPlant; }
            "jade"         { Grow-Jade; }
            "aloe"         { Grow-Aloe; }
            "daffodil"     { Grow-Flower "daffodil"; }
            "iris"         { Grow-Flower "iris"; }
            "daisy"        { Grow-Flower "daisy"; }
            "marigold"     { Grow-Flower "marigold"; }
            "petunia"      { Grow-Flower "petunia"; }
            "zinnia"       { Grow-Flower "zinnia"; }
            "hydrangea"    { Grow-Flower "hydrangea"; }
            "peony"        { Grow-Flower "peony"; }
            "violet"       { Grow-Flower "violet"; }
            "orchid"       { Grow-Flower "orchid"; }
        }
        if (($script:pending -eq "") -and ((Get-Category $typeIdx) -le 1)) { Add-TreeDetails $before; }
        if ($script:pending -eq "") { Add-Flora; }
    } finally {
        $script:growing = $false;
        $script:instantNow = $false;
    }
}

if ($Category -and (-not $PSBoundParameters.ContainsKey("Type"))) {
    Select-Category ([Array]::IndexOf(@("trees", "fruit", "house", "flowers"), $Category.ToLower()));
}

[Console]::Write("$esc[?25l");
try {
    $tick = 0;
    $quit = $false;
    while (-not $quit) {
        $script:pending = "";
        Grow-Current;
        $script:loopDeadline = ($script:clk.ElapsedMilliseconds + 30000);
        if ($script:pending -eq "quit") { break; }
        if ($script:pending -eq "regrow") { continue; }

        $regrow = $false;
        while (-not $regrow) {
            while ([Console]::KeyAvailable) {
                $k = [Console]::ReadKey($true);
                $act = Process-Key $k;
                if ($act -eq "quit")   { $quit = $true; $regrow = $true; break; }
                if ($act -eq "regrow") { $regrow = $true; break; }
            }
            if ($regrow) { break; }

            # window resized: regrow instantly at the new size
            $nw = [Math]::Max(52, [int]$Host.UI.RawUI.WindowSize.Width);
            $nh = [Math]::Max(22, [int]$Host.UI.RawUI.WindowSize.Height);
            if (($nw -ne $script:w) -or ($nh -ne $script:h)) { $script:instantOnce = $true; break; }

            # slideshow mode
            if ($autoLoop -and ($script:clk.ElapsedMilliseconds -ge $script:loopDeadline)) {
                $old = $typeIdx;
                while ($typeIdx -eq $old) { $typeIdx = $rng.Next(0, $typeOrder.Count); }
                if ($rng.NextDouble() -lt 0.5) { $colorIdx = $rng.Next(0, $leafOrder.Count); }
                break;
            }

            $tick++;
            Render-Frame $tick;
            Start-Sleep -Milliseconds 70;
        }
    }
} finally {
    [Console]::Write("$esc[0m$esc[2J$esc[H$esc[?25h");
}
