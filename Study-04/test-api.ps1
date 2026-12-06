# OpenRouter API Test Script

Write-Host "OpenRouter API Test" -ForegroundColor Cyan
Write-Host "==================" -ForegroundColor Cyan

# Load API key from .env
$envPath = ".\\.env"
if (-not (Test-Path $envPath)) {
    Write-Host "Error: .env file not found" -ForegroundColor Red
    exit 1
}

$apiKey = (Select-String -Path $envPath -Pattern 'OPENROUTER_API_KEY' | ForEach-Object { $_.Line -split '=' | Select-Object -Last 1 }).Trim()
if (-not $apiKey) {
    Write-Host "Error: API key not found in .env" -ForegroundColor Red
    exit 1
}

Write-Host "API key loaded successfully`n" -ForegroundColor Green

$apiUrl = "https://openrouter.ai/api/v1/chat/completions"
$headers = @{
    "Authorization" = "Bearer $apiKey"
    "Content-Type" = "application/json"
}

# Test 1: Text recognition (Nemotron)
Write-Host "`nTest 1: Text Recognition (Nemotron)" -ForegroundColor Yellow
Write-Host "====================================" -ForegroundColor Yellow

$textPayload = @{
    model = "nvidia/nemotron-3-ultra-550b-a55b:free"
    messages = @(
        @{
            role = "user"
            content = "Hello! Please respond briefly in English."
        }
    )
    max_tokens = 100
} | ConvertTo-Json

try {
    $textResponse = Invoke-RestMethod -Uri $apiUrl -Method Post -Headers $headers -Body $textPayload
    Write-Host "Response: $($textResponse.choices[0].message.content)" -ForegroundColor White
    Write-Host "Status: Success" -ForegroundColor Green
} catch {
    Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Red
}

# Test 2: Image recognition (Gemma)
Write-Host "`nTest 2: Image Recognition (Gemma)" -ForegroundColor Yellow
Write-Host "==================================" -ForegroundColor Yellow

$imagePayload = @{
    model = "google/gemma-4-31b-it:free"
    messages = @(
        @{
            role = "user"
            content = @(
                @{
                    type = "text"
                    text = "Describe this image briefly in English."
                },
                @{
                    type = "image"
                    image = "https://upload.wikimedia.org/wikipedia/commons/thumb/3/3f/JPEG_example_down.jpg/1200px-JPEG_example_down.jpg"
                }
            )
        }
    )
    max_tokens = 150
} | ConvertTo-Json -Depth 10

try {
    $imageResponse = Invoke-RestMethod -Uri $apiUrl -Method Post -Headers $headers -Body $imagePayload
    Write-Host "Response: $($imageResponse.choices[0].message.content)" -ForegroundColor White
    Write-Host "Status: Success" -ForegroundColor Green
} catch {
    Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`nTest Complete" -ForegroundColor Cyan
