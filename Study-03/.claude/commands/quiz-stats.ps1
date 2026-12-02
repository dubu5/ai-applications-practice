# 퀴즈 게임 통계 스크립트 - 게임 통계 표시
# 사용법: pwsh quiz-stats.ps1
# 옵션: -player "별명", -period "daily|weekly|all", -category "카테고리"

param(
    [string]$player = "",
    [string]$period = "all",
    [string]$category = "all",
    [switch]$detailed = $false
)

$SUCCESS = "Green"
$WARNING = "Yellow"
$ERROR = "Red"
$INFO = "Cyan"

Write-Host "📊 퀴즈 게임 통계" -ForegroundColor $INFO
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor $INFO

# Browser localStorage에 직접 접근할 수 없으므로, 안내 메시지 표시
Write-Host "" -ForegroundColor $INFO
Write-Host "💡 통계 조회 방법:" -ForegroundColor $INFO
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor $INFO
Write-Host ""
Write-Host "1️⃣  브라우저 개발자 도구 열기 (F12)" -ForegroundColor $INFO
Write-Host "2️⃣  'Application' 탭 → 'Local Storage' 선택" -ForegroundColor $INFO
Write-Host "3️⃣  'http://localhost:5173' 클릭" -ForegroundColor $INFO
Write-Host "4️⃣  'quiz_game_records' 키 선택 → JSON 데이터 확인" -ForegroundColor $INFO
Write-Host ""

# 샘플 통계 보기
Write-Host "📊 샘플 통계 형식:" -ForegroundColor $SUCCESS
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor $INFO
Write-Host ""
Write-Host "플레이어: 플레이어1" -ForegroundColor $SUCCESS
Write-Host "  총 게임 수: 15게임" -ForegroundColor $INFO
Write-Host "  평균 점수: 283.3점" -ForegroundColor $INFO
Write-Host "  평균 정답률: 74.5%" -ForegroundColor $INFO
Write-Host "  최고 점수: 350점" -ForegroundColor $INFO
Write-Host "  평균 소요 시간: 15분" -ForegroundColor $INFO
Write-Host "  경험치: 4,250 / 5,000" -ForegroundColor $INFO
Write-Host "  레벨: 5" -ForegroundColor $INFO
Write-Host ""

Write-Host "🎯 카테고리별 성과:" -ForegroundColor $SUCCESS
Write-Host "  🏛️  한국사: 80% (12/15게임)" -ForegroundColor $INFO
Write-Host "  🧪 과학: 70% (12/15게임)" -ForegroundColor $INFO
Write-Host "  🗺️  지리: 75% (12/15게임)" -ForegroundColor $INFO
Write-Host "  📚 일반상식: 72% (12/15게임)" -ForegroundColor $INFO
Write-Host ""

Write-Host "⏱️  시간 분석:" -ForegroundColor $SUCCESS
Write-Host "  총 소요 시간: 3시간 45분" -ForegroundColor $INFO
Write-Host "  평균 소요 시간: 15분" -ForegroundColor $INFO
Write-Host "  최단 시간: 12분" -ForegroundColor $INFO
Write-Host "  최장 시간: 18분" -ForegroundColor $INFO
Write-Host ""

Write-Host "📈 발전도:" -ForegroundColor $SUCCESS
Write-Host "  최근 3게임 평균: 310점 (상승 추세 ↗️)" -ForegroundColor $INFO
Write-Host "  연속 게임: 8게임" -ForegroundColor $INFO
Write-Host ""

Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor $INFO
Write-Host "💡 팁: 프로필 메뉴(👤)에서 실시간 통계를 확인할 수 있습니다!" -ForegroundColor $WARNING
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor $INFO
