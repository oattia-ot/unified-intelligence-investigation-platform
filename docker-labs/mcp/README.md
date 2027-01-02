# MCP / Agent Access Layer for UIIP

This directory contains configuration examples, setup guides, and tutorials for integrating Model Context Protocol (MCP) servers with the Unified Intelligence & Investigation Platform.

The MCP layer allows AI agents (Claude, Cursor, VS Code Copilot, etc.) to safely interact with platform components using natural language.

## Official / Recommended MCP Servers

| Component | MCP Server | Type | Repository / Install | Notes |
|-----------|------------|------|----------------------|-------|
| Neo4j | Official | Official | `pip install neo4j-mcp-server` or GitHub neo4j/mcp | Schema + read/write Cypher + GDS |
| MongoDB | Official | Official | Docker `mongodb/mongodb-mcp-server` or docs | Atlas + self-hosted, vector search support |
| OpenSearch | Official | Official | `pip install opensearch-mcp-server-py` | Core search, mapping, health tools |
| MinIO | Official (AIStor) | Official | `quay.io/minio/aistor/mcp-server-aistor` | Bucket/object ops; community alternatives exist |
| dbt | Official | Official | `uvx dbt-mcp` (dbt-labs/dbt-mcp) | Local + platform; CLI, Semantic Layer, Discovery |
| Grafana | Official | Official | `uvx mcp-grafana` (grafana/mcp-grafana) | Dashboards, metrics, alerts |
| Kafka | Community | Community | tuannvm/kafka-mcp-server, wklee610/kafka-mcp, etc. | Produce/consume, topics, lag |
| Airflow | Community | Community | astronomer/astro-airflow-mcp, abhishekbhakat/airflow-mcp-server | DAG list/trigger, task logs |
| NiFi | Community | Community | cloudera/NiFi-MCP-Server, ms82119/NiFiMCP | Flow inspection, processor control |
| Keycloak | Community | Community | sshaaf/keycloak-mcp-server, dockndevai/mcp-keycloak | Users, roles, realms, clients |

## Quick Start

1. Start the core UIIP stack (`./scripts/start-uiip.sh` or control panel).
2. Install `uv` (recommended) or `pip` / Docker for the MCP servers you need.
3. Copy an example config from `configs/` into your MCP client (Claude Desktop, Cursor, etc.).
4. Set environment variables for connection strings and credentials (use demo values from `.env` for the lab).
5. Ask your agent questions like:
   - "Show me the schema of the Neo4j graph"
   - "Search OpenSearch for reports mentioning Organization Alpha"
   - "List MinIO buckets and recent evidence objects"
   - "What DAGs are running in Airflow?"

See individual tutorials in `../labs/` (especially Lab 7) and the detailed setup notes below.

## Security Notes (Lab Only)

- Use read-only modes where available.
- Never use production credentials.
- MCP servers run with the privileges of the configured service account — follow least privilege.
- The lab uses demo passwords; change them before any non-local use.

## Next Steps

- Follow [Lab 7: MCP Agent Access Layer](../labs/07-agent-mcp.md)
- Review example client configs in `configs/`
- Extend with your own tools or additional community MCP servers
