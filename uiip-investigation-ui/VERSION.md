# UIIP Investigation UI — Version History

## v0r2m13 (2027-01-02)

### Changes
- Coordinated with platform v0r2m13: documentation link fixes across the repository. No Investigation UI code change.

## v0r2m12 (2027-01-02)

### Changes
- Lab 1: Nutch Collection Quick verification documents the expected topic list output (`nutch-raw`).

## v0r2m11 (2027-01-02)

### Changes
- Hands-on labs: every code block now has a snippet bar with a Copy button (all labs, all code).
- Lab 1: Nutch Collection (`nutch-tutorial.md`) adds a Quick verification step for listing Kafka topics.

## v0r2m10 (2027-01-02)

### Changes
- Coordinated with cleanup script: confirmation prompt and stop-all-services-first (v0r2m10).

## v0r2m9 (2027-01-02)

### Changes
- Coordinated with platform cleanup script update (`clean-all.sh` `--venv` / `--temp`; `--deep` includes both).

## v0r2m8 (2027-01-02)

### Changes
- Hands-on labs sorted by architecture layer.
- Each lab shows its associated layer.
- Nutch and dbt renamed to the same Lab standard as the other guides (Lab 1: Nutch Collection, Lab 3: dbt Process & Enrich).

## v0r2m7 (2027-01-02)

### Changes
- Full Hands-on labs section (control-panel layout) added before About in the left panel.
- Labs and tutorials (Nutch, dbt, and the numbered lab guides) load from `/api/labs` and share the same panel layout: title bar, services link to Control Panel, GitHub link, goal, expandable guide.

## v0r2m6 (2027-01-02)

### Changes
- Coordinated with platform CI/CD security deployment (v0r2m6): security scanning and security-gated deploy workflows added at repository root.

## v0r2m5 (2027-01-02)

### Changes
- Added Hands-on labs section (placed before About) with new step-by-step tutorials for deploying and using Apache Nutch (web collection) and dbt (transforms).
- Updated branding text to “UIIP Investigation v0r2m5”.
- About section now links to Hands-on labs and to the Control Panel at http://localhost:7001/.
- Related Control Panel updates (environment defaults, log filtering) coordinated with this release.
- Platform CI/CD added (`.github/workflows/ci.yml` and `deploy.yml`) for the overall solution.

## v0r2m4

Previous release.
