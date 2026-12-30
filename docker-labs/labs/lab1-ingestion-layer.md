# Lab 1: Data Integration and Ingestion

[All labs](../README.md) · [Lab 2 →](lab2-unified-data-layer.md)

**Goal:** See how SIGINT, HUMINT, VISINT and case data enter the platform.

```mermaid
flowchart LR
  A[Sources] --> B[NiFi] --> C[Kafka]
```

## Prerequisites (NiFi HTTPS)

NiFi 2.x (`apache/nifi:latest`) no longer supports plain HTTP.  
It always starts on **HTTPS port 8443**.

Make sure the `nifi` service in `docker-compose.yml` uses the fixed HTTPS configuration (port 8443, single-user credentials). Then reset and start:

```bash
# from docker-labs/
docker compose down nifi
docker volume rm $(docker volume ls -q | grep nifi) || true
docker compose up -d nifi

# wait until healthy
docker compose ps nifi
```

Open: **https://localhost:8443/nifi**  
(Accept the self-signed certificate warning)

Login: **admin** / **adminadminadmin**

## Kafka advertised listeners fix

By default Kafka advertises `localhost:9092`. Inside the NiFi container that points to NiFi itself, so publishing fails.

In `docker-compose.yml`, change the Kafka service advertised listeners to the Docker name:

```yaml
KAFKA_ADVERTISED_LISTENERS: PLAINTEXT://uiip-kafka:9092
```

Then restart Kafka:

```bash
docker compose up -d kafka
```

## Steps

1. Create a topic and send the sample report (run from `docker-labs/`):
   ```bash
   K=/opt/kafka/bin
   docker exec uiip-kafka $K/kafka-topics.sh --bootstrap-server localhost:9092 --create --if-not-exists --topic humint
   tr -d '\n' < workspace/sample-data/humint-report.json |
     docker exec -i uiip-kafka $K/kafka-console-producer.sh --bootstrap-server localhost:9092 --topic humint
   docker exec uiip-kafka $K/kafka-console-consumer.sh --bootstrap-server localhost:9092 --topic humint --from-beginning --max-messages 1
   ```

2. Open NiFi at https://localhost:8443/nifi (login: admin / adminadminadmin).

3. **Option A — Import the ready-made flow** (recommended):
   - Download `labs/artifacts/lab1-nifi-flow.json`.
   - In the NiFi UI, drag a **Process Group** onto the canvas.
   - Double-click the new Process Group to enter it.
   - Inside the Process Group, use the Upload / Browse control and select `lab1-nifi-flow.json`.
   - The flow **GenerateFlowFile → ValidateJson → UpdateAttribute** appears.
   - Start all three processors (right-click → Start).
   - Right-click the connection between ValidateJson and UpdateAttribute → **View data provenance** and inspect the events.
   - Only records that pass validation continue to UpdateAttribute. Invalid records are auto-terminated.

4. **Option B — Build it manually** (validate before final processing):
   - Drag **GenerateFlowFile** onto the canvas.  
     In Properties, set **Custom Text** to:
     ```json
     {"source":"HUMINT","type":"report","id":"HUM-2026-001","title":"Sample Human Source Report"}
     ```
   - Drag **ValidateJson** onto the canvas.
   - Drag **UpdateAttribute** onto the canvas.  
     Add attributes: `lab.source` = `HUMINT`, `lab.validated` = `true`.
   - Connect:
     - GenerateFlowFile (`success`) → ValidateJson
     - ValidateJson (`valid`) → UpdateAttribute
   - On ValidateJson, auto-terminate the `invalid` relationship.
   - Start all processors.
   - Right-click the connection after ValidateJson → **View data provenance**.

### How to set the JSON Schema on ValidateJson

1. Right-click **ValidateJson** → **Configure**.
2. Go to the **Properties** tab.
3. Set **JSON Schema** to exactly this value (paste as a single line or multi-line):

```json
{
  "$schema": "http://json-schema.org/draft-07/schema#",
  "type": "object",
  "required": ["source", "type", "id", "title"],
  "properties": {
    "source": { "type": "string" },
    "type": { "type": "string" },
    "id": { "type": "string" },
    "title": { "type": "string" },
    "classification": { "type": "string" }
  }
}
```

4. Set **Schema Version** to `Draft 7` if the property is present.
5. Click **Apply**.

Any FlowFile whose content is valid JSON and contains the four required fields will follow the `valid` relationship. Everything else goes to `invalid`.

## Publish / Consume Kafka from NiFi

NiFi 2.x processors require a **Kafka Connection Service**.

### 1. Create the Controller Service

1. Hamburger menu (top-right) → **Controller Settings**.
2. **Controller Services** tab → **+** → search **KafkaConnectionService** (or Kafka3ConnectionService).
3. Add it, then click the pencil to configure:

| Property | Value |
|----------|--------|
| **Bootstrap Servers** | `uiip-kafka:9092` |
| **Security Protocol** | `PLAINTEXT` |

4. **Apply**, then click the lightning bolt to **Enable** the service.

### 2. Configure PublishKafka

| Property | Value |
|----------|--------|
| **Kafka Connection Service** | the service you just enabled |
| **Topic Name** | `humint` |
| **Transactions Enabled** | `false` |
| **Delivery Guarantee** | `Best Effort` (or Guarantee Replicated Delivery) |

Connect UpdateAttribute (`success`) → PublishKafka and start it.

### 3. Configure ConsumeKafka (optional)

| Property | Value |
|----------|--------|
| **Kafka Connection Service** | same service |
| **Group ID** | `uiip-lab1` |
| **Topics** | `humint` |
| **Auto Offset Reset** | `earliest` |

### 4. Verify

```bash
docker exec uiip-kafka /opt/kafka/bin/kafka-console-consumer.sh \
  --bootstrap-server localhost:9092 \
  --topic humint \
  --from-beginning \
  --max-messages 5
```

**Key idea:** source adapters, streaming and batch ingestion, **validation** and provenance. API Gateway and Schema Registry are future additions.
