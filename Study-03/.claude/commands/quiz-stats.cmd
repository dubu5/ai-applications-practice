@echo off
REM Quiz Stats Command - Windows batch wrapper
REM Usage: quiz-stats.cmd [--player "name"] [--period daily|weekly|all] [--category category]

setlocal enabledelayedexpansion
cd /d "%~dp0..\.."

powershell -NoProfile -ExecutionPolicy Bypass -Command "& '.\\.claude\\commands\\quiz-stats.ps1' %*"
pause
