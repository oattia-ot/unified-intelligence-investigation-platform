# Lab 9: End-to-End Investigation

[← Lab 8](08-governance-keycloak.md) · [All labs](README.md)

**Goal:** Connect a HUMINT report, a case document and video metadata that mention one organization.

**Services needed:** `kafka neo4j minio`. Start them with **Start kafka, neo4j, minio** on the Hands-on labs page of the [control panel](../../uiip-control-panel/README.md), or run `docker compose up -d kafka neo4j minio` from `docker-labs/`.

![Three sources, confirmed by an analyst, form one graph](../../artifacts/investigation.svg)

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

## Next action

Review timeline, evidence, relationships, and references. Then walk the matching business use case for any layer that still needs a scenario pass.

## Conclusion

The end-to-end scenario succeeded. A HUMINT report, a case document, and video metadata that mention Organization Alpha form one traceable graph, reviewed by an analyst.
