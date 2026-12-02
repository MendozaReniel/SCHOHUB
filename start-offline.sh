#!/usr/bin/env bash
# Starts SchoHub from the built jar. Uses the bundled JDK when it exists,
# otherwise any Java 17+ on PATH. Builds the jar on the first run.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"
JAR="$ROOT/target/schohub-backend-1.0.0.jar"

if [ -x "$ROOT/.tools/jdk-17.0.21+9/bin/java" ]; then
  JAVA_BIN="$ROOT/.tools/jdk-17.0.21+9/bin/java"
elif command -v java >/dev/null 2>&1; then
  JAVA_BIN="$(command -v java)"
else
  echo "No Java found. Install JDK 17 or newer (https://adoptium.net/) and run again." >&2
  exit 1
fi

if [ ! -f "$JAR" ]; then
  echo "First run: building SchoHub. This needs an internet connection once."
  if [ -x "$ROOT/mvnw" ]; then
    "$ROOT/mvnw" -q -DskipTests -f "$ROOT/pom.xml" package
  else
    mvn -q -DskipTests -f "$ROOT/pom.xml" package
  fi
fi

echo "Starting SchoHub - open http://localhost:8080"
exec "$JAVA_BIN" -jar "$JAR" "$@"
