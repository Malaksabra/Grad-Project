@echo off
rem Starts the voice recorder (if it is not running yet) and opens its page.
rem Keep the black "Voice recorder" window open while recording.
cd /d "%~dp0..\.."
set "PY=%LOCALAPPDATA%\Programs\Python\Python312\python.exe"
if not exist "%PY%" set "PY=python"
powershell -NoProfile -Command "try { Invoke-WebRequest -UseBasicParsing http://127.0.0.1:8765/api/phrases -TimeoutSec 2 | Out-Null; exit 0 } catch { exit 1 }"
if errorlevel 1 (
  start "Voice recorder - keep this window open" "%PY%" tool\voice_recorder\server.py
  timeout /t 2 /nobreak >nul
)
start "" http://localhost:8765
