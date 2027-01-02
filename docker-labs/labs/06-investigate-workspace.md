# Lab 6: Investigation and Decision Support

[← Lab 5](05-analyze-gds-rag.md) · [All labs](README.md) · [Lab 7 →](07-agent-mcp.md)

**Goal:** Work a case with search, timeline, entity graph and evidence.

**Services needed:** `mongodb neo4j`. Start them with **Start mongodb, neo4j** on the Hands-on labs page of the [control panel](../../uiip-control-panel/README.md), or run `docker compose up -d mongodb neo4j` from `docker-labs/`.

```mermaid
flowchart LR
  C[Case] --> E[Evidence] --> G[Entity graph] --> S[AI draft] --> H{Analyst review} --> F[Finding]
```

## Steps

1. Reuse `CASE-001` from Lab 2.
2. Record which MinIO object belongs to it:
   ```bash
   docker exec uiip-mongodb mongosh -u uiip -p uiip_demo_password --authenticationDatabase admin uiip \
     --eval 'db.cases.updateOne({id:"CASE-001"},{$push:{evidence:"evidence/humint-report.json"}})'
   ```
3. View the entity graph in Neo4j Browser.
4. Draft a summary, then add `analyst_reviewed: true` only after a person checks it.

There is no case UI or timeline view in the lab yet. Consequential decisions always need human review.

## Next action

Confirm the case has evidence and a reviewed finding, then continue with [Lab 7: MCP / Agent Access Layer](07-agent-mcp.md) to query the same stores from an agent.

## Conclusion

Investigate succeeded. CASE-001 has evidence, an entity graph, and a human-reviewed finding. Consequential decisions stay with the analyst.
