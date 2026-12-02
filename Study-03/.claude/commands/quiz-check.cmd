@echo off
REM Quiz Check Command - Windows batch wrapper
REM Usage: quiz-check.cmd [--strict]

setlocal enabledelayedexpansion
cd /d "%~dp0..\.."

powershell -NoProfile -ExecutionPolicy Bypass -Command "& '.\\.claude\\commands\\quiz-check.ps1' %*"
pause
