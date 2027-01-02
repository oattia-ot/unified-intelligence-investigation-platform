# Lab 3: dbt Process & Enrich

[← Lab 2](02-ingest-nifi-kafka.md) · [All labs](README.md) · [Lab 4 →](04-store-polyglot.md)

**UIIP use case:** Layer 3 — Process & Enrich  
**Business goal:** Clean and standardize collected intelligence so analysts can search, graph, and investigate it.

dbt is included as a **local build** (`uiip-dbt:local` from `workspace/dbt/Dockerfile`). It works on amd64 and arm64. **No host port is published** — you use `docker exec` only.

## Why dbt in UIIP

Collection and ingest produce raw records (HUMINT JSON, Nutch pages, Tika text). dbt turns those into analytics-ready models:

| Upstream | What dbt does | Downstream |
|---|---|---|
| HUMINT reports | Standardize dates, names, case ids | MongoDB / Neo4j load |
| Nutch + Tika text | Clean entities and source URLs | OpenSearch index |
| Future OCR/STT text | Same enrichment models | Search and graph |
| Future Airflow | Orchestrates `dbt run` | Scheduled refresh |

Official dbt MCP exists, so an agent can later inspect models. Airflow (reserved port **7014**) can orchestrate the DAG when you add it.

## Prerequisites

- Platform running, including MongoDB (dbt depends on it in compose)
- Project mounted at `/usr/app` from `docker-labs/workspace/dbt/`

## 1. Build and start dbt

```bash
cd docker-labs
docker compose up -d --build dbt
docker compose ps dbt
```

There is no `localhost` URL for dbt. Confirm the container is up, then enter it.

## 2. Enter the container

```bash
docker exec -it uiip-dbt bash
cd /usr/app
dbt --version
```

## 3. Add a model for the Organization Alpha use case

Create `models/stg_humint.sql` (on the host under `workspace/dbt/models/`, or inside the container):

```sql
-- Standardize a HUMINT report for the investigation workspace
select
  'HUM-2026-001' as report_id,
  'Organization Alpha' as entity_name,
  'organization' as entity_type,
  current_timestamp as standardized_at
```

This is a scaffold. Point it at a real source (seed, MongoDB via an adapter, or a Kafka-landed table) when you wire storage.

## 4. Run and test

```bash
dbt run
dbt test
```

## 5. Connect to the rest of UIIP

1. **Tika** (host port **7013**) extracts text from documents before dbt cleans it:
   ```bash
   curl -T sample-document.pdf http://localhost:7013/tika
   ```
2. **OpenSearch** (host port **7019**) indexes the cleaned text for Lab 3 search.
3. **Neo4j** (HTTP **7017**, Bolt **7018**) receives resolved entities for the graph.
4. **Investigation UI** ([http://localhost:7002](http://localhost:7002)) shows the Process layer, including dbt (no port), OCR/STT (reserved **7015**), and Airflow (reserved **7014**).

## Next action

Confirm `dbt run` and `dbt test` pass, then continue with [Lab 4: Unified Data Layer](04-store-polyglot.md) to store the results in MongoDB, Neo4j, OpenSearch, and MinIO.

## Conclusion

Process and enrich succeeded. Tika extracted text and dbt produced clean, tested models from HUMINT and crawl-derived records.
