#!/usr/bin/env bash
# Starts SchoHub from the built jar. Uses a JDK in .tools (whatever version
# install-jdk.cmd extracted), otherwise any Java 17+ on PATH. Builds the jar
# on the first run.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"
JAR="$ROOT/target/schohub-backend-1.0.0.jar"

# True when the given java executable is 17 or newer.
is_jdk17() {
  [ -x "$1" ] || return 1
  local v maj rest
  v="$("$1" -version 2>&1 | awk -F'"' '/version/ {print $2; exit}')"
  [ -n "$v" ] || return 1
  maj="${v%%.*}"
  if [ "$maj" = "1" ]; then rest="${v#*.}"; maj="${rest%%.*}"; fi
  [ "$maj" -ge 17 ] 2>/dev/null
}

JAVA_BIN=""
for candidate in "$ROOT"/.tools/jdk*/bin/java; do
  if is_jdk17 "$candidate"; then JAVA_BIN="$candidate"; break; fi
done

if [ -z "$JAVA_BIN" ]; then
  PATH_JAVA="$(command -v java || true)"
  if is_jdk17 "$PATH_JAVA"; then JAVA_BIN="$PATH_JAVA"; fi
fi

if [ -z "$JAVA_BIN" ]; then
  echo "No Java 17+ found. Install JDK 17 or newer (https://adoptium.net/) and run again." >&2
  exit 1
fi

# Maven needs JAVA_HOME, and it must point at the same JDK that was found.
JAVA_HOME="$(cd "$(dirname "$JAVA_BIN")/.." && pwd)"
export JAVA_HOME

if [ ! -f "$JAR" ]; then
  echo "First run: building SchoHub. This needs an internet connection once."
  if [ -x "$ROOT/mvnw" ]; then
    "$ROOT/mvnw" -q -DskipTests -f "$ROOT/pom.xml" package
  else
    mvn -q -DskipTests -f "$ROOT/pom.xml" package
  fi
fi

echo "Starting SchoHub with $JAVA_HOME"
echo "Open http://localhost:8080 in your browser. Press Ctrl+C to stop."
exec "$JAVA_BIN" -jar "$JAR" "$@"
