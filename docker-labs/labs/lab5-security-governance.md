# Lab 5: Security and Governance

[← Lab 4](lab4-investigation-workspace.md) · [All labs](../README.md) · [Lab 6 →](lab6-end-to-end-scenario.md)

**Goal:** Apply identity, access control, audit and evidence integrity across every layer.

```mermaid
flowchart LR
  U[User] --> K[Keycloak] -. future .-> S[NiFi, Neo4j, OpenSearch, MinIO]
```

## Steps

1. Log in at http://localhost:8081.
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
