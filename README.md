<div align="center">

<img src="artifacts/hero.svg" alt="UIIP Labs: SIGINT, HUMINT, VISINT and case data flow into one shared intelligence layer" width="100%">

**A Docker lab for exploring how separate intelligence sources can become one investigation picture.**

![version](https://img.shields.io/badge/version-0.1.5-blue)
![status](https://img.shields.io/badge/status-MVP%20lab-orange)
![docker](https://img.shields.io/badge/Docker%20Compose-v2.24%2B-2496ED?logo=docker&logoColor=white)

[Quick start](#-quick-start) · [Architecture](ARCHITECTURE.md) · [Labs](#-labs) · [Known issues](#-known-issues)

</div>

> [!WARNING]
> **Local learning only.** The stack uses demo passwords, OpenSearch security is disabled, and ports are published on all network interfaces. Run it on a trusted machine with sample data.

## ✨ What you get

| | Service | Used for | Address |
|---|---|---|---|
| 🔀 | **NiFi** | Ingestion and provenance | http://localhost:8080/nifi |
| 📨 | **Kafka** | Event streaming (KRaft) | `localhost:9092` |
| 🍃 | **MongoDB** | Cases, entities, metadata | `localhost:27017` |
| 🕸️ | **Neo4j** | Knowledge graph | http://localhost:7474 |
| 🔎 | **OpenSearch** | Full-text search | http://localhost:9200 |
| 🔐 | **Keycloak** | Identity and access | http://localhost:8081 |
| 🪣 | **MinIO** | Evidence storage | http://localhost:9001 |

## 🚀 Quick start

You need Docker with Compose v2.24+ and at least 8 GB of RAM (16 GB is better).

```bash
cd docker-labs
cp .env.example .env
chmod +x scripts/*.sh
./scripts/start-uiip.sh
```

Stop it with `./scripts/stop-uiip.sh`. Adding `--volumes` **deletes your data**.

Model provider options are in the [lab guide](docker-labs/README.md#-model-providers).

## 🧭 The idea

![Collect, Ingest, Normalize, Enrich, Correlate, Analyze, Investigate, Decide](artifacts/data-flow.png)

One platform with specialized ingestion and a shared analytics layer, instead of four separate systems. AI assists; **humans decide**.

## 🏗️ Architecture

![Five layers from ingestion to investigation, marking which parts run in the lab](artifacts/architecture.svg)

Details and technology choices are in [ARCHITECTURE.md](ARCHITECTURE.md).

## 🧪 Labs

| # | Lab | You will |
|---|---|---|
| 1 | [Ingestion](docker-labs/labs/lab1-ingestion-layer.md) | Send events through Kafka and explore NiFi |
| 2 | [Data layer](docker-labs/labs/lab2-unified-data-layer.md) | Store one record in each database |
| 3 | [AI analytics](docker-labs/labs/lab3-ai-analytics.md) | Search and trace relationships |
| 4 | [Investigation](docker-labs/labs/lab4-investigation-workspace.md) | Build a case with reviewed findings |
| 5 | [Security](docker-labs/labs/lab5-security-governance.md) | Create a realm, users and roles |
| 6 | [End to end](docker-labs/labs/lab6-end-to-end-scenario.md) | Connect three sources to one organization |

## 🚧 Known issues

Found in a review of v0.1.4. The code has not been changed.

| Issue | Effect |
|---|---|
| Kafka advertises only `localhost:9092` | NiFi and other containers cannot use Kafka |
| Keycloak health check calls `curl` on port 8080 | Likely reports `unhealthy` even when it works |
| Inline comment on the `LLM_PROVIDER` line in `.env.example` | Uncommenting the whole line gives an invalid provider name |
| OMLX check runs on the host with `host.docker.internal` | May warn that OMLX is missing when it is running |
| No service reads the `LLM_*` settings | They are saved for your own scripts only |
| `apache/nifi:latest` with HTTP settings | NiFi 2.x may not serve plain HTTP (not verified) |

## 📁 Layout

```
uiip-platform/
├── README.md · ARCHITECTURE.md · VERSION.md
├── artifacts/          diagrams
├── docker-labs/
│   ├── docker-compose.yml · .env.example
│   ├── scripts/        start and stop
│   ├── labs/           six guides
│   └── workspace/      sample data
└── shared/scripts/     port helper
```
