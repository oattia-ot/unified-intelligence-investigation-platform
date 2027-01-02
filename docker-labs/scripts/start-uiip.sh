#!/bin/bash
# Interactive setup + start for Unified Intelligence & Investigation Platform (UIIP) Labs
# Includes full model-platform selection (cloud / Ollama / OMLX / other) matching agent-harnesses style.

set -e

# ---------------------------------------------------------------------------
# Color setup
# ---------------------------------------------------------------------------
if [[ -t 1 ]] && [[ -z "${NO_COLOR:-}" ]]; then
  RED=$'\033[0;31m'
  GREEN=$'\033[0;32m'
  YELLOW=$'\033[0;33m'
  BLUE=$'\033[0;34m'
  CYAN=$'\033[0;36m'
  BOLD=$'\033[1m'
  RESET=$'\033[0m'
else
  RED='' GREEN='' YELLOW='' BLUE='' CYAN='' BOLD='' RESET=''
fi

info()    { echo -e "${CYAN}${*}${RESET}"; }
success() { echo -e "${GREEN}${*}${RESET}"; }
warn()    { echo -e "${YELLOW}${*}${RESET}"; }
error()   { echo -e "${RED}${*}${RESET}"; }
title()   { echo -e "${BOLD}${BLUE}${*}${RESET}"; }

ask_choice() {
  local prompt="$1"
  local allowed="$2"
  local answer
  while true; do
    read -rp "$(echo -e "${CYAN}${prompt}${RESET}")" answer
    answer="${answer#"${answer%%[![:space:]]*}"}"
    answer="${answer%"${answer##*[![:space:]]}"}"
    if [ -n "$answer" ] && [[ "|$allowed|" == *"|$answer|"* ]]; then
      REPLY="$answer"
      return 0
    fi
    warn "Invalid choice. Please enter one of: ${allowed//|/, }"
  done
}

set_env() {
  local key="$1"
  local value="$2"
  # Portable in-place edit (works on both GNU and BSD sed)
  if grep -q "^${key}=" .env 2>/dev/null; then
    if sed --version >/dev/null 2>&1; then
      # GNU sed
      sed -i "s|^${key}=.*|${key}=${value}|" .env
    else
      # BSD sed (macOS)
      sed -i '' "s|^${key}=.*|${key}=${value}|" .env
    fi
  else
    echo "${key}=${value}" >> .env
  fi
}

# ---------------------------------------------------------------------------
echo ""
title "=========================================="
title "  UIIP Platform — Interactive Setup"
title "=========================================="
echo ""

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LAB_ROOT="$(dirname "$SCRIPT_DIR")"
cd "$LAB_ROOT"

if [ -f "../shared/scripts/port-check.sh" ]; then
  source "../shared/scripts/port-check.sh"
fi

if [ ! -f .env ]; then
  info "Creating .env from .env.example"
  cp .env.example .env
fi

# ---------------------------------------------------------------------------
# Port checks
# ---------------------------------------------------------------------------
check_port() {
  local var="$1"
  local default="$2"
  local current
  current=$(grep -E "^${var}=" .env 2>/dev/null | cut -d= -f2- || echo "$default")
  current=${current:-$default}
  if command -v lsof >/dev/null && lsof -iTCP:"$current" -sTCP:LISTEN >/dev/null 2>&1; then
    warn "Port ${current} (${var}) is in use."
    echo "  1) Choose a different port"
    echo "  2) Continue anyway"
    ask_choice "Choose [1/2]: " "1|2"
    if [[ "$REPLY" == "1" ]]; then
      read -rp "$(echo -e "${CYAN}New port for ${var} [${default}]: ${RESET}")" newp
      set_env "$var" "${newp:-$default}"
      success "${var} set to ${newp:-$default}"
    fi
  else
    info "Port ${current} (${var}) is free."
  fi
}

title "Checking ports..."
check_port NIFI_PORT 7012
check_port KAFKA_PORT 7011
check_port MONGO_PORT 7016
check_port NEO4J_HTTP_PORT 7017
check_port OPENSEARCH_PORT 7019
check_port KEYCLOAK_PORT 7023
check_port MINIO_CONSOLE_PORT 7021
check_port TIKA_PORT 7013
check_port GRAFANA_PORT 7022
check_port NUTCH_SERVER_PORT 7010

# ---------------------------------------------------------------------------
# Model platform selection (Ollama / OMLX / cloud / other)
# Skip interactive prompts if LLM_PROVIDER is already set in .env
# ---------------------------------------------------------------------------
existing_provider=$(grep -E "^LLM_PROVIDER=" .env 2>/dev/null | cut -d= -f2- | tr -d '"'"'"' ' || true)
if [ -n "$existing_provider" ]; then
  info "Model provider already configured in .env: ${existing_provider}"
  info "Skipping interactive model setup (edit .env to change)."
  choice="3"
else
  echo ""
  title "How do you want to configure the model?"
  echo ""
  echo "  ${BOLD}1)${RESET} Cloud provider (OpenAI, Anthropic, Google, etc.)"
  echo "  ${BOLD}2)${RESET} Local model (Ollama, OMLX, vLLM, LM Studio, etc.)"
  echo "  ${BOLD}3)${RESET} Skip and use existing configuration"
  echo ""
  ask_choice "Choose [1/2/3]: " "1|2|3"
  choice="$REPLY"
fi

case "$choice" in
  1)
    echo ""
    title "--- Cloud Provider Setup ---"
    read -rp "$(echo -e "${CYAN}Provider name (default: openai): ${RESET}")" provider
    provider=${provider:-openai}
    case "$provider" in
      openai)
        read -rp "$(echo -e "${CYAN}OPENAI_API_KEY: ${RESET}")" key
        set_env OPENAI_API_KEY "$key"
        set_env LLM_PROVIDER "openai"
        success "OpenAI API key saved"
        ;;
      anthropic)
        read -rp "$(echo -e "${CYAN}ANTHROPIC_API_KEY: ${RESET}")" key
        set_env ANTHROPIC_API_KEY "$key"
        set_env LLM_PROVIDER "anthropic"
        success "Anthropic API key saved"
        ;;
      *)
        warn "Add the corresponding *_API_KEY to .env manually."
        set_env LLM_PROVIDER "$provider"
        ;;
    esac
    ;;

  2)
    echo ""
    title "--- Local Model Setup ---"
    info "Containers use host.docker.internal to reach services on your host."
    echo ""
    echo "  ${BOLD}a)${RESET} Ollama          (default http://host.docker.internal:11434/v1)"
    echo "  ${BOLD}b)${RESET} OMLX            (default http://host.docker.internal:8383/v1)"
    echo "  ${BOLD}c)${RESET} Other OpenAI-compatible endpoint"
    echo ""
    ask_choice "Choose [a/b/c]: " "a|A|b|B|c|C"
    local_choice="$REPLY"

    case "$local_choice" in
      a|A)
        provider_label="ollama"
        default_url="http://host.docker.internal:11434/v1"
        default_model="llama3.2:3b"
        ;;
      b|B)
        provider_label="omlx"
        default_url="http://host.docker.internal:8383/v1"
        default_model="gemma-4-31B-it-oQ4e-mtp"
        ;;
      *)
        provider_label="local"
        default_url="http://host.docker.internal:8000/v1"
        default_model="your-model"
        ;;
    esac

    read -rp "$(echo -e "${CYAN}Base URL [${default_url}]: ${RESET}")" base_url
    base_url=${base_url:-$default_url}

    read -rp "$(echo -e "${CYAN}Model ID [${default_model}]: ${RESET}")" model_id
    model_id=${model_id:-$default_model}

    read -rp "$(echo -e "${CYAN}API key (dummy is fine) [local]: ${RESET}")" api_key
    api_key=${api_key:-local}

    set_env LLM_PROVIDER "$provider_label"
    set_env LLM_BASE_URL "$base_url"
    set_env LLM_MODEL "$model_id"
    set_env LLM_API_KEY "$api_key"

    # Keep provider-specific vars in sync
    if [[ "$provider_label" == "ollama" ]]; then
      set_env OLLAMA_BASE_URL "$base_url"
      set_env OLLAMA_MODEL "$model_id"
    elif [[ "$provider_label" == "omlx" ]]; then
      set_env OMLX_BASE_URL "$base_url"
      set_env OMLX_MODEL "$model_id"
    elif [[ "$provider_label" == "local" ]]; then
      set_env OPENAI_BASE_URL "$base_url"
      set_env OPENAI_MODEL "$model_id"
      set_env OPENAI_API_KEY "$api_key"
    fi

    success "Local model configuration saved and written to .env: ${provider_label} / ${model_id}"
    ;;

  3)
    info "Using existing configuration from .env"
    ;;
esac

# Optional local model presence check (informational only)
# Only check the endpoint that matches the configured provider
configured_provider=$(grep -E "^LLM_PROVIDER=" .env 2>/dev/null | cut -d= -f2- | tr -d '"'"'"' ' || true)
case "$configured_provider" in
  ollama)
    if curl -sf http://localhost:11434/api/tags >/dev/null 2>&1; then
      success "Host Ollama is reachable on port 11434"
    else
      warn "Ollama not detected on host port 11434 (this is optional — start it later if needed)"
    fi
    ;;
  omlx)
    omlx_url=$(grep -E "^OMLX_BASE_URL=" .env 2>/dev/null | cut -d= -f2- | tr -d '"'"'"' ' || true)
    omlx_url=${omlx_url:-http://host.docker.internal:8383/v1}
    # Strip trailing /v1 for a simple health check if present
    check_url="${omlx_url%/v1}"
    if curl -sf "${check_url}/v1/models" >/dev/null 2>&1 || curl -sf "${check_url}/models" >/dev/null 2>&1; then
      success "OMLX endpoint is reachable at ${omlx_url}"
    else
      warn "OMLX not detected at ${omlx_url} (this is optional — start it later if needed)"
    fi
    ;;
  *)
    # Cloud or other providers — no local endpoint check
    info "Provider: ${configured_provider:-not set} (no local endpoint check)"
    ;;
esac

echo ""
title "Starting UIIP stack..."
docker compose up -d

echo ""
success "Stack is starting. It may take 1–2 minutes for all services to become healthy."
echo ""
info "Service URLs (adjust if you changed ports):"
echo "  NiFi:          https://localhost:$(grep '^NIFI_PORT=' .env | cut -d= -f2)/nifi"
echo "  Neo4j:         http://localhost:$(grep '^NEO4J_HTTP_PORT=' .env | cut -d= -f2)"
echo "  OpenSearch:    http://localhost:$(grep '^OPENSEARCH_PORT=' .env | cut -d= -f2)"
echo "  Keycloak:      http://localhost:$(grep '^KEYCLOAK_PORT=' .env | cut -d= -f2)"
echo "  MinIO Console: http://localhost:$(grep '^MINIO_CONSOLE_PORT=' .env | cut -d= -f2)"
echo ""
info "Default credentials are in .env (change them for any non-localhost use)."
echo ""
success "Next: open the labs/ directory and start with Lab 1."
