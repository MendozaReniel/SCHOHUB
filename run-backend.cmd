@echo off
rem ==================================================================
rem  Builds and runs SchoHub from source.
rem  Needs a JDK 17+ and downloads the libraries on the first run.
rem  Maven itself is not needed: the project includes the Maven wrapper.
rem ==================================================================
setlocal EnableExtensions
set "ROOT=%~dp0"
cd /d "%ROOT%"

call "%ROOT%find-java.cmd"
if not defined JAVA_EXE (
  call "%ROOT%install-jdk.cmd"
  call "%ROOT%find-java.cmd"
)
if not defined JAVA_EXE (
  echo.
  echo   [x] No JDK 17 or newer was found.
  echo       Install one from https://adoptium.net/ and run this script again.
  exit /b 1
)

set "PATH=%JAVA_HOME%\bin;%PATH%"

if exist "%ROOT%mvnw.cmd" (
  call "%ROOT%mvnw.cmd" -f "%ROOT%pom.xml" spring-boot:run %*
) else (
  call mvn -f "%ROOT%pom.xml" spring-boot:run %*
)
endlocal
