# 🏗️ Architecture

[← Back to README](README.md)

> **Collect → Ingest → Normalize → Enrich → Correlate → Analyze → Investigate → Decide**

UIIP is one modular, AI-enabled platform for SIGINT, HUMINT, VISINT and investigation data. It draws on ECM, data management, search, knowledge graph, AI and integration technologies.

![Layered architecture](artifacts/architecture.svg)

## Lab today

```mermaid
flowchart LR
  S[Sample data] --> N[NiFi]
  S --> K[Kafka]
  S --> M[(MongoDB)]
  S --> G[(Neo4j)]
  S --> O[(OpenSearch)]
  S --> B[(MinIO)]
  KC[Keycloak]
```

The services run side by side on one Docker network. No pipelines between them are preconfigured; you build or load data in the labs. NiFi to Kafka also needs a [listener fix](README.md#-known-issues).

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
