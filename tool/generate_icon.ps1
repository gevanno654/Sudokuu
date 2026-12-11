# Draws the Sudokuu launcher icon: a cobalt rounded square holding a 3x3 grid
# with white cells, one gold center cell, and the digits 9/4/1/7/3.
#
# Run: powershell -ExecutionPolicy Bypass -File tool/generate_icon.ps1
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$size = 1024
$outDir = Join-Path $PSScriptRoot '..\assets\icon'
$outDir = [System.IO.Path]::GetFullPath($outDir)
New-Item -ItemType Directory -Force -Path $outDir | Out-Null
$outFile = Join-Path $outDir 'app_icon.png'

$cobalt = [System.Drawing.ColorTranslator]::FromHtml('#004AC6')
$blue = [System.Drawing.ColorTranslator]::FromHtml('#2563EB')
$white = [System.Drawing.Color]::White
$cream = [System.Drawing.ColorTranslator]::FromHtml('#FEF3C7')
$gold = [System.Drawing.ColorTranslator]::FromHtml('#92400E')

$bitmap = New-Object System.Drawing.Bitmap $size, $size
$graphics = [System.Drawing.Graphics]::FromImage($bitmap)
$graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$graphics.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAlias
$graphics.Clear([System.Drawing.Color]::Transparent)

# Cobalt rounded square body.
$radius = 224
$path = New-Object System.Drawing.Drawing2D.GraphicsPath
$path.AddArc(0, 0, $radius, $radius, 180, 90)
$path.AddArc($size - $radius, 0, $radius, $radius, 270, 90)
$path.AddArc($size - $radius, $size - $radius, $radius, $radius, 0, 90)
$path.AddArc(0, $size - $radius, $radius, $radius, 90, 90)
$path.CloseFigure()
$graphics.FillPath((New-Object System.Drawing.SolidBrush $cobalt), $path)

# 3x3 grid of cells.
$padding = 160
$gap = 24
$cell = [int](($size - 2 * $padding - 2 * $gap) / 3)
$cellRadius = 28

for ($row = 0; $row -lt 3; $row++) {
    for ($col = 0; $col -lt 3; $col++) {
        $x = $padding + $col * ($cell + $gap)
        $y = $padding + $row * ($cell + $gap)
        $index = $row * 3 + $col
        $center = $index -eq 4
        $fill = if ($center) { $cream } elseif ($index % 2 -eq 1) { $blue } else { $white }

        $cellPath = New-Object System.Drawing.Drawing2D.GraphicsPath
        $cellPath.AddArc($x, $y, $cellRadius, $cellRadius, 180, 90)
        $cellPath.AddArc($x + $cell - $cellRadius, $y, $cellRadius, $cellRadius, 270, 90)
        $cellPath.AddArc($x + $cell - $cellRadius, $y + $cell - $cellRadius, $cellRadius, $cellRadius, 0, 90)
        $cellPath.AddArc($x, $y + $cell - $cellRadius, $cellRadius, $cellRadius, 90, 90)
        $cellPath.CloseFigure()
        $graphics.FillPath((New-Object System.Drawing.SolidBrush $fill), $cellPath)
    }
}

# Digits on the odd cells (4, 1, 7, 3 and the gold 1).
$digitMap = @{ 1 = '9'; 3 = '4'; 4 = '1'; 5 = '7'; 7 = '3' }
$font = New-Object System.Drawing.Font('Segoe UI', ($cell * 0.52), [System.Drawing.FontStyle]::Bold, [System.Drawing.GraphicsUnit]::Pixel)
$format = New-Object System.Drawing.StringFormat
$format.Alignment = [System.Drawing.StringAlignment]::Center
$format.LineAlignment = [System.Drawing.StringAlignment]::Center

foreach ($index in @(1, 3, 4, 5, 7)) {
    $row = [int][math]::Floor($index / 3)
    $col = $index % 3
    $x = $padding + $col * ($cell + $gap)
    $y = $padding + $row * ($cell + $gap)
    $rect = New-Object System.Drawing.RectangleF $x, $y, $cell, $cell
    $color = if ($index -eq 4) { $gold } else { $white }
    $brush = New-Object System.Drawing.SolidBrush $color
    $graphics.DrawString($digitMap[$index], $font, $brush, $rect, $format)
}

$graphics.Dispose()
$bitmap.Save($outFile, [System.Drawing.Imaging.ImageFormat]::Png)
$bitmap.Dispose()
Write-Host "Wrote $outFile"