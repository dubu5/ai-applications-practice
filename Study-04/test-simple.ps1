#!/usr/bin/env pwsh

# Simple API test - Debug version

$envFile = ".\\.env"
$apiKey = ""

Write-Host "Loading .env file..."

if (Test-Path $envFile) {
    $content = Get-Content $envFile -Raw
    Write-Host "File content:" -ForegroundColor Yellow
    Write-Host $content -ForegroundColor Gray
    Write-Host ""

    # Parse API key
    if ($content -match 'OPENROUTER_API_KEY=(.+)') {
        $apiKey = $matches[1].Trim()
        Write-Host "API Key found (length: $($apiKey.Length))" -ForegroundColor Green
        Write-Host "First 20 chars: $($apiKey.Substring(0, [Math]::Min(20, $apiKey.Length)))..." -ForegroundColor Gray
    }
} else {
    Write-Host ".env file not found!" -ForegroundColor Red
    exit 1
}

if (-not $apiKey) {
    Write-Host "API Key is empty!" -ForegroundColor Red
    exit 1
}

Write-Host "`nSending test request..." -ForegroundColor Cyan

$url = "https://openrouter.ai/api/v1/chat/completions"
$headers = @{
    "Authorization" = "Bearer $apiKey"
    "Content-Type" = "application/json"
}

$body = @{
    model = "nvidia/nemotron-3-ultra-550b-a55b:free"
    messages = @(
        @{
            role = "user"
            content = "Say hello"
        }
    )
    max_tokens = 10
} | ConvertTo-Json

Write-Host "URL: $url" -ForegroundColor Gray
Write-Host "Headers:" -ForegroundColor Gray
$headers | ForEach-Object { Write-Host "  $_" -ForegroundColor Gray }
Write-Host "Body: $body" -ForegroundColor Gray

try {
    $response = Invoke-RestMethod -Uri $url -Method Post -Headers $headers -Body $body
    Write-Host "`nSUCCESS!" -ForegroundColor Green
    Write-Host $response | ConvertTo-Json -Depth 3
} catch {
    Write-Host "`nFAILED!" -ForegroundColor Red
    Write-Host "Exception: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "Status Code: $($_.Exception.Response.StatusCode.value__)" -ForegroundColor Red

    try {
        $errorBody = $_.Exception.Response.Content.ReadAsStringAsync().Result
        Write-Host "Error Body:" -ForegroundColor Red
        Write-Host $errorBody -ForegroundColor Red
    } catch {}
}
