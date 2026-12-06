@echo off
title Restart OpenClaw
rem Task Scheduler needs admin rights to restart the gateway, so ask for them.
net session >nul 2>&1
if errorlevel 1 (
  powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
  exit /b
)
where openclaw >nul 2>nul || (echo OpenClaw is not installed on this PC. & pause & exit /b 1)
echo Restarting OpenClaw so it picks up new settings and skills...
call openclaw gateway stop
timeout /t 3 /nobreak >nul
call openclaw gateway start
echo Waiting for it to come up...
timeout /t 15 /nobreak >nul
call openclaw gateway status
echo.
echo If it says "Connectivity probe: ok" you're good. Message OpenClaw on Telegram to test it.
pause
