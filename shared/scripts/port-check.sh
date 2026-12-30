#!/bin/bash
# Reusable port availability helper.
# Source this file from any lab start script:
#   source "$(dirname "$0")/../../../../shared/scripts/port-check.sh"
#
# Provides:
#   port_in_use <port>          -> returns 0 if in use
#   ensure_port_free <var> <default>  -> interactive check, updates .env

port_in_use() {
  local port="$1"
  if command -v lsof >/dev/null 2>&1; then
    lsof -iTCP:"$port" -sTCP:LISTEN -P -n >/dev/null 2>&1
  elif command -v ss >/dev/null 2>&1; then
    ss -ltn | grep -q ":${port} "
  else
    python3 -c "import socket; s=socket.socket(); r=s.connect_ex(('127.0.0.1', int('$port'))); s.close(); exit(0 if r==0 else 1)" >/dev/null 2>&1
  fi
}

# Requires set_env() and ask_choice() to be defined in the caller.
ensure_port_free() {
  local var_name="$1"
  local default_port="$2"
  local current_port
  current_port=$(grep -E "^${var_name}=" .env 2>/dev/null | cut -d= -f2- | tr -d '"' || true)
  current_port=${current_port:-$default_port}

  if port_in_use "$current_port"; then
    warn "Port ${current_port} (${var_name}) is already in use."
    echo "  ${BOLD}1)${RESET} Choose a different port"
    echo "  ${BOLD}2)${RESET} Continue anyway (may fail)"
    ask_choice "Choose [1/2]: " "1|2"
    if [[ "$REPLY" != "2" ]]; then
      local suggested=$((current_port + 1))
      read -rp "$(echo -e "${CYAN}New port for ${var_name} [${suggested}]: ${RESET}")" new_port
      current_port=${new_port:-$suggested}
      while port_in_use "$current_port"; do
        warn "Port ${current_port} is also in use."
        read -rp "$(echo -e "${CYAN}Try another port: ${RESET}")" new_port
        current_port=${new_port:-$suggested}
      done
      set_env "$var_name" "$current_port"
      success "${var_name} set to ${current_port}"
    fi
  else
    info "Port ${current_port} (${var_name}) is free."
  fi
}
