# Additional Components for Enhanced UIIP

The diagram "Enhanced UIIP with MCP Agent Access Layer" includes several components beyond the current core lab. This document describes how to add the most practical ones for local exploration.

## Schema Registry (Karapace or Confluent)

Recommended lightweight option for the lab:

```yaml
# Add to docker-compose.yml
schema-registry:
  image: ghcr.io/aiven/karapace:latest
  container_name: uiip-schema-registry
  ports:
    - "7024:8081"   # host port; Keycloak is already on 7023
  environment:
    KARAPACE_HOST: 0.0.0.0
    KARAPACE_PORT: 8081
    KARAPACE_REGISTRY_HOST: uiip-kafka
    KARAPACE_REGISTRY_PORT: 9092
  depends_on:
    - kafka
  networks:
    - uiip-net
```

Adjust port if needed. Use for Avro/JSON Schema governance on Kafka topics.

## Apache Tika (document parsing / OCR support)

```yaml
tika:
  image: apache/tika:latest
  container_name: uiip-tika
  ports:
    - "${TIKA_PORT:-7013}:9998"
  networks:
    - uiip-net
```

Call from NiFi or agents for text extraction from documents and media metadata.

## Grafana (Observability)

```yaml
grafana:
  image: grafana/grafana:latest
  container_name: uiip-grafana
  ports:
    - "3000:3000"
  environment:
    GF_SECURITY_ADMIN_USER: admin
    GF_SECURITY_ADMIN_PASSWORD: uiip_demo_password
  networks:
    - uiip-net
```

Pair with the official Grafana MCP server for agent access to dashboards and metrics.

## Open Policy Agent (OPA)

```yaml
opa:
  image: openpolicyagent/opa:latest
  container_name: uiip-opa
  command: run --server
  ports:
    - "8181:8181"
  networks:
    - uiip-net
```

Use for policy decisions that can later be enforced by API Gateway or application code.

## Notes on Heavier Components

- **Spark / Flink**: Better as separate jobs or Kubernetes; not ideal for the default local compose lab.
- **Airflow**: Can be added with the official image, but it is resource-heavy. Prefer community MCP servers against an existing Airflow instance.
- **dbt**: Included as a local build (`workspace/dbt/Dockerfile` → `uiip-dbt:local`). Works on amd64 and arm64. Run as a local project + official MCP; no always-on service required beyond the lab container.
- **Iceberg**: Use with Spark or Trino; MinIO already provides the object store.
- **Nutch**: Optional web crawler; start separately if OSINT collection is needed.
- **OpenMetadata**: Useful for data catalog; can be added as a separate compose stack.

## Neo4j Graph Data Science (GDS)

The current Neo4j service already enables APOC. To add GDS:

```yaml
environment:
  NEO4J_PLUGINS: '["apoc", "graph-data-science"]'
```

Then use Neo4j MCP's GDS procedure listing and Cypher to run algorithms (PageRank, community detection, etc.).

## Recommended Next Labs

1. Lab 7 — MCP Agent Access Layer (already added)
2. Schema validation with Schema Registry + NiFi
3. Document enrichment with Tika
4. Observability dashboards in Grafana + OpenTelemetry
5. Policy checks with OPA before agent actions

Update `docker-compose.yml` carefully and test port conflicts. Increase host RAM if adding multiple heavy services.

## Apache Nutch (Collection Layer)

Nutch is the web crawler shown in Layer 1 of the architecture diagram. It is now included in `docker-compose.yml` as the `nutch` service (image: apache/nutch:latest). It stays running so you can docker exec into it and run crawls. Seeds are mounted from `docker-labs/workspace/nutch-seeds/`.

- It is resource-intensive for a minimal local lab.
- The core ingestion path (NiFi + Kafka) is already demonstrated with HUMINT samples.
- It is optional OSINT collection rather than a required store or processing engine.

### Adding Nutch

You can run Nutch as a separate service or one-off job that publishes crawl results to a Kafka topic (`nutch-raw`).

Example (community or custom image):

```yaml
nutch:
  image: apache/nutch:latest   # or a maintained community image
  container_name: uiip-nutch
  # volumes for conf/seed.txt and output
  networks:
    - uiip-net
```

Then configure a NiFi flow or Kafka producer to ingest the crawl output. The Investigation UI already surfaces Nutch as a collection source.

See also the Collection layer in `uiip-investigation-ui`.


## OCR / STT (future enrichment)

Tesseract (OCR) and Whisper (speech-to-text) pipelines are reserved for future enrichment of scanned documents and audio/video HUMINT or VISINT.

- **Status:** future — not started by default
- **Reserved host port:** `OCR_STT_PORT=7015`
- **Role:** turn images and audio into text that Tika, OpenSearch, and dbt can consume
- **Typical flow:** MinIO object → Tesseract or Whisper → text → Kafka topic `enriched-text` → OpenSearch / dbt

Suggested local options when you add them:

- Tesseract: a small Python or official Tesseract image, reading files from MinIO
- Whisper: a local model endpoint (or host Whisper) called from NiFi or Airflow

## Airflow (future orchestration)

Apache Airflow can orchestrate enrichment DAGs (Tika extract, OCR/STT, dbt run, index refresh).

- **Status:** future — not started by default
- **Reserved host port:** `AIRFLOW_PORT=7014`
- **Community MCP:** available for agent access once Airflow is running
- **Role:** schedule and chain enrichment steps instead of manual `docker exec`

A minimal lab DAG would:

1. Pull a new object from MinIO
2. Call Tika (and OCR/STT when present)
3. Publish enriched text to Kafka
4. Run `dbt run` inside `uiip-dbt`
5. Refresh OpenSearch / Neo4j as needed

Do not start Airflow in the default compose stack — it is resource-heavy. Add it as a separate profile when you need orchestration.
