# Rebuild the toolkit tray icon using Windows drawing primitives.
Add-Type -AssemblyName System.Drawing

function New-RoundedPath([float]$X, [float]$Y, [float]$Width, [float]$Height, [float]$Radius) {
    $path = [System.Drawing.Drawing2D.GraphicsPath]::new()
    $diameter = $Radius * 2
    $path.AddArc($X, $Y, $diameter, $diameter, 180, 90)
    $path.AddArc(($X + $Width - $diameter), $Y, $diameter, $diameter, 270, 90)
    $path.AddArc(($X + $Width - $diameter), ($Y + $Height - $diameter), $diameter, $diameter, 0, 90)
    $path.AddArc($X, ($Y + $Height - $diameter), $diameter, $diameter, 90, 90)
    $path.CloseFigure()
    return $path
}

function Fill-Rounded($Graphics, $Color, $X, $Y, $Width, $Height, $Radius) {
    $path = New-RoundedPath $X $Y $Width $Height $Radius
    $brush = [System.Drawing.SolidBrush]::new([System.Drawing.ColorTranslator]::FromHtml($Color))
    $Graphics.FillPath($brush, $path)
    $brush.Dispose()
    $path.Dispose()
}

$bitmap = [System.Drawing.Bitmap]::new(1024, 1024, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$graphics = [System.Drawing.Graphics]::FromImage($bitmap)
$graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$graphics.ScaleTransform(4, 4)
Fill-Rounded $graphics '#10283F' 8 8 240 240 52
Fill-Rounded $graphics '#163C52' 17 17 222 222 45

# Head, hair, and relaxed shoulders.
$skin = [System.Drawing.SolidBrush]::new([System.Drawing.ColorTranslator]::FromHtml('#FFD19A'))
$graphics.FillEllipse($skin, 66, 38, 62, 67)
$skin.Dispose()
$hair = [System.Drawing.SolidBrush]::new([System.Drawing.ColorTranslator]::FromHtml('#10283F'))
$graphics.FillPie($hair, 62, 30, 70, 61, 180, 180)
$hair.Dispose()
Fill-Rounded $graphics '#39D4B0' 48 106 88 79 29

# Forearms reach toward the keyboard.
$arm = [System.Drawing.Pen]::new([System.Drawing.ColorTranslator]::FromHtml('#FFD19A'), 13)
$arm.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
$arm.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
$graphics.DrawLine($arm, 91, 130, 134, 157)
$graphics.DrawLine($arm, 115, 121, 161, 151)
$arm.Dispose()

# Keyboard and its keys.
Fill-Rounded $graphics '#081C30' 37 157 183 66 16
Fill-Rounded $graphics '#54E1C2' 42 153 173 62 14
for ($row = 0; $row -lt 2; $row++) {
    for ($column = 0; $column -lt 6; $column++) {
        Fill-Rounded $graphics '#16455A' (52 + 26 * $column) (162 + 15 * $row) 19 10 3
    }
}
Fill-Rounded $graphics '#16455A' 78 193 96 10 4
$graphics.Dispose()

$root = Split-Path $PSScriptRoot -Parent
$directory = Join-Path $root 'assets'
[System.IO.Directory]::CreateDirectory($directory) | Out-Null
$sizes = @(16, 20, 24, 32, 48, 64, 128, 256)
$images = @()
foreach ($size in $sizes) {
    $small = [System.Drawing.Bitmap]::new($size, $size, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
    $g = [System.Drawing.Graphics]::FromImage($small)
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $g.DrawImage($bitmap, 0, 0, $size, $size)
    $g.Dispose()
    $stream = [System.IO.MemoryStream]::new()
    $small.Save($stream, [System.Drawing.Imaging.ImageFormat]::Png)
    $images += ,$stream.ToArray()
    if ($size -eq 256) {
        [System.IO.File]::WriteAllBytes((Join-Path $directory 'toolkit.png'), $stream.ToArray())
    }
    $stream.Dispose()
    $small.Dispose()
}
$bitmap.Dispose()
$file = [System.IO.File]::Create((Join-Path $directory 'toolkit.ico'))
$writer = [System.IO.BinaryWriter]::new($file)
$writer.Write([uint16]0)
$writer.Write([uint16]1)
$writer.Write([uint16]$sizes.Count)
$offset = 6 + 16 * $sizes.Count
for ($i = 0; $i -lt $sizes.Count; $i++) {
    $dimension = if ($sizes[$i] -eq 256) { 0 } else { $sizes[$i] }
    $writer.Write([byte]$dimension)
    $writer.Write([byte]$dimension)
    $writer.Write([byte]0)
    $writer.Write([byte]0)
    $writer.Write([uint16]1)
    $writer.Write([uint16]32)
    $writer.Write([uint32]$images[$i].Length)
    $writer.Write([uint32]$offset)
    $offset += $images[$i].Length
}
foreach ($image in $images) { $writer.Write([byte[]]$image) }
$writer.Dispose()
$file.Dispose()
