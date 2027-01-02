# UIIP Investigation UI

Layered investigation workspace matching the Enhanced UIIP architecture.

## Setup (same pattern as the Control Panel)

```bash
cd uiip-investigation-ui
chmod +x setup.sh
./setup.sh
```

The script:
- Creates a virtual environment if needed
- Installs FastAPI + Uvicorn
- Checks that the UI port is free (default **7002**)
- Offers to kill the process or choose a different port if the port is in use
- Starts the server

Open **http://localhost:7002** (or the port shown by the script).

## Port configuration

Set `UIIP_UI_PORT` in `docker-labs/.env` or as an environment variable before running `./setup.sh`:

```ini
UIIP_UI_PORT=8090
```

## Manual start (after setup)

```bash
source .venv/bin/activate
export UIIP_UI_PORT=7002
python app.py
```

## Notes

- The UI is a FastAPI app that serves the static investigation workspace.
- Styling matches the UIIP Control Panel (IBM Carbon look).
- If you previously ran `python3 -m http.server 8088`, stop that process or use the setup script, which defaults to 7002 and handles port conflicts.
