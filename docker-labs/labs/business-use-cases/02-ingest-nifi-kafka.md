# Business Use Cases — Layer 2: Ingest

**Business goal:** Reliably land collected data into the platform with validation and schema control.

## Scenario: Ingest a Nutch crawl result and a HUMINT report

1. Ensure NiFi and Kafka are running.
2. In NiFi (https://localhost:7012/nifi):
   - Create a flow that listens on the `humint` and `nutch-raw` Kafka topics.
   - Add processors for basic validation (JSON structure, required fields).
   - Route valid records to the next stage; quarantine invalid ones.
3. Schema Registry (optional addition): register a schema for HUMINT reports so producers and consumers stay compatible.
4. API Gateway (optional): protect external API endpoints that push data into NiFi.

## Next action

Continue with [Process & Enrich (Tika + dbt)](03-process-tika-dbt.md). Technical walkthrough: [Lab 2: Data Integration and Ingestion](../02-ingest-nifi-kafka.md).

## Conclusion

Ingest scenario complete. Validated, schema-checked data is ready for process and enrich.
