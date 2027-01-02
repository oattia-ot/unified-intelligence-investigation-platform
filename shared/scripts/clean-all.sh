#!/bin/bash
# UIIP — Clean all project resources
# Stops the platform stack, removes containers, and optionally removes volumes,
# prunes Docker, and kills the control-panel process on port 7001.
#
# Usage:
#   ./shared/scripts/clean-all.sh [OPTIONS]
#
# Options:
#   --volumes     Remove named volumes (destructive — deletes all lab data)
#   --prune       docker container prune -f
#   --system      docker system prune -f
#   --venv        Remove every .venv directory under the repo
#   --temp        Remove temp files and folders (.pyc, __pycache__, caches, logs, .env.bak)
#   --deep        docker system prune -a --volumes -f, plus --venv and --temp
#   --kill-port   Force-kill any process listening on the control-panel port (default 7001)
#   -y, --yes     Skip the confirmation prompt
#   -h, --help    Show this help

set -e

# ---------------------------------------------------------------------------
# Resolve paths
# ---------------------------------------------------------------------------
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
LAB_ROOT="$REPO_ROOT/docker-labs"

# ---------------------------------------------------------------------------
# Colors
# ---------------------------------------------------------------------------
if [[ -t 1 ]] && [[ -z "${NO_COLOR:-}" ]]; then
  RED=$'\033[0;31m'
  GREEN=$'\033[0;32m'
  YELLOW=$'\033[0;33m'
  BLUE=$'\033[0;34m'
  CYAN=$'\033[0;36m'
  PURPLE=$'\033[0;35m'
  BOLD=$'\033[1m'
  RESET=$'\033[0m'
else
  RED='' GREEN='' YELLOW='' BLUE='' CYAN='' PURPLE='' BOLD='' RESET=''
fi

info()    { echo -e "${CYAN}${*}${RESET}"; }
success() { echo -e "${GREEN}${*}${RESET}"; }
warn()    { echo -e "${YELLOW}${*}${RESET}"; }
error()   { echo -e "${RED}${*}${RESET}"; }
title()   { echo -e "${BOLD}${BLUE}${*}${RESET}"; }

# ---------------------------------------------------------------------------
# Flags
# ---------------------------------------------------------------------------
REMOVE_VOLUMES=false
PRUNE_CONTAINERS=false
PRUNE_SYSTEM=false
DEEP_CLEAN=false
KILL_PORT=false
REMOVE_VENV=false
REMOVE_TEMP=false
ASSUME_YES=false
UIIP_CONTROL_PORT="${UIIP_CONTROL_PORT:-7001}"
UIIP_UI_PORT="${UIIP_UI_PORT:-7002}"

for arg in "$@"; do
  case "$arg" in
    --volumes)   REMOVE_VOLUMES=true ;;
    --prune)     PRUNE_CONTAINERS=true ;;
    --system)    PRUNE_SYSTEM=true ;;
    --venv)      REMOVE_VENV=true ;;
    --temp)      REMOVE_TEMP=true ;;
    --deep)      DEEP_CLEAN=true; REMOVE_VENV=true; REMOVE_TEMP=true ;;
    --kill-port) KILL_PORT=true ;;
    -y|--yes)    ASSUME_YES=true ;;
    -h|--help)
      echo "Usage: $0 [OPTIONS]"
      echo ""
      echo "Options:"
      echo "  --volumes     Remove volumes for the UIIP stack (destructive)"
      echo "  --prune       Run 'docker container prune -f'"
      echo "  --system      Run 'docker system prune -f'"
      echo "  --venv        Remove every .venv directory under the repo"
      echo "  --temp        Remove temp files/folders (__pycache__, *.pyc, caches, logs, .env.bak)"
      echo "  --deep        docker system prune -a --volumes -f, plus --venv and --temp"
      echo "  --kill-port   Force-kill any process listening on TCP \$UIIP_CONTROL_PORT (default 7001)"
      echo "  -y, --yes     Skip the confirmation prompt"
      echo "  -h, --help    Show this help"
      echo ""
      echo "The script always asks for confirmation, then stops every platform service"
      echo "before removing containers or other resources."
      exit 0
      ;;
    *)
      warn "Unknown option: $arg (ignored)"
      ;;
  esac
done

title "=========================================="
title "  UIIP — Clean All Project Resources"
title "=========================================="
echo ""
info "Repo root: $REPO_ROOT"
info "Lab root:  $LAB_ROOT"
echo ""

# ---------------------------------------------------------------------------
# Show what will happen, then confirm
# ---------------------------------------------------------------------------
info "This will stop every UIIP service, then clean project resources."
echo "  - Stop the Compose stack (control panel and investigation UI ports included)"
echo "  - Remove leftover UIIP containers"
if [[ "$REMOVE_VOLUMES" == true ]]; then
  warn "  - Remove named volumes (destructive — deletes all lab data)"
else
  echo "  - Keep volumes"
fi
[[ "$REMOVE_VENV" == true ]] && echo "  - Remove every .venv directory"
[[ "$REMOVE_TEMP" == true ]] && echo "  - Remove temp files and folders"
[[ "$PRUNE_CONTAINERS" == true ]] && echo "  - docker container prune -f"
[[ "$PRUNE_SYSTEM" == true ]] && echo "  - docker system prune -f"
[[ "$DEEP_CLEAN" == true ]] && warn "  - docker system prune -a --volumes -f"
[[ "$KILL_PORT" == true ]] && echo "  - Force-kill process on port ${UIIP_CONTROL_PORT}"
echo ""

if [[ "$ASSUME_YES" != true ]]; then
  # Prompt in yellow so the confirmation stands out
  printf '%b' "${YELLOW}Continue and stop all services first? [y/N] ${RESET}"
  read -r answer
  case "$answer" in
    y|Y|yes|YES) ;;
    *)
      warn "Cancelled. Nothing was stopped or removed."
      exit 0
      ;;
  esac
  echo ""
fi

# ---------------------------------------------------------------------------
# Stop all services before any cleanup
# ---------------------------------------------------------------------------
info "Stopping all services before cleanup..."

# Local UIs (not part of compose)
for port in "$UIIP_CONTROL_PORT" "$UIIP_UI_PORT"; do
  if command -v lsof >/dev/null 2>&1; then
    pids=$(lsof -t -iTCP:"${port}" -sTCP:LISTEN 2>/dev/null || true)
    if [[ -n "$pids" ]]; then
      info "Stopping process on port ${port}..."
      kill $pids 2>/dev/null || true
      sleep 1
      kill -9 $pids 2>/dev/null || true
    fi
  elif command -v fuser >/dev/null 2>&1; then
    fuser -k "${port}/tcp" 2>/dev/null || true
  fi
done

if [[ -d "$LAB_ROOT" && -f "$LAB_ROOT/docker-compose.yml" ]]; then
  info "Stopping UIIP platform stack..."
  if [[ "$REMOVE_VOLUMES" == true ]]; then
    warn "Also removing volumes (destructive)..."
    (cd "$LAB_ROOT" && docker compose down -v) || warn "compose down returned non-zero"
  else
    (cd "$LAB_ROOT" && docker compose down) || warn "compose down returned non-zero"
  fi
  success "Stack stopped"
  echo ""
else
  warn "docker-labs/docker-compose.yml not found — skipping compose down"
  echo ""
fi

# ---------------------------------------------------------------------------
# Force-remove known containers (in case compose project name differed)
# ---------------------------------------------------------------------------
info "Removing any leftover UIIP containers..."
CONTAINERS=(
  uiip-kafka
  uiip-nifi
  uiip-mongodb
  uiip-neo4j
  uiip-opensearch
  uiip-keycloak
  uiip-minio
  uiip-tika
  uiip-grafana
  uiip-nutch
  uiip-dbt
)

for c in "${CONTAINERS[@]}"; do
  if docker ps -a --format '{{.Names}}' | grep -qx "$c"; then
    docker rm -f "$c" >/dev/null 2>&1 || true
  fi
done

# Also remove by Compose project label
for proj in uiip-platform uiip; do
  docker ps -a --filter "label=com.docker.compose.project=${proj}" -q | xargs -r docker rm -f || true
done
success "Containers cleaned"
echo ""

# ---------------------------------------------------------------------------
# Optional: remove named volumes explicitly
# ---------------------------------------------------------------------------
if [[ "$REMOVE_VOLUMES" == true ]]; then
  warn "Removing known UIIP volumes..."
  VOLUMES=(
    kafka_data
    nifi_data
    nifi_conf
    nifi_database
    nifi_flowfile
    nifi_content
    nifi_provenance
    nifi_state
    mongo_data
    neo4j_data
    neo4j_logs
    opensearch_data
    minio_data
  )
  for v in "${VOLUMES[@]}"; do
    docker volume rm "$v" 2>/dev/null || true
    # Also try with project prefix
    docker volume rm "uiip-platform_${v}" 2>/dev/null || true
  done
  # Remove by label as well
  for proj in uiip-platform uiip; do
    docker volume ls --filter "label=com.docker.compose.project=${proj}" -q | xargs -r docker volume rm || true
  done
  success "Volumes removed"
  echo ""
else
  echo "Volumes are kept by default."
  echo -e "To also remove volumes (destructive), re-run with ${PURPLE}--volumes${RESET}"
  echo ""
fi

# ---------------------------------------------------------------------------
# Optional: kill control-panel process on panel port
# ---------------------------------------------------------------------------
if [[ "$KILL_PORT" == true ]]; then
  info "Force-killing any process listening on TCP port ${UIIP_CONTROL_PORT}..."
  if command -v lsof >/dev/null 2>&1; then
    kill -9 $(lsof -t -iTCP:"${UIIP_CONTROL_PORT}" -sTCP:LISTEN) 2>/dev/null || true
  elif command -v fuser >/dev/null 2>&1; then
    fuser -k "${UIIP_CONTROL_PORT}/tcp" 2>/dev/null || true
  else
    warn "Neither lsof nor fuser found — cannot kill port ${UIIP_CONTROL_PORT}"
  fi
  success "Port ${UIIP_CONTROL_PORT} cleared (if anything was listening)"
  echo ""
fi

# ---------------------------------------------------------------------------
# Optional Docker prunes
# ---------------------------------------------------------------------------
if [[ "$PRUNE_CONTAINERS" == true ]]; then
  info "Running docker container prune -f..."
  docker container prune -f || true
  success "Stopped containers pruned"
  echo ""
fi

if [[ "$PRUNE_SYSTEM" == true ]]; then
  info "Running docker system prune -f..."
  docker system prune -f || true
  success "System prune complete (stopped containers, unused networks, dangling images)"
  echo ""
fi

if [[ "$DEEP_CLEAN" == true ]]; then
  warn "Running deep clean: docker system prune -a --volumes -f"
  warn "This removes ALL unused images (not just dangling) and unused volumes!"
  docker system prune -a --volumes -f || true
  success "Deep Docker clean complete"
  echo ""
fi

# ---------------------------------------------------------------------------
# Optional: remove .venv directories
# ---------------------------------------------------------------------------
if [[ "$REMOVE_VENV" == true ]]; then
  info "Removing .venv directories under ${REPO_ROOT}..."
  found=0
  while IFS= read -r -d '' dir; do
    rm -rf "$dir"
    info "  removed ${dir#"$REPO_ROOT"/}"
    found=$((found + 1))
  done < <(find "$REPO_ROOT" -type d -name ".venv" -prune -print0 2>/dev/null)
  if [[ "$found" -eq 0 ]]; then
    info "  no .venv directories found"
  fi
  success "Virtual environments cleaned (${found} removed)"
  echo ""
fi

# ---------------------------------------------------------------------------
# Optional: remove temp files and folders
# ---------------------------------------------------------------------------
if [[ "$REMOVE_TEMP" == true ]]; then
  info "Removing temp files and folders under ${REPO_ROOT}..."
  find "$REPO_ROOT" -type d \( \
      -name "__pycache__" -o \
      -name ".pytest_cache" -o \
      -name ".mypy_cache" -o \
      -name ".ruff_cache" -o \
      -name "htmlcov" -o \
      -name ".tmp" -o \
      -name "tmp" \
    \) -prune -print0 2>/dev/null | while IFS= read -r -d '' dir; do
    case "$dir" in
      */.git/*) continue ;;
    esac
    rm -rf "$dir"
    info "  removed dir ${dir#"$REPO_ROOT"/}"
  done
  find "$REPO_ROOT" -type f \( \
      -name "*.pyc" -o \
      -name "*.pyo" -o \
      -name "*.log" -o \
      -name ".env.bak" -o \
      -name "*.tmp" \
    \) ! -path "*/.git/*" -print0 2>/dev/null | while IFS= read -r -d '' file; do
    rm -f "$file"
    info "  removed file ${file#"$REPO_ROOT"/}"
  done
  success "Temp files and folders cleaned"
  echo ""
fi

# ---------------------------------------------------------------------------
# Done
# ---------------------------------------------------------------------------
success "UIIP project resources cleaned."
echo ""
info "To start again:"
echo -e "  ${PURPLE}cd docker-labs && ./scripts/start-uiip.sh${RESET}"
echo -e "  ${PURPLE}# or${RESET}"
echo -e "  ${PURPLE}cd uiip-control-panel && ./setup.sh${RESET}"
echo ""
info "Additional cleanup flags:"
echo -e "  ${PURPLE}$0 --volumes${RESET}     # remove project volumes"
echo -e "  ${PURPLE}$0 --prune${RESET}       # docker container prune -f"
echo -e "  ${PURPLE}$0 --system${RESET}      # docker system prune -f"
echo -e "  ${PURPLE}$0 --venv${RESET}        # remove every .venv directory"
echo -e "  ${PURPLE}$0 --temp${RESET}        # remove temp files and folders"
echo -e "  ${PURPLE}$0 --deep${RESET}        # docker system prune -a --volumes -f, plus --venv and --temp"
echo -e "  ${PURPLE}$0 --kill-port${RESET}   # force-kill process on port ${UIIP_CONTROL_PORT}"
echo -e "  ${PURPLE}$0 --yes${RESET}         # skip the confirmation prompt"
echo ""
