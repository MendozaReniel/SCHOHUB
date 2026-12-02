@echo off
rem ==================================================================
rem  Publishes the running SchoHub to a public https address, so a
rem  classmate, instructor or phone can open the site from anywhere
rem  without downloading or installing anything.
rem
rem  How it works: Cloudflare's free "quick tunnel" opens an outbound
rem  connection from THIS PC to Cloudflare and gives back a link like
rem  https://random-words.trycloudflare.com. Nothing is opened on the
rem  router and Windows Firewall is not touched.
rem
rem      share-to-internet.cmd    start sharing, print the link
rem      share-to-internet.cmd --stop   stop all tunnels (cloudflared)
rem
rem  Close this window or press a key to stop sharing.
rem ==================================================================
setlocal EnableExtensions
set "ROOT=%~dp0"
cd /d "%ROOT%"
set "CF=%ROOT%.tools\cloudflared.exe"
set "LOG=%ROOT%logs\tunnel.log"
set "CFURL=https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-windows-amd64.exe"

if /i "%~1"=="--stop" goto stop

if not exist "%ROOT%logs" mkdir "%ROOT%logs" >nul 2>&1
if not exist "%ROOT%.tools" mkdir "%ROOT%.tools" >nul 2>&1

rem 1. The site must be running locally first.
curl -s -o nul --max-time 3 http://127.0.0.1:8080/api/health
if not errorlevel 1 goto serverok
echo   SchoHub is not running yet. Starting it now...
call "%ROOT%open-schohub.cmd"
curl -s -o nul --max-time 3 http://127.0.0.1:8080/api/health
if errorlevel 1 (
  echo.
  echo   [x] SchoHub is not answering on port 8080, so there is nothing to share.
  echo       Run start-offline.cmd in a visible window to see the error.
  pause
  exit /b 1
)

:serverok
rem 2. Get cloudflared once (about 35 MB into .tools).
if exist "%CF%" goto havetool
echo.
echo   First time only: downloading cloudflared into .tools ^(about 35 MB^)...
curl -L --fail --progress-bar -o "%CF%" "%CFURL%"
if errorlevel 1 (
  echo.
  echo   [x] The download failed. Check the internet connection and try again,
  echo       or download it yourself from https://github.com/cloudflare/cloudflared/releases
  del "%CF%" >nul 2>&1
  pause
  exit /b 1
)

:havetool
rem 3. Start the tunnel in the background and read the public address from its log.
if exist "%LOG%" del "%LOG%" >nul 2>&1
start "" /b "%CF%" tunnel --url http://127.0.0.1:8080 --no-autoupdate > "%LOG%" 2>&1

set "PUBLIC="
set "WAITED=0"
:waitlink
if exist "%LOG%" (
  for /f "usebackq delims=" %%u in (`powershell -NoProfile -Command "try { (Select-String -LiteralPath '%LOG%' -Pattern 'https://[a-z0-9-]+\.trycloudflare\.com' -AllMatches).Matches[0].Value } catch { }"`) do set "PUBLIC=%%u"
)
if defined PUBLIC goto ready
ping -n 2 127.0.0.1 >nul
set /a WAITED+=2
if %WAITED% LSS 60 goto waitlink

echo.
echo   [x] Cloudflare did not return a link.
echo       If the log below says 429, too many quick tunnels were opened in a
 echo       short time: wait a minute and run this again.
echo ------------------------------------------------------------
powershell -NoProfile -ExecutionPolicy Bypass -Command "Get-Content -LiteralPath '%LOG%' -Tail 15" 2>nul
echo ------------------------------------------------------------
pause
exit /b 1

:ready
rem 4. The Cloudflare name needs a few seconds before it answers.
echo.
echo   Link created: %PUBLIC%
echo   Waiting for it to answer (the name takes a few seconds)...
set "TRIES=0"
rem Give Cloudflare time to publish the name in DNS before probing it.
ping -n 12 127.0.0.1 >nul
:probe
curl -s -o nul --max-time 10 "%PUBLIC%/api/health"
if not errorlevel 1 goto live
ping -n 3 127.0.0.1 >nul
set /a TRIES+=1
if %TRIES% LSS 15 goto probe
echo   [!] The link was created but is still warming up.
echo       Wait a few seconds, open it once yourself, then share it.
goto box
:live
echo   The link answers correctly.
:box
echo.
echo ==================================================================
echo   Send this link - it opens on any phone or PC, anywhere:
echo.
echo        %PUBLIC%
echo.
echo   - The site is served by THIS PC, so keep it on and online.
echo   - The link is new every time; closing this window stops it.
echo   - Anyone with the link can open the site, so share it for a
echo     demo only, then stop it.
echo ==================================================================
echo.
echo Press any key to stop sharing (or just close this window)...
pause >nul
goto stop

:stop
taskkill /f /im cloudflared.exe >nul 2>&1
echo   Sharing stopped. The public link no longer works.
exit /b 0
