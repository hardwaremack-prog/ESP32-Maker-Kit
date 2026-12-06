@echo off
title ESP32 Maker Kit - Installer
echo.
echo  ESP32 Maker Kit
echo  Sets up ESP32 compiling, flashing and GitHub publishing on this PC,
echo  and teaches OpenClaw how to use it.
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1" %*
echo.
pause
