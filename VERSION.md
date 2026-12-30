# Version History

**Current version:** v0r1m5

## Changelog

### v0r1m5

- Documentation refresh: new README layout, new hero and architecture diagrams, lab navigation and copy-paste commands.
- Known issues listed in README. No code or configuration changes.
- Note: older entries name images that `docker-compose.yml` no longer uses.

### vv0r1m4

- Fixed local endpoint check so Ollama is only probed when LLM_PROVIDER=ollama.
- Added matching OMLX reachability check when LLM_PROVIDER=omlx.

### v0r1m3

- Updated .env.example to full provider template (Anthropic, OpenAI, Google, Ollama, OMLX, embeddings, git).
- Start script now skips interactive model prompts when LLM_PROVIDER is already set in .env.

### v0r1m2 (2026-12-30)

- Fixed image pull failures:
  - Replaced removed `minio/minio` with `quay.io/minio/minio:latest`
  - Switched Kafka to KRaft mode using `bitnami/kafka:3.7` (no Zookeeper)
  - Updated other images to more reliable tags (`neo4j:5`, `mongo:7`, `apache/nifi:latest`, `opensearchproject/opensearch:2`, `quay.io/keycloak/keycloak:latest`)
- Added full interactive model platform setup to `start-uiip.sh` (matching agent-harnesses style):
  - Cloud providers (OpenAI, Anthropic, …)
  - Local models: Ollama, OMLX, or any OpenAI-compatible endpoint
  - Skip / use existing configuration
- Model settings are written to `.env` (`LLM_PROVIDER`, `LLM_BASE_URL`, `LLM_MODEL`, `LLM_API_KEY`)

### v0r1m0 (2026-12-30)

- Initial MVP lab based on agent-harnesses template.
- Docker Compose stack for NiFi, Kafka, MongoDB, Neo4j, OpenSearch, Keycloak.
- Interactive start/stop scripts with port checking.
- Labs covering the five architectural layers and end-to-end scenario.
