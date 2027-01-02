# Business Use Cases — Layer 6: Investigate & Decide (MCP)

**Business goal:** Let an analyst (or an agent) query every store using natural language and tools.

## Scenario: "Show me all documents and people related to Organization Alpha"

1. Follow Lab 7 to connect your MCP client (Claude Desktop, Cursor, etc.).
2. Example prompts:
   - "Search OpenSearch for Organization Alpha and return the top 5 documents with sources."
   - "In Neo4j, find people within 2 hops of Organization Alpha."
   - "List evidence files in MinIO for case CASE-001."
3. The agent uses the official MCP servers (Neo4j, MongoDB, OpenSearch, MinIO, dbt, Grafana) and community servers (Kafka, Airflow, NiFi, Keycloak).
4. The analyst reviews proposed actions; nothing is written to the graph without confirmation.

The Investigation UI (Investigate layer) simulates this workflow.

## Next action

Continue with [Governance (Keycloak + OPA)](07-governance-keycloak-opa.md). Technical walkthrough: [Lab 7: MCP / Agent Access](../07-agent-mcp.md).

## Conclusion

Investigate scenario complete. An agent can query every store, and writes still need analyst confirmation.
