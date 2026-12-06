#!/usr/bin/env pwsh
# Verbose image test - check actual response

Write-Host "`n[VERBOSE IMAGE TEST]`n" -ForegroundColor Cyan

# Load API key
$apiKey = (Select-String -Path ".\\.env" -Pattern 'OPENROUTER_API_KEY' | ForEach-Object {
    $_.Line -split '=' | Select-Object -Last 1
}).Trim()

# Get/create image
$imagePath = ".\test_image.png"
if (-not (Test-Path $imagePath)) {
    & .\create-test-image.ps1 | Out-Null
}

# Convert to Base64
$imageBytes = [System.IO.File]::ReadAllBytes($imagePath)
$base64Image = [System.Convert]::ToBase64String($imageBytes)
$dataUri = "data:image/png;base64,$base64Image"

Write-Host "Image ready: $('{0:N0}' -f $base64Image.Length) chars Base64`n" -ForegroundColor Green

# Simple request - try different models and prompts
$apiUrl = "https://openrouter.ai/api/v1/chat/completions"
$headers = @{
    "Authorization" = "Bearer $apiKey"
    "Content-Type" = "application/json"
}

# TEST 1: Try with gpt-4-vision-preview equivalent
Write-Host "[TEST 1] nvidia/nemotron-3.5-super-vl:free" -ForegroundColor Yellow

$body1 = @{
    model = "nvidia/nemotron-3.5-super-vl:free"
    messages = @(
        @{
            role = "user"
            content = @(
                @{ type = "text"; text = "Describe this image." },
                @{ type = "image_url"; image_url = @{ url = $dataUri } }
            )
        }
    )
    max_tokens = 150
} | ConvertTo-Json -Depth 10

try {
    $resp1 = Invoke-RestMethod -Uri $apiUrl -Method Post -Headers $headers -Body $body1 -TimeoutSec 60
    $text1 = $resp1.choices[0].message.content

    if ([string]::IsNullOrEmpty($text1)) {
        Write-Host "⚠️ Empty response (finish_reason: $($resp1.choices[0].finish_reason))" -ForegroundColor Yellow
    } else {
        Write-Host "✅ Response: $($text1.Substring(0, [Math]::Min(100, $text1.Length)))..." -ForegroundColor Green
    }

    Write-Host "   Tokens: $($resp1.usage.completion_tokens) completion / $($resp1.usage.prompt_tokens) prompt`n" -ForegroundColor Gray

} catch {
    Write-Host "❌ Error: $($_.Exception.Message)`n" -ForegroundColor Red
}

# TEST 2: Try with openrouter/auto (auto-select best vision model)
Write-Host "[TEST 2] openrouter/auto" -ForegroundColor Yellow

$body2 = @{
    model = "openrouter/auto"
    messages = @(
        @{
            role = "user"
            content = @(
                @{ type = "text"; text = "What shapes and colors do you see in this image?" },
                @{ type = "image_url"; image_url = @{ url = $dataUri } }
            )
        }
    )
    max_tokens = 150
} | ConvertTo-Json -Depth 10

try {
    $resp2 = Invoke-RestMethod -Uri $apiUrl -Method Post -Headers $headers -Body $body2 -TimeoutSec 60
    $text2 = $resp2.choices[0].message.content
    $model2 = $resp2.model

    if ([string]::IsNullOrEmpty($text2)) {
        Write-Host "⚠️ Empty response (model: $model2, finish_reason: $($resp2.choices[0].finish_reason))" -ForegroundColor Yellow
    } else {
        Write-Host "✅ Response (model: $model2):" -ForegroundColor Green
        Write-Host "   $($text2.Substring(0, [Math]::Min(150, $text2.Length)))" -ForegroundColor White
        if ($text2.Length -gt 150) {
            Write-Host "   ..." -ForegroundColor White
        }
    }

    Write-Host "   Tokens: $($resp2.usage.completion_tokens) completion / $($resp2.usage.prompt_tokens) prompt`n" -ForegroundColor Gray

} catch {
    Write-Host "❌ Error: $($_.Exception.Message)`n" -ForegroundColor Red
}

# TEST 3: Try Claude model if available
Write-Host "[TEST 3] anthropic/claude-3.5-sonnet" -ForegroundColor Yellow

$body3 = @{
    model = "anthropic/claude-3.5-sonnet"
    messages = @(
        @{
            role = "user"
            content = @(
                @{ type = "text"; text = "Describe all the shapes and colors you see." },
                @{ type = "image_url"; image_url = @{ url = $dataUri } }
            )
        }
    )
    max_tokens = 150
} | ConvertTo-Json -Depth 10

try {
    $resp3 = Invoke-RestMethod -Uri $apiUrl -Method Post -Headers $headers -Body $body3 -TimeoutSec 60
    $text3 = $resp3.choices[0].message.content

    if ([string]::IsNullOrEmpty($text3)) {
        Write-Host "⚠️ Empty response (finish_reason: $($resp3.choices[0].finish_reason))" -ForegroundColor Yellow
    } else {
        Write-Host "✅ Response:" -ForegroundColor Green
        Write-Host "   $($text3.Substring(0, [Math]::Min(150, $text3.Length)))" -ForegroundColor White
        if ($text3.Length -gt 150) {
            Write-Host "   ..." -ForegroundColor White
        }
    }

    Write-Host "   Tokens: $($resp3.usage.completion_tokens) completion / $($resp3.usage.prompt_tokens) prompt`n" -ForegroundColor Gray

} catch {
    Write-Host "❌ Error: $($_.Exception.Message)`n" -ForegroundColor Red
}

Write-Host "[COMPLETE]`n" -ForegroundColor Cyan
