#!/usr/bin/env pwsh
# Fixed image recognition test with correct OpenRouter format

Write-Host "`n[IMAGE RECOGNITION TEST - CORRECTED FORMAT]`n" -ForegroundColor Cyan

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
Write-Host "Image Base64 size: $($base64Image.Length) characters`n" -ForegroundColor Gray

# Prepare request with correct OpenRouter format
$apiUrl = "https://openrouter.ai/api/v1/chat/completions"
$headers = @{
    "Authorization" = "Bearer $apiKey"
    "Content-Type" = "application/json"
}

# Correct format: use image_url with data URI
$dataUri = "data:image/png;base64,$base64Image"

$requestBody = @{
    model = "nvidia/nemotron-3.5-super-vl:free"
    messages = @(
        @{
            role = "user"
            content = @(
                @{
                    type = "text"
                    text = "What colors and shapes do you see? List them briefly."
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
    max_tokens = 150
} | ConvertTo-Json -Depth 10

Write-Host "Sending API request..." -ForegroundColor Yellow
Write-Host "Model: nvidia/nemotron-3.5-super-vl:free`n" -ForegroundColor Gray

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

    $responseText = $response.choices[0].message.content

    Write-Host "✅ SUCCESS - Image Recognition Response:`n" -ForegroundColor Green
    Write-Host $responseText -ForegroundColor White

    Write-Host "`n📊 Statistics:" -ForegroundColor Cyan
    Write-Host "  Model: $($response.model)" -ForegroundColor Gray
    Write-Host "  Prompt Tokens: $($response.usage.prompt_tokens)" -ForegroundColor Gray
    Write-Host "  Completion Tokens: $($response.usage.completion_tokens)" -ForegroundColor Gray
    Write-Host "  Total Tokens: $($response.usage.prompt_tokens + $response.usage.completion_tokens)" -ForegroundColor Gray
    Write-Host "  Response Time: $($duration)s" -ForegroundColor Gray
    Write-Host "  Finish Reason: $($response.choices[0].finish_reason)" -ForegroundColor Gray

    Write-Host "`n✅ TEST PASSED - Image recognition working!" -ForegroundColor Green

} catch {
    $errorMsg = $_.Exception.Message
    Write-Host "❌ Error: $errorMsg" -ForegroundColor Red

    if ($errorMsg -like "*429*") {
        Write-Host "   Cause: Rate limit on this model" -ForegroundColor Yellow
        Write-Host "   Solution: Try again after 60 seconds or use different model`n" -ForegroundColor Yellow
    } elseif ($errorMsg -like "*not supported*" -or $errorMsg -like "*does not support*") {
        Write-Host "   Cause: This model may not support image input`n" -ForegroundColor Yellow
        Write-Host "   Trying alternative model: gpt-4-vision..." -ForegroundColor Yellow

        Start-Sleep -Seconds 2

        # Alternative request
        $altBody = @{
            model = "openrouter/auto"
            messages = @(
                @{
                    role = "user"
                    content = @(
                        @{
                            type = "text"
                            text = "What do you see in this image?"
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
            max_tokens = 100
        } | ConvertTo-Json -Depth 10

        try {
            $altResponse = Invoke-RestMethod `
                -Uri $apiUrl `
                -Method Post `
                -Headers $headers `
                -Body $altBody `
                -TimeoutSec 60

            Write-Host "`n✅ Alternative model response:`n" -ForegroundColor Green
            Write-Host $altResponse.choices[0].message.content -ForegroundColor White
            Write-Host "`n   Model used: $($altResponse.model)" -ForegroundColor Gray
        } catch {
            Write-Host "❌ Alternative also failed: $($_.Exception.Message)" -ForegroundColor Red
        }
    }
}

Write-Host "`n"
