# 📊 퀴즈 게임 통계: quiz-stats

## 🎯 목적
플레이어들의 게임 통계를 분석하고 **성능 메트릭, 트렌드, 분포**를 조회합니다.

---

## 📖 사용 방법

### 기본 문법
```bash
# 전체 통계 조회
pwsh .\.claude\commands\quiz-stats.ps1

# 특정 플레이어 통계
pwsh .\.claude\commands\quiz-stats.ps1 -nickname "플레이어1"

# 기간별 통계
pwsh .\.claude\commands\quiz-stats.ps1 -period daily
pwsh .\.claude\commands\quiz-stats.ps1 -period weekly
pwsh .\.claude\commands\quiz-stats.ps1 -period all

# 카테고리별 분석
pwsh .\.claude\commands\quiz-stats.ps1 -category science

# 고급 분석 (상세)
pwsh .\.claude\commands\quiz-stats.ps1 -detailed
```

### Windows 배치 래퍼
```bash
# 전체 통계
.\.claude\commands\quiz-stats.cmd

# 플레이어 통계
.\.claude\commands\quiz-stats.cmd --player "플레이어1"

# 기간별
.\.claude\commands\quiz-stats.cmd --period weekly

# 카테고리
.\.claude\commands\quiz-stats.cmd --category history
```

---

## 📈 조회 항목

### 1️⃣ 플레이어 개인 통계
- 📊 총 게임 수
- 🎯 평균 점수
- 💯 평균 정답률
- ⏱️ 평균 소요 시간
- 📈 최고 점수
- 🔥 연속 게임 수

### 2️⃣ 카테고리별 성과
- 🏛️ 한국사: 정답률, 점수, 게임 수
- 🧪 과학: 정답률, 점수, 게임 수
- 🗺️ 지리: 정답률, 점수, 게임 수
- 📚 일반상식: 정답률, 점수, 게임 수

### 3️⃣ 난이도별 분석
- 🟢 쉬운(Easy): 성공률, 평균 시간
- 🟡 중간(Medium): 성공률, 평균 시간
- 🔴 어려움(Hard): 성공률, 평균 시간

### 4️⃣ 시간 분석
- 📅 일일 플레이 현황
- 📊 주간 트렌드
- 📈 월간 성장률

### 5️⃣ 비교 분석
- 🏆 플레이어 순위
- 📊 평균 점수 비교
- 🎯 정답률 비교
- ⚡ 속도 비교

---

## 📊 출력 예시

### 개인 통계
```
📊 플레이어 통계: "플레이어1"
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📋 기본 정보:
  총 게임 수: 15게임
  총 점수: 4,250점
  평균 점수: 283.3점
  최고 점수: 350점
  평균 정답률: 74.5%

⏱️ 시간 통계:
  총 소요 시간: 3시간 45분
  평균 소요 시간: 15분
  최단 시간: 12분
  최장 시간: 18분

📈 발전도:
  레벨: 5 (경험치: 4,250 / 5,000)
  연속 게임: 8게임
  최근 3게임 평균: 310점 (상승 추세 ↗️)

🎯 카테고리별 성과:
  🏛️ 한국사: 80% (12/15게임)
  🧪 과학: 70% (12/15게임)
  🗺️ 지리: 75% (12/15게임)
  📚 일반상식: 72% (12/15게임)

🏆 순위:
  전체 순위: 5위 / 142명
  이번 주: 3위 / 89명 활동
  지난달: 8위 / 156명
```

### 전체 통계
```
📊 게임 전체 통계
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📈 플레이 현황:
  총 플레이어: 142명
  총 게임: 2,847회
  활동 중인 플레이어: 89명
  일일 평균 게임: 285회

🎯 성능 메트릭:
  평균 점수: 265.8점
  평균 정답률: 72.3%
  중앙값 점수: 275점
  점수 범위: 150 ~ 400점

⏱️ 시간 분석:
  평균 소요 시간: 14.5분
  최단 시간: 11분 (최고 점수 달성)
  최장 시간: 25분

📊 카테고리 분석:
  🏛️ 한국사: 71.2% 정답률
  🧪 과학: 73.5% 정답률
  🗺️ 지리: 70.8% 정답률
  📚 일반상식: 72.1% 정답률

📅 시간대별 활동:
  아침 (6-12시): 15% 활동
  점심 (12-18시): 45% 활동 (피크 시간대)
  저녁 (18-24시): 35% 활동
  심야 (0-6시): 5% 활동
```

### 카테고리 분석
```
📊 카테고리 상세 분석: "과학"
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

🧪 과학 카테고리 성과:
  총 답변: 1,420문제
  정답: 1,043개 (73.5%)
  오답: 377개 (26.5%)
  
📈 난이도별:
  🟢 Easy (5문제): 95% 정답 (평균 14점)
  🟡 Medium (5문제): 73% 정답 (평균 11점)
  🔴 Hard (5문제): 52% 정답 (평균 8점)

🏆 최고 성적 플레이어:
  1. 슈퍼플레이어 - 85% 정답률
  2. 똑똑이 - 80% 정답률
  3. 천재 - 78% 정답률

📊 주제별 성과:
  생물학: 76% (강점)
  화학: 72% (평균)
  물리학: 68% (약점)
  지구과학: 74%
```

---

## 🔍 필터 옵션

### 기간 필터
```bash
--period daily      # 오늘
--period weekly     # 이번 주
--period monthly    # 이번 달
--period all        # 전체
--period custom 2024-11-01 2024-11-30  # 커스텀 범위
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
--sort score        # 점수순
--sort accuracy     # 정답률순
--sort time         # 소요 시간순
--sort date         # 최신순
--sort games        # 게임 수순
```

---

## 📋 출력 형식

### 기본 (텍스트)
```bash
.\.claude\commands\quiz-stats.cmd --format text
```

### JSON
```bash
.\.claude\commands\quiz-stats.cmd --format json > stats.json
```

### CSV (스프레드시트)
```bash
.\.claude\commands\quiz-stats.cmd --format csv > stats.csv
```

### HTML (보고서)
```bash
.\.claude\commands\quiz-stats.cmd --format html > report.html
```

---

## 📊 고급 분석

### 성장률 분석
```bash
.\.claude\commands\quiz-stats.cmd --player "플레이어1" --growth
```
- 주간 성장률
- 월간 성장률
- 추세선 (상승/하강)

### 비교 분석
```bash
.\.claude\commands\quiz-stats.cmd --compare "플레이어1" "플레이어2"
```
- 점수 비교
- 정답률 비교
- 속도 비교

### 상세 보고서
```bash
.\.claude\commands\quiz-stats.cmd --detailed --export report.html
```
- 모든 메트릭 포함
- 그래프 및 차트
- 추천 사항

---

## 🎯 활용 사례

### 플레이어 성과 관리
```bash
# 월간 성과 보고서
.\.claude\commands\quiz-stats.cmd --player "플레이어1" --period monthly --format html

# 발전 추이 확인
.\.claude\commands\quiz-stats.cmd --player "플레이어1" --growth --chart
```

### 게임 밸런싱
```bash
# 난이도별 통과율 확인
.\.claude\commands\quiz-stats.cmd --difficulty-analysis

# 카테고리 난이도 비교
.\.claude\commands\quiz-stats.cmd --category-difficulty
```

### 플레이 패턴 분석
```bash
# 시간대별 활동 현황
.\.claude\commands\quiz-stats.cmd --timeline

# 주말 vs 주중 비교
.\.claude\commands\quiz-stats.cmd --weekday-analysis
```

---

## 📝 자주 묻는 질문

**Q: 평균 점수는 어떻게 계산되나요?**
```
A: (모든 게임의 점수 합) / (총 게임 수)
예: (350 + 320 + 290 + 310) / 4 = 317.5점
```

**Q: 정답률은 어떻게 계산되나요?**
```
A: (맞은 문제 수) / (총 문제 수) × 100%
예: 30 / 40 × 100% = 75%
```

**Q: 경험치는 어떻게 계산되나요?**
```
A: 경험치 = 게임 점수 / 10
예: 350점 게임 = 35 경험치
레벨 = floor(경험치 / 1000) + 1
```

**Q: 순위는 어떻게 결정되나요?**
```
A: 1. 점수 높은 순
   2. 같은 점수면 소요 시간 짧은 순
   3. 그래도 같으면 플레이 날짜 순
```

---

## 🚀 빠른 실행

### 내 통계 보기
```bash
.\.claude\commands\quiz-stats.cmd --player "내이름"
```

### 이번 주 전체 통계
```bash
.\.claude\commands\quiz-stats.cmd --period weekly
```

### 과학 카테고리 상세 분석
```bash
.\.claude\commands\quiz-stats.cmd --category science --detailed
```

### HTML 보고서 생성
```bash
.\.claude\commands\quiz-stats.cmd --format html --export "월간_보고서.html"
```

---

**최종 업데이트**: 2026-12-02
