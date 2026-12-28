#!/usr/bin/env bash
# Starts a local PostgreSQL container matching config/dev.exs and config/test.exs:
#   user: postgres, password: postgres, host: localhost:5432
#   databases created: jfgenomics_dev (plus Ecto can create jfgenomics_test)
set -euo pipefail

CONTAINER_NAME="${CONTAINER_NAME:-jfgenomics-postgres}"
VOLUME_NAME="${VOLUME_NAME:-jfgenomics-postgres-data}"
PG_PORT="${PG_PORT:-5432}"
PG_USER="${PG_USER:-postgres}"
PG_PASSWORD="${PG_PASSWORD:-postgres}"
PG_DB="${PG_DB:-jfgenomics_dev}"
PG_IMAGE="${PG_IMAGE:-postgres:16-alpine}"

if command -v docker >/dev/null 2>&1; then
  RUNTIME="docker"
elif command -v podman >/dev/null 2>&1; then
  RUNTIME="podman"
else
  echo "Error: docker or podman is required." >&2
  exit 1
fi

if "$RUNTIME" container inspect "$CONTAINER_NAME" >/dev/null 2>&1; then
  if [ "$("$RUNTIME" inspect -f '{{.State.Running}}' "$CONTAINER_NAME")" = "true" ]; then
    echo "Container '$CONTAINER_NAME' is already running."
  else
    echo "Starting existing container '$CONTAINER_NAME'..."
    "$RUNTIME" start "$CONTAINER_NAME" >/dev/null
  fi
else
  echo "Creating container '$CONTAINER_NAME'..."
  "$RUNTIME" run -d \
    --name "$CONTAINER_NAME" \
    -e POSTGRES_USER="$PG_USER" \
    -e POSTGRES_PASSWORD="$PG_PASSWORD" \
    -e POSTGRES_DB="$PG_DB" \
    -p "${PG_PORT}:5432" \
    -v "${VOLUME_NAME}:/var/lib/postgresql/data" \
    "$PG_IMAGE" >/dev/null
fi

echo "Waiting for PostgreSQL to accept connections..."
for _ in $(seq 1 30); do
  if "$RUNTIME" exec "$CONTAINER_NAME" pg_isready -U "$PG_USER" -d "$PG_DB" >/dev/null 2>&1; then
    echo "PostgreSQL is ready on localhost:${PG_PORT}."
    echo "  user: ${PG_USER}  password: ${PG_PASSWORD}  database: ${PG_DB}"
    exit 0
  fi
  sleep 1
done

echo "Error: PostgreSQL did not become ready in time." >&2
exit 1
