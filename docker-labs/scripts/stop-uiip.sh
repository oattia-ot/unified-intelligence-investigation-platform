#!/bin/bash
# Stop the UIIP platform stack.
# Usage: ./scripts/stop-uiip.sh [--volumes]

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LAB_ROOT="$(dirname "$SCRIPT_DIR")"
cd "$LAB_ROOT"

if [[ "$1" == "--volumes" ]]; then
  echo "Stopping and removing volumes..."
  docker compose down -v
else
  echo "Stopping services (volumes preserved)..."
  docker compose down
fi

echo "Done."
