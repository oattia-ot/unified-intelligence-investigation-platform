# Business Use Cases — Layer 4: Polyglot Store

**Business goal:** Store different data types in the system best suited for them.

## Scenario: Case metadata in MongoDB, relationships in Neo4j, search in OpenSearch, evidence in MinIO

- **MongoDB:** Operational case documents (status, assignee, classification).
- **Neo4j:** Entities (people, organizations) and confirmed relationships.
- **OpenSearch:** Full-text search over extracted document content and reports.
- **MinIO + Iceberg:** Original evidence files (PDFs, images) with optional Iceberg tables for large analytical datasets.

Use the Investigation UI Store layer for quick links to each console, or connect via the respective MCP servers (see Lab 7).

## Next action

Continue with [Analyze (GDS + RAG)](05-analyze-gds-rag.md). Technical walkthrough: [Lab 4: Unified Data Layer](../04-store-polyglot.md).

## Conclusion

Store scenario complete. Each data type is in the system best suited for it.
