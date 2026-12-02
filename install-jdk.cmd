@echo off
rem ==================================================================
rem  Downloads a portable JDK 17 (Eclipse Temurin) into .tools so the
rem  launchers work on a PC that has no Java, or only an old Java 8.
rem  Nothing outside this project folder is changed. Needs internet.
rem
rem      install-jdk.cmd          asks before downloading
rem      install-jdk.cmd --yes    downloads without asking
rem ==================================================================
setlocal EnableExtensions
set "ROOT=%~dp0"
set "TARGET=%ROOT%.tools"
set "ZIP=%TARGET%\jdk17.zip"
set "URL=https://api.adoptium.net/v3/binary/latest/17/ga/windows/x64/jdk/hotspot/normal/eclipse"

echo.
echo   SchoHub needs a JDK 17 or newer to run.
echo   A portable copy (about 190 MB) can be downloaded into:
echo       %TARGET%
echo   It stays inside this project folder and changes nothing else on the PC.
echo.

if /i "%~1"=="--yes" goto download

set "ANSWER="
set /p "ANSWER=   Download it now? [Y/n]: "
if /i "%ANSWER%"=="n" exit /b 1
if /i "%ANSWER%"=="no" exit /b 1

:download
if not exist "%TARGET%" mkdir "%TARGET%"
echo.
echo   Downloading the JDK. This can take a few minutes.
curl -L --fail --progress-bar -o "%ZIP%" "%URL%"
if errorlevel 1 (
  echo.
  echo   [x] The download failed. Check the internet connection, or install
  echo       JDK 17 yourself from https://adoptium.net/ and run this again.
  del "%ZIP%" >nul 2>&1
  exit /b 1
)

echo.
echo   Extracting...
powershell -NoProfile -ExecutionPolicy Bypass -Command "Expand-Archive -LiteralPath '%ZIP%' -DestinationPath '%TARGET%' -Force"
if errorlevel 1 (
  echo   [x] The JDK could not be unzipped.
  del "%ZIP%" >nul 2>&1
  exit /b 1
)

del "%ZIP%" >nul 2>&1
echo   Done. The JDK is now in %TARGET%.
exit /b 0
