# VibeCoding 프로젝트 모음

인공지능활용실습 과정을 따라 단계별로 만든 프로젝트 모음입니다.

## 프로젝트 구조

```
VibeCoding/
├── Study-01/          # 손글씨 숫자 인식 (Desktop & Web)
├── Study-02/          # 할 일 관리 앱 (TODO App)
├── Study-03/          # 상식 퀴즈 게임 (React + Node.js)
├── Study-04/          # 냉장고 재료 인식 & 레시피 추천 (Streamlit + OpenRouter)
├── Study-05/          # 에이전트 팀으로 만든 AI 공감 다이어리 / PDF 요약 AI
└── Study-06/          # MCP 연동 (노션, Context7, Playwright, GitHub) + 쇼핑 리스트 앱
```

---

## Study-01: 손글씨 숫자 인식 앱

AI가 손글씨로 그린 숫자(0-9)를 인식하는 애플리케이션

### 개요
- 모델: CNN (Convolutional Neural Network) - MNIST 훈련
- 정확도: ~98-99%
- 버전: 2가지 (Desktop + Web)

### 주요 기능
| 버전 | 기술 스택 | 특징 |
|------|---------|------|
| Desktop | Python + Tkinter | GUI 기반, 로컬 실행 |
| Web | Flask + Canvas API | 브라우저 기반, 모바일 지원 |

### 실행
```bash
# Desktop
cd Study-01/desktop_version
python digit_recognition.py

# Web
cd Study-01/web_version/backend
python app.py  # http://localhost:5000
```

---

## Study-02: 할 일 관리 앱

브라우저에서 바로 쓰는 가벼운 TODO 앱 (외부 라이브러리 없는 순수 HTML·CSS·JavaScript)

### 개요
- 목적: 효율적인 작업 관리
- 구조: 클라이언트 기반 앱 (데이터는 localStorage에 저장)

### 주요 기능
- 할 일 추가/삭제, 자동 저장
- 카테고리 필터
- 진행률 추적
- 다크 모드
- 모바일 최적화, 키보드 단축키

### 폴더
- `todo-app/` — 메인 애플리케이션
- `web_version/` — 웹 기반 버전

---

## Study-03: 상식 퀴즈 게임

41개 문제로 구성된 서버 기반 상식 퀴즈 게임

### 개요
- 기술 스택: React (프론트) + Node.js/Hono (백엔드)
- 데이터베이스: SQLite
- 문제: 41개 (역사, 과학, 지리, 일반)

### 주요 기능
| 기능 | 설명 |
|------|------|
| 정답 판정 | 서버에서 계산 (부정행위 방지) |
| 순위표 | 점수/시간/등록순으로 정렬 |
| 카테고리별 점수 | 각 분야별 성과 추적 |
| 세션 저장 | 새로고침 후 복구 가능 |

### 실행
```bash
# 1. 의존성 설치
npm install

# 2. DB 초기화
npm run seed

# 3. 개발 서버 실행 (2개 터미널)
npm run dev:server    # http://localhost:3000
npm run dev:web       # http://localhost:5173
```

### 커스텀 명령어 (`Study-03/.claude/commands/`)
| 구분 | 명령어 | 설명 |
|---|---|---|
| 문제 관리 | `/quiz-add` | 카테고리·난이도를 지정하면 새 문제 자동 생성 및 추가 |
| | `/quiz-validate` | '가장', '최초' 같은 모호한 최상급 표현 검사 |
| | `/quiz-check` | 정답 정확성, 중복, 모호성 검증 |
| | `/quiz-range` | 특정 범위 문제의 난이도·정답 분포 분석 |
| | `/quiz-daily` | 구조 분석 → 품질 검증 → 중복 제거 → 백업 일괄 실행 |
| 게임 통계 | `/quiz-stats` | 플레이어 통계와 성능 지표 분석 |
| | `/quiz-leaderboard` | 순위표 조회·관리 |
| 교사 대시보드 | `/quiz-teacher-students` | 학생 성적 현황과 개별 상세 |
| | `/quiz-teacher-analysis` | 카테고리·난이도별 심층 분석 |
| | `/quiz-teacher-compare` | 여러 학생 성적 비교 |
| | `/quiz-teacher-weak-points` | 학생의 약점 영역 파악 |
| | `/quiz-teacher-insights` | 학습 패턴 분석과 교수 전략 |
| | `/quiz-teacher-report` | 종합 성적 보고서 생성 |
| | `/quiz-teacher-dashboard` | 교사용 명령어를 한 번에 통합 실행 |
| | `/export-report` | 보고서를 CSV 또는 PDF로 내보내기 |

### 점수 계산
- 기본: 정답 시 10점 × 난이도 계수
- 난이도: easy(10) / medium(12) / hard(15)
- 최대 총점: 400점

### 부정행위 방지
정답 미노출 | 서버 점수 계산 | 중복 제출 방지 | Rate Limiting | 닉네임 검증

---

## Study-04: 냉장고 재료 인식 & 레시피 추천

냉장고 사진을 올리면 AI가 재료를 인식하고, 그 재료로 만들 수 있는 레시피를 추천하는 웹앱

### 개요
- 기술 스택: Python + Streamlit, OpenRouter(무료 비전 모델)
- 단계: 1단계 이미지 인식 → 2단계 레시피 추천 → 3단계 회원가입/로그인(argon2 해시), 프로필(소개글·요리 선호도), 레시피 저장·삭제, 평점·리뷰 (`app.py`에 핵심 기능만 구현, 데이터는 `data/*.json`. 요리 이력·즐겨찾기 토글 등은 미구현, `PRD_step3.md`의 후속 과제 참고)
- 문서: `PRD_step1~3.md`, `RUN_GUIDE.md`, `API-TEST-REPORT.md`, `IMAGE-RECOGNITION-FINDINGS.md`

### 서브에이전트 (`Study-04/.claude/agents/`)
| 에이전트 | 역할 |
|---|---|
| code-bug-analyzer | 코드 버그 분석 |
| performance-optimizer | 성능 최적화 |
| ux-design-advisor | UX 분석 (결과: `UX_ANALYSIS_REPORT.md`) |

### 실행
```bash
cd Study-04
pip install -r requirements.txt
# .env 에 OPENROUTER_API_KEY 설정 (커밋 금지)
streamlit run app.py
```

---

## Study-05: 에이전트 팀으로 만든 두 개의 웹앱

서브에이전트 5명(PM, 백엔드, 프런트엔드, QA, AI 통합)이 역할을 나눠 개발

| 앱 | 설명 | 실행 |
|---|---|---|
| AI 공감 다이어리 | 한 줄 일기 → 감정 분석 + 공감 메시지 | `Study-05/start.bat` (8765) |
| PDF 요약 AI | PDF 업로드 → 간단/일반/상세 요약 | `Study-05/start_pdf.bat` (8766) |

- 브라우저 ↔ 로컬 Python 서버 ↔ OpenRouter 구조로 API 키는 서버(`.env`)에만 존재
- PDF 텍스트는 브라우저(PDF.js)에서 추출하고 PDF 파일 자체는 전송하지 않음
- 자세한 내용: [Study-05/README.md](Study-05/README.md)

---

## Study-06: MCP 연동

노션·Sequential Thinking·Context7·Playwright·GitHub MCP를 연결해 보고, 쇼핑 리스트 앱을 Playwright로 자동 테스트한 뒤 GitHub MCP로 업로드

- 결과물: `Study-06/shopping-list.html` (저장소: [dubu5/shopping-list-app](https://github.com/dubu5/shopping-list-app))
- 자세한 내용: [Study-06/README.md](Study-06/README.md)

---

## 빠른 링크

### Study-01
- [상세 README](Study-01/README.md)
- Desktop 버전: `Study-01/desktop_version/CLAUDE.md`
- Web 버전: `Study-01/web_version/CLAUDE.md`

### Study-02
- PRD 문서: `Study-02/할 일 관리 앱 PRD.md`

### Study-03
- [상세 README](Study-03/README.md)
- API 명세 및 스키마 참고
- 테스트: `npm run test:integration`

### Study-04
- [실행 가이드](Study-04/RUN_GUIDE.md), [UX 분석 보고서](Study-04/UX_ANALYSIS_REPORT.md)

### Study-05
- [상세 README](Study-05/README.md), [PDF 요약 PRD](Study-05/PRD_PDF_Summary_App.md)

### Study-06
- [상세 README](Study-06/README.md)

---

## 개발 팁

### 전역 명령어 (각 프로젝트마다 다를 수 있음)
```bash
npm install      # 의존성 설치
npm run dev      # 개발 서버 실행
npm run build    # 빌드
npm run test     # 테스트
```

### 각 프로젝트의 상세한 내용은 개별 README를 참고하세요.

---

**Last Updated**: 2026-12-06
