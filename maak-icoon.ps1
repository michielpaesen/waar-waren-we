# Maakt het icoon "TV" (gele letters met vier kleurstreepjes = Netflix, VRT MAX, VTM GO, Play)
# voor de website (verschillende maten) en icoon + banner voor de Google TV-app.
Add-Type -AssemblyName System.Drawing

function New-RoundRect([single]$x, [single]$y, [single]$w, [single]$h, [single]$r) {
    $p = New-Object System.Drawing.Drawing2D.GraphicsPath
    $d = 2 * $r
    $p.AddArc($x, $y, $d, $d, 180, 90); $p.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
    $p.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90); $p.AddArc($x, $y + $h - $d, $d, $d, 90, 90)
    $p.CloseFigure(); return $p
}
$BG = [System.Drawing.Color]::FromArgb(255, 16, 18, 23)
$ACC = [System.Drawing.Color]::FromArgb(255, 255, 200, 87)
$C = @([System.Drawing.Color]::FromArgb(255, 229, 72, 77), [System.Drawing.Color]::FromArgb(255, 79, 216, 196),
       [System.Drawing.Color]::FromArgb(255, 255, 138, 92), [System.Drawing.Color]::FromArgb(255, 255, 111, 174))

# Tekent het logo gecentreerd rond (cx, cy) met breedte-eenheid u (logo is ~60u breed).
function Draw-Logo($g, [single]$cx, [single]$cy, [single]$u) {
    $f = New-Object System.Drawing.Font("Segoe UI Black", ([single](40 * $u)), [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
    $sf = New-Object System.Drawing.StringFormat; $sf.Alignment = 'Center'; $sf.LineAlignment = 'Center'
    $g.DrawString("TV", $f, (New-Object System.Drawing.SolidBrush $ACC), (New-Object System.Drawing.RectangleF ($cx - 50 * $u), ($cy - 48 * $u), (100 * $u), (80 * $u)), $sf)
    for ($i = 0; $i -lt 4; $i++) {
        $g.FillPath((New-Object System.Drawing.SolidBrush $C[$i]), (New-RoundRect ($cx + (-29 + $i * 15.5) * $u) ($cy + 20 * $u) (12 * $u) (6 * $u) (3 * $u)))
    }
}

function New-Picture([int]$w, [int]$h, [single]$u, [string]$path) {
    $bmp = New-Object System.Drawing.Bitmap $w, $h
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = 'AntiAlias'; $g.TextRenderingHint = 'AntiAliasGridFit'
    $g.Clear($BG)
    Draw-Logo $g ($w / 2) ($h / 2) $u
    $g.Dispose()
    $bmp.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
}

$web = $PSScriptRoot
$tv = Join-Path (Split-Path $PSScriptRoot -Parent) "res\drawable-nodpi"
foreach ($n in 512, 192, 180, 32) {
    $naam = @{ 512 = 'icon-512.png'; 192 = 'icon-192.png'; 180 = 'apple-touch-icon.png'; 32 = 'favicon-32.png' }[$n]
    New-Picture $n $n ($n / 100.0) (Join-Path $web $naam)
}
New-Picture 192 192 1.92 (Join-Path $tv "icon.png")
New-Picture 320 180 2.4 (Join-Path $tv "banner.png")
"Iconen gemaakt in $web en $tv"
