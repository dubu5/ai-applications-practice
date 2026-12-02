# Quiz Data Validation Script
# Validates question data structure and quality

param(
    [string]$QuestionsPath = "apps/web/src/data/questions.json"
)

$SUCCESS = "Green"
$WARNING = "Yellow"
$ERROR = "Red"
$INFO = "Cyan"

Write-Host "Quiz Data Validation Script" -ForegroundColor $INFO
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor $INFO
Write-Host ""

# 1. Load JSON
if (-not (Test-Path $QuestionsPath)) {
    Write-Host "Error: File not found: $QuestionsPath" -ForegroundColor $ERROR
    exit 1
}

try {
    $content = Get-Content $QuestionsPath -Raw -Encoding UTF8
    $questions = $content | ConvertFrom-Json
    Write-Host "Loaded $($questions.Count) questions" -ForegroundColor $SUCCESS
} catch {
    Write-Host "Error: Failed to parse JSON" -ForegroundColor $ERROR
    exit 1
}

# 2. Validation Rules
$issues = @()
$stats = @{
    total = $questions.Count
    byCategory = @{}
    byDifficulty = @{}
    byAnswerIndex = @{0=0; 1=0; 2=0; 3=0}
}

Write-Host ""
Write-Host "Running validation checks..." -ForegroundColor $INFO
Write-Host ""

# Check each question
$questionIds = @()
$index = 0

foreach ($q in $questions) {
    $index++
    $problemLocation = "Question #$index ($($q.id))"

    # Check required fields
    if (-not $q.id) { $issues += "$problemLocation: Missing ID" }
    if (-not $q.category) { $issues += "$problemLocation: Missing category" }
    if (-not $q.question) { $issues += "$problemLocation: Missing question text" }
    if (-not $q.choices -or $q.choices.Count -ne 4) { $issues += "$problemLocation: Choices must be exactly 4" }
    if ($null -eq $q.answerIndex) { $issues += "$problemLocation: Missing answerIndex" }
    if (-not $q.explanation) { $issues += "$problemLocation: Missing explanation" }
    if (-not $q.difficulty) { $issues += "$problemLocation: Missing difficulty" }
    if (-not $q.source) { $issues += "$problemLocation: Missing source" }

    # Check data types and ranges
    if ($q.answerIndex -lt 0 -or $q.answerIndex -gt 3) {
        $issues += "$problemLocation: answerIndex out of range (0-3)"
    }

    if ($q.difficulty -notin @("easy", "medium", "hard")) {
        $issues += "$problemLocation: Invalid difficulty: $($q.difficulty)"
    }

    # Check for duplicate ID
    if ($questionIds -contains $q.id) {
        $issues += "$problemLocation: Duplicate ID"
    }
    $questionIds += $q.id

    # Check for duplicate questions
    $otherQuestions = $questions | Where-Object { $_.id -ne $q.id }
    if ($otherQuestions | Where-Object { $_.question -eq $q.question }) {
        $issues += "$problemLocation: Duplicate question text"
    }

    # Check explanation length
    if ($q.explanation.Length -lt 5) {
        $issues += "$problemLocation: Explanation too short (< 5 characters)"
    }

    # Collect statistics
    if (-not $stats.byCategory.ContainsKey($q.category)) {
        $stats.byCategory[$q.category] = 0
    }
    $stats.byCategory[$q.category]++

    if (-not $stats.byDifficulty.ContainsKey($q.difficulty)) {
        $stats.byDifficulty[$q.difficulty] = 0
    }
    $stats.byDifficulty[$q.difficulty]++

    $stats.byAnswerIndex[$q.answerIndex]++
}

# 3. Display Results
Write-Host "Validation Results:" -ForegroundColor $INFO
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor $INFO
Write-Host ""

if ($issues.Count -eq 0) {
    Write-Host "All checks passed!" -ForegroundColor $SUCCESS
} else {
    Write-Host "Found $($issues.Count) issues:" -ForegroundColor $WARNING
    foreach ($issue in $issues) {
        Write-Host "  ⚠️  $issue" -ForegroundColor $WARNING
    }
}

Write-Host ""
Write-Host "Statistics:" -ForegroundColor $INFO
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor $INFO
Write-Host ""

Write-Host "Total Questions: $($stats.total)" -ForegroundColor $INFO
Write-Host ""

Write-Host "By Category:" -ForegroundColor $INFO
foreach ($cat in @("history", "science", "geography", "general")) {
    if ($stats.byCategory.ContainsKey($cat)) {
        $count = $stats.byCategory[$cat]
        $pct = [Math]::Round(($count / $stats.total * 100), 1)
        Write-Host "  $cat : $count ($pct%)" -ForegroundColor $(if ($count -lt 25 -and $stats.total -ge 100) { $WARNING } else { $SUCCESS })
    }
}

Write-Host ""
Write-Host "By Difficulty:" -ForegroundColor $INFO
foreach ($diff in @("easy", "medium", "hard")) {
    if ($stats.byDifficulty.ContainsKey($diff)) {
        $count = $stats.byDifficulty[$diff]
        $pct = [Math]::Round(($count / $stats.total * 100), 1)
        Write-Host "  $diff : $count ($pct%)" -ForegroundColor $INFO
    }
}

Write-Host ""
Write-Host "By Answer Index:" -ForegroundColor $INFO
foreach ($idx in 0..3) {
    $count = $stats.byAnswerIndex[$idx]
    $pct = [Math]::Round(($count / $stats.total * 100), 1)
    $color = $(if ($pct -gt 40) { $WARNING } elseif ($pct -lt 10 -and $stats.total -ge 100) { $WARNING } else { $SUCCESS })
    Write-Host "  Choice $idx : $count ($pct%)" -ForegroundColor $color
}

Write-Host ""

# 4. Summary
if ($issues.Count -eq 0) {
    Write-Host "Validation PASSED!" -ForegroundColor $SUCCESS
    exit 0
} else {
    Write-Host "Validation FAILED with $($issues.Count) issues" -ForegroundColor $ERROR
    exit 1
}
