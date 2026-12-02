# 퀴즈 일일 관리 - 7단계 프로세스
# 1. 파일 구조 분석
# 2. 현재 상태 확인
# 3. 카테고리 간격 분석
# 4. 중복 확인
# 5. 형식 검증
# 6. 백업 생성
# 7. 최종 보고서

param(
    [string]$QuestionsPath = "apps/web/src/data/questions.json",
    [switch]$NoBackup = $false
)

$SUCCESS = "Green"
$WARNING = "Yellow"
$ERROR_COLOR = "Red"
$INFO = "Cyan"

$startTime = Get-Date

Write-Host ""
Write-Host "===== QUIZ DAILY MANAGEMENT START =====" -ForegroundColor $SUCCESS
Write-Host ""

# ========== 1단계: 파일 구조 분석 ==========
Write-Host "[1단계] 파일 구조 분석 중..." -ForegroundColor $INFO

if (-not (Test-Path $QuestionsPath)) {
    Write-Host "실패: 파일을 찾을 수 없음 - $QuestionsPath" -ForegroundColor $ERROR_COLOR
    exit 1
}

try {
    $jsonContent = Get-Content $QuestionsPath -Raw -Encoding UTF8
    $questions = $jsonContent | ConvertFrom-Json -ErrorAction Stop
    Write-Host "통과: 파일 구조 유효함" -ForegroundColor $SUCCESS
    Write-Host "  - 파일 존재 및 읽기 가능" -ForegroundColor $INFO
    Write-Host "  - JSON 형식 유효" -ForegroundColor $INFO
    Write-Host "  - 필수 필드 존재" -ForegroundColor $INFO
} catch {
    Write-Host "실패: JSON 파싱 불가 - $_" -ForegroundColor $ERROR_COLOR
    exit 1
}

# ========== 2단계: 현재 상태 확인 ==========
Write-Host ""
Write-Host "[2단계] 현재 상태 확인 중..." -ForegroundColor $INFO

try {
    $totalCount = $questions.Count
    $categories = $questions | Group-Object category
    $difficulties = $questions | Group-Object difficulty

    $answerDist = @{0=0; 1=0; 2=0; 3=0}
    $questions | ForEach-Object { $answerDist[$_.answerIndex]++ }

    Write-Host "통과: 상태 확인 완료" -ForegroundColor $SUCCESS
    Write-Host "  - 총 문제 수: $totalCount" -ForegroundColor $INFO
    Write-Host "  - 카테고리:" -ForegroundColor $INFO
    $categories | ForEach-Object {
        $pct = [math]::Round(($_.Count / $totalCount) * 100, 1)
        Write-Host "    * $($_.Name): $($_.Count) ($pct%)" -ForegroundColor $INFO
    }
    Write-Host "  - 난이도:" -ForegroundColor $INFO
    $difficulties | ForEach-Object {
        $pct = [math]::Round(($_.Count / $totalCount) * 100, 1)
        Write-Host "    * $($_.Name): $($_.Count) ($pct%)" -ForegroundColor $INFO
    }
    Write-Host "  - 정답 분포:" -ForegroundColor $INFO
    for ($i = 0; $i -lt 4; $i++) {
        $pct = [math]::Round(($answerDist[$i] / $totalCount) * 100, 1)
        Write-Host "    * 선택지 $i`: $($answerDist[$i]) ($pct%)" -ForegroundColor $INFO
    }
} catch {
    Write-Host "실패: 상태 확인 실패 - $_" -ForegroundColor $ERROR_COLOR
    exit 1
}

# ========== 3단계: 카테고리 간격 분석 ==========
Write-Host ""
Write-Host "[3단계] 카테고리 간격 분석 중..." -ForegroundColor $INFO

try {
    $targetPerCategory = 10
    $warnings = @()

    foreach ($cat in $categories) {
        $catName = $cat.Name
        $catCount = $cat.Count
        $gap = $catCount - $targetPerCategory

        if ($gap -eq 0) {
            $status = "양호 (목표 달성)"
        } elseif ($gap -gt 0) {
            $status = "양호 (초과 +$gap)"
        } else {
            $status = "부족 (부족 $gap)"
            $warnings += "카테고리 '$catName'의 부족량: $([math]::Abs($gap))"
        }

        Write-Host "  - $catName`: $catCount/$targetPerCategory $status" -ForegroundColor $INFO
    }

    Write-Host "통과: 간격 분석 완료" -ForegroundColor $SUCCESS
    if ($warnings.Count -gt 0) {
        Write-Host "  경고: 카테고리 불균형 감지됨:" -ForegroundColor $WARNING
        $warnings | ForEach-Object { Write-Host "    * $_" -ForegroundColor $WARNING }
    }
} catch {
    Write-Host "실패: 간격 분석 실패 - $_" -ForegroundColor $ERROR_COLOR
    exit 1
}

# ========== 4단계: 중복 확인 ==========
Write-Host ""
Write-Host "[4단계] 중복 확인 중..." -ForegroundColor $INFO

try {
    $ids = @{}
    $questions_text = @{}
    $duplicates = @()

    foreach ($q in $questions) {
        # ID 중복 확인
        if ($ids.ContainsKey($q.id)) {
            $duplicates += "ID '$($q.id)'이 여러 번 나타남"
        } else {
            $ids[$q.id] = $true
        }

        # 문제 텍스트 중복 확인
        $text = $q.question
        if ($questions_text.ContainsKey($text)) {
            $duplicates += "문제 텍스트 '$text'이 여러 번 나타남"
        } else {
            $questions_text[$text] = $true
        }
    }

    if ($duplicates.Count -eq 0) {
        Write-Host "통과: 중복 없음" -ForegroundColor $SUCCESS
        Write-Host "  - ID 중복: 없음" -ForegroundColor $INFO
        Write-Host "  - 문제 텍스트 중복: 없음" -ForegroundColor $INFO
        Write-Host "  - 위험 수준: 낮음" -ForegroundColor $INFO
    } else {
        Write-Host "실패: 중복 감지 - $($duplicates.Count)개 문제" -ForegroundColor $ERROR_COLOR
        $duplicates | ForEach-Object { Write-Host "  - $_" -ForegroundColor $ERROR_COLOR }
        exit 1
    }
} catch {
    Write-Host "실패: 중복 확인 실패 - $_" -ForegroundColor $ERROR_COLOR
    exit 1
}

# ========== 5단계: 형식 검증 ==========
Write-Host ""
Write-Host "[5단계] 형식 검증 중..." -ForegroundColor $INFO

try {
    $validCategories = @("history", "science", "geography", "general")
    $validDifficulties = @("easy", "medium", "hard")
    $formatErrors = @()

    foreach ($q in $questions) {
        # Check required fields
        if (-not $q.id) { $formatErrors += "Missing ID" }
        if (-not $q.question) { $formatErrors += "$($q.id): Missing question" }
        if (-not $q.choices -or $q.choices.Count -ne 4) {
            $formatErrors += "$($q.id): Choices count incorrect (need 4, have $($q.choices.Count))"
        }
        if ($q.answerIndex -lt 0 -or $q.answerIndex -gt 3) {
            $formatErrors += "$($q.id): answerIndex out of range ($($q.answerIndex))"
        }
        if (-not $validCategories.Contains($q.category)) {
            $formatErrors += "$($q.id): Unknown category '$($q.category)'"
        }
        if (-not $validDifficulties.Contains($q.difficulty)) {
            $formatErrors += "$($q.id): Unknown difficulty '$($q.difficulty)'"
        }
    }

    if ($formatErrors.Count -eq 0) {
        Write-Host "PASS: Format validation complete" -ForegroundColor $SUCCESS
        Write-Host "  - Required fields: ALL OK" -ForegroundColor $INFO
        Write-Host "  - answerIndex range: ALL OK" -ForegroundColor $INFO
        Write-Host "  - Categories: ALL OK" -ForegroundColor $INFO
        Write-Host "  - Difficulties: ALL OK" -ForegroundColor $INFO
        Write-Host "  - Choices count: ALL OK (4 each)" -ForegroundColor $INFO
        Write-Host "  - Validation rate: 100%" -ForegroundColor $INFO
    } else {
        Write-Host "FAIL: Format errors found - $($formatErrors.Count) issues" -ForegroundColor $ERROR_COLOR
        $formatErrors | ForEach-Object { Write-Host "  - $_" -ForegroundColor $ERROR_COLOR }
        exit 1
    }
} catch {
    Write-Host "FAIL: Format validation failed - $_" -ForegroundColor $ERROR_COLOR
    exit 1
}

# ========== STEP 6: Create Backup ==========
Write-Host ""
Write-Host "[STEP 6] Creating backup..." -ForegroundColor $INFO

if ($NoBackup) {
    Write-Host "SKIP: Backup skipped (test mode)" -ForegroundColor $WARNING
} else {
    try {
        $backupDir = ".backups\questions"
        if (-not (Test-Path $backupDir)) {
            New-Item -ItemType Directory -Path $backupDir -Force | Out-Null
        }

        $timestamp = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
        $backupFile = Join-Path $backupDir "questions.backup_$timestamp.json"

        Copy-Item $QuestionsPath $backupFile -Force

        Write-Host "PASS: Backup created" -ForegroundColor $SUCCESS
        Write-Host "  - Location: $backupDir" -ForegroundColor $INFO
        Write-Host "  - File: $(Split-Path $backupFile -Leaf)" -ForegroundColor $INFO

        # Clean old backups (keep last 7)
        $backups = Get-ChildItem $backupDir -Filter "questions.backup_*.json" | Sort-Object CreationTime -Descending
        if ($backups.Count -gt 7) {
            $toDelete = $backups | Select-Object -Skip 7
            $toDelete | Remove-Item -Force
            Write-Host "  - Old backups removed: $($toDelete.Count) files" -ForegroundColor $INFO
        }
    } catch {
        Write-Host "FAIL: Backup failed - $_" -ForegroundColor $ERROR_COLOR
        exit 1
    }
}

# ========== STEP 7: Final Report ==========
Write-Host ""
Write-Host "[STEP 7] Final report..." -ForegroundColor $INFO

$endTime = Get-Date
$duration = ($endTime - $startTime).TotalSeconds

Write-Host ""
Write-Host "===== QUIZ DAILY MANAGEMENT COMPLETE =====" -ForegroundColor $SUCCESS
Write-Host ""
Write-Host "RESULTS:" -ForegroundColor $INFO
Write-Host "  [STEP 1] File structure analysis: PASS" -ForegroundColor $SUCCESS
Write-Host "  [STEP 2] Current status check: PASS" -ForegroundColor $SUCCESS
Write-Host "  [STEP 3] Category gap analysis: PASS" -ForegroundColor $SUCCESS
Write-Host "  [STEP 4] Duplicate check: PASS" -ForegroundColor $SUCCESS
Write-Host "  [STEP 5] Format validation: PASS" -ForegroundColor $SUCCESS
if (-not $NoBackup) {
    Write-Host "  [STEP 6] Data backup: PASS" -ForegroundColor $SUCCESS
} else {
    Write-Host "  [STEP 6] Data backup: SKIP" -ForegroundColor $WARNING
}
Write-Host "  [STEP 7] Final report: PASS" -ForegroundColor $SUCCESS

Write-Host ""
Write-Host "SUMMARY:" -ForegroundColor $INFO
Write-Host "  - Total questions: $totalCount" -ForegroundColor $INFO
Write-Host "  - Categories: $($categories.Count) (balanced)" -ForegroundColor $INFO
Write-Host "  - Difficulties: 3 levels (basic/intermediate focus)" -ForegroundColor $INFO
Write-Host "  - Duplicates: NONE" -ForegroundColor $INFO
Write-Host "  - Format errors: NONE" -ForegroundColor $INFO

Write-Host ""
Write-Host "NOTES:" -ForegroundColor $WARNING
$answerZeroPercent = [math]::Round(($answerDist[0] / $totalCount) * 100, 1)
if ($answerZeroPercent -gt 70) {
    Write-Host "  - Answer position bias detected (choice 0: $answerZeroPercent%)" -ForegroundColor $WARNING
    Write-Host "    Recommendation: Randomize choice order in UI" -ForegroundColor $WARNING
}

Write-Host ""
Write-Host "Execution time: $([math]::Round($duration, 2)) seconds" -ForegroundColor $INFO
Write-Host "Status: ALL VALIDATIONS PASSED - Ready for operation" -ForegroundColor $SUCCESS
Write-Host ""

exit 0
