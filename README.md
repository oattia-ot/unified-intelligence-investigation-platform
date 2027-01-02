<div align="center">

<img src="artifacts/uiip-hades-hero.png" alt="Hades stands in a mythic intelligence command center, holding a glowing basketball that connects fragmented intelligence into one picture" width="100%">

# UIIP — Unified Intelligence & Investigation Platform

### From scattered clues to a complete picture.

**Connect intelligence sources. Reveal hidden relationships. Give investigators the context to make better-informed decisions.**

![release](https://img.shields.io/badge/release-v0r2m13-blue)
![status](https://img.shields.io/badge/status-MVP%20lab-orange)
![docker](https://img.shields.io/badge/Docker%20Compose-v2.24%2B-2496ED?logo=docker&logoColor=white)

[Quick start](#get-started) · [Why UIIP](#the-story-behind-uiip) · [Architecture](ARCHITECTURE.md) · [Control panel](uiip-control-panel/README.md) · [Hands-on labs](#explore-the-platform)

</div>

---

## The story behind UIIP

### In the world beneath the surface, nothing is truly disconnected.

Imagine an investigation as a journey into the underworld. A single clue may seem insignificant: a line in a human-source report, a signal, an image, a document, a location, or an event. Each arrives from a different direction, speaks a different data language, and tells only part of the story.

The challenge is not simply collecting more information. It is discovering which pieces belong together, understanding the relationships between them, and knowing where each finding came from.

In Greek mythology, **Hades is the keeper of a world most people cannot see**. In the UIIP story, that hidden world is the fragmented landscape of intelligence and investigative data. The platform is the arena where those fragments can be brought together, explored and understood. The basketball at the heart of the artwork represents the unified intelligence picture: many signals and connections brought into one coherent view.

**UIIP helps teams move from isolated information to connected context.** It is designed to support the journey from collection and ingestion through enrichment, correlation and analysis, into evidence-led investigation and human decision-making.

> Every secret leaves a trace. Every trace can add context. Bring the pieces together—and reveal the bigger picture.

## Why UIIP

Intelligence and investigation teams can face information spread across source systems, formats and specialist tools. That fragmentation makes it harder to:

- bring heterogeneous sources into a consistent data journey;
- preserve the origin and lineage of information as it moves;
- search across records while exploring links between people, organizations, events and documents;
- connect evidence to cases and distinguish a proposed relationship from an analyst-confirmed finding;
- give investigators a more complete context for review and decision support.

UIIP explores a modular architecture for addressing these challenges. It combines data integration, event streaming, operational storage, search, knowledge graphs, evidence storage and identity services in one reproducible Docker-based lab.

### The intelligence journey

<div align="center">

**COLLECT → INGEST → NORMALIZE → ENRICH → CORRELATE → ANALYZE → INVESTIGATE → DECIDE**

</div>

![Sources are brought in, stored, connected, then reviewed by a person](artifacts/solution-overview.png)

## What the platform brings together

| Capability | Role in the solution | Technology in the current lab |
|---|---|---|
| Data ingestion and provenance | Bring in, validate, route and trace incoming information | Apache NiFi |
| Event streaming | Publish and distribute data events between components | Apache Kafka |
| Operational data and case metadata | Store structured records and case-related information | MongoDB |
| Relationship exploration | Represent and query entities and their connections | Neo4j |
| Full-text search | Index records for search and retrieval | OpenSearch |
| Evidence and object storage | Keep source files and evidence objects available to workflows | MinIO |
| Identity foundation | Provide an identity and access-management component to explore | Keycloak |
| Local operations | Start, stop and monitor the Docker lab, edit settings and launch labs | UIIP Control Panel |

![Browser to control panel to Docker Compose to the lab containers](artifacts/runtime.png)

## Architecture at a glance

UIIP follows a modular, polyglot-persistence approach: each component has a focused responsibility, while the wider design describes how shared services and workflows can coordinate the intelligence lifecycle.

![Layered architecture, marking what runs in the lab](artifacts/architecture.png)

The current lab includes these core services (see `docker-labs/docker-compose.yml`):

- **Apache NiFi** — flow-based ingestion, validation and provenance.
- **Apache Kafka** — event streaming between producers and consumers.
- **MongoDB** — operational records and case metadata.
- **Neo4j** — entities, relationships and graph exploration.
- **OpenSearch** — full-text indexing and search.
- **MinIO** — object and evidence-file storage.
- **Keycloak** — identity and access-management foundation.
- **Apache Tika** — document parsing and content extraction.
- **Grafana** — observability dashboards.
- **Apache Nutch** — web collection / crawling.
- **dbt** — data transformation and enrichment (built locally).

The architecture also describes possible future integrations for API management, schema governance, stream processing, AI/RAG, orchestration, policy enforcement, secrets management and observability. These are architectural candidates, **not services currently deployed by this lab**.

## Get started

### Prerequisites

- Docker Engine or Docker Desktop with Docker Compose v2.24 or later.
- Works on both amd64 and arm64 (Apple Silicon). The dbt service is built locally so it matches your architecture.
- Python 3 for the optional control panel.
- At least 8 GB RAM; 16 GB is recommended for a more comfortable local run.
- Available local ports as configured in `docker-labs/.env.example`.

### Before starting

Before deploying, verify that all shell scripts are executable by running (from the repository root):

```bash
find . -name "*.sh" -exec chmod +x {} +
```

### Option A — use the control panel

```bash
cd uiip-control-panel
chmod +x setup.sh
./setup.sh
```

Open **http://localhost:7001** and use **Start Platform**. The panel port can be changed with `UIIP_CONTROL_PORT` in `docker-labs/.env` or `docker-labs/.env.example`.

![Control panel dashboard with example status values](artifacts/control-panel.png)

See the [control panel guide](uiip-control-panel/README.md) for every page.

### Option B — use the terminal

```bash
cd docker-labs
cp -n .env.example .env
chmod +x scripts/*.sh
./scripts/start-uiip.sh
```

To stop the platform (volumes preserved):

```bash
./scripts/stop-uiip.sh
```

To stop and delete all data volumes:

```bash
./scripts/stop-uiip.sh --volumes
```

The startup script can also guide configuration for a cloud or local model provider. Model-related environment settings are templates for your own scripts; the current containers do not automatically consume the `LLM_*` settings.

### Clean all project resources

A single script in `shared/scripts/` stops the stack, removes leftover containers, and optionally removes volumes, prunes Docker, and frees the control-panel port.

From the repository root:

```bash
chmod +x shared/scripts/clean-all.sh
./shared/scripts/clean-all.sh
```

Common variants:

```bash
# Remove volumes (destructive — deletes all lab data)
./shared/scripts/clean-all.sh --volumes

# Also force-kill the control panel on port 7001
./shared/scripts/clean-all.sh --volumes --kill-port

# Aggressive Docker cleanup (unused images + volumes)
./shared/scripts/clean-all.sh --deep --kill-port
```

See `./shared/scripts/clean-all.sh --help` for all options (`--prune`, `--system`, `--venv`, `--temp`, `--deep`, `--kill-port`, `--yes`). The script asks for confirmation, then stops every platform service before cleaning.

## CI/CD and security

GitHub Actions workflows are in `.github/workflows/`:

- **ci.yml** — structure checks, Python syntax, `docker compose config`, dbt image smoke build.
- **security.yml** — Gitleaks secret scan, pip-audit, Trivy filesystem and image scan, security gate.
- **deploy.yml** — manual basic deploy (`confirm` must be `deploy`).
- **security-deploy.yml** — manual security-gated deploy for staging/production (`confirm` must be `security-deploy`). Runs security checks first and fails on CRITICAL/HIGH findings before deploying.

**How to run a manual deploy**

1. Open the repository on GitHub.
2. Go to **Actions**.
3. Choose **Deploy** or **Security Deploy** in the left sidebar.
4. Click **Run workflow**, pick the branch, and set the inputs.
5. Set **confirm** exactly as required: `deploy` for Deploy, or `security-deploy` for Security Deploy.
6. Click **Run workflow** again.

Full steps, inputs, and the `gh` command are in [.github/CI-CD.md](.github/CI-CD.md).

See [.github/CI-CD.md](.github/CI-CD.md) for details.

## Service endpoints

The default local endpoints and demo credentials are shown below. Actual ports and credentials may be changed in `docker-labs/.env`.

| Service | Local address | Default demo login |
|---|---|---|
| Investigation UI | [http://localhost:7002](http://localhost:7002) | No login |
| Control Panel | [http://localhost:7001](http://localhost:7001) | No login |
| Kafka (host) | `localhost:7011` | None |
| Kafka (network) | `uiip-kafka:9092` | None |
| NiFi | [https://localhost:7012/nifi](https://localhost:7012/nifi) | `admin` / `uiip_demo_password` |
| MongoDB | `localhost:7016` | `uiip` / `uiip_demo_password` |
| Neo4j Browser | [http://localhost:7017](http://localhost:7017) | `neo4j` / `uiip_demo_password` |
| Neo4j Bolt | `bolt://localhost:7018` | `neo4j` / `uiip_demo_password` |
| OpenSearch | [http://localhost:7019](http://localhost:7019) | No authentication configured in this lab |
| Keycloak | [http://localhost:7023](http://localhost:7023) | `admin` / `uiip_demo_password` |
| MinIO API | `localhost:7020` | `uiip` / `uiip_demo_password` |
| MinIO Console | [http://localhost:7021](http://localhost:7021) | `uiip` / `uiip_demo_password` |
| Tika | [http://localhost:7013](http://localhost:7013) | None |
| Grafana | [http://localhost:7022](http://localhost:7022) | `admin` / `uiip_demo_password` |
| Nutch | `localhost:7010` | None (use `docker exec`) |
| dbt | no host port | Use `docker exec -it uiip-dbt bash` |
| Airflow (future) | reserved `7014` | Not started by default |
| OCR / STT (future) | reserved `7015` | Not started by default |

> [!CAUTION]
> **Local learning environment only—not production-ready.** The lab uses demo credentials, OpenSearch without security, and a control panel with no login. Do not expose it to an untrusted network or use real, sensitive, classified or regulated data. Change demo credentials and implement appropriate network, identity, encryption, audit and evidence protections before any non-lab deployment.

## Explore the platform

## Investigation UI

A full layered investigation workspace is available at `uiip-investigation-ui/`.

```bash
cd uiip-investigation-ui
chmod +x setup.sh
./setup.sh
```

Open **http://localhost:7002** to explore Collection (including Nutch), Ingest, Process, Store, Analyze, Investigate (MCP), and Governance layers. The UI port is `UIIP_UI_PORT` (default 7002).


Component tutorials: [Nutch collection](docker-labs/labs/01-collection-nutch.md) · [dbt enrichment](docker-labs/labs/03-process-tika-dbt.md).

The hands-on labs take you through the current demonstrable workflows, from a validated source report to an analyst-reviewed investigation picture.

| # | Lab | What you will explore |
|---|---|---|
| 1 | [Collection (Nutch)](docker-labs/labs/01-collection-nutch.md) | Collect and seed web sources with Nutch. |
| 2 | [Data integration and ingestion](docker-labs/labs/02-ingest-nifi-kafka.md) | Validate a sample HUMINT report in NiFi and publish it to Kafka. |
| 3 | [Process & enrich (Tika / dbt)](docker-labs/labs/03-process-tika-dbt.md) | Process documents and enrich data. |
| 4 | [Unified data layer](docker-labs/labs/04-store-polyglot.md) | Store case data, create graph relationships, index a report and upload evidence. |
| 5 | [Intelligence and AI analytics](docker-labs/labs/05-analyze-gds-rag.md) | Explore full-text and graph search, and the design for evidence-grounded RAG. |
| 6 | [Investigation and decision support](docker-labs/labs/06-investigate-workspace.md) | Associate evidence with a case and review relationships before recording a finding. |
| 7 | [MCP / Agent access](docker-labs/labs/07-agent-mcp.md) | Explore agent access to platform stores and tools via MCP. |
| 8 | [Security and governance](docker-labs/labs/08-governance-keycloak.md) | Explore identity, roles, provenance and evidence-integrity considerations. |
| 9 | [End-to-end investigation](docker-labs/labs/09-end-to-end.md) | Bring HUMINT, case-document and VISINT metadata examples into one traceable picture. |

## What is implemented—and what is next

UIIP is currently an **MVP learning lab and architectural foundation**, not a finished operational investigation product. The distinction matters:

**Implemented in the current lab**

- A Docker Compose environment for the services listed above.
- Startup and shutdown scripts, environment templates and a local control panel.
- A ready-made NiFi-to-Kafka sample ingestion flow in Lab 2.
- Guided exercises for manually placing data into MongoDB, Neo4j, OpenSearch and MinIO.
- Example investigation steps that emphasize source references and analyst review.

**Described as architecture or future work—not yet delivered as an integrated capability**

- Automated cross-source entity resolution and correlation engine.
- Production-grade AI/RAG workflows, media analytics and evidence-linked generated summaries.
- A complete case-management interface, investigation timeline and analyst workspace.
- End-to-end enforcement of fine-grained access control, policy, audit, encryption and evidence immutability across all services.
- Production deployment, high availability, orchestration and observability.

The current labs require manual setup for several steps. For example, the end-to-end scenario asks you to create the additional case and VISINT metadata samples, and the AI analytics lab describes a workflow to build rather than providing a ready-made RAG service.

## Repository map

```text
.
├── README.md                    # Main project overview
├── ARCHITECTURE.md              # Architecture, principles and target technologies
├── VERSION.md                   # Version history
├── artifacts/                   # Diagrams, screenshots and marketing hero image
├── uiip-control-panel/          # Local web control panel
├── uiip-investigation-ui/       # Layered investigation workspace UI
├── docker-labs/                 # Compose stack, scripts, sample data and labs
└── shared/scripts/              # Shared helper scripts
```

## Project vision

The long-term ambition is to help analysts and investigators move beyond isolated repositories and disconnected tools toward a unified, explainable intelligence environment—one where information can be ingested, searched, connected and reviewed with its context and origin intact.

UIIP is built around a simple principle:

**The value is not in any single clue. The value is in the connections—and in the ability to understand and verify them.**

---

<div align="center">

**UIIP — Reveal the connections. Understand the picture. Make informed decisions.**

</div>
