# 퀴즈 정답 검증 스크립트 - 모든 문제의 정답을 검증
# 사용법: pwsh quiz-check.ps1
# 옵션: -strict (엄격 검증 모드)

param(
    [string]$QuestionsPath = "apps/web/src/data/questions.json",
    [switch]$strict = $false
)

$SUCCESS = "Green"
$WARNING = "Yellow"
$ERROR = "Red"
$INFO = "Cyan"

# 1단계: 문제 파일 로드
if (-not (Test-Path $QuestionsPath)) {
    Write-Host "❌ 오류: questions.json을 찾을 수 없습니다" -ForegroundColor $ERROR
    Write-Host "   경로: $QuestionsPath" -ForegroundColor $INFO
    exit 1
}

try {
    $questions = Get-Content $QuestionsPath -Raw | ConvertFrom-Json
    $totalCount = $questions.Count
    Write-Host "✅ 퀴즈 정답 검증 시작" -ForegroundColor $SUCCESS
    Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor $INFO
    Write-Host "📋 검증 범위: 1 ~ $totalCount번 ($totalCount`개 문제)" -ForegroundColor $INFO
} catch {
    Write-Host "❌ 오류: JSON 파일을 읽을 수 없습니다" -ForegroundColor $ERROR
    Write-Host "   오류: $_" -ForegroundColor $ERROR
    exit 1
}

# 2단계: 검증 로직
$passCount = 0
$warningCount = 0
$errorCount = 0
$issues = @()

foreach ($q in $questions) {
    $qNumber = $q.id
    $allPass = $true

    # 필수 필드 확인
    if (-not $q.question -or -not $q.choices -or $null -eq $q.answerIndex) {
        $issues += @{
            id = $qNumber
            type = "ERROR"
            message = "필수 필드 누락 (question, choices, answerIndex)"
        }
        $errorCount++
        continue
    }

    # 선택지가 정확히 4개인지 확인
    if ($q.choices.Count -ne 4) {
        $issues += @{
            id = $qNumber
            type = "ERROR"
            message = "선택지가 정확히 4개가 아님 (현재: $($q.choices.Count)개)"
        }
        $errorCount++
        $allPass = $false
    }

    # 정답 인덱스가 0-3 범위인지 확인
    if ($q.answerIndex -lt 0 -or $q.answerIndex -gt 3) {
        $issues += @{
            id = $qNumber
            type = "ERROR"
            message = "정답 인덱스가 범위 밖 (0-3이어야 함, 현재: $($q.answerIndex))"
        }
        $errorCount++
        $allPass = $false
    }

    # 선택지 중복 확인
    $uniqueChoices = $q.choices | Select-Object -Unique
    if ($uniqueChoices.Count -ne $q.choices.Count) {
        $issues += @{
            id = $qNumber
            type = "ERROR"
            message = "선택지 중복 발견"
        }
        $errorCount++
        $allPass = $false
    }

    # 최상급 표현에 기준이 명시되어 있는지 확인
    if ($q.question -match '(가장|최[^신]|최고|최초)' -and $q.question -notmatch '\([^)]*(?:기준|범위|지역|기간|연도|점수)[^)]*\)') {
        $issues += @{
            id = $qNumber
            type = "WARNING"
            message = "최상급 표현에 기준이 명시되지 않음"
            detail = $q.question
        }
        if ($strict) { $errorCount++ } else { $warningCount++ }
        $allPass = $false
    }

    # 설명이 충분한지 확인
    if (-not $q.explanation -or $q.explanation.Length -lt 10) {
        $issues += @{
            id = $qNumber
            type = "WARNING"
            message = "설명이 부족함"
        }
        if ($strict) { $errorCount++ } else { $warningCount++ }
        $allPass = $false
    }

    if ($allPass) {
        $passCount++
    }
}

# 3단계: 결과 표시
Write-Host ""
Write-Host "🔍 검증 결과:" -ForegroundColor $INFO
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor $INFO

if ($issues.Count -eq 0) {
    Write-Host "✅ 모든 문제 검증 완료! 오류 없음" -ForegroundColor $SUCCESS
} else {
    foreach ($issue in $issues) {
        $color = if ($issue.type -eq "ERROR") { $ERROR } else { $WARNING }
        $prefix = if ($issue.type -eq "ERROR") { "❌" } else { "⚠️" }
        Write-Host ""
        Write-Host "$prefix [$($issue.id)]" -ForegroundColor $color
        Write-Host "   $($issue.message)" -ForegroundColor $color
        if ($issue.detail) {
            Write-Host "   질문: $($issue.detail)" -ForegroundColor $color
        }
    }
}

Write-Host ""
Write-Host "📈 통계:" -ForegroundColor $INFO
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor $INFO
Write-Host "✅ 통과: $passCount`개" -ForegroundColor $SUCCESS
Write-Host "⚠️  경고: $warningCount`개" -ForegroundColor $WARNING
Write-Host "❌ 오류: $errorCount`개" -ForegroundColor $ERROR
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor $INFO

if ($errorCount -gt 0) {
    Write-Host "결론: ❌ 오류 있음 (수정 필요)" -ForegroundColor $ERROR
    exit 1
} elseif ($warningCount -gt 0) {
    Write-Host "결론: ⚠️  경고 있음 (권장 수정)" -ForegroundColor $WARNING
    exit 0
} else {
    Write-Host "결론: ✅ 모두 양호" -ForegroundColor $SUCCESS
    exit 0
}
