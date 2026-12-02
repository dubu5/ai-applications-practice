param([ValidateSet('high', 'medium', 'all')][string]$Priority = 'all')

$dataPath = "$PSScriptRoot\..\..\apps\web\src\features\gameData\student_data.json"
if (-not (Test-Path $dataPath)) { Write-Host "No data file: $dataPath"; exit 1 }
$data = Get-Content -Path $dataPath -Encoding UTF8 | ConvertFrom-Json

Write-Host ""; Write-Host "Weak Points Analysis" -ForegroundColor Cyan -BackgroundColor Black
Write-Host "================================================" -ForegroundColor Cyan; Write-Host ""

$weakPoints = @()
$categories = @('history', 'science', 'geography', 'general')
$labels = @{'history'='History'; 'science'='Science'; 'geography'='Geography'; 'general'='General Knowledge'}

foreach ($cat in $categories) {
    $totalScore = 0; $totalMax = 0; $count = 0
    foreach ($student in $data.students) {
        $catScores = $student.scores | Where-Object { $_.category -eq $cat }
        $totalScore += ($catScores | Measure-Object -Property score -Sum).Sum
        $totalMax += ($catScores | Measure-Object -Property maxScore -Sum).Sum
        $count += $catScores.Count
    }
    if ($count -gt 0) {
        $acc = [math]::Round(($totalScore / $totalMax) * 100, 1)
        $weakPoints += [PSCustomObject]@{'Category'=$cat; 'Name'=$labels[$cat]; 'Accuracy'=$acc; 'Count'=$count}
    }
}

Write-Host "CRITICAL (< 40%)" -ForegroundColor Red
$critical = $weakPoints | Where-Object { $_.Accuracy -lt 40 }
if ($critical.Count -eq 0) { Write-Host "  None - OK" -ForegroundColor Green } else {
    foreach ($p in ($critical | Sort-Object -Property Accuracy)) { Write-Host "  $($p.Name): $($p.Accuracy)% [FIX NOW]" -ForegroundColor Red }
}

Write-Host ""; Write-Host "WARNING (40-70%)" -ForegroundColor Yellow
$caution = $weakPoints | Where-Object { $_.Accuracy -ge 40 -and $_.Accuracy -lt 70 }
if ($caution.Count -eq 0) { Write-Host "  None - OK" -ForegroundColor Green } else {
    foreach ($p in ($caution | Sort-Object -Property Accuracy)) { Write-Host "  $($p.Name): $($p.Accuracy)% [IMPROVE]" -ForegroundColor Yellow }
}

Write-Host ""; Write-Host "NEEDS WORK (70-85%)" -ForegroundColor Green
$improve = $weakPoints | Where-Object { $_.Accuracy -ge 70 -and $_.Accuracy -lt 85 }
if ($improve.Count -eq 0) { Write-Host "  None - OK" -ForegroundColor Green } else {
    foreach ($p in ($improve | Sort-Object -Property Accuracy)) { Write-Host "  $($p.Name): $($p.Accuracy)%" -ForegroundColor Cyan }
}

Write-Host ""; Write-Host "Ranked Weak Points" -ForegroundColor Green; Write-Host ""
$rank = 1
foreach ($p in ($weakPoints | Sort-Object -Property Accuracy)) {
    $emoji = if ($p.Accuracy -lt 40) { 'CRITICAL' } elseif ($p.Accuracy -lt 70) { 'WARNING' } else { 'NEEDS-WORK' }
    Write-Host "  $rank. $($p.Name): $($p.Accuracy)% [$emoji]" -ForegroundColor White
    $rank++
}

Write-Host ""; Write-Host "Improvement Strategies" -ForegroundColor Cyan; Write-Host ""
foreach ($p in ($weakPoints | Sort-Object -Property Accuracy | Select-Object -First 2)) {
    if ($p.Accuracy -lt 85) {
        $improve = [math]::Round(85 - $p.Accuracy, 1)
        Write-Host "  - $($p.Name): Need +$improve%p improvement" -ForegroundColor Cyan
        Write-Host "    * Focus: Concept review, targeted practice" -ForegroundColor Cyan
    }
}
Write-Host ""
