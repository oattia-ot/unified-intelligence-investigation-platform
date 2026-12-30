# Lab 4: Investigation and Decision Support

[← Lab 3](lab3-ai-analytics.md) · [All labs](../README.md) · [Lab 5 →](lab5-security-governance.md)

**Goal:** Work a case with search, timeline, entity graph and evidence.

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
