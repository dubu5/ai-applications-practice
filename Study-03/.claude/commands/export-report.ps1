param(
    [ValidateSet('csv', 'pdf', 'all')][string]$Format = 'csv',
    [string]$OutputPath = "$PSScriptRoot\..\..\reports",
    [string]$Filename = "",
    [switch]$IncludeIndividual
)

# UTF-8 인코딩 설정
$OutputEncoding = [System.Text.Encoding]::UTF8
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

# 데이터 경로
$dataPath = "$PSScriptRoot\..\..\apps\web\src\features\gameData\student_data.json"
if (-not (Test-Path $dataPath)) {
    Write-Host "No data file: $dataPath" -ForegroundColor Red
    exit 1
}

# 디렉토리 생성
if (-not (Test-Path $OutputPath)) {
    New-Item -ItemType Directory -Path $OutputPath | Out-Null
}

# 타임스탬프
$timestamp = Get-Date -Format "yyyy-MM-dd_HHmmss"
$dateStr = Get-Date -Format "yyyy-MM-dd"

# 파일명 설정
if ([string]::IsNullOrEmpty($Filename)) {
    $Filename = "export_$timestamp"
} else {
    $Filename = "$Filename`_$timestamp"
}

Write-Host ""
Write-Host "Export Report" -ForegroundColor Cyan -BackgroundColor Black
Write-Host "================================================" -ForegroundColor Cyan
Write-Host ""

# 데이터 로드
$data = Get-Content -Path $dataPath -Encoding UTF8 | ConvertFrom-Json

# 상대평가 등급 함수
function Get-RelativeGrade {
    param([int]$rank, [int]$totalCount)
    $percentile = ($rank - 1) / $totalCount * 100
    if ($percentile -lt 20) { return "A" }
    elseif ($percentile -lt 40) { return "B" }
    elseif ($percentile -lt 70) { return "C" }
    else { return "D" }
}

# 모든 학생 데이터 준비
$allStudents = @()
foreach ($student in $data.students) {
    $totalScore = ($student.scores | Measure-Object -Property score -Sum).Sum
    $totalMax = ($student.scores | Measure-Object -Property maxScore -Sum).Sum
    $acc = [math]::Round(($totalScore / $totalMax) * 100, 1)

    # 카테고리별 성과
    $categoryStats = @{}
    foreach ($cat in @('history', 'science', 'geography', 'general')) {
        $catScores = @($student.scores | Where-Object { $_.category -eq $cat })
        if ($catScores.Count -gt 0) {
            $catScore = ($catScores | Measure-Object -Property score -Sum).Sum
            $catMax = ($catScores | Measure-Object -Property maxScore -Sum).Sum
            $catAcc = [math]::Round(($catScore / $catMax) * 100, 1)
            $categoryStats[$cat] = $catAcc
        } else {
            $categoryStats[$cat] = 0
        }
    }

    $allStudents = @($allStudents) + @([PSCustomObject]@{
        'ID' = $student.id
        'Name' = $student.name
        'Email' = $student.email
        'Score' = $totalScore
        'MaxScore' = $totalMax
        'Accuracy' = $acc
        'StudentObj' = $student
        'Categories' = $categoryStats
    })
}

# 성적순 정렬
$allStudents = $allStudents | Sort-Object -Property Accuracy -Descending

# CSV 생성
if ($Format -in ('csv', 'all')) {
    Write-Host "Generating CSV..." -ForegroundColor Yellow

    $csv = "Rank,Name,Student_ID,Email,Total_Score,Max_Score,Accuracy,Grade,Category_History,Category_Science,Category_Geography,Category_General`r`n"

    $rank = 1
    foreach ($s in $allStudents) {
        $grade = Get-RelativeGrade -rank $rank -totalCount $allStudents.Count
        $hist = if ($s.Categories.ContainsKey('history') -and $null -ne $s.Categories['history']) { $s.Categories['history'] } else { 0 }
        $sci = if ($s.Categories.ContainsKey('science') -and $null -ne $s.Categories['science']) { $s.Categories['science'] } else { 0 }
        $geo = if ($s.Categories.ContainsKey('geography') -and $null -ne $s.Categories['geography']) { $s.Categories['geography'] } else { 0 }
        $gen = if ($s.Categories.ContainsKey('general') -and $null -ne $s.Categories['general']) { $s.Categories['general'] } else { 0 }

        $csv += "$rank,$($s.Name),$($s.ID),$($s.Email),$($s.Score),$($s.MaxScore),$($s.Accuracy)%,$grade,$hist%,$sci%,$geo%,$gen%`r`n"
        $rank++
    }

    $csvPath = "$OutputPath\$Filename.csv"
    [System.IO.File]::WriteAllText($csvPath, $csv, [System.Text.Encoding]::UTF8)
    Write-Host "   ✅ Created: $Filename.csv" -ForegroundColor Green
}

# PDF 생성 (선택)
if ($Format -in ('pdf', 'all')) {
    Write-Host "Generating PDF..." -ForegroundColor Yellow

    # HTML 중간 형식으로 먼저 생성
    $htmlContent = @"
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Performance Report - $dateStr</title>
    <style>
        body { font-family: 'Segoe UI', Arial, sans-serif; margin: 20px; background: #f5f5f5; }
        .container { max-width: 1200px; margin: 0 auto; background: white; padding: 30px; border-radius: 8px; box-shadow: 0 2px 4px rgba(0,0,0,0.1); }
        h1 { color: #333; text-align: center; border-bottom: 2px solid #007bff; padding-bottom: 10px; }
        h2 { color: #333; border-bottom: 2px solid #007bff; padding-bottom: 10px; margin-top: 30px; }
        .subtitle { text-align: center; color: #666; margin-bottom: 30px; font-size: 14px; }
        .stats { display: grid; grid-template-columns: repeat(4, 1fr); gap: 15px; margin: 20px 0; }
        .stat-box { background: #f8f9fa; padding: 15px; border-radius: 5px; text-align: center; border-left: 4px solid #007bff; }
        .stat-label { font-size: 11px; color: #666; text-transform: uppercase; }
        .stat-value { font-size: 20px; font-weight: bold; color: #007bff; }
        table { width: 100%; border-collapse: collapse; margin: 20px 0; font-size: 13px; }
        th { background: #007bff; color: white; padding: 10px; text-align: left; }
        td { padding: 8px; border-bottom: 1px solid #ddd; }
        tr:nth-child(even) { background: #f9f9f9; }
        .excellent { color: #28a745; font-weight: bold; }
        .good { color: #17a2b8; font-weight: bold; }
        .average { color: #ffc107; font-weight: bold; }
        .below-average { color: #dc3545; font-weight: bold; }
        .footer { text-align: center; color: #999; font-size: 11px; margin-top: 30px; padding-top: 20px; border-top: 1px solid #ddd; }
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
                <div class="stat-value">$([math]::Round(($allStudents | Measure-Object -Property Accuracy -Average).Average, 1))%</div>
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
                <th>Rank</th>
                <th>Name</th>
                <th>Score</th>
                <th>Accuracy</th>
                <th>Grade</th>
                <th>History</th>
                <th>Science</th>
                <th>Geography</th>
                <th>General</th>
            </tr>
"@

    $rank = 1
    foreach ($s in $allStudents) {
        $grade = Get-RelativeGrade -rank $rank -totalCount $allStudents.Count
        $gradeClass = switch ($grade) {
            'A' { "excellent" }
            'B' { "good" }
            'C' { "average" }
            'D' { "below-average" }
        }

        $hist = if ($s.Categories.ContainsKey('history') -and $null -ne $s.Categories['history']) { $s.Categories['history'] } else { 0 }
        $sci = if ($s.Categories.ContainsKey('science') -and $null -ne $s.Categories['science']) { $s.Categories['science'] } else { 0 }
        $geo = if ($s.Categories.ContainsKey('geography') -and $null -ne $s.Categories['geography']) { $s.Categories['geography'] } else { 0 }
        $gen = if ($s.Categories.ContainsKey('general') -and $null -ne $s.Categories['general']) { $s.Categories['general'] } else { 0 }

        $htmlContent += "            <tr>`r`n                <td>$rank</td>`r`n                <td>$($s.Name)</td>`r`n                <td>$($s.Score)/$($s.MaxScore)</td>`r`n                <td>$($s.Accuracy)%</td>`r`n                <td class='$gradeClass'>$grade</td>`r`n                <td>$hist%</td>`r`n                <td>$sci%</td>`r`n                <td>$geo%</td>`r`n                <td>$gen%</td>`r`n            </tr>`r`n"
        $rank++
    }

    $htmlContent += @"
        </table>

        <div class="footer">
            <p>Report generated automatically.</p>
            <p>Generated: $timestamp</p>
        </div>
    </div>
</body>
</html>
"@

    # HTML 임시 파일로 저장
    $htmlTempPath = "$OutputPath\temp_$timestamp.html"
    [System.IO.File]::WriteAllText($htmlTempPath, $htmlContent, [System.Text.Encoding]::UTF8)

    # wkhtmltopdf 또는 다른 도구 사용
    $pdfPath = "$OutputPath\$Filename.pdf"
    $wkhtmlExe = "wkhtmltopdf"

    if (Get-Command $wkhtmlExe -ErrorAction SilentlyContinue) {
        & $wkhtmlExe $htmlTempPath $pdfPath 2>$null
        if ($?) {
            Write-Host "   ✅ Created: $Filename.pdf" -ForegroundColor Green
            Remove-Item $htmlTempPath -Force
        } else {
            Write-Host "   ⚠️  PDF conversion failed. HTML saved instead." -ForegroundColor Yellow
            $htmlPath = "$OutputPath\$Filename.html"
            Move-Item $htmlTempPath $htmlPath -Force
            Write-Host "   ✅ Created: $Filename.html" -ForegroundColor Green
        }
    } else {
        Write-Host "   ⚠️  wkhtmltopdf not found. HTML saved instead." -ForegroundColor Yellow
        $htmlPath = "$OutputPath\$Filename.html"
        Move-Item $htmlTempPath $htmlPath -Force
        Write-Host "   ✅ Created: $Filename.html" -ForegroundColor Green
    }
}

# 개별 학생 보고서 추가 (선택)
if ($IncludeIndividual) {
    Write-Host "Generating individual student CSV..." -ForegroundColor Yellow

    $rank = 1
    foreach ($s in $allStudents) {
        $grade = Get-RelativeGrade -rank $rank -totalCount $allStudents.Count
        $hist = if ($s.Categories.ContainsKey('history') -and $null -ne $s.Categories['history']) { $s.Categories['history'] } else { 0 }
        $sci = if ($s.Categories.ContainsKey('science') -and $null -ne $s.Categories['science']) { $s.Categories['science'] } else { 0 }
        $geo = if ($s.Categories.ContainsKey('geography') -and $null -ne $s.Categories['geography']) { $s.Categories['geography'] } else { 0 }
        $gen = if ($s.Categories.ContainsKey('general') -and $null -ne $s.Categories['general']) { $s.Categories['general'] } else { 0 }

        $individual = "Student Report`r`n"
        $individual += "Name,$($s.Name)`r`n"
        $individual += "ID,$($s.ID)`r`n"
        $individual += "Email,$($s.Email)`r`n"
        $individual += "Rank,$rank / $($allStudents.Count)`r`n"
        $individual += "Total Score,$($s.Score)/$($s.MaxScore)`r`n"
        $individual += "Accuracy,$($s.Accuracy)%`r`n"
        $individual += "Grade,$grade`r`n"
        $individual += "`r`nCategory Performance`r`n"
        $individual += "History,$hist%`r`n"
        $individual += "Science,$sci%`r`n"
        $individual += "Geography,$geo%`r`n"
        $individual += "General,$gen%`r`n"

        $studentCsvPath = "$OutputPath\student_export_$($s.ID)_$dateStr.csv"
        [System.IO.File]::WriteAllText($studentCsvPath, $individual, [System.Text.Encoding]::UTF8)

        $rank++
    }

    Write-Host "   ✅ Created: $($allStudents.Count) individual student CSV files" -ForegroundColor Green
}

Write-Host ""
Write-Host "Export complete! Path: $OutputPath" -ForegroundColor Green
Write-Host ""
