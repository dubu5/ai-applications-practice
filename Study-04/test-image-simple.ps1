#!/usr/bin/env pwsh
# Simple image recognition test with smaller max_tokens

Write-Host "`n[IMAGE RECOGNITION TEST - SIMPLIFIED]`n" -ForegroundColor Cyan

# Load API key
$apiKey = (Select-String -Path ".\\.env" -Pattern 'OPENROUTER_API_KEY' | ForEach-Object {
    $_.Line -split '=' | Select-Object -Last 1
}).Trim()

if (-not $apiKey) {
    Write-Host "Error: API key not found" -ForegroundColor Red
    exit 1
}

# Check/create test image
$imagePath = ".\test_image.png"
if (-not (Test-Path $imagePath)) {
    Write-Host "Creating test image..." -ForegroundColor Yellow
    & .\create-test-image.ps1
}

# Convert to Base64
$imageBytes = [System.IO.File]::ReadAllBytes($imagePath)
$base64Image = [System.Convert]::ToBase64String($imageBytes)

Write-Host "Image loaded and converted to Base64" -ForegroundColor Green
Write-Host "Base64 size: $($base64Image.Length) characters`n" -ForegroundColor Gray

# Prepare request
$apiUrl = "https://openrouter.ai/api/v1/chat/completions"
$headers = @{
    "Authorization" = "Bearer $apiKey"
    "Content-Type" = "application/json"
}

$requestBody = @{
    model = "nvidia/nemotron-3.5-super-vl:free"
    messages = @(
        @{
            role = "user"
            content = @(
                @{
                    type = "text"
                    text = "What colors and shapes do you see in this image? List them."
                },
                @{
                    type = "image"
                    image = $base64Image
                    media_type = "image/png"
                }
            )
        }
    )
    temperature = 0.7
    max_tokens = 100
} | ConvertTo-Json -Depth 10

Write-Host "Sending API request to Nemotron VL model..." -ForegroundColor Yellow

try {
    $response = Invoke-RestMethod `
        -Uri $apiUrl `
        -Method Post `
        -Headers $headers `
        -Body $requestBody `
        -TimeoutSec 60

    $responseText = $response.choices[0].message.content

    Write-Host "`n✅ SUCCESS - Image Recognition Response:`n" -ForegroundColor Green
    Write-Host $responseText -ForegroundColor White

    Write-Host "`n📊 Statistics:" -ForegroundColor Cyan
    Write-Host "  Model: $($response.model)" -ForegroundColor Gray
    Write-Host "  Tokens used: $($response.usage.prompt_tokens + $response.usage.completion_tokens)" -ForegroundColor Gray
    Write-Host "  Finish reason: $($response.choices[0].finish_reason)" -ForegroundColor Gray

} catch {
    Write-Host "`n❌ Error: $($_.Exception.Message)" -ForegroundColor Red

    if ($_.Exception.Message -like "*429*") {
        Write-Host "   (Rate limit - try again after a few minutes)" -ForegroundColor Yellow
    }
}

Write-Host "`n"
