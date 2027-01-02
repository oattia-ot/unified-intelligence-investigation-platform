#!/usr/bin/env python3
"""
UIIP Control Panel — v0r2m10
Web UI to manage and execute Unified Intelligence Investigation Platform commands.
"""

import asyncio
import json
import os
import re
import shutil
import subprocess
from pathlib import Path
from typing import Any, Dict, List, Optional

from fastapi import FastAPI, HTTPException
from fastapi.responses import FileResponse, JSONResponse
from fastapi.middleware.trustedhost import TrustedHostMiddleware
from fastapi.staticfiles import StaticFiles
from pydantic import BaseModel

app = FastAPI(title="UIIP Control Panel", version="v0r2m10")

BASE_DIR = Path(__file__).resolve().parent
_FOUND = next((d for d in (BASE_DIR.parent / "docker-labs",
                           BASE_DIR.parent / "unified-intelligence-investigation-platform" / "docker-labs")
               if d.is_dir()), BASE_DIR.parent / "docker-labs")
LABS_DIR = Path(os.environ.get("UIIP_LABS_DIR", _FOUND)).resolve()
RELEASE_DATE = "2027-01-01"
REPO_URL = "https://github.com/oattia-ot/unified-intelligence-investigation-platform"


def platform_version() -> str:
    try:
        match = re.search(r"v\d+(?:\.\d+\.\d+|r\d+m\d+)", (LABS_DIR.parent / "VERSION.md").read_text())
        return match.group() if match else "unknown"
    except OSError:
        return "unknown"
ENV_FILE = LABS_DIR / ".env"
ENV_EXAMPLE = LABS_DIR / ".env.example"

HOST = os.environ.get("PANEL_HOST", "127.0.0.1")
PROTECTED = ("docker", "com.docke", "orbstack", "vpnkit")


@app.middleware("http")
async def require_panel_header(request, call_next):
    # Other websites cannot send a custom header here, which blocks cross-site requests.
    if request.method == "POST" and request.headers.get("x-uiip") != "1":
        return JSONResponse({"detail": "Missing X-UIIP header"}, status_code=403)
    return await call_next(request)


app.add_middleware(TrustedHostMiddleware, allowed_hosts=["localhost", "127.0.0.1", HOST])

STATIC_DIR = BASE_DIR / "static"
app.mount("/static", StaticFiles(directory=STATIC_DIR), name="static")

COMMANDS = {
    "start": {"title": "Start Platform", "cmd": ["docker", "compose", "up", "-d"], "description": "Creates and starts all containers in the background"},
    "stop": {"title": "Stop Platform", "cmd": ["docker", "compose", "down"], "description": "Removes containers. Your data is kept"},
    "stop-volumes": {"title": "Stop + Delete Data", "cmd": ["docker", "compose", "down", "-v"], "description": "Removes containers and permanently deletes all data"},
    "restart": {"title": "Restart All", "cmd": ["docker", "compose", "restart"], "description": "Restarts the containers that already exist"},
    "pull": {"title": "Pull Images", "cmd": ["docker", "compose", "pull"], "description": "Downloads container images, one service at a time"},
    "ps": {"title": "Refresh Status", "cmd": ["docker", "compose", "ps", "--format", "json"], "description": "Reads the current state and health of each service"},
    "logs": {"title": "All Logs", "cmd": ["docker", "compose", "logs", "--tail", "200"], "description": "Shows the last 200 log lines from the services"},
}

SERVICES = ["kafka", "nifi", "mongodb", "neo4j", "opensearch", "keycloak", "minio", "tika", "grafana", "nutch", "dbt"]

# Categories for the environment editor

# Defaults shown in the Environment form when a key is missing or blank.
PORT_DEFAULTS = {
    "UIIP_CONTROL_PORT": "7001",
    "UIIP_UI_PORT": "7002",
    "NUTCH_SERVER_PORT": "7010",
    "KAFKA_PORT": "7011",
    "NIFI_PORT": "7012",
    "TIKA_PORT": "7013",
    "AIRFLOW_PORT": "7014",
    "OCR_STT_PORT": "7015",
    "MONGO_PORT": "7016",
    "NEO4J_HTTP_PORT": "7017",
    "NEO4J_BOLT_PORT": "7018",
    "OPENSEARCH_PORT": "7019",
    "MINIO_API_PORT": "7020",
    "MINIO_CONSOLE_PORT": "7021",
    "GRAFANA_PORT": "7022",
    "KEYCLOAK_PORT": "7023",
}
CREDENTIAL_DEFAULTS = {
    "NIFI_ADMIN": "admin",
    "NIFI_ADMIN_PASSWORD": "uiip_demo_password",
    "MONGO_INITDB_ROOT_USERNAME": "uiip",
    "MONGO_INITDB_ROOT_PASSWORD": "uiip_demo_password",
    "NEO4J_AUTH": "neo4j/uiip_demo_password",
    "OPENSEARCH_ADMIN_USERNAME": "admin",
    "OPENSEARCH_INITIAL_ADMIN_PASSWORD": "uiip_demo_password",
    "KEYCLOAK_ADMIN": "admin",
    "KEYCLOAK_ADMIN_PASSWORD": "uiip_demo_password",
    "MINIO_ROOT_USER": "uiip",
    "MINIO_ROOT_PASSWORD": "uiip_demo_password",
    "GRAFANA_ADMIN_USER": "admin",
    "GRAFANA_ADMIN_PASSWORD": "uiip_demo_password",
}

# Defaults for AI models and Developer, based on startup script (start-uiip.sh) and typical .env.example values
LLM_DEFAULTS = {
    "LLM_PROVIDER": "ollama",
    "ANTHROPIC_MODEL": "claude-3-5-sonnet-20241022",
    "OPENAI_MODEL": "gpt-4o",
    "GOOGLE_MODEL": "gemini-1.5-pro",
    "OLLAMA_BASE_URL": "http://host.docker.internal:11434/v1",
    "OLLAMA_MODEL": "llama3.2:3b",
    "OMLX_BASE_URL": "http://host.docker.internal:8383/v1",
    "OMLX_MODEL": "gemma-4-31B-it-oQ4e-mtp",
    "OPENAI_BASE_URL": "http://host.docker.internal:8000/v1",
    "LLM_API_KEY": "local",
    "LLM_TEMPERATURE": "0.7",
    "LLM_MAX_TOKENS": "2048",
    "EMBEDDING_PROVIDER": "ollama",
    "EMBEDDING_MODEL": "nomic-embed-text",
    "EMBEDDING_DIMENSION": "768",
}
GIT_DEFAULTS = {
    "GIT_AUTHOR_NAME": "UIIP Developer",
    "GIT_AUTHOR_EMAIL": "developer@uiip.local",
    "GIT_COMMITTER_NAME": "UIIP Developer",
    "GIT_COMMITTER_EMAIL": "developer@uiip.local",
}

ENV_CATEGORIES = [
    {
        "id": "llm-provider",
        "title": "LLM Provider",
        "description": "Primary model provider selection",
        "keys": ["LLM_PROVIDER"],
    },
    {
        "id": "anthropic",
        "title": "Anthropic (Claude)",
        "description": "Claude API settings",
        "keys": ["ANTHROPIC_API_KEY", "ANTHROPIC_MODEL"],
    },
    {
        "id": "openai",
        "title": "OpenAI",
        "description": "GPT API settings",
        "keys": ["OPENAI_API_KEY", "OPENAI_MODEL"],
    },
    {
        "id": "google",
        "title": "Google (Gemini)",
        "description": "Gemini API settings",
        "keys": ["GOOGLE_API_KEY", "GOOGLE_MODEL"],
    },
    {
        "id": "ollama",
        "title": "Ollama (Local)",
        "description": "Local Ollama server",
        "keys": ["OLLAMA_BASE_URL", "OLLAMA_MODEL"],
    },
    {
        "id": "omlx",
        "title": "OMLX (Apple Silicon)",
        "description": "MLX local server",
        "keys": ["OMLX_BASE_URL", "OMLX_MODEL"],
    },
    {
        "id": "openai-compatible",
        "title": "OpenAI-Compatible",
        "description": "vLLM, LM Studio, LiteLLM, etc.",
        "keys": ["OPENAI_BASE_URL"],
    },
    {
        "id": "common-llm",
        "title": "Common LLM Settings",
        "description": "Shared parameters",
        "keys": ["LLM_API_KEY", "LLM_TEMPERATURE", "LLM_MAX_TOKENS"],
    },
    {
        "id": "embedding",
        "title": "Embedding",
        "description": "Vector embedding configuration",
        "keys": ["EMBEDDING_PROVIDER", "EMBEDDING_MODEL", "EMBEDDING_DIMENSION"],
    },
    {
        "id": "git",
        "title": "Git Identity",
        "description": "Commit author settings",
        "keys": ["GIT_AUTHOR_NAME", "GIT_AUTHOR_EMAIL", "GIT_COMMITTER_NAME", "GIT_COMMITTER_EMAIL"],
    },
    {
        "id": "ports",
        "title": "Platform Ports",
        "description": "Service ports. Control panel first, investigation UI second, then services by layer. Restart the panel or UI after changing those.",
        "keys": [
            "UIIP_CONTROL_PORT", "UIIP_UI_PORT",
            "NUTCH_SERVER_PORT", "KAFKA_PORT", "NIFI_PORT",
            "TIKA_PORT", "AIRFLOW_PORT", "OCR_STT_PORT",
            "MONGO_PORT", "NEO4J_HTTP_PORT", "NEO4J_BOLT_PORT", "OPENSEARCH_PORT",
            "MINIO_API_PORT", "MINIO_CONSOLE_PORT",
            "GRAFANA_PORT", "KEYCLOAK_PORT",
        ],
    },
    {
        "id": "credentials",
        "title": "Platform Credentials",
        "description": "Admin username and password for every service that has a login. Filled with demo values.",
        "keys": [
            "NIFI_ADMIN", "NIFI_ADMIN_PASSWORD",
            "MONGO_INITDB_ROOT_USERNAME", "MONGO_INITDB_ROOT_PASSWORD",
            "NEO4J_AUTH",
            "OPENSEARCH_ADMIN_USERNAME", "OPENSEARCH_INITIAL_ADMIN_PASSWORD",
            "KEYCLOAK_ADMIN", "KEYCLOAK_ADMIN_PASSWORD",
            "MINIO_ROOT_USER", "MINIO_ROOT_PASSWORD",
            "GRAFANA_ADMIN_USER", "GRAFANA_ADMIN_PASSWORD",
        ],
    },
]


def panel_port() -> int:
    """UIIP_CONTROL_PORT from the shell, else .env, else .env.example, else 7001."""
    found = [os.environ.get("UIIP_CONTROL_PORT", "")]
    for f in (ENV_FILE, ENV_EXAMPLE):
        if f.exists():
            found.append(parse_env(f.read_text()).get("UIIP_CONTROL_PORT", ""))
    for value in found:
        value = value.strip("\"' ")
        if value.isdigit() and 0 < int(value) < 65536:
            return int(value)
    return 7001


def run_command(cmd: list, cwd: Path, timeout: int = 120) -> dict:
    if not cwd.is_dir():
        return {"ok": False, "code": -1, "stdout": "", "stderr": f"Labs folder not found: {cwd}"}
    if shutil.which(cmd[0]) is None:
        return {"ok": False, "code": -1, "stdout": "", "stderr": f"{cmd[0]} is not installed or not on PATH"}
    try:
        result = subprocess.run(
            cmd, cwd=str(cwd), capture_output=True, text=True, timeout=timeout
        )
        return {
            "ok": result.returncode == 0,
            "code": result.returncode,
            "stdout": result.stdout,
            "stderr": result.stderr,
        }
    except subprocess.TimeoutExpired:
        return {"ok": False, "code": -1, "stdout": "", "stderr": "Command timed out"}
    except Exception as e:
        return {"ok": False, "code": -1, "stdout": "", "stderr": str(e)}


def parse_env(content: str) -> Dict[str, str]:
    """Parse KEY=VALUE lines, ignoring comments and blanks."""
    result = {}
    for line in content.splitlines():
        line = line.strip()
        if not line or line.startswith("#"):
            continue
        if "=" in line:
            key, _, value = line.partition("=")
            value = value.strip()
            if value[:1] not in ("'", '"'):
                value = re.split(r"\s+#", value)[0]
            result[key.strip()] = value
    return result


def write_env(data: Dict[str, str]) -> None:
    """Update .env in place (or start from the example), keeping comments."""
    for k, v in data.items():
        if not re.fullmatch(r"[A-Za-z_]\w*", k) or "\n" in v or "\r" in v:
            raise HTTPException(400, f"Invalid setting: {k!r}")
    source = ENV_FILE if ENV_FILE.exists() else ENV_EXAMPLE
    old = source.read_text() if source.exists() else ""
    current, lines, seen = parse_env(old), [], set()
    for line in old.splitlines():
        stripped = line.strip()
        key = stripped.split("=", 1)[0].strip()
        if not stripped.startswith("#") and "=" in stripped and key in data:
            seen.add(key)
            if data[key] != current.get(key):
                line = f"{key}={data[key]}"
        lines.append(line)
    lines += [f"{k}={v}" for k, v in data.items() if k not in seen and v != ""]
    if ENV_FILE.exists():
        backup = ENV_FILE.with_name(".env.bak")
        backup.write_text(old)
        backup.chmod(0o600)
    ENV_FILE.write_text("\n".join(lines) + "\n")
    ENV_FILE.chmod(0o600)


@app.get("/favicon.ico", include_in_schema=False)
def favicon():
    return FileResponse(STATIC_DIR / "favicon.ico")


@app.get("/")
async def root():
    return FileResponse(STATIC_DIR / "index.html")


@app.get("/api/labs")
def labs():
    found = []
    for path in sorted((LABS_DIR / "labs").glob("lab*.md")):
        text = path.read_text(encoding="utf-8")
        title = text.splitlines()[0].lstrip("# ") if text else path.stem
        goal = re.search(r"\*\*Goal:\*\*\s*(.+)", text)
        need = re.search(r"\*\*Services needed:\*\*\s*`([^`]+)`", text)
        names = need.group(1).split() if need else (["kafka", "nifi"] if path.name.startswith("lab1") else [])
        found.append({"title": title, "goal": goal.group(1) if goal else "", "text": text,
                      "services": [n for n in names if n in SERVICES],
                      "url": f"{REPO_URL}/blob/main/docker-labs/labs/{path.name}"})
    return found


@app.get("/api/info")
async def info():
    return {
        "version": "v0r2m10",
        "labs_dir": str(LABS_DIR),
        "release_date": RELEASE_DATE,
        "repo_url": REPO_URL,
        "platform_version": platform_version(),
        "labs_exists": LABS_DIR.exists(),
        "env_exists": ENV_FILE.exists(),
        "commands": {k: {"title": v["title"], "description": v["description"]} for k, v in COMMANDS.items()},
        "services": SERVICES,
    }


def get_required_ports() -> List[Dict[str, Any]]:
    """Return the list of ports the platform needs, resolved from .env."""
    values = {}
    if ENV_FILE.exists():
        values = parse_env(ENV_FILE.read_text())
    elif ENV_EXAMPLE.exists():
        values = parse_env(ENV_EXAMPLE.read_text())

    def p(key: str, default: str) -> int:
        try:
            return int(values.get(key, default) or default)
        except ValueError:
            return int(default)

    return [
        # Control Panel (7001) and Investigation UI (7002) are host processes
        # started via their own setup.sh; exclude them from the pre-start port
        # conflict check so an already-running panel/UI is not flagged.
        {"name": "Nutch", "port": p("NUTCH_SERVER_PORT", "7010")},
        {"name": "Kafka", "port": p("KAFKA_PORT", "7011")},
        {"name": "NiFi", "port": p("NIFI_PORT", "7012")},
        {"name": "Tika", "port": p("TIKA_PORT", "7013")},
        {"name": "MongoDB", "port": p("MONGO_PORT", "7016")},
        {"name": "Neo4j HTTP", "port": p("NEO4J_HTTP_PORT", "7017")},
        {"name": "Neo4j Bolt", "port": p("NEO4J_BOLT_PORT", "7018")},
        {"name": "OpenSearch", "port": p("OPENSEARCH_PORT", "7019")},
        {"name": "MinIO API", "port": p("MINIO_API_PORT", "7020")},
        {"name": "MinIO Console", "port": p("MINIO_CONSOLE_PORT", "7021")},
        {"name": "Grafana", "port": p("GRAFANA_PORT", "7022")},
        {"name": "Keycloak", "port": p("KEYCLOAK_PORT", "7023")},
        # dbt has no host port
    ]


def find_port_users(port: int) -> List[Dict[str, Any]]:
    """Return PIDs and process names listening on the given port."""
    users = []
    try:
        result = subprocess.run(
            ["lsof", "-nP", "-iTCP:%d" % port, "-sTCP:LISTEN"],
            capture_output=True, text=True, timeout=5,
        )
        for line in result.stdout.splitlines()[1:]:
            parts = line.split()
            if len(parts) >= 2:
                pid, cmd = parts[1], parts[0]
                users.append({"pid": int(pid), "command": cmd, "port": port})
    except Exception:
        pass
    # Deduplicate
    seen = set()
    unique = []
    for u in users:
        key = (u["pid"], u["port"])
        if key not in seen:
            seen.add(key)
            unique.append(u)
    return unique


def compose_status() -> dict:
    result = run_command(["docker", "compose", "ps", "-a", "--format", "json"], LABS_DIR, timeout=20)
    rows, text = [], result["stdout"].strip()
    if result["ok"] and text:
        try:
            # Older Compose prints one JSON array, newer prints one object per line.
            rows = json.loads(text) if text.startswith("[") else [json.loads(x) for x in text.splitlines()]
        except json.JSONDecodeError:
            return {"ok": False, "services": [], "error": "Could not read Docker Compose output"}
    services = [{
        "name": r.get("Name"),
        "service": r.get("Service"),
        "state": r.get("State") or r.get("Status"),
        "health": r.get("Health") or "",
        "ports": sorted({x["PublishedPort"] for x in r.get("Publishers") or [] if x.get("PublishedPort")}),
    } for r in rows]
    return {"ok": result["ok"], "services": services, "error": None if result["ok"] else result["stderr"]}


@app.get("/api/ports")
def check_ports():
    ports = get_required_ports()
    own = {p for s in compose_status()["services"] if s["state"] == "running" for p in s["ports"]}
    conflicts = [
        {**u, "name": item["name"], "protected": u["command"].lower().startswith(PROTECTED)}
        for item in ports if item["port"] not in own
        for u in find_port_users(item["port"])
    ]
    return {"ports": ports, "conflicts": conflicts, "all_free": not conflicts,
            "can_check": shutil.which("lsof") is not None}


class KillRequest(BaseModel):
    pids: List[int]


@app.post("/api/ports/kill")
def kill_ports(payload: KillRequest):
    allowed = {c["pid"] for c in check_ports()["conflicts"] if not c["protected"]}
    killed, errors = [], []
    for pid in payload.pids:
        if pid <= 1 or pid == os.getpid() or pid not in allowed:
            errors.append({"pid": pid, "error": "not a killable port conflict"})
            continue
        try:
            os.kill(pid, 15)
            killed.append(pid)
        except OSError as e:
            errors.append({"pid": pid, "error": str(e)})
    return {"ok": not errors, "killed": killed, "errors": errors}


@app.get("/api/status")
def status():
    return compose_status()


@app.get("/api/images")
def images():
    """The image each service uses, and whether it is already on this machine."""
    result = run_command(["docker", "compose", "config", "--format", "json"], LABS_DIR, timeout=30)
    if not result["ok"]:
        return {"ok": False, "services": {}, "error": result["stderr"]}
    try:
        config = json.loads(result["stdout"])["services"]
    except (json.JSONDecodeError, KeyError):
        return {"ok": False, "services": {}, "error": "Could not read the Docker Compose configuration"}
    services = {}
    for name, spec in config.items():
        image, present = spec.get("image"), True
        if image and "build" not in spec:
            check = run_command(["docker", "image", "inspect", "--format", "{{.Id}}", image], LABS_DIR, timeout=20)
            present = check["ok"]
            # Any other failure (daemon stopped, no permission) does not mean the image is missing
            if not present and "no such image" not in check["stderr"].lower():
                return {"ok": False, "services": {}, "error": check["stderr"]}
        services[name] = {"image": image, "present": present, "buildable": "build" in spec,
                          "depends_on": list(spec.get("depends_on") or [])}
    return {"ok": True, "services": services, "error": None}


@app.post("/api/pull/{service}")
def pull_service(service: str):
    if service not in SERVICES:
        raise HTTPException(404, "Unknown service")
    cmd = ["docker", "compose", "pull", service]
    result = run_command(cmd, LABS_DIR, timeout=1800)  # large images can take many minutes
    return {"ok": result["ok"], "command": " ".join(cmd), "stdout": result["stdout"], "stderr": result["stderr"]}


@app.post("/api/command/{name}")
def run_named_command(name: str):
    if name not in COMMANDS:
        raise HTTPException(404, "Unknown command")
    spec = COMMANDS[name]
    result = run_command(spec["cmd"], LABS_DIR, timeout=300)
    return {"ok": result["ok"], "command": " ".join(spec["cmd"]), "stdout": result["stdout"], "stderr": result["stderr"], "code": result["code"]}


@app.post("/api/service/{service}/{action}")
def service_action(service: str, action: str):
    if service not in SERVICES:
        raise HTTPException(404, "Unknown service")
    if action not in ("start", "stop", "restart", "logs"):
        raise HTTPException(400, "Unknown action")
    if action == "logs":
        cmd = ["docker", "compose", "logs", "--tail", "300", service]
    elif action == "start":
        cmd = ["docker", "compose", "up", "-d", service]
    elif action == "stop":
        cmd = ["docker", "compose", "stop", service]
    else:
        cmd = ["docker", "compose", "restart", service]
    result = run_command(cmd, LABS_DIR, timeout=180)
    return {"ok": result["ok"], "command": " ".join(cmd), "stdout": result["stdout"], "stderr": result["stderr"]}


@app.get("/api/env")
async def get_env():
    content = ""
    source = "none"
    if ENV_FILE.exists():
        content = ENV_FILE.read_text()
        source = ".env"
    elif ENV_EXAMPLE.exists():
        content = ENV_EXAMPLE.read_text()
        source = ".env.example"
    values = parse_env(content)
    example = parse_env(ENV_EXAMPLE.read_text()) if ENV_EXAMPLE.exists() else {}
    # Ensure all known keys exist, then fill blanks from .env.example, then built-in defaults.
    all_keys = []
    for cat in ENV_CATEGORIES:
        all_keys.extend(cat["keys"])
    for k in all_keys:
        values.setdefault(k, "")
        if not str(values.get(k, "")).strip():
            values[k] = (
                example.get(k, "")
                or PORT_DEFAULTS.get(k, "")
                or CREDENTIAL_DEFAULTS.get(k, "")
                or LLM_DEFAULTS.get(k, "")
                or GIT_DEFAULTS.get(k, "")
            )
    return {
        "source": source,
        "values": values,
        "categories": ENV_CATEGORIES,
        "path": str(ENV_FILE),
    }


class EnvUpdate(BaseModel):
    values: Dict[str, str]


@app.post("/api/env")
async def save_env(payload: EnvUpdate):
    if not LABS_DIR.exists():
        raise HTTPException(400, "Labs directory does not exist")
    write_env(payload.values)
    return {"ok": True, "path": str(ENV_FILE), "count": len(payload.values)}


if __name__ == "__main__":
    import uvicorn
    port = panel_port()
    print(f"Starting UIIP Control Panel on http://{HOST}:{port}")
    uvicorn.run(app, host=HOST, port=port)
