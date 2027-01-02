// Stack and service actions: status, timer, progress and failure messages.
const ACTIONS = {}; // title and description of each stack action, filled from /api/info

const ABOUT = {
  kafka: "Event streaming broker",
  nifi: "Data flow and ingestion",
  mongodb: "Document database",
  neo4j: "Graph database for relationships",
  opensearch: "Search and analytics engine",
  keycloak: "Sign-in and access management",
  minio: "S3-compatible file storage",
};

const clock = (ms) => {
  const s = Math.floor(ms / 1000);
  return `${String(Math.floor(s / 60)).padStart(2, "0")}:${String(s % 60).padStart(2, "0")}`;
};

const task = {
  start(title, text) {
    clearInterval(this.tick);
    this.began = Date.now();
    this.title = title;
    $("#task").hidden = false;
    $("#task").dataset.state = "running";
    $("#task-title").textContent = title;
    $("#task-items").textContent = "";
    $("#task-next").textContent = "";
    this.say(text);
    this.steps(0);
    const time = () => ($("#task-time").textContent = clock(Date.now() - this.began));
    time();
    this.tick = setInterval(time, 250);
  },
  say(text) { $("#task-text").textContent = text; },
  // total 0: length unknown, so the bar sweeps. Otherwise one segment per image.
  steps(total, results = [], current = -1) {
    const bar = $("#task-bar");
    bar.className = total ? "segments" : "sweep";
    bar.innerHTML = Array.from({ length: total || 1 }, (_, i) => `<i class="${results[i] ?? (i === current ? "now" : "")}"></i>`).join("");
    if (total) {
      bar.setAttribute("aria-valuemax", total);
      bar.setAttribute("aria-valuenow", results.length);
    } else {
      bar.removeAttribute("aria-valuemax");
      bar.removeAttribute("aria-valuenow");
    }
  },
  item(name, detail) {
    const li = document.createElement("li");
    li.innerHTML = `<strong>${esc(name)}</strong> <span></span><small></small>`;
    li.querySelector("small").textContent = detail;
    $("#task-items").append(li);
    return (state, label) => {
      li.className = state;
      li.querySelector("span").textContent = label;
    };
  },
  finish({ state, text, pull }) {
    clearInterval(this.tick);
    const heading = { done: "finished", warn: "finished with problems", failed: "failed", skipped: "was not run" }[state];
    $("#task").dataset.state = state;
    $("#task-title").textContent = `${this.title} ${heading}`;
    $("#task-time").textContent = clock(Date.now() - this.began);
    this.say(text);
    $("#task-next").innerHTML = (pull ? '<button data-run data-pull class="primary">Pull Images</button>' : "") +
      (state === "done" ? "" : "<button data-openlogs>Open logs</button>");
    log(`${this.title} ${heading}: ${text}`, state === "done" ? "good" : "bad");
    if (!$("#dashboard").classList.contains("active")) toast(`${this.title} ${heading}`, state === "done" ? "good" : "bad");
  },
};

// Runs one action at a time. work() returns { state, text, pull }.
async function act(title, text, work) {
  if (busy) return;
  setBusy(true);
  task.start(title, text);
  log(`> ${title}`, "info");
  let outcome;
  try { outcome = await work(); }
  catch (e) {
    outcome = { state: "failed", text: e instanceof TypeError
      ? "Lost contact with the panel server. Check that it is still running; the action may not have completed."
      : e.message };
  }
  setBusy(false);
  task.finish(outcome);
  // Always refresh container status and image presence so the services table
  // shows the current state after Start Platform (including when images were pulled).
  await refresh();
  await refreshImages();
}

// Turns Docker's error output into what went wrong and what to do
function explain(stderr = "") {
  const known = [
    [/not installed or not on path/i, "Docker is not installed or the panel cannot find it. Install Docker, then restart the panel."],
    [/permission denied.*docker|docker\.sock.*permission denied/i, "No permission to use Docker. Add your user to the docker group, then restart the panel."],
    [/cannot connect to the docker daemon|daemon is not running|failed to connect to the docker api|error during connect/i, "Docker is not running. Start Docker, then try again."],
    [/labs folder not found|no configuration file/i, "The Compose file was not found. Set UIIP_LABS_DIR to your docker-labs folder and restart the panel."],
    [/port is already allocated|address already in use|ports are not available/i, "A required port is in use. Free the port or change it in Environment, then try again."],
    [/no space left/i, "The disk is full. Free some space, then try again."],
    [/toomanyrequests|rate limit/i, "The image registry is limiting downloads. Wait, or run docker login, then try again."],
    [/no such image/i, "A container image is missing. Pull the images, then try again."],
    [/manifest unknown|manifest for .* not found|pull access denied|unauthorized/i, "The registry did not provide the image. Check the image name and your docker login."],
    [/command timed out/i, "The command took too long and was stopped. Check Docker, then try again."],
    [/no such host|i\/o timeout|tls handshake|network is unreachable|connection (refused|reset)|client\.timeout/i, "The image registry could not be reached. Check your network connection."],
  ];
  const hit = known.find(([pattern]) => pattern.test(stderr));
  return hit ? hit[1] : stderr.trim().split("\n").pop() || "Docker gave no reason. See Logs.";
}
const failed = (stderr) => ({ state: "failed", text: explain(stderr), pull: /no such image/i.test(stderr) });

async function compose(path) {
  const r = await api(path, {});
  if (r.command) log(`$ ${r.command}`, "info");
  if (r.stdout) log(r.stdout);
  if (r.stderr) log(r.stderr, r.ok ? "" : "bad"); // Compose writes progress to stderr
  return r;
}

// Pulls the named services one by one and lists each image as it goes
async function pullImages(images, names) {
  const results = [], bad = [];
  for (const [i, n] of names.entries()) {
    const { image, present } = images[n];
    task.say(`Pulling image ${i + 1} of ${names.length}: ${n}, ${ABOUT[n] || "platform service"}`);
    task.steps(names.length, results, i);
    const mark = task.item(n, `${ABOUT[n] || "Platform service"}. Image ${image}`);
    mark("now", "Pulling…");
    const r = await compose(`/api/pull/${n}`);
    results.push(r.ok ? "ok" : "no");
    mark(r.ok ? "ok" : "no", r.ok ? (present ? "Pulled, was already on this machine" : "Pulled, newly downloaded") : explain(r.stderr));
    task.steps(names.length, results);
    if (r.ok) {
      // Update the services table immediately so the Image column reflects the pull
      if (!imageStatus[n]) imageStatus[n] = {};
      imageStatus[n].present = true;
      imageStatus[n].image = image;
      render();
    }
    if (!r.ok) {
      bad.push({ name: n, stderr: r.stderr });
      // These would fail the same way for every remaining image
      if (/daemon|no space left|toomanyrequests|not installed|permission denied/i.test(r.stderr)) break;
    }
  }
  const good = results.filter((x) => x === "ok").length;
  if (!bad.length) return { state: "done", text: `Pulled ${good} of ${names.length} images.` };
  return { state: "failed", text: `Pulled ${good} of ${names.length} images. Failed: ${bad.map((b) => b.name).join(", ")}. ${explain(bad[0].stderr)}` };
}

// Before a start: if images are missing, suggest pulling them. Returns an outcome to stop with, or null.
async function ensureImages(targets) {
  task.say("Checking that the container images are on this machine…");
  const data = await api("/api/images");
  if (!data.ok) return failed(data.error);
  const need = new Set();
  const add = (n) => { // include what each service depends on
    if (need.has(n) || !data.services[n]) return;
    need.add(n);
    data.services[n].depends_on.forEach(add);
  };
  targets.forEach(add);
  const missing = [...need].filter((n) => !data.services[n].present);
  if (!missing.length) return null;

  task.say(`Waiting for your choice: ${missing.length} container image(s) are missing.`);
  const rows = missing.map((n) => `<tr><td><strong>${esc(n)}</strong></td><td>${esc(ABOUT[n] || "")}</td><td><code>${esc(data.services[n].image)}</code></td></tr>`).join("");
  const choice = await ask(`<h2>Pull the missing images first?</h2>
    <p>These images are not on this machine. Downloading them can take several minutes.</p><table>${rows}</table>
    <div class="bar"><button value="start" class="primary">Pull images and start</button><button value="pull">Pull images only</button><button value="">Cancel</button></div>`);
  if (!choice) return { state: "skipped", pull: true, text: `Nothing was started. Missing images: ${missing.join(", ")}. Pull them, then start again.` };
  const pulled = await pullImages(data.services, missing);
  if (pulled.state !== "done") return pulled;
  if (choice === "pull") return { state: "done", text: `${pulled.text} Nothing was started.` };
  return null;
}

async function containers() {
  const data = await api("/api/status");
  return { error: data.ok ? "" : data.error, map: Object.fromEntries(data.services.map((s) => [s.service, s])) };
}

// "up" can succeed while a container exits right away, so look again
async function confirmStarted(targets) {
  task.say("Checking that the containers stayed up…");
  await new Promise((done) => setTimeout(done, 2000));
  const { error, map } = await containers();
  if (error) return { state: "warn", text: `Start was sent, but the state could not be read. ${explain(error)}` };
  const down = targets.filter((n) => map[n]?.state !== "running" || map[n]?.health === "unhealthy");
  if (down.length) return { state: "warn", text: `Not running properly: ${down.join(", ")}. Open each service's logs to see why.` };
  const warming = targets.filter((n) => map[n].health === "starting");
  return { state: "done", text: warming.length
    ? `Containers are running. Still warming up: ${warming.join(", ")}.` : `Running: ${targets.join(", ")}.` };
}

// Returns false when the person cancels
async function portsReady() {
  for (;;) {
    task.say("Checking that the required ports are free…");
    let data;
    try { data = await api("/api/ports"); }
    catch (e) { log("Port check failed: " + e.message, "bad"); return true; }
    if (!data.can_check) log("lsof not found: ports were not checked", "bad");
    if (data.all_free) return true;
    task.say("Waiting for your choice: some ports are in use.");
    const rows = data.conflicts.map((c) => `<tr><td>${c.port}</td><td>${esc(c.name)}</td><td>${esc(c.command)} (PID ${c.pid})</td><td>${
      c.protected ? "Docker: stop that container" : `<button value="${c.pid}">Kill</button>`}</td></tr>`).join("");
    const choice = await ask(`<h2>Ports in use</h2><table>${rows}</table>
      <div class="bar"><button value="skip">Start anyway</button><button value="">Cancel</button></div>`);
    if (choice === "skip") return true;
    if (!choice) return false;
    try {
      const r = await api("/api/ports/kill", { pids: [Number(choice)] });
      r.errors.forEach((e) => log(`PID ${e.pid}: ${e.error}`, "bad"));
    } catch (e) { log("Kill failed: " + e.message, "bad"); }
    await new Promise((done) => setTimeout(done, 800));
  }
}

function command(key) {
  const { title, description } = ACTIONS[key];
  return act(title, description, async () => {
    if (key === "ps") {
      const error = await refresh();
      await refreshImages();
      return error ? failed(error) : { state: "done", text: "Service states and image presence are up to date." };
    }
    if (key === "pull") {
      task.say("Reading the list of images…");
      const data = await api("/api/images");
      if (!data.ok) return failed(data.error);
      return pullImages(data.services, NAMES.filter((n) => data.services[n]?.image && !data.services[n].buildable));
    }
    if (key === "start") {
      if (!(await portsReady())) return { state: "skipped", text: "Nothing was started: you cancelled because ports are in use." };
      const stop = await ensureImages(NAMES);
      if (stop) return stop;
    }
    if (key === "stop-volumes") {
      task.say("Waiting for you to confirm that all data can be deleted.");
      const answer = await ask(`<h2>Delete all platform data?</h2><p>This stops every service and removes its volumes. It cannot be undone.</p>
        <div class="bar"><button value="yes" class="danger">Delete data</button><button value="">Cancel</button></div>`);
      if (answer !== "yes") return { state: "skipped", text: "Cancelled. Your data was not deleted." };
    }
    let before;
    if (key === "stop" || key === "restart" || key === "logs") {
      before = await containers();
      if (before.error) return failed(before.error);
      if (key !== "stop" && !Object.keys(before.map).length)
        return { state: "skipped", text: `There are no containers ${key === "logs" ? "to read logs from" : "to restart"}. Use Start Platform first.` };
    }
    task.say(description);
    const r = await compose(`/api/command/${key}`);
    if (!r.ok) return failed(r.stderr);
    if (key === "start") return confirmStarted(NAMES);
    if (key === "logs") { show("logs"); return { state: "done", text: "The latest log lines are in Logs." }; }
    if (key === "stop" && !Object.keys(before.map).length) return { state: "done", text: "There were no containers to stop." };
    return { state: "done", text: {
      stop: "All containers were removed. Your data is kept.",
      "stop-volumes": "Containers and data volumes were removed.",
      restart: "Existing containers were restarted.",
    }[key] };
  });
}

function serviceAction(name, action) {
  const verb = action[0].toUpperCase() + action.slice(1);
  return act(action === "logs" ? `${name} logs` : `${verb} ${name}`, `${ABOUT[name]}.`, async () => {
    if (action === "start") {
      const stop = await ensureImages([name]);
      if (stop) return stop;
    } else {
      const { error, map } = await containers();
      if (error) return failed(error);
      if (!map[name]) return { state: "skipped", text: `${name} has no container yet. Start it first.` };
      if (action === "stop" && map[name].state !== "running" && map[name].state !== "restarting")
        return { state: "skipped", text: `${name} is already stopped.` };
    }
    task.say(`${verb}: ${name}, ${ABOUT[name]}…`);
    const r = await compose(`/api/service/${name}/${action}`);
    if (!r.ok) return failed(r.stderr);
    if (action === "start") return confirmStarted([name]);
    if (action === "logs") { show("logs"); return { state: "done", text: "The latest log lines are in Logs." }; }
    return { state: "done", text: `${name} was ${action === "stop" ? "stopped" : "restarted"}.` };
  });
}

function startServices(names) {
  show("dashboard"); // the status and timer live there
  return act(`Start ${names.join(", ")}`, "Starting the services this lab needs.", async () => {
    const stop = await ensureImages(names);
    if (stop) return stop;
    for (const n of names) {
      task.say(`Starting ${n}, ${ABOUT[n]}…`);
      const r = await compose(`/api/service/${n}/start`);
      if (!r.ok) return failed(r.stderr);
    }
    return confirmStarted(names);
  });
}
