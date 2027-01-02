# Lab 4: Unified Data Layer

[← Lab 3](03-process-tika-dbt.md) · [All labs](README.md) · [Lab 5 →](05-analyze-gds-rag.md)

**Goal:** Store and index data in specialized stores.

**Services needed:** `mongodb neo4j opensearch minio`. Start them with **Start mongodb, neo4j, opensearch, minio** on the Hands-on labs page of the [control panel](../../uiip-control-panel/README.md), or run `docker compose up -d mongodb neo4j opensearch minio` from `docker-labs/`.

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
2. **Neo4j** (http://localhost:7017): create a relationship.
   ```cypher
   CREATE (p:Person {name: "Person Beta"})-[:MENTIONED_IN]->(d:Document {id: "HUM-2026-001"})
   ```
3. **OpenSearch**: index the sample report.
   ```bash
   curl -X PUT http://localhost:7019/reports/_doc/HUM-2026-001 \
     -H 'Content-Type: application/json' -d @workspace/sample-data/humint-report.json
   ```
4. **MinIO** (http://localhost:7021): create a bucket named `evidence` and upload the sample file.

Vector embeddings for RAG are part of the design. OpenSearch is the option to try here; check that your MongoDB setup supports vector search before relying on it.

## Next action

Confirm each store has the sample record, then continue with [Lab 5: Intelligence and AI Analytics](05-analyze-gds-rag.md) to search and correlate.

## Conclusion

Store succeeded. The case is in MongoDB, relationships are in Neo4j, the report is indexed in OpenSearch, and evidence is in MinIO.
