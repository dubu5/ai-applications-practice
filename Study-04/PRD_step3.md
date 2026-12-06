# 냉장고 재료 인식 웹 애플리케이션 - 3단계 PRD
## 사용자 프로필 및 레시피 저장

**작성일**: 2026-12-06  
**상태**: PRD Draft  
**담당**: 사용자 관리, 데이터 베이스

---

## 📋 개요

**목표**: 사용자 계정 관리 및 레시피 저장/관리 기능 구현

**핵심 기능**:
- 사용자 회원가입/로그인
- 개인 프로필 관리
- 레시피 저장/즐겨찾기
- 요리 이력 관리
- 평점 및 리뷰

---

## 🎯 기능 요구사항

### 3.1 사용자 인증

**회원가입**:
```json
{
  "email": "user@example.com",
  "password": "secure_password_123",
  "username": "john_chef",
  "full_name": "John Doe",
  "birth_year": 1995,
  "gender": "male",
  "phone": "010-1234-5678"
}
```

**로그인**:
```json
{
  "email": "user@example.com",
  "password": "secure_password_123",
  "remember_me": true
}
```

**인증 방식**:
- 로컬 인증 (이메일 + 비밀번호)
- 소셜 로그인 (Google, Naver, Kakao) - 선택
- JWT 토큰 기반 세션 관리
- 토큰 만료: 7일
- 갱신 토큰 (Refresh Token) 사용

**보안 요구사항**:
- 비밀번호 해싱 (bcrypt, 최소 10 rounds)
- HTTPS 필수
- CSRF 보호
- Rate limiting (로그인 시도 최대 5회/5분)
- 비밀번호 정책 (최소 8자, 대소문자 혼합)

### 3.2 사용자 프로필

**프로필 정보**:
```json
{
  "user_id": "usr_001",
  "email": "user@example.com",
  "username": "john_chef",
  "full_name": "John Doe",
  "profile_image": "https://cdn.example.com/profiles/usr_001.jpg",
  "bio": "음식을 사랑하는 직장인입니다",
  "birth_year": 1995,
  "gender": "male",
  "phone": "010-1234-5678",
  "preferences": {
    "default_cuisine": "한식",
    "default_difficulty": "중급",
    "allergies": ["견과류", "유제품"],
    "dietary_restrictions": ["일반"],
    "default_servings": "2-3인",
    "language": "ko",
    "notification_enabled": true
  },
  "statistics": {
    "total_recipes_saved": 15,
    "total_recipes_tried": 8,
    "favorite_count": 5,
    "creation_date": "2026-01-01T00:00:00Z",
    "last_login": "2026-12-06T13:30:00Z"
  }
}
```

**프로필 편집 기능**:
- 개인정보 수정
- 프로필 이미지 업로드
- 소개글 작성
- 선호도 설정 변경
- 비밀번호 변경
- 계정 삭제

**프로필 공개 설정**:
- 공개/비공개 선택
- 공개 프로필 URL (예: app.com/profile/john_chef)
- 다른 사용자 팔로우 기능 (선택)

### 3.3 레시피 저장

**저장 기능**:
```json
{
  "saved_recipe_id": "saved_001",
  "user_id": "usr_001",
  "recipe": {
    "id": "recipe_002",
    "name": "계란말이",
    "description": "...",
    "ingredients": [...],
    "steps": [...],
    "source": "ai_generated",
    "source_session_id": "session_001"
  },
  "saved_at": "2026-12-06T13:30:00Z",
  "is_favorite": true,
  "notes": "너무 맛있었어요!",
  "rating": 5,
  "tried_count": 2,
  "last_cooked": "2026-12-01T10:00:00Z",
  "tags": ["맛있음", "쉬움", "자주해먹음"],
  "category": "saved_recipes"
}
```

**저장 상태 관리**:
- 저장됨 (Saved)
- 즐겨찾기 (Favorite)
- 시도함 (Tried)
- 보관함 (Archived)

**폴더/컬렉션 기능** (선택):
```json
{
  "collection_id": "coll_001",
  "user_id": "usr_001",
  "name": "주말 요리",
  "description": "주말에 만들어 먹을 요리들",
  "is_public": false,
  "recipes": [
    "saved_001",
    "saved_002",
    "saved_003"
  ],
  "created_at": "2026-12-01T00:00:00Z"
}
```

### 3.4 레시피 평가 및 리뷰

**평점 시스템**:
```json
{
  "rating_id": "rate_001",
  "user_id": "usr_001",
  "recipe_id": "recipe_002",
  "rating": 4.5,
  "review_text": "정말 맛있었어요! 하지만 조리 시간이 좀 더 걸렸네요.",
  "did_try": true,
  "date_tried": "2026-12-01T18:00:00Z",
  "photos": [
    "https://cdn.example.com/reviews/photo_001.jpg",
    "https://cdn.example.com/reviews/photo_002.jpg"
  ],
  "helpful_count": 3,
  "created_at": "2026-12-02T09:00:00Z",
  "updated_at": "2026-12-02T09:00:00Z"
}
```

**평점 범위**: 1-5점 (0.5 단위)

**유용성 투표**:
- 다른 사용자가 리뷰 평가 가능
- 도움이 된 리뷰 순으로 정렬

### 3.5 요리 이력 관리

**요리 기록**:
```json
{
  "cooking_log_id": "log_001",
  "user_id": "usr_001",
  "recipe_id": "recipe_002",
  "date_cooked": "2026-12-01T18:00:00Z",
  "cooking_duration_minutes": 35,
  "difficulty_felt": "easy|medium|hard",
  "result_rating": 4,
  "notes": "양파를 조금 더 적게 써도 될 것 같아요",
  "ingredients_used": [
    {
      "name": "계란",
      "quantity_used": "3개",
      "had_enough": true
    }
  ],
  "photo": "https://cdn.example.com/cooking_logs/log_001.jpg"
}
```

**통계 정보**:
- 총 요리 횟수
- 가장 자주 요리하는 음식
- 월별 요리 횟수
- 평균 소요 시간

### 3.6 에러 처리

| 상황 | 처리 방법 |
|------|---------|
| 이메일 중복 | "이미 등록된 이메일입니다" |
| 약한 비밀번호 | "비밀번호가 너무 간단합니다" |
| 로그인 실패 | "이메일 또는 비밀번호가 잘못되었습니다" |
| 토큰 만료 | 자동 갱신 또는 재로그인 요청 |
| 저장 용량 초과 | 프리미엄 업그레이드 제안 |
| 삭제 실패 | 재시도 버튼 제공 |

---

## 🏗️ 기술 아키텍처

### 3.7 프론트엔드

**프레임워크**: React / Vue.js

**컴포넌트**:
```
┌─ AuthForm (회원가입/로그인)
│  ├─ EmailInput
│  ├─ PasswordInput
│  ├─ FormValidation
│  └─ SubmitButton
│
├─ ProfilePage
│  ├─ ProfileHeader
│  │  ├─ ProfileImage
│  │  ├─ Username & Bio
│  │  └─ EditButton
│  │
│  ├─ ProfileStats
│  │  ├─ TotalRecipes
│  │  ├─ FavoriteCount
│  │  └─ TriedCount
│  │
│  └─ PreferencesPanel
│     ├─ CuisineType
│     ├─ Allergies
│     ├─ DietaryRestrictions
│     └─ SaveButton
│
├─ SavedRecipesPage
│  ├─ FilterBar
│  │  ├─ SearchInput
│  │  ├─ SortOptions
│  │  └─ FilterOptions
│  │
│  ├─ RecipeGrid/List
│  │  ├─ RecipeCard (×N)
│  │  │  ├─ Image
│  │  │  ├─ Name & Rating
│  │  │  ├─ QuickActions
│  │  │  └─ ContextMenu
│  │  │
│  │  └─ Pagination
│  │
│  └─ CollectionPanel (선택)
│     ├─ NewCollectionButton
│     └─ CollectionList
│
├─ RecipeDetailPage
│  ├─ RecipeInfo
│  ├─ RatingSection
│  ├─ ReviewsList
│  ├─ CookingLogButton
│  └─ ShareButton
│
└─ CookingLogPage
   ├─ LogForm
   ├─ PhotoUpload
   ├─ RatingInput
   └─ SubmitButton
```

**상태 관리**:
- 사용자 인증 상태
- 프로필 정보
- 저장된 레시피 목록
- 평가 및 리뷰
- 요리 이력

### 3.8 백엔드

**엔드포인트**:
```
POST /api/v1/auth/signup
POST /api/v1/auth/login
POST /api/v1/auth/logout
POST /api/v1/auth/refresh

GET /api/v1/users/{user_id}
PUT /api/v1/users/{user_id}
DELETE /api/v1/users/{user_id}
PUT /api/v1/users/{user_id}/password

POST /api/v1/recipes/{recipe_id}/save
DELETE /api/v1/recipes/{recipe_id}/save
GET /api/v1/users/{user_id}/saved-recipes
PUT /api/v1/saved-recipes/{saved_id}/favorite

POST /api/v1/recipes/{recipe_id}/ratings
GET /api/v1/recipes/{recipe_id}/ratings
PUT /api/v1/ratings/{rating_id}
DELETE /api/v1/ratings/{rating_id}

POST /api/v1/cooking-logs
GET /api/v1/users/{user_id}/cooking-logs
PUT /api/v1/cooking-logs/{log_id}
DELETE /api/v1/cooking-logs/{log_id}

POST /api/v1/collections
GET /api/v1/users/{user_id}/collections
PUT /api/v1/collections/{collection_id}
DELETE /api/v1/collections/{collection_id}
```

### 3.9 데이터베이스 스키마

**테이블 구조**:
```sql
-- Users
CREATE TABLE users (
  id UUID PRIMARY KEY,
  email VARCHAR(255) UNIQUE NOT NULL,
  username VARCHAR(50) UNIQUE NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  full_name VARCHAR(100),
  profile_image_url TEXT,
  bio TEXT,
  birth_year INT,
  gender VARCHAR(10),
  phone VARCHAR(20),
  created_at TIMESTAMP,
  updated_at TIMESTAMP,
  deleted_at TIMESTAMP
);

-- User Preferences
CREATE TABLE user_preferences (
  id UUID PRIMARY KEY,
  user_id UUID UNIQUE REFERENCES users(id),
  default_cuisine VARCHAR(50),
  default_difficulty VARCHAR(20),
  allergies JSON,
  dietary_restrictions JSON,
  default_servings VARCHAR(50),
  language VARCHAR(10),
  notification_enabled BOOLEAN,
  updated_at TIMESTAMP
);

-- Saved Recipes
CREATE TABLE saved_recipes (
  id UUID PRIMARY KEY,
  user_id UUID REFERENCES users(id),
  recipe_data JSON NOT NULL,
  status VARCHAR(20), -- saved, favorite, tried, archived
  notes TEXT,
  saved_at TIMESTAMP,
  updated_at TIMESTAMP
);

-- Ratings & Reviews
CREATE TABLE ratings (
  id UUID PRIMARY KEY,
  user_id UUID REFERENCES users(id),
  recipe_id UUID,
  rating DECIMAL(3,1),
  review_text TEXT,
  did_try BOOLEAN,
  date_tried TIMESTAMP,
  helpful_count INT DEFAULT 0,
  created_at TIMESTAMP,
  updated_at TIMESTAMP
);

-- Cooking Logs
CREATE TABLE cooking_logs (
  id UUID PRIMARY KEY,
  user_id UUID REFERENCES users(id),
  recipe_id UUID,
  date_cooked TIMESTAMP,
  cooking_duration_minutes INT,
  difficulty_felt VARCHAR(20),
  result_rating INT,
  notes TEXT,
  photo_url TEXT,
  created_at TIMESTAMP
);

-- Collections
CREATE TABLE collections (
  id UUID PRIMARY KEY,
  user_id UUID REFERENCES users(id),
  name VARCHAR(100) NOT NULL,
  description TEXT,
  is_public BOOLEAN DEFAULT false,
  created_at TIMESTAMP,
  updated_at TIMESTAMP
);

-- Collection Items
CREATE TABLE collection_items (
  id UUID PRIMARY KEY,
  collection_id UUID REFERENCES collections(id),
  saved_recipe_id UUID REFERENCES saved_recipes(id),
  position INT,
  added_at TIMESTAMP
);
```

### 3.10 데이터 흐름

```
사용자 회원가입/로그인
  ↓
JWT 토큰 생성
  ↓
프로필 조회/편집
  ↓
레시피 저장/검색
  ↓
평가 및 리뷰 작성
  ↓
요리 이력 기록
  ↓
통계 계산 및 표시
```

---

## 📊 API 명세

### 3.11 인증 API

**회원가입**:
```
POST /api/v1/auth/signup
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "secure_pass_123",
  "username": "john_chef",
  "full_name": "John Doe"
}

Response:
{
  "user_id": "usr_001",
  "access_token": "eyJ0eXAiOiJKV1QiLCJhbGc...",
  "refresh_token": "eyJ0eXAiOiJSZWZyZXNoIiwi...",
  "token_expires_in": 604800
}
```

**로그인**:
```
POST /api/v1/auth/login
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "secure_pass_123"
}

Response:
{
  "user_id": "usr_001",
  "access_token": "...",
  "refresh_token": "...",
  "token_expires_in": 604800
}
```

### 3.12 프로필 API

**프로필 조회**:
```
GET /api/v1/users/{user_id}
Authorization: Bearer {access_token}

Response: User object
```

**프로필 수정**:
```
PUT /api/v1/users/{user_id}
Authorization: Bearer {access_token}
Content-Type: application/json

{
  "full_name": "New Name",
  "bio": "Updated bio",
  ...
}

Response: Updated User object
```

### 3.13 저장 레시피 API

**레시피 저장**:
```
POST /api/v1/recipes/{recipe_id}/save
Authorization: Bearer {access_token}
Content-Type: application/json

{
  "recipe": {...},
  "notes": "Optional notes"
}

Response:
{
  "saved_recipe_id": "saved_001",
  "status": "saved"
}
```

**저장된 레시피 조회**:
```
GET /api/v1/users/{user_id}/saved-recipes?page=1&limit=20
Authorization: Bearer {access_token}

Response:
{
  "total": 15,
  "page": 1,
  "recipes": [...]
}
```

---

## 🎨 UI/UX 고려사항

### 3.14 사용자 인터페이스

**주요 화면**:
1. **로그인/회원가입 화면**
   - 이메일 입력
   - 비밀번호 입력
   - 약관 동의
   - 로그인/회원가입 버튼

2. **프로필 페이지**
   - 프로필 이미지
   - 사용자 정보
   - 선호도 설정
   - 편집 버튼

3. **저장된 레시피 페이지**
   - 검색/필터 바
   - 레시피 카드 그리드
   - 정렬 옵션
   - 컬렉션 관리

4. **레시피 상세 페이지**
   - 레시피 정보
   - 평점 및 리뷰
   - "요리했어요" 버튼
   - 저장/공유 버튼

5. **요리 기록 페이지**
   - 기록 작성 폼
   - 사진 업로드
   - 평점 입력
   - 이력 목록

---

## 🔄 테스트 계획

### 3.15 테스트 항목

**기능 테스트**:
- [ ] 회원가입 프로세스
- [ ] 로그인/로그아웃
- [ ] 프로필 편집
- [ ] 레시피 저장/삭제
- [ ] 평가 작성/삭제
- [ ] 요리 기록 추가
- [ ] 컬렉션 관리

**보안 테스트**:
- [ ] 비밀번호 해싱
- [ ] JWT 토큰 검증
- [ ] CSRF 보호
- [ ] Rate limiting
- [ ] SQL injection 방지

**성능 테스트**:
- [ ] 페이지 로드 시간 <2초
- [ ] 데이터베이스 쿼리 최적화
- [ ] 캐싱 효과 측정

---

## 📈 성능 요구사항

| 항목 | 목표 | 한계 |
|------|------|------|
| 로그인 시간 | <1초 | <3초 |
| 페이지 로드 | <2초 | <5초 |
| DB 쿼리 시간 | <100ms | <500ms |
| 저장 용량 | 100MB/계정 | 1GB/계정 |
| 동시 사용자 | 100 | 500 |

---

## 🚀 개발 일정

| 마일스톤 | 작업 | 예상 시간 |
|---------|------|----------|
| Phase 1 | 데이터베이스 설계 및 구현 | 2일 |
| Phase 2 | 인증 시스템 구현 | 3일 |
| Phase 3 | 프로필/저장 기능 | 2일 |
| Phase 4 | 평가/리뷰 시스템 | 2일 |
| Phase 5 | 요리 기록 기능 | 2일 |
| Phase 6 | 테스트 및 최적화 | 2일 |

**총 예상 개발 기간**: 2주일

---

## 📝 참고사항

### 3.16 보안 고려사항
- 비밀번호 해싱: bcrypt (rounds: 10 이상)
- 세션 보안: HTTPS, Secure & HttpOnly 쿠키
- 토큰 관리: JWT, 7일 만료, 갱신 토큰 사용
- 개인정보 보호: GDPR/CCPA 준수

### 3.17 확장성 고려사항
- 마이크로서비스 아키텍처 준비
- 데이터베이스 샤딩 계획
- 캐싱 레이어 (Redis)
- CDN 통합 (이미지)

### 3.18 추후 기능 (선택사항)
- 다른 사용자 팔로우
- 레시피 공유 커뮤니티
- 소셜 기능 (댓글, 좋아요)
- 추천 시스템 (ML 기반)
- 모바일 앱

---

## 📋 최종 체크리스트

- [ ] 1단계: 이미지 인식 개발 완료
- [ ] 2단계: 레시피 생성 개발 완료
- [ ] 3단계: 사용자 프로필 개발 완료
- [ ] 통합 테스트 완료
- [ ] 보안 감사 완료
- [ ] 성능 최적화 완료
- [ ] 배포 준비 완료

---

**완성**: 3단계 PRD 작성 완료

**다음 단계**: 개발 시작 (1단계부터 순차적으로)
