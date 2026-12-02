param([string]$OutputDir = "$PSScriptRoot\..\..\reports")

$dataPath = "$PSScriptRoot\..\..\apps\web\src\features\gameData\student_data.json"
if (-not (Test-Path $dataPath)) { Write-Host "No data file: $dataPath"; exit 1 }
$data = Get-Content -Path $dataPath -Encoding UTF8 | ConvertFrom-Json

Write-Host ""; Write-Host "Report Generation" -ForegroundColor Cyan -BackgroundColor Black
Write-Host "================================================" -ForegroundColor Cyan

if (-not (Test-Path $OutputDir)) { New-Item -ItemType Directory -Path $OutputDir | Out-Null }

$timestamp = Get-Date -Format "yyyy-MM-dd_HHmmss"
$dateStr = Get-Date -Format "yyyy-MM-dd"

Write-Host ""; Write-Host "Generating reports..."; Write-Host ""

$allStudents = @()
foreach ($student in $data.students) {
    $totalScore = ($student.scores | Measure-Object -Property score -Sum).Sum
    $totalMax = ($student.scores | Measure-Object -Property maxScore -Sum).Sum
    $acc = [math]::Round(($totalScore / $totalMax) * 100, 1)
    $allStudents += [PSCustomObject]@{'ID'=$student.id; 'Name'=$student.name; 'Score'=$totalScore; 'MaxScore'=$totalMax; 'Accuracy'=$acc; 'StudentObj'=$student}
}
$allStudents = $allStudents | Sort-Object -Property Accuracy -Descending

# 상대평가 등급 계산 함수
function Get-RelativeGrade {
    param([int]$rank, [int]$totalCount)
    $percentile = ($rank - 1) / $totalCount * 100
    if ($percentile -lt 20) { return "A" }
    elseif ($percentile -lt 40) { return "B" }
    elseif ($percentile -lt 70) { return "C" }
    else { return "D" }
}

$csvPath = "$OutputDir\grades_$dateStr.csv"
$csv = "ID,Name,Best Score,Total Score,Max Score,Accuracy`r`n"
foreach ($s in $allStudents) {
    $maxScore = ($s.StudentObj.scores | Measure-Object -Property score -Maximum).Maximum
    $csv += "$($s.ID),$($s.Name),$maxScore,$($s.Score),$($s.MaxScore),$($s.Accuracy)`r`n"
}
$csv | Out-File -FilePath $csvPath -Encoding UTF8 -Force
Write-Host "   Created: grades_$dateStr.csv" -ForegroundColor Green

$summaryPath = "$OutputDir\summary_$timestamp.txt"
$summary = "CLASS PERFORMANCE REPORT`r`nGenerated: $dateStr`r`n================================================`r`n`r`nOVERVIEW`r`n--------`r`nTotal Students: $($data.students.Count)`r`nAvg Accuracy: $([math]::Round(($allStudents | Measure-Object -Property Accuracy -Average).Average, 1))%`r`nHighest Score: $($allStudents[0].Accuracy)% ($($allStudents[0].Name))`r`nLowest Score: $($allStudents[-1].Accuracy)% ($($allStudents[-1].Name))`r`n`r`nTOP 10 STUDENTS`r`n---------------`r`n"
$rank = 1
foreach ($s in ($allStudents | Select-Object -First 10)) {
    $grade = Get-RelativeGrade -rank $rank -totalCount $allStudents.Count
    $status = switch ($grade) {
        'A' { "A (Top 20%)" }
        'B' { "B (Top 40%)" }
        'C' { "C (Top 70%)" }
        'D' { "D (Bottom 30%)" }
    }
    $summary += "`r`n$rank. $($s.Name) - $($s.Score)/$($s.MaxScore) ($($s.Accuracy)%) [$status]"
    $rank++
}

$summary += "`r`n`r`nCATEGORY PERFORMANCE`r`n--------------------`r`n"
$categories = @('history', 'science', 'geography', 'general')
foreach ($cat in $categories) {
    $totalScore = 0; $totalMax = 0
    foreach ($student in $data.students) {
        $catScores = $student.scores | Where-Object { $_.category -eq $cat }
        $totalScore += ($catScores | Measure-Object -Property score -Sum).Sum
        $totalMax += ($catScores | Measure-Object -Property maxScore -Sum).Sum
    }
    if ($totalMax -gt 0) {
        $acc = [math]::Round(($totalScore / $totalMax) * 100, 1)
        $label = @{'history'='History'; 'science'='Science'; 'geography'='Geography'; 'general'='General Knowledge'}[$cat]
        $summary += "`r`n$label`: $acc%"
    }
}

$summary | Out-File -FilePath $summaryPath -Encoding UTF8 -Force
Write-Host "   Created: summary_$timestamp.txt" -ForegroundColor Green

$reportCount = 0
foreach ($student in $data.students) {
    $totalScore = ($student.scores | Measure-Object -Property score -Sum).Sum
    $totalMax = ($student.scores | Measure-Object -Property maxScore -Sum).Sum
    $acc = [math]::Round(($totalScore / $totalMax) * 100, 1)

    $studentRank = ($allStudents | Where-Object { $_.ID -eq $student.id } | Select-Object -ExpandProperty ID)
    $studentRankNum = [array]::IndexOf(($allStudents | Select-Object -ExpandProperty ID), $student.id) + 1
    $grade = Get-RelativeGrade -rank $studentRankNum -totalCount $allStudents.Count
    $gradeText = switch ($grade) {
        'A' { "A (Top 20%)" }
        'B' { "B (Top 40%)" }
        'C' { "C (Top 70%)" }
        'D' { "D (Bottom 30%)" }
    }

    $studentReport = "$OutputDir\student_$($student.id)_$dateStr.txt"
    $report = "INDIVIDUAL STUDENT REPORT`r`n================================================`r`n`r`nBasic Info:`r`n  Name: $($student.name)`r`n  ID: $($student.id)`r`n  Email: $($student.email)`r`n`r`nOverall Performance:`r`n  Total Score: $totalScore / $totalMax`r`n  Accuracy: $acc%`r`n  Rank: $studentRankNum / $($allStudents.Count)`r`n  Grade: $gradeText`r`n  Attempts: $($student.scores.Count)`r`n"

    foreach ($cat in @('history', 'science', 'geography', 'general')) {
        $label = @{'history'='History'; 'science'='Science'; 'geography'='Geography'; 'general'='General Knowledge'}[$cat]
        $catScores = @($student.scores | Where-Object { $_.category -eq $cat })
        if ($catScores.Count -gt 0) {
            $catScore = ($catScores | Measure-Object -Property score -Sum).Sum
            $catMax = ($catScores | Measure-Object -Property maxScore -Sum).Sum
            $catAcc = [math]::Round(($catScore / $catMax) * 100, 1)
            $report += "`r`n  $label`: $catScore / $catMax ($catAcc%)"
        }
    }

    $report | Out-File -FilePath $studentReport -Encoding UTF8 -Force
    $reportCount++
}

Write-Host "   Created: $reportCount individual reports" -ForegroundColor Green

$htmlPath = "$OutputDir\report_$timestamp.html"
$avgAccuracy = [math]::Round(($allStudents | Measure-Object -Property Accuracy -Average).Average, 1)
$html = @"
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Performance Report - $dateStr</title>
    <style>
        body { font-family: 'Segoe UI', Arial, sans-serif; margin: 20px; background: #f5f5f5; }
        .container { max-width: 1200px; margin: 0 auto; background: white; padding: 30px; border-radius: 8px; box-shadow: 0 2px 4px rgba(0,0,0,0.1); }
        h1, h2 { color: #333; border-bottom: 2px solid #007bff; padding-bottom: 10px; }
        h1 { text-align: center; margin-bottom: 10px; }
        .subtitle { text-align: center; color: #666; margin-bottom: 30px; }
        .stats { display: grid; grid-template-columns: repeat(4, 1fr); gap: 15px; margin: 20px 0; }
        .stat-box { background: #f8f9fa; padding: 15px; border-radius: 5px; text-align: center; border-left: 4px solid #007bff; }
        .stat-label { font-size: 12px; color: #666; text-transform: uppercase; }
        .stat-value { font-size: 24px; font-weight: bold; color: #007bff; }
        table { width: 100%; border-collapse: collapse; margin: 20px 0; }
        th { background: #007bff; color: white; padding: 10px; text-align: left; }
        td { padding: 10px; border-bottom: 1px solid #ddd; }
        tr:hover { background: #f8f9fa; }
        .rank { width: 50px; }
        .excellent { color: #28a745; font-weight: bold; }
        .good { color: #17a2b8; font-weight: bold; }
        .average { color: #ffc107; font-weight: bold; }
        .below-average { color: #dc3545; font-weight: bold; }
        .footer { text-align: center; color: #999; font-size: 12px; margin-top: 30px; padding-top: 20px; border-top: 1px solid #ddd; }
    </style>
</head>
<body>
    <div class="container">
        <h1>Performance Report</h1>
        <p class="subtitle">Date: $dateStr | Total Students: $($data.students.Count)</p>

        <div class="stats">
            <div class="stat-box">
                <div class="stat-label">Total Students</div>
                <div class="stat-value">$($data.students.Count)</div>
            </div>
            <div class="stat-box">
                <div class="stat-label">Avg Accuracy</div>
                <div class="stat-value">$avgAccuracy%</div>
            </div>
            <div class="stat-box">
                <div class="stat-label">Highest Score</div>
                <div class="stat-value">$($allStudents[0].Accuracy)%</div>
            </div>
            <div class="stat-box">
                <div class="stat-label">Lowest Score</div>
                <div class="stat-value">$($allStudents[-1].Accuracy)%</div>
            </div>
        </div>

        <h2>Student Rankings</h2>
        <table>
            <tr>
                <th class="rank">Rank</th>
                <th>Name</th>
                <th>Score</th>
                <th>Accuracy</th>
                <th>Rating</th>
            </tr>
"@

$rank = 1
foreach ($s in $allStudents) {
    $grade = Get-RelativeGrade -rank $rank -totalCount $allStudents.Count
    $status = switch ($grade) {
        'A' { "A (Top 20%)" }
        'B' { "B (Top 40%)" }
        'C' { "C (Top 70%)" }
        'D' { "D (Bottom 30%)" }
    }
    $statusClass = switch ($grade) {
        'A' { "excellent" }
        'B' { "good" }
        'C' { "average" }
        'D' { "below-average" }
    }
    $html += "            <tr>`r`n                <td class='rank'>$rank</td>`r`n                <td>$($s.Name)</td>`r`n                <td>$($s.Score)/$($s.MaxScore)</td>`r`n                <td>$($s.Accuracy)%</td>`r`n                <td class='$statusClass'>$status</td>`r`n            </tr>`r`n"
    $rank++
}

$html += @"
        </table>

        <h2>Category Performance</h2>
        <table>
            <tr>
                <th>Category</th>
                <th>Accuracy</th>
                <th>Rating</th>
            </tr>
"@

foreach ($cat in $categories) {
    $totalScore = 0; $totalMax = 0
    foreach ($student in $data.students) {
        $catScores = $student.scores | Where-Object { $_.category -eq $cat }
        $totalScore += ($catScores | Measure-Object -Property score -Sum).Sum
        $totalMax += ($catScores | Measure-Object -Property maxScore -Sum).Sum
    }
    if ($totalMax -gt 0) {
        $acc = [math]::Round(($totalScore / $totalMax) * 100, 1)
        $catLabel = switch ($cat) {
            'history' { 'History' }
            'science' { 'Science' }
            'geography' { 'Geography' }
            'general' { 'General Knowledge' }
        }
        $statusClass = if ($acc -ge 90) { "excellent" } elseif ($acc -ge 80) { "good" } else { "average" }
        $statusText = if ($acc -ge 90) { "Excellent" } elseif ($acc -ge 80) { "Good" } else { "Needs Work" }
        $html += "            <tr>`r`n                <td>$catLabel</td>`r`n                <td>$acc%</td>`r`n                <td class='$statusClass'>$statusText</td>`r`n            </tr>`r`n"
    }
}

$html += @"
        </table>

        <div class="footer">
            <p>Report generated automatically.</p>
            <p>Generated: $timestamp</p>
        </div>
    </div>
</body>
</html>
"@

[System.IO.File]::WriteAllText($htmlPath, $html, [System.Text.Encoding]::UTF8)
Write-Host "   Created: report_$timestamp.html" -ForegroundColor Green

Write-Host ""; Write-Host "Reports complete! Path: $OutputDir" -ForegroundColor Green; Write-Host ""
