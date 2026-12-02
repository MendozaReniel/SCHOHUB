@echo off
setlocal EnableExtensions
title Open SchoHub
set "ROOT=%~dp0"
cd /d "%ROOT%"

rem 0. Java is needed before anything else can start.
call "%ROOT%find-java.cmd"
if not defined JAVA_EXE (
  echo SchoHub needs Java 17 or newer before it can start.
  call "%ROOT%install-jdk.cmd"
  call "%ROOT%find-java.cmd"
  if not defined JAVA_EXE exit /b 1
)

rem 1. Server already answering? Just open the browser.
curl -s -o nul --max-time 3 http://127.0.0.1:8080/api/health
if not errorlevel 1 goto open

rem 2. Not running: start it in the background, the same way the Windows
rem    Startup shortcut does, so it keeps running on its own.
echo Starting SchoHub...
start "" /b wscript.exe "%ROOT%start-schohub-hidden.vbs"

rem 3. Wait up to 3 minutes: the first run on a new PC may still build the jar.
set "WAITED=0"
:wait
curl -s -o nul --max-time 2 http://127.0.0.1:8080/api/health
if not errorlevel 1 goto open
ping -n 2 127.0.0.1 >nul
set /a WAITED+=2
if %WAITED% LSS 180 goto wait

echo.
echo SchoHub did not start. Last lines of logs\autostart.log:
echo ------------------------------------------------------------
if exist "%ROOT%logs\autostart.log" (
  powershell -NoProfile -ExecutionPolicy Bypass -Command "Get-Content -LiteralPath '%ROOT%logs\autostart.log' -Tail 15"
) else (
  echo (no log yet - run start-offline.cmd to see the error directly)
)
echo ------------------------------------------------------------
pause
exit /b 1

:open
start "" "http://localhost:8080"
exit /b 0
