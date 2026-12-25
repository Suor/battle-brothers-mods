#!/usr/bin/env python3
"""Run JS or Squirrel in the running game with the Live Console mod, print the result.

    live.py js 'Screens.WorldScreen.isVisible()'
    live.py sq '::World.Assets.getMoney()'
    echo 'foreach (b in ::World.getPlayerRoster().getAll()) ::logInfo(b.getName())' | live.py sq -

    live.py --clients                   # games polling p1's Funnel: id, name, company
    live.py --name 3fa2c1d0e5b6a798 bro
    live.py --client bro sq '::World.Assets.getMoney()'
    live.py --watch                     # games coming and going, campaigns, days, battles, hires, losses, level ups and perks, our mods' builds, errors
    live.py --watch x1                  # only x1's
    live.py --notify SESSION ad --match 'ERROR|game is' --skip 'activeEntity null'
                                        # type ad's matching events into Claude Code session SESSION's herdr pane
    live.py --notify SESSION --off

Serves one command on 127.0.0.1:7779 until the game's page polls it and posts the result back.
--client and --clients also serve 7780, the Funnel's backend on p1; --client serves only that machine.
An expression's value is printed; Squirrel statements run as they are (`return x` for a value).
--watch holds both ports and writes to watch.log; a command or another --watch run meanwhile goes through it.
--watch also sends patches/<client>/*.nut and *.js to the game once a run, the live hotfixes till a release: one starts
with `// patches: <mod> <build>`, a .nut calls ::Live.hook() (LIVE.md); on another build of that mod it's obsolete.
Exit code: 0 ok, 1 the code failed, 2 no answer from the game.
"""
import argparse, glob, json, os, queue, re, subprocess, sys, threading, time, uuid
from collections import Counter, deque
from http.server import BaseHTTPRequestHandler, HTTPServer, ThreadingHTTPServer
from urllib.error import URLError
from urllib.parse import parse_qs, urlparse
from urllib.request import urlopen

sys.path.insert(0, os.path.expanduser("~/.claude/skills/report-dialog"))
from server import typed_text  # noqa: E402  Claude Code's input box on a pane's screen

HERE = os.path.dirname(os.path.abspath(__file__))
NAMES = os.path.join(HERE, "clients.json")
NOTIFY = os.path.join(HERE, "notify.json")
KNOWN = os.path.join(HERE, "known.json")
WATCH_LOG = os.path.join(HERE, "watch.log")
PATCHES = os.path.join(HERE, "patches")
LABEL = 'try { return ::World.Assets.getName(); } catch (e) { return "(no campaign)"; }'


class Handler(BaseHTTPRequestHandler):
    def _send(self, code, body=b""):
        self.send_response(code)
        # The page's origin is coui://ui
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Headers", "Content-Type")
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_OPTIONS(self):
        self._send(204)

    def do_GET(self):
        url = urlparse(self.path)
        client = parse_qs(url.query).get("client", [""])[0]
        if url.path == "/watching":
            return self._send(200 if isinstance(self.server.state, Watch) else 204)
        cmd = self.server.state.take(client, self.server.server_port) if url.path == "/poll" else None
        if cmd is None:
            return self._send(204)
        self._send(200, json.dumps(cmd).encode())

    def do_POST(self):
        res = json.loads(self.rfile.read(int(self.headers.get("Content-Length", 0))) or b"{}")
        if self.path == "/result":
            self.server.state.put(res)
        elif self.path == "/run" and isinstance(self.server.state, Watch):
            return self._send(200, json.dumps(self.server.state.run(res)).encode())
        self._send(204)

    def log_message(self, *args):
        pass


class Run:
    """One command for one poller: anyone, or the client named."""
    def __init__(self, cmd, client):
        self.cmd, self.client, self.taken, self.result = cmd, client, False, None
        self.lock, self.done = threading.Lock(), threading.Event()

    def take(self, client, port):
        with self.lock:
            if self.taken or self.client not in (None, client):
                return None
            self.taken = True
            return self.cmd

    def put(self, res):
        if res.get("id") == self.cmd["id"]:
            self.result = res
            self.done.set()


class Survey:
    """Asks every polling client its company name."""
    def __init__(self, names):
        self.asked, self.labels, self.names = {}, {}, names
        self.lock, self.done = threading.Lock(), threading.Event()

    def take(self, client, port):
        with self.lock:
            if not client or client in self.asked:
                return None
            self.asked[client] = uuid.uuid4().hex
            return {"id": self.asked[client], "lang": "sq", "code": LABEL}

    def put(self, res):
        with self.lock:
            for client, id in self.asked.items():
                if id == res.get("id") and client not in self.labels:
                    self.labels[client] = res.get("value") if res.get("ok") else res.get("error")
                    print(client, self.names.get(client, "-"), self.labels[client], sep="\t", flush=True)


# Errors come from the game's log.html, which the page reads as coui://log.html: Squirrel's own errors never reach
# a script, and its error handler can't be chained, only replaced
LOG_ERRORS = r"""(function () {
    var x = new XMLHttpRequest();
    x.open("GET", "coui://log.html", false);
    // modern-bb-engine sends just the new part, the original ignores Range and sends it all
    x.setRequestHeader("Range", "bytes=" + (window.__lcLogByte || 0) + "-");
    x.send(null);
    var t = x.responseText || "", from = window.__lcLogAt || 0, seen = window.__lcLogSeen || "";
    if (!t) return "NOLOG";
    var part = x.status == 206;
    if (part) from = 0;
    if (from > t.length) from = 0, seen = "";
    // The last row may be still being written: it's read again next time, skipped if it was whole
    var last = Math.max(from, t.lastIndexOf('<div class="row '));
    window.__lcLogSeen = t.slice(last);
    if (part) window.__lcLogByte = x.getResponseHeader("Content-Range").split("/")[1]
        - unescape(encodeURIComponent(t.slice(last))).length;
    else window.__lcLogAt = last;
    var d = document.createElement("div");
    d.innerHTML = t.slice(from);
    var rows = d.querySelectorAll(".row"), out = [];
    for (var i = seen && t.slice(from, from + seen.length) == seen ? 1 : 0; i < rows.length; i++) {
        if (!rows[i].classList.contains("error")) continue;
        var r = rows[i], q = function (s) { var e = r.querySelector(s); return e ? e.textContent : ""; };
        var s = q(".tag") + ": " + q(".text"), fs = r.querySelectorAll(".function-container .value");
        for (var j = 0; j < fs.length; j++) s += "\n    " + fs[j].textContent;
        out.push(s);
    }
    return out.join("\n");
})()"""
STATE = r"""
local campaign = "", day = "", origin = "", battle = "", fallen = "", roster = "";
try {
    campaign = ::World.Assets.getName(); day = ::World.getTime().Days; origin = ::World.Assets.getOrigin().getName();
    foreach (i, f in ::World.Statistics.getFallen()) if (i < 10) fallen += (i ? "\x1e" : "") + f.Name + "\x1f" + f.KilledBy;
    foreach (b in ::World.getPlayerRoster().getAll()) {
        local perks = "";
        foreach (p in b.getSkills().query(::Const.SkillType.Perk, true))
            if (p.isSerialized()) perks += (perks == "" ? "" : "\x1d") + p.getName();
        roster += (roster == "" ? "" : "\x1e") + b.getName() + " (" + b.getBackground().getNameOnly() + ")\x1f" + b.getLevel() + "\x1f" + perks;
    }
} catch (e) {}
if ("State" in ::Tactical && !::std.Util.isNull(::Tactical.State)) {
    local n = {};
    foreach (a in ::Tactical.Entities.getAllInstancesAsArray())
        if (a.isAlive() && !a.isAlliedWithPlayer()) n[a.getName()] <- (a.getName() in n ? n[a.getName()] : 0) + 1;
    foreach (k, v in n) battle += (battle == "" ? "" : ", ") + k + (v > 1 ? " x" + v : "");
    if (battle == "") battle = "?";
}
// The root table lives as long as the game process: a new token is a restart
if (!("_LiveConsoleRun" in getroottable())) ::_LiveConsoleRun <- ::Time.getRealTime() + "-" + ::Math.rand(0, 1000000000);
local builds = "";
if ("_HackflowBuilds" in getroottable())
    foreach (k, v in ::_HackflowBuilds) builds += (builds == "" ? "" : "\x1e") + k + " " + v;
return campaign + "\t" + day + "\t" + origin + "\t" + battle + "\t" + (campaign == "" ? 0 : ::World.Statistics.getFallen().len()) + "\t" + fallen + "\t" + roster + "\t" + builds + "\t" + ::_LiveConsoleRun;
"""
EVERY, GONE_AFTER = 10, 60
KEPT = "run", "builds", "campaign", "day", "battle", "fallen", "roster", "growth"


class Client:
    def __init__(self, id):
        self.id, self.queue, self.seen, self.gone, self.asked = id, deque(), 0, False, 0
        self.back, self.run, self.patched = False, None, set()
        self.campaign = self.day = self.battle = self.roster = self.growth = self.builds = None
        self.fallen = 0


class Watch:
    """Holds the ports for good: tells what the games do, runs commands for live.py runs."""
    def __init__(self, names, only):
        self.names, self.only, self.clients, self.pending, self.local = names, only, {}, {}, deque()
        self.lock = threading.Lock()
        self.log = open(WATCH_LOG, "a", buffering=1)
        self.wake, self.hits = queue.Queue(), {}
        threading.Thread(target=wake, args=(self.wake,), daemon=True).start()

    def out(self, c, *a):
        self.names = load_names()  # a --name takes effect without a restart
        line = "\t".join([(self.names.get(c.id, c.id) if c else "-") + " " + time.strftime("%H:%M:%S"), *map(str, a)])
        if shown(line, self.only):
            print(paint(line), flush=True)
        self.log.write(line + "\n")
        self.notify(line)

    def notify(self, line):
        """Queues the line for the sessions it matches; a stack line goes with the error before it."""
        for session, sub in load_json(NOTIFY).items():
            if not shown(line, sub["client"]):
                continue
            if line.split("\t")[1:2] != [""]:
                self.hits[session] = bool(re.search(sub["match"], line)) and not (sub["skip"] and re.search(sub["skip"], line))
            if self.hits.get(session):
                self.wake.put((session, line))

    def ask(self, c, lang, code, on):
        id = uuid.uuid4().hex
        self.pending[id] = on
        cmd = {"id": id, "lang": lang, "code": code}
        (c.queue if c else self.local).append(cmd)

    def client(self, id):
        if id not in self.clients:
            c = self.clients[id] = Client(id)
            # A restart doesn't announce again what the game was doing
            for k, v in load_json(KNOWN).get(id, {}).items():
                setattr(c, k, Counter(v) if k == "roster" else v)
        return self.clients[id]

    def take(self, client, port):
        with self.lock:
            if not client:
                return None
            now, c = time.monotonic(), self.client(client)
            if not c.seen and c.run is None:
                self.out(c, "game is up")
            elif c.gone:
                c.back, c.asked = True, 0  # STATE tells a restart from a reconnect
            c.seen, c.gone = now, False
            if now - c.asked > EVERY:
                c.asked = now
                self.ask(c, "sq", STATE, lambda r: self.state(c, r))
                self.ask(c, "js", LOG_ERRORS, lambda r: self.errors(c, r))
            if c.queue:
                return c.queue.popleft()
            # A command naming no client goes to the local game, as without --watch
            return self.local.popleft() if self.local and port != 7780 else None

    def state(self, c, r):
        if not r["ok"]:
            if c.back:
                c.back = False
                self.out(c, "game is back")
            return self.out(c, "state failed", r["error"])
        campaign, day, origin, battle, fallen, died, roster, builds, run = r["value"].split("\t")
        if c.run and run != c.run:
            self.out(c, "game is up again")
        elif c.back:
            self.out(c, "game is back")
        if run != c.run:
            c.patched = set()
        c.back, c.run = False, run
        builds = dict(b.split(" ", 1) for b in builds.split("\x1e") if b)
        # Our mods installed by make install stamp their builds
        changed = {m: v for m, v in builds.items() if (c.builds or {}).get(m) != v}
        for m, v in sorted(changed.items()):
            self.out(c, "builds" if c.builds is None else "updated", m + " " + v)
        c.builds = builds
        self.patch(c, builds)
        fallen, died = int(fallen), [d.split("\x1f") for d in died.split("\x1e") if d]
        bros = [b.split("\x1f") for b in roster.split("\x1e") if b]
        roster, growth = Counter(n for n, _, _ in bros), {n: (int(l), p.split("\x1d") if p else []) for n, l, p in bros}
        grown = campaign == c.campaign and day.isdigit() and c.day.isdigit() and int(day) >= int(c.day)
        if campaign != (c.campaign or ""):
            if campaign:
                self.out(c, "new campaign" if day == "1" else "loaded campaign", campaign + ", day " + day + ", " + origin)
            elif c.campaign is not None:
                self.out(c, "main menu")
        elif day != c.day and campaign:
            self.out(c, "day " + day if day.isdigit() and c.day.isdigit() and int(day) > int(c.day) else
                        "loaded, day " + day)
        # Its foes die out before it ends: "?"
        if bool(battle) != bool(c.battle):
            self.out(c, "battle with " + battle if battle else "battle over")
        # A load within the campaign brings another roster: not hires and losses
        if grown and c.roster is not None:
            died = died[:max(0, fallen - c.fallen)]
            for bro in (c.roster - roster).elements():
                how = next((k for n, k in died if bro.startswith(n + " (")), None)
                self.out(c, *(["died", bro + ": " + how] if how else ["left", bro]))
            for bro in (roster - c.roster).elements():
                self.out(c, "hired", bro)
            # Mods lend perks for a battle: growth counts between battles only
            for bro, (level, perks) in growth.items() if not battle else ():
                was = (c.growth or {}).get(bro)
                if was and level > was[0]:
                    self.out(c, "level", bro + ": level " + str(level))
                new = [p for p in perks if was and p not in was[1]]
                if new:
                    self.out(c, "perk", bro + ": " + ", ".join(new))
        c.campaign, c.day, c.battle, c.fallen, c.roster = campaign, day, battle, fallen, roster
        if not battle:
            c.growth = growth
        kept, known = json.loads(json.dumps({k: getattr(c, k) for k in KEPT})), load_json(KNOWN)
        if known.get(c.id) != kept:
            known[c.id] = kept
            with open(KNOWN, "w") as f:
                json.dump(known, f, indent=2, ensure_ascii=False)

    def patch(self, c, builds):
        """Sends patches/<client>/*.nut and *.js once a run; one made on another build of its mod is obsolete."""
        for path in sorted(glob.glob(os.path.join(PATCHES, self.names.get(c.id, c.id), "*.*"))):
            name, ext = os.path.splitext(os.path.basename(path))
            lang = {".nut": "sq", ".js": "js"}.get(ext)
            if not lang or name in c.patched:
                continue
            c.patched.add(name)
            with open(path) as f:
                code = f.read()
            m = re.match(r"// patches: (\S+) (\S+)", code)
            if not m:
                self.out(c, "patch failed", name + ": no // patches: <mod> <build> line")
            elif builds.get(m[1]) != m[2]:
                self.out(c, "patch obsolete", f"{name}: made for {m[1]} {m[2]}, the game has {builds.get(m[1])}")
            else:
                self.ask(c, lang, code, lambda r, name=name: self.patched(c, name, r))

    def patched(self, c, name, r):
        if not r["ok"]:
            self.out(c, "patch failed", name + ": " + r["error"])
        else:
            self.out(c, "patched", name + ": " + r["value"].strip('"'))

    def errors(self, c, r):
        if not r["ok"] or r["value"] == "NOLOG":
            return self.out(c, "can't read log.html", r.get("error", ""))
        skip = False
        for line in r["value"].splitlines():
            if not line.startswith("    "):
                skip = bool(re.match(r"SQ: on\w+ activeEntity null\. ", line))
            if not skip:
                self.out(c, "ERROR" if not line.startswith("    ") else "", line)

    def put(self, res):
        with self.lock:
            on = self.pending.pop(res.get("id"), None)
        if on:
            on(res)

    def run(self, req):
        done, box = threading.Event(), {}
        def on(res):
            box["res"] = res
            done.set()
        with self.lock:
            self.ask(self.client(req["client"]) if req.get("client") else None, req["lang"], req["code"], on)
        if not done.wait(req.get("timeout", 30)):
            return {"ok": False, "error": "no answer from the game", "noanswer": True}
        return box["res"]

    def reap(self):
        while True:
            time.sleep(5)
            with self.lock:
                for c in self.clients.values():
                    if c.seen and not c.gone and time.monotonic() - c.seen > GONE_AFTER:
                        c.gone = True
                        self.out(c, "game is gone")


def shown(line, only):
    return not only or line.startswith(only + " ")


def paint(line):
    """An error and its stack lines in red, a mod update in green, an obsolete patch in yellow,
    a live patch and a new day in blue, on a terminal."""
    line = line.rstrip("\n")
    kind = line.split("\t")[1] if "\t" in line else None
    color = 31 if kind in ("ERROR", "", "patch failed") else 32 if kind == "updated" else 33 if kind == "patch obsolete" \
        else 34 if kind == "patched" or kind and kind.startswith("day ") else None
    return f"\033[{color}m{line}\033[0m" if color and sys.stdout.isatty() else line


def wake(lines):
    """Types each burst of a session's lines into its herdr pane, once nobody types there."""
    pending = {}
    while True:
        try:
            s, l = lines.get(timeout=10)
            time.sleep(5)  # the rest of the burst: an error's stack
            while True:
                pending.setdefault(s, []).append(l)
                s, l = lines.get_nowait()
        except queue.Empty:
            pass
        for s in [s for s in pending if prompt(s, "[live watch]\n" + "\n".join(pending[s]))]:
            del pending[s]


def herdr(*args):
    r = subprocess.run(["herdr", *args], capture_output=True, text=True, timeout=30)
    return r.stdout if r.returncode == 0 else None


def herdr_agent(session):
    agents = json.loads(herdr("agent", "list") or '{"result": {"agents": []}}')["result"]["agents"]
    return next((a for a in agents if (a.get("agent_session") or {}).get("value") == session), None)


def prompt(session, text):
    terminal = load_json(NOTIFY).get(session, {}).get("hc")
    if terminal:
        # hc send itself waits out a draft being typed there
        return subprocess.run(["hc", "send", terminal, text], capture_output=True, timeout=600).returncode == 0
    agent = herdr_agent(session)
    if agent is None:
        return False
    screen = herdr("pane", "read", agent["pane_id"], "--source", "visible", "--ansi")
    return screen is not None and typed_text(screen.splitlines()) == "" and herdr("agent", "prompt", agent["pane_id"], text) is not None


def watch(ports, only):
    try:
        servers = [ThreadingHTTPServer(("127.0.0.1", port), Handler) for port in ports]
    except OSError:
        servers = None
    if servers is None:
        return follow(only)
    state = Watch(load_names(), only)
    for server in servers:
        server.state = state
        threading.Thread(target=server.serve_forever, args=(0.1,), daemon=True).start()
    print(f"live.py: watching on ports {', '.join(map(str, ports))}, also to {WATCH_LOG}", file=sys.stderr)
    state.reap()


def follow(only):
    """Another --watch holds the ports: show its log as it grows."""
    if not watching():
        sys.exit("live.py: the ports are taken, not by live.py --watch")
    print(f"live.py: another --watch is on, following {WATCH_LOG}", file=sys.stderr)
    with open(WATCH_LOG) as f:
        for line in deque((l for l in f if shown(l, only)), 20):
            print(paint(line), flush=True)
        while True:
            line = f.readline()
            if line and shown(line, only):
                print(paint(line), flush=True)
            else:
                time.sleep(0.5)


def watching():
    try:
        return urlopen("http://127.0.0.1:7780/watching", timeout=2).status == 200
    except (URLError, OSError):
        return False


def relay(lang, code, client, timeout):
    """Runs the command through a --watch, None when there is none."""
    if not watching():
        return None
    body = json.dumps({"lang": lang, "code": code, "client": client, "timeout": timeout}).encode()
    return json.load(urlopen("http://127.0.0.1:7780/run", body, timeout=timeout + 5))


def bind(port, deadline):
    # Another live.py may hold the port for its command
    while True:
        try:
            return HTTPServer(("127.0.0.1", port), Handler)
        except OSError:
            if time.monotonic() > deadline:
                raise
            time.sleep(0.1)


def serve(state, ports, deadline):
    servers = [bind(port, deadline) for port in ports]
    for server in servers:
        server.state = state
        threading.Thread(target=server.serve_forever, args=(0.1,), daemon=True).start()
    state.done.wait(max(0, deadline - time.monotonic()))
    for server in servers:
        server.shutdown()
        server.server_close()


def load_names():
    return load_json(NAMES)


def load_json(path):
    try:
        with open(path) as f:
            return json.load(f)
    except FileNotFoundError:
        return {}


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("lang", nargs="?", choices=["js", "sq"])
    p.add_argument("code", nargs="?", help="the code, - for stdin")
    p.add_argument("--client", help="a machine's name or id: serve only it, through the Funnel")
    p.add_argument("--clients", action="store_true", help="list the machines polling the Funnel")
    p.add_argument("--watch", nargs="?", const="", metavar="CLIENT",
                   help="tell what the games do, as it happens; only CLIENT's, a name or id, when given")
    p.add_argument("--name", nargs=2, metavar=("ID", "NAME"), help="name a machine")
    p.add_argument("--notify", nargs="+", metavar=("SESSION", "CLIENT"),
                   help="have --watch type the events into this Claude Code session's herdr pane, or into the herdr-core"
                        " terminal it is called from; only CLIENT's when given")
    p.add_argument("--match", default="", help="--notify: only the events matching this regex (their stack lines go along)")
    p.add_argument("--skip", default="", help="--notify: not the events matching this regex")
    p.add_argument("--off", action="store_true", help="--notify: stop it")
    p.add_argument("--port", type=int, default=7779)
    p.add_argument("--timeout", type=float, help="seconds to wait for the game (30, --clients 12)")
    a = p.parse_args()

    names = load_names()
    if a.name:
        names[a.name[0]] = a.name[1]
        with open(NAMES, "w") as f:
            json.dump(names, f, indent=2)
        return
    if a.notify:
        subs = load_json(NOTIFY)
        session, client = a.notify[0], a.notify[1] if len(a.notify) > 1 else ""
        if a.off:
            subs.pop(session, None)
        else:
            sub = subs[session] = {"client": names.get(client, client), "match": a.match, "skip": a.skip}
            if os.environ.get("HC_TERMINAL_ID"):
                sub["hc"] = os.environ["HC_TERMINAL_ID"]
            elif herdr_agent(session) is None:
                sys.exit(f"live.py: no herdr pane runs Claude Code session {session}, nowhere to type its events")
        with open(NOTIFY, "w") as f:
            json.dump(subs, f, indent=2)
        return

    # The local game polls 7779, the Funnel's ones come to 7780
    ports = [a.port] + ([7780] if a.client is not None or a.clients else [])
    timeout = a.timeout or (12 if a.clients else 30)
    deadline = time.monotonic() + timeout

    if a.watch is not None:
        only = a.watch or a.client or ""
        return watch([a.port, 7780], names.get(only, only))

    if a.clients and watching():
        return print(f"live.py: --watch holds the ports, its games are in {WATCH_LOG}", file=sys.stderr)
    if a.clients:
        survey = Survey(names)
        print(f"live.py: listening {timeout:g} s on ports {', '.join(map(str, ports))} for games", file=sys.stderr)
        serve(survey, ports, deadline)
        if not survey.asked:
            print("live.py: no game polled: is a game running? remote ones need p1 and its Funnel on", file=sys.stderr)
        return

    if not a.lang or a.code is None:
        p.error("lang and code are required")
    client = {name: id for id, name in names.items()}.get(a.client, a.client)
    code = sys.stdin.read() if a.code == "-" else a.code
    res = relay(a.lang, code, client, timeout)
    if res is None:
        run = Run({"id": uuid.uuid4().hex, "lang": a.lang, "code": code}, client)
        serve(run, ports, deadline)
        res = run.result
        why = "took the command but sent no result" if run.taken else "didn't poll: not running or no mod?"
    elif res.get("noanswer"):
        res, why = None, "didn't answer --watch"
    if res is None:
        print(f"live.py: the game {why} ({timeout:g} s)", file=sys.stderr)
        sys.exit(2)
    if not res.get("ok"):
        print(res.get("error"), file=sys.stderr)
        sys.exit(1)
    print(res.get("value"))


if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        sys.exit(130)
