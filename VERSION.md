# Version History

**Current version:** v0r2m13 (2027-01-02)

| Component | Version |
|---|---|
| Platform | v0r2m13 |
| Control panel | v0r2m13 |
| Investigation UI | v0r2m13 |

## Changelog

### v0r2m13 (2027-01-02)

Documentation and link fixes:

- Fixed broken hands-on lab links in the root README.md to point to the current lab files (`01-collection-nutch.md` through `09-end-to-end.md`).
- Updated the labs table to cover all current labs and corrected tutorial links.
- Fixed broken image links in ARCHITECTURE.md and docker-labs/README.md (`.svg` references that did not exist changed to matching `.png` files).
- Removed the outdated Hands-on labs page section from uiip-control-panel/README.md (labs moved to the Investigation UI in an earlier release).
- Updated service lists and descriptions in the root README to match the current `docker-compose.yml` (added Tika, Grafana, Nutch, dbt).
- Corrected other outdated lab references (including MCP lab links) and the repository map.

### v0r2m12 (2027-01-02)

Lab 1 verification:

- Lab 1: Nutch Collection Quick verification now shows the expected Kafka topic list output: `nutch-raw`.
- Notes that the Docker Debug promo line is not part of the Kafka result.

### v0r2m11 (2027-01-02)

Labs and cleanup UX:

- Confirmation prompt in `clean-all.sh` is now printed in yellow: `Continue and stop all services first? [y/N]`.
- Lab 1: Nutch Collection gains a **Quick verification** step for listing Kafka topics (from another container on the network, or from the host if advertised correctly).
- Hands-on labs in the Investigation UI render every code block with a snippet bar and a Copy button. Applies to all code in all labs.

### v0r2m10 (2027-01-02)

Cleanup script:

- `clean-all.sh` now asks for confirmation before doing anything.
- All services are stopped first: Compose stack, control panel (7001), and investigation UI (7002).
- Added `-y` / `--yes` to skip the confirmation prompt.
- Leftover container list now includes Tika, Grafana, Nutch, and dbt.
- CI/CD docs (root README and `.github/README.md`) now include step-by-step instructions for a manual deploy: GitHub → Actions → choose the workflow → Run workflow → set `confirm` exactly (`deploy` or `security-deploy`).

### v0r2m9 (2027-01-02)

Cleanup script:

- `shared/scripts/clean-all.sh` gains `--venv` (remove every `.venv` under the repo) and `--temp` (remove `__pycache__`, `*.pyc`, caches, logs, `.env.bak`, temp folders).
- `--deep` now also runs the venv and temp cleanup, in addition to `docker system prune -a --volumes -f`.

### v0r2m8 (2027-01-02)

Hands-on labs (Investigation UI):

- Labs sorted by architecture layer number.
- Each lab shows its associated layer (badge next to the title).
- Renamed tutorials to the same standard as the other labs:
  - `Tutorial: Nutch for UIIP Collection` → **Lab 1: Nutch Collection** (Layer 1 · Collection & Sources)
  - `Tutorial: dbt for UIIP Process & Enrich` → **Lab 3: dbt Process & Enrich** (Layer 3 · Process & Enrich)
- Renumbered remaining labs so numbers follow layer order:
  - Lab 2: Data Integration and Ingestion (Layer 2 · Ingest)
  - Lab 4: Unified Data Layer (Layer 4 · Polyglot Store)
  - Lab 5: Intelligence and AI Analytics (Layer 5 · Analyze)
  - Lab 6: Investigation and Decision Support (Layer 6 · Investigate & Decide)
  - Lab 7: MCP / Agent Access Layer (Layer 6 · Investigate & Decide)
  - Lab 8: Security and Governance
  - Lab 9: End-to-End Investigation

### v0r2m7 (2027-01-02)

Investigation UI:

- Moved the full Hands-on labs section (control-panel layout: panel bar, title, services, GitHub link, goal, expandable guide) into the Investigation UI left nav, immediately before About.
- Labs and tutorials (including Nutch and dbt) are loaded from `/api/labs` and rendered in the same layout as the other lab guides.
- About still links to Hands-on labs and to the Control Panel.

Control panel:

- Removed the Hands-on labs nav item and page (moved to the Investigation UI).
- About page now links to Hands-on labs at `http://localhost:7002/#labs`.

Platform:

- Investigation UI serves `lab*.md` and `tutorials/*.md` (Nutch, dbt) through the same panel layout.
- MCP example config (`docker-labs/mcp/configs/claude-desktop-example.json`) updated to lab ports: Neo4j Bolt **7018**, OpenSearch **7019**, Grafana **7022**, MinIO API **7020** (with demo credentials). Added a MinIO server entry.
- Version bumped to v0r2m7 across root, control panel, and investigation UI.

### v0r2m6 (2027-01-02)

CI/CD and security deployment:

- Added `.github/workflows/security.yml`:
  - Gitleaks secret scanning
  - pip-audit on control-panel and investigation-UI requirements
  - Trivy filesystem and dbt image scan (CRITICAL/HIGH)
  - Security gate job
- Added `.github/workflows/security-deploy.yml`:
  - Pre-deploy security checks (fails on CRITICAL/HIGH image findings)
  - Manual confirm (`security-deploy`) required
  - Optional port overrides from repository variables
  - GitHub Environment protection for `staging` / `production`
- Updated `.github/README.md` and main README CI/CD section.

### v0r2m5 (2027-01-02)

Environment and defaults:

- Added missing `docker-labs/.env.example` (full template with AI/LLM providers, embedding, Git identity, platform ports, and demo credentials). All Markdown instructions that reference `cp -n .env.example .env` or “see docker-labs/.env.example” now resolve.
- Control panel Environment / AI models and Developer sections populate defaults from `.env.example` (or the startup-script defaults when the file is absent).

Control panel:

- Log / Command output section now supports search and filtering.
- Panel version bumped to v0r2m5.

Investigation UI:

- Hands-on labs section added (before About) with step-by-step Nutch and dbt tutorials.
- Branding text updated to include version number (v0r2m5).
- About section links to Hands-on labs and to the Control Panel at http://localhost:7001/.

CI/CD:

- Added GitHub Actions workflows:
  - `.github/workflows/ci.yml` — structure checks, Python syntax, `docker compose config` validation, dbt image smoke build.
  - `.github/workflows/deploy.yml` — manual deploy (`workflow_dispatch`) that prepares `.env` from the example and runs `docker compose up -d --build`.
- Documented in `.github/README.md`.

### v0r2m4 (2027-01-01)

Platform Ports and credentials:

- `PANEL_PORT` renamed to `UIIP_CONTROL_PORT` (default **7001**), first in Platform Ports.
- `UI_PORT` renamed to `UIIP_UI_PORT` (default **7002**), second in Platform Ports.
- Remaining ports sorted by architecture layer from **7010**: Collection (Nutch), Ingest (Kafka, NiFi), Process (Tika, Airflow, OCR/STT), Store (MongoDB, Neo4j, OpenSearch, MinIO), Analyze (Grafana), Governance (Keycloak).
- Descriptions added for `TIKA_PORT` and `GRAFANA_PORT` (and the other layer ports).
- Platform Credentials filled for every admin login: NiFi, MongoDB, Neo4j, OpenSearch, Keycloak, MinIO, Grafana.

Control panel:

- After Start Platform (including when missing images are pulled), the services table is refreshed at the end so state, health and image presence are current.
- The Refresh button now updates both container status and image presence.

### v0r2m3 (2027-01-01)

Ports and enrichment:

- Investigation UI default port is **7002** (`UIIP_UI_PORT`).
- Control panel default port is **7001** (`UIIP_CONTROL_PORT`).
- Docker host ports start at **7011** and increase by one: Kafka 7011, NiFi 7012, MongoDB 7016, Neo4j HTTP 7017, Neo4j Bolt 7018, OpenSearch 7019, Keycloak 7023, MinIO API 7020, MinIO Console 7021, Tika 7013, Grafana 7022, Nutch 7010.
- **dbt has no host port** (use `docker exec`).
- Reserved future ports: Airflow **7014**, OCR/STT **7015**.
- Added Nutch and dbt tutorials linked to the UIIP collection and process use cases.
- Updated web app defaults, compose, scripts, and all Markdown guides.

### v0r2m2 (2027-01-01)

dbt on ARM64 / Apple Silicon:

- Official `ghcr.io/dbt-labs/dbt-core:latest` is published only for `linux/amd64`. Pull fails on arm64 with "no matching manifest for linux/arm64".
- Replaced the remote image with a local multi-arch build (`docker-labs/workspace/dbt/Dockerfile` → `uiip-dbt:local`).
- `docker compose up` / control-panel Start Platform now builds the image natively on the host architecture.
- Updated lab guide and component notes.

### v0r2m1 (2026-12-31)

Control panel UI:

- New IBM (Carbon) style: top bar with the platform name and icon, light side navigation, square controls and IBM Plex fonts.
- Stack actions are grouped into **Run the platform**, **Maintain and check** and **Danger zone**, each button with a short description.
- Actions show a status box with an elapsed timer, a progress bar, the result and next-step buttons.
- **Pull Images** downloads one image at a time and lists each one.
- Starting the platform, a service or a lab checks for missing images and offers to pull them.
- About page: project information beside the Hades artwork.
- Narrow screens: navigation moves above the content.

Documentation:

- New screenshots of the control panel.
- Updated the Markdown guides to match the UI.

### v0r2m0 (2026-12-31)

- Platform and control panel now share one version number.
- Control panel port set by `UIIP_CONTROL_PORT` in `docker-labs/.env` or `.env.example`.
- Added a star favicon, also shown on the About page.
- Removed `release.txt` and temporary files.
- NiFi login defaults to `admin` / `uiip_demo_password` and is set by `NIFI_ADMIN` and `NIFI_ADMIN_PASSWORD`.
- Environment page: compact input boxes and a description for every setting.
- New README story and hero image.
- Fixed README section links.
- Control panel: Hands-on labs page, Hades favicon.

### v0r1m8 (2026-12-31)

- All images now have transparent backgrounds and are readable on light and dark pages.
- `data-flow.png`, `tech-stack.png` and `topology.png` are saved as real PNG files.

### v0r1m7

- NiFi runs on HTTPS 8443 with single-user login.
- Kafka advertises `uiip-kafka:9092` for container-to-container use.
- Added the Lab 1 NiFi flow.
- Added `uiip-control-panel/` (aligned with NiFi 8443).
- Updated all documentation and diagrams.

### v0r1m5

- Documentation refresh: new README layout, new hero and architecture diagrams, lab navigation and copy-paste commands.
- Known issues listed in README. No code or configuration changes.
- Note: older entries name images that `docker-compose.yml` no longer uses.

### v0r1m4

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
