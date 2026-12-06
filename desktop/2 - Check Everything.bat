@echo off
title ESP32 Maker Kit - Doctor
if exist "%USERPROFILE%\ESP32-Maker-Kit\scripts\kit-doctor.ps1" (
  powershell -NoProfile -ExecutionPolicy Bypass -File "%USERPROFILE%\ESP32-Maker-Kit\scripts\kit-doctor.ps1"
) else (
  echo The kit isn't installed yet. Run "1 - Install or Update the Kit" first.
)
pause
