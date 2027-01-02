# Lab 7: MCP / Agent Access Layer

[← Lab 6](06-investigate-workspace.md) · [All labs](README.md) · [Lab 8 →](08-governance-keycloak.md)

**Goal:** Connect AI agents to UIIP services via Model Context Protocol (MCP) servers so investigators can query, explore, and act on data using natural language while preserving governance.

**Services needed:** Core stack (`kafka nifi mongodb neo4j opensearch minio keycloak`) plus optional additions (Airflow, Grafana, Schema Registry). Start the core platform first.

```mermaid
flowchart TD
  A[AI Agent<br/>Claude / Cursor / etc.] --> M[MCP Client]
  M --> N[Neo4j MCP]
  M --> Mo[MongoDB MCP]
  M --> O[OpenSearch MCP]
  M --> Mi[MinIO MCP]
  M --> K[Kafka MCP]
  M --> Ni[NiFi MCP]
  M --> Ke[Keycloak MCP]
  M --> G[Grafana MCP]
  M --> D[dbt MCP]
  M --> Af[Airflow MCP]
  N & Mo & O & Mi & K & Ni & Ke & G & D & Af --> S[UIIP Services]
```

## 1. Prerequisites

- Core UIIP running (see main README).
- An MCP-capable client: Claude Desktop, Cursor, VS Code with MCP support, or the MCP Inspector.
- `uv` installed (recommended): `curl -LsSf https://astral.sh/uv/install.sh | sh` or `pip install uv`.

## 2. Neo4j MCP (Official)

```bash
# Install
pip install neo4j-mcp-server
# or: uvx neo4j-mcp-server

# Environment (example for lab)
export NEO4J_URI=bolt://localhost:7018
export NEO4J_USERNAME=neo4j
export NEO4J_PASSWORD=uiip_demo_password
export NEO4J_DATABASE=neo4j
# Optional: NEO4J_READ_ONLY=true
```

**Client config snippet** (Claude Desktop / Cursor):

```json
{
  "mcpServers": {
    "neo4j": {
      "command": "uvx",
      "args": ["neo4j-mcp-server"],
      "env": {
        "NEO4J_URI": "bolt://localhost:7018",
        "NEO4J_USERNAME": "neo4j",
        "NEO4J_PASSWORD": "uiip_demo_password"
      }
    }
  }
}
```

**Try it:**
- "What is the schema of the graph?"
- "Show people mentioned in documents"
- "Run a Cypher query to find paths between Organization Alpha and any Person"

Tools include `get-schema`, `read-cypher`, `write-cypher`, and GDS procedure listing.

## 3. MongoDB MCP (Official)

Use the official Docker image or follow MongoDB docs.

```bash
# Example with Docker (stdio via client)
# See https://www.mongodb.com/docs/mcp-server/
```

Typical tools: list collections, find, aggregate, create indexes (including vector), describe schema.

## 4. OpenSearch MCP (Official)

```bash
pip install opensearch-mcp-server-py
# or uvx opensearch-mcp-server-py
```

Environment:
```
OPENSEARCH_HOSTS=http://localhost:7019
# Security is disabled in the lab
```

Tools: list indexes, get mapping, search, cluster health, count, etc.

## 5. MinIO MCP

Official AIStor MCP or community Python servers.

Example community-style config points at `localhost:7020` with access/secret keys from `.env`.

Tools: list buckets, list objects, get/put object, presigned URLs.

## 6. Other MCP Servers

| Server | Quick install / start | Key capability |
|--------|-----------------------|----------------|
| Kafka (community) | See tuannvm/kafka-mcp-server or similar | List topics, consume, produce, lag |
| Airflow (community) | astronomer/astro-airflow-mcp or pip packages | List DAGs, trigger, task logs |
| NiFi (community) | cloudera/NiFi-MCP-Server or ms82119/NiFiMCP | Inspect flows, processors, provenance |
| Keycloak (community) | sshaaf/keycloak-mcp-server | List users, roles, realms |
| Grafana (official) | `uvx mcp-grafana` | Dashboards, metrics, alerts |
| dbt (official) | `uvx dbt-mcp` | Models, lineage, Semantic Layer, CLI |

## 7. Combined Agent Workflow Example

With multiple MCP servers connected:

1. Agent uses **OpenSearch MCP** to search for "Organization Alpha".
2. Agent uses **Neo4j MCP** to expand relationships from the matching documents.
3. Agent uses **MinIO MCP** to retrieve the original evidence object.
4. Agent uses **MongoDB MCP** to update the case with an analyst note.
5. Human reviews and approves.

## 8. Governance Considerations

- Prefer read-only modes.
- Log MCP tool calls.
- Combine with Keycloak for identity and OPA for policy (future lab).
- Evidence hashes and provenance remain authoritative; agents propose, humans decide.

**Key idea:** MCP turns the polyglot stores and tools into a unified, agent-accessible investigation surface while keeping human oversight.

## Resources

- [MCP specification](https://modelcontextprotocol.io)
- Official docs linked in `docker-labs/mcp/README.md`
- Example configs in `docker-labs/mcp/configs/`

## Next action

Confirm the client can read Neo4j or OpenSearch, then continue with [Lab 8: Security and Governance](08-governance-keycloak.md) to apply identity and evidence integrity.

## Conclusion

Agent access succeeded. An MCP client can query UIIP stores in natural language, and writes still require analyst confirmation.
