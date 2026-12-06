#!/usr/bin/env python3
"""
냉장고 재료 인식 & 레시피 추천 완전 버전 (1~3단계 통합)
사용자 인증, 프로필, 레시피 저장, 평가 시스템 포함
"""

import streamlit as st
import requests
import base64
import json
import os
import hashlib
import uuid
from pathlib import Path
from dotenv import load_dotenv
import pandas as pd
from datetime import datetime
from PIL import Image
import secrets
from argon2 import PasswordHasher
from argon2.exceptions import VerifyMismatchError

# 페이지 설정
st.set_page_config(page_title="냉장고 AI 셰프", page_icon="🧊", layout="wide", initial_sidebar_state="expanded")

# 환경 변수 로드
load_dotenv()
API_KEY = os.getenv("OPENROUTER_API_KEY")
API_URL = "https://openrouter.ai/api/v1/chat/completions"

# 데이터 저장 디렉토리
DATA_DIR = Path("./data")
DATA_DIR.mkdir(exist_ok=True)
USERS_FILE = DATA_DIR / "users.json"
RECIPES_FILE = DATA_DIR / "saved_recipes.json"
RATINGS_FILE = DATA_DIR / "ratings.json"

# ==================== 상수 정의 (중복 제거) ====================
CUISINE_OPTIONS = ["한식", "양식", "중식", "일식", "베트남식"]
DIFFICULTY_OPTIONS = ["초급", "중급", "고급"]
COOKING_TIME_OPTIONS = ["10분", "30분", "60분"]
SERVINGS_OPTIONS = ["1인", "2-3인", "4인 이상"]

# 기본 선호도
DEFAULT_CUISINE = "한식"
DEFAULT_DIFFICULTY = "중급"
DEFAULT_SERVINGS = "2-3인"

# 세션 상태 초기화
if "user" not in st.session_state:
    st.session_state.user = None
if "uploaded_image" not in st.session_state:
    st.session_state.uploaded_image = None
if "analysis_result" not in st.session_state:
    st.session_state.analysis_result = None
if "recipe_result" not in st.session_state:
    st.session_state.recipe_result = None
if "pil_image" not in st.session_state:  # P2: 이미지 캐시
    st.session_state.pil_image = None
if "saved_recipes_cache" not in st.session_state:  # P1: 레시피 캐시
    st.session_state.saved_recipes_cache = {}
if "cache_timestamp" not in st.session_state:
    st.session_state.cache_timestamp = {}
if "is_processing" not in st.session_state:  # B&I1: 중복 클릭 방지
    st.session_state.is_processing = False


# ==================== 사용자 관리 함수 ====================

def hash_password(password: str) -> str:
    """비밀번호 해싱 (Argon2 알고리즘)"""
    ph = PasswordHasher()
    return ph.hash(password)


def verify_password(hashed_password: str, password: str) -> bool:
    """비밀번호 검증"""
    ph = PasswordHasher()
    try:
        ph.verify(hashed_password, password)
        return True
    except VerifyMismatchError:
        return False


def load_users() -> dict:
    """사용자 데이터 로드"""
    if USERS_FILE.exists():
        with open(USERS_FILE, "r", encoding="utf-8") as f:
            return json.load(f)
    return {}


def save_users(users: dict):
    """사용자 데이터 저장"""
    with open(USERS_FILE, "w", encoding="utf-8") as f:
        json.dump(users, f, ensure_ascii=False, indent=2)


def signup(email: str, password: str, username: str, full_name: str) -> tuple:
    """회원가입"""
    users = load_users()

    if email in users:
        return False, "이미 등록된 이메일입니다"

    if len(password) < 8:
        return False, "비밀번호는 8자 이상이어야 합니다"

    users[email] = {
        "email": email,
        "password": hash_password(password),
        "username": username,
        "full_name": full_name,
        "created_at": datetime.now().isoformat(),
        "profile": {
            "bio": "",
            "preferences": {
                "cuisine": DEFAULT_CUISINE,
                "difficulty": DEFAULT_DIFFICULTY,
                "servings": DEFAULT_SERVINGS
            }
        }
    }

    save_users(users)
    return True, "회원가입 성공!"


def login(email: str, password: str) -> tuple:
    """로그인"""
    users = load_users()

    if email not in users:
        return False, "이메일 또는 비밀번호가 잘못되었습니다"

    if not verify_password(users[email]["password"], password):
        return False, "이메일 또는 비밀번호가 잘못되었습니다"

    return True, users[email]


def load_saved_recipes(email: str) -> list:
    """저장된 레시피 로드 (P1: 캐싱 최적화)"""
    # 캐시 확인
    cache_key = f"recipes_{email}"
    if cache_key in st.session_state.saved_recipes_cache:
        file_mtime = RECIPES_FILE.stat().st_mtime if RECIPES_FILE.exists() else 0
        cache_mtime = st.session_state.cache_timestamp.get(cache_key, 0)
        if file_mtime == cache_mtime:
            return st.session_state.saved_recipes_cache[cache_key]

    # 캐시 미스 - 파일 읽기
    if RECIPES_FILE.exists():
        with open(RECIPES_FILE, "r", encoding="utf-8") as f:
            recipes = json.load(f)
            result = recipes.get(email, [])
    else:
        result = []

    # 캐시 업데이트
    file_mtime = RECIPES_FILE.stat().st_mtime if RECIPES_FILE.exists() else 0
    st.session_state.saved_recipes_cache[cache_key] = result
    st.session_state.cache_timestamp[cache_key] = file_mtime

    return result


def save_recipe(email: str, recipe_data: dict, notes: str = ""):
    """레시피 저장"""
    recipes_data = {}
    if RECIPES_FILE.exists():
        with open(RECIPES_FILE, "r", encoding="utf-8") as f:
            recipes_data = json.load(f)

    if email not in recipes_data:
        recipes_data[email] = []

    recipe_entry = {
        "id": len(recipes_data[email]) + 1,
        "content": recipe_data,
        "notes": notes,
        "saved_at": datetime.now().isoformat(),
        "is_favorite": False,
        "rating": None
    }

    recipes_data[email].append(recipe_entry)

    with open(RECIPES_FILE, "w", encoding="utf-8") as f:
        json.dump(recipes_data, f, ensure_ascii=False, indent=2)

    return True


def save_rating(email: str, recipe_id: int, rating: int, review: str = ""):
    """레시피 평가 저장"""
    recipes_data = {}
    if RECIPES_FILE.exists():
        with open(RECIPES_FILE, "r", encoding="utf-8") as f:
            recipes_data = json.load(f)

    if email in recipes_data and recipe_id <= len(recipes_data[email]):
        recipes_data[email][recipe_id - 1]["rating"] = rating
        recipes_data[email][recipe_id - 1]["review"] = review

        with open(RECIPES_FILE, "w", encoding="utf-8") as f:
            json.dump(recipes_data, f, ensure_ascii=False, indent=2)

        return True

    return False


# ==================== 이미지 처리 함수 ====================

def encode_image_to_base64(image_file) -> str:
    """이미지를 Base64로 인코딩"""
    image_bytes = image_file.getvalue()
    if len(image_bytes) == 0:
        raise ValueError("이미지 파일이 비어있습니다")
    return base64.b64encode(image_bytes).decode('utf-8')


def validate_image(image_file) -> tuple:
    """이미지 파일 검증"""
    allowed_formats = ["png", "jpg", "jpeg", "webp"]
    max_size = 20 * 1024 * 1024

    if image_file.size > max_size:
        return False, f"파일 크기가 너무 큽니다. (최대: 20MB, 현재: {image_file.size / 1024 / 1024:.1f}MB)"

    file_ext = image_file.name.split(".")[-1].lower()
    if file_ext not in allowed_formats:
        return False, f"지원하지 않는 형식입니다. (지원: PNG, JPG, JPEG, WebP)"

    return True, "OK"


# ==================== 1단계: 이미지 인식 ====================

def analyze_image_with_nemotron(base64_image: str, image_format: str) -> dict:
    """OpenRouter의 비전 모델로 이미지 분석"""

    if image_format.lower() == "jpg":
        image_format = "jpeg"

    data_uri = f"data:image/{image_format};base64,{base64_image}"

    prompt = """냉장고 사진입니다. 다음 형식으로 보이는 모든 재료를 나열하세요:

재료명: [이름]
상태: [신선/상함]
수량: [수량]
위치: [위치]

---

각 항목을 위 형식으로 구분하세요."""

    payload = {
        "model": "nvidia/nemotron-3.5-super-vl:free",
        "messages": [
            {
                "role": "user",
                "content": [
                    {"type": "text", "text": prompt},
                    {
                        "type": "image_url",
                        "image_url": {"url": data_uri}
                    }
                ]
            }
        ],
        "temperature": 0.5,
        "max_tokens": 4000
    }

    headers = {
        "Authorization": f"Bearer {API_KEY}",
        "Content-Type": "application/json"
    }

    try:
        response = requests.post(API_URL, json=payload, headers=headers, timeout=60)
        response.raise_for_status()

        result = response.json()

        if "choices" not in result or not result["choices"]:
            return {"success": False, "error": "API 응답이 비어있습니다."}

        analysis_text = result["choices"][0]["message"]["content"]

        if not analysis_text:
            finish_reason = result["choices"][0].get("finish_reason", "unknown")
            return {
                "success": False,
                "error": "모델이 응답을 생성하지 못했습니다.",
                "finish_reason": finish_reason,
                "raw_response": str(result)[:500]
            }

        return {
            "success": True,
            "analysis_text": analysis_text,
            "model": result.get("model", "nvidia/nemotron-3.5-super-vl:free"),
            "prompt_tokens": result.get("usage", {}).get("prompt_tokens", 0),
            "completion_tokens": result.get("usage", {}).get("completion_tokens", 0),
            "finish_reason": result["choices"][0]["finish_reason"]
        }

    except Exception as e:
        error_detail = str(e)[:200]
        return {"success": False, "error": f"API 오류: {error_detail}"}


# ==================== 2단계: 레시피 생성 ====================

def generate_recipes(ingredients: list, preferences: dict) -> dict:
    """Nemotron 모델로 레시피 생성"""

    ing_text = "\n".join([f"- {ing.get('name', '')} ({ing.get('quantity', '적량')})"
                          for ing in ingredients if ing.get('name')])

    pref_text = ""
    if preferences.get("cuisine"):
        pref_text += f"- 요리 타입: {preferences['cuisine']}\n"
    if preferences.get("difficulty"):
        pref_text += f"- 난이도: {preferences['difficulty']}\n"
    if preferences.get("cooking_time"):
        pref_text += f"- 조리 시간: {preferences['cooking_time']}\n"
    if preferences.get("servings"):
        pref_text += f"- 인원: {preferences['servings']}\n"

    prompt = f"""다음 재료로 만들 수 있는 맛있는 요리 3가지를 추천해주세요.

재료:
{ing_text}

{f"선호도:{chr(10)}{pref_text}" if pref_text else ""}
각 레시피는 다음 형식으로 작성해주세요:

## 레시피: [요리명]
- 난이도: [초급/중급/고급]
- 조리시간: [X분]
- 인원: [X인분]

### 필요 재료
- [재료1]: [수량]
- [재료2]: [수량]

### 조리 방법
1. [단계]
2. [단계]
3. [단계]

### 팁
[조리팁]

---"""

    headers = {
        "Authorization": f"Bearer {API_KEY}",
        "Content-Type": "application/json"
    }

    payload = {
        "model": "nvidia/nemotron-3-ultra-550b-a55b:free",
        "messages": [{"role": "user", "content": prompt}],
        "temperature": 0.7,
        "max_tokens": 2500
    }

    try:
        response = requests.post(API_URL, json=payload, headers=headers, timeout=60)

        if response.status_code == 200:
            result = response.json()
            recipe_text = result["choices"][0]["message"]["content"]

            return {
                "success": True,
                "recipes_text": recipe_text,
                "model": result.get("model", "nvidia/nemotron-3-ultra-550b-a55b:free"),
                "tokens": result.get("usage", {}).get("completion_tokens", 0)
            }
        else:
            error_detail = response.text[:200] if response.text else "상세 정보 없음"
            return {"success": False, "error": f"API 오류: {response.status_code}"}

    except Exception as e:
        return {"success": False, "error": f"오류: {str(e)}"}


# ==================== 파싱 함수 ====================

def parse_ingredients(analysis_text: str) -> list:
    """재료 목록 파싱"""
    ingredients = []
    lines = analysis_text.split("\n")
    current_item = {}

    for line in lines:
        line = line.strip()
        if "재료명:" in line:
            if current_item and current_item.get("name"):
                ingredients.append(current_item)
            current_item = {
                "name": line.replace("재료명:", "").lstrip("-").strip(),
                "condition": "",
                "quantity": "",
                "location": "",
                "confidence": 0.85
            }
        elif "상태:" in line:
            current_item["condition"] = line.replace("상태:", "").lstrip("-").strip()
        elif "수량:" in line:
            current_item["quantity"] = line.replace("수량:", "").lstrip("-").strip()
        elif "위치:" in line:
            current_item["location"] = line.replace("위치:", "").lstrip("-").strip()

    if current_item and current_item.get("name"):
        ingredients.append(current_item)

    return ingredients


# ==================== UI 함수 ====================

def show_login_page():
    """로그인/회원가입 페이지 (개선된 UI)"""
    col1, col2 = st.columns([1, 1], gap="large")

    # 로그인 섹션
    with col1:
        st.markdown("### 🔐 로그인")
        st.markdown("기존 계정으로 로그인하세요")

        login_email = st.text_input("📧 이메일", key="login_email", placeholder="example@email.com", help="등록한 이메일을 입력하세요")
        login_password = st.text_input("🔑 비밀번호", type="password", key="login_password", placeholder="비밀번호 입력", help="8자 이상의 비밀번호")

        if st.button("🔓 로그인", key="login_btn", use_container_width=True, type="primary"):
            if login_email and login_password:
                success, result = login(login_email, login_password)
                if success:
                    st.session_state.user = result
                    st.success(f"✅ {result['full_name']}님, 로그인되었습니다!")
                    st.balloons()
                    st.rerun()
                else:
                    st.error(f"❌ 로그인 실패: {result}")
            else:
                st.warning("⚠️ 이메일과 비밀번호를 모두 입력해주세요")

    # 회원가입 섹션
    with col2:
        st.markdown("### 📝 회원가입")
        st.markdown("새 계정을 만들어보세요")

        signup_email = st.text_input("📧 이메일", key="signup_email", placeholder="example@email.com", help="계정 로그인에 사용될 이메일")
        signup_username = st.text_input("👤 사용자명", key="signup_username", placeholder="닉네임 입력", help="앱에서 표시될 사용자명")
        signup_name = st.text_input("👨‍👩 이름", key="signup_name", placeholder="실명 입력", help="프로필에 표시될 이름")
        signup_password = st.text_input("🔑 비밀번호", type="password", key="signup_password", placeholder="8자 이상 입력", help="보안을 위해 8자 이상 권장")

        if st.button("✅ 회원가입", key="signup_btn", use_container_width=True, type="primary"):
            if all([signup_email, signup_username, signup_name, signup_password]):
                success, msg = signup(signup_email, signup_password, signup_username, signup_name)
                if success:
                    st.success(f"✅ {msg}\n\n왼쪽 탭에서 로그인해주세요!")
                    st.balloons()
                else:
                    st.error(f"❌ 회원가입 실패: {msg}")
            else:
                st.warning("⚠️ 모든 항목을 입력해주세요")


def show_dashboard(user: dict):
    """대시보드 (개선된 레이아웃)"""
    email = user["email"]
    saved_recipes = load_saved_recipes(email)

    st.subheader(f"👋 환영합니다, {user['full_name']}님!")

    # 통계 카드
    st.markdown("#### 📊 통계")
    col1, col2, col3, col4 = st.columns(4, gap="medium")

    with col1:
        st.metric("📚 저장한 레시피", len(saved_recipes))
    with col2:
        favorites = len([r for r in saved_recipes if r.get("is_favorite")])
        st.metric("⭐ 즐겨찾기", favorites)
    with col3:
        rated = len([r for r in saved_recipes if r.get("rating")])
        st.metric("✨ 평가한 레시피", rated)
    with col4:
        st.metric("📅 가입일", user["created_at"][:10])

    st.markdown("---")

    # 최근 레시피 섹션
    if saved_recipes:
        st.markdown("#### 📋 최근 저장한 레시피 (최근 3개)")

        for i, recipe in enumerate(saved_recipes[-3:], 1):
            with st.expander(f"🍳 #{len(saved_recipes) - 3 + i} - {recipe['content'][:40]}...", expanded=False):
                col1, col2 = st.columns([3, 1])

                with col1:
                    st.markdown(recipe["content"][:300] + "..." if len(recipe["content"]) > 300 else recipe["content"])

                with col2:
                    if recipe.get("rating"):
                        st.markdown(f"**⭐ {recipe['rating']}/5**")
                    if recipe.get("notes"):
                        st.info(f"📝 {recipe['notes'][:50]}...")
    else:
        st.info("💡 아직 저장한 레시피가 없습니다. 왼쪽 탭의 '요리 분석'에서 레시피를 생성해보세요!")


def show_profile_settings(user: dict):
    """프로필 설정 (개선된 레이아웃)"""
    email = user["email"]
    users = load_users()

    st.subheader("⚙️ 프로필 설정")

    # 기본 정보 섹션
    st.markdown("#### 📌 기본 정보")
    col1, col2 = st.columns(2)
    with col1:
        new_full_name = st.text_input("👤 이름", value=user["full_name"], help="실명을 입력하세요")
    with col2:
        bio = st.text_area("📝 소개글", value=user["profile"].get("bio", ""), height=60, help="자신을 소개하는 글을 작성하세요")

    # 요리 선호도 섹션
    st.markdown("#### 🍳 요리 선호도")
    col1, col2 = st.columns(2)

    current_cuisine = user["profile"]["preferences"].get("cuisine", DEFAULT_CUISINE)
    with col1:
        cuisine = st.selectbox(
            "선호 요리 타입",
            CUISINE_OPTIONS,
            index=CUISINE_OPTIONS.index(current_cuisine) if current_cuisine in CUISINE_OPTIONS else 0
        )

    current_difficulty = user["profile"]["preferences"].get("difficulty", DEFAULT_DIFFICULTY)
    with col2:
        difficulty = st.selectbox(
            "선호 난이도",
            DIFFICULTY_OPTIONS,
            index=DIFFICULTY_OPTIONS.index(current_difficulty) if current_difficulty in DIFFICULTY_OPTIONS else 1
        )

    # 저장 버튼
    st.markdown("---")
    col1, col2 = st.columns([3, 1])
    with col2:
        if st.button("💾 저장", use_container_width=True, type="primary"):
            users[email]["full_name"] = new_full_name
            users[email]["profile"]["bio"] = bio
            users[email]["profile"]["preferences"]["cuisine"] = cuisine
            users[email]["profile"]["preferences"]["difficulty"] = difficulty
            save_users(users)
            st.success("✅ 프로필이 저장되었습니다!")


# ==================== 메인 앱 ====================

def main():
    st.markdown("# 🧊 냉장고 AI 셰프")
    st.markdown("**냉장고 사진을 찍으면 AI가 재료를 인식하고 맛있는 레시피를 추천해드립니다!**")
    st.divider()

    # 사이드바: 사용자 관리
    with st.sidebar:
        st.markdown("## 🧊 냉장고 AI 셰프")
        st.divider()

        if st.session_state.user:
            st.markdown(f"### 👤 {st.session_state.user['username']}")
            st.caption(f"📧 {st.session_state.user['email']}")

            tab1, tab2 = st.tabs(["📊 대시보드", "⚙️ 프로필"])

            with tab1:
                show_dashboard(st.session_state.user)

            with tab2:
                show_profile_settings(st.session_state.user)

            st.divider()

            if st.button("🚪 로그아웃", use_container_width=True):
                st.session_state.user = None
                st.info("✅ 로그아웃되었습니다!")
                st.rerun()
        else:
            st.info("🔒 **로그인이 필요합니다**\n\n메인 화면에서 로그인 또는 회원가입을 완료해주세요.")

    # 메인 콘텐츠
    if not st.session_state.user:
        show_login_page()
    else:
        email = st.session_state.user["email"]

        # 메인 탭: 분석 / 저장된 레시피
        main_tab1, main_tab2 = st.tabs(["🔍 요리 분석", "📚 저장한 레시피"])

        with main_tab2:
            # 저장한 레시피 (전체 화면)
            st.markdown("#### 📚 저장한 레시피")
            saved = load_saved_recipes(email)

            if saved:
                st.markdown(f"**📋 총 {len(saved)}개의 레시피**")

                # 페이지네이션을 위한 세션 상태
                if "recipe_page" not in st.session_state:
                    st.session_state.recipe_page = 0

                recipes_per_page = 5
                total_pages = (len(saved) + recipes_per_page - 1) // recipes_per_page

                # 페이지네이션 컨트롤
                col1, col2, col3 = st.columns([1, 2, 1])
                with col1:
                    if st.button("⬅️ 이전", disabled=st.session_state.recipe_page == 0):
                        st.session_state.recipe_page -= 1
                        st.rerun()
                with col2:
                    st.write(f"📄 페이지 {st.session_state.recipe_page + 1}/{total_pages}")
                with col3:
                    if st.button("다음 ➡️", disabled=st.session_state.recipe_page >= total_pages - 1):
                        st.session_state.recipe_page += 1
                        st.rerun()

                st.markdown("---")

                # 현재 페이지의 레시피 표시
                start_idx = st.session_state.recipe_page * recipes_per_page
                end_idx = start_idx + recipes_per_page
                page_recipes = saved[start_idx:end_idx]

                for recipe in page_recipes:
                    with st.container():
                        # 레시피 헤더
                        col1, col2, col3 = st.columns([3, 1, 1], gap="small")

                        with col1:
                            recipe_title = recipe["content"][:50] + "..." if len(recipe["content"]) > 50 else recipe["content"]
                            st.markdown(f"**🍳 #{recipe['id']}** - {recipe_title}")

                        with col2:
                            if recipe.get("rating"):
                                st.markdown(f"**⭐ {recipe['rating']}/5**")
                            else:
                                st.markdown("⭐ 미평가")

                        with col3:
                            if st.button("🗑️ 삭제", key=f"delete_saved_{recipe['id']}", help="이 레시피를 삭제합니다"):
                                saved_copy = saved.copy()
                                saved_copy = [r for r in saved_copy if r['id'] != recipe['id']]
                                recipes_data = {}
                                if RECIPES_FILE.exists():
                                    with open(RECIPES_FILE, "r", encoding="utf-8") as f:
                                        recipes_data = json.load(f)
                                recipes_data[email] = saved_copy
                                with open(RECIPES_FILE, "w", encoding="utf-8") as f:
                                    json.dump(recipes_data, f, ensure_ascii=False, indent=2)
                                st.success("✅ 레시피가 삭제되었습니다!")
                                st.session_state.saved_recipes_cache.clear()
                                st.session_state.cache_timestamp.clear()
                                st.rerun()

                        # 레시피 콘텐츠
                        with st.expander(f"📖 자세히 보기", expanded=False):
                            st.markdown(recipe["content"])

                            if recipe.get("notes"):
                                st.info(f"📝 **메모**: {recipe['notes']}")

                            col1, col2 = st.columns(2)
                            with col1:
                                st.caption(f"💾 저장일: {recipe['saved_at'][:10]}")
                            with col2:
                                if recipe.get("rating"):
                                    st.caption(f"⭐ 평점: {recipe['rating']}/5")

                        st.divider()
            else:
                st.info("💡 **아직 저장한 레시피가 없습니다.**\n\n왼쪽 탭의 '요리 분석'에서 냉장고 사진을 업로드하고 레시피를 생성한 후 저장해보세요!")

        with main_tab1:
            # 이미지 업로드
            st.markdown("#### 📸 냉장고 사진 분석")
            st.markdown("---")

            col1, col2 = st.columns([1, 1], gap="large")

            with col1:
                st.markdown("**📸 이미지 업로드**")
                st.caption("PNG, JPG, JPEG, WebP 형식 지원 (최대 20MB)")

                uploaded_file = st.file_uploader(
                    "냉장고 사진을 선택하세요",
                    type=["png", "jpg", "jpeg", "webp"],
                    help="고화질 이미지일수록 인식 정확도가 높습니다"
                )

                if uploaded_file:
                    is_valid, msg = validate_image(uploaded_file)
                    if is_valid:
                        st.session_state.uploaded_image = uploaded_file
                        st.session_state.pil_image = None  # P2: 새 이미지 업로드 시 캐시 초기화
                        st.success(f"✅ 준비됨 ({uploaded_file.name})")
                    else:
                        st.error(f"❌ 이미지 오류: {msg}")
                        st.session_state.uploaded_image = None
                        st.session_state.pil_image = None
                        st.session_state.analysis_result = None
                        st.session_state.recipe_result = None

            with col2:
                st.markdown("**👁️ 이미지 미리보기**")
                if st.session_state.uploaded_image:
                    try:
                        # P2: 이미지 캐싱 - 같은 파일이 업로드되면 재사용
                        if st.session_state.pil_image is None:
                            st.session_state.pil_image = Image.open(st.session_state.uploaded_image)

                        st.image(st.session_state.pil_image, use_column_width=True)

                        # 이미지 정보
                        img_size = len(st.session_state.uploaded_image.getvalue()) / (1024 * 1024)
                        st.caption(f"📊 파일 크기: {img_size:.2f}MB")
                    except Exception as e:
                        st.error(f"❌ 이미지 로드 오류: {str(e)}")
                else:
                    st.info("📌 왼쪽에서 이미지를 업로드하면 미리보기가 표시됩니다")

            st.divider()

            # 분석 버튼
            if st.session_state.uploaded_image:
                if st.button("🔍 재료 인식 시작", use_container_width=True, type="primary", disabled=st.session_state.is_processing):
                    st.session_state.recipe_result = None  # 새 분석 시 레시피 결과 초기화
                    st.session_state.is_processing = True

                    with st.spinner("🤖 AI가 냉장고 사진을 분석 중입니다. 잠깐만 기다려주세요..."):
                        try:
                            fmt = st.session_state.uploaded_image.name.split(".")[-1].lower()
                            b64 = encode_image_to_base64(st.session_state.uploaded_image)
                            result = analyze_image_with_nemotron(b64, fmt)
                            st.session_state.analysis_result = result
                        except ValueError as e:
                            st.error(f"❌ 이미지 오류: {str(e)}")
                        finally:
                            st.session_state.is_processing = False

                    st.rerun()

            # 분석 결과
            if st.session_state.analysis_result:
                st.divider()
                st.markdown("#### 📊 분석 결과")

                result = st.session_state.analysis_result
                if not result["success"]:
                    st.error(f"❌ 분석 실패: {result['error']}")
                    if result.get("finish_reason"):
                        st.warning(f"상태 코드: {result['finish_reason']}")
                    if result.get("raw_response"):
                        with st.expander("🔧 기술 정보", expanded=False):
                            st.code(result["raw_response"])
                else:
                    st.success("✅ 냉장고 재료 인식이 완료되었습니다!")

                    with st.expander("📝 AI 분석 결과 (상세)", expanded=False):
                        st.markdown(result["analysis_text"])

                    # 토큰 사용 정보 (더 명확하게)
                    st.markdown("---")
                    col1, col2, col3 = st.columns(3)
                    with col1:
                        st.metric("🤖 사용 모델", result["model"][:25] + "..." if len(result["model"]) > 25 else result["model"])
                    with col2:
                        total_tokens = result["prompt_tokens"] + result["completion_tokens"]
                        st.metric("🔢 토큰 사용량", f"{result['prompt_tokens']} + {result['completion_tokens']} = {total_tokens}")
                    with col3:
                        status_text = "✅ 완료" if result["finish_reason"] == "stop" else f"⚠️ {result['finish_reason']}"
                        st.metric("상태", status_text)

                    # 레시피 생성
                    st.divider()
                    st.markdown("#### 🍳 레시피 추천받기")

                    # 프로필의 기본 선호도 가져오기
                    user_prefs = st.session_state.user["profile"]["preferences"]

                    col1, col2, col3 = st.columns(3)
                    with col1:
                        cuisine = st.selectbox(
                            "요리 타입",
                            CUISINE_OPTIONS,
                            index=CUISINE_OPTIONS.index(user_prefs.get("cuisine", DEFAULT_CUISINE)),
                            help="프로필 설정에서 변경 가능"
                        )
                    with col2:
                        difficulty = st.selectbox(
                            "난이도",
                            DIFFICULTY_OPTIONS,
                            index=DIFFICULTY_OPTIONS.index(user_prefs.get("difficulty", DEFAULT_DIFFICULTY)),
                            help="프로필 설정에서 변경 가능"
                        )
                    with col3:
                        cooking_time = st.selectbox(
                            "조리 시간 (선택사항)",
                            ["상관없음"] + COOKING_TIME_OPTIONS,
                            index=0
                        )

                    servings = st.radio(
                        "인원",
                        SERVINGS_OPTIONS,
                        index=SERVINGS_OPTIONS.index(user_prefs.get("servings", DEFAULT_SERVINGS)),
                        horizontal=True,
                        help="프로필 설정에서 변경 가능"
                    )

                    if st.button("🚀 레시피 추천받기", use_container_width=True, type="primary", disabled=st.session_state.is_processing):
                        ingredients = parse_ingredients(result["analysis_text"])

                        if not ingredients:
                            st.error("❌ 재료 인식 오류: 재료를 찾을 수 없습니다.")
                        else:
                            st.session_state.is_processing = True
                            preferences = {
                                "cuisine": cuisine,
                                "difficulty": difficulty,
                                "cooking_time": cooking_time if cooking_time != "상관없음" else None,
                                "servings": servings
                            }

                            with st.spinner("👨‍🍳 AI가 맛있는 레시피를 준비 중입니다..."):
                                recipe_result = generate_recipes(ingredients, preferences)
                                st.session_state.recipe_result = recipe_result

                            st.session_state.is_processing = False
                            st.rerun()

                    # 레시피 결과
                    if st.session_state.recipe_result:
                        st.divider()
                        st.markdown("#### ✨ AI 추천 레시피")
                        recipe_res = st.session_state.recipe_result

                        if recipe_res["success"]:
                            st.success("✅ 레시피가 성공적으로 생성되었습니다!")

                            # 레시피 내용 표시
                            st.markdown(recipe_res["recipes_text"])

                            st.markdown("---")
                            st.markdown("#### 💾 레시피 저장 및 평가")

                            col1, col2, col3 = st.columns([1, 1, 1], gap="medium")

                            with col1:
                                st.markdown("**📝 메모 (선택사항)**")
                                notes = st.text_area("이 레시피에 대한 메모를 작성하세요", key="recipe_notes", height=80, help="조리 후 느낀 점, 개선 사항 등을 기록할 수 있습니다")

                            with col2:
                                st.markdown("**⭐ 평점**")
                                rating = st.slider("이 레시피를 평가해주세요", 1, 5, 3, key="recipe_rating", help="1별 = 별로, 5별 = 매우 좋음")
                                st.caption(f"현재 선택: {rating}점")

                            with col3:
                                st.markdown("**💾 저장**")
                                st.write("")  # 간격 조정
                                if st.button("💾 레시피 저장", use_container_width=True, type="primary"):
                                    save_recipe(email, recipe_res["recipes_text"], notes)
                                    st.success("✅ 레시피가 성공적으로 저장되었습니다!")

                                    # 레시피 ID 저장 및 평점 저장
                                    saved_recipes = load_saved_recipes(email)
                                    if saved_recipes:
                                        recipe_id = saved_recipes[-1]["id"]
                                        if rating:
                                            save_rating(email, recipe_id, rating, f"별점: {rating}/5")

                            st.markdown("---")

                            # 다운로드 버튼
                            col1, col2 = st.columns(2)
                            with col1:
                                st.download_button(
                                    "📥 텍스트로 다운로드",
                                    recipe_res["recipes_text"],
                                    f"recipe_{datetime.now().strftime('%Y%m%d_%H%M%S')}.txt",
                                    use_container_width=True
                                )

                            with col2:
                                st.caption(f"🤖 사용 토큰: {recipe_res.get('tokens', 0):,}개")
                        else:
                            st.error(f"❌ 레시피 생성 실패: {recipe_res['error']}")
                            st.info("💡 다시 시도해주세요. 문제가 계속되면 관리자에게 문의하세요.")


if __name__ == "__main__":
    if not API_KEY:
        st.error("❌ API 키 없음")
        st.stop()

    main()
