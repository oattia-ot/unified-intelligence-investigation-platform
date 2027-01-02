#!/usr/bin/env bash
# Setup + start for UIIP Control Panel
# Checks that the panel port is free, shows PID/process if not, and offers to kill it.

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# Control port: shell variable, else docker-labs/.env, else .env.example, else 7001
LABS="${UIIP_LABS_DIR:-$SCRIPT_DIR/../docker-labs}"
PORT="${UIIP_CONTROL_PORT:-}"
for f in "$LABS/.env" "$LABS/.env.example"; do
  [[ -z "$PORT" && -f "$f" ]] && PORT=$(sed -nE "s/^UIIP_CONTROL_PORT=[[:space:]]*[\"']?([0-9]+).*/\1/p" "$f" | tail -1)
done
PORT="${PORT:-7001}"

RED=$'\033[0;31m'
GREEN=$'\033[0;32m'
YELLOW=$'\033[0;33m'
CYAN=$'\033[0;36m'
BOLD=$'\033[1m'
RESET=$'\033[0m'

info()    { echo -e "${CYAN}${*}${RESET}"; }
success() { echo -e "${GREEN}${*}${RESET}"; }
warn()    { echo -e "${YELLOW}${*}${RESET}"; }
error()   { echo -e "${RED}${*}${RESET}"; }

echo ""
echo -e "${BOLD}UIIP Control Panel — Setup${RESET}"
echo ""

# Ensure venv
if [[ ! -d .venv ]]; then
  info "Creating virtual environment..."
  python3 -m venv .venv
fi

# shellcheck disable=SC1091
source .venv/bin/activate

if ! python -c "import fastapi, uvicorn" 2>/dev/null; then
  info "Installing dependencies..."
  pip install -q -r requirements.txt
fi

find_users() {
  local port="$1"
  if command -v lsof >/dev/null; then
    lsof -nP -iTCP:"$port" -sTCP:LISTEN 2>/dev/null | awk 'NR>1 {print $2, $1}' | sort -u
  fi
}

kill_pid() {
  local pid="$1"
  if ! kill -0 "$pid" 2>/dev/null; then
    info "PID ${pid} is already gone."
    return 0
  fi

  # Try graceful first
  if kill "$pid" 2>/dev/null; then
    sleep 0.6
    if ! kill -0 "$pid" 2>/dev/null; then
      success "Killed PID ${pid}"
      return 0
    fi
  fi

  # Force kill
  warn "PID ${pid} did not exit — sending SIGKILL"
  if kill -9 "$pid" 2>/dev/null; then
    sleep 0.4
    if ! kill -0 "$pid" 2>/dev/null; then
      success "Force-killed PID ${pid}"
      return 0
    fi
  fi

  # Permission denied — try sudo
  warn "Permission denied for PID ${pid}. Trying with sudo..."
  if sudo kill -9 "$pid" 2>/dev/null; then
    sleep 0.4
    if ! kill -0 "$pid" 2>/dev/null; then
      success "Force-killed PID ${pid} (via sudo)"
      return 0
    fi
  fi

  error "Could not kill PID ${pid}. You may need to stop it manually:"
  error "  kill -9 ${pid}"
  error "  # or"
  error "  sudo kill -9 ${pid}"
  return 1
}

ensure_panel_port_free() {
  command -v lsof >/dev/null || { warn "lsof not found: ports cannot be checked."; return 0; }
  while true; do
    local users
    users=$(find_users "$PORT")
    if [[ -z "$users" ]]; then
      success "Port ${PORT} is free."
      return 0
    fi

    echo ""
    warn "Port ${PORT} is already in use:"
    local i=1
    local pids=()
    while IFS= read -r line; do
      local pid cmd
      pid=$(echo "$line" | awk '{print $1}')
      cmd=$(echo "$line" | awk '{print $2}')
      # Show full command if possible
      local fullcmd
      fullcmd=$(ps -p "$pid" -o args= 2>/dev/null | head -c 80 || echo "$cmd")
      echo "  ${i}) PID ${pid} (${cmd}) — ${fullcmd}"
      pids+=("$pid")
      ((i++))
    done <<< "$users"
    echo ""
    echo "  a) Kill all processes using port ${PORT}"
    echo "  n) Use a different port"
    echo "  q) Abort"
    echo ""
    read -rp "$(echo -e "${CYAN}Enter number to kill that process, or a/n/q: ${RESET}")" choice

    case "$choice" in
      a|A)
        for pid in "${pids[@]}"; do
          info "Killing PID ${pid}"
          kill_pid "$pid" || true
        done
        sleep 0.5
        ;;
      n|N)
        read -rp "$(echo -e "${CYAN}New port [${PORT}]: ${RESET}")" newp
        [[ "${newp:-$PORT}" =~ ^[0-9]+$ ]] && PORT="${newp:-$PORT}"
        export UIIP_CONTROL_PORT="$PORT"
        ;;
      q|Q)
        error "Aborted."
        exit 1
        ;;
      [0-9]*)
        [[ "$choice" =~ ^[0-9]+$ ]] || continue
        local idx=$((10#$choice - 1))
        if [[ $idx -ge 0 && $idx -lt ${#pids[@]} ]]; then
          info "Killing PID ${pids[$idx]}"
          kill_pid "${pids[$idx]}" || true
        else
          warn "Invalid selection."
        fi
        ;;
      *)
        warn "Invalid choice."
        ;;
    esac
  done
}

ensure_panel_port_free

# Optional labs dir hint
if [[ -z "${UIIP_LABS_DIR:-}" ]]; then
  if [[ -d "../docker-labs" ]]; then
    export UIIP_LABS_DIR="$(cd ../docker-labs && pwd)"
    info "Using labs directory: ${UIIP_LABS_DIR}"
  else
    warn "UIIP_LABS_DIR is not set and ../docker-labs was not found."
    warn "Set it before starting if the platform is elsewhere:"
    warn "  export UIIP_LABS_DIR=/path/to/docker-labs"
  fi
fi

echo ""
success "Starting control panel on http://localhost:${PORT}"
echo ""
export UIIP_CONTROL_PORT="$PORT"
exec python app.py
