# Multi-arch dbt-core image for UIIP labs.
# Official ghcr.io/dbt-labs/dbt-core images are published only for linux/amd64.
# Building locally produces a native image on both amd64 and arm64 (Apple Silicon).

FROM python:3.11-slim

# Install a recent dbt-core (no adapter required for the lab scaffold)
RUN pip install --no-cache-dir "dbt-core>=1.8,<1.13"

WORKDIR /usr/app

# Keep the container alive so users can docker exec into it
CMD ["bash", "-c", "echo 'dbt ready. Use docker exec -it uiip-dbt bash' && sleep infinity"]
