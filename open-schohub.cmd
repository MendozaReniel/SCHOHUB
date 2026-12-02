@echo off
setlocal EnableExtensions
title Open SchoHub
set "ROOT=%~dp0"
cd /d "%ROOT%"
set "JAR=%ROOT%target\schohub-backend-1.0.0.jar"

rem 0. Java is needed before anything else can start.
call "%ROOT%find-java.cmd"
if not defined JAVA_EXE (
  echo SchoHub needs Java 17 or newer before it can start.
  call "%ROOT%install-jdk.cmd"
  call "%ROOT%find-java.cmd"
)
if not defined JAVA_EXE (
  echo.
  echo   [x] No JDK 17 or newer was found.
  echo       Install one from https://adoptium.net/ and run this again.
  echo.
  pause
  exit /b 1
)

rem 1. Server already answering? Just open the browser.
curl -s -o nul --max-time 3 http://127.0.0.1:8080/api/health
if not errorlevel 1 goto open

rem 2. First run (no jar yet): build in a VISIBLE window, so the download
rem    progress and any error can actually be seen. Later runs start hidden.
if not exist "%JAR%" (
  echo.
  echo   First run: SchoHub has to be built before it can start.
  echo   A window will open and show the download progress. This needs an
  echo   internet connection the first time and can take a few minutes.
  echo.
  start "SchoHub - first run" "%ROOT%start-offline.cmd"
) else (
  echo Starting SchoHub...
  start "" /b wscript.exe "%ROOT%start-schohub-hidden.vbs"
)

rem 3. Wait up to 15 minutes: the first build can be slow on some connections.
set "WAITED=0"
:wait
curl -s -o nul --max-time 2 http://127.0.0.1:8080/api/health
if not errorlevel 1 goto open
ping -n 2 127.0.0.1 >nul
set /a WAITED+=1
if %WAITED% GEQ 900 goto failed
if %WAITED% EQU 20 echo   Still starting... building SchoHub for the first time.
if %WAITED% EQU 90 echo   Still starting... the first build downloads about 100 MB once.
if %WAITED% EQU 240 echo   Still starting... keep the build window open, it is not stuck.
goto wait

:failed
echo.
echo SchoHub did not start within 15 minutes.
echo Last lines of the log:
echo ------------------------------------------------------------
if exist "%ROOT%logs\autostart.log" (
  powershell -NoProfile -ExecutionPolicy Bypass -Command "Get-Content -LiteralPath '%ROOT%logs\autostart.log' -Tail 20"
) else (
  echo (no log yet - close any build window and run start-offline.cmd to see the error)
)
echo ------------------------------------------------------------
pause
exit /b 1

:open
start "" "http://localhost:8080"
exit /b 0
