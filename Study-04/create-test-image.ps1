#!/usr/bin/env pwsh
# Create a test image using .NET/Windows API

Add-Type -AssemblyName System.Drawing

$width = 400
$height = 300
$outputPath = ".\test_image.png"

# Create bitmap
$bitmap = New-Object System.Drawing.Bitmap($width, $height)
$graphics = [System.Drawing.Graphics]::FromImage($bitmap)

# Set background to white
$graphics.Clear([System.Drawing.Color]::White)

# Draw shapes with different colors
$redBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::Red)
$blueBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::Blue)
$greenBrush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::Green)
$blackPen = New-Object System.Drawing.Pen([System.Drawing.Color]::Black, 2)

# Red rectangle
$graphics.FillRectangle($redBrush, 50, 50, 100, 100)
$graphics.DrawRectangle($blackPen, 50, 50, 100, 100)

# Blue circle (ellipse)
$graphics.FillEllipse($blueBrush, 250, 50, 100, 100)
$graphics.DrawEllipse($blackPen, 250, 50, 100, 100)

# Green triangle
$points = @(
    [System.Drawing.PointF]::new(200, 200),
    [System.Drawing.PointF]::new(100, 280),
    [System.Drawing.PointF]::new(300, 280)
)
$graphics.FillPolygon($greenBrush, $points)
$graphics.DrawPolygon($blackPen, $points)

# Add text
$font = New-Object System.Drawing.Font("Arial", 14)
$brush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::Black)
$graphics.DrawString("Test Image", $font, $brush, 150, 220)
$graphics.DrawString("Red Rectangle, Blue Circle, Green Triangle", $font, $brush, 50, 250)

# Save image
$bitmap.Save($outputPath, [System.Drawing.Imaging.ImageFormat]::Png)

# Cleanup
$graphics.Dispose()
$bitmap.Dispose()
$redBrush.Dispose()
$blueBrush.Dispose()
$greenBrush.Dispose()
$blackPen.Dispose()
$brush.Dispose()
$font.Dispose()

Write-Host "✅ Test image created: $outputPath" -ForegroundColor Green
Write-Host "   Size: ${width}x${height} pixels" -ForegroundColor Gray
Write-Host "   Contains: Red rectangle, Blue circle, Green triangle, Text" -ForegroundColor Gray
