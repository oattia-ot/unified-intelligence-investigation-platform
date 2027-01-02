# UIIP Control Panel (v0r2m12)

[← Back to the platform README](../README.md)

A local web page to start, stop and watch the UIIP Docker lab.

![Browser to control panel to Docker Compose to containers](../artifacts/runtime.png)

## Start

```bash
chmod +x setup.sh
./setup.sh
```

Open http://localhost:7001 (or your `UIIP_CONTROL_PORT`). The script creates `.venv`, installs dependencies and checks the port.

## Screens

A top bar shows the platform name, and the side navigation switches between four pages (Dashboard, Environment, Logs, About). Hands-on labs have moved to the [Investigation UI](../uiip-investigation-ui/README.md) (port 7002). The header shows the connection state and a **Refresh** button. Status also refreshes every 8 seconds. The screenshots use example values.

### Dashboard

Totals for running and unhealthy services, the platform state and the labs folder. Below them are the stack actions and a searchable table of services with **Start**, **Stop**, **Restart** and **Logs** for each one. Web ports are links.

![Dashboard with grouped stack actions and the services table](../artifacts/control-panel.png)

| Group | Action | What it does |
|---|---|---|
| Run the platform | Start Platform | Creates and starts all containers in the background |
| Run the platform | Restart All | Restarts the containers that already exist |
| Run the platform | Stop Platform | Removes containers. Your data is kept |
| Maintain and check | Pull Images | Downloads container images, one service at a time |
| Maintain and check | Refresh Status | Reads the current state and health of each service |
| Maintain and check | All Logs | Shows the last 200 log lines from the services |
| Danger zone | Stop + Delete Data | Removes containers and permanently deletes all data, after you confirm |

### Action status

Each action shows what it is doing, an elapsed timer, a progress bar and the result. One action runs at a time, so the other action buttons are disabled until it ends. When something goes wrong, the panel explains why and offers **Open logs**.

![Pull progress listing each image](../artifacts/control-panel-progress.png)

Before starting the platform, a service or a lab, the panel checks for missing images. You can pull them and start, pull only, or cancel.

The **dbt** service is built locally (not pulled). On ARM64 / Apple Silicon this avoids the official amd64-only image.

![Dialog offering to pull missing images](../artifacts/control-panel-missing-images.png)

**Start Platform** also checks the required ports. If one is in use, you can kill the process using it (not Docker's own), start anyway or cancel.

### Environment

Edit `docker-labs/.env` in three tabs: **AI models**, **Platform services** and **Developer**. Every setting has a description, and secrets stay hidden until you press **Show**. Press **Save changes**, then use **Start**; **Restart** does not apply changes.

![Environment page with the AI models tab](../artifacts/control-panel-environment.png)

### Logs

Command output from your actions. **Clear** empties the view.

![Logs page with command output](../artifacts/control-panel-logs.png)

### About

Panel and platform versions, release date, author and the [GitHub repository](https://github.com/oattia-ot/unified-intelligence-investigation-platform).

![About page with project details and the Hades artwork](../artifacts/control-panel-about.png)

## Settings

| Variable | Default | Meaning |
|---|---|---|
| `UIIP_LABS_DIR` | `../docker-labs` | Folder with `docker-compose.yml` |
| `UIIP_CONTROL_PORT` | `7001` | Panel port. Set it in `docker-labs/.env` or `.env.example` (a shell variable wins), then restart the panel |
| `PANEL_HOST` | `127.0.0.1` | Listen address. There is **no login**. |

If an older terminal or `~/.zshrc` still sets `UIIP_LABS_DIR` to another copy, remove it. Port checks need `lsof`. NiFi host port is 7012 (container stays on 8443). Saving settings keeps a `.env.bak`, which contains secrets.

The page loads IBM Plex from Google Fonts. Offline, it uses a system font.
