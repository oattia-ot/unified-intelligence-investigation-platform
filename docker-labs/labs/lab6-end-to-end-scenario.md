# Lab 6: End-to-End Investigation

[← Lab 5](lab5-security-governance.md) · [All labs](../README.md)

**Goal:** Connect a HUMINT report, a case document and video metadata that mention one organization.

```mermaid
flowchart LR
  H[HUMINT report] & D[Document] & V[Video metadata] --> R{Analyst confirms match} --> G[(Knowledge graph)] --> S[Evidence-linked summary]
```

## Before you start

Only the HUMINT sample is included. Create two more JSON files in `workspace/sample-data/` that mention **Organization Alpha**: `investigation-case.json` and `visint-metadata.json`.

## Steps

1. **Arrive**: upload all three files to MinIO.
2. **Ingest**: send them through Kafka (Lab 1).
3. **Enrich**: extract the entities by hand or with an NLP service.
4. **Resolve**: propose matches and confirm them as the analyst.
5. **Graph**: add confirmed, evidence-backed relationships.
   ```cypher
   MERGE (o:Organization {name: "Organization Alpha"})
   MERGE (d:Document {id: "HUM-2026-001"})
   MERGE (o)-[:MENTIONED_IN]->(d)
   ```
6. **Analyze**: summarize with source IDs.
7. **Review**: check timeline, evidence, relationships and references.

**Outcome:** one traceable picture built from three sources.
