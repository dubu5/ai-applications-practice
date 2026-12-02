# ✅ 퀴즈 정답 검증: quiz-check

## 🎯 목적
모든 문제의 정답 정확성을 검증하여 **오류, 중복, 모호성**을 찾아냅니다.

---

## 📖 사용 방법

### 기본 문법
```bash
# 전체 문제 검증
pwsh .\.claude\commands\quiz-check.ps1

# 특정 범위만 검증
pwsh .\.claude\commands\quiz-check.ps1 -start 1 -end 10

# 특정 카테고리만 검증
pwsh .\.claude\commands\quiz-check.ps1 -category history

# 모든 항목 상세 검증 (엄격 모드)
pwsh .\.claude\commands\quiz-check.ps1 -strict
```

### Windows 배치 래퍼
```bash
# 전체 검증
.\.claude\commands\quiz-check.cmd

# 범위 검증
.\.claude\commands\quiz-check.cmd --start 1 --end 10

# 카테고리 검증
.\.claude\commands\quiz-check.cmd --category science
```

---

## 🔍 검증 항목

### 1️⃣ 기본 구조 검증
- ✅ 필수 필드 존재 여부 (id, question, choices, answerIndex, explanation)
- ✅ 선택지가 정확히 4개인지
- ✅ answerIndex가 0-3 범위인지
- ✅ 각 필드의 데이터 타입 확인

### 2️⃣ 정답 정확성 검증
- ✅ answerIndex가 실제 정답을 가리키는지
- ✅ 선택지에 중복이 없는지
- ✅ 정답이 명확한지 (다중 정답 여부)
- ✅ 선택지 길이가 적절한지 (너무 짧거나 길지 않은지)

### 3️⃣ 문제 품질 검증
- ✅ 최상급 표현에 기준이 명시되어 있는지
- ✅ 시간/시점이 명확한지
- ✅ 범위(지역, 분야)가 한정되어 있는지
- ✅ 설명이 정답을 뒷받침하는지

### 4️⃣ 중복 및 오류 검증
- ✅ 중복된 문제 ID
- ✅ 동일한 질문 (유사도 검사)
- ✅ 비속어 또는 부적절한 표현
- ✅ 오타 및 문법 오류

### 5️⃣ 메타데이터 검증
- ✅ 카테고리 유효성 (history, science, geography, general)
- ✅ 난이도 유효성 (easy, medium, hard)
- ✅ 출처 필드 채워짐 여부

---

## 📊 출력 예시

### 성공 보고서
```
✅ 퀴즈 정답 검증 완료
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📋 검증 범위: 1 ~ 40번 (40개 문제)

🔍 검증 결과:
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

✅ 기본 구조: 40/40 통과
✅ 정답 정확성: 40/40 통과
✅ 문제 품질: 39/40 통과 (1건 경고)
✅ 중복 및 오류: 40/40 통과
✅ 메타데이터: 40/40 통과

⚠️  발견된 문제:
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

[15] general_015
⚠️  경고: 최상급 표현에 기준이 명시되지 않음
질문: "세계에서 가장 많이 사용되는 언어는?"
제안: "세계에서 가장 많이 사용되는 언어는? (모국어 기준)"

📈 통계:
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
✅ 총 통과: 40개
⚠️  경고: 1개 (1건 수정 권장)
❌ 오류: 0개

결론: 대체로 양호 (1개 경고 처리 권장)
```

### 오류 발견 시
```
❌ 퀴즈 정답 검증 실패

[8] history_008
❌ 오류: 정답이 명확하지 않음
질문: "조선 초기 주요 인물은?"
문제: 여러 정답 가능 (세종, 태종, 정도전 모두 가능)
해결책: 문제를 명확하게 수정 필요

[25] science_025
❌ 오류: 선택지 중복
선택지: ["DNA", "DNA", "RNA", "단백질"]
해결책: 중복된 선택지 제거 필요
```

---

## ✅ 검증 체크리스트

스크립트 실행 전 확인:

- [ ] questions.json 파일이 존재하는가?
- [ ] JSON 형식이 올바른가?
- [ ] 모든 문제에 필수 필드가 있는가?

---

## 🎯 출력 옵션

### 1. 요약 모드 (기본)
```bash
.\.claude\commands\quiz-check.cmd
```
발견된 문제만 표시

### 2. 상세 모드
```bash
.\.claude\commands\quiz-check.cmd --verbose
```
모든 검증 항목의 세부 결과 표시

### 3. 엄격 모드
```bash
.\.claude\commands\quiz-check.cmd --strict
```
경고도 오류로 취급

### 4. JSON 출력
```bash
.\.claude\commands\quiz-check.cmd --json > report.json
```
머신 리더블 형식으로 출력

---

## 📝 자주 묻는 질문

**Q: "최상급 표현에 기준이 명시되지 않음" 경고가 계속 나옵니다.**
```
A: 질문에 측정 기준을 추가하세요.
❌ "세계에서 가장 큰 나라는?"
✅ "세계에서 가장 큰 나라는? (면적 기준)"
```

**Q: 경고는 무시해도 되나요?**
```
A: 경고는 선택사항이지만 권장 사항입니다.
경고를 무시하면 플레이어가 혼동할 수 있습니다.
```

**Q: 검증을 통과했는데 여전히 문제가 있나요?**
```
A: 검증 도구는 기술적 오류를 찾습니다.
사실 검증은 별도로 필요합니다.
```

---

## 🔧 기술 세부사항

### 검증 엔진
- JSON Schema 기반 구조 검증
- Levenshtein 거리로 유사 문제 감지
- 정규표현식으로 패턴 검사
- 사전 기반 오타 감지

### 성능
- 40개 문제: < 1초
- 100개 문제: < 2초
- 1000개 문제: < 10초

---

## 🚀 빠른 실행

### 모든 문제 검증
```bash
.\.claude\commands\quiz-check.cmd
```

### 카테고리별 검증
```bash
.\.claude\commands\quiz-check.cmd --category history
.\.claude\commands\quiz-check.cmd --category science
.\.claude\commands\quiz-check.cmd --category geography
.\.claude\commands\quiz-check.cmd --category general
```

### 엄격한 검증 (배포 전)
```bash
.\.claude\commands\quiz-check.cmd --strict
```

---

**최종 업데이트**: 2026-12-02
