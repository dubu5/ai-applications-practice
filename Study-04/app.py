#!/usr/bin/env python3
"""
냉장고 재료 인식 웹 애플리케이션 - 1단계 (이미지 인식)
Streamlit을 사용한 웹 인터페이스
"""

import streamlit as st
import requests
import base64
import json
from pathlib import Path
import os
from dotenv import load_dotenv
import pandas as pd
from datetime import datetime
import io
from PIL import Image

# 페이지 설정
st.set_page_config(
    page_title="냉장고 재료 인식",
    page_icon="🧊",
    layout="wide",
    initial_sidebar_state="expanded"
)

# 스타일 설정
st.markdown("""
    <style>
    .main {
        padding: 2rem;
    }
    .stTabs [data-baseweb="tab-list"] button {
        font-size: 1.1rem;
        padding: 1rem;
    }
    </style>
    """, unsafe_allow_html=True)

# 환경 변수 로드
load_dotenv()
API_KEY = os.getenv("OPENROUTER_API_KEY")
API_URL = "https://openrouter.ai/api/v1/chat/completions"

# 세션 상태 초기화
if "analysis_result" not in st.session_state:
    st.session_state.analysis_result = None
if "uploaded_image" not in st.session_state:
    st.session_state.uploaded_image = None
if "analysis_history" not in st.session_state:
    st.session_state.analysis_history = []


def encode_image_to_base64(image_file) -> str:
    """이미지 파일을 Base64로 인코딩"""
    image_bytes = image_file.read()
    return base64.b64encode(image_bytes).decode('utf-8')


def validate_image(image_file) -> tuple[bool, str]:
    """이미지 파일 검증"""
    allowed_formats = ["png", "jpg", "jpeg", "webp"]
    max_size = 20 * 1024 * 1024  # 20MB

    # 파일 크기 확인
    if image_file.size > max_size:
        return False, f"파일 크기가 너무 큽니다. (최대: 20MB, 현재: {image_file.size / 1024 / 1024:.1f}MB)"

    # 파일 형식 확인
    file_ext = image_file.name.split(".")[-1].lower()
    if file_ext not in allowed_formats:
        return False, f"지원하지 않는 형식입니다. (지원: PNG, JPG, JPEG, WebP)"

    return True, "OK"


def analyze_image_with_nemotron(base64_image: str, image_format: str) -> dict:
    """OpenRouter의 Nemotron VL 모델로 이미지 분석"""

    # 데이터 URI 형식으로 변환
    data_uri = f"data:image/{image_format};base64,{base64_image}"

    # 프롬프트 작성
    prompt = """냉장고 내부 사진입니다. 보이는 모든 재료와 식품을 상세하게 나열해주세요. 각 항목을 다음 형식으로 작성해주세요:

- 재료명: [구체적 이름]
- 상태: [신선/상함/알 수 없음]
- 수량: [대략의 수량 또는 개/봉지 등]
- 위치: [냉장고 내 위치]

모든 보이는 항목을 빠짐없이 작성해주세요."""

    # API 요청 본문
    payload = {
        "model": "nvidia/nemotron-3.5-super-vl:free",
        "messages": [
            {
                "role": "user",
                "content": [
                    {
                        "type": "text",
                        "text": prompt
                    },
                    {
                        "type": "image_url",
                        "image_url": {
                            "url": data_uri
                        }
                    }
                ]
            }
        ],
        "temperature": 0.5,
        "max_tokens": 2000
    }

    # 요청 헤더
    headers = {
        "Authorization": f"Bearer {API_KEY}",
        "Content-Type": "application/json",
        "HTTP-Referer": "https://refrigerator-recipe-app.example.com",
        "X-Title": "Refrigerator-Recipe-Assistant"
    }

    try:
        response = requests.post(API_URL, json=payload, headers=headers, timeout=60)
        response.raise_for_status()

        result = response.json()
        analysis_text = result["choices"][0]["message"]["content"]

        return {
            "success": True,
            "analysis_text": analysis_text,
            "model": result.get("model", "nvidia/nemotron-3.5-super-vl:free"),
            "prompt_tokens": result["usage"]["prompt_tokens"],
            "completion_tokens": result["usage"]["completion_tokens"],
            "finish_reason": result["choices"][0]["finish_reason"]
        }

    except requests.exceptions.Timeout:
        return {"success": False, "error": "요청 시간 초과 (60초). 다시 시도해주세요."}
    except requests.exceptions.HTTPError as e:
        if response.status_code == 429:
            return {"success": False, "error": "API 요청 한계 도달. 잠시 후 다시 시도해주세요."}
        elif response.status_code == 401:
            return {"success": False, "error": "API 키가 유효하지 않습니다."}
        else:
            return {"success": False, "error": f"API 오류: {response.status_code}"}
    except Exception as e:
        return {"success": False, "error": f"오류 발생: {str(e)}"}


def parse_ingredients(analysis_text: str) -> list:
    """분석 결과에서 재료 목록 추출 및 구조화"""
    ingredients = []
    lines = analysis_text.split("\n")

    current_item = {}

    for line in lines:
        line = line.strip()

        if "재료명:" in line:
            if current_item:
                ingredients.append(current_item)
            current_item = {
                "name": line.replace("재료명:", "").replace("-", "").strip(),
                "condition": "",
                "quantity": "",
                "location": "",
                "confidence": 0.85
            }
        elif "상태:" in line:
            current_item["condition"] = line.replace("상태:", "").replace("-", "").strip()
        elif "수량:" in line:
            current_item["quantity"] = line.replace("수량:", "").replace("-", "").strip()
        elif "위치:" in line:
            current_item["location"] = line.replace("위치:", "").replace("-", "").strip()

    if current_item:
        ingredients.append(current_item)

    return [item for item in ingredients if item["name"]]


def display_results(result: dict):
    """분석 결과 표시"""

    if not result["success"]:
        st.error(f"❌ {result['error']}")
        return

    st.success("✅ 분석 완료!")

    # 분석 결과 텍스트
    with st.expander("📝 AI 분석 원본 결과", expanded=False):
        st.markdown(result["analysis_text"])

    # 통계 정보
    col1, col2, col3, col4 = st.columns(4)
    with col1:
        st.metric("모델", "Nemotron VL")
    with col2:
        st.metric("입력 토큰", result["prompt_tokens"])
    with col3:
        st.metric("출력 토큰", result["completion_tokens"])
    with col4:
        st.metric("완료 상태", result["finish_reason"])

    # 재료 목록 추출
    ingredients = parse_ingredients(result["analysis_text"])

    if ingredients:
        st.subheader("🥬 인식된 재료 목록")

        # 데이터프레임 생성
        df = pd.DataFrame(ingredients)

        # 테이블 표시
        st.dataframe(
            df,
            column_config={
                "name": st.column_config.TextColumn("재료명", width=150),
                "condition": st.column_config.SelectboxColumn(
                    "상태",
                    options=["신선", "상함", "알 수 없음"],
                    width=100
                ),
                "quantity": st.column_config.TextColumn("수량", width=120),
                "location": st.column_config.TextColumn("위치", width=150),
                "confidence": st.column_config.ProgressColumn(
                    "신뢰도",
                    min_value=0.0,
                    max_value=1.0,
                    width=100
                )
            },
            use_container_width=True,
            hide_index=True
        )

        # JSON 형식 다운로드
        json_data = {
            "timestamp": datetime.now().isoformat(),
            "model": result["model"],
            "total_items": len(ingredients),
            "ingredients": ingredients,
            "statistics": {
                "prompt_tokens": result["prompt_tokens"],
                "completion_tokens": result["completion_tokens"],
                "total_tokens": result["prompt_tokens"] + result["completion_tokens"]
            }
        }

        col1, col2 = st.columns(2)
        with col1:
            st.download_button(
                label="📥 JSON으로 다운로드",
                data=json.dumps(json_data, ensure_ascii=False, indent=2),
                file_name=f"ingredients_{datetime.now().strftime('%Y%m%d_%H%M%S')}.json",
                mime="application/json"
            )
        with col2:
            csv_data = df.to_csv(index=False, encoding="utf-8-sig")
            st.download_button(
                label="📥 CSV로 다운로드",
                data=csv_data,
                file_name=f"ingredients_{datetime.now().strftime('%Y%m%d_%H%M%S')}.csv",
                mime="text/csv"
            )

        # 세션 히스토리에 저장
        st.session_state.analysis_history.append({
            "timestamp": datetime.now().isoformat(),
            "ingredients_count": len(ingredients),
            "total_tokens": result["prompt_tokens"] + result["completion_tokens"]
        })


# 메인 UI
def main():
    st.title("🧊 냉장고 재료 인식 AI")
    st.markdown("**1단계: 냉장고 사진을 업로드하고 재료를 자동으로 인식합니다**")

    # 사이드바
    with st.sidebar:
        st.header("⚙️ 설정")

        st.subheader("📊 분석 히스토리")
        if st.session_state.analysis_history:
            history_df = pd.DataFrame(st.session_state.analysis_history)
            st.dataframe(history_df, use_container_width=True, hide_index=True)

            if st.button("🗑️ 히스토리 초기화"):
                st.session_state.analysis_history = []
                st.rerun()
        else:
            st.info("분석 이력이 없습니다.")

        st.divider()

        st.subheader("ℹ️ 정보")
        st.info("""
        **AI 모델**: nvidia/nemotron-3.5-super-vl:free

        **지원 형식**: PNG, JPG, JPEG, WebP

        **파일 크기**: 최대 20MB

        **응답 시간**: 약 4-6초
        """)

    # 메인 콘텐츠
    col1, col2 = st.columns([1, 1], gap="large")

    with col1:
        st.subheader("📸 이미지 업로드")

        # 파일 업로더
        uploaded_file = st.file_uploader(
            "냉장고 사진을 업로드하세요",
            type=["png", "jpg", "jpeg", "webp"],
            help="PNG, JPG, JPEG, WebP 형식 지원 (최대 20MB)"
        )

        if uploaded_file is not None:
            # 파일 검증
            is_valid, message = validate_image(uploaded_file)

            if is_valid:
                st.session_state.uploaded_image = uploaded_file
                st.success("✅ 파일이 준비되었습니다")
            else:
                st.error(f"❌ {message}")
                st.session_state.uploaded_image = None

    with col2:
        st.subheader("👁️ 미리보기")

        if st.session_state.uploaded_image is not None:
            try:
                image = Image.open(st.session_state.uploaded_image)
                st.image(
                    image,
                    caption=st.session_state.uploaded_image.name,
                    use_column_width=True
                )
            except Exception as e:
                st.error(f"이미지를 표시할 수 없습니다: {str(e)}")

    st.divider()

    # 분석 버튼
    if st.session_state.uploaded_image is not None:
        if st.button("🚀 재료 인식 시작", use_container_width=True, type="primary"):
            with st.spinner("🤖 AI가 냉장고를 분석 중입니다... (약 4-6초 소요)"):
                # 이미지 형식 추출
                image_format = st.session_state.uploaded_image.name.split(".")[-1].lower()
                if image_format == "jpg":
                    image_format = "jpeg"

                # 이미지를 Base64로 인코딩
                base64_image = encode_image_to_base64(st.session_state.uploaded_image)

                # API 호출
                result = analyze_image_with_nemotron(base64_image, image_format)

                # 결과 저장
                st.session_state.analysis_result = result

            st.rerun()
    else:
        st.info("📸 이미지를 업로드하면 분석을 시작할 수 있습니다")

    st.divider()

    # 분석 결과 표시
    if st.session_state.analysis_result is not None:
        st.subheader("📊 분석 결과")
        display_results(st.session_state.analysis_result)

        # 초기화 버튼
        if st.button("🔄 새로운 이미지 분석", use_container_width=True):
            st.session_state.uploaded_image = None
            st.session_state.analysis_result = None
            st.rerun()


if __name__ == "__main__":
    # API 키 확인
    if not API_KEY:
        st.error("❌ API 키를 찾을 수 없습니다. .env 파일을 확인해주세요.")
        st.stop()

    main()
