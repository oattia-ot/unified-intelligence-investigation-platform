# Lab 2: Data Integration and Ingestion

[← Lab 1](01-collection-nutch.md) · [All labs](README.md) · [Lab 3 →](03-process-tika-dbt.md)

**Goal:** validate an intelligence report in NiFi and publish it to Kafka.

![Generate, validate, tag and publish to Kafka](../../artifacts/data-journey.svg)

## Before you start

Start `kafka` and `nifi` (**Start kafka, nifi** on the control panel's Hands-on labs page, or `docker compose up -d kafka nifi` from `docker-labs/`). NiFi can take a few minutes.

Open https://localhost:7012/nifi, accept the self-signed certificate, and log in with `admin` / `uiip_demo_password`.

## 1. Create the topic

```bash
docker exec uiip-kafka /opt/kafka/bin/kafka-topics.sh --bootstrap-server localhost:9092 --create --if-not-exists --topic humint
```

## 2. Build the flow

**Option A: import** [`artifacts/lab1-nifi-2.13-flow.json`](artifacts/lab1-nifi-2.13-flow.json) (recommended)

1. Drag a **Process Group** onto the canvas.
2. In the dialog, use the upload (browse) icon, select the file and add the group.
3. Double-click the group. Check the Kafka connection service is enabled (step 3), then start the processors.

**Option B: build it by hand**

1. Add **GenerateFlowFile**, with **Custom Text**:
   ```json
   {"source":"HUMINT","type":"report","id":"HUM-2026-001","title":"Sample Human Source Report"}
   ```
2. Add **ValidateJson** and **UpdateAttribute** (`lab.source` = `HUMINT`, `lab.validated` = `true`).
3. Connect `success` → ValidateJson, then `valid` → UpdateAttribute. Auto-terminate `invalid` and `failure`.
4. Add **PublishKafka** after UpdateAttribute.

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

## 3. Connect NiFi to Kafka

In the process group, open **Controller Services**, add **Kafka3ConnectionService**, set the values and enable it.

| Property | Value |
|---|---|
| Bootstrap Servers | `uiip-kafka:9092` |
| Security Protocol | `PLAINTEXT` |

| Processor | Setting |
|---|---|
| PublishKafka | Topic Name `humint`, Transactions Enabled `false` |
| ConsumeKafka (optional) | Group ID `uiip-lab1`, Topics `humint`, Auto Offset Reset `earliest` |

## 4. Verify

```bash
docker exec uiip-kafka /opt/kafka/bin/kafka-console-consumer.sh --bootstrap-server localhost:9092 --topic humint --from-beginning --max-messages 5
```

Then right-click a processor and choose **View data provenance**.

## Reset NiFi (deletes your flows)

```bash
docker compose rm -sf nifi
docker volume ls -q | grep '^uiip-platform_nifi' | xargs docker volume rm
docker compose up -d nifi
```

**Key idea:** source adapters, validation and provenance. API Gateway and Schema Registry are future additions.

## Next action

Confirm the consumer shows the validated JSON, then continue with [Lab 3: dbt Process & Enrich](03-process-tika-dbt.md) to extract and standardize the records.

## Conclusion

Ingest succeeded. A valid HUMINT record was checked in NiFi and published to the `humint` topic, with provenance available on the flow.
