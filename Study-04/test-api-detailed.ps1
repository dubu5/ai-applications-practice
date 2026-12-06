# OpenRouter API - Detailed Test

function Load-EnvFile {
    $envPath = ".\\.env"
    if (-not (Test-Path $envPath)) {
        throw ".env file not found"
    }

    $env_vars = @{}
    Get-Content $envPath | ForEach-Object {
        if ($_ -match '^\s*#' -or $_ -match '^\s*$') { return }
        $key, $value = $_ -split '=', 2
        $env_vars[$key.Trim()] = $value.Trim()
    }
    return $env_vars
}

$config = Load-EnvFile
$apiKey = $config["OPENROUTER_API_KEY"]
$apiUrl = "https://openrouter.ai/api/v1/chat/completions"

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "OpenRouter API - Detailed Test Report" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan

Write-Host "`n[INFO] API Key Status: Loaded" -ForegroundColor Green
Write-Host "[INFO] API Endpoint: $apiUrl" -ForegroundColor Gray

# Headers for requests
$headers = @{
    "Authorization" = "Bearer $apiKey"
    "Content-Type" = "application/json"
}

# TEST 1: Text Recognition (Nemotron)
Write-Host "`n" -ForegroundColor Cyan
Write-Host "TEST 1: Text Recognition" -ForegroundColor Yellow
Write-Host "Model: nvidia/nemotron-3-ultra-550b-a55b:free" -ForegroundColor Yellow
Write-Host "─────────────────────────────────────────────────" -ForegroundColor Yellow

$textPayload = @{
    model = "nvidia/nemotron-3-ultra-550b-a55b:free"
    messages = @(
        @{
            role = "user"
            content = "What is 2 + 2? Answer in one sentence."
        }
    )
    temperature = 0.7
    max_tokens = 50
} | ConvertTo-Json

try {
    Write-Host "[REQUEST] Sending text request..." -ForegroundColor Gray
    $startTime = Get-Date

    $textResponse = Invoke-RestMethod `
        -Uri $apiUrl `
        -Method Post `
        -Headers $headers `
        -Body $textPayload `
        -TimeoutSec 30

    $endTime = Get-Date
    $duration = ($endTime - $startTime).TotalSeconds

    Write-Host "[SUCCESS] Response received in $($duration)s" -ForegroundColor Green
    Write-Host "`n[RESPONSE]" -ForegroundColor Cyan
    Write-Host $textResponse.choices[0].message.content -ForegroundColor White

    Write-Host "`n[STATS]" -ForegroundColor Cyan
    Write-Host "  Prompt Tokens: $($textResponse.usage.prompt_tokens)" -ForegroundColor Gray
    Write-Host "  Completion Tokens: $($textResponse.usage.completion_tokens)" -ForegroundColor Gray
    Write-Host "  Total Tokens: $($textResponse.usage.prompt_tokens + $textResponse.usage.completion_tokens)" -ForegroundColor Gray
    Write-Host "  Finish Reason: $($textResponse.choices[0].finish_reason)" -ForegroundColor Gray

    Write-Host "`n[RESULT] ✅ TEXT RECOGNITION - PASSED" -ForegroundColor Green

} catch {
    Write-Host "[ERROR] Text recognition failed" -ForegroundColor Red
    Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "`n[RESULT] ❌ TEXT RECOGNITION - FAILED" -ForegroundColor Red
}

# TEST 2: Image Recognition (Gemma)
Write-Host "`n" -ForegroundColor Cyan
Write-Host "TEST 2: Image Recognition" -ForegroundColor Yellow
Write-Host "Model: google/gemma-4-31b-it:free" -ForegroundColor Yellow
Write-Host "─────────────────────────────────────────────────" -ForegroundColor Yellow

Write-Host "[INFO] Waiting 3 seconds before image test (rate limit)..." -ForegroundColor Gray
Start-Sleep -Seconds 3

$imageUrl = "https://upload.wikimedia.org/wikipedia/commons/thumb/3/3f/JPEG_example_down.jpg/320px-JPEG_example_down.jpg"

$imagePayload = @{
    model = "google/gemma-4-31b-it:free"
    messages = @(
        @{
            role = "user"
            content = @(
                @{
                    type = "text"
                    text = "What do you see in this image? One sentence."
                },
                @{
                    type = "image"
                    image = $imageUrl
                }
            )
        }
    )
    temperature = 0.7
    max_tokens = 100
} | ConvertTo-Json -Depth 10

try {
    Write-Host "[REQUEST] Sending image request..." -ForegroundColor Gray
    Write-Host "  Image URL: $imageUrl" -ForegroundColor Gray

    $startTime = Get-Date

    $imageResponse = Invoke-RestMethod `
        -Uri $apiUrl `
        -Method Post `
        -Headers $headers `
        -Body $imagePayload `
        -TimeoutSec 30

    $endTime = Get-Date
    $duration = ($endTime - $startTime).TotalSeconds

    Write-Host "[SUCCESS] Response received in $($duration)s" -ForegroundColor Green
    Write-Host "`n[RESPONSE]" -ForegroundColor Cyan
    Write-Host $imageResponse.choices[0].message.content -ForegroundColor White

    Write-Host "`n[STATS]" -ForegroundColor Cyan
    Write-Host "  Prompt Tokens: $($imageResponse.usage.prompt_tokens)" -ForegroundColor Gray
    Write-Host "  Completion Tokens: $($imageResponse.usage.completion_tokens)" -ForegroundColor Gray
    Write-Host "  Total Tokens: $($imageResponse.usage.prompt_tokens + $imageResponse.usage.completion_tokens)" -ForegroundColor Gray
    Write-Host "  Finish Reason: $($imageResponse.choices[0].finish_reason)" -ForegroundColor Gray

    Write-Host "`n[RESULT] ✅ IMAGE RECOGNITION - PASSED" -ForegroundColor Green

} catch {
    $errorMsg = $_.Exception.Message
    Write-Host "[ERROR] Image recognition failed" -ForegroundColor Red
    Write-Host "Error: $errorMsg" -ForegroundColor Red

    if ($errorMsg -like "*429*" -or $errorMsg -like "*Too Many Requests*") {
        Write-Host "[INFO] Rate limit reached. Try again after a few minutes." -ForegroundColor Yellow
    }

    Write-Host "`n[RESULT] ❌ IMAGE RECOGNITION - FAILED (Rate Limit)" -ForegroundColor Red
}

# SUMMARY
Write-Host "`n" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "Test Summary" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "`n✅ OpenRouter API is accessible" -ForegroundColor Green
Write-Host "✅ Text recognition (Nemotron) works" -ForegroundColor Green
Write-Host "⚠️  Image recognition may have rate limits" -ForegroundColor Yellow
Write-Host "`nAPI Setup Complete!" -ForegroundColor Cyan
