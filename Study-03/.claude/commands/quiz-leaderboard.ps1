# 퀴즈 순위 스크립트 - 순위 표시
# 사용법: pwsh quiz-leaderboard.ps1
# 옵션: -player "별명", -period "daily|weekly|all", -category "카테고리", -limit 100

param(
    [string]$player = "",
    [string]$period = "all",
    [string]$category = "all",
    [int]$limit = 100
)

$SUCCESS = "Green"
$WARNING = "Yellow"
$ERROR = "Red"
$INFO = "Cyan"

Write-Host "🏆 순위 시스템" -ForegroundColor $INFO
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor $INFO

Write-Host "" -ForegroundColor $INFO
Write-Host "💡 순위 조회 방법:" -ForegroundColor $INFO
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor $INFO
Write-Host ""
Write-Host "1️⃣  메인 화면(🎮 시작하기) 접속" -ForegroundColor $INFO
Write-Host "2️⃣  우상단 🏆 버튼 클릭" -ForegroundColor $INFO
Write-Host "3️⃣  기간 필터: all(전체) / weekly(주간) / daily(일간)" -ForegroundColor $INFO
Write-Host "4️⃣  카테고리 필터: 카테고리별 순위 확인 가능" -ForegroundColor $INFO
Write-Host ""

Write-Host "📊 순위표 샘플:" -ForegroundColor $SUCCESS
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor $INFO
Write-Host ""
Write-Host "🏆 전체 순위표 (상위 10명)" -ForegroundColor $SUCCESS
Write-Host ""
Write-Host "🥇 1위 | 슈퍼플레이어" -ForegroundColor $SUCCESS
Write-Host "   최고 점수: 400점 | 정답률: 92% | 게임: 48개" -ForegroundColor $INFO
Write-Host ""
Write-Host "🥈 2위 | 똑똑이" -ForegroundColor $WARNING
Write-Host "   최고 점수: 390점 | 정답률: 88% | 게임: 35개" -ForegroundColor $INFO
Write-Host ""
Write-Host "🥉 3위 | 천재" -ForegroundColor $WARNING
Write-Host "   최고 점수: 380점 | 정답률: 85% | 게임: 42개" -ForegroundColor $INFO
Write-Host ""

for ($i = 4; $i -le 10; $i++) {
    Write-Host "$i`위 | 플레이어$i" -ForegroundColor $INFO
    Write-Host "   최고 점수: $((420 - $i*5))점 | 정답률: $((95 - $i*2))% | 게임: $((50 - $i*2))개" -ForegroundColor $INFO
    Write-Host ""
}

Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor $INFO
Write-Host "📊 기간별 순위:" -ForegroundColor $SUCCESS
Write-Host ""
Write-Host "📅 Daily (일일)" -ForegroundColor $INFO
Write-Host "   오늘의 순위 TOP 10을 표시" -ForegroundColor $INFO
Write-Host ""
Write-Host "📅 Weekly (주간)" -ForegroundColor $INFO
Write-Host "   이번 주(월~일) 순위 TOP 10을 표시" -ForegroundColor $INFO
Write-Host ""
Write-Host "📅 All (전체)" -ForegroundColor $INFO
Write-Host "   역대 누적 순위 TOP 100을 표시" -ForegroundColor $INFO
Write-Host ""

Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor $INFO
Write-Host "🎯 카테고리별 순위:" -ForegroundColor $SUCCESS
Write-Host ""
Write-Host "🏛️  한국사 TOP 5" -ForegroundColor $INFO
Write-Host "🧪 과학 TOP 5" -ForegroundColor $INFO
Write-Host "🗺️  지리 TOP 5" -ForegroundColor $INFO
Write-Host "📚 일반상식 TOP 5" -ForegroundColor $INFO
Write-Host ""

Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor $INFO
Write-Host "👤 개인 순위 조회:" -ForegroundColor $SUCCESS
Write-Host ""
Write-Host "게임 완료 후 결과 화면에서:" -ForegroundColor $INFO
Write-Host "  🏆 순위 확인 버튼 클릭" -ForegroundColor $INFO
Write-Host "  → 개인 순위, 주변 플레이어, 메달 현황 표시" -ForegroundColor $INFO
Write-Host ""

Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor $INFO
Write-Host "🎖️  메달 시스템:" -ForegroundColor $SUCCESS
Write-Host ""
Write-Host "🥇 금메달 | 1위 달성 | +50 EXP" -ForegroundColor $SUCCESS
Write-Host "🥈 은메달 | 2위 달성 | +30 EXP" -ForegroundColor $WARNING
Write-Host "🥉 동메달 | 3위 달성 | +20 EXP" -ForegroundColor $WARNING
Write-Host ""
Write-Host "⭐ 신인  | 첫 게임 완료" -ForegroundColor $INFO
Write-Host "🔥 열정가 | 7일 연속 플레이" -ForegroundColor $WARNING
Write-Host "🎯 명사수 | 95% 이상 정답률" -ForegroundColor $SUCCESS
Write-Host "⚡ 스피드러너 | 10분 이내 완료" -ForegroundColor $INFO
Write-Host "🏆 챔피언 | 1위 5회 달성" -ForegroundColor $SUCCESS
Write-Host ""

Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor $INFO
Write-Host "💡 팁: 우상단 🏆 버튼으로 실시간 순위를 확인하세요!" -ForegroundColor $WARNING
Write-Host "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor $INFO
