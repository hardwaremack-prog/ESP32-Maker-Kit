@echo off
title ESP32 Maker Kit - New Project
if not exist "%USERPROFILE%\ESP32-Maker-Kit\scripts\esp32-new.ps1" (
  echo The kit isn't installed yet. Run "1 - Install or Update the Kit" first.
  pause & exit /b 1
)
set /p NAME=Project name (e.g. LightShow): 
echo Boards: heltec-v3  heltec-v4  nodemcu  esp32-s3  esp32-c3
set /p BOARD=Board [heltec-v3]: 
if "%BOARD%"=="" set "BOARD=heltec-v3"
powershell -NoProfile -ExecutionPolicy Bypass -File "%USERPROFILE%\ESP32-Maker-Kit\scripts\esp32-new.ps1" -Name "%NAME%" -Board "%BOARD%"
start "" "%USERPROFILE%\ESP32-Projects"
pause
