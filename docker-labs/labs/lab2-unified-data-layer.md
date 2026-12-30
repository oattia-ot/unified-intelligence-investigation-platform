# Lab 2: Unified Data Layer

[← Lab 1](lab1-ingestion-layer.md) · [All labs](../README.md) · [Lab 3 →](lab3-ai-analytics.md)

**Goal:** Store and index data in specialized stores.

```mermaid
flowchart LR
  D[Data] --> M[(MongoDB: cases)]
  D --> G[(Neo4j: relationships)]
  D --> O[(OpenSearch: search)]
  D --> B[(MinIO: evidence)]
```

## Steps

1. **MongoDB**: create a case.
   ```bash
   docker exec uiip-mongodb mongosh -u uiip -p uiip_demo_password --authenticationDatabase admin uiip \
     --eval 'db.cases.insertOne({id:"CASE-001", title:"Sample case"})'
   ```
2. **Neo4j** (http://localhost:7474): create a relationship.
   ```cypher
   CREATE (p:Person {name: "Person Beta"})-[:MENTIONED_IN]->(d:Document {id: "HUM-2026-001"})
   ```
3. **OpenSearch**: index the sample report.
   ```bash
   curl -X PUT http://localhost:9200/reports/_doc/HUM-2026-001 \
     -H 'Content-Type: application/json' -d @workspace/sample-data/humint-report.json
   ```
4. **MinIO** (http://localhost:9001): create a bucket named `evidence` and upload the sample file.

Vector embeddings for RAG are part of the design. OpenSearch is the option to try here; check that your MongoDB setup supports vector search before relying on it.
