# 👨‍🎓 학생 성적 관리: quiz-teacher-students

## 🎯 목적
모든 학생들의 성적 현황을 한눈에 조회하고, 개별 학생의 상세 성적을 확인합니다.

---

## 📖 사용 방법

### 기본 문법
```bash
# 전체 학생 성적 조회
pwsh .\.claude\commands\quiz-teacher-students.ps1

# 특정 학생 상세 조회
pwsh .\.claude\commands\quiz-teacher-students.ps1 -student "student_001"

# 성적순 정렬
pwsh .\.claude\commands\quiz-teacher-students.ps1 -sort score

# 시도 횟수순 정렬
pwsh .\.claude\commands\quiz-teacher-students.ps1 -sort attempts

# 최근 플레이 순서 정렬
pwsh .\.claude\commands\quiz-teacher-students.ps1 -sort recent

# 카테고리별 필터링
pwsh .\.claude\commands\quiz-teacher-students.ps1 -filter category -value history

# 성적 범위 필터링
pwsh .\.claude\commands\quiz-teacher-students.ps1 -minScore 80 -maxScore 100
```

### Windows 배치 래퍼
```bash
.\.claude\commands\quiz-teacher-students.cmd
.\.claude\commands\quiz-teacher-students.cmd --student student_001
.\.claude\commands\quiz-teacher-students.cmd --sort score --filter category --value history
```

---

## 📊 조회 항목

### 1️⃣ 전체 학생 목록
| 항목 | 설명 |
|------|------|
| 학생 ID | student_001, student_002, ... |
| 학생 이름 | 한글 이름 |
| 최고 점수 | 가장 높은 성적 |
| 평균 점수 | 모든 시도의 평균 |
| 정답률 | 맞힌 문제 / 전체 문제 |
| 시도 횟수 | 게임을 푼 횟수 |
| 마지막 플레이 | 최근 게임 시간 |

### 2️⃣ 개별 학생 상세 정보
```
학생: student_001 (김철수)

📊 성적 현황
   • 최고 점수: 42/42 (100%)
   • 평균 점수: 38.5/42 (91.7%)
   • 최저 점수: 35/42 (83.3%)
   • 정답률: 148/168 (88.1%)

🎯 카테고리별 성과
   📚 역사 (history):   12/12 (100%)
   🔬 과학 (science):   10/10 (100%)
   🌍 지리 (geography): 10/10 (100%)
   📖 일반 (general):   8/10 (80%)

⚙️ 난이도별 성과
   ⭐ 쉬움 (easy):      16/16 (100%)
   ⭐⭐ 중간 (medium):   20/23 (87%)
   ⭐⭐⭐ 어려움 (hard):  2/3 (67%)

📈 시도 현황
   • 총 시도: 4회
   • 성공률: 100% (모두 완료)
   • 마지막 플레이: 2026-12-02 15:30:00
   • 성적 추이: 85% → 91% → 100% → 88.1%
```

---

## 📋 출력 예시

### 전체 학생 목록 출력
```
✅ 학생 성적 관리 시스템
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📚 등록된 학생: 15명

순위  ID           이름        최고점수   평균점수   정답률    시도   마지막 플레이
─────────────────────────────────────────────────────────────────────────────
 1    student_001  김철수      42/42      38.5/42   91.7%    4회   2026-12-02
 2    student_003  이영희      42/42      40.2/42   95.8%    3회   2026-12-02
 3    student_005  박민준      40/42      37.1/42   88.3%    5회   2026-12-01
 ...
15    student_015  최은정      25/42      23.0/42   54.8%    2회   2026-11-30

📊 집단 통계
   • 평균 최고 점수: 38.1/42 (90.7%)
   • 평균 정답률: 85.3%
   • 평균 시도: 3.2회
   • 완료율: 100% (15명 모두 최소 1회 이상 완료)
```

### 개별 학생 상세 조회
```
✅ 학생 상세 성적 조회
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

학생: student_001 (김철수)

📊 성적 현황
   • 최고 점수: 42/42 (100%)
   • 평균 점수: 38.5/42 (91.7%)
   • 최저 점수: 35/42 (83.3%)

🎯 카테고리별 성과
   📚 역사:    12/12 (100%)  ████████████████████
   🔬 과학:    10/10 (100%)  ████████████████████
   🌍 지리:    10/10 (100%)  ████████████████████
   📖 일반:     8/10 (80%)   ████████████████

⚙️ 난이도별 성과
   ⭐  쉬움:   16/16 (100%)  ████████████████████
   ⭐⭐ 중간:   20/23 (87%)   █████████████████
   ⭐⭐⭐ 어려움: 2/3 (67%)   █████████████

📈 성적 추이
   시도 1: 35/42 (83.3%) 📉
   시도 2: 38/42 (90.5%) 📈
   시도 3: 42/42 (100%)  📈 🏆
   시도 4: 40/42 (95.2%) 📉

⏱️ 활동 현황
   • 첫 플레이: 2026-11-28 10:15:00
   • 마지막 플레이: 2026-12-02 15:30:00
   • 활동 기간: 4일 5시간 15분
   • 총 플레이 시간: 약 20분
```

---

## 🔧 옵션

| 옵션 | 설명 | 예시 |
|------|------|------|
| `-student` | 특정 학생 조회 | `-student "student_001"` |
| `-sort` | 정렬 기준 (score/attempts/recent) | `-sort score` |
| `-filter` | 필터 타입 | `-filter category` |
| `-value` | 필터 값 | `-value history` |
| `-minScore` | 최소 점수 필터 | `-minScore 80` |
| `-maxScore` | 최대 점수 필터 | `-maxScore 100` |
| `-export` | CSV로 내보내기 | `-export report.csv` |
| `-json` | JSON 형식 출력 | `-json` |

---

## 🚀 빠른 실행

### 최고 성적 학생 5명 조회
```bash
.\.claude\commands\quiz-teacher-students.cmd --sort score | head -5
```

### 평균 성적 80점 이상 학생
```bash
.\.claude\commands\quiz-teacher-students.cmd --minScore 80
```

### 성적 Excel 파일로 저장
```bash
.\.claude\commands\quiz-teacher-students.cmd --export students_scores.csv
```

---

## 📝 데이터 저장 경로

학생 성적 데이터는 다음 위치에 저장됩니다:
```
apps/web/src/features/gameData/students.json
```

**데이터 구조:**
```json
[
  {
    "id": "student_001",
    "name": "김철수",
    "totalScore": 42,
    "totalQuestions": 42,
    "accuracy": 100,
    "categoryScores": {
      "history": {"correct": 12, "total": 12},
      "science": {"correct": 10, "total": 10},
      "geography": {"correct": 10, "total": 10},
      "general": {"correct": 10, "total": 10}
    },
    "difficultyScores": {
      "easy": {"correct": 16, "total": 16},
      "medium": {"correct": 20, "total": 23},
      "hard": {"correct": 2, "total": 3}
    },
    "attempts": 4,
    "scores": [35, 38, 42, 40],
    "lastPlayed": "2026-12-02T15:30:00Z",
    "createdAt": "2026-11-28T10:15:00Z"
  }
]
```

---

**최종 업데이트**: 2026-12-02  
**상태**: 선생님 모드 활성
