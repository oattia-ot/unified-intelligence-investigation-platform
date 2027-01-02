#!/usr/bin/env python3
"""
UIIP Investigation UI
Serves the layered investigation workspace.
"""

import os
import re
from pathlib import Path
from typing import List

from fastapi import FastAPI
from fastapi.responses import FileResponse
from fastapi.staticfiles import StaticFiles

app = FastAPI(title="UIIP Investigation UI", version="v0r2m10")

BASE_DIR = Path(__file__).resolve().parent
STATIC_DIR = BASE_DIR / "static"

# Labs folder: sibling docker-labs, or nested under the platform repo
_FOUND = next(
    (d for d in (
        BASE_DIR.parent / "docker-labs",
        BASE_DIR.parent / "unified-intelligence-investigation-platform" / "docker-labs",
    ) if d.is_dir()),
    BASE_DIR.parent / "docker-labs",
)
LABS_DIR = Path(os.environ.get("UIIP_LABS_DIR", _FOUND)).resolve()
REPO_URL = "https://github.com/oattia-ot/unified-intelligence-investigation-platform"

HOST = os.environ.get("UI_HOST", "127.0.0.1")
PORT = int(os.environ.get("UIIP_UI_PORT", "7002"))

app.mount("/static", StaticFiles(directory=STATIC_DIR), name="static")


# Layer association for sorting and display (architecture layers)
LAYER_MAP = {
    "01-collection-nutch.md": (1, "1 · Collection & Sources"),
    "02-ingest-nifi-kafka.md": (2, "2 · Ingest"),
    "03-process-tika-dbt.md": (3, "3 · Process & Enrich"),
    "04-store-polyglot.md": (4, "4 · Polyglot Store"),
    "05-analyze-gds-rag.md": (5, "5 · Analyze"),
    "06-investigate-workspace.md": (6, "6 · Investigate & Decide"),
    "07-agent-mcp.md": (6, "6 · Investigate & Decide"),
    "08-governance-keycloak.md": (7, "Security & Governance"),
    "09-end-to-end.md": (8, "All layers"),
}


def _lab_entry(path: Path, url_path: str) -> dict:
    text = path.read_text(encoding="utf-8")
    title = text.splitlines()[0].lstrip("# ") if text else path.stem
    goal = re.search(r"\*\*(?:Goal|Business goal|UIIP use case):\*\*\s*(.+)", text)
    need = re.search(r"\*\*Services needed:\*\*\s*`([^`]+)`", text)
    names = need.group(1).split() if need else []
    order, layer = LAYER_MAP.get(path.name, (99, "Unassigned"))
    return {
        "title": title,
        "goal": goal.group(1).strip() if goal else "",
        "text": text,
        "services": names,
        "url": f"{REPO_URL}/blob/main/docker-labs/labs/{url_path}",
        "kind": "tutorial" if "tutorial" in path.name else "lab",
        "layer": layer,
        "layer_order": order,
    }


@app.get("/api/labs")
def labs() -> List[dict]:
    """Lab guides and tutorials, sorted by architecture layer."""
    found = []
    labs_root = LABS_DIR / "labs"
    if not labs_root.is_dir():
        return found
    # Match the new numbered lab files (01-*.md … 09-*.md)
    for path in sorted(labs_root.glob("0*.md")):
        if path.name == "README.md":
            continue
        found.append(_lab_entry(path, path.name))
    # optional: still support a tutorials/ subfolder if you have one
    tutorials = labs_root / "tutorials"
    if tutorials.is_dir():
        for path in tutorials.glob("*.md"):
            found.append(_lab_entry(path, f"tutorials/{path.name}"))
    found.sort(key=lambda x: (x["layer_order"], x["title"]))
    return found

@app.get("/")
async def index():
    return FileResponse(STATIC_DIR / "index.html")


if __name__ == "__main__":
    import uvicorn
    print(f"Starting UIIP Investigation UI on http://{HOST}:{PORT}")
    uvicorn.run(app, host=HOST, port=PORT, log_level="info")
