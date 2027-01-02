# Lab 8: Security and Governance

[← Lab 7](07-agent-mcp.md) · [All labs](README.md) · [Lab 9 →](09-end-to-end.md)

**Goal:** Apply identity, access control, audit and evidence integrity across every layer.

**Services needed:** `keycloak`. Start them with **Start keycloak** on the Hands-on labs page of the [control panel](../../uiip-control-panel/README.md), or run `docker compose up -d keycloak` from `docker-labs/`.

```mermaid
flowchart LR
  U[User] --> K[Keycloak] -. future .-> S[NiFi, Neo4j, OpenSearch, MinIO]
```

## Steps

1. Log in at http://localhost:7023.
2. Create a realm `uiip` with roles `analyst`, `investigator` and `admin`, then add sample users.
3. Plan how NiFi, Neo4j, OpenSearch and MinIO could use the same identity provider.
4. Hash an evidence file and store the hash with the case:
   ```bash
   shasum -a 256 workspace/sample-data/humint-report.json
   ```
5. Review NiFi provenance for lineage.

## Design checklist

RBAC and ABAC · encryption at rest and in transit · data classification · audit trail · lineage · retention and legal holds · immutable evidence · human approval.

The lab does not enforce these yet.

## Next action

Confirm the realm and the evidence hash, then continue with [Lab 9: End-to-End Investigation](09-end-to-end.md) to connect three sources into one picture.

## Conclusion

Governance is in place for the lab. Keycloak has a `uiip` realm and roles, and an evidence file has a stored hash. Enforcement across every service is still a design step.
