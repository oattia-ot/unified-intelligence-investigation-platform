# 🏗️ Architecture

[← Back to README](README.md)

> **Collect → Ingest → Normalize → Enrich → Correlate → Analyze → Investigate → Decide**

UIIP is one modular, AI-enabled platform for SIGINT, HUMINT, VISINT and investigation data. It draws on ECM, data management, search, knowledge graph, AI and integration technologies.

![How scattered data becomes a finding](artifacts/solution-overview.png)

## Layers

![Layered architecture, marking what runs in the lab](artifacts/architecture.png)

## Lab today

![What runs on your computer](artifacts/runtime.png)

The [control panel](uiip-control-panel/README.md) runs Docker Compose for you: start and stop services, watch their health, edit settings and open the labs.

The services share one Docker network. The only ready-made pipeline is the NiFi flow to Kafka in Lab 2; you load the other stores by hand.

![Journey of one report](artifacts/data-journey.svg)

This is **polyglot persistence**: each store has one job, and common services should coordinate access and workflows.

| Component | Image |
|---|---|
| Kafka | `apache/kafka:latest` |
| NiFi | `apache/nifi:latest` |
| MongoDB | `mongo:7` |
| Neo4j | `neo4j:5` (with APOC) |
| OpenSearch | `opensearchproject/opensearch:2` |
| Keycloak | `quay.io/keycloak/keycloak:latest` |
| MinIO | `soldevelo/minio:latest` (unofficial community build) |
| Tika | `apache/tika:latest` |
| Grafana | `grafana/grafana:latest` |
| Nutch | `apache/nutch:latest` |
| dbt | `uiip-dbt:local` (built locally) |



## Lab ports

Host ports are assigned in one range so the stack does not collide with common local services:

- Control panel **7001** (`UIIP_CONTROL_PORT`), investigation UI **7002** (`UIIP_UI_PORT`)
- Then by layer from **7010**: Nutch 7010, Kafka 7011, NiFi 7012, Tika 7013, MongoDB 7016, Neo4j 7017/7018, OpenSearch 7019, MinIO 7020/7021, Grafana 7022, Keycloak 7023
- dbt has **no host port**
- Reserved: Airflow **7014**, OCR/STT **7015**

See `docker-labs/.env.example` for the full map.

## Five key components

1. **Data fabric**: NiFi, Kafka, API Gateway, Schema Registry
2. **Entity resolution and knowledge graph**: Neo4j, a resolution service, provenance
3. **Search and AI**: full-text, semantic and graph search with RAG
4. **Evidence and content**: immutable object storage or ECM as system of record
5. **Workflow and investigation**: Temporal or Camunda; AI assists, humans decide

## Target technology stack

These are vendor-neutral candidates. Many are **not** part of the lab.

| Capability | Candidates | Purpose |
|---|---|---|
| API integration | Kong, Apigee, OpenAPI | Connect external systems |
| Ingestion | Apache NiFi | Connect, transform, route |
| Event streaming | Apache Kafka (KRaft) | Real-time events |
| Processing | Apache Flink, Spark | Process and enrich |
| Documents and evidence | OpenText, Alfresco, S3 / MinIO | Manage originals |
| Operational database | MongoDB, PostgreSQL | Entities and cases |
| Search | OpenSearch, Elasticsearch | Full-text and hybrid |
| Knowledge graph | Neo4j | Relationships |
| Vector search | MongoDB Vector Search, OpenSearch | Semantic retrieval |
| Lakehouse | Apache Iceberg, MinIO | Historical analytics |
| AI / RAG | LangChain, LlamaIndex, local LLMs | Search and analysis |
| Workflow | Temporal, Camunda | Investigation processes |
| Containers | Kubernetes | Deploy and scale |
| IAM and security | Keycloak, OPA, HashiCorp Vault | Identity and secrets |
| Observability | OpenTelemetry, Jaeger, Grafana | Health monitoring |

![Target technology stack (vision, not all in the lab)](artifacts/tech-stack.png)

## Principles

- **Unified intelligence**: connect fragmented sources.
- **Context**: understand entities, events and relationships.
- **AI-assisted investigation**: natural-language search and evidence-based summaries.
- **Governance**: access control, traceability, evidence integrity, accountability.

**Key differentiator:** a trusted, unified picture that preserves provenance and access restrictions.

## Open questions

- Is this for a government or defense intelligence organization (classified, possibly air-gapped)?
- Or a law-enforcement investigation platform?

The answer changes the deployment model, air-gap needs and tool choices.

**References:** Communications Intelligence Reference Architecture, NIST Forensic Reference Architecture. Source: an RFI response recommending this platform. Lab structure modeled on agent-harnesses.

## MCP / Agent Access Layer

The enhanced architecture includes an MCP Agent Access Layer that exposes the platform's stores and tools to AI agents.

See:
- [Lab 7: MCP Agent Access Layer](docker-labs/labs/07-agent-mcp.md)
- [MCP setup guide](docker-labs/mcp/README.md)
- [Additional components](docker-labs/ADDITIONAL_COMPONENTS.md)

Official MCP servers exist for Neo4j, MongoDB, OpenSearch, MinIO, dbt, and Grafana. Community servers cover Kafka, Airflow, NiFi, and Keycloak.

