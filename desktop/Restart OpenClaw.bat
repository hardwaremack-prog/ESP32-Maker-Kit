@echo off
title Restart OpenClaw
where openclaw >nul 2>nul || (echo OpenClaw is not installed on this PC. & pause & exit /b 1)
echo Restarting OpenClaw so it picks up new settings and skills...
call openclaw gateway stop
timeout /t 3 /nobreak >nul
call openclaw gateway start
timeout /t 5 /nobreak >nul
call openclaw gateway status
echo.
echo Done. Message OpenClaw on Telegram to test it.
pause
