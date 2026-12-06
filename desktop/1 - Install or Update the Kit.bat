@echo off
title ESP32 Maker Kit - Install / Update
echo Downloading the latest ESP32 Maker Kit from GitHub...
set "DL=%TEMP%\ESP32-Maker-Kit"
if exist "%DL%" rmdir /s /q "%DL%"
mkdir "%DL%"
powershell -NoProfile -Command "Invoke-WebRequest 'https://github.com/hardwaremack-prog/ESP32-Maker-Kit/archive/refs/heads/main.zip' -OutFile '%DL%\kit.zip'; Expand-Archive '%DL%\kit.zip' '%DL%' -Force"
if not exist "%DL%\ESP32-Maker-Kit-main\install.bat" (
  echo Download failed. Check your internet connection and try again.
  pause
  exit /b 1
)
call "%DL%\ESP32-Maker-Kit-main\install.bat"
