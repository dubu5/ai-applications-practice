# 📊 성적 보고서 내보내기: export-report

## 🎯 목적
생성된 성적 보고서를 CSV 또는 PDF 형식으로 내보냅니다. 엑셀, 구글 시트 등에서 쉽게 활용할 수 있습니다.

---

## 📖 사용 방법

### 기본 문법
```bash
# CSV 형식으로 내보내기 (기본)
pwsh .\.claude\commands\export-report.ps1

# PDF 형식으로 내보내기
pwsh .\.claude\commands\export-report.ps1 -Format pdf

# 모든 형식으로 내보내기 (CSV + PDF)
pwsh .\.claude\commands\export-report.ps1 -Format all

# 특정 폴더에 저장
pwsh .\.claude\commands\export-report.ps1 -OutputPath "C:\MyReports"

# 커스텀 파일명
pwsh .\.claude\commands\export-report.ps1 -Filename "2026년12월_성적표"
```

### Windows 배치 래퍼
```bash
.\.claude\commands\export-report.cmd
.\.claude\commands\export-report.cmd --pdf
.\.claude\commands\export-report.cmd --all
```

---

## 📄 출력 형식

### CSV 형식
```
Rank,Name,Student_ID,Email,Total_Score,Max_Score,Accuracy,Grade,Category_History,Category_Science,Category_Geography,Category_General
1,이영희,student_003,lee.younghee@school.edu,166,168,98.8%,A,88.0%,95.0%,100.0%,100.0%
2,박민준,student_005,park.minjun@school.edu,161,168,95.8%,A,90.0%,100.0%,95.0%,95.0%
3,김철수,student_001,kim.chulsu@school.edu,159,168,94.6%,B,95.0%,95.0%,88.0%,100.0%
...
```

### PDF 형식
- 학생 순위 테이블
- 등급 분포 차트
- 카테고리별 성과 분석
- 학급 통계 요약

---

## 🔧 옵션

| 옵션 | 설명 | 예시 |
|------|------|------|
| `-Format` | 출력 형식 (csv/pdf/all) | `-Format pdf` |
| `-OutputPath` | 저장 경로 | `-OutputPath "reports"` |
| `-Filename` | 파일명 (확장자 제외) | `-Filename "grades"` |
| `-IncludeIndividual` | 개별 학생 보고서 포함 | `-IncludeIndividual` |

---

## 📊 사용 예시

### 1️⃣ 기본 사용 (CSV 생성)
```bash
.\.claude\commands\export-report.ps1
```
📁 생성 파일: `reports/export_2026-12-02.csv`

### 2️⃣ PDF로 변환
```bash
.\.claude\commands\export-report.ps1 -Format pdf
```
📁 생성 파일: `reports/export_2026-12-02.pdf`

### 3️⃣ 모든 형식 생성
```bash
.\.claude\commands\export-report.ps1 -Format all
```
📁 생성 파일:
- `reports/export_2026-12-02.csv`
- `reports/export_2026-12-02.pdf`

### 4️⃣ 커스텀 경로 및 파일명
```bash
.\.claude\commands\export-report.ps1 -OutputPath "D:\Reports" -Filename "2026-12월-최종성적"
```
📁 생성 파일: `D:\Reports/2026-12월-최종성적.csv`

### 5️⃣ 대시보드에서 자동 실행
```bash
.\.claude\commands\quiz-teacher-dashboard.ps1
```
→ 마지막 단계(Step 7)에서 자동으로 `export-report` 실행

---

## 📋 CSV 컬럼 설명

| 컬럼명 | 설명 | 예시 |
|--------|------|------|
| Rank | 학생 순위 | 1, 2, 3... |
| Name | 학생 이름 | 이영희 |
| Student_ID | 학생 ID | student_003 |
| Email | 이메일 | lee.younghee@school.edu |
| Total_Score | 총 점수 | 166 |
| Max_Score | 최대 점수 | 168 |
| Accuracy | 정답률 | 98.8% |
| Grade | 상대 등급 | A, B, C, D |
| Category_History | 역사 성과 | 88.0% |
| Category_Science | 과학 성과 | 95.0% |
| Category_Geography | 지리 성과 | 100.0% |
| Category_General | 일반 성과 | 100.0% |

---

## 🎓 선생님 모드 명령어 가이드

| 명령어 | 목적 | 주요 기능 |
|--------|------|---------|
| **quiz-teacher-dashboard** | 🎯 **통합 대시보드** | 모든 분석 한 번에 (Step 1~7) |
| **quiz-teacher-students** | 👨‍🎓 학생 조회 | 성적 조회, 순위 |
| **quiz-teacher-compare** | 📊 성적 비교 | 학생 간 비교 분석 |
| **quiz-teacher-analysis** | 🔍 성과 분석 | 카테고리, 난이도 분석 |
| **quiz-teacher-weak-points** | 🎯 약점 분석 | 개선 필요 영역 |
| **quiz-teacher-insights** | 💡 학습 인사이트 | 패턴, 예측, 추천 |
| **quiz-teacher-report** | 📄 성적 보고서 | HTML/TXT/CSV 보고서 |
| **export-report** | 📥 **내보내기** | **CSV/PDF 형식 변환** |

---

## 💡 활용 팁

### 🔄 대시보드와 함께 사용
```bash
# 대시보드 실행 → 모든 분석 + 보고서 + CSV 자동 생성
.\.claude\commands\quiz-teacher-dashboard.ps1
```

### 📊 엑셀에서 열기
1. 생성된 CSV 파일 다운로드
2. 엑셀에서 `파일 → 열기`
3. 필요에 따라 차트 생성

### 📧 이메일로 전송
```bash
# CSV 생성 후 메일에 첨부
.\.claude\commands\export-report.ps1 -Format csv
# 생성된 파일을 메일에 첨부
```

### 🔄 정기 자동화
```bash
# Windows 작업 스케줄러에 등록
schtasks /create /tn "ExportReport" /tr "pwsh .\.claude\commands\export-report.ps1 -Format all" /sc weekly /d FRI /st 15:00
```

---

## 🚀 빠른 실행

### 일일 내보내기
```bash
# 매일 아침 자동으로 CSV 생성
.\.claude\commands\export-report.ps1
```

### 주간 보고서
```bash
# 매주 금요일 PDF 생성
.\.claude\commands\export-report.ps1 -Format pdf
```

### 월간 아카이브
```bash
# 커스텀 경로에 저장
.\.claude\commands\export-report.ps1 -OutputPath "D:\Archive\2026-12" -Filename "월간성적표"
```

---

## ⚙️ 기술 사항

### 지원 형식
- **CSV**: UTF-8 인코딩, 쉼표 구분
- **PDF**: 테이블 형식 (ReportLab 또는 wkhtmltopdf)

### 데이터 출처
- `apps/web/src/features/gameData/student_data.json`

### 저장 위치
- 기본: `reports/` 폴더
- 커스텀: `-OutputPath` 옵션으로 변경

---

## 📝 최종 업데이트

**최종 업데이트**: 2026-12-02  
**상태**: ✅ 완성  
**형식**: CSV, PDF (선택)  
**자동화**: 대시보드 Step 7에 통합

---

## 🔗 관련 명령어

- `/quiz-teacher-dashboard` - 통합 대시보드
- `/quiz-teacher-report` - 성적 보고서 생성
- `/quiz-validate` - 데이터 검증
