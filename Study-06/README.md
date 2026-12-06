# Study-06 · MCP 연동 실습 (15~16장)

## 15장: MCP 연동하기
- 노션 MCP(원격): `claude mcp add --transport http notion https://mcp.notion.com/mcp` 후 `/mcp`에서 인증
- 클로드 코드 업데이트를 검색·요약해 노션에 자동 저장
- Sequential Thinking MCP(로컬)로 일반 추론과 순차 추론 결과를 노션에서 비교

## 16장: MCP를 활용한 완전 자동화 개발 환경
- Context7 MCP: 최신 문서를 참조
- Playwright MCP: 브라우저를 자동 조작해 UI 테스트
- GitHub MCP: 저장소 생성과 업로드 자동화

## 결과물: 쇼핑 리스트 앱
- `shopping-list.html` 브라우저에서 바로 열면 실행 (항목 추가/삭제/체크, localStorage 저장)
- Playwright MCP로 추가·체크·해제·삭제·새로고침 유지까지 자동 테스트 (`screenshots/`)
- GitHub 저장소: https://github.com/dubu5/shopping-list-app

## 주의
- GitHub 토큰, Context7 키는 `.env`에만 두고 커밋하지 않습니다.
