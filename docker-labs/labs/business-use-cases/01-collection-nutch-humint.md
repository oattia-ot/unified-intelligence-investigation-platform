# Business Use Cases — Layer 1: Collection & Sources

**Business goal:** Collect open-source intelligence (OSINT) and human-source reports to support an investigation.

## Scenario: Competitive intelligence on a target organization

You need to gather publicly available information about "Organization Alpha" from the web and ingest a human source report.

### Nutch (web crawl)

Full walkthrough: [Nutch tutorial](../01-collection-nutch.md) (host port **7010**).


1. Start the platform (including Nutch):
   ```bash
   docker compose up -d nutch
   ```
2. Prepare seeds:
   ```bash
   echo "https://example.com/org-alpha" >> workspace/nutch-seeds/seed.txt
   ```
3. Enter the Nutch container and run a small crawl:
   ```bash
   docker exec -it uiip-nutch bash
   # 1. Inject the seeds (mounted at /seeds)
   nutch inject /tmp/crawldb /seeds

   # 2. Generate fetch list
   nutch generate /tmp/crawldb /tmp/segments -topN 5

   # 3. Fetch, parse, and update (use latest segment)
   SEGMENT=$(ls -t /tmp/segments | head -1)
   nutch fetch /tmp/segments/$SEGMENT
   nutch parse /tmp/segments/$SEGMENT
   nutch updatedb /tmp/crawldb /tmp/segments/$SEGMENT
   ```
4. Crawl output can be published to Kafka topic `nutch-raw` for the next layer.

### HUMINT

Drop a JSON report into `workspace/sample-data/` (see Lab 1). NiFi or a simple producer can publish it to the `humint` Kafka topic.

### SIGINT / VISINT / External APIs

Simulate by uploading media metadata or API response JSON to the same ingest path. The Investigation UI Collection layer shows status for these sources.

## Next action

Continue with [Ingest (NiFi + Kafka)](02-ingest-nifi-kafka.md). Technical walkthrough: [Lab 1: Nutch Collection](../01-collection-nutch.md).

## Conclusion

Collection scenario complete. Raw web pages and the HUMINT report are available for the ingest layer.
