# 🧪 UIIP Docker Labs

[← Back to README](../README.md)

## Start

```bash
cd docker-labs
cp .env.example .env
chmod +x scripts/*.sh
./scripts/start-uiip.sh
docker compose ps        # check status
```

The script:

1. Checks the NiFi, Kafka, MongoDB, Neo4j HTTP, OpenSearch, Keycloak and MinIO console ports. It does not check Neo4j Bolt (7687) or the MinIO API (9000).
2. Asks how to configure a model, unless `LLM_PROVIDER` is already set.
3. Checks the endpoint for `ollama` or `omlx` only.
4. Runs `docker compose up -d` and prints the service URLs.

## 🤖 Model providers

Settings are stored in `.env`. No container reads them yet; they are for your own scripts.

| Provider | Variables |
|---|---|
| `anthropic` | `ANTHROPIC_API_KEY`, `ANTHROPIC_MODEL` |
| `openai` | `OPENAI_API_KEY`, `OPENAI_MODEL` |
| `google` | `GOOGLE_API_KEY`, `GOOGLE_MODEL` |
| `ollama` | `OLLAMA_BASE_URL`, `OLLAMA_MODEL` |
| `omlx` | `OMLX_BASE_URL`, `OMLX_MODEL` |
| `openai-compatible` | `OPENAI_BASE_URL`, `OPENAI_API_KEY`, `OPENAI_MODEL` |

Common: `LLM_API_KEY`, `LLM_TEMPERATURE`, `LLM_MAX_TOKENS`. The interactive "other local endpoint" choice saves the provider as `local`.

To skip the questions, add the setting on **its own line, with no comment after it**:

```ini
LLM_PROVIDER=omlx
```

## 🔑 Demo logins

| Service | User | Password |
|---|---|---|
| MongoDB, MinIO | `uiip` | `uiip_demo_password` |
| Neo4j | `neo4j` | `uiip_demo_password` |
| Keycloak | `admin` | `uiip_demo_password` |

NiFi login depends on the image; if asked, look for generated credentials in `docker logs uiip-nifi`. The Neo4j health check has the demo password hardcoded, so changing `NEO4J_AUTH` makes it fail.

## Stop

```bash
./scripts/stop-uiip.sh              # keeps data
./scripts/stop-uiip.sh --volumes    # deletes data
```

## Labs

[1](labs/lab1-ingestion-layer.md) → [2](labs/lab2-unified-data-layer.md) → [3](labs/lab3-ai-analytics.md) → [4](labs/lab4-investigation-workspace.md) → [5](labs/lab5-security-governance.md) → [6](labs/lab6-end-to-end-scenario.md)
