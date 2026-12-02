# 👨‍🏫 선생님 대시보드: quiz-teacher-dashboard

## 🎯 목적
모든 선생님 모드 명령어를 한 번에 통합 실행하여 학생 성적 현황을 종합적으로 파악합니다. 이것이 선생님 모드의 **통합 명령어**입니다.

---

## 📖 사용 방법

### 기본 문법
```bash
# 전체 대시보드 + HTML 보고서 생성 (기본)
pwsh .\.claude\commands\quiz-teacher-dashboard.ps1

# 빠른 모드 (핵심만 + 보고서)
pwsh .\.claude\commands\quiz-teacher-dashboard.ps1 -Mode quick

# 상세 모드 (모든 항목 + 보고서)
pwsh .\.claude\commands\quiz-teacher-dashboard.ps1 -Mode detailed

# 특정 영역만 집중 분석 + 보고서
pwsh .\.claude\commands\quiz-teacher-dashboard.ps1 -Focus performance
pwsh .\.claude\commands\quiz-teacher-dashboard.ps1 -Focus weak
pwsh .\.claude\commands\quiz-teacher-dashboard.ps1 -Focus growth
```

### Windows 배치 래퍼
```bash
.\.claude\commands\quiz-teacher-dashboard.cmd
.\.claude\commands\quiz-teacher-dashboard.cmd --quick
.\.claude\commands\quiz-teacher-dashboard.cmd --detailed --report
```

---

## 📊 실행 내용

### 1️⃣ 학생 성적 조회 (quiz-teacher-students)
```
✅ 1단계: 학생 성적 조회
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📚 등록된 학생: 15명

순위  ID           이름        최고점수   평균점수   정답률    시도
─────────────────────────────────────────────────────────────
 1    student_001  김철수      42/42      38.5       91.7%    4회
 2    student_003  이영희      42/42      40.2       95.8%    3회
 3    student_005  박민준      40/42      37.1       88.3%    5회
 ...
15    student_015  최은정      25/42      23.0       54.8%    2회

📊 집단 통계
   • 평균 최고 점수: 38.1/42 (90.7%)
   • 평균 정답률: 85.3%
   • 평균 시도: 3.2회
```

### 2️⃣ 성적 비교 분석 (quiz-teacher-compare)
```
✅ 2단계: 성적 비교 분석
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📊 종합 성적 비교 (상위 5명)

순위  학생명        점수   정답률   평가
─────────────────────────────────────
 1    이영희       42/42   95.8%   🏆
 2    김철수       42/42   91.7%   🏆
 3    박민준       40/42   95.2%   👍
 4    최은정       38/42   90.5%   👍
 5    정수진       38/42   83.3%   👍
```

### 3️⃣ 성과 분석 (quiz-teacher-analysis)
```
✅ 3단계: 성과 분석
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📚 카테고리별 성과
   📚 역사: 84.7% (평균 대비 -0.6%p)
   🔬 과학: 86.3% (평균 대비 +0.9%p) ← 우수
   🌍 지리: 82.5% (평균 대비 -3.0%p) ← 약함
   📖 일반: 78.9% (평균 대비 -6.4%p) ← 약함

⚙️ 난이도별 성과
   ⭐ 쉬움: 100.0% ✅
   ⭐⭐ 중간: 87.0% 👍
   ⭐⭐⭐ 어려움: 67.0% 🤔 (개선 필요)
```

### 4️⃣ 약점 분석 (quiz-teacher-weak-points)
```
✅ 4단계: 약점 분석
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

🔴 긴급 약점 (정답률 <40%)
   없음 ✅

🟡 주의 약점 (정답률 40~70%)
   일반상식 (general): 65.3% ← 최우선 개선

🟠 개선필요 (정답률 70~85%)
   지리 (geography): 82.5%

📊 학급 약점 순위
   1️⃣ 일반상식: 65.3% (개선 필요)
   2️⃣ 지리: 82.5%
```

### 5️⃣ 학습 인사이트 (quiz-teacher-insights)
```
✅ 5단계: 학습 인사이트
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

⏰ 최적 학습 시간대: 오전 10~11시 (평균 86.5%)

📌 학생 그룹화
   🏆 상위권 (90%~): 5명 (33.3%)
   👍 중상위권 (80~90%): 8명 (53.3%)
   😐 중위권 (70~80%): 2명 (13.3%)

📈 1주일 후 예측: 86.5% (↑1.2%p)
📈 1개월 후 예측: 88.2% (↑2.9%p)

🎯 추천 그룹별 전략
   • 상위권: 고난도 도전
   • 중상위권: 약점 보강
   • 중위권: 기초 강화
```

### 6️⃣ HTML 성적 보고서 생성 (자동 실행)
```
✅ 6단계: HTML 성적 보고서 자동 생성
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📊 생성 완료 보고서:
   • HTML 종합 보고서: report_2026-12-02_192100.html 🎉
   • CSV 성적표: grades_2026-12-02.csv
   • TXT 종합 분석: summary_2026-12-02_192100.txt
   • 개별 학생 보고서: 10개 학생 보고서 생성 완료

📁 저장 위치: reports/
   모든 보고서는 reports 폴더에 자동 저장됩니다.
```

### 7️⃣ 보고서 내보내기 (CSV 형식)
```
✅ 7단계: 보고서 CSV 내보내기
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📥 내보내기 완료:
   • 학생 성적표: export_2026-12-02_192120.csv 📊
   
📋 CSV 컬럼:
   Rank, Name, Student_ID, Email, Total_Score, Max_Score, 
   Accuracy, Grade, Category_History, Category_Science, 
   Category_Geography, Category_General

✅ CSV 형식으로 엑셀, 구글 시트 등에 즉시 임포트 가능
```

---

## 📋 전체 실행 흐름

```
┌─────────────────────────────────────────────────────────┐
│          선생님 대시보드 (통합 명령어)                   │
│        quiz-teacher-dashboard 실행                      │
└─────────────────────────────┬───────────────────────────┘
                              │
        ┌─────────────────────┼─────────────────────┐
        │                     │                     │
        ▼                     ▼                     ▼
   ┌─────────────┐    ┌──────────────┐    ┌─────────────┐
   │ 1. 학생조회  │    │ 2. 성적비교   │    │ 3. 성과분석  │
   │ students    │    │ compare      │    │ analysis    │
   └─────────────┘    └──────────────┘    └─────────────┘
        │                     │                     │
        └─────────────────────┼─────────────────────┘
                              │
                    ┌─────────┴─────────┐
                    │                   │
                    ▼                   ▼
              ┌─────────────┐     ┌──────────────┐
              │ 4. 약점분석  │     │ 5. 인사이트   │
              │weak-points  │     │insights      │
              └─────────────┘     └──────────────┘
                    │                   │
                    └─────────────┬─────┘
                              │
                              ▼
                        ┌──────────────┐
                        │ 6. 보고서생성 │
                        │ report       │
                        └──────────────┘
                              │
                              ▼
                        ┌──────────────┐
                        │ 7. 내보내기   │
                        │ export (CSV) │
                        └──────────────┘
                              │
                              ▼
                    ┌──────────────────┐
                    │ 📊 대시보드 완성  │
                    │ 모든 분석 통합    │
                    └──────────────────┘
```

---

## 🔧 옵션

| 옵션 | 설명 | 예시 |
|------|------|------|
| `-Mode` | 실행 모드 (quick/detailed/full) | `-Mode quick` |
| `-Focus` | 집중 분석 영역 (performance/weak/growth/all) | `-Focus weak` |

**참고**: HTML 성적 보고서는 항상 자동 생성됩니다.

---

## 📊 출력 예시

### 빠른 모드 (--quick)
```
👨‍🏫 선생님 대시보드 (빠른 모드)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📚 학급 현황
   • 등록 학생: 15명
   • 평균 정답률: 85.3%
   • 최고 성적: 42/42 (95.8%)
   • 최저 성적: 25/42 (59.5%)

🏆 Top 5 학생
   1. 이영희: 95.8% ⭐
   2. 김철수: 91.7% ⭐
   3. 박민준: 95.2% ⭐
   4. 최은정: 90.5% ⭐
   5. 정수진: 83.3% ⭐

⚠️ 주의 약점
   1. 일반상식: 65.3% (개선 필요)
   2. 지리: 82.5%

💡 주요 인사이트
   • 어려운 난이도 개선 필요: 67.0%
   • 최적 학습 시간: 오전 10~11시
   • 1개월 후 예측 성과: 88.2%

⏱️ 실행 시간: 15초
```

### 상세 모드 (--detailed)
```
👨‍🏫 선생님 대시보드 (상세 모드)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

[1단계] 학생 성적 조회 ✅
   ... (상세 정보 포함)

[2단계] 성적 비교 분석 ✅
   ... (카테고리별, 난이도별 비교)

[3단계] 성과 분석 ✅
   ... (성장 추이, 패턴 분석)

[4단계] 약점 분석 ✅
   ... (우선순위별 개선안)

[5단계] 학습 인사이트 ✅
   ... (예측, 그룹화, 추천)

[6단계] 종합 보고서 ✅
   ... (모든 보고서 생성)

[7단계] 보고서 내보내기 ✅
   ... (CSV 형식 자동 생성)

📊 종합 평가
   학급 전체 성과: 👍 우수
   개선 필요도: 중간
   예상 성장률: +2.9%p/주

⏱️ 실행 시간: 50초
```

---

## 🚀 빠른 실행

### 일일 체크 (매일 아침) - 빠른 모드
```bash
.\.claude\commands\quiz-teacher-dashboard.cmd -Mode quick
```
→ 5초 내에 핵심 분석 + HTML 보고서 생성

### 주간 보고서 (매주 금요일) - 상세 모드
```bash
.\.claude\commands\quiz-teacher-dashboard.cmd -Mode detailed
```
→ 45초 내에 전체 분석 + HTML 보고서 생성

### 약점 중심 분석
```bash
.\.claude\commands\quiz-teacher-dashboard.cmd -Focus weak
```
→ 약점 분석에 집중 + HTML 보고서 생성

### 성장률 분석
```bash
.\.claude\commands\quiz-teacher-dashboard.cmd -Focus growth
```
→ 학생 성장 추이 분석 + HTML 보고서 생성

---

## 📁 명령어 구성

```
.claude/commands/
├── quiz-teacher-dashboard.md        ← 현재 파일 (통합 명령어)
├── quiz-teacher-students.md         ← 학생 성적 조회
├── quiz-teacher-compare.md          ← 성적 비교 분석
├── quiz-teacher-analysis.md         ← 성과 분석
├── quiz-teacher-weak-points.md      ← 약점 분석
├── quiz-teacher-insights.md         ← 학습 인사이트
└── quiz-teacher-report.md           ← 성적 보고서
```

---

## 💡 사용 팁

### 매일 실행 (권장)
```bash
# 매일 아침 10시에 실행
# Windows 작업 스케줄러에서 설정
schtasks /create /tn "TeacherDashboard" /tr "pwsh .\.claude\commands\quiz-teacher-dashboard.ps1 -quick" /sc daily /st 10:00
```

### 개별 명령어만 실행
```bash
# 특정 명령어만 필요할 때
.\.claude\commands\quiz-teacher-students.cmd --sort score
.\.claude\commands\quiz-teacher-weak-points.cmd --priority high
.\.claude\commands\quiz-teacher-insights.cmd --type prediction
```

### 데이터 백업
```bash
# 분석 데이터 정기 백업
.\.claude\commands\quiz-daily.cmd  # 퀴즈 데이터 백업 (별도 명령어)
```

---

## 📝 선생님 모드 명령어 가이드

| 명령어 | 목적 | 실행 시간 | 주요 기능 |
|--------|------|----------|---------|
| **quiz-teacher-dashboard** | 🎯 **통합 대시보드** | 50초 | **모든 분석 한 번에 (Step 1~7)** |
| quiz-teacher-students | 👨‍🎓 학생 조회 | 5초 | 성적 조회, 순위 |
| quiz-teacher-compare | 📊 성적 비교 | 10초 | 학생 간 비교 분석 |
| quiz-teacher-analysis | 🔍 성과 분석 | 15초 | 카테고리, 난이도 분석 |
| quiz-teacher-weak-points | 🎯 약점 분석 | 10초 | 개선 필요 영역 |
| quiz-teacher-insights | 💡 학습 인사이트 | 15초 | 패턴, 예측, 추천 |
| quiz-teacher-report | 📄 성적 보고서 | 20초 | HTML/TXT/CSV 보고서 |
| **export-report** | 📥 **보고서 내보내기** | 5초 | **CSV/PDF 형식 변환** |

---

## 🎓 선생님 모드 활성화

선생님 모드를 사용하려면:

1. **데이터 준비**
   ```
   apps/web/src/features/gameData/students.json 생성
   ```

2. **첫 실행**
   ```bash
   .\.claude\commands\quiz-teacher-dashboard.cmd
   ```

3. **정기 실행**
   ```bash
   # 매일: 아침 10시
   # 주간: 금요일 15시
   # 월간: 말일 18시
   ```

---

## 🎯 대시보드 완성 흐름

```
대시보드 실행
    ↓
Step 1-6: 모든 분석 및 보고서 생성
    ↓
Step 7: 자동으로 CSV 내보내기
    ↓
CSV 파일 (reports/ 폴더에 저장)
    ↓
✅ 엑셀, 구글 시트 등에 즉시 임포트 가능
```

---

**최종 업데이트**: 2026-12-02  
**선생님 모드 상태**: ✅ 활성화 완료  
**선택 가능한 명령어**: 8개 (통합 1개 + 개별 7개)  
**통합 대시보드 단계**: 7단계 (분석 6단계 + 내보내기 1단계)
