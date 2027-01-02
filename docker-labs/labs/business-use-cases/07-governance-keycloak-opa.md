# Business Use Cases — Security & Governance

**Business goal:** Control who can access what, enforce policy, and observe the platform.

## Scenario: Restrict an agent to read-only access on case CASE-001

- **Keycloak:** Create roles (Analyst, Reviewer, Admin) and assign users.
- **OPA:** Policy that allows an agent to read OpenSearch and Neo4j but blocks writes unless the user has the Reviewer role.
- **OpenMetadata:** Catalog the HUMINT and Nutch-derived datasets, with lineage from collection to analysis.
- **Grafana + OpenTelemetry:** Dashboards for NiFi throughput, Kafka lag, and MCP request rates.

## Next action

Walk [Lab 9: End-to-End Investigation](../09-end-to-end.md) to connect the three sources into one reviewed picture.

## Conclusion

Governance scenario complete. Access is least-privilege, actions are auditable, and the platform is observable.
