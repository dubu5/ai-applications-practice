# Study-05 · AI 에이전트 팀으로 만든 두 개의 웹앱

인공지능활용실습 14장 "AI 에이전트로 소프트웨어 개발 자동화하기" 실습 결과물입니다.
서브에이전트 5명(PM, 백엔드, 프런트엔드, QA, AI 통합)이 역할을 나눠 두 앱을 만들었습니다.

| 앱 | 설명 | 실행 | 주소 |
|---|---|---|---|
| AI 공감 다이어리 | 한 줄 일기를 쓰면 AI가 감정을 분석하고 공감 메시지를 줌 | `start.bat` | http://localhost:8765 |
| PDF 요약 AI | PDF를 올리면 간단/일반/상세로 요약 | `start_pdf.bat` | http://localhost:8766 |

두 앱은 서로 독립적이라 동시에 실행해도 됩니다.

## 준비

1. Python 3 설치 (표준 라이브러리만 사용, 추가 설치 없음)
2. 이 폴더에 `.env` 파일을 만들고 OpenRouter 키를 넣습니다. `.env`는 커밋되지 않습니다.
   ```
   OPENROUTER_API_KEY=여기에_키
   ```
3. `start.bat` 또는 `start_pdf.bat`을 더블클릭하면 서버가 켜지고 브라우저가 열립니다.
   - HTML 파일을 직접 열면(`file://`) 동작하지 않습니다. 반드시 위 주소로 접속하세요.
   - 종료는 서버 창에서 `Ctrl+C`.

## 구조

```
브라우저 (index*.html)  ->  로컬 Python 서버 (127.0.0.1)  ->  OpenRouter
```

- API 키는 서버만 읽습니다. 브라우저 코드에는 키도 OpenRouter 주소도 없습니다.
- 모델: `nvidia/nemotron-3-ultra-550b-a55b:free`, 실패 시 `openrouter/free`로 폴백
- 무료 모델이라 요청 한도(429)가 있습니다. 한도에 걸리면 안내만 하고 자동 재시도는 하지 않습니다.

## PDF 요약 AI

- PDF 텍스트는 **브라우저에서** PDF.js(3.11.174, CDN)로 추출합니다. PDF 파일 자체는 서버로 전송되지 않습니다.
- 한 번 요약에 모델 호출 1회가 기본입니다. 서버는 앞 30,000자까지만 요약합니다.
- 제한: 20MB, 100쪽, 추출 글자 300,000자. 스캔본(이미지 PDF)과 암호 PDF는 안내 문구만 표시합니다.
- 요약 방식: 간단(3~5문장) / 일반(개요 + 포인트) / 상세(섹션별 정리). 요약은 최대 100초까지 걸릴 수 있습니다.
- 결과는 `## ` 제목과 `- ` 항목만 해석하고 `textContent`로 그려서 XSS를 막습니다.
- 응답이 길이 제한으로 끊기면 화면에 안내가 뜹니다.
- 보안: 127.0.0.1에만 바인딩, 허용된 Host/Origin만 처리, 정적 파일은 화이트리스트, 문서 속 지시문은 따르지 않도록 프롬프트 방어.

### 파일

| 파일 | 역할 |
|---|---|
| `index_pdf.html` | 화면 (업로드, 방식 선택, 결과) |
| `pdf_extract.js` | PDF.js 텍스트 추출 |
| `server_pdf.py` | 정적 파일 + `/api/health`, `/api/summarize` |
| `summarizer.py` | 프롬프트, OpenRouter 호출, 폴백, 응답 정리 |
| `start_pdf.bat` | 실행 스크립트 |
| `PRD_PDF_Summary_App.md` | 요구사항과 QA 체크리스트 |

## AI 공감 다이어리

- `index.html` (화면, 일기는 브라우저 localStorage에 저장), `server.py`, `start.bat`
- 감정 분석(기쁨/슬픔 등과 강도)과 공감 메시지를 한 번의 호출로 받습니다.

## 에이전트 팀 (`.claude/agents/`)

`product-manager-prd`, `backend-architect`, `frontend-developer`, `qa-engineer`, `ai-integration-specialist` (모두 sonnet).
자세한 역할은 `CLAUDE.md` 참고.

## 알려진 한계

- 글꼴이 PDF에 포함되지 않은 한글 PDF는 글자가 깨질 수 있습니다.
- 상세 모드는 긴 문서에서 응답이 끊길 수 있습니다(끊기면 안내 표시).
- PDF.js를 CDN에서 불러오므로 인터넷 연결이 필요하고, 무결성 검증(SRI)은 없습니다.
