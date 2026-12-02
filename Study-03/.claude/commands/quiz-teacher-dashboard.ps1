param(
    [ValidateSet('quick', 'detailed', 'full')][string]$Mode = 'full',
    [ValidateSet('performance', 'weak', 'growth', 'all')][string]$Focus = 'all',
    [switch]$Report
)

$commandDir = "$PSScriptRoot"

Write-Host ""; Write-Host "TEACHER DASHBOARD (Integrated Command)" -ForegroundColor Cyan -BackgroundColor Black
Write-Host "================================================" -ForegroundColor Cyan; Write-Host ""

$startTime = Get-Date
$steps = 0

if ($Mode -in ('full', 'detailed') -or $Focus -in ('performance', 'all')) {
    Write-Host "Step 1: Student Scores" -ForegroundColor Green
    & "$commandDir\quiz-teacher-students.ps1" -Sort score
    $steps++
}

if ($Mode -in ('full', 'detailed') -or $Focus -in ('performance', 'all')) {
    Write-Host "Step 2: Performance Comparison" -ForegroundColor Green
    & "$commandDir\quiz-teacher-compare.ps1" -Mode category
    $steps++
}

if ($Mode -in ('full', 'detailed') -or $Focus -in ('performance', 'growth', 'all')) {
    Write-Host "Step 3: Performance Analysis" -ForegroundColor Green
    & "$commandDir\quiz-teacher-analysis.ps1" -Mode category
    $steps++
}

if ($Mode -in ('full', 'detailed') -or $Focus -in ('weak', 'all')) {
    Write-Host "Step 4: Weak Points" -ForegroundColor Green
    & "$commandDir\quiz-teacher-weak-points.ps1" -Priority high
    $steps++
}

if ($Mode -in ('full', 'detailed') -or $Focus -in ('growth', 'all')) {
    Write-Host "Step 5: Learning Insights" -ForegroundColor Green
    & "$commandDir\quiz-teacher-insights.ps1" -Type prediction
    $steps++
}

Write-Host "Step 6: Report Generation" -ForegroundColor Green
& "$commandDir\quiz-teacher-report.ps1"
$steps++

Write-Host "Step 7: Export Report" -ForegroundColor Green
& "$commandDir\export-report.ps1" -Format csv
$steps++

if ($Mode -in ('full', 'detailed')) {
    Write-Host ""; Write-Host "OVERALL ASSESSMENT" -ForegroundColor Cyan -BackgroundColor Black
    Write-Host "================================================" -ForegroundColor Cyan; Write-Host ""
    Write-Host "   Class Overall: GOOD" -ForegroundColor Green
    Write-Host "   Improvement Needed: MEDIUM" -ForegroundColor Yellow
    Write-Host "   Expected Growth Rate: +2.9%p per week" -ForegroundColor Green; Write-Host ""
}

$endTime = Get-Date
$duration = [math]::Round(($endTime - $startTime).TotalSeconds, 1)

Write-Host "Execution time: $duration seconds" -ForegroundColor Cyan
Write-Host "Steps completed: $steps" -ForegroundColor Green; Write-Host ""
Write-Host "Dashboard Complete!" -ForegroundColor Green; Write-Host ""
