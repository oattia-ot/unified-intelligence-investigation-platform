# Lab 1: Nutch Collection

[All labs](README.md) · [Lab 2 →](02-ingest-nifi-kafka.md)

**UIIP use case:** Layer 1 — Collection & Sources  
**Business goal:** Collect open-source intelligence (OSINT) about a target organization and hand raw pages to the ingest layer.

This tutorial uses the `nutch` service already in `docker-compose.yml`. Nutch has **no interactive web UI**; you run crawls with `docker exec`. Its host port is **7010** (container 8081).

## Why Nutch in UIIP

UIIP’s collection layer gathers signals from different sources:

| Source | How it enters the platform |
|---|---|
| OSINT (web) | Nutch crawl → Kafka topic `nutch-raw` |
| HUMINT | Sample JSON → NiFi → Kafka topic `humint` |
| VISINT / media | Objects in MinIO, later OCR/STT |
| External APIs | JSON dropped onto the same ingest path |

Nutch is the OSINT collector. The Investigation UI Collection layer shows this source as part of the unified picture.

## Prerequisites

- Platform running (`docker compose up -d` from `docker-labs/`, or Start Platform in the control panel on port **7001**)
- Seeds directory: `docker-labs/workspace/nutch-seeds/`

## 1. Start Nutch

```bash
cd docker-labs
docker compose up -d nutch
docker compose ps nutch
```

## 2. Prepare seeds for Organization Alpha

```bash
mkdir -p workspace/nutch-seeds
echo "https://example.com/org-alpha" >> workspace/nutch-seeds/seed.txt
```

Use public URLs only. This is a lab exercise — do not crawl targets you are not allowed to access.

## 3. Run a small crawl

```bash
docker exec -it uiip-nutch bash
```

Inside the container:

```bash
# 1. Inject the seeds (mounted at /seeds)
nutch inject /tmp/crawldb /seeds

# 2. Generate fetch list (correct syntax)
nutch generate /tmp/crawldb /tmp/segments -topN 5

# 3. Fetch the generated segment
# (Nutch prints the segment name; use the latest one)
nutch fetch /tmp/segments/$(ls -t /tmp/segments | head -1)

# 4. Parse
nutch parse /tmp/segments/$(ls -t /tmp/segments | head -1)

# 5. Update the crawl DB
nutch updatedb /tmp/crawldb /tmp/segments/$(ls -t /tmp/segments | head -1)
```

Exact commands depend on the image’s layout. The container stays up so you can iterate.

## 4. Hand results to the next UIIP layer

Publish crawl output (or a representative page) to Kafka so NiFi and the rest of the platform can process it:

```bash
# From the host, or from a producer container on the uiip-net network
docker exec uiip-kafka /opt/kafka/bin/kafka-topics.sh \
  --bootstrap-server localhost:9092 --create --if-not-exists --topic nutch-raw

echo '{"source":"nutch","url":"https://example.com/org-alpha","title":"Organization Alpha"}' | \
  docker exec -i uiip-kafka /opt/kafka/bin/kafka-console-producer.sh \
  --bootstrap-server localhost:9092 --topic nutch-raw
```

`localhost:9092` above is **inside** the Kafka container. From the host, Kafka is on **localhost:7011**.

### Quick verification

From another container on the same network:

```bash
docker exec -it uiip-kafka /opt/kafka/bin/kafka-topics.sh --bootstrap-server localhost:9092 --list
```

Or from the host (if advertised correctly):

```bash
docker exec -it uiip-kafka /opt/kafka/bin/kafka-topics.sh --bootstrap-server uiip-kafka:9092 --list
```

Expected output when the topic has been created (sample producer or a real crawl):

```text
__consumer_offsets
nutch-raw
```

`nutch-raw` is the Lab 1 topic. `__consumer_offsets` is Kafka’s internal topic (it appears once a consumer has connected) and is normal. The Docker Debug promo line that sometimes follows is not part of the Kafka result.

## Next action

Confirm a payload is on `nutch-raw`, then continue with [Lab 2: Data Integration and Ingestion](02-ingest-nifi-kafka.md) so NiFi can validate and route the raw pages.

## Conclusion

Collection succeeded. Nutch (or the sample producer) has handed OSINT for Organization Alpha to Kafka on `nutch-raw`. A topic list that includes `nutch-raw` is the pass condition. `__consumer_offsets` is Kafka’s internal topic and can be ignored.
