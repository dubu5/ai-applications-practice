@echo off
chcp 65001 >nul
set PYTHONUTF8=1
cd /d "%~dp0"
title PDF 요약 AI 서버 (포트 8766)

where python >nul 2>nul
if errorlevel 1 (
    echo [오류] Python 을 찾을 수 없어요. Python 3 을 설치한 뒤 다시 실행해 주세요.
    pause
    exit /b 1
)

echo PDF 요약 AI 서버를 시작합니다. 잠시 후 브라우저가 열려요.
start "" cmd /c "timeout /t 2 /nobreak >nul & start http://localhost:8766"
python server_pdf.py

echo.
echo 서버가 종료되었어요.
pause
