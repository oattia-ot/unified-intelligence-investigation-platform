const $ = (s) => document.querySelector(s);
const $$ = (s) => [...document.querySelectorAll(s)];
const esc = (s) => String(s ?? "").replace(/[&<>"']/g, (c) => `&#${c.charCodeAt(0)};`);
const NAMES = ["kafka", "nifi", "mongodb", "neo4j", "opensearch", "keycloak", "minio", "tika", "grafana", "nutch", "dbt"];
const WEB = { 7012: "/nifi", 7017: "", 7019: "", 7023: "", 7021: "", 7013: "", 7022: "", 7010: "", 7002: "" };
let busy = false, envData = null, dirty = false, last = [], imageStatus = {};

function log(text, cls = "") {
  const line = document.createElement("div");
  line.className = cls;
  line.textContent = text;
  $("#log").append(line);
  $("#log").scrollTop = $("#log").scrollHeight;
  filterLogs();
}
function filterLogs() {
  const q = ($("#log-filter")?.value || "").toLowerCase();
  $$("#log > div").forEach((line) => {
    line.hidden = q && !line.textContent.toLowerCase().includes(q);
  });
}
function toast(text, cls = "") {
  const t = $("#toast");
  t.textContent = text; t.className = cls; t.hidden = false;
  clearTimeout(t.timer);
  t.timer = setTimeout(() => (t.hidden = true), 4000);
}
// Ordered by how a session usually goes; the destructive action is kept apart
const ACTION_GROUPS = [
  ["Run the platform", ["start", "restart", "stop"]],
  ["Maintain and check", ["pull", "ps", "logs"]],
  ["Danger zone", ["stop-volumes"]],
];
async function api(path, body) {
  const res = await fetch(path, body === undefined ? {} : {
    method: "POST",
    headers: { "Content-Type": "application/json", "X-UIIP": "1" },
    body: JSON.stringify(body),
  });
  if (!res.ok) throw new Error((await res.text()) || res.statusText);
  return res.json();
}
function setBusy(on) {
  busy = on;
  $$("[data-run], #save").forEach((b) => (b.disabled = on));
}
function show(view) {
  $$("nav button").forEach((b) => b.classList.toggle("active", b.dataset.view === view));
  $$("section").forEach((s) => s.classList.toggle("active", s.id === view));
  $("#title").textContent = view === "labs-view" ? "Hands-on labs" : view[0].toUpperCase() + view.slice(1);
  if (view === "labs-view" && !$("#lab-list").children.length) loadLabs();
  if (view === "environment" && !dirty) loadEnv();
}

// Modal that resolves with the value of the button pressed ("" on Escape)
function ask(html) {
  const d = $("#dialog");
  d.innerHTML = `<form method="dialog">${html}</form>`;
  d.returnValue = "";
  d.showModal();
  return new Promise((done) => d.addEventListener("close", () => done(d.returnValue), { once: true }));
}

function render() {
  const map = Object.fromEntries(last.map((s) => [s.service, s]));
  const up = NAMES.filter((n) => map[n]?.state === "running").length;
  $("#running").textContent = `${up} / ${NAMES.length}`;
  $("#unhealthy").textContent = NAMES.filter((n) => map[n]?.health === "unhealthy").length;
  $("#state").textContent = up === NAMES.length ? "Running" : up ? "Partial" : "Stopped";
  const q = $("#filter").value.toLowerCase();
  $("#services").innerHTML = NAMES.filter((n) => n.includes(q)).map((n) => {
    const s = map[n] || {};
    const state = s.state || "not created";
    const ports = (s.ports || []).map((p) => p in WEB
      ? `<a href="${p === 7012 ? "https" : "http"}://localhost:${p}${WEB[p]}" target="_blank" rel="noopener">${p}</a>` : p).join(" ");
    const buttons = ["start", "stop", "restart", "logs"].map((a) =>
      `<button data-run data-service="${n}" data-action="${a}" ${busy ? "disabled" : ""}>${a[0].toUpperCase() + a.slice(1)}</button>`).join("");
    const img = imageStatus[n] || {};
    let imgLabel = "–", imgClass = "";
    if (img.buildable) { imgLabel = "build"; imgClass = "starting"; }
    else if (img.present) { imgLabel = "present"; imgClass = "running"; }
    else if (img.image) { imgLabel = "missing"; imgClass = "unhealthy"; }
    return `<tr><td><strong>${n}</strong></td><td><span class="badge ${esc(state)}">${esc(state)}</span></td>
      <td><span class="badge ${esc(s.health)}">${esc(s.health || "–")}</span></td>
      <td><span class="badge ${imgClass}">${esc(imgLabel)}</span></td>
      <td>${ports || "–"}</td><td class="acts">${buttons}</td></tr>`;
  }).join("");
}

async function refresh() {
  let error = "";
  try {
    const data = await api("/api/status");
    last = data.services;
    error = data.ok ? "" : "Docker is not responding: " + data.error;
  } catch (e) { error = "Cannot reach the panel server: " + e.message; last = []; }
  $("#connection").textContent = error ? "Not connected" : "Connected";
  $("#connection").className = error ? "bad" : "good";
  $("#alert").textContent = error;
  $("#alert").hidden = !error;
  render();
  if (error) ["#running", "#unhealthy", "#state"].forEach((id) => ($(id).textContent = "–"));
  return error;
}

async function refreshImages() {
  try {
    const data = await api("/api/images");
    if (data.ok) imageStatus = data.services || {};
  } catch (e) {
    log("Image status unavailable: " + e.message, "bad");
  }
  render();
}

const GROUPS = [
  { name: "AI models", note: "Choose a provider, then fill in its section.", ids: ["llm-provider", "anthropic", "openai", "google", "ollama", "omlx", "openai-compatible", "common-llm", "embedding"] },
  { name: "Platform services", note: "Ports and logins for the containers.", ids: ["ports", "credentials"] },
  { name: "Developer", note: "Identity used for commits.", ids: ["git"] },
];
let group = 0;

const HELP = {
  LLM_PROVIDER: "Which AI provider your scripts use",
  ANTHROPIC_API_KEY: "Secret key for calling Claude", ANTHROPIC_MODEL: "Claude model to use",
  OPENAI_API_KEY: "Secret key for OpenAI or a compatible server", OPENAI_MODEL: "OpenAI or compatible model to use",
  GOOGLE_API_KEY: "Secret key for calling Gemini", GOOGLE_MODEL: "Gemini model to use",
  OLLAMA_BASE_URL: "Address of your Ollama server", OLLAMA_MODEL: "Ollama model to run",
  OMLX_BASE_URL: "Address of your OMLX server", OMLX_MODEL: "OMLX model to run",
  OPENAI_BASE_URL: "Address of an OpenAI-compatible server",
  LLM_API_KEY: "Generic key for a local model server", LLM_TEMPERATURE: "Answer variety: lower is more consistent",
  LLM_MAX_TOKENS: "Longest answer the model may write",
  EMBEDDING_PROVIDER: "Where text is turned into search vectors", EMBEDDING_MODEL: "Model that creates the vectors",
  EMBEDDING_DIMENSION: "Vector size; must match the model",
  GIT_AUTHOR_NAME: "Name recorded as commit author", GIT_AUTHOR_EMAIL: "Email recorded for the author",
  GIT_COMMITTER_NAME: "Name of the person committing", GIT_COMMITTER_EMAIL: "Email of the person committing",
  UIIP_CONTROL_PORT: "Control panel. First in the list. Restart the panel to apply",
  UIIP_UI_PORT: "Investigation UI. Second in the list. Restart the UI to apply",
  NUTCH_SERVER_PORT: "Layer 1 Collection — Nutch host port",
  KAFKA_PORT: "Layer 2 Ingest — Kafka host port",
  NIFI_PORT: "Layer 2 Ingest — NiFi HTTPS host port (container stays on 8443)",
  TIKA_PORT: "Layer 3 Process — Apache Tika text extraction",
  AIRFLOW_PORT: "Layer 3 Process — Airflow reserved host port (not started)",
  OCR_STT_PORT: "Layer 3 Process — OCR/STT reserved host port (not started)",
  MONGO_PORT: "Layer 4 Store — MongoDB",
  NEO4J_HTTP_PORT: "Layer 4 Store — Neo4j Browser",
  NEO4J_BOLT_PORT: "Layer 4 Store — Neo4j Bolt",
  OPENSEARCH_PORT: "Layer 4 Store — OpenSearch",
  MINIO_API_PORT: "Layer 4 Store — MinIO API",
  MINIO_CONSOLE_PORT: "Layer 4 Store — MinIO Console",
  GRAFANA_PORT: "Layer 5 Analyze — Grafana dashboards",
  KEYCLOAK_PORT: "Governance — Keycloak admin console",
  MONGO_INITDB_ROOT_USERNAME: "MongoDB administrator, set on first start",
  MONGO_INITDB_ROOT_PASSWORD: "MongoDB administrator password, set on first start",
  NEO4J_AUTH: "Neo4j login as user/password, set on first start",
  OPENSEARCH_ADMIN_USERNAME: "OpenSearch admin name (security is off in this lab)", OPENSEARCH_INITIAL_ADMIN_PASSWORD: "OpenSearch admin password (security is off in this lab)",
  KEYCLOAK_ADMIN: "Keycloak administrator name", KEYCLOAK_ADMIN_PASSWORD: "Keycloak administrator password",
  MINIO_ROOT_USER: "MinIO administrator name", MINIO_ROOT_PASSWORD: "MinIO administrator password",
  NIFI_ADMIN: "NiFi login name", NIFI_ADMIN_PASSWORD: "NiFi login password, at least 12 characters",
  GRAFANA_ADMIN_USER: "Grafana administrator name", GRAFANA_ADMIN_PASSWORD: "Grafana administrator password",
};

// Make every box as wide as the longest value plus 20px (padding and border included)
function fitInputs() {
  const inputs = $$("#env input");
  if (!inputs.length) return;
  const pen = document.createElement("canvas").getContext("2d");
  pen.font = getComputedStyle(inputs[0]).font || "14px system-ui";
  const widest = Math.max(...inputs.map((i) => pen.measureText(i.value).width));
  $("#env").style.setProperty("--box", `${Math.ceil(widest) + 26 + 20}px`);
}

function field(k) {
  const secret = /KEY$|PASSWORD|NEO4J_AUTH/.test(k);
  return `<label><code>${k}</code><span><input data-key="${k}" type="${secret ? "password" : "text"}" value="${esc(envData.values[k])}" autocomplete="off">${
    secret ? '<button type="button" data-reveal>Show</button>' : ""}</span><small>${esc(HELP[k])}</small></label>`;
}

// All groups stay in the page, so Save includes edits made in any of them.
function renderEnv() {
  const provider = envData.values.LLM_PROVIDER;
  const open = ["llm-provider", provider, "ports"];
  $("#env").innerHTML = GROUPS.map((g, n) => `<div data-panel="${n}"><p>${g.note}</p>${
    g.ids.map((id) => envData.categories.find((c) => c.id === id)).filter(Boolean).map((c) =>
      `<details ${open.includes(c.id) ? "open" : ""}><summary><strong>${esc(c.title)}</strong> <small>${esc(c.description)}</small>${
        c.id === provider ? ' <span class="badge running">In use</span>' : ""}</summary>${c.keys.map(field).join("")}</details>`).join("")
  }</div>`).join("");
  $("#groups").innerHTML = GROUPS.map((g, n) => `<button type="button" data-group="${n}">${g.name}</button>`).join("");
  fitInputs();
  pick(group);
}

function pick(n) {
  group = n;
  $$("[data-panel]").forEach((p) => (p.hidden = Number(p.dataset.panel) !== n));
  $$("[data-group]").forEach((b) => b.classList.toggle("primary", Number(b.dataset.group) === n));
}

async function loadEnv() {
  try {
    envData = await api("/api/env");
    $("#source").textContent = "Loaded from " + envData.source;
    renderEnv();
  } catch (e) { toast("Could not load settings", "bad"); log(e.message, "bad"); }
}

async function save() {
  if (!envData || busy) return;
  const values = { ...envData.values };
  $$("#env input").forEach((i) => (values[i.dataset.key] = i.value));
  setBusy(true);
  try {
    await api("/api/env", { values });
    envData.values = values;
    dirty = false;
    toast("Saved to .env. Restarting does not apply changes; use Start.", "good");
  } catch (e) { toast("Save failed", "bad"); log(e.message, "bad"); }
  setBusy(false);
}

// Small Markdown reader for the lab guides; all text is escaped first
function guide(md) {
  const inline = (t) => esc(t).replace(/`([^`]+)`/g, "<code>$1</code>").replace(/\*\*([^*]+)\*\*/g, "<b>$1</b>")
    .replace(/\[([^\]]+)\]\([^)]+\)/g, "$1");
  return md.split(/^\s*```/m).map((part, i) => {
    if (i % 2) {
      const [lang, ...code] = part.split("\n");
      return lang.trim() === "mermaid" ? "" : `<pre class="code">${esc(code.join("\n").trimEnd())}</pre>`;
    }
    return part.split("\n").slice(i ? 0 : 1).map((l) => {
      if (/^!\[|^\[(←|All labs)|^\s*\|[-| ]+\|\s*$|^\*\*(Goal|Services needed)/.test(l) || !l.trim()) return "";
      if (/^\s*\|/.test(l)) return `<p class="row">${l.trim().replace(/^\||\|$/g, "").split("|").map((c) => `<span>${inline(c.trim())}</span>`).join("")}</p>`;
      const h = l.match(/^#+\s+(.*)/);
      return h ? `<h3>${inline(h[1])}</h3>` : `<p>${inline(l)}</p>`;
    }).join("");
  }).join("");
}

async function loadLabs() {
  try {
    const labs = await api("/api/labs");
    $("#lab-list").innerHTML = labs.length ? labs.map((l) => `<div class="panel">
      <div class="bar"><h2>${esc(l.title)}</h2>
        ${l.services.length ? `<button data-run data-lab="${l.services.join(" ")}" ${busy ? "disabled" : ""}>Start ${esc(l.services.join(", "))}</button>` : ""}
        <a href="${esc(l.url)}" target="_blank" rel="noopener">Open on GitHub</a></div>
      <p>${esc(l.goal)}</p><details><summary>Read the guide</summary>${guide(l.text)}</details></div>`).join("")
      : '<div class="panel">No lab guides found. Check the labs folder on the Dashboard.</div>';
  } catch (e) { toast("Could not load labs", "bad"); log(e.message, "bad"); }
}

document.addEventListener("click", (e) => {
  const b = e.target.closest("button");
  if (!b) return;
  if (b.dataset.view) show(b.dataset.view);
  if (b.dataset.lab && !busy) startServices(b.dataset.lab.split(" "));
  if (b.dataset.group) pick(Number(b.dataset.group));
  if (b.dataset.service) serviceAction(b.dataset.service, b.dataset.action);
  if ("pull" in b.dataset) command("pull");
  if ("openlogs" in b.dataset) show("logs");
  if ("reveal" in b.dataset) {
    const i = b.previousElementSibling;
    i.type = i.type === "password" ? "text" : "password";
    b.textContent = i.type === "password" ? "Show" : "Hide";
  }
});
$("#env").addEventListener("input", () => { dirty = true; fitInputs(); });
$("#filter").addEventListener("input", render);
$("#refresh").onclick = async () => {
  await refresh();
  await refreshImages();
};
$("#save").onclick = save;
$("#clear").onclick = () => ($("#log").textContent = "");
if ($("#log-filter")) $("#log-filter").addEventListener("input", filterLogs);

(async function init() {
  try {
    const info = await api("/api/info");
    $("#labs").textContent = info.labs_dir;
    $("#released").textContent = info.release_date;
    $("#platform-version").textContent = info.platform_version;
    $("#repo").href = $("#repo").textContent = info.repo_url;
    if (!info.labs_exists) log("Labs folder not found. Set UIIP_LABS_DIR.", "bad");
    for (const [name, keys] of ACTION_GROUPS) {
      const group = document.createElement("div");
      group.className = "action-group";
      group.setAttribute("role", "group");
      group.setAttribute("aria-label", name);
      group.innerHTML = `<h3>${name}</h3>`;
      for (const key of keys) {
        const b = document.createElement("button");
        b.textContent = info.commands[key].title;
        b.setAttribute("aria-describedby", `desc-${key}`);
        b.dataset.run = "";
        b.disabled = busy;
        b.className = key === "start" ? "primary" : key === "stop-volumes" ? "danger" : "";
        b.onclick = () => command(key);
        const note = document.createElement("small");
        note.id = `desc-${key}`;
        note.textContent = info.commands[key].description;
        const row = document.createElement("div");
        row.className = "action";
        row.append(b, note);
        group.append(row);
        ACTIONS[key] = info.commands[key];
      }
      $("#actions").append(group);
    }
  } catch (e) { log("Startup failed: " + e.message, "bad"); }
  await refresh();
  await refreshImages();
  setInterval(refresh, 8000);
})();
