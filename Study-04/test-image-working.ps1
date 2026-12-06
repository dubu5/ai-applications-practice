#!/usr/bin/env pwsh
# Test with different vision models

Write-Host "`n[FINDING WORKING VISION MODEL]`n" -ForegroundColor Cyan

$apiKey = (Select-String -Path ".\\.env" -Pattern 'OPENROUTER_API_KEY' | ForEach-Object {
    $_.Line -split '=' | Select-Object -Last 1
}).Trim()

$imagePath = ".\test_image.png"
if (-not (Test-Path $imagePath)) {
    & .\create-test-image.ps1 | Out-Null
}

$imageBytes = [System.IO.File]::ReadAllBytes($imagePath)
$base64Image = [System.Convert]::ToBase64String($imageBytes)
$dataUri = "data:image/png;base64,$base64Image"

$apiUrl = "https://openrouter.ai/api/v1/chat/completions"
$headers = @{
    "Authorization" = "Bearer $apiKey"
    "Content-Type" = "application/json"
}

# Models to try (vision-capable)
$models = @(
    "meta-llama/llama-3.2-11b-vision-instruct:free",
    "google/gemini-2.0-flash-exp:free",
    "nousresearch/nous-hermes-2-vision:free",
    "mistrallabs/pixtral-12b-2409:free",
    "microsoft/phi-4:free"
)

$success = $false

foreach ($model in $models) {
    Write-Host "Testing: $model" -ForegroundColor Yellow

    $body = @{
        model = $model
        messages = @(
            @{
                role = "user"
                content = @(
                    @{
                        type = "text"
                        text = "Describe this image in detail. What shapes, colors, and text do you see?"
                    },
                    @{
                        type = "image_url"
                        image_url = @{ url = $dataUri }
                    }
                )
            }
        )
        max_tokens = 200
    } | ConvertTo-Json -Depth 10

    try {
        $response = Invoke-RestMethod -Uri $apiUrl -Method Post -Headers $headers -Body $body -TimeoutSec 60
        $text = $response.choices[0].message.content

        if (-not [string]::IsNullOrEmpty($text) -and $text.Trim() -ne "") {
            Write-Host "✅ SUCCESS - Got response!`n" -ForegroundColor Green
            Write-Host "Response:" -ForegroundColor Cyan
            Write-Host $text -ForegroundColor White

            Write-Host "`n📊 Details:" -ForegroundColor Cyan
            Write-Host "  Model: $($response.model)" -ForegroundColor Gray
            Write-Host "  Tokens: $($response.usage.prompt_tokens) in / $($response.usage.completion_tokens) out" -ForegroundColor Gray
            Write-Host "  Finish: $($response.choices[0].finish_reason)" -ForegroundColor Gray

            $success = $true
            break
        } else {
            Write-Host "⚠️ Empty/no response (finish: $($response.choices[0].finish_reason))" -ForegroundColor Yellow
        }

    } catch {
        $err = $_.Exception.Message
        if ($err -like "*429*" -or $err -like "*Too Many*") {
            Write-Host "⏱️ Rate limited - skipping" -ForegroundColor Yellow
        } elseif ($err -like "*404*" -or $err -like "*not found*") {
            Write-Host "❌ Model not found" -ForegroundColor Red
        } elseif ($err -like "*401*" -or $err -like "*unauthorized*") {
            Write-Host "❌ Unauthorized" -ForegroundColor Red
        } else {
            Write-Host "❌ Error: $(($err -split "`n")[0])" -ForegroundColor Red
        }
    }

    Write-Host ""
    Start-Sleep -Seconds 1
}

if (-not $success) {
    Write-Host "No working vision models found with current API key." -ForegroundColor Red
    Write-Host "`nNote: Nemotron VL might need:" -ForegroundColor Yellow
    Write-Host "  - Specific message format" -ForegroundColor Yellow
    Write-Host "  - Different embedding approach" -ForegroundColor Yellow
    Write-Host "  - Premium subscription" -ForegroundColor Yellow
}

Write-Host "`n"
