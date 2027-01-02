# Business Use Case Tutorials

These short guides show realistic investigation workflows across every layer of the Enhanced UIIP architecture. Technical labs with the same numbering live in the parent folder.

| File | Layer | Focus | Technical lab |
|------|-------|-------|---------------|
| [01-collection-nutch-humint.md](01-collection-nutch-humint.md) | 1 · Collection | Nutch crawl + HUMINT | [01-collection-nutch.md](../01-collection-nutch.md) |
| [02-ingest-nifi-kafka.md](02-ingest-nifi-kafka.md) | 2 · Ingest | NiFi + Kafka validation | [02-ingest-nifi-kafka.md](../02-ingest-nifi-kafka.md) |
| [03-process-tika-dbt.md](03-process-tika-dbt.md) | 3 · Process & Enrich | Tika + dbt | [03-process-tika-dbt.md](../03-process-tika-dbt.md) |
| [04-store-polyglot.md](04-store-polyglot.md) | 4 · Polyglot Store | MongoDB, Neo4j, OpenSearch, MinIO | [04-store-polyglot.md](../04-store-polyglot.md) |
| [05-analyze-gds-rag.md](05-analyze-gds-rag.md) | 5 · Analyze | Neo4j GDS + RAG | [05-analyze-gds-rag.md](../05-analyze-gds-rag.md) |
| [06-investigate-mcp.md](06-investigate-mcp.md) | 6 · Investigate | MCP Agent Access | [07-agent-mcp.md](../07-agent-mcp.md) |
| [07-governance-keycloak-opa.md](07-governance-keycloak-opa.md) | Security & Governance | Keycloak, OPA, Observability | [08-governance-keycloak.md](../08-governance-keycloak.md) |

Start with the technical labs (01–09), then use these for end-to-end business scenarios. Each file ends with a next action and a conclusion.

Nutch is on host port **7010**. dbt publishes **no host port**.
