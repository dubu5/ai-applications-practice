# 냉장고 재료 인식 웹 애플리케이션 - 1단계 PRD
## 이미지 인식 및 재료 분석

**작성일**: 2026-12-06  
**상태**: PRD Draft  
**담당**: AI 비전 처리

---

## 📋 개요

**목표**: 사용자가 업로드한 냉장고 사진에서 재료를 자동으로 인식하고 목록화하기

**핵심 기능**: 
- 이미지 업로드 인터페이스
- OpenRouter Nemotron VL 모델을 통한 이미지 분석
- 인식된 재료 목록 추출 및 정규화

---

## 🎯 기능 요구사항

### 1.1 이미지 입력
- **파일 형식**: PNG, JPG, JPEG, WebP
- **파일 크기 제한**: 최대 20MB
- **이미지 해상도**: 최소 320x240px, 최대 4096x4096px
- **전송 방식**: Base64 인코딩 (data: URI 형식)

### 1.2 이미지 전처리
```
입력 이미지 → Base64 인코딩 → data:image/format;base64,...
```

**처리 단계**:
1. 이미지 크기 검증
2. 형식 변환 (필요 시 PNG로 통일)
3. Base64 인코딩
4. 메모리 최적화 (필요 시 압축)

### 1.3 이미지 분석 (Nemotron VL)

**API 호출**:
```json
{
  "model": "google/gemma-4-31b-it:free",
  "messages": [
    {
      "role": "user",
      "content": [
        {
          "type": "text",
          "text": "냉장고 내부 사진입니다. 보이는 모든 재료와 식품을 상세하게 나열해주세요. 각 항목을 다음 형식으로 작성해주세요:\n- 재료명: [구체적 이름]\n- 상태: [신선/상함/알 수 없음]\n- 수량: [대략의 수량 또는 개/봉지 등]\n- 위치: [냉장고 내 위치]\n\n모든 보이는 항목을 빠짐없이 작성해주세요."
        },
        {
          "type": "image_url",
          "image_url": {
            "url": "data:image/png;base64,..."
          }
        }
      ]
    }
  ],
  "temperature": 0.5,
  "max_tokens": 2000
}
```

**파라미터 명세**:
| 파라미터 | 값 | 설명 |
|---------|-----|------|
| `model` | `google/gemma-4-31b-it:free` | 비전 언어 모델 (폴백: openrouter/free) |
| `temperature` | 0.5 | 낮은 값 = 더 정확한 분석 |
| `max_tokens` | 2000 이상 | 충분한 응답 길이 |
| `timeout` | 60초 | API 타임아웃 |
| `retry_logic` | 429 오류 시 | 5초 대기 후 최대 3회 재시도, 그 후 폴백 모델 사용 |

### 1.4 응답 파싱

**출력 형식**:
```
응답 텍스트 → 정규식 파싱 → JSON 구조화
```

**추출 항목**:
```json
{
  "ingredients": [
    {
      "name": "계란",
      "condition": "신선",
      "quantity": "10개",
      "location": "냉장고 중단",
      "confidence": 0.95
    },
    {
      "name": "우유",
      "condition": "신선",
      "quantity": "1L",
      "location": "냉장고 문",
      "confidence": 0.98
    }
  ],
  "total_items": 15,
  "analysis_quality": "high|medium|low",
  "timestamp": "2026-12-06T13:30:00Z"
}
```

**필드 설명**:
- `name`: 재료의 표준화된 이름
- `condition`: 신선도 상태 (신선/상함/불명확)
- `quantity`: 대략의 수량
- `location`: 냉장고 내 위치 (참고용)
- `confidence`: 인식 신뢰도 (0.0~1.0)

### 1.5 에러 처리

| 상황 | 처리 방법 |
|------|---------|
| 파일 형식 오류 | 지원 형식만 허용 (PNG, JPG, JPEG, WebP) |
| 파일 크기 초과 | 20MB 제한 안내 및 거부 |
| Base64 인코딩 실패 | 재시도 로직 (최대 3회) |
| API 타임아웃 | 5초 대기 후 재시도 (최대 3회) |
| API 429 오류 | **5초 대기 후 자동 재시도 (최대 3회), 그 후 openrouter/free 폴백** |
| 모델 404 오류 | 폴백 모델 (openrouter/free) 자동 전환 |
| 빈 응답 | 이미지 품질 저하 알림 |

---

## 🏗️ 기술 아키텍처

### 1.6 프론트엔드

**프레임워크**: React / Vue.js / Vanilla JS

**컴포넌트**:
```
┌─ ImageUploadForm
│  ├─ FileInput (drag & drop 지원)
│  ├─ PreviewImage
│  └─ UploadButton
│
└─ IngredientsList
   ├─ IngredientItem
   │  ├─ Name
   │  ├─ Condition (상태 배지)
   │  ├─ Quantity
   │  └─ Actions (수정/삭제)
   └─ LoadingSpinner
```

**상태 관리**:
- 이미지 파일 선택 상태
- 로딩 중 표시
- 인식 결과 저장
- 에러 메시지 관리

### 1.7 백엔드

**프레임워크**: Node.js (Express) / Python (Flask)

**엔드포인트**:
```
POST /api/v1/analyze-image
├─ Request: FormData (image file)
├─ Response: JSON (ingredients list)
└─ Time: 5-10초
```

**처리 흐름**:
```
1. 파일 수신 및 검증
2. Base64 인코딩
3. OpenRouter API 호출
4. 응답 파싱 및 구조화
5. JSON 반환
```

### 1.8 데이터 흐름

```
사용자
  ↓
업로드 (이미지)
  ↓
프론트엔드 검증
  ↓
Backend: 파일 처리 → Base64 인코딩
  ↓
OpenRouter API (Nemotron VL)
  ↓
응답 파싱 & 구조화
  ↓
프론트엔드 표시
  ↓
사용자 확인/수정
```

---

## 📊 API 명세

### 1.9 OpenRouter API 연동

**엔드포인트**: `https://openrouter.ai/api/v1/chat/completions`

**요청 헤더**:
```
Authorization: Bearer {OPENROUTER_API_KEY}
Content-Type: application/json
HTTP-Referer: {YOUR_APP_URL}
X-Title: Refrigerator-Recipe-Assistant
```

**성능 요구사항**:
- 응답 시간: 4-6초 (Nemotron VL)
- 토큰 소비: ~1500-2000 tokens/분석
- 동시 요청: 최대 3개 (무료 계정 제한)

---

## 🎨 UI/UX 고려사항

### 1.10 사용자 인터페이스

**단계별 화면**:
1. **업로드 화면**
   - Drag & drop 영역
   - 파일 선택 버튼
   - 이미지 미리보기
   - 업로드 진행도

2. **분석 중 화면**
   - 로딩 스피너
   - "AI가 재료를 인식 중입니다..."
   - 취소 버튼

3. **결과 화면**
   - 인식된 재료 목록 (테이블 또는 카드)
   - 수정 가능한 항목들
   - "다시 분석" 버튼
   - "다음 단계로" 버튼

### 1.11 접근성
- 키보드 네비게이션 지원
- 스크린 리더 호환성
- 충분한 색상 대비
- 반응형 디자인 (모바일 친화적)

---

## 🔄 테스트 계획

### 1.12 테스트 항목

**기능 테스트**:
- [ ] 다양한 이미지 형식 지원 확인
- [ ] Base64 인코딩 정확성
- [ ] API 응답 파싱 검증
- [ ] 재료 추출 정확도 (5개 테스트 이미지)

**성능 테스트**:
- [ ] 평균 응답시간 측정 (목표: <6초)
- [ ] 메모리 사용량 (목표: <100MB)
- [ ] 대용량 파일 처리

**에러 처리 테스트**:
- [ ] 타임아웃 시나리오
- [ ] 429 rate limit 시나리오
- [ ] 잘못된 파일 형식
- [ ] 빈 냉장고 사진

**통합 테스트**:
- [ ] 프론트엔드 ↔ 백엔드 통신
- [ ] 백엔드 ↔ OpenRouter API 통신

---

## 📈 성능 요구사항

| 항목 | 목표 | 한계 |
|------|------|------|
| 응답 시간 | <6초 | <10초 |
| 메모리 사용 | <50MB | <200MB |
| 동시 사용자 | 10 | 50 |
| 월 API 비용 | <$10 | <$50 |

---

## 🚀 개발 일정

| 마일스톤 | 작업 | 예상 시간 |
|---------|------|----------|
| Phase 1 | UI 설계 및 프로토타입 | 2일 |
| Phase 2 | 백엔드 API 구현 | 3일 |
| Phase 3 | OpenRouter 연동 | 2일 |
| Phase 4 | 테스트 및 최적화 | 2일 |

**총 예상 개발 기간**: 1주일

---

## 📝 참고사항

- OpenRouter API의 무료 티어 제한 고려
- 대량 사용 시 프리미엄 모델 전환 검토
- 사용자 프라이버시: 이미지는 임시 저장 후 삭제
- API 키 보안: 환경 변수로 관리

---

**다음 단계**: PRD_step2.md (레시피 생성)
