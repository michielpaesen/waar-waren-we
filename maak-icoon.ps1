# Maakt het app-icoon van de website (tv-schermpje met de vier dienstkleuren) in verschillende maten.
Add-Type -AssemblyName System.Drawing

function New-RoundRect([single]$x, [single]$y, [single]$w, [single]$h, [single]$r) {
    $p = New-Object System.Drawing.Drawing2D.GraphicsPath
    $d = 2 * $r
    $p.AddArc($x, $y, $d, $d, 180, 90)
    $p.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
    $p.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90)
    $p.AddArc($x, $y + $h - $d, $d, $d, 90, 90)
    $p.CloseFigure()
    return $p
}

function New-Icon([int]$n, [string]$path) {
    $bmp = New-Object System.Drawing.Bitmap $n, $n
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = 'AntiAlias'
    $g.Clear([System.Drawing.Color]::FromArgb(255, 16, 18, 23))
    $accent = [System.Drawing.Color]::FromArgb(255, 255, 200, 87)
    $colors = @(
        [System.Drawing.Color]::FromArgb(255, 229, 72, 77),    # Netflix
        [System.Drawing.Color]::FromArgb(255, 79, 216, 196),   # VRT MAX
        [System.Drawing.Color]::FromArgb(255, 255, 138, 92),   # VTM GO
        [System.Drawing.Color]::FromArgb(255, 255, 111, 174)   # Play
    )
    $u = $n / 100.0   # alles in procenten van de breedte; inhoud blijft binnen het midden (veilig voor ronde iconen)

    # tv-kast
    $kast = New-RoundRect (18 * $u) (24 * $u) (64 * $u) (46 * $u) (7 * $u)
    $g.FillPath((New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb(255, 31, 35, 45))), $kast)
    $pen = New-Object System.Drawing.Pen $accent, ([single](4.5 * $u))
    $g.DrawPath($pen, $kast)

    # scherm: vier gekleurde tegels
    $tw = 25 * $u; $th = 15 * $u; $gap = 3 * $u
    $x0 = 50 * $u - $tw - $gap / 2; $y0 = 47 * $u - $th - $gap / 2
    for ($i = 0; $i -lt 4; $i++) {
        $x = $x0 + ($i % 2) * ($tw + $gap)
        $y = $y0 + [math]::Floor($i / 2) * ($th + $gap)
        $t = New-RoundRect $x $y $tw $th (2.5 * $u)
        $g.FillPath((New-Object System.Drawing.SolidBrush $colors[$i]), $t)
    }

    # voetje
    $voet = New-Object System.Drawing.Pen $accent, ([single](4.5 * $u))
    $voet.StartCap = 'Round'; $voet.EndCap = 'Round'
    $g.DrawLine($voet, (40 * $u), (78 * $u), (60 * $u), (78 * $u))
    $g.DrawLine($voet, (50 * $u), (72 * $u), (50 * $u), (78 * $u))

    $g.Dispose()
    $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
}

New-Icon 512 (Join-Path $PSScriptRoot "icon-512.png")
New-Icon 192 (Join-Path $PSScriptRoot "icon-192.png")
New-Icon 180 (Join-Path $PSScriptRoot "apple-touch-icon.png")
New-Icon 32  (Join-Path $PSScriptRoot "favicon-32.png")
"Iconen gemaakt in $PSScriptRoot"
