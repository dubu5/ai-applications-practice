@echo off
REM Quiz Leaderboard Command - Windows batch wrapper
REM Usage: quiz-leaderboard.cmd [--player "name"] [--period daily|weekly|all] [--category category] [--limit 100]

setlocal enabledelayedexpansion
cd /d "%~dp0..\.."

powershell -NoProfile -ExecutionPolicy Bypass -Command "& '.\\.claude\\commands\\quiz-leaderboard.ps1' %*"
pause
