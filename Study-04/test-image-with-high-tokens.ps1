#!/usr/bin/env pwsh
# Test Nemotron VL with high max_tokens (2000)

Write-Host "`n[IMAGE RECOGNITION - HIGH TOKENS TEST]`n" -ForegroundColor Cyan

# Load API key
$apiKey = (Select-String -Path ".\\.env" -Pattern 'OPENROUTER_API_KEY' | ForEach-Object {
    $_.Line -split '=' | Select-Object -Last 1
}).Trim()

if (-not $apiKey) {
    Write-Host "Error: API key not found" -ForegroundColor Red
    exit 1
}

# Get/create image
$imagePath = ".\test_image.png"
if (-not (Test-Path $imagePath)) {
    Write-Host "Creating test image..." -ForegroundColor Yellow
    & .\create-test-image.ps1 | Out-Null
}

# Convert to Base64
$imageBytes = [System.IO.File]::ReadAllBytes($imagePath)
$base64Image = [System.Convert]::ToBase64String($imageBytes)
$dataUri = "data:image/png;base64,$base64Image"

Write-Host "✅ Image loaded" -ForegroundColor Green
Write-Host "   File: $imagePath" -ForegroundColor Gray
Write-Host "   Size: $($imageBytes.Length) bytes" -ForegroundColor Gray
Write-Host "   Base64: $('{0:N0}' -f $base64Image.Length) characters`n" -ForegroundColor Gray

# API request
$apiUrl = "https://openrouter.ai/api/v1/chat/completions"
$headers = @{
    "Authorization" = "Bearer $apiKey"
    "Content-Type" = "application/json"
}

Write-Host "Sending request to Nemotron VL with max_tokens=2000..." -ForegroundColor Yellow
Write-Host "Model: nvidia/nemotron-3.5-super-vl:free" -ForegroundColor Gray
Write-Host "Question: Describe this image in detail`n" -ForegroundColor Gray

$requestBody = @{
    model = "nvidia/nemotron-3.5-super-vl:free"
    messages = @(
        @{
            role = "user"
            content = @(
                @{
                    type = "text"
                    text = "Describe this image in detail. What shapes, colors, and text do you see? List everything."
                },
                @{
                    type = "image_url"
                    image_url = @{
                        url = $dataUri
                    }
                }
            )
        }
    )
    temperature = 0.7
    max_tokens = 2000
} | ConvertTo-Json -Depth 10

try {
    $startTime = Get-Date

    $response = Invoke-RestMethod `
        -Uri $apiUrl `
        -Method Post `
        -Headers $headers `
        -Body $requestBody `
        -TimeoutSec 60

    $endTime = Get-Date
    $duration = ($endTime - $startTime).TotalSeconds

    $imageDescription = $response.choices[0].message.content

    Write-Host "✅ RESPONSE RECEIVED`n" -ForegroundColor Green
    Write-Host "════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host "IMAGE DESCRIPTION" -ForegroundColor Cyan
    Write-Host "════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host ""
    Write-Host $imageDescription -ForegroundColor White
    Write-Host ""
    Write-Host "════════════════════════════════════════" -ForegroundColor Cyan

    Write-Host "`n📊 STATISTICS" -ForegroundColor Cyan
    Write-Host "  Model: $($response.model)" -ForegroundColor Gray
    Write-Host "  Finish Reason: $($response.choices[0].finish_reason)" -ForegroundColor Gray
    Write-Host "  Prompt Tokens: $($response.usage.prompt_tokens)" -ForegroundColor Gray
    Write-Host "  Completion Tokens: $($response.usage.completion_tokens)" -ForegroundColor Gray
    Write-Host "  Total Tokens: $($response.usage.prompt_tokens + $response.usage.completion_tokens)" -ForegroundColor Gray
    Write-Host "  Response Time: ${duration}s`n" -ForegroundColor Gray

    # Save to file for reference
    $outputFile = ".\image-description-output.txt"
    @"
IMAGE RECOGNITION RESULT
Generated: $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')

MODEL: nvidia/nemotron-3.5-super-vl:free
IMAGE: test_image.png

DESCRIPTION:
─────────────────────────────────────────
$imageDescription
─────────────────────────────────────────

METADATA:
  Prompt Tokens: $($response.usage.prompt_tokens)
  Completion Tokens: $($response.usage.completion_tokens)
  Total Tokens: $($response.usage.prompt_tokens + $response.usage.completion_tokens)
  Finish Reason: $($response.choices[0].finish_reason)
  Response Time: ${duration}s
"@ | Out-File -FilePath $outputFile -Encoding UTF8

    Write-Host "✅ Output saved to: $outputFile" -ForegroundColor Green

} catch {
    Write-Host "❌ Error: $($_.Exception.Message)" -ForegroundColor Red

    if ($_.Exception.Response) {
        try {
            $errorBody = $_.Exception.Response.Content.ReadAsStringAsync().Result
            Write-Host "Details: $errorBody" -ForegroundColor Red
        } catch {}
    }
}

Write-Host "`n"
