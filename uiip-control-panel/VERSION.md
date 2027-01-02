# UIIP Control Panel — Version History

## v0r2m13 (2027-01-02)

### Changes
- Coordinated with platform v0r2m13: documentation link and image reference fixes; Hands-on labs section removed from this README (labs live in the Investigation UI). No control-panel UI change.

## v0r2m12 (2027-01-02)

### Changes
- Coordinated with platform v0r2m12: Lab 1 Quick verification expected output (`nutch-raw`). No control-panel UI change.

## v0r2m11 (2027-01-02)

### Changes
- Coordinated with platform v0r2m11: yellow confirmation prompt in `clean-all.sh`, Lab 1 Kafka quick verification, and copy buttons on lab code snippets in the Investigation UI. No control-panel UI change.

## v0r2m10 (2027-01-02)

### Changes
- Coordinated with cleanup script: confirmation prompt and stop-all-services-first (v0r2m10).

## v0r2m9 (2027-01-02)

### Changes
- Coordinated with platform cleanup script update (`clean-all.sh` `--venv` / `--temp`; `--deep` includes both).

## v0r2m8 (2027-01-02)

### Changes
- Coordinated with Investigation UI labs reorder (v0r2m8). No control-panel UI change; labs remain in the Investigation UI.

## v0r2m7 (2027-01-02)

### Changes
- Hands-on labs section removed from the control panel (moved to the Investigation UI).
- About page links to Hands-on labs at `http://localhost:7002/#labs`.

## v0r2m6 (2027-01-02)

### Changes
- Coordinated with platform CI/CD security deployment (v0r2m6): security scanning and security-gated deploy workflows added at repository root.

## v0r2m5 (2027-01-02)

### Changes
- Added missing `docker-labs/.env.example` so Markdown instructions (`cp -n .env.example .env`, “see docker-labs/.env.example”) now resolve.
- Environment / AI models and Developer sections now populate default values based on startup script (`start-uiip.sh`) and the new `.env.example` (Ollama, OMLX, common LLM parameters, embedding, Git identity).
- Log / Command output section gained search and filtering capabilities.
- Related Investigation UI updates (Hands-on labs placement, version, links) coordinated with this release.
- Platform CI/CD added (`.github/workflows/ci.yml` and `deploy.yml`) for the overall solution.

## v0r2m4

Previous release.
