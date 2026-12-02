param(
    [ValidateSet("oak", "bonsai", "pine", "palm", "willow", "desert", "bamboo", "baobab", "maple", "crystal", "cherry", "redwood", "mangrove", "wisteria", "cypress", "birch", "banyan", "jacaranda", "joshua", "dragonblood", "ginkgo", "olive", "eucalyptus", "cedar", "sycamore", "banana", "dogwood", "aspen", "spruce", "monkeypuzzle", "almond", "fig", "mahogany", "acacia", "poplar")]
    [string]$Type = "oak",
    [ValidateSet("green", "sakura", "autumn", "lavender", "teal")]
    [string]$Color = "green",
    [switch]$Night,
    [switch]$Loop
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
    "almond", "fig", "mahogany", "acacia", "poplar"
);
$leafOrder = @("green", "sakura", "autumn", "lavender", "teal");

$leafMain = @{
    "green"    = "$esc[38;2;166;227;161m";
    "sakura"   = "$esc[38;2;245;194;231m";
    "autumn"   = "$esc[38;2;250;179;135m";
    "lavender" = "$esc[38;2;180;190;254m";
    "teal"     = "$esc[38;2;148;226;213m";
};
$leafDark = @{
    "green"    = "$esc[38;2;116;184;118m";
    "sakura"   = "$esc[38;2;214;145;198m";
    "autumn"   = "$esc[38;2;215;130;90m";
    "lavender" = "$esc[38;2;132;144;214m";
    "teal"     = "$esc[38;2;102;178;168m";
};
$leafHi = @{
    "green"    = "$esc[38;2;202;245;196m";
    "sakura"   = "$esc[38;2;255;224;245m";
    "autumn"   = "$esc[38;2;249;226;175m";
    "lavender" = "$esc[38;2;215;222;255m";
    "teal"     = "$esc[38;2;195;248;240m";
};

$rng        = New-Object -TypeName System.Random;
$typeIdx    = [Array]::IndexOf($typeOrder, $Type);
$colorIdx   = [Array]::IndexOf($leafOrder, $Color);
$isNight    = [bool]$Night;
$autoLoop   = [bool]$Loop;
$windActive = $true;
$showHud    = $true;
$leaves     = @('@', '#', 'O', '&', '*');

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
$script:waveRow    = -1;
$script:waveLeft1  = 0;
$script:waveLeft2  = 0;
$script:waveRight1 = 0;
$script:waveRight2 = 0;
$script:sunX       = -1;
$script:sunY       = -1;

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
    $script:w = [Math]::Max(52, $Host.UI.RawUI.WindowSize.Width);
    $script:h = [Math]::Max(22, $Host.UI.RawUI.WindowSize.Height);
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
    $script:clouds.Clear();
    $script:stars.Clear();
    $script:waveRow = -1;
    $script:sunX    = -1;
    $script:sunY    = -1;
    [Console]::Write("$esc[2J");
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

function Render-Sun([int]$tick) {
    if ($script:sunX -lt 0) { return; }
    $sx = $script:sunX;
    $sy = $script:sunY;
    $pulse = ((($tick -shr 2) -band 1) -eq 0);

    Set-AnimText ($sx - 2) ($sy - 1) ".---." $sunMid;
    Set-AnimText ($sx - 3) $sy       "( (O) )" $sunCore;
    Set-AnimText ($sx - 2) ($sy + 1) "'---'" $sunMid;

    if ($pulse) {
        Set-AnimCell $sx       ($sy - 3) $cPipe  $sunRay;
        Set-AnimCell $sx       ($sy - 2) $cPipe  $sunMid;
        Set-AnimCell $sx       ($sy + 2) $cPipe  $sunMid;
        Set-AnimCell $sx       ($sy + 3) $cPipe  $sunRay;

        Set-AnimCell ($sx - 5) $sy       '-'     $sunRay;
        Set-AnimCell ($sx - 4) $sy       '-'     $sunMid;
        Set-AnimCell ($sx + 4) $sy       '-'     $sunMid;
        Set-AnimCell ($sx + 5) $sy       '-'     $sunRay;

        Set-AnimCell ($sx - 4) ($sy - 2) $cBack  $sunRay;
        Set-AnimCell ($sx + 4) ($sy - 2) $cSlash $sunRay;
        Set-AnimCell ($sx - 4) ($sy + 2) $cSlash $sunRay;
        Set-AnimCell ($sx + 4) ($sy + 2) $cBack  $sunRay;
    } else {
        Set-AnimCell $sx       ($sy - 2) ':'     $sunRay;
        Set-AnimCell $sx       ($sy + 2) ':'     $sunRay;
        Set-AnimCell ($sx - 4) $sy       '='     $sunRay;
        Set-AnimCell ($sx + 4) $sy       '='     $sunRay;

        Set-AnimCell ($sx - 3) ($sy - 2) '.'     $sunMid;
        Set-AnimCell ($sx + 3) ($sy - 2) '.'     $sunMid;
        Set-AnimCell ($sx - 3) ($sy + 2) "'"     $sunMid;
        Set-AnimCell ($sx + 3) ($sy + 2) "'"     $sunMid;

        Set-AnimCell ($sx - 5) ($sy - 1) '.'     $sunRay;
        Set-AnimCell ($sx + 5) ($sy - 1) '.'     $sunRay;
        Set-AnimCell ($sx - 5) ($sy + 1) '.'     $sunRay;
        Set-AnimCell ($sx + 5) ($sy + 1) '.'     $sunRay;
    }
}

function Render-Frame([int]$tick) {
    [Array]::Copy($script:baseCh,  $script:frameCh,  $script:baseCh.Length);
    [Array]::Copy($script:baseCol, $script:frameCol, $script:baseCol.Length);

    if ($isNight) {
        for ($s = 0; ($s -lt $script:stars.Count); $s++) {
            $st = $script:stars[$s];
            if ((Get-BaseCh $st.X $st.Y) -eq ' ') {
                $twinkle = ((($tick + $st.Phase) -band 7) -lt 5);
                $ch = if ($twinkle) { $st.Ch } else { '.' };
                Set-AnimCell $st.X $st.Y $ch $starCol;
            }
        }
    } else {
        Render-Sun $tick;
        for ($c = 0; ($c -lt $script:clouds.Count); $c++) {
            $cl = $script:clouds[$c];
            if ($windActive -and (($tick -band 3) -eq 0)) {
                $cl.X += 1;
                if ($cl.X -ge $script:w) { $cl.X = (-$cl.Text.Length); }
            }
            for ($i = 0; ($i -lt $cl.Text.Length); $i++) {
                $px = ($cl.X + $i);
                if (($px -ge 0) -and ($px -lt $script:w) -and ((Get-BaseCh $px $cl.Y) -eq ' ')) {
                    Set-AnimCell $px $cl.Y $cl.Text[$i] $cloudCol;
                }
            }
        }
    }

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
        $sway = if ($windActive -and ((($tick + $fl.Phase) -band 7) -ge 4)) { 1 } else { 0 };
        Set-AnimCell ($fl.X + $sway) $fl.Y $fl.Top $fl.Col;
        Set-AnimCell $fl.X ($fl.Y + 1) $cPipe $grassDark;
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

    for ($p = 0; ($p -lt $script:particles.Count); $p++) {
        $pt = $script:particles[$p];
        if ($windActive) {
            $pt.X += $pt.VX;
            $pt.Y += $pt.VY;
            if (($pt.Kind -eq "butterfly") -or ($pt.Kind -eq "firefly") -or ($pt.Kind -eq "sparkle")) {
                if ($rng.NextDouble() -lt 0.25) { $pt.VX = ($rng.Next(-1, 2) * 0.6); }
                if ($rng.NextDouble() -lt 0.25) { $pt.VY = ($rng.Next(-1, 2) * 0.35); }
                if ($pt.Y -lt 3) { $pt.VY = 0.3; }
                if ($pt.Y -gt ($script:h - 5)) { $pt.VY = -0.3; }
            }
            if ($pt.X -lt 1) { $pt.X = ($script:w - 2); }
            if ($pt.X -ge ($script:w - 1)) { $pt.X = 1; }
            if ($pt.Y -ge ($script:h - 3)) {
                if (($pt.Kind -eq "snow") -or ($pt.Kind -eq "petal") -or ($pt.Kind -eq "leaf")) {
                    $pt.Y = 2;
                    $pt.X = $rng.Next(2, ($script:w - 2));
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
                if ((($tick + $pt.Phase) -band 3) -ne 0) {
                    Set-AnimCell $ix $iy '*' $flyCol;
                }
            } elseif ($pt.Kind -eq "sparkle") {
                $sp = if ((($tick + $pt.Phase) -band 3) -eq 0) { '+' } elseif ((($tick + $pt.Phase) -band 1) -eq 0) { '*' } else { '.' };
                Set-AnimCell $ix $iy $sp $pt.Col;
            } else {
                Set-AnimCell $ix $iy $pt.Ch $pt.Col;
            }
        }
    }

    $sb = New-Object -TypeName System.Text.StringBuilder -ArgumentList (($script:w * $script:h) + ($script:h * 20));
    $curCol = "";
    $maxRow = ($script:h - 1);
    for ($r = 0; ($r -lt $maxRow); $r++) {
        [void]$sb.Append("$esc[$($r + 1);1H");
        $offset = ($r * $script:w);
        for ($c = 0; ($c -lt $script:w); $c++) {
            $col = $script:frameCol[($offset + $c)];
            if ($col -ne $curCol) {
                $curCol = $col;
                if ($col -eq "") { [void]$sb.Append($reset); } else { [void]$sb.Append($col); }
            }
            [void]$sb.Append($script:frameCh[($offset + $c)]);
        }
    }

    if ($showHud) {
        $tName = $typeOrder[$typeIdx].ToUpper();
        $numLabel = "$($typeIdx + 1)/$($typeOrder.Count)";
        $cName = $leafOrder[$colorIdx];
        $skyLabel = if ($isNight) { "Night" } else { "Day" };
        $hud = " [$tName $numLabel] ($cName | $skyLabel)  [T]ree/[P]rev  [C]olor  [D]ay/Night  [W]ind  [R]egrow  [H]ide  [Q]uit";
        if ($hud.Length -ge $script:w) { $hud = $hud.Substring(0, ($script:w - 1)); }
        [void]$sb.Append("$esc[$($script:h);1H$hudDim$hud$esc[K");
    } else {
        [void]$sb.Append("$esc[$($script:h);1H$reset$esc[K");
    }

    [void]$sb.Append($reset);
    [Console]::Write($sb.ToString());
}

function Build-Sky {
    if ($isNight) {
        $mx = [Math]::Max(8, ($script:w - 16));
        Set-BaseText $mx 2 " .---." $moonCol;
        Set-BaseText $mx 3 "(  (  " $moonCol;
        Set-BaseText $mx 4 " '---'" $moonCol;

        $starCount = [Math]::Min(38, [int](($script:w * $script:h) / 85));
        $sChars = @('*', '+', '.');
        for ($i = 0; ($i -lt $starCount); $i++) {
            $script:stars.Add([PSCustomObject]@{
                X     = $rng.Next(2, ($script:w - 2));
                Y     = $rng.Next(1, [Math]::Max(4, [int]($script:h * 0.45)));
                Ch    = $sChars[$rng.Next(0, $sChars.Count)];
                Phase = $rng.Next(0, 8);
            });
        }
    } else {
        $script:sunX = [Math]::Max(8, ($script:w - 11));
        $script:sunY = 4;

        $cloudShapes = @(" .--(  )--. ", " .-(    )-. ", "  .(  ).  ");
        for ($i = 0; ($i -lt 3); $i++) {
            $script:clouds.Add([PSCustomObject]@{
                X    = $rng.Next(3, [Math]::Max(10, ($script:w - 24)));
                Y    = (2 + ($i * 2));
                Text = $cloudShapes[$i];
            });
        }
    }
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
        Set-BaseText ($cx - 17) ($by + 1) (":==================." + $cSlash + "~~~" + $cBack + ".==================:") $potRim;
        Set-BaseText ($cx - 16) ($by + 2) ($cBack + "                                         " + $cSlash)     $potBody;
        Set-BaseText ($cx - 15) ($by + 3) ($cBack + "_______________________________________" + $cSlash)       $potShade;
        Set-BaseText ($cx - 11) ($by + 4) "[===]                           [===]"                                  $soil;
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
        if ([Console]::KeyAvailable) { return; }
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
        Start-Sleep -Milliseconds 15;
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
        if ([Console]::KeyAvailable) { return; }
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
        Start-Sleep -Milliseconds 15;
    }

    for ($n = 0; ($n -lt $nodes.Count); $n++) {
        if ([Console]::KeyAvailable) { return; }
        $nd = $nodes[$n];
        $rx = $rng.Next(5, 8);
        $ry = if ($isBonsai) { 2 } else { 3 };
        Draw-LeafCluster $nd.X $nd.Y $rx $ry $isBonsai $cMain $cDark $cHi;
        $tick++;
        Render-Frame $tick;
        Start-Sleep -Milliseconds 20;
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
        if ([Console]::KeyAvailable) { return; }
        Set-BaseText ($cx - 1) $y $sPipe3 $bark;
        Render-Frame 0;
        Start-Sleep -Milliseconds 15;
    }

    $boughStart = ($by - $trunkH);
    $boughH     = [Math]::Max(10, ($boughStart - $topY));
    $maxHalfW   = [Math]::Min(21, [int]($script:w / 3));

    for ($step = 0; ($step -le $boughH); $step++) {
        if ([Console]::KeyAvailable) { return; }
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
        Start-Sleep -Milliseconds 18;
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
    $script:waveLeft1  = [Math]::Max(2, ($islandL - 18));
    $script:waveLeft2  = ($islandL - 1);
    $script:waveRight1 = ($islandR + 1);
    $script:waveRight2 = [Math]::Min(($script:w - 3), ($islandR + 18));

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
        if ([Console]::KeyAvailable) { return; }
        $accX += ([Math]::Sin(($s / [double]$trunkH) * 1.5) * 0.48 * $lean);
        if ($accX -ge 1.0)  { $curX += 1; $accX -= 1.0; }
        if ($accX -le -1.0) { $curX -= 1; $accX += 1.0; }

        $seg = if (($s -band 1) -eq 0) { "()" } else { ([string]$cPipe * 2) };
        $col = if (($s -band 1) -eq 0) { $woodHi } else { $bark };
        Set-BaseText $curX $curY $seg $col;
        $curY--;
        if ($curY -le 5) { break; }
        Render-Frame $s;
        Start-Sleep -Milliseconds 15;
    }

    $topX = $curX;
    $topY = ($curY + 1);
    Set-BaseText ($topX - 1) ($topY + 1) "oOo" $barkDark;

    $angles   = @(-2.85, -2.45, -2.05, -1.65, -1.25, -0.85, -0.45, -0.15);
    $frondLen = [Math]::Min(15, [int]($script:w / 4));

    for ($aIdx = 0; ($aIdx -lt $angles.Count); $aIdx++) {
        if ([Console]::KeyAvailable) { return; }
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
            Start-Sleep -Milliseconds 8;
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
        if ([Console]::KeyAvailable) { return; }
        Draw-TrunkSegment $cx $curY 4 0;
        $curY--;
        Render-Frame $s;
        Start-Sleep -Milliseconds 15;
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
        if ([Console]::KeyAvailable) { return; }
        Set-BaseCell ($cx - 2) $y '('    $cMain;
        Set-BaseCell ($cx - 1) $y $cPipe  $cDark;
        Set-BaseCell $cx       $y $cPipe  $cHi;
        Set-BaseCell ($cx + 1) $y $cPipe  $cDark;
        Set-BaseCell ($cx + 2) $y ')'    $cMain;
        Render-Frame ($by - $y);
        Start-Sleep -Milliseconds 15;
    }

    Set-BaseText ($cx - 1) ($topY - 2) "*@*" $flowerRed;

    $lArmY = ($by - [int]($cacH * 0.45));
    $lArmH = [Math]::Max(4, [int]($cacH * 0.35));
    for ($dx = 3; ($dx -le 7); $dx++) {
        Set-BaseCell ($cx - $dx) $lArmY       '_' $cMain;
        Set-BaseCell ($cx - $dx) ($lArmY + 1) '_' $cDark;
    }
    for ($dy = 0; ($dy -lt $lArmH); $dy++) {
        if ([Console]::KeyAvailable) { return; }
        $ay = ($lArmY - $dy);
        Set-BaseCell ($cx - 8) $ay '('    $cMain;
        Set-BaseCell ($cx - 7) $ay $cPipe  $cHi;
        Set-BaseCell ($cx - 6) $ay ')'    $cDark;
        Render-Frame $dy;
        Start-Sleep -Milliseconds 15;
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
        if ([Console]::KeyAvailable) { return; }
        $ay = ($rArmY - $dy);
        Set-BaseCell ($cx + 6) $ay '('    $cDark;
        Set-BaseCell ($cx + 7) $ay $cPipe  $cHi;
        Set-BaseCell ($cx + 8) $ay ')'    $cMain;
        Render-Frame $dy;
        Start-Sleep -Milliseconds 15;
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
        if ([Console]::KeyAvailable) { return; }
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
        Start-Sleep -Milliseconds 15;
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
        if ([Console]::KeyAvailable) { return; }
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
        Start-Sleep -Milliseconds 15;
    }

    $topY = ($by - 1 - $trunkH);
    $crownOffsets = @(-14, -7, 0, 7, 14);
    for ($i = 0; ($i -lt $crownOffsets.Count); $i++) {
        if ([Console]::KeyAvailable) { return; }
        $bx = ($cx + $crownOffsets[$i]);
        $byOff = ($topY - ($rng.Next(1, 4)));
        Set-BaseText ($bx - 1) ($topY) ($cSlash + $cPipe + $cBack) $bark;
        Draw-LeafCluster $bx $byOff 7 2 $true $cMain $cDark $cHi;
        Render-Frame ($trunkH + $i);
        Start-Sleep -Milliseconds 25;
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
        if ([Console]::KeyAvailable) { return; }
        $stepX = if (($s -band 1) -eq 0) { 1 } else { -1 };
        $curX += $stepX;
        Draw-TrunkSegment $curX $curY 4 $stepX;
        $curY--;
        Render-Frame $s;
        Start-Sleep -Milliseconds 15;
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
        if ([Console]::KeyAvailable) { return; }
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
        Start-Sleep -Milliseconds 15;
    }

    for ($n = 0; ($n -lt $nodes.Count); $n++) {
        if ([Console]::KeyAvailable) { return; }
        $nd = $nodes[$n];
        Draw-LeafCluster $nd.X $nd.Y $rng.Next(5, 8) 3 $false $mapleMain $mapleDark $mapleHi;
        Render-Frame $n;
        Start-Sleep -Milliseconds 20;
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
        if ([Console]::KeyAvailable) { return; }
        Set-BaseCell ($cx - 1) $curY $cSlash $crysDark;
        Set-BaseCell $cx       $curY $cPipe  $crysHi;
        Set-BaseCell ($cx + 1) $curY $cBack  $crysMain;
        $curY--;
        Render-Frame $s;
        Start-Sleep -Milliseconds 15;
    }

    $shards = @(
        @{ DX = 0;   DY = -5; R = 4 },
        @{ DX = -9;  DY = -2; R = 3 },
        @{ DX = 9;   DY = -2; R = 3 },
        @{ DX = -15; DY = 1;  R = 2 },
        @{ DX = 15;  DY = 1;  R = 2 }
    );

    for ($sIdx = 0; ($sIdx -lt $shards.Count); $sIdx++) {
        if ([Console]::KeyAvailable) { return; }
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
        Start-Sleep -Milliseconds 35;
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
        if ([Console]::KeyAvailable) { return; }
        $stepX = if (($s -band 1) -eq 0) { -1 } else { 0 };
        $curX += $stepX;
        Draw-TrunkSegment $curX $curY 4 $stepX;
        $curY--;
        Render-Frame $s;
        Start-Sleep -Milliseconds 15;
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
        if ([Console]::KeyAvailable) { return; }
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
        Start-Sleep -Milliseconds 15;
    }

    for ($n = 0; ($n -lt $nodes.Count); $n++) {
        if ([Console]::KeyAvailable) { return; }
        $nd = $nodes[$n];
        Draw-LeafCluster $nd.X $nd.Y $rng.Next(6, 9) 3 $false $sakuraMain $sakuraDark $sakuraHi;
        Render-Frame $n;
        Start-Sleep -Milliseconds 20;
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
        if ([Console]::KeyAvailable) { return; }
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
        Start-Sleep -Milliseconds 12;
    }

    $boughStart = ($by - [int]($treeH * 0.42));
    for ($y = $boughStart; ($y -ge $topY); $y -= 2) {
        if ([Console]::KeyAvailable) { return; }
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
        Start-Sleep -Milliseconds 20;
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
    $script:waveLeft1  = $gStart;
    $script:waveLeft2  = ($cx - 1);
    $script:waveRight1 = $cx;
    $script:waveRight2 = ($gStart + $gw - 1);
    Render-Frame 0;

    $rootH = [Math]::Max(5, [int]($script:h * 0.22));
    $archY = ($by - $rootH);
    $offsets = @(-9, -6, -3, 0, 3, 6, 9);
    for ($step = 0; ($step -le $rootH); $step++) {
        if ([Console]::KeyAvailable) { return; }
        $y = ($by - $step);
        $shrink = ($step / [double]$rootH);
        for ($i = 0; ($i -lt $offsets.Count); $i++) {
            $rx = ($cx + [int][Math]::Round($offsets[$i] * (1.0 - ($shrink * 0.72))));
            $ch = if ($offsets[$i] -lt 0) { $cSlash } elseif ($offsets[$i] -gt 0) { $cBack } else { $cPipe };
            $col = if (($i -band 1) -eq 0) { $wood } else { $bark };
            Set-BaseCell $rx $y $ch $col;
        }
        Render-Frame $step;
        Start-Sleep -Milliseconds 18;
    }

    $trunkH = [Math]::Max(4, [int]($script:h * 0.16));
    $curY   = ($archY - 1);
    for ($s = 0; ($s -lt $trunkH); $s++) {
        if ([Console]::KeyAvailable) { return; }
        Draw-TrunkSegment $cx $curY 4 0;
        $curY--;
        Render-Frame ($rootH + $s);
        Start-Sleep -Milliseconds 18;
    }

    $pads = @(
        @{ DX = -12; DY = 0;  RX = 7; RY = 3 },
        @{ DX = 12;  DY = 0;  RX = 7; RY = 3 },
        @{ DX = -6;  DY = -2; RX = 8; RY = 3 },
        @{ DX = 6;   DY = -2; RX = 8; RY = 3 },
        @{ DX = 0;   DY = -4; RX = 9; RY = 3 }
    );
    for ($i = 0; ($i -lt $pads.Count); $i++) {
        if ([Console]::KeyAvailable) { return; }
        $pd = $pads[$i];
        Draw-LeafCluster ($cx + $pd.DX) ($curY + $pd.DY) $pd.RX $pd.RY $false $cMain $cDark $cHi;
        Render-Frame $i;
        Start-Sleep -Milliseconds 25;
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
        if ([Console]::KeyAvailable) { return; }
        $sw = if (($s -band 1) -eq 0) { 1 } else { 0 };
        Draw-TrunkSegment ($cx + $sw) $curY 4 $sw;
        $curY--;
        Render-Frame $s;
        Start-Sleep -Milliseconds 15;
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
        if ([Console]::KeyAvailable) { return; }
        $tr = $trees[$tIdx];
        $tx = ($cx + $tr.DX);
        Set-BaseText ($tx - 1) $by $sPipe3 $barkDark;
        Set-BaseText ($tx - 1) ($by - 1) $sPipe3 $bark;

        $folStart = ($by - 2);
        $folH     = ($tr.H - 2);
        for ($step = 0; ($step -le $folH); $step++) {
            if ([Console]::KeyAvailable) { return; }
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
                Start-Sleep -Milliseconds 14;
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
        if ([Console]::KeyAvailable) { return; }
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
            if ($t -eq 1) { Render-Frame $s; Start-Sleep -Milliseconds 14; }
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
        if ([Console]::KeyAvailable) { return; }
        Draw-TrunkSegment $cx $curY 5 0;
        $curY--;
        Render-Frame $s;
        Start-Sleep -Milliseconds 16;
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
        if ([Console]::KeyAvailable) { return; }
        $pd = $pads[$i];
        Draw-LeafCluster ($cx + $pd.DX) ($curY + $pd.DY) $pd.RX $pd.RY $false $cMain $cDark $cHi;
        Render-Frame $i;
        Start-Sleep -Milliseconds 25;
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
        if ([Console]::KeyAvailable) { return; }
        $stepX = if (($s -band 1) -eq 0) { 1 } else { 0 };
        $curX += $stepX;
        Draw-TrunkSegment $curX $curY 4 $stepX;
        $curY--;
        Render-Frame $s;
        Start-Sleep -Milliseconds 15;
    }

    $umbrella = @(
        @{ DX = -14; DY = 0;  RX = 7; RY = 2 },
        @{ DX = 14;  DY = 0;  RX = 7; RY = 2 },
        @{ DX = -7;  DY = -2; RX = 8; RY = 3 },
        @{ DX = 7;   DY = -2; RX = 8; RY = 3 },
        @{ DX = 0;   DY = -4; RX = 9; RY = 3 }
    );
    for ($i = 0; ($i -lt $umbrella.Count); $i++) {
        if ([Console]::KeyAvailable) { return; }
        $u = $umbrella[$i];
        Draw-LeafCluster ($curX + $u.DX) ($curY + $u.DY) $u.RX $u.RY $false $wistMain $wistDark $wistHi;
        Render-Frame $i;
        Start-Sleep -Milliseconds 25;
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
        if ([Console]::KeyAvailable) { return; }
        Draw-TrunkSegment $cx $curY 3 0;
        $curY--;
        Render-Frame $s;
        Start-Sleep -Milliseconds 15;
    }

    # Angular forked limbs with spiky yucca rosettes
    $limbs = @(
        @{ Points = @( @(-1,-1), @(-3,-2), @(-5,-3), @(-6,-5), @(-6,-7) ) },
        @{ Points = @( @(1,-1),  @(3,-2),  @(5,-3),  @(7,-5),  @(7,-7) ) },
        @{ Points = @( @(0,-1),  @(-1,-3), @(-2,-5), @(-2,-7) ) },
        @{ Points = @( @(1,-2),  @(2,-4),  @(3,-6),  @(3,-8) ) }
    );

    for ($l = 0; ($l -lt $limbs.Count); $l++) {
        if ([Console]::KeyAvailable) { return; }
        $pts = $limbs[$l].Points;
        $lx = $cx; $ly = $curY;
        for ($p = 0; ($p -lt $pts.Count); $p++) {
            $lx = ($cx + $pts[$p][0]);
            $ly = ($curY + $pts[$p][1]);
            Set-BaseText ($lx - 1) $ly "||" $wood;
            Render-Frame ($trunkH + $p);
            Start-Sleep -Milliseconds 14;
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
        if ([Console]::KeyAvailable) { return; }
        Draw-CustomTrunk $cx $curY 4 0 $redWoodDk $redWood $redWoodHi;
        $curY--;
        Render-Frame $s;
        Start-Sleep -Milliseconds 16;
    }

    # Symmetrical bifurcating umbrella branches
    $spreadW = [Math]::Min(18, [int]($script:w / 4));
    for ($step = 1; ($step -le 5); $step++) {
        if ([Console]::KeyAvailable) { return; }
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
        Start-Sleep -Milliseconds 18;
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
        if ([Console]::KeyAvailable) { return; }
        Draw-TrunkSegment $cx $curY 4 0;
        $curY--;
        Render-Frame $s;
        Start-Sleep -Milliseconds 15;
    }

    $clusters = @(
        @{ DX = -10; DY = -1; RX = 6; RY = 3 },
        @{ DX = 10;  DY = -1; RX = 6; RY = 3 },
        @{ DX = -5;  DY = -4; RX = 7; RY = 3 },
        @{ DX = 5;   DY = -4; RX = 7; RY = 3 },
        @{ DX = 0;   DY = -7; RX = 6; RY = 3 }
    );
    for ($i = 0; ($i -lt $clusters.Count); $i++) {
        if ([Console]::KeyAvailable) { return; }
        $cl = $clusters[$i];
        Draw-LeafCluster ($cx + $cl.DX) ($curY + $cl.DY) $cl.RX $cl.RY $false $ginkgoMain $ginkgoDark $ginkgoHi;
        Render-Frame $i;
        Start-Sleep -Milliseconds 22;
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
        if ([Console]::KeyAvailable) { return; }
        $stepX = if (($s -band 1) -eq 0) { 1 } else { -1 };
        $curX += $stepX;
        Draw-CustomTrunk $curX $curY 4 $stepX $oliveBarkD $oliveBark $birchGray;
        $curY--;
        Render-Frame $s;
        Start-Sleep -Milliseconds 16;
    }

    $pads = @(
        @{ DX = -11; DY = 0;  RX = 6; RY = 2 },
        @{ DX = 11;  DY = 0;  RX = 6; RY = 2 },
        @{ DX = -5;  DY = -2; RX = 7; RY = 3 },
        @{ DX = 5;   DY = -2; RX = 7; RY = 3 },
        @{ DX = 0;   DY = -4; RX = 7; RY = 2 }
    );
    for ($i = 0; ($i -lt $pads.Count); $i++) {
        if ([Console]::KeyAvailable) { return; }
        $pd = $pads[$i];
        Draw-LeafCluster ($curX + $pd.DX) ($curY + $pd.DY) $pd.RX $pd.RY $false $oliveLeaf $oliveLeafD $oliveLeafH;
        Render-Frame $i;
        Start-Sleep -Milliseconds 22;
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
        if ([Console]::KeyAvailable) { return; }
        $stepX = if (($s -band 2) -eq 0) { 1 } else { 0 };
        $curX += $stepX;
        Draw-CustomTrunk $curX $curY 3 $stepX $birchGray $woodHi $birchWhite;
        $curY--;
        Render-Frame $s;
        Start-Sleep -Milliseconds 15;
    }

    $clouds = @(
        @{ DX = -9; DY = 0;  RX = 5; RY = 2 },
        @{ DX = 8;  DY = -1; RX = 5; RY = 2 },
        @{ DX = -3; DY = -3; RX = 6; RY = 3 },
        @{ DX = 4;  DY = -4; RX = 6; RY = 2 }
    );
    for ($i = 0; ($i -lt $clouds.Count); $i++) {
        if ([Console]::KeyAvailable) { return; }
        $cl = $clouds[$i];
        Draw-LeafCluster ($curX + $cl.DX) ($curY + $cl.DY) $cl.RX $cl.RY $false $eucMain $eucDark $eucHi;
        Render-Frame $i;
        Start-Sleep -Milliseconds 22;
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
        if ([Console]::KeyAvailable) { return; }
        Draw-TrunkSegment $cx $y 3 0;
        Render-Frame ($by - $y);
        Start-Sleep -Milliseconds 14;
    }

    # Wide horizontal Cedar of Lebanon tiers
    $tiers = @(
        @{ DY = 0;  RX = 17; RY = 2 },
        @{ DY = 3;  RX = 14; RY = 2 },
        @{ DY = 6;  RX = 11; RY = 2 },
        @{ DY = 9;  RX = 8;  RY = 1 }
    );
    for ($i = 0; ($i -lt $tiers.Count); $i++) {
        if ([Console]::KeyAvailable) { return; }
        $tr = $tiers[$i];
        Draw-LeafCluster $cx ($topY + 9 - $tr.DY) $tr.RX $tr.RY $true $cMain $cDark $cHi;
        Render-Frame $i;
        Start-Sleep -Milliseconds 28;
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
        if ([Console]::KeyAvailable) { return; }
        Draw-CustomTrunk $cx $curY 4 0 $bark $birchGray $birchWhite;
        $curY--;
        Render-Frame $s;
        Start-Sleep -Milliseconds 15;
    }

    $lobes = @(
        @{ DX = -12; DY = 0;  RX = 7; RY = 3 },
        @{ DX = 12;  DY = 0;  RX = 7; RY = 3 },
        @{ DX = -6;  DY = -3; RX = 8; RY = 3 },
        @{ DX = 6;   DY = -3; RX = 8; RY = 3 },
        @{ DX = 0;   DY = -5; RX = 8; RY = 3 }
    );
    for ($i = 0; ($i -lt $lobes.Count); $i++) {
        if ([Console]::KeyAvailable) { return; }
        $lb = $lobes[$i];
        Draw-LeafCluster ($cx + $lb.DX) ($curY + $lb.DY) $lb.RX $lb.RY $false $cMain $cDark $cHi;
        Render-Frame $i;
        Start-Sleep -Milliseconds 22;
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
        if ([Console]::KeyAvailable) { return; }
        Set-BaseCell ($cx - 1) $curY '('   $grassDark;
        Set-BaseCell $cx       $curY $cPipe $grass;
        Set-BaseCell ($cx + 1) $curY ')'   $grassDark;
        $curY--;
        Render-Frame $s;
        Start-Sleep -Milliseconds 15;
    }

    # Hanging bunch of yellow bananas
    Set-BaseText ($cx + 2) ($curY + 2) ")))" $flowerYel;
    Set-BaseText ($cx + 2) ($curY + 3) ")))" $sunRay;

    # Broad arching paddle leaves
    $angles = @(-2.75, -2.25, -1.75, -1.35, -0.85, -0.35);
    $len    = [Math]::Min(14, [int]($script:w / 4));
    for ($aIdx = 0; ($aIdx -lt $angles.Count); $aIdx++) {
        if ([Console]::KeyAvailable) { return; }
        $ang = $angles[$aIdx];
        $fx = [double]$cx; $fy = [double]$curY;
        $vx = ([Math]::Cos($ang) * 1.25); $vy = ([Math]::Sin($ang) * 0.82);
        for ($d = 0; ($d -lt $len); $d++) {
            $fx += $vx; $fy += $vy; $vy += 0.14;
            $ix = [int][Math]::Round($fx); $iy = [int][Math]::Round($fy);
            Set-BaseCell $ix $iy '=' $grass;
            Set-BaseCell $ix ($iy + 1) '#' $grassDark;
            Render-Frame $d;
            Start-Sleep -Milliseconds 8;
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
        if ([Console]::KeyAvailable) { return; }
        Draw-TrunkSegment $cx $curY 3 0;
        $curY--;
        Render-Frame $s;
        Start-Sleep -Milliseconds 15;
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
        if ([Console]::KeyAvailable) { return; }
        $tr = $tiers[$i];
        Draw-LeafCluster ($cx + $tr.DX) ($curY + $tr.DY) $tr.RX $tr.RY $true $birchWhite $sakuraMain $sakuraHi;
        Render-Frame $i;
        Start-Sleep -Milliseconds 22;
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
        if ([Console]::KeyAvailable) { return; }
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
        Start-Sleep -Milliseconds 25;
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
        if ([Console]::KeyAvailable) { return; }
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
        Start-Sleep -Milliseconds 16;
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
        if ([Console]::KeyAvailable) { return; }
        Draw-TrunkSegment $cx $y 3 0;
        Render-Frame ($by - $y);
        Start-Sleep -Milliseconds 14;
    }

    # Upswept prehistoric reptile-like branches
    $whorls = @(
        @{ DY = 6; Span = 13 },
        @{ DY = 4; Span = 11 },
        @{ DY = 2; Span = 8  },
        @{ DY = 0; Span = 5  }
    );
    for ($wIdx = 0; ($wIdx -lt $whorls.Count); $wIdx++) {
        if ([Console]::KeyAvailable) { return; }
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
        Start-Sleep -Milliseconds 25;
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
        if ([Console]::KeyAvailable) { return; }
        Draw-TrunkSegment $cx $curY 4 0;
        $curY--;
        Render-Frame $s;
        Start-Sleep -Milliseconds 15;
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
        if ([Console]::KeyAvailable) { return; }
        $pf = $puffs[$i];
        Draw-LeafCluster ($cx + $pf.DX) ($curY + $pf.DY) $pf.RX $pf.RY $false $birchWhite $sakuraMain $sakuraHi;
        Render-Frame $i;
        Start-Sleep -Milliseconds 22;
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
        if ([Console]::KeyAvailable) { return; }
        Draw-TrunkSegment $cx $curY 5 0;
        $curY--;
        Render-Frame $s;
        Start-Sleep -Milliseconds 15;
    }

    $pads = @(
        @{ DX = -13; DY = 0;  RX = 7; RY = 3 },
        @{ DX = 13;  DY = 0;  RX = 7; RY = 3 },
        @{ DX = -6;  DY = -3; RX = 8; RY = 3 },
        @{ DX = 6;   DY = -3; RX = 8; RY = 3 },
        @{ DX = 0;   DY = -5; RX = 9; RY = 3 }
    );
    for ($i = 0; ($i -lt $pads.Count); $i++) {
        if ([Console]::KeyAvailable) { return; }
        $pd = $pads[$i];
        Draw-LeafCluster ($cx + $pd.DX) ($curY + $pd.DY) $pd.RX $pd.RY $false $cMain $cDark $cHi;
        Render-Frame $i;
        Start-Sleep -Milliseconds 22;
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
        if ([Console]::KeyAvailable) { return; }
        Draw-CustomTrunk $cx $curY 4 0 $redWoodDk $redWood $redWoodHi;
        $curY--;
        Render-Frame $s;
        Start-Sleep -Milliseconds 15;
    }

    $pads = @(
        @{ DX = -14; DY = 0;  RX = 7; RY = 2 },
        @{ DX = 14;  DY = 0;  RX = 7; RY = 2 },
        @{ DX = -7;  DY = -2; RX = 8; RY = 3 },
        @{ DX = 7;   DY = -2; RX = 8; RY = 3 },
        @{ DX = 0;   DY = -4; RX = 9; RY = 3 }
    );
    for ($i = 0; ($i -lt $pads.Count); $i++) {
        if ([Console]::KeyAvailable) { return; }
        $pd = $pads[$i];
        Draw-LeafCluster ($cx + $pd.DX) ($curY + $pd.DY) $pd.RX $pd.RY $false $cMain $cDark $cHi;
        Render-Frame $i;
        Start-Sleep -Milliseconds 22;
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
        if ([Console]::KeyAvailable) { return; }
        Draw-TrunkSegment $cx $curY 3 0;
        $curY--;
        Render-Frame $s;
        Start-Sleep -Milliseconds 15;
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
        if ([Console]::KeyAvailable) { return; }
        $y    = ($folStart - $step);
        $prog = ($step / [double]$folH);
        $hw   = if ($prog -lt 0.2) { 3 } elseif ($prog -lt 0.7) { 4 } elseif ($prog -lt 0.9) { 2 } else { 1 };
        for ($dx = (-$hw); ($dx -le $hw); $dx++) {
            $ch  = if ($dx -eq (-$hw)) { '(' } elseif ($dx -eq $hw) { ')' } else { $leaves[$rng.Next(0, $leaves.Count)] };
            $col = if ($dx -lt 0) { $cHi } elseif ($dx -eq 0) { $cMain } else { $cDark };
            Set-BaseCell ($cx + $dx) $y $ch $col;
        }
        Render-Frame $step;
        Start-Sleep -Milliseconds 14;
    }
    Set-BaseCell $cx ($topY - 1) '^' $cHi;
}

function Grow-Current {
    Init-Canvas;
    Build-Sky;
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
    }
}

[Console]::Write("$esc[?25l");
try {
    Grow-Current;
    $tick = 0;
    $loopWait = 0;
    while ($true) {
        if ([Console]::KeyAvailable) {
            $k = [Console]::ReadKey($true);
            if (($k.Key -eq 'Q') -or ($k.Key -eq 'Escape')) { break; }
            if ($k.Key -eq 'R') { Grow-Current; $loopWait = 0; }
            if ($k.Key -eq 'T') { $typeIdx    = Next-Idx $typeIdx  $typeOrder.Count; Grow-Current; $loopWait = 0; }
            if ($k.Key -eq 'P') { $typeIdx    = Prev-Idx $typeIdx  $typeOrder.Count; Grow-Current; $loopWait = 0; }
            if ($k.Key -eq 'C') { $colorIdx   = Next-Idx $colorIdx $leafOrder.Count; Grow-Current; $loopWait = 0; }
            if ($k.Key -eq 'D') { $isNight    = -not $isNight;    Grow-Current; $loopWait = 0; }
            if ($k.Key -eq 'W') { $windActive = -not $windActive; }
            if ($k.Key -eq 'H') { $showHud    = -not $showHud; }
            if ($k.Key -eq 'L') { $autoLoop   = -not $autoLoop;   $loopWait = 0; }
        }
        $tick++;
        Render-Frame $tick;
        if ($autoLoop) {
            $loopWait++;
            if ($loopWait -ge 70) { Grow-Current; $loopWait = 0; }
        }
        Start-Sleep -Milliseconds 95;
    }
} finally {
    [Console]::Write("$esc[2J$esc[H$esc[?25h");
}
