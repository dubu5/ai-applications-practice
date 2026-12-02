param([ValidateSet('prediction', 'grouping', 'pattern')][string]$Type = 'prediction')

$dataPath = "$PSScriptRoot\..\..\apps\web\src\features\gameData\student_data.json"
if (-not (Test-Path $dataPath)) { Write-Host "No data file: $dataPath"; exit 1 }
$data = Get-Content -Path $dataPath -Encoding UTF8 | ConvertFrom-Json

Write-Host ""; Write-Host "Learning Insights" -ForegroundColor Cyan -BackgroundColor Black
Write-Host "================================================" -ForegroundColor Cyan; Write-Host ""

$allStudents = @()
foreach ($student in $data.students) {
    $totalScore = ($student.scores | Measure-Object -Property score -Sum).Sum
    $totalMax = ($student.scores | Measure-Object -Property maxScore -Sum).Sum
    $acc = [math]::Round(($totalScore / $totalMax) * 100, 1)
    $allStudents += [PSCustomObject]@{'Name'=$student.name; 'Accuracy'=$acc; 'Score'=$totalScore; 'StudentObj'=$student}
}

$avgAcc = [math]::Round(($allStudents | Measure-Object -Property Accuracy -Average).Average, 1)

Write-Host "Student Grouping"; Write-Host ""
$top = ($allStudents | Where-Object { $_.Accuracy -ge 90 }).Count
$good = ($allStudents | Where-Object { $_.Accuracy -ge 80 -and $_.Accuracy -lt 90 }).Count
$mid = ($allStudents | Where-Object { $_.Accuracy -ge 70 -and $_.Accuracy -lt 80 }).Count
$low = ($allStudents | Where-Object { $_.Accuracy -lt 70 }).Count
$total = $allStudents.Count

Write-Host "  Advanced (90%+): $top students ($([math]::Round(($top/$total)*100, 1))%)" -ForegroundColor Green
Write-Host "  Good (80-90%): $good students ($([math]::Round(($good/$total)*100, 1))%)" -ForegroundColor Green
Write-Host "  Average (70-80%): $mid students ($([math]::Round(($mid/$total)*100, 1))%)" -ForegroundColor Yellow
Write-Host "  Below Average (<70%): $low students ($([math]::Round(($low/$total)*100, 1))%)" -ForegroundColor Red

Write-Host ""; Write-Host "Performance Prediction"; Write-Host ""
$growthRates = @()
foreach ($s in $allStudents) {
    $so = $s.StudentObj
    if (@($so.scores).Count -gt 1) {
        $first = ($so.scores[0].score / $so.scores[0].maxScore) * 100
        $last = ($so.scores[-1].score / $so.scores[-1].maxScore) * 100
        $growthRates += ($last - $first)
    }
}
$avgGrowth = if (@($growthRates).Count -gt 0) { [math]::Round(($growthRates | Measure-Object -Average).Average, 1) } else { 0 }
$oneWeek = [math]::Round($avgAcc + ($avgGrowth * 0.5), 1)
$oneMonth = [math]::Round($avgAcc + ($avgGrowth * 2), 1)

Write-Host "  Current Average: $avgAcc%" -ForegroundColor Green
Write-Host "  Avg Growth Rate: $avgGrowth%p per session" -ForegroundColor Green
Write-Host "  Predicted (1 week): $oneWeek% (+$([math]::Round($oneWeek - $avgAcc, 1))%p)" -ForegroundColor Cyan
Write-Host "  Predicted (1 month): $oneMonth% (+$([math]::Round($oneMonth - $avgAcc, 1))%p)" -ForegroundColor Cyan

Write-Host ""; Write-Host "Best Learning Time"; Write-Host ""
$hourStats = @{}
foreach ($student in $data.students) {
    foreach ($score in $student.scores) {
        $time = [DateTime]::Parse($score.timestamp)
        $hour = $time.Hour
        if (-not $hourStats.ContainsKey($hour)) { $hourStats[$hour] = @{'score'=0; 'max'=0; 'count'=0} }
        $hourStats[$hour].score += $score.score; $hourStats[$hour].max += $score.maxScore; $hourStats[$hour].count += 1
    }
}

$bestHour = $null; $bestAcc = 0
foreach ($hour in $hourStats.Keys | Sort-Object) {
    if ($hourStats[$hour].count -gt 0) {
        $acc = [math]::Round(($hourStats[$hour].score / $hourStats[$hour].max) * 100, 1)
        if ($acc -gt $bestAcc) { $bestAcc = $acc; $bestHour = $hour }
    }
}
if ($bestHour -ne $null) {
    $endHour = $bestHour + 1
    Write-Host "  Best Time: $($bestHour):00 - $($endHour):00 (Avg $bestAcc%)" -ForegroundColor Green
    Write-Host "  Recommendation: Schedule important topics during this time" -ForegroundColor Cyan
}

Write-Host ""; Write-Host "Group-Specific Strategies"; Write-Host ""
Write-Host "  Advanced (90%+):" -ForegroundColor Green
Write-Host "    - Challenge with high-difficulty problems" -ForegroundColor Cyan
Write-Host "  Good (80-90%):" -ForegroundColor Green
Write-Host "    - Target weak areas for improvement" -ForegroundColor Cyan
Write-Host "  Average (70-80%):" -ForegroundColor Yellow
Write-Host "    - Reinforce foundational concepts" -ForegroundColor Cyan
Write-Host "  Below Average (<70%):" -ForegroundColor Red
Write-Host "    - Intensive remedial program" -ForegroundColor Cyan
Write-Host ""
