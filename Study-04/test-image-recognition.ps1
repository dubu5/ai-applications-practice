#!/usr/bin/env pwsh
# Test image recognition with Base64 encoded image

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "OpenRouter Image Recognition Test" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan

# 1. Load API key from .env
Write-Host "`n[STEP 1] Loading API credentials..." -ForegroundColor Yellow

$envFile = ".\\.env"
if (-not (Test-Path $envFile)) {
    Write-Host "❌ .env file not found" -ForegroundColor Red
    exit 1
}

$apiKey = (Select-String -Path $envFile -Pattern 'OPENROUTER_API_KEY' | ForEach-Object {
    $_.Line -split '=' | Select-Object -Last 1
}).Trim()

if (-not $apiKey) {
    Write-Host "❌ API key not found in .env" -ForegroundColor Red
    exit 1
}

Write-Host "✅ API key loaded (length: $($apiKey.Length))" -ForegroundColor Green

# 2. Check test image exists
Write-Host "`n[STEP 2] Checking test image..." -ForegroundColor Yellow

$imagePath = ".\test_image.png"
if (-not (Test-Path $imagePath)) {
    Write-Host "⚠️  Test image not found. Creating one..." -ForegroundColor Yellow
    & .\create-test-image.ps1
}

$imageSize = (Get-Item $imagePath).Length / 1KB
Write-Host "✅ Test image found: $imagePath (${imageSize}KB)" -ForegroundColor Green

# 3. Convert image to Base64
Write-Host "`n[STEP 3] Converting image to Base64..." -ForegroundColor Yellow

$imageBytes = [System.IO.File]::ReadAllBytes($imagePath)
$base64Image = [System.Convert]::ToBase64String($imageBytes)

Write-Host "✅ Image converted to Base64" -ForegroundColor Green
Write-Host "   Base64 length: $($base64Image.Length) characters" -ForegroundColor Gray

# 4. Prepare API request
Write-Host "`n[STEP 4] Preparing API request..." -ForegroundColor Yellow

$apiUrl = "https://openrouter.ai/api/v1/chat/completions"
$headers = @{
    "Authorization" = "Bearer $apiKey"
    "Content-Type" = "application/json"
}

# Primary model: Nemotron VL (vision + language)
$primaryModel = "nvidia/nemotron-3.5-super-vl:free"

# Fallback model for 429 errors
$fallbackModel = "openrouter/free"

Write-Host "✅ API endpoint: $apiUrl" -ForegroundColor Green
Write-Host "   Primary model: $primaryModel" -ForegroundColor Gray
Write-Host "   Fallback model: $fallbackModel" -ForegroundColor Gray

# 5. Send image recognition request
Write-Host "`n[STEP 5] Sending image recognition request..." -ForegroundColor Yellow
Write-Host "   (Please wait, first request may take 1-2 minutes)" -ForegroundColor Gray

$requestBody = @{
    model = $primaryModel
    messages = @(
        @{
            role = "user"
            content = @(
                @{
                    type = "text"
                    text = "Describe this image in detail. What shapes, colors, and text do you see? Answer in English."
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
    max_tokens = 200
} | ConvertTo-Json -Depth 10

$startTime = Get-Date

try {
    $response = Invoke-RestMethod `
        -Uri $apiUrl `
        -Method Post `
        -Headers $headers `
        -Body $requestBody `
        -TimeoutSec 60

    $endTime = Get-Date
    $duration = ($endTime - $startTime).TotalSeconds

    Write-Host "✅ Response received successfully in $($duration)s" -ForegroundColor Green
    Write-Host "   Model used: $($response.model)" -ForegroundColor Gray

    # Extract and display response
    $responseContent = $response.choices[0].message.content

    Write-Host "`n[RESULT] Image Recognition Output:" -ForegroundColor Cyan
    Write-Host "═════════════════════════════════════════" -ForegroundColor Cyan
    Write-Host $responseContent -ForegroundColor White
    Write-Host "═════════════════════════════════════════" -ForegroundColor Cyan

    # Display statistics
    Write-Host "`n[STATS]" -ForegroundColor Cyan
    Write-Host "  Prompt Tokens: $($response.usage.prompt_tokens)" -ForegroundColor Gray
    Write-Host "  Completion Tokens: $($response.usage.completion_tokens)" -ForegroundColor Gray
    Write-Host "  Total Tokens: $($response.usage.prompt_tokens + $response.usage.completion_tokens)" -ForegroundColor Gray
    Write-Host "  Finish Reason: $($response.choices[0].finish_reason)" -ForegroundColor Gray
    Write-Host "  Response Time: $($duration)s" -ForegroundColor Gray

    Write-Host "`n✅ TEST PASSED - Image recognition successful!" -ForegroundColor Green

} catch {
    $errorMsg = $_.Exception.Message
    $endTime = Get-Date
    $duration = ($endTime - $startTime).TotalSeconds

    Write-Host "❌ Request failed with error:" -ForegroundColor Red
    Write-Host "   Error: $errorMsg" -ForegroundColor Red

    # Check for specific error codes
    if ($errorMsg -like "*429*" -or $errorMsg -like "*Too Many Requests*") {
        Write-Host "   Cause: Rate limit on primary model" -ForegroundColor Yellow
        Write-Host "`n[RETRY] Attempting fallback model: $fallbackModel" -ForegroundColor Yellow

        # Try with fallback model
        Start-Sleep -Seconds 5

        $fallbackBody = @{
            model = $fallbackModel
            messages = @(
                @{
                    role = "user"
                    content = @(
                        @{
                            type = "text"
                            text = "Describe this image in detail. What shapes, colors, and text do you see? Answer in English."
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
            max_tokens = 200
        } | ConvertTo-Json -Depth 10

        try {
            $fallbackResponse = Invoke-RestMethod `
                -Uri $apiUrl `
                -Method Post `
                -Headers $headers `
                -Body $fallbackBody `
                -TimeoutSec 60

            $fallbackEndTime = Get-Date
            $fallbackDuration = ($fallbackEndTime - $endTime).TotalSeconds

            Write-Host "✅ Fallback request successful in $($fallbackDuration)s" -ForegroundColor Green
            Write-Host "   Model used: $($fallbackResponse.model)" -ForegroundColor Gray

            $fallbackContent = $fallbackResponse.choices[0].message.content

            Write-Host "`n[RESULT] Image Recognition Output (Fallback):" -ForegroundColor Cyan
            Write-Host "═════════════════════════════════════════" -ForegroundColor Cyan
            Write-Host $fallbackContent -ForegroundColor White
            Write-Host "═════════════════════════════════════════" -ForegroundColor Cyan

            Write-Host "`n[STATS - FALLBACK]" -ForegroundColor Cyan
            Write-Host "  Model: $($fallbackResponse.model)" -ForegroundColor Gray
            Write-Host "  Prompt Tokens: $($fallbackResponse.usage.prompt_tokens)" -ForegroundColor Gray
            Write-Host "  Completion Tokens: $($fallbackResponse.usage.completion_tokens)" -ForegroundColor Gray
            Write-Host "  Total Tokens: $($fallbackResponse.usage.prompt_tokens + $fallbackResponse.usage.completion_tokens)" -ForegroundColor Gray
            Write-Host "  Response Time: $($fallbackDuration)s" -ForegroundColor Gray

            Write-Host "`n✅ TEST PASSED - Image recognition successful with fallback!" -ForegroundColor Green

        } catch {
            Write-Host "❌ Fallback also failed: $($_.Exception.Message)" -ForegroundColor Red
        }

    } elseif ($errorMsg -like "*401*") {
        Write-Host "   Cause: Invalid API key" -ForegroundColor Red
    } elseif ($errorMsg -like "*404*") {
        Write-Host "   Cause: Model not found" -ForegroundColor Red
    }
}

Write-Host "`n==========================================" -ForegroundColor Cyan
Write-Host "Test Complete" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
