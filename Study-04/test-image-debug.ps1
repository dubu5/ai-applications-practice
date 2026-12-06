#!/usr/bin/env pwsh
# Debug image recognition - detailed response inspection

Write-Host "`n[IMAGE RECOGNITION - DEBUG MODE]`n" -ForegroundColor Cyan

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

Write-Host "[STEP 1] Image Prepared" -ForegroundColor Green
Write-Host "  File: $imagePath" -ForegroundColor Gray
Write-Host "  Size: $($imageBytes.Length) bytes" -ForegroundColor Gray
Write-Host "  Base64: $($base64Image.Length) characters`n" -ForegroundColor Gray

# API setup
$apiUrl = "https://openrouter.ai/api/v1/chat/completions"
$headers = @{
    "Authorization" = "Bearer $apiKey"
    "Content-Type" = "application/json"
}

$dataUri = "data:image/png;base64,$base64Image"

# Request body with detailed inspection
$messageContent = @(
    @{
        type = "text"
        text = "What shapes and colors are in this image? List each one."
    },
    @{
        type = "image_url"
        image_url = @{
            url = $dataUri
        }
    }
)

$requestBody = @{
    model = "nvidia/nemotron-3.5-super-vl:free"
    messages = @(
        @{
            role = "user"
            content = $messageContent
        }
    )
    temperature = 0.7
    max_tokens = 200
}

Write-Host "[STEP 2] Request Body" -ForegroundColor Green
Write-Host "  Model: nvidia/nemotron-3.5-super-vl:free" -ForegroundColor Gray
Write-Host "  Max Tokens: 200" -ForegroundColor Gray
Write-Host "  Message Content Items: $($messageContent.Count)" -ForegroundColor Gray
Write-Host "  - Text message present" -ForegroundColor Gray
Write-Host "  - Image URI present (Base64 data: format)" -ForegroundColor Gray

$jsonBody = $requestBody | ConvertTo-Json -Depth 10

Write-Host "`n[STEP 3] Sending Request..." -ForegroundColor Yellow

try {
    $response = Invoke-RestMethod `
        -Uri $apiUrl `
        -Method Post `
        -Headers $headers `
        -Body $jsonBody `
        -TimeoutSec 60

    Write-Host "✅ Response Received" -ForegroundColor Green

    # Detailed response inspection
    Write-Host "`n[STEP 4] Response Details" -ForegroundColor Cyan
    Write-Host "  Model: $($response.model)" -ForegroundColor Gray
    Write-Host "  ID: $($response.id)" -ForegroundColor Gray
    Write-Host "  Created: $($response.created)" -ForegroundColor Gray

    Write-Host "`n[STEP 5] Message Content" -ForegroundColor Cyan
    $choice = $response.choices[0]
    Write-Host "  Finish Reason: $($choice.finish_reason)" -ForegroundColor Gray
    Write-Host "  Message Role: $($choice.message.role)" -ForegroundColor Gray

    $content = $choice.message.content
    Write-Host "`n  Response Content Type: $($content.GetType().Name)" -ForegroundColor Gray
    Write-Host "  Response Content Length: $($content.Length) characters" -ForegroundColor Gray

    if ($content.Length -gt 0) {
        Write-Host "`n  ✅ CONTENT PRESENT`n" -ForegroundColor Green
        Write-Host "  Response:" -ForegroundColor Cyan
        Write-Host "  " + ($content -replace '\n', "`n  ") -ForegroundColor White
    } else {
        Write-Host "`n  ⚠️ CONTENT EMPTY OR NULL`n" -ForegroundColor Yellow
        Write-Host "  Possible causes:" -ForegroundColor Yellow
        Write-Host "    1. Model didn't recognize the image" -ForegroundColor Yellow
        Write-Host "    2. Image URI format issue" -ForegroundColor Yellow
        Write-Host "    3. Model returned empty response" -ForegroundColor Yellow
    }

    Write-Host "`n[STEP 6] Token Usage" -ForegroundColor Cyan
    Write-Host "  Prompt Tokens: $($response.usage.prompt_tokens)" -ForegroundColor Gray
    Write-Host "  Completion Tokens: $($response.usage.completion_tokens)" -ForegroundColor Gray
    Write-Host "  Total: $($response.usage.prompt_tokens + $response.usage.completion_tokens)" -ForegroundColor Gray

    # Save full response to file for inspection
    $debugFile = ".\image-recognition-debug.json"
    $response | ConvertTo-Json -Depth 10 | Out-File -FilePath $debugFile -Encoding UTF8

    Write-Host "`n[STEP 7] Full Response Saved" -ForegroundColor Green
    Write-Host "  File: $debugFile" -ForegroundColor Gray

} catch {
    Write-Host "❌ Error: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "`n[ERROR DETAILS]" -ForegroundColor Yellow

    if ($_.Exception.Response) {
        try {
            $errorBody = $_.Exception.Response.Content.ReadAsStringAsync().Result
            Write-Host "Response Body:" -ForegroundColor Red
            Write-Host $errorBody -ForegroundColor Red
        } catch {}
    }
}

Write-Host "`n"
