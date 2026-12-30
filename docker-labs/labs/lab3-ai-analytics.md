# Lab 3: Intelligence and AI Analytics

[← Lab 2](lab2-unified-data-layer.md) · [All labs](../README.md) · [Lab 4 →](lab4-investigation-workspace.md)

**Goal:** Enrich, correlate and analyze with search, graphs and RAG.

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
   curl 'http://localhost:9200/reports/_search?q=Alpha&pretty'
   ```
2. Explore relationships in Neo4j:
   ```cypher
   MATCH path = (:Person)-[*1..3]-() RETURN path
   ```
3. **Build it yourself:** write a script in `workspace/` (LangGraph or LlamaIndex with a local model such as Ollama) that embeds documents, combines the searches and cites source record IDs. No script is included yet.

RAG answers should be grounded in records the user is authorized to see. Media analytics (OCR, speech-to-text) and a correlation engine are future additions.
