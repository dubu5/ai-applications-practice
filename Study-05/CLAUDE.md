# CLAUDE.md

이 파일은 Claude Code가 이 프로젝트에서 작업할 때 참고하는 안내입니다.

## 프로젝트 개요

- 인공지능활용실습 14장 "AI 에이전트로 소프트웨어 개발 자동화하기" 실습 폴더 (Study-05)
- 서브에이전트 5명으로 개발팀을 구성해 앱을 만든다
  - **AI 공감 다이어리**: 한 줄 일기를 쓰면 AI가 감정을 분석하고 공감 메시지를 줌 (결과물: `index.html`)
  - **PDF 요약 AI**: PDF를 올리면 텍스트를 추출해 요약 (결과물: `index_pdf.html`, PRD: `PRD_PDF_Summary_App.md`)

## 서브에이전트 (`.claude/agents/`)

모두 프로젝트 범위, 모델 sonnet, 모든 도구 허용.

| 에이전트 | 역할 | 색상 |
|---|---|---|
| product-manager-prd | PRD 작성, 일정 관리 | red |
| backend-architect | 서버/API/외부 서비스 통합 | blue |
| frontend-developer | UI 설계 및 구현 | green |
| qa-engineer | 테스트, 코드 리뷰, 버그 수정 | yellow |
| ai-integration-specialist | OpenRouter 기반 LLM 연동 | purple |

## 규칙

- 모든 응답과 설명은 한국어로 작성한다.
- API 키(`OPENROUTER_API_KEY`)는 `.env` 파일에서만 읽는다. 코드, 로그, 문서에 키 값을 쓰지 않는다.
- `.env`는 `.gitignore`에 포함되어야 한다. 커밋하지 않는다.
- 사용 모델: OpenRouter의 `nvidia/nemotron-3-ultra-550b-a55b:free` (폴백 `openrouter/free`). 모델 ID는 사용 전에 현재 목록에서 확인한다.
- 큰 작업 전에는 현재 상태를 `.backups/`에 백업한다.
