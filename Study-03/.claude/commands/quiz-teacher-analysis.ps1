param([ValidateSet('category', 'difficulty', 'trend')][string]$Mode = 'category')

$dataPath = "$PSScriptRoot\..\..\apps\web\src\features\gameData\student_data.json"
if (-not (Test-Path $dataPath)) { Write-Host "No data file: $dataPath"; exit 1 }
$data = Get-Content -Path $dataPath -Encoding UTF8 | ConvertFrom-Json

Write-Host ""; Write-Host "Performance Analysis" -ForegroundColor Cyan -BackgroundColor Black
Write-Host "================================================" -ForegroundColor Cyan; Write-Host ""

Write-Host "By Category"; Write-Host ""
$catStats = @()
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
        $catStats += [PSCustomObject]@{'Category'=$cat; 'Accuracy'=$acc; 'Count'=$count}
    }
}

$avgAcc = [math]::Round(($catStats | Measure-Object -Property Accuracy -Average).Average, 1)
foreach ($stat in ($catStats | Sort-Object -Property Accuracy -Descending)) {
    $label = @{'history'='History'; 'science'='Science'; 'geography'='Geography'; 'general'='General'}[$stat.Category]
    $diff = [math]::Round($stat.Accuracy - $avgAcc, 1)
    $bar = "=" * [math]::Floor($stat.Accuracy / 5) + "-" * (20 - [math]::Floor($stat.Accuracy / 5))
    Write-Host "  $label [$bar] $($stat.Accuracy)% (avg $diff%p)" -ForegroundColor Cyan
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
        $status = if ($acc -ge 85) { 'OK' } elseif ($acc -ge 70) { 'GOOD' } else { 'IMPROVE' }
        $bar = "=" * [math]::Floor($acc / 5) + "-" * (20 - [math]::Floor($acc / 5))
        $label = @{1='Easy'; 2='Medium'; 3='Hard'}[$diff]
        Write-Host "  $label [$bar] $acc% [$status]" -ForegroundColor Cyan
    }
}

Write-Host ""; Write-Host "Student Growth (Top 5)"; Write-Host ""
$progress = @()
foreach ($student in $data.students) {
    if (@($student.scores).Count -gt 1) {
        $first = ($student.scores[0].score / $student.scores[0].maxScore) * 100
        $last = ($student.scores[-1].score / $student.scores[-1].maxScore) * 100
        $growth = [math]::Round($last - $first, 1)
        $progress += [PSCustomObject]@{'Name'=$student.name; 'Growth'=$growth; 'First'=[math]::Round($first, 1); 'Last'=[math]::Round($last, 1)}
    }
}
$rank = 1
foreach ($p in ($progress | Sort-Object -Property Growth -Descending | Select-Object -First 5)) {
    $arrow = if ($p.Growth -gt 0) { 'UP' } elseif ($p.Growth -lt 0) { 'DOWN' } else { 'FLAT' }
    Write-Host "  $rank. $($p.Name): $($p.First)% -> $($p.Last)% ($arrow$($p.Growth)%p)" -ForegroundColor White
    $rank++
}
Write-Host ""
