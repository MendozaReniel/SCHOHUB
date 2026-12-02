#!/usr/bin/env bash
# Builds and runs SchoHub from source. Needs a JDK 17+; Maven is not required
# because the project includes the Maven wrapper (./mvnw).
set -e
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT"

if [ -x "$ROOT/.tools/jdk-17.0.21+9/bin/java" ]; then
  export JAVA_HOME="$ROOT/.tools/jdk-17.0.21+9"
  export PATH="$JAVA_HOME/bin:$PATH"
fi

if ! command -v java >/dev/null 2>&1; then
  echo "No Java found. Install JDK 17 or newer (https://adoptium.net/) and run again." >&2
  exit 1
fi

if [ -x "$ROOT/mvnw" ]; then
  exec "$ROOT/mvnw" -f "$ROOT/pom.xml" spring-boot:run "$@"
fi
exec mvn -f "$ROOT/pom.xml" spring-boot:run "$@"
