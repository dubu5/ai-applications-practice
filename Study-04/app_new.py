#!/usr/bin/env python3
"""냉장고 재료 인식 웹 애플리케이션 - Gemma 모델 + 재시도 로직"""

import streamlit as st
import requests
import base64
import json
import time
from pathlib import Path
import os
from dotenv import load_dotenv
import pandas as pd
from datetime import datetime
from PIL import Image

st.set_page_config(page_title="냉장고 재료 인식", page_icon="🧊", layout="wide")

load_dotenv()
API_KEY = os.getenv("OPENROUTER_API_KEY")
API_URL = "https://openrouter.ai/api/v1/chat/completions"

if "analysis_result" not in st.session_state:
    st.session_state.analysis_result = None
if "uploaded_image" not in st.session_state:
    st.session_state.uploaded_image = None


def encode_image_to_base64(image_file):
    """이미지를 Base64로 인코딩"""
    return base64.b64encode(image_file.read()).decode('utf-8')


def validate_image(image_file):
    """이미지 파일 검증"""
    allowed_formats = ["png", "jpg", "jpeg", "webp"]
    max_size = 20 * 1024 * 1024

    if image_file.size > max_size:
        return False, f"파일 크기 초과 (최대 20MB)"

    file_ext = image_file.name.split(".")[-1].lower()
    if file_ext not in allowed_formats:
        return False, f"지원하지 않는 형식 (지원: PNG, JPG, JPEG, WebP)"

    return True, "OK"


def analyze_image_with_retry(base64_image: str, image_format: str):
    """재시도 로직이 포함된 이미지 분석"""

    if image_format.lower() == "jpg":
        image_format = "jpeg"

    data_uri = f"data:image/{image_format};base64,{base64_image}"

    prompt = """냉장고 사진입니다. 보이는 모든 재료를 나열하세요.

형식:
재료명: [이름]
상태: [신선/상함/알 수 없음]
수량: [수량]
위치: [위치]

---

모든 항목을 위 형식으로 구분하세요."""

    headers = {
        "Authorization": f"Bearer {API_KEY}",
        "Content-Type": "application/json"
    }

    models = ["google/gemma-4-31b-it:free", "openrouter/free"]
    max_retries = 3

    for model_idx, model in enumerate(models):
        st.info(f"📊 모델: {model}")

        for attempt in range(max_retries):
            payload = {
                "model": model,
                "messages": [
                    {
                        "role": "user",
                        "content": [
                            {"type": "text", "text": prompt},
                            {"type": "image_url", "image_url": {"url": data_uri}}
                        ]
                    }
                ],
                "temperature": 0.5,
                "max_tokens": 2000
            }

            try:
                response = requests.post(API_URL, json=payload, headers=headers, timeout=60)

                if response.status_code == 200:
                    result = response.json()
                    analysis_text = result["choices"][0]["message"]["content"]

                    return {
                        "success": True,
                        "analysis_text": analysis_text,
                        "model": model,
                        "prompt_tokens": result["usage"]["prompt_tokens"],
                        "completion_tokens": result["usage"]["completion_tokens"],
                        "finish_reason": result["choices"][0]["finish_reason"]
                    }

                elif response.status_code == 429:
                    if attempt < max_retries - 1:
                        with st.spinner(f"⏳ 429 오류 - 5초 대기 중... (시도 {attempt + 1}/{max_retries})"):
                            time.sleep(5)
                        continue
                    else:
                        st.error(f"❌ 429 오류: {max_retries}회 재시도 후 실패")
                        return {"success": False, "error": "레이트 제한"}

                elif response.status_code == 404:
                    st.warning(f"⚠️ 모델 없음: {model}")
                    break
                else:
                    st.error(f"❌ API 오류: {response.status_code}")
                    return {"success": False, "error": f"상태 {response.status_code}"}

            except requests.exceptions.Timeout:
                if attempt < max_retries - 1:
                    with st.spinner(f"⏳ 타임아웃 - 5초 대기 중... (시도 {attempt + 1}/{max_retries})"):
                        time.sleep(5)
                    continue
                else:
                    return {"success": False, "error": "타임아웃"}

            except Exception as e:
                if attempt < max_retries - 1:
                    with st.spinner(f"⏳ 오류 - 5초 대기 중... (시도 {attempt + 1}/{max_retries})"):
                        time.sleep(5)
                    continue
                else:
                    return {"success": False, "error": str(e)}

    return {"success": False, "error": "모든 모델 실패"}


def parse_ingredients(analysis_text: str):
    """재료 목록 파싱"""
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


# UI
st.title("🧊 냉장고 재료 인식 AI")

col1, col2 = st.columns([1, 1], gap="large")

with col1:
    st.subheader("📸 이미지 업로드")
    uploaded_file = st.file_uploader("냉장고 사진을 선택하세요", type=["png", "jpg", "jpeg", "webp"])

    if uploaded_file:
        is_valid, msg = validate_image(uploaded_file)
        if is_valid:
            st.session_state.uploaded_image = uploaded_file
            st.success("✅ 준비됨")
        else:
            st.error(f"❌ {msg}")

with col2:
    st.subheader("👁️ 미리보기")
    if st.session_state.uploaded_image:
        try:
            img = Image.open(st.session_state.uploaded_image)
            st.image(img, width=400)
        except:
            st.error("이미지 오류")

st.divider()

if st.session_state.uploaded_image:
    if st.button("🚀 재료 인식 시작", use_container_width=True, type="primary"):
        fmt = st.session_state.uploaded_image.name.split(".")[-1].lower()
        b64 = encode_image_to_base64(st.session_state.uploaded_image)
        result = analyze_image_with_retry(b64, fmt)
        st.session_state.analysis_result = result
        st.rerun()
else:
    st.info("📸 이미지를 업로드하세요")

st.divider()

if st.session_state.analysis_result:
    result = st.session_state.analysis_result

    if result["success"]:
        st.success("✅ 분석 완료!")

        st.subheader("📝 분석 결과")
        st.markdown(result["analysis_text"])

        st.metric("모델", result["model"])
        st.metric("토큰", result["prompt_tokens"] + result["completion_tokens"])

        ingredients = parse_ingredients(result["analysis_text"])

        if ingredients:
            st.subheader("🥬 인식된 재료")
            df = pd.DataFrame(ingredients)
            st.dataframe(df, use_container_width=True, hide_index=True)

            json_data = {
                "timestamp": datetime.now().isoformat(),
                "model": result["model"],
                "ingredients": ingredients,
                "tokens": result["prompt_tokens"] + result["completion_tokens"]
            }

            st.download_button(
                "📥 JSON 다운로드",
                json.dumps(json_data, ensure_ascii=False, indent=2),
                f"analysis_{datetime.now().strftime('%Y%m%d_%H%M%S')}.json"
            )
    else:
        st.error(f"❌ {result['error']}")

if not API_KEY:
    st.error("❌ API 키 없음")
    st.stop()
