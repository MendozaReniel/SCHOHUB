@echo off
rem ==================================================================
rem  Locates a JDK 17 or newer and hands it back to the calling script:
rem
rem      call "%~dp0find-java.cmd"
rem      if not defined JAVA_EXE ( echo no java )
rem
rem  Search order:
rem    1. .tools\jdk-17.0.21+9   (portable JDK, downloaded by install-jdk.cmd)
rem    2. .tools\jdk17           (any other extracted JDK in .tools)
rem    3. %JAVA_HOME%
rem    4. every java.exe on PATH
rem  Sets JAVA_HOME and JAVA_EXE, or leaves both empty when nothing fits.
rem ==================================================================
setlocal EnableExtensions

set "JH="
set "JE="

rem  Any folder that install-jdk.cmd extracted here, whatever version
rem  the download happened to be (the name includes the build number).
for /d %%D in ("%~dp0.tools\jdk*") do (
    if not defined JE call :try "%%~fD"
)
if defined JE goto done
if defined JAVA_HOME call :try "%JAVA_HOME%"
if defined JE goto done

for /f "delims=" %%J in ('where java 2^>nul') do (
    if not defined JE call :try "%%~dpJ.."
)

:done
endlocal & set "JAVA_HOME=%JH%" & set "JAVA_EXE=%JE%"
exit /b 0

rem ------------------------------------------------------------------
rem  :try <candidate JDK home>
rem ------------------------------------------------------------------
:try
set "CAND=%~1"
if "%CAND%"=="" exit /b
if not exist "%CAND%\bin\java.exe" exit /b
call :major "%CAND%\bin\java.exe"
if not defined MAJOR exit /b
if %MAJOR% LSS 17 exit /b
set "JH=%CAND%"
set "JE=%CAND%\bin\java.exe"
exit /b

rem ------------------------------------------------------------------
rem  :major <java.exe>  ->  MAJOR = 17, 21, ... (empty when unreadable)
rem  Reads the "release" file that every modern JDK ships, because
rem  "java -version" cannot be quoted reliably inside for /f.
rem ------------------------------------------------------------------
:major
set "MAJOR="
set "VER="
rem  Do NOT reuse the name HOME: it is a real environment variable that
rem  Maven and other tools rely on.
for %%R in ("%~dp1..") do set "JDKHOME=%%~fR"
if exist "%JDKHOME%\release" (
  for /f "tokens=2 delims==" %%v in ('findstr /b /c:"JAVA_VERSION=" "%JDKHOME%\release"') do set "VER=%%~v"
)
if not defined VER call :major_run "%~1"
if not defined VER exit /b
for /f "tokens=1 delims=." %%a in ("%VER%") do set "MAJOR=%%a"
if "%MAJOR%"=="1" set "MAJOR="
if not defined MAJOR exit /b
set /a MAJOR=MAJOR 2>nul
exit /b

rem  Fallback for a JDK without a "release" file: write the output to a
rem  temp file and read it back, which avoids the quoting problem.
:major_run
set "TMPV=%TEMP%\schohub-java-version.txt"
"%~1" -version > "%TMPV%" 2>&1
if errorlevel 1 exit /b
for /f "tokens=3" %%v in ('findstr /i "version" "%TMPV%"') do set "VER=%%~v"
del "%TMPV%" >nul 2>&1
exit /b
