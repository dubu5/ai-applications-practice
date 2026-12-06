# 냉장고 재료 인식 웹 애플리케이션 - 2단계 PRD
## 레시피 생성 및 추천

**작성일**: 2026-12-06  
**상태**: PRD Draft  
**담당**: AI 텍스트 처리

---

## 📋 개요

**목표**: 1단계에서 인식된 재료를 기반으로 사용자 맞춤형 레시피 추천

**핵심 기능**:
- 재료 입력 최적화
- 사용자 선호도 반영
- Nemotron 텍스트 모델을 통한 레시피 생성
- 다양한 요리 추천

---

## 🎯 기능 요구사항

### 2.1 입력 데이터

**1단계에서 받는 데이터**:
```json
{
  "ingredients": [
    {
      "name": "계란",
      "quantity": "10개",
      "condition": "신선",
      "confidence": 0.95
    },
    {
      "name": "우유",
      "quantity": "1L",
      "condition": "신선",
      "confidence": 0.98
    },
    {
      "name": "양파",
      "quantity": "2개",
      "condition": "신선",
      "confidence": 0.85
    }
  ]
}
```

### 2.2 사용자 선호도 수집

**선택사항** (선택형):
- 요리 타입: 한식/양식/중식/일식/베트남식/기타
- 난이도: 초급/중급/고급
- 조리 시간: 10분/30분/60분/제한 없음
- 알레르기: 견과류/해산물/유제품 등
- 식단: 일반/채식/고기 선호
- 인원: 1인/2-3인/4인 이상

**전송 형식**:
```json
{
  "preferences": {
    "cuisine_type": "한식",
    "difficulty": "중급",
    "cooking_time": "30분",
    "allergies": ["해산물"],
    "diet_type": "일반",
    "servings": "2-3인"
  }
}
```

### 2.3 레시피 생성 (Nemotron)

**API 호출**:
```json
{
  "model": "nvidia/nemotron-3-ultra-550b-a55b:free",
  "messages": [
    {
      "role": "user",
      "content": "다음 재료를 가지고 있습니다:\n- 계란 (10개)\n- 우유 (1L)\n- 양파 (2개)\n\n선호도:\n- 요리 타입: 한식\n- 난이도: 중급\n- 조리 시간: 30분 이내\n\n위 재료와 선호도를 고려하여 2-3인분의 맛있는 한식 요리 3가지를 추천해주세요.\n각 레시피는 다음 형식으로 작성해주세요:\n\n# 레시피 1: [요리명]\n## 재료\n- [재료1]: [수량]\n- [재료2]: [수량]\n\n## 조리 방법\n1. [단계 1]\n2. [단계 2]\n...\n\n## 소요 시간\n약 [X]분\n\n## 팁\n[조리 팁 또는 변형 방법]\n\n---\n\n3가지 모두 위 형식으로 상세하게 작성해주세요."
    }
  ],
  "temperature": 0.7,
  "max_tokens": 2500
}
```

**파라미터 명세**:
| 파라미터 | 값 | 설명 |
|---------|-----|------|
| `model` | `nvidia/nemotron-3-ultra-550b-a55b:free` | 텍스트 생성 모델 |
| `temperature` | 0.7 | 창의적이지만 일관성 있는 응답 |
| `max_tokens` | 2500 | 3개 레시피 충분한 길이 |
| `timeout` | 60초 | API 타임아웃 |

### 2.4 응답 파싱

**출력 형식**:
```
응답 텍스트 → 정규식 파싱 (레시피 단위) → JSON 구조화
```

**추출 항목**:
```json
{
  "recipes": [
    {
      "id": "recipe_001",
      "name": "계란 우동",
      "description": "부드러운 계란과 쫄깃한 우동의 조화",
      "difficulty": "중급",
      "cooking_time_minutes": 25,
      "servings": "2-3인",
      "ingredients": [
        {
          "name": "계란",
          "quantity": "3개"
        },
        {
          "name": "우유",
          "quantity": "200ml"
        },
        {
          "name": "양파",
          "quantity": "1/2개"
        }
      ],
      "steps": [
        "냄비에 물을 끓입니다",
        "우동을 삶습니다",
        "...",
        "접시에 담아 완성합니다"
      ],
      "tips": ["계란은 약한 불에서 천천히 익혀야 합니다"],
      "tags": ["한식", "계란 요리", "빠른 요리"],
      "rating": null,
      "is_favorite": false
    },
    {
      "id": "recipe_002",
      "name": "계란말이",
      "description": "...",
      "..."
    },
    {
      "id": "recipe_003",
      "name": "계란 계란국",
      "description": "...",
      "..."
    }
  ],
  "total_recipes": 3,
  "generation_time_seconds": 3.5
}
```

**필드 설명**:
- `id`: 레시피 고유 ID
- `name`: 요리명
- `difficulty`: 조리 난이도
- `cooking_time_minutes`: 소요 시간 (분)
- `servings`: 제공 인원
- `ingredients`: 필요한 재료 목록
- `steps`: 단계별 조리 방법
- `tips`: 조리 팁 또는 변형 방법
- `tags`: 레시피 태그 (검색/필터링용)
- `rating`: 사용자 평점 (1단계에서는 null)
- `is_favorite`: 즐겨찾기 여부 (3단계 연동)

### 2.5 레시피 필터링 및 정렬

**정렬 옵션**:
- 조리 시간 (빠른 순)
- 난이도 (낮은 순)
- 추천도 (높은 순)
- 인기도 (평점 높은 순)

**필터링 조건**:
- 난이도 범위
- 조리 시간 범위
- 알레르기 제외
- 식단 타입 필터

### 2.6 에러 처리

| 상황 | 처리 방법 |
|------|---------|
| 재료 부족 | "더 많은 재료로 더 많은 레시피 추천 가능" 안내 |
| API 타임아웃 | 사용자 알림 및 재시도 버튼 |
| API 429 오류 | 대기 후 자동 재시도 (exponential backoff) |
| 빈 응답 | 기본 레시피 템플릿 제시 |
| 파싱 실패 | 사용자에게 원본 텍스트 표시 및 수정 옵션 |

---

## 🏗️ 기술 아키텍처

### 2.7 프론트엔드

**프레임워크**: React / Vue.js

**컴포넌트**:
```
┌─ RecipePreferenceForm
│  ├─ CuisineTypeSelect
│  ├─ DifficultySelect
│  ├─ CookingTimeSelect
│  ├─ AllergyCheckbox (다중)
│  ├─ DietTypeSelect
│  └─ ServingsSelect
│
├─ RecipeGenerationButton
│
└─ RecipeDisplay
   ├─ RecipeCard (×3)
   │  ├─ RecipeName
   │  ├─ Difficulty Badge
   │  ├─ CookingTime
   │  ├─ Ingredients List
   │  ├─ Steps (Accordion)
   │  ├─ Tips
   │  └─ Actions (저장/공유/평가)
   │
   ├─ SortOptions
   └─ FilterOptions
```

**상태 관리**:
- 사용자 선호도
- 로딩 상태
- 생성된 레시피 목록
- 선택된 레시피
- 에러 메시지

### 2.8 백엔드

**엔드포인트**:
```
POST /api/v1/generate-recipes
├─ Request: JSON (ingredients + preferences)
├─ Response: JSON (recipes list)
└─ Time: 3-5초

GET /api/v1/recipes/{recipe_id}
├─ Request: recipe_id
├─ Response: JSON (recipe detail)
└─ Time: <1초

GET /api/v1/recipes
├─ Query: sort, filter, page
├─ Response: JSON (paginated recipes)
└─ Time: <1초
```

**처리 흐름**:
```
1. 재료 및 선호도 수신
2. 프롬프트 생성
3. OpenRouter API 호출 (Nemotron)
4. 응답 파싱 및 검증
5. 데이터베이스 저장 (캐싱용)
6. JSON 반환
```

### 2.9 데이터 흐름

```
사용자 선호도 입력
  ↓
프론트엔드 검증
  ↓
Backend: 프롬프트 생성
  ↓
OpenRouter API (Nemotron)
  ↓
응답 파싱 & 구조화
  ↓
데이터베이스 캐싱 (선택)
  ↓
프론트엔드 표시
  ↓
사용자 선택/평가
```

---

## 📊 API 명세

### 2.10 OpenRouter API 연동

**엔드포인트**: `https://openrouter.ai/api/v1/chat/completions`

**요청 헤더**:
```
Authorization: Bearer {OPENROUTER_API_KEY}
Content-Type: application/json
HTTP-Referer: {YOUR_APP_URL}
X-Title: Refrigerator-Recipe-Assistant
```

**성능 요구사항**:
- 응답 시간: 3-5초 (Nemotron 텍스트)
- 토큰 소비: ~1500-2500 tokens/생성
- 동시 요청: 최대 3개 (무료 계정 제한)

### 2.11 프롬프트 엔지니어링

**프롬프트 최적화**:
- 명확한 형식 지정 (마크다운)
- 구체적인 조건 명시
- 출력 형식 사전 정의
- 예제 포함 (선택)

**온도(Temperature) 설정**:
- 0.5-0.7: 창의성과 신뢰성의 균형
- 너무 낮음(0.1): 반복적, 뻔한 답변
- 너무 높음(0.9): 일관성 부족, 오류 가능성

---

## 🎨 UI/UX 고려사항

### 2.12 사용자 인터페이스

**단계별 화면**:
1. **선호도 입력 화면**
   - 선택형 선호도 폼
   - 선택사항 명시 (필수 아님)
   - "레시피 추천받기" 버튼

2. **생성 중 화면**
   - 로딩 스피너
   - "AI가 맛있는 레시피를 생각 중입니다..."
   - 취소 버튼

3. **레시피 결과 화면**
   - 카드형 레시피 (3개)
   - 각 레시피별:
     * 요리명 (큰 제목)
     * 난이도, 시간, 인원 (배지)
     * 재료 목록 (체크리스트)
     * 조리 방법 (접을 수 있는 형식)
     * 팁 (보조 정보)
     * 버튼: 저장/공유/평가
   - 정렬/필터 옵션

### 2.13 접근성
- 키보드 네비게이션
- 스크린 리더 호환성
- 충분한 색상 대비
- 반응형 디자인

---

## 🔄 테스트 계획

### 2.14 테스트 항목

**기능 테스트**:
- [ ] 재료 입력 검증
- [ ] 선호도 옵션 작동
- [ ] API 응답 파싱 검증
- [ ] 레시피 형식 검증
- [ ] 3개 레시피 생성 확인

**품질 테스트**:
- [ ] 레시피 타당성 검증 (5회)
- [ ] 재료 사용 비율 확인
- [ ] 난이도 적절성 평가
- [ ] 조리 시간 현실성 확인

**성능 테스트**:
- [ ] 평균 응답시간 (목표: <5초)
- [ ] 메모리 사용량
- [ ] 동시 요청 처리

**에러 처리 테스트**:
- [ ] 타임아웃 시나리오
- [ ] 429 rate limit
- [ ] 파싱 실패
- [ ] 불완전한 응답

---

## 📈 성능 요구사항

| 항목 | 목표 | 한계 |
|------|------|------|
| 응답 시간 | <5초 | <10초 |
| 메모리 사용 | <100MB | <300MB |
| 동시 사용자 | 10 | 50 |
| 레시피 정확도 | >90% | >70% |

---

## 🚀 개발 일정

| 마일스톤 | 작업 | 예상 시간 |
|---------|------|----------|
| Phase 1 | UI 설계 (선호도 폼 + 결과 화면) | 2일 |
| Phase 2 | 백엔드 API 구현 | 2일 |
| Phase 3 | OpenRouter 연동 | 2일 |
| Phase 4 | 프롬프트 최적화 | 1일 |
| Phase 5 | 테스트 및 최적화 | 2일 |

**총 예상 개발 기간**: 1.5주일

---

## 📝 참고사항

- 프롬프트 엔지니어링으로 레시피 품질 최적화
- 사용자 평가 데이터 수집 (3단계 연동)
- 레시피 캐싱으로 비용 절감
- 다국어 지원 고려 (추후 확장)

---

**다음 단계**: PRD_step3.md (사용자 프로필 및 저장)
