@echo off
for %%P in (
  "%LOCALAPPDATA%\Programs\LM Studio\LM Studio.exe"
  "%ProgramFiles%\LM Studio\LM Studio.exe"
  "%ProgramFiles%\AMD\ai_bundle\lmstudio\lm studio\LM Studio.exe"
) do if exist %%P ( start "" %%P & exit /b )
echo LM Studio not found. Get it free from https://lmstudio.ai
pause
