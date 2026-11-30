@echo off
setlocal
title Open SchoHub
set "ROOT=%~dp0"
cd /d "%ROOT%"

rem 1. Server already answering? Just open the browser.
curl -s -o nul --max-time 3 http://127.0.0.1:8080/api/health
if not errorlevel 1 goto open

rem 2. Not running: start it in the background, the same way the Windows
rem    Startup shortcut does, so it keeps running on its own.
echo Starting SchoHub...
start "" /b wscript.exe "%ROOT%start-schohub-hidden.vbs"

rem 3. Wait up to 60 seconds for the site to answer.
set "WAITED=0"
:wait
curl -s -o nul --max-time 2 http://127.0.0.1:8080/api/health
if not errorlevel 1 goto open
ping -n 2 127.0.0.1 >nul
set /a WAITED+=2
if %WAITED% LSS 60 goto wait

echo.
echo SchoHub did not start. See logs\autostart.log for the reason.
pause
exit /b 1

:open
start "" "http://localhost:8080"
exit /b 0
