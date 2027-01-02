# Business Use Cases — Layer 3: Process & Enrich

**Business goal:** Extract text from documents, enrich records, and transform data for analytics.

## Scenario: Extract text from crawled pages and enrich HUMINT

### Tika

```bash
# From the host (Tika runs on port 7013)
curl -T sample-document.pdf http://localhost:7013/tika
```

Use the extracted text to populate OpenSearch or to feed an LLM summarization step.

Full walkthrough: [dbt tutorial](../03-process-tika-dbt.md). dbt has **no host port**.

### dbt

The dbt service is built locally from `workspace/dbt/Dockerfile` (Python + `dbt-core`).
This produces a native image on both amd64 and arm64 (Apple Silicon). The official
`ghcr.io/dbt-labs/dbt-core` images are amd64-only and fail to pull on ARM64.

1. Build and start dbt (first start builds the image):
   ```bash
   docker compose up -d --build dbt
   ```
2. Enter the container:
   ```bash
   docker exec -it uiip-dbt bash
   ```
3. Inside `/usr/app` (mounted from `workspace/dbt`):
   - Add models that clean and join HUMINT + Nutch-derived entities.
   - Example model idea: `models/stg_humint.sql` that standardizes dates and entity names.
4. Run:
   ```bash
   dbt run
   dbt test
   ```

### Airflow / Spark / Flink / OCR-STT

OCR / STT (Tesseract or Whisper) is future enrichment — reserved host port **7015**. Airflow orchestration of enrichment DAGs is future — reserved host port **7014**; a community MCP server is available once Airflow is running. For the lab, use Tika + dbt + NiFi flows.

## Next action

Continue with [Polyglot Store](04-store-polyglot.md). Technical walkthrough: [Lab 3: dbt Process & Enrich](../03-process-tika-dbt.md).

## Conclusion

Process and enrich scenario complete. Clean, analytics-ready data is ready to store.
