@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0..\scripts\gh-publish.ps1" %*
