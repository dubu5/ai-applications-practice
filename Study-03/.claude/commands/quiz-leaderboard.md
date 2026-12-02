# 🏆 순위 시스템 관리: quiz-leaderboard

## 🎯 목적
게임의 **순위표, 랭킹, 성과 추적** 기능을 관리하고 조회합니다.

---

## 📖 사용 방법

### 기본 문법
```bash
# 전체 순위표 조회 (상위 100명)
pwsh .\.claude\commands\quiz-leaderboard.ps1

# 상위 N명 조회
pwsh .\.claude\commands\quiz-leaderboard.ps1 -limit 50

# 내 순위 확인
pwsh .\.claude\commands\quiz-leaderboard.ps1 -player "플레이어1"

# 기간별 순위
pwsh .\.claude\commands\quiz-leaderboard.ps1 -period daily
pwsh .\.claude\commands\quiz-leaderboard.ps1 -period weekly
pwsh .\.claude\commands\quiz-leaderboard.ps1 -period all

# 카테고리별 순위
pwsh .\.claude\commands\quiz-leaderboard.ps1 -category science

# 고급 정렬
pwsh .\.claude\commands\quiz-leaderboard.ps1 -sort score
pwsh .\.claude\commands\quiz-leaderboard.ps1 -sort speed
pwsh .\.claude\commands\quiz-leaderboard.ps1 -sort accuracy
```

### Windows 배치 래퍼
```bash
# 전체 순위표
.\.claude\commands\quiz-leaderboard.cmd

# 플레이어 순위 확인
.\.claude\commands\quiz-leaderboard.cmd --player "플레이어1"

# 주간 순위
.\.claude\commands\quiz-leaderboard.cmd --period weekly

# 카테고리 순위
.\.claude\commands\quiz-leaderboard.cmd --category history
```

---

## 🏆 순위 조회 항목

### 1️⃣ 전체 순위
- 🥇 순위 (1위 ~ 100위)
- 👤 플레이어 이름
- 🎯 최고 점수
- 💯 평균 정답률
- ⏱️ 최단 시간
- 📊 게임 수

### 2️⃣ 기간별 순위
- **Daily** (일일): 오늘 플레이한 사람들
- **Weekly** (주간): 이번 주 활동
- **Monthly** (월간): 이번 달 활동
- **All** (전체): 전체 역대 순위

### 3️⃣ 카테고리별 순위
- 🏛️ 한국사: 한국사만의 순위
- 🧪 과학: 과학만의 순위
- 🗺️ 지리: 지리만의 순위
- 📚 일반상식: 일반상식만의 순위

### 4️⃣ 정렬 옵션
- **Score** (점수순): 최고 점수 기준
- **Accuracy** (정답률순): 평균 정답률 기준
- **Speed** (속도순): 최단 시간 기준
- **Games** (게임 수순): 가장 많이 한 사람

### 5️⃣ 개인 순위 조회
- 📍 현재 순위
- 🔝 최고 순위
- 📈 순위 변화 추이
- 👥 주변 순위 (±5명)

---

## 📊 출력 예시

### 전체 순위표
```
🏆 전체 순위표 (상위 10명)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

🥇 1위 | 슈퍼플레이어
   최고 점수: 400점
   평균 정답률: 92%
   최단 시간: 11분
   게임 수: 48게임

🥈 2위 | 똑똑이
   최고 점수: 390점
   평균 정답률: 88%
   최단 시간: 12분
   게임 수: 35게임

🥉 3위 | 천재
   최고 점수: 380점
   평균 정답률: 85%
   최단 시간: 13분
   게임 수: 42게임

4위 | 열심이
   최고 점수: 370점
   평균 정답률: 82%
   최단 시간: 14분
   게임 수: 51게임

5위 | 도전자
   최고 점수: 360점
   평균 정답률: 80%
   최단 시간: 14분
   게임 수: 28게임

... (11위 ~ 100위 생략)

📈 통계:
  총 플레이어: 142명
  활동 중: 89명
  일일 평균 플레이: 285게임
```

### 개인 순위 조회
```
📍 플레이어 순위 조회: "플레이어1"
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

🎯 현재 순위: 5위 / 142명

📊 개인 성과:
  최고 점수: 350점
  평균 점수: 283.3점
  평균 정답률: 74.5%
  최단 시간: 14분
  총 게임 수: 15게임

📈 순위 추이:
  지난주 순위: 8위 ↗️ (3위 상승)
  지난달 순위: 12위 ↗️ (7위 상승)
  가장 높은 순위: 2위 (2024-11-28)

👥 주변 플레이어 (±3명):
  3위 | 천재 ⭐⭐⭐
  4위 | 열심이 ⭐⭐
  5위 | 플레이어1 🔷 (본인)
  6위 | 초보자 ⭐
  7위 | 도전자

🎖️ 메달 현황:
  🥇 1위: 0회
  🥈 2위: 1회 (2024-11-28)
  🥉 3위: 2회 (2024-11-27, 2024-11-20)
```

### 기간별 순위
```
🏆 주간 순위 (이번 주: 2024-12-02 ~ 2024-12-08)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

활동 플레이어: 89명 / 142명
이번 주 게임: 1,245회

🥇 1위 | 열심이 (53게임)
   점수: 15,590점
   평균: 294점

🥈 2위 | 도전자 (41게임)
   점수: 12,100점
   평균: 295점

🥉 3위 | 플레이어1 (38게임)
   점수: 10,754점
   평균: 283점

... (4위 이하 생략)

📊 주간 통계:
  총 게임: 1,245회
  평균 점수: 268점
  최고 점수: 400점
  최저 점수: 150점
  일일 평균: 178게임
```

### 카테고리별 순위
```
🧪 과학 카테고리 순위 (상위 5명)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

🥇 1위 | 슈퍼플레이어
   과학 최고 점수: 95/100
   정답률: 94%
   게임 수: 48게임

🥈 2위 | 과학천재
   과학 최고 점수: 90/100
   정답률: 89%
   게임 수: 42게임

🥉 3위 | 똑똑이
   과학 최고 점수: 88/100
   정답률: 87%
   게임 수: 35게임

4위 | 열심이
   과학 최고 점수: 85/100
   정답률: 84%
   게임 수: 51게임

5위 | 도전자
   과학 최고 점수: 82/100
   정답률: 81%
   게임 수: 28게임

📊 과학 카테고리 통계:
  참여자: 142명
  평균 정답률: 72%
  가장 어려운 문제: science_032 (45% 정답)
  가장 쉬운 문제: science_001 (96% 정답)
```

---

## 🎖️ 뱃지 및 메달 시스템

### 메달
| 메달 | 조건 | 보상 |
|------|------|------|
| 🥇 금메달 | 1위 달성 | +50 EXP |
| 🥈 은메달 | 2위 달성 | +30 EXP |
| 🥉 동메달 | 3위 달성 | +20 EXP |

### 뱃지
| 뱃지 | 조건 |
|------|------|
| ⭐ 신인 | 첫 게임 완료 |
| 🔥 열정가 | 7일 연속 플레이 |
| 🎯 명사수 | 95% 이상 정답률 달성 |
| ⚡ 스피드러너 | 10분 이내 완료 |
| 🏆 챔피언 | 1위 5회 달성 |

---

## 🔍 필터 옵션

### 기간 필터
```bash
--period daily      # 일일 (오늘)
--period weekly     # 주간 (이번 주)
--period monthly    # 월간 (이번 달)
--period all        # 전체 (역대)
--period custom 2024-11-01 2024-11-30  # 커스텀
```

### 카테고리 필터
```bash
--category history      # 한국사
--category science      # 과학
--category geography    # 지리
--category general      # 일반상식
--category all          # 전체 (기본값)
```

### 정렬 옵션
```bash
--sort score        # 점수순 (기본값)
--sort accuracy     # 정답률순
--sort speed        # 소요 시간순
--sort games        # 게임 수순
--sort recent       # 최근 플레이순
```

---

## 📋 출력 형식

### 기본 (텍스트)
```bash
.\.claude\commands\quiz-leaderboard.cmd
```

### JSON
```bash
.\.claude\commands\quiz-leaderboard.cmd --format json > leaderboard.json
```

### CSV (스프레드시트)
```bash
.\.claude\commands\quiz-leaderboard.cmd --format csv > leaderboard.csv
```

### HTML (웹 페이지)
```bash
.\.claude\commands\quiz-leaderboard.cmd --format html > leaderboard.html
```

---

## 🎯 고급 기능

### 주변 순위 확인
```bash
.\.claude\commands\quiz-leaderboard.cmd --player "플레이어1" --around 5
```
나보다 위아래 5명의 순위 표시

### 순위 변화 추이
```bash
.\.claude\commands\quiz-leaderboard.cmd --player "플레이어1" --trend
```
7일간의 순위 변화 그래프

### 비교 분석
```bash
.\.claude\commands\quiz-leaderboard.cmd --compare "플레이어1" "플레이어2"
```
두 플레이어의 성과 직접 비교

### 그룹 순위
```bash
.\.claude\commands\quiz-leaderboard.cmd --group friends
```
친구들끼리의 순위 표시

---

## 📊 활용 사례

### 게임 경쟁 유도
```bash
# 주간 순위 발표
.\.claude\commands\quiz-leaderboard.cmd --period weekly --limit 20 --format html

# 카테고리별 순위 (약점 개선 유도)
.\.claude\commands\quiz-leaderboard.cmd --category science --format html
```

### 플레이어 성과 추적
```bash
# 플레이어 순위 그래프
.\.claude\commands\quiz-leaderboard.cmd --player "플레이어1" --trend --chart

# 역대 메달 현황
.\.claude\commands\quiz-leaderboard.cmd --player "플레이어1" --medals
```

### 보상 시스템
```bash
# 주간 상위 10명 추출 (보상 대상)
.\.claude\commands\quiz-leaderboard.cmd --period weekly --limit 10 --export "주간_보상_대상.csv"

# 월간 MVP 선정
.\.claude\commands\quiz-leaderboard.cmd --period monthly --limit 1
```

---

## 📝 자주 묻는 질문

**Q: 순위는 어떻게 계산되나요?**
```
A: 1. 최고 점수 (내림차순)
   2. 같은 점수 → 최단 소요 시간
   3. 그래도 같음 → 가장 최근 플레이
```

**Q: 주간/월간 순위는 언제 초기화되나요?**
```
A: 주간: 매주 월요일 00:00
   월간: 매월 1일 00:00
   기간 종료 후에도 역사 기록으로 조회 가능
```

**Q: 내 순위를 올리는 방법은?**
```
A: 1. 최고 점수 달성 (40문제 × 10점 = 최대 600점)
   2. 더 많은 게임 플레이 (최고 기록 경신)
   3. 빠른 완료 시간 (같은 점수면 시간으로 판단)
```

**Q: 비활성 플레이어는 어떻게 처리되나요?**
```
A: 순위표는 유지되지만, "활동 중" 필터로 제외 가능
   - 활동 중: 7일 이내 플레이한 플레이어
```

---

## 🚀 빠른 실행

### 현재 순위 확인
```bash
.\.claude\commands\quiz-leaderboard.cmd
```

### 내 순위 확인
```bash
.\.claude\commands\quiz-leaderboard.cmd --player "내이름"
```

### 주간 순위 (경쟁 유도)
```bash
.\.claude\commands\quiz-leaderboard.cmd --period weekly --limit 20
```

### 카테고리 순위 (약점 개선)
```bash
.\.claude\commands\quiz-leaderboard.cmd --category science
```

### 순위 변화 추이 (그래프)
```bash
.\.claude\commands\quiz-leaderboard.cmd --player "내이름" --trend --chart
```

---

**최종 업데이트**: 2026-12-02
