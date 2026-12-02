@echo off
rem ==================================================================
rem  Starts SchoHub from the built jar. Works on a PC that has never
rem  run this project before:
rem    - finds any JDK 17+ (bundled .tools, JAVA_HOME, or PATH)
rem    - offers to download a portable JDK when none is found
rem    - builds the jar with the Maven wrapper when it is missing
rem
rem      start-offline.cmd           normal start
rem      start-offline.cmd --auto    no questions (used by autostart)
rem ==================================================================
setlocal EnableExtensions
set "ROOT=%~dp0"
cd /d "%ROOT%"
set "JAR=%ROOT%target\schohub-backend-1.0.0.jar"
set "AUTO=0"
set "JAVA_ARGS=%*"
if /i "%~1"=="--auto" (
  set "AUTO=1"
  set "JAVA_ARGS="
)

rem If SchoHub is already serving, do not start a second copy on the same port.
curl -s -o nul --max-time 3 http://127.0.0.1:8080/api/health
if not errorlevel 1 (
  echo SchoHub is already running. Open http://localhost:8080 in your browser.
  if "%AUTO%"=="0" start "" "http://localhost:8080"
  exit /b 0
)

call "%ROOT%find-java.cmd"
if not defined JAVA_EXE (
  if "%AUTO%"=="1" (
    call "%ROOT%install-jdk.cmd" --yes
  ) else (
    call "%ROOT%install-jdk.cmd"
  )
  call "%ROOT%find-java.cmd"
)
if not defined JAVA_EXE (
  echo.
  echo   [x] No JDK 17 or newer was found.
  echo       Install one from https://adoptium.net/ and run this script again.
  if "%AUTO%"=="0" pause
  exit /b 1
)

if not exist "%JAR%" (
  if exist "%ROOT%mvnw.cmd" (
    echo.
    echo   First run: building SchoHub. This downloads the libraries once
    echo   and needs an internet connection.
    call "%ROOT%mvnw.cmd" -q -DskipTests -f "%ROOT%pom.xml" package
  )
)
if not exist "%JAR%" (
  echo.
  echo   [x] The jar could not be built.
  echo       Build it once with run-backend.cmd, or: mvnw.cmd -DskipTests package
  if "%AUTO%"=="0" pause
  exit /b 1
)

echo.
echo Starting SchoHub with %JAVA_HOME%
echo Open http://localhost:8080 in your browser. Press Ctrl+C to stop.
echo.
"%JAVA_EXE%" -jar "%JAR%" %JAVA_ARGS%
endlocal
