@echo off
rem Opens OpenClaw's config in Notepad. A backup from before the Qwen4 switch is openclaw.json.pre-qwen4
start "" notepad "%USERPROFILE%\.openclaw\openclaw.json"
