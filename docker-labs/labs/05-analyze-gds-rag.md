# Lab 5: Intelligence and AI Analytics

[← Lab 4](04-store-polyglot.md) · [All labs](README.md) · [Lab 6 →](06-investigate-workspace.md)

**Goal:** Enrich, correlate and analyze with search, graphs and RAG.

**Services needed:** `neo4j opensearch`. Start them with **Start neo4j, opensearch** on the Hands-on labs page of the [control panel](../../uiip-control-panel/README.md), or run `docker compose up -d neo4j opensearch` from `docker-labs/`.

```mermaid
flowchart LR
  Q[Question] --> F[Full-text]
  Q --> V[Semantic]
  Q --> G[Graph]
  F & V & G --> R[Evidence-linked summary]
```

## Steps

1. Full-text search:
   ```bash
   curl 'http://localhost:7019/reports/_search?q=Alpha&pretty'
   ```
2. Explore relationships in Neo4j:
   ```cypher
   MATCH path = (:Person)-[*1..3]-() RETURN path
   ```
3. **Build it yourself:** write a script in `workspace/` (LangGraph or LlamaIndex with a local model such as Ollama) that embeds documents, combines the searches and cites source record IDs. No script is included yet.

RAG answers should be grounded in records the user is authorized to see. Media analytics (OCR, speech-to-text) and a correlation engine are future additions.

## Next action

Confirm a search returns the sample report, then continue with [Lab 6: Investigation and Decision Support](06-investigate-workspace.md) to work the case.

## Conclusion

Analyze succeeded. Full-text search, graph paths, and a grounded RAG sketch can cite source record IDs for Organization Alpha.
