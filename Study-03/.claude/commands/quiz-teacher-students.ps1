param([ValidateSet('score', 'name', 'attempts')][string]$Sort = 'score', [int]$Top = 0)

$dataPath = "$PSScriptRoot\..\..\apps\web\src\features\gameData\student_data.json"
if (-not (Test-Path $dataPath)) { Write-Host "No data file: $dataPath"; exit 1 }
$data = Get-Content -Path $dataPath -Encoding UTF8 | ConvertFrom-Json

Write-Host ""; Write-Host "Student Scores" -ForegroundColor Cyan -BackgroundColor Black
Write-Host "================================================" -ForegroundColor Cyan; Write-Host ""

$results = @()
foreach ($student in $data.students) {
    $totalScore = ($student.scores | Measure-Object -Property score -Sum).Sum
    $totalMax = ($student.scores | Measure-Object -Property maxScore -Sum).Sum
    $totalAttempts = ($student.scores | Measure-Object -Property attempts -Sum).Sum
    $maxScore = ($student.scores | Measure-Object -Property score -Maximum).Maximum
    $avgScore = [math]::Round(($totalScore / $student.scores.Count), 1)
    $accuracy = [math]::Round(($totalScore / $totalMax) * 100, 1)

    $results += [PSCustomObject]@{
        'ID'=''; 'Name'=$student.name; 'BestScore'=$maxScore; 'AvgScore'=$avgScore; 'Accuracy'=$accuracy; 'Attempts'=$totalAttempts; 'RawScore'=$totalScore
    }
}

switch ($Sort) {
    'score' { $results = $results | Sort-Object -Property RawScore -Descending }
    'name' { $results = $results | Sort-Object -Property Name }
    'attempts' { $results = $results | Sort-Object -Property Attempts -Descending }
}
if ($Top -gt 0 -and $Top -lt $results.Count) { $results = $results | Select-Object -First $Top }

Write-Host "Total Students: $($data.students.Count)"; Write-Host ""
$rank = 1
$results | ForEach-Object {
    Write-Host "  $rank. $($_.Name) - Best: $($_.BestScore)/42, Avg: $($_.AvgScore), Accuracy: $($_.Accuracy)%, Attempts: $($_.Attempts)" -ForegroundColor White
    $rank++
}

Write-Host ""; Write-Host "Class Statistics" -ForegroundColor Green
$avgBestScore = [math]::Round(($results | Measure-Object -Property BestScore -Average).Average, 1)
$avgAccuracy = [math]::Round(($results | Measure-Object -Property Accuracy -Average).Average, 1)
$avgAttempts = [math]::Round(($results | Measure-Object -Property Attempts -Average).Average, 1)
Write-Host "   - Avg Best: $avgBestScore/42 | Avg Accuracy: $avgAccuracy% | Avg Attempts: $avgAttempts"; Write-Host ""
