# CI/CD and Security

GitHub Actions workflows for the Unified Intelligence Investigation Platform.

## Workflows

### `.github/workflows/ci.yml` — Continuous Integration

Runs on push to `main`/`master`/`develop`, on pull requests, and on manual dispatch.

- Checks that required files exist (including `docker-labs/.env.example`)
- Installs control-panel dependencies and syntax-checks both Python apps
- Validates `docker compose config` against `.env.example`
- Smoke-builds the local multi-arch dbt image

### `.github/workflows/security.yml` — Security scanning

Runs on push, pull request, and manual dispatch.

- **Gitleaks** secret scanning
- **pip-audit** on control-panel and investigation-UI requirements
- **Trivy** filesystem and dbt image scan (CRITICAL/HIGH)
- Security gate job that depends on the scans above

### `.github/workflows/deploy.yml` — Basic deployment

Manual workflow (`workflow_dispatch`).

Inputs:
- `target`: `lab` or `staging`
- `confirm`: must be exactly `deploy`

Steps: copy `.env.example` → `.env`, validate compose, `docker compose up -d --build`.

### `.github/workflows/security-deploy.yml` — Security-gated deployment

Manual workflow for staging or production.

Inputs:
- `target`: `staging` or `production`
- `confirm`: must be exactly `security-deploy`

Steps:
1. Pre-deploy security checks (Gitleaks, pip-audit, Trivy on the dbt image — fails on CRITICAL/HIGH)
2. If checks pass and confirmation matches, deploys with optional port overrides from repository variables
3. Uses a GitHub Environment (`staging` / `production`) so you can require reviewers

## How to run a manual deploy

Both deploy workflows are manual. They do not run on push.

1. Open the repository on GitHub.
2. Go to **Actions**.
3. In the left sidebar, choose the workflow:
   - **Deploy** (`deploy.yml`) for a basic lab or staging deploy.
   - **Security Deploy** (`security-deploy.yml`) for a security-gated staging or production deploy.
4. Click **Run workflow**.
5. Select the branch (usually `main`).
6. Set the inputs:
   - **target** — `lab` or `staging` for Deploy; `staging` or `production` for Security Deploy.
   - **confirm** — type it exactly, with no extra spaces:
     - `deploy` for Deploy
     - `security-deploy` for Security Deploy
7. Click **Run workflow** again.

The job is skipped or fails if `confirm` is not exactly that value. Security Deploy also fails if the pre-deploy scans find unfixed CRITICAL or HIGH issues.

You can also trigger from the command line after installing the GitHub CLI:

```bash
# Basic deploy
gh workflow run deploy.yml -f target=lab -f confirm=deploy

# Security-gated deploy
gh workflow run security-deploy.yml -f target=staging -f confirm=security-deploy
```

## Local equivalent

```bash
cd docker-labs
cp -n .env.example .env
docker compose up -d --build
```

Or use the control panel (`uiip-control-panel/setup.sh`) / investigation UI (`uiip-investigation-ui/setup.sh`).

## Notes

- Demo credentials in `.env.example` are for local labs only. Rotate them and inject real secrets via the CI environment or a secrets manager for any non-lab deployment.
- The security-deploy workflow fails the image scan on unfixed CRITICAL/HIGH findings so a deploy cannot proceed with known high-severity issues in the dbt image.
