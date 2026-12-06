@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0..\scripts\esp32-build.ps1" %*
