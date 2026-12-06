@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0..\scripts\esp32-flash.ps1" %*
