# 🧪 UIIP Docker Labs

[← Back to README](../README.md)

![What runs on your computer](../artifacts/runtime.png)

Prefer buttons? Use the [control panel](../uiip-control-panel/README.md). Its **Hands-on labs** page shows each guide and starts the services it needs.

## Start

```bash
cd docker-labs
cp -n .env.example .env
chmod +x scripts/*.sh
./scripts/start-uiip.sh
docker compose ps        # check status
```

The script:

1. Checks the Nutch (7010), Kafka (7011), NiFi (7012), Tika (7013), MongoDB (7016), Neo4j HTTP (7017), OpenSearch (7019), MinIO console (7021), Grafana (7022) and Keycloak (7023) ports. It does not check Neo4j Bolt (7018) or the MinIO API (7020).
2. Asks how to configure a model, unless `LLM_PROVIDER` is already set.
3. Checks the endpoint for `ollama` or `omlx` only.
4. Runs `docker compose up -d` and prints the service URLs.

**ARM64 / Apple Silicon:** The official dbt image is amd64-only. The lab builds a native `uiip-dbt:local` image from `workspace/dbt/Dockerfile` on first start. Other services use multi-arch images.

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
| NiFi (https://localhost:7012/nifi) | `admin` | `uiip_demo_password` |

NiFi uses a self-signed certificate, so your browser will warn you. The Neo4j health check has the demo password hardcoded, so changing `NEO4J_AUTH` makes it fail.

## Known issues

These come from reading `docker-compose.yml` and have not been confirmed on a running stack. They are not fixed yet.

- **Kafka from the host:** port 7011 maps to the internal listener (9092), not the external one (9094), so host clients are likely to fail. Use `docker exec` as the labs do.
- **Keycloak health:** the health check needs `curl` and a health endpoint that this setup does not provide, so the service may show as unhealthy.
- **Nutch port 7010:** nothing listens inside the container. Use `docker exec -it uiip-nutch bash`.

## Stop

```bash
./scripts/stop-uiip.sh              # keeps data
./scripts/stop-uiip.sh --volumes    # deletes data
```

## Labs

[Nutch collection](labs/01-collection-nutch.md) · [dbt process](labs/03-process-tika-dbt.md)

See the full list in [labs/README.md](labs/README.md):

[1](labs/01-collection-nutch.md) → [2](labs/02-ingest-nifi-kafka.md) → [3](labs/03-process-tika-dbt.md) → [4](labs/04-store-polyglot.md) → [5](labs/05-analyze-gds-rag.md) → [6](labs/06-investigate-workspace.md) → [7](labs/07-agent-mcp.md) → [8](labs/08-governance-keycloak.md) → [9](labs/09-end-to-end.md)
