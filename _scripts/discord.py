#!/usr/bin/env python3
"""Discord CLI, posts as the user logged into Discord in the CDP browser, its token never leaves the page.
Run from a mod directory: threads default to DISCORD = <thread id>... in its Makefile, the Nexus link to its URL.

Usage: discord.py announce [-n] VERSION [THREAD...]   post VERSION's CHANGELOG entry, -n only prints it
       discord.py announce [-n] --new HUB[,HUB] [--tag NAME]... [--file FILE]...
                                                    a new mod: a thread per hub from README
       discord.py post THREAD TEXT_OR_FILE [--file FILE]...
       discord.py thread FORUM NAME TEXT_OR_FILE [--tag TAG_ID]... [--file FILE]...
       discord.py edit THREAD MESSAGE_ID TEXT_OR_FILE [--file FILE]...
       discord.py find NAME                             the mod's threads in the hubs, by name
       discord.py last THREAD [N]                       show the last N messages
"""
import argparse, base64, glob, json, os, re, sys, time
import requests
from websockets.sync.client import connect

CDP_PORT = 9222

# The page's own auth header is caught as it sends it, requests are then made from the page
HOOK = """(() => {
  if (window.__auth) return true;
  if (!window.__authHook) {
    window.__authHook = true;
    const set = XMLHttpRequest.prototype.setRequestHeader;
    XMLHttpRequest.prototype.setRequestHeader = function (k, v) {
      if (k.toLowerCase() === "authorization") window.__auth = v;
      return set.apply(this, arguments);
    };
  }
  return false;
})()"""
FETCH = """fetch("/api/v9" + %s, {method: %s, body: %s,
  headers: {authorization: window.__auth, "content-type": "application/json"}})
  .then(async r => [r.status, await r.json().catch(() => null)])"""
# With files, the JSON goes as payload_json of a multipart body, files as files[i] referenced by attachments
FETCH_FILES = """(() => {
  const form = new FormData(), files = %s;
  form.append("payload_json", %s);
  files.forEach(([name, b64], i) =>
    form.append(`files[${i}]`, new Blob([Uint8Array.from(atob(b64), c => c.charCodeAt(0))]), name));
  return fetch("/api/v9" + %s, {method: %s, body: form, headers: {authorization: window.__auth}})
    .then(async r => [r.status, await r.json().catch(() => null)]);
})()"""


class Discord:
    def __init__(self, port=CDP_PORT):
        tabs = lambda: requests.get(f"http://127.0.0.1:{port}/json/list", timeout=5).json()
        if not any("discord.com" in t["url"] for t in tabs()):
            # a background tab keeps focus on the user's desktop, /json/new would take it
            browser = requests.get(f"http://127.0.0.1:{port}/json/version", timeout=5).json()["webSocketDebuggerUrl"]
            with connect(browser, open_timeout=10) as ws:
                ws.send(json.dumps({"id": 1, "method": "Target.createTarget",
                                    "params": {"url": "https://discord.com/channels/@me", "background": True}}))
                ws.recv(timeout=10)
            time.sleep(10)
        self.msg_id = 0
        for tab in tabs():
            if tab["type"] != "page" or "discord.com" not in tab["url"]:
                continue
            self.ws = connect(tab["webSocketDebuggerUrl"], max_size=None, open_timeout=10)
            try:
                self.cdp("Page.setWebLifecycleState", {"state": "active"}, timeout=5)
                self.cdp("Runtime.evaluate", {"expression": "1"}, timeout=5)
                break
            except TimeoutError:  # a hung tab
                self.ws.close()
        else:
            sys.exit("No Discord tab answers")
        for i in range(40):
            if self.js(HOOK):  # the page sends some authed request every few seconds
                return
            if i == 10:  # an idle tab may send none: hook a fresh page, its start sends plenty
                self.cdp("Page.addScriptToEvaluateOnNewDocument", {"source": HOOK})
                self.cdp("Page.reload", {})
            time.sleep(2)
        sys.exit("The Discord page sent no authed request — logged out, or Discord changed")

    def cdp(self, method, params, timeout=60):
        self.msg_id += 1
        self.ws.send(json.dumps({"id": self.msg_id, "method": method, "params": params}))
        while (msg := json.loads(self.ws.recv(timeout=timeout))).get("id") != self.msg_id:  # skip events
            pass
        return msg

    def js(self, expr):
        # The browser freezes background tabs: fetches hang there, and go out later when the tab is thawed
        self.cdp("Page.setWebLifecycleState", {"state": "active"})
        r = self.cdp("Runtime.evaluate", {"expression": expr, "awaitPromise": True, "returnByValue": True})["result"]
        if "exceptionDetails" in r:
            sys.exit("JS: " + r["exceptionDetails"]["exception"].get("description", expr))
        return r["result"].get("value")

    def api(self, method, path, body=None, files=()):
        if files:
            msg = body.get("message", body)  # a new forum thread carries its message inside
            msg["attachments"] = [{"id": i, "filename": os.path.basename(f)} for i, f in enumerate(files)]
            data = [[os.path.basename(f), base64.b64encode(open(f, "rb").read()).decode()] for f in files]
            expr = FETCH_FILES % (json.dumps(data), json.dumps(json.dumps(body)), json.dumps(path), json.dumps(method))
        else:
            expr = FETCH % (json.dumps(path), json.dumps(method), json.dumps(json.dumps(body) if body else None))
        status, data = self.js(expr)
        if status >= 300:
            sys.exit(f"{method} {path}: {status} {data}")
        return data


def makefile_var(name):
    try:
        return re.search(rf"^{name}\s*=\s*(.+)$", open("Makefile").read(), re.M).group(1).split()
    except (OSError, AttributeError):
        return []


def read_text(text):
    return open(text).read().strip() if os.path.isfile(text) else text


def changelog_entry(version, path="CHANGELOG"):
    lines = open(path).read().split("\n")
    start = lines.index(version) + 1
    # Subheaders may follow a blank line, the entry ends at the next version
    end = next((i for i in range(start, len(lines)) if re.match(r"\d+\.\d+", lines[i])), len(lines))
    return "\n".join(lines[start:end]).strip("\n")


def announcement(version):
    url = makefile_var("URL")
    site = "GitHub" if url and "github.com" in url[0] else "NexusMods"  # not on Nexus yet
    where = f" on [{site}](<{url[0]}>)" if url else ""
    return f"**Released {version}**{where}:\n{changelog_entry(version)}"


# A new mod's thread goes to each hub's forum for mods
HUBS = {"modding": "1050068376178925609", "reforged": "1036776950397677630",
        "legends": "1155096015926480947"}
GITHUB = "https://github.com/Suor/battle-brothers-mods/tree/master/"


def introduction():
    """README's lead, up to its first section, links made inline, NexusMods and Github links last."""
    readme = open("README.md").read()
    refs = dict(re.findall(r"^\[([^\]]+)\]:\s*(\S+)$", readme, re.M))
    body = re.sub(r"^\[[^\]]+\]:.*\n?", "", readme, flags=re.M)
    body = re.sub(r"\A# .*\n", "", body).split("\n## ")[0]
    body = re.sub(r"\[([^\]]+)\]\[([^\]]*)\]", lambda m: f"[{m[1]}](<{refs[m[2] or m[1]]}>)", body)
    body = re.sub(r"\n{3,}", "\n\n", body).strip()
    url = makefile_var("URL")
    links = [f"[NexusMods](<{url[0]}>)"] if url else []
    links.append(f"[Github](<{GITHUB}{os.path.basename(os.getcwd())}>)")
    return body + "\n\n" + " ".join(links)


def post(d, thread, text, files=()):
    m = d.api("POST", f"/channels/{thread}/messages", {"content": text, "flags": 4}, files)  # no embeds
    print(f"Posted {thread}/{m['id']}")


def cmd_announce(args):
    if args.new:
        return announce_new(args)
    threads = args.threads or makefile_var("DISCORD")
    if not threads and not args.dry_run:
        sys.exit("No threads given and no DISCORD in ./Makefile")
    text = announcement(args.version)
    print(text)
    if args.dry_run:
        return
    d = Discord()
    for thread in threads:
        post(d, thread, text)


def announce_new(args):
    preload = open(glob.glob("scripts/!mods_preload/*.nut")[0]).read()
    name = re.search(r'Name\s*=\s*"([^"]+)"', preload)[1]
    text = introduction()
    print(f"{name}\n{text}\n{args.file}")
    if args.dry_run:
        return
    d, ids = Discord(), []
    for hub in args.new.split(","):
        tags = d.api("GET", f"/channels/{HUBS[hub]}")["available_tags"]
        tag_ids = [t["id"] for t in tags if t["name"] in args.tag]
        t = d.api("POST", f"/channels/{HUBS[hub]}/threads", {
            "name": name, "applied_tags": tag_ids, "message": {"content": text, "flags": 4}},
            args.file)
        print(f"Created {hub} thread {t['id']}")
        ids.append(t["id"])
    mk = open("Makefile").read()
    if not makefile_var("DISCORD"):
        mk = re.sub(r"^(URL\s*=.*\n)", rf"\1DISCORD = {' '.join(ids)}\n", mk, flags=re.M)
        open("Makefile", "w").write(mk)
    print("DISCORD = " + " ".join(ids))


def cmd_post(args):
    post(Discord(), args.thread, read_text(args.text), args.file)


def cmd_thread(args):
    t = Discord().api("POST", f"/channels/{args.forum}/threads", {
        "name": args.name, "applied_tags": args.tag,
        "message": {"content": read_text(args.text), "flags": 4}}, args.file)
    print(f"Created thread {t['id']}")


def cmd_edit(args):
    Discord().api("PATCH", f"/channels/{args.thread}/messages/{args.message}",
                  {"content": read_text(args.text)}, args.file)
    print("Edited.")


def hub_threads(d, forum):
    """All threads of a forum: the active ones, then the archived ones, page by page."""
    offset, page = 0, {"has_more": True}
    while page["has_more"]:
        page = d.api("GET", f"/channels/{forum}/threads/search?archived=false&limit=25"
                            f"&offset={offset}")
        yield from page["threads"]
        offset += 25
    before = ""
    while True:
        page = d.api("GET", f"/channels/{forum}/threads/archived/public?limit=100{before}")
        yield from page["threads"]
        if not page["has_more"]:
            return
        before = "&before=" + page["threads"][-1]["thread_metadata"]["archive_timestamp"]


def cmd_find(args):
    d = Discord()
    for hub, forum in HUBS.items():
        for t in hub_threads(d, forum):
            if args.name.lower() in t["name"].lower():
                print(hub, t["id"], t["name"])


def cmd_last(args):
    for m in reversed(Discord().api("GET", f"/channels/{args.thread}/messages?limit={args.n}")):
        print(f"--- {m['id']} {m['timestamp'][:16]} {m['author']['username']}\n{m['content']}")


parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
sub = parser.add_subparsers(required=True)

p = sub.add_parser("announce", help="post a version's CHANGELOG entry to the mod's threads")
p.add_argument("-n", "--dry-run", action="store_true")
p.add_argument("--new", metavar="HUB[,HUB]",
               help=f"a new mod: start its threads in hubs of {', '.join(HUBS)}")
p.add_argument("--tag", action="append", default=[], help="with --new: forum tag name, repeatable")
p.add_argument("--file", action="append", default=[], help="with --new: attach a file, repeatable")
p.add_argument("version", nargs="?")
p.add_argument("threads", nargs="*")
p.set_defaults(func=cmd_announce)

p = sub.add_parser("post", help="post a message to a thread or channel")
p.add_argument("thread")
p.add_argument("text", help="text or file")
p.add_argument("--file", action="append", default=[], help="attach a file, repeatable")
p.set_defaults(func=cmd_post)

p = sub.add_parser("thread", help="start a thread in a forum channel")
p.add_argument("forum")
p.add_argument("name")
p.add_argument("text", help="text or file")
p.add_argument("--tag", action="append", default=[], help="forum tag id, repeatable")
p.add_argument("--file", action="append", default=[], help="attach a file, repeatable")
p.set_defaults(func=cmd_thread)

p = sub.add_parser("find", help="find a mod's threads in the hubs by name")
p.add_argument("name")
p.set_defaults(func=cmd_find)

p = sub.add_parser("edit", help="replace the text of an own message")
p.add_argument("thread")
p.add_argument("message")
p.add_argument("text", help="text or file")
p.add_argument("--file", action="append", default=[], help="attach a file, replaces old attachments")
p.set_defaults(func=cmd_edit)

p = sub.add_parser("last", help="show the last messages of a thread")
p.add_argument("thread")
p.add_argument("n", nargs="?", type=int, default=3)
p.set_defaults(func=cmd_last)

if __name__ == "__main__":
    args = parser.parse_args()
    args.func(args)
