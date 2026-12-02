param([ValidateSet('category', 'difficulty', 'trend')][string]$Mode = 'category')

$dataPath = "$PSScriptRoot\..\..\apps\web\src\features\gameData\student_data.json"
if (-not (Test-Path $dataPath)) { Write-Host "No data file: $dataPath"; exit 1 }
$data = Get-Content -Path $dataPath -Encoding UTF8 | ConvertFrom-Json

Write-Host ""; Write-Host "Performance Comparison" -ForegroundColor Cyan -BackgroundColor Black
Write-Host "================================================" -ForegroundColor Cyan; Write-Host ""

$allStudents = @()
foreach ($student in $data.students) {
    $totalScore = ($student.scores | Measure-Object -Property score -Sum).Sum
    $totalMax = ($student.scores | Measure-Object -Property maxScore -Sum).Sum
    $accuracy = [math]::Round(($totalScore / $totalMax) * 100, 1)
    $allStudents += [PSCustomObject]@{'Name'=$student.name; 'Score'=$totalScore; 'MaxScore'=$totalMax; 'Accuracy'=$accuracy}
}

$allStudents = $allStudents | Sort-Object -Property Accuracy -Descending

Write-Host "Overall Scores (Top 5)"; Write-Host ""
$rank = 1
foreach ($s in ($allStudents | Select-Object -First 5)) {
    Write-Host "  $rank. $($s.Name) - $($s.Score)/$($s.MaxScore) ($($s.Accuracy)%)" -ForegroundColor White
    $rank++
}

Write-Host ""; Write-Host "By Category"; Write-Host ""
$categories = @('history', 'science', 'geography', 'general')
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
        $bar = "=" * [math]::Floor($acc / 5) + "-" * (20 - [math]::Floor($acc / 5))
        $label = @{'history'='History'; 'science'='Science'; 'geography'='Geography'; 'general'='General'}[$cat]
        Write-Host "  $label [$bar] $acc% ($count Q)" -ForegroundColor Cyan
    }
}

Write-Host ""; Write-Host "By Difficulty"; Write-Host ""
foreach ($diff in @(1, 2, 3)) {
    $totalScore = 0; $totalMax = 0; $count = 0
    foreach ($student in $data.students) {
        $diffScores = $student.scores | Where-Object { $_.difficulty -eq $diff }
        $totalScore += ($diffScores | Measure-Object -Property score -Sum).Sum
        $totalMax += ($diffScores | Measure-Object -Property maxScore -Sum).Sum
        $count += $diffScores.Count
    }
    if ($count -gt 0) {
        $acc = [math]::Round(($totalScore / $totalMax) * 100, 1)
        $bar = "=" * [math]::Floor($acc / 5) + "-" * (20 - [math]::Floor($acc / 5))
        $label = @{1='Easy'; 2='Medium'; 3='Hard'}[$diff]
        Write-Host "  $label [$bar] $acc% ($count Q)" -ForegroundColor Cyan
    }
}
Write-Host ""
