#!/usr/bin/env python3
"""NexusMods CLI. Run from mod directory, mod URL defaults to URL from its Makefile.

Usage: nexus.py upload [-d DESCRIPTION] [-c CHANGELOG_TEXT_OR_FILE] [mod]
       nexus.py versions [mod]
       nexus.py add-changelog VERSION TEXT_OR_FILE [mod]
       nexus.py describe [-n] [mod]
       nexus.py check-updates [--local]
       nexus.py download|update mod

A mod is given as its page url or as a bare id; commands run from a mod directory default to
the URL in its Makefile.
"""
import argparse, atexit, base64, calendar, glob, json, os, re, socket, struct, subprocess, sys, time, zipfile, zlib
import requests
from urllib.parse import urlparse

ENV_FILE = os.path.join(os.path.dirname(__file__), "../../.env")
ENV_DICT = dict(l.strip().split("=", 1) for l in open(ENV_FILE) if "=" in l)
API_KEY = os.environ.get("NEXUSMODS_KEY") or ENV_DICT.get("NEXUSMODS_KEY") \
    or sys.exit("NEXUSMODS_KEY not found in environment or %s" % ENV_FILE)

BASE = "https://api.nexusmods.com/v3"
HEADERS = {"apikey": API_KEY, "Content-Type": "application/json"}
GAME = "battlebrothers"

# Mod ids for installed zips whose filename carries no Nexus id (renamed, repacks, local builds).
# None = own or dead mod, do not check.
NEXUS_IDS = {
    "PassiveShieldDamage": 746,
    "mod_pandoras_hobby": 992,
    "mod_Black_Pyramid": 986,
    "mod_dev_console": 380,
    "mod_dog_love": 686,
    "mod_hooks": 42,
    "mod_modern_hooks": 685,
    "mod_msu": 479,
    "mod_swifter": 542,
    "mod_framework": 765,
    "mod_reforged": 765,  # separate files of one mod — own entries so they don't look like dups
    "mod_reforged_core": 765,
    "mod_reforged_assets": 765,
}
# Installed zips of mods released on GitHub only.
GITHUB_REPOS = {
    "mod_crock_pot": "Darxo/Crock_Pot",
    "mod_hardened": "Darxo/Hardened",
}


def api(method, path, **kw):
    r = requests.request(method, BASE + path, headers=HEADERS, **kw)
    r.raise_for_status()
    return r.json() if r.content else None


def ver(s):
    m = re.search(r"(\d+(?:\.\d+)*)", s)
    return tuple(int(x) for x in m.group(1).split(".")) if m else (0,)


def split_url(url):
    """A mod page url or a bare id -> (game, site mod id)."""
    if url.isdigit():
        return GAME, int(url)
    # https://www.nexusmods.com/battlebrothers/mods/855
    parts = urlparse(url).path.strip("/").split("/")
    return parts[0], int(parts[2])


def get_mod(url):
    if not url:
        try:
            url = re.search(r"^URL\s*=\s*(\S+)", open("Makefile").read(), re.M).group(1)
        except (OSError, AttributeError):
            sys.exit("No url given and no URL in ./Makefile")
    game, mod_id = split_url(url)
    return api("GET", f"/games/{game}/mods/{mod_id}")["data"]


def get_mod_id(url):
    return get_mod(url)["id"]


def get_files(mod_id):
    return api("GET", f"/mods/{mod_id}/files")["data"]["mod_files"]


def get_versions(file_id):
    return api("GET", f"/mod-files/{file_id}/versions")["data"]["versions"]


def changelog_text(text, version):
    if os.path.isfile(text):  # extract this version's entry from a CHANGELOG file
        lines = open(text).read().split("\n")
        start = lines.index(version) + 1
        # Subheaders may follow a blank line, the entry ends at the next version
        end = next((i for i in range(start, len(lines)) if re.match(r"\d+\.\d+", lines[i])), len(lines))
        text = "\n".join(lines[start:end]).strip("\n")
    # NexusMods renders each line as a bullet itself
    return "\n".join(re.sub(r"^- ", "", l) for l in text.split("\n"))


def post_changelog(mod_id, version, text):
    api("POST", f"/mods/{mod_id}/changelogs",
        json={"version": version, "changelog": changelog_text(text, version)})
    print("Changelog added.")


def cmd_info(args):
    for k, v in get_mod(args.url).items():
        print(f"{k}: {v}")


def cmd_files(args):
    for f in get_files(get_mod_id(args.url)):
        latest = get_versions(f["id"])[0]
        print(f"{f['id']:10} {latest['version']:10} {latest['name']}  "
              f"versions={f['versions_count']} archived={f['archived_count']} "
              f"active={f['is_active']}  container={f['name']}")


def cmd_versions(args):
    mod_id = get_mod_id(args.url)
    for f in get_files(mod_id):
        for v in get_versions(f["id"]):
            print(f"{v['version']:10} {v['category']:12} {v['name']}")


def cmd_changelog(args):
    post_changelog(get_mod_id(args.url), args.version, args.text)


def api1(path):  # old v1 API: cheap per-mod version/timestamp lookups
    r = requests.get("https://api.nexusmods.com/v1" + path, headers={"apikey": API_KEY})
    r.raise_for_status()
    return r.json()


def zip_version(path):
    with zipfile.ZipFile(path) as z:
        for n in z.namelist():
            if re.match(r"scripts/!mods_preload/[^/]+\.nut$", n):
                src = z.read(n).decode("utf-8", "replace")
                m = re.search(r'Version\s*=\s*"([^"]+)"', src) \
                    or re.search(r'::mods_registerMod\(\s*"[^"]+"\s*,\s*([\d.]+)', src)
                if m:
                    return m.group(1)


def parse_zip_name(name):
    """Extract (file_name, mod_id, version, download_epoch) from NexusMods/Vortex naming."""
    if m := re.match(r"^(.+?)-(\d+)-(.+)-(\d{10})\.zip$", name):  # site: name-id-1-2-3-epoch.zip
        return m.group(1), int(m.group(2)), m.group(3).replace("-", "."), int(m.group(4))
    if m := re.match(r"^(.*?) (\d+) (\S+) (\d{4}-\d{2}-\d{2}T\d{2}-\d{2}Z) ", name):  # Vortex
        epoch = calendar.timegm(time.strptime(m.group(4), "%Y-%m-%dT%H-%MZ"))
        return m.group(1), int(m.group(2)), m.group(3), epoch
    return None


TG_DIR = os.path.expanduser("~/Downloads/Telegram Desktop")  # russian repacks arrive here


def _tg_key(name):  # filename with version and copy-suffix stripped, to match repack lineages
    return re.sub(r" \(\d+\)", "", re.sub(r"\d+(?:\.\d+)+", "", name)).lower()


def file_key(name):  # what stays the same across one Nexus file's own versions
    return re.sub(r"[^a-z0-9]", "", _tg_key(name).removesuffix(".zip"))


def file_keys(f):  # a file is known both by its display name and by the name it downloads as
    keys = {file_key(f["name"])}
    if parsed := parse_zip_name(f["file_name"]):
        keys.add(file_key(parsed[0]))
    return keys


def stale_file(zip_path, mod_dir):
    """First shipped file whose source is newer than the installed copy."""
    with zipfile.ZipFile(zip_path) as z:
        for i in z.infolist():
            src = os.path.join(mod_dir, i.filename)
            # mtime is only a cheap filter (git touches it, zip truncates it) — CRC decides
            if os.path.isfile(src) \
                    and os.path.getmtime(src) > time.mktime(i.date_time + (0, 0, -1)) \
                    and zlib.crc32(open(src, "rb").read()) != i.CRC:
                return i.filename

def readme_bbcode(md):
    """README markdown -> Nexus BBCode, minus the title the page shows itself."""
    refs = {k.lower(): v for k, v in re.findall(r"^\[([^\]]+)\]:\s*(\S+)", md, re.M)}

    def inline(s):
        s = re.sub(r"\[([^\]]+)\](?:\[([^\]]*)\]|\(([^)]+)\))",
                   lambda m: f"[url={m[3] or refs[(m[2] or m[1]).lower()]}]{m[1]}[/url]", s)
        s = re.sub(r"\*\*(.+?)\*\*", r"[b]\1[/b]", s)
        s = re.sub(r"(?<![\w*])\*(\S.*?)\*", r"[i]\1[/i]", s)
        return s.replace("`", "")

    out, lists = [], []  # lists: (indent, closing tag) of the open ones
    def close(indent=-1):
        while lists and lists[-1][0] > indent:
            out.append(lists.pop()[1])
    for line in md.split("\n"):
        if line.startswith("# ") or re.match(r"\[[^\]]+\]:\s", line):
            continue
        if re.match(r"\s*(```|\||<(?!br>))", line):
            sys.exit(f"README: no BBCode for {line!r}")
        if item := re.match(r"( *)(?:[-*]|(\d+)\.) (.*)", line):
            indent = len(item[1])
            close(indent)
            if not lists or lists[-1][0] < indent:
                while out and not out[-1]:
                    out.pop()
                if out and not lists and not out[-1].endswith("[/heading]"):
                    out.append("")
                out.append("[list=1]" if item[2] else "[list]")
                lists.append((indent, "[/list]"))
            out.append(f"[*]{inline(item[3])}[/*]")
            continue
        if lists and re.match(r" +\S", line):  # a wrapped item
            out[-1] = out[-1].removesuffix("[/*]") + f" {inline(line.strip())}[/*]"
            continue
        close()
        if head := re.match(r"#+ (.*)", line):
            # A heading and a list have margins of their own: a blank line by them adds a line break
            while out and not out[-1]:
                out.pop()
            if out and not out[-1].endswith("[/list]"):
                out.append("")
            out.append(f"[heading]{inline(head[1])}[/heading]")
        elif not line.strip():
            if out and out[-1] and not re.search(r"\[/(heading|list)\]$", out[-1]):
                out.append("")
        elif out and out[-1] and not re.search(r"<br>$|\[/(heading|list)\]$", out[-1]):
            out[-1] += " " + inline(line)  # a wrapped paragraph
        else:
            out.append(inline(line))
    close()
    return "\n".join(out).replace("<br>", "").strip()


def cmd_describe(args):
    text = readme_bbcode(open("README.md").read())
    repo = re.sub(r"^git@github\.com:|^https://github\.com/|\.git$", "",
                  subprocess.check_output(["git", "remote", "get-url", "origin"], text=True).strip())
    path = subprocess.check_output(["git", "rev-parse", "--show-prefix"], text=True).strip()
    text += f"\n\nCode is available on [url=https://github.com/{repo}/tree/master/{path}]Github[/url]."
    if args.dry_run:
        return print(text)
    api("PATCH", f"/mods/{get_mod_id(args.url)}", json={"description": text})
    print("Description updated.")


def cmd_check_updates(args):
    data_dir = ENV_DICT["DATA_DIR"].replace("\\", "")
    root = os.path.join(os.path.dirname(__file__), "..")
    # own mods live in mods/* and in sibling repos (rosetta, stdlib, xbe)
    own = {m.group(1): os.path.normpath(os.path.dirname(mk))
           for pat in ("*", "../*") for mk in glob.glob(os.path.join(root, pat, "Makefile"))
           if (m := re.search(r"^MOD_NAME\s*=\s*(\S+)", open(mk).read(), re.M))}

    tg = {}
    for f in os.listdir(TG_DIR) if os.path.isdir(TG_DIR) else []:
        if f.endswith(".zip"):
            tg.setdefault(_tg_key(f), []).append(f)

    unknown, stale_installs, dups, fresh, tg_newer = [], [], {}, 0, False
    for name in sorted(os.listdir(data_dir)):
        if not name.endswith(".zip"):
            continue
        path = os.path.join(data_dir, name)

        newer = [f for f in tg.get(_tg_key(name), []) if ver(f) > ver(name)]
        if newer:
            tg_newer = True
            print(f"{name}\n    -> {max(newer, key=ver)} in {TG_DIR}")

        if mod_dir := next((d for n, d in own.items()
                            if re.match(rf"(mod_)?{re.escape(n)}[_.-]", name)), None):
            dups.setdefault(mod_dir, []).append(name)
            if stale := stale_file(path, mod_dir):
                stale_installs.append((name, stale))
            continue
        if parsed := parse_zip_name(name):
            fname, mod_id, local_ver, local_ts = parsed
            lineage = fname
            dups.setdefault((mod_id, _tg_key(fname)), []).append(name)
            if args.local:
                continue
        elif prefix := max((p for p in NEXUS_IDS if name.startswith(p)), key=len, default=None):
            dups.setdefault(prefix, []).append(name)
            if args.local or NEXUS_IDS[prefix] is None:
                continue
            mod_id, local_ts, lineage = NEXUS_IDS[prefix], os.path.getmtime(path), name
            local_ver = (m.group(1) if (m := re.search(r"(\d+(?:\.\d+)+)", name)) else None) \
                or zip_version(path)
        elif prefix := max((p for p in GITHUB_REPOS if name.startswith(p)), key=len, default=None):
            dups.setdefault(prefix, []).append(name)
            if args.local:
                continue
            repo = GITHUB_REPOS[prefix]
            local_ver = zip_version(path)
            rel = requests.get(f"https://api.github.com/repos/{repo}/releases/latest").json()
            if local_ver and ver(rel["tag_name"]) <= ver(local_ver):
                fresh += 1
            else:
                print(f"{name}\n    {local_ver or '?'} -> {rel['tag_name']} "
                      f"(updated {rel['published_at'][:10]})  {rel['html_url']}")
            continue
        elif args.local:
            continue
        else:
            unknown.append(name)
            continue

        # an art pack or an assets file carries its own version line, unrelated to the mod's
        data = api1(f"/games/{GAME}/mods/{mod_id}/files.json")
        by_id = {f["file_id"]: f for f in data["files"]}
        updates = {u["old_file_id"]: u["new_file_id"] for u in data["file_updates"]}
        if latest := next((f for f in data["files"] if f["file_name"] == name), None):
            while (nxt := updates.get(latest["file_id"])) in by_id:
                latest = by_id[nxt]
        else:  # a repack has no file of that name upstream — fall back to matching by name
            live = [f for f in data["files"]
                    if f["category_name"] not in ("OLD_VERSION", "ARCHIVED")]
            same = [f for f in live if file_key(lineage) in file_keys(f)] \
                or [f for f in live if f["category_name"] == "MAIN"] or live
            latest = max(same, key=lambda f: f["uploaded_timestamp"])
        remote_ver, remote_ts = latest["version"], latest["uploaded_timestamp"]
        if local_ver and ver(remote_ver) <= ver(local_ver):
            fresh += 1
            continue
        if not local_ver and remote_ts <= local_ts:
            fresh += 1
            continue
        updated = time.strftime("%Y-%m-%d", time.gmtime(remote_ts))
        fixed = "  [LOCAL FIXES — reapply, see FIXES.md]" if "FIXED" in name else ""
        print(f"{name}\n    {local_ver or '?'} -> {remote_ver} (updated {updated})  "
              f"https://www.nexusmods.com/{GAME}/mods/{mod_id}{fixed}")

    if dup_groups := [names for names in dups.values() if len(names) > 1]:
        print("Same mod installed more than once:")
        for names in dup_groups:
            print("    " + "  ".join(names))

    if stale_installs:
        # stale install is only a hint: sources may be work in progress
        print("Older than sources — WIP or forgot `make install`?")
        width = max(len(name) for name, _ in stale_installs)
        for name, stale in stale_installs:
            print(f"    {name:{width}}  {stale}")

    if args.local:
        if not (tg_newer or dup_groups or stale_installs):
            print("Nothing to report.")
        return
    print(f"\n{fresh} up to date.")
    if unknown:
        print("No Nexus id known (add to NEXUS_IDS in nexus.py?):")
        for name in unknown:
            print(f"    {name}")


def cmd_upload(args):
    # Find latest release zip (no _MODIFIED suffix)
    # other mods' zips may lie around in the dir
    m = os.path.isfile("Makefile") and re.search(r"^MOD_NAME\s*=\s*(\S+)", open("Makefile").read(), re.M)
    prefix = f"mod_{m.group(1)}_" if m else ""
    zips = [f for f in os.listdir(".") if f.startswith(prefix) and f.endswith(".zip") and "_MODIFIED" not in f
            and re.search(r"\d+\.\d+", f)]
    if not zips:
        sys.exit("No release zip found")
    zipfile = max(zips, key=ver)
    version = ".".join(str(x) for x in ver(zipfile))
    name = zipfile.removesuffix(".zip")
    print(f"Found: {zipfile}  (version {version})")

    mod_id = get_mod_id(args.url)
    files = get_files(mod_id)
    if files:
        file_id = files[0]["id"]
        if version in [v["version"] for v in get_versions(file_id)]:
            sys.exit(f"Version {version} is already on NexusMods, skipping")

    description = args.description or input("File description: ").strip()

    size = os.path.getsize(zipfile)
    print(f"Uploading ({size} bytes)...")
    up = api("POST", "/uploads", json={"filename": zipfile, "size_bytes": size})["data"]

    with open(zipfile, "rb") as f:
        requests.put(up["presigned_url"], data=f, headers={
            "Content-Type": "application/octet-stream",
            "Content-Disposition": f'attachment; filename="{zipfile}"',
        }).raise_for_status()

    print("Finalising...")
    requests.post(f"{BASE}/uploads/{up['id']}/finalise", headers=HEADERS).raise_for_status()

    for _ in range(30):
        time.sleep(2)
        if api("GET", f"/uploads/{up['id']}")["data"]["state"] == "available":
            break
    else:
        sys.exit("Timed out waiting for upload to become available")

    body = {"upload_id": up["id"], "name": name, "version": version,
            "file_category": "main", "description": description, "update_mod_version": True}
    if files:
        api("POST", f"/mod-files/{file_id}/versions", json=body)
    else:
        api("POST", "/mod-files", json=body | {"mod_id": mod_id})
    print("Done!")

    if args.changelog:
        post_changelog(mod_id, version, args.changelog)


CDP_PORT = 9222  # yandex-browser.desktop passes --remote-debugging-port


class Browser:
    """Minimal DevTools client over a raw websocket — a free download needs a logged-in session."""

    def __init__(self, port=CDP_PORT, site=None):
        try:
            browser = requests.get(f"http://127.0.0.1:{port}/json/version", timeout=5).json()
            tabs = requests.get(f"http://127.0.0.1:{port}/json/list", timeout=5).json()
        except requests.ConnectionError:
            sys.exit(f"No browser on port {port} — start it with --remote-debugging-port={port}")
        if site:  # the site's own open tab, for the session state only it holds
            tab = next((t for t in tabs if t["type"] == "page" and site in t["url"]), None)
            if not tab:
                sys.exit(f"No open {site} tab")
            return self._connect(tab["webSocketDebuggerUrl"])
        # A tab of our own in the background: the user's tabs and focus stay untouched
        self._connect(browser["webSocketDebuggerUrl"])
        self.target = self.call("Target.createTarget", url="about:blank", background=True)["targetId"]
        self.sock.close()
        atexit.register(lambda: requests.get(f"http://127.0.0.1:{port}/json/close/{self.target}", timeout=5))
        self._connect(f"ws://127.0.0.1:{port}/devtools/page/{self.target}")

    def _connect(self, url):
        ws = urlparse(url)
        self.sock = socket.create_connection((ws.hostname, ws.port), timeout=120)
        self.io = self.sock.makefile("rb")
        self.sock.sendall(
            f"GET {ws.path} HTTP/1.1\r\nHost: {ws.netloc}\r\nUpgrade: websocket\r\n"
            f"Connection: Upgrade\r\nSec-WebSocket-Version: 13\r\n"
            f"Sec-WebSocket-Key: {base64.b64encode(os.urandom(16)).decode()}\r\n\r\n".encode())
        if b"101" not in self.io.readline():
            sys.exit("Browser refused the DevTools websocket")
        while self.io.readline().strip():
            pass
        self.msg_id = 0

    def _send(self, text):
        payload, mask = text.encode(), os.urandom(4)
        n = len(payload)
        if n < 126:
            head = bytes([0x81, 0x80 | n])
        elif n < 65536:
            head = bytes([0x81, 0xfe]) + struct.pack(">H", n)
        else:
            head = bytes([0x81, 0xff]) + struct.pack(">Q", n)
        self.sock.sendall(head + mask + bytes(c ^ mask[i % 4] for i, c in enumerate(payload)))

    def _recv(self):
        buf = b""
        while True:
            head = self.io.read(2)
            fin, opcode, n = head[0] & 0x80, head[0] & 0x0f, head[1] & 0x7f
            if n == 126:
                n = struct.unpack(">H", self.io.read(2))[0]
            elif n == 127:
                n = struct.unpack(">Q", self.io.read(8))[0]
            buf += self.io.read(n)
            if opcode == 0x8:
                sys.exit("Browser closed the DevTools connection")
            if fin:
                return json.loads(buf)

    def call(self, method, **params):
        self.msg_id += 1
        self._send(json.dumps({"id": self.msg_id, "method": method, "params": params}))
        while (msg := self._recv()).get("id") != self.msg_id:  # skip events
            pass
        if "error" in msg:
            sys.exit(f"{method}: {msg['error']['message']}")
        return msg["result"]

    def js(self, expr):
        self.call("Page.setWebLifecycleState", state="active")  # the browser freezes background tabs, js hangs there
        r = self.call("Runtime.evaluate", expression=expr, awaitPromise=True, returnByValue=True)
        if "exceptionDetails" in r:
            sys.exit("JS: " + r["exceptionDetails"]["exception"].get("description", expr))
        return r["result"].get("value")

    def goto(self, url):
        self.call("Page.navigate", url=url)
        for _ in range(60):
            time.sleep(1)
            if self.js("document.readyState") == "complete" and self.js("location.href") == url:
                return
        sys.exit(f"Timed out loading {url}")


def download_mod(mod, port, to=None, version=None, file_id=None):
    """Fetch the latest main file, or the given version or file, return (dir, mod_id, saved name)."""
    data_dir = to or ENV_DICT["DATA_DIR"].replace("\\", "")
    mod_id = split_url(mod)[1]  # site id, not the v3 one
    game_id = api1(f"/games/{GAME}.json")["id"]
    files = api1(f"/games/{GAME}/mods/{mod_id}/files.json")["files"]
    if file_id:  # declared versions are unreliable, so a caller may pick the file itself
        files = [f for f in files if f["file_id"] == file_id]
        if not files:
            sys.exit(f"Mod {mod_id} has no file {file_id}")
    elif version:  # an old version, to diff a repack against
        known = sorted({f["version"] for f in files}, key=ver)
        files = [f for f in files if f["version"] == version]
        if not files:
            sys.exit(f"Mod {mod_id} has no version {version}, only: {', '.join(known)}")
    else:
        files = [f for f in files if f["category_name"] == "MAIN"]
    if not files:
        sys.exit(f"Mod {mod_id} has no main file")
    file = max(files, key=lambda f: f["uploaded_timestamp"])
    print(f"File: {file['name']} {file['version']} (id {file['file_id']})")

    browser = Browser(port)
    # a fresh load also wakes a tab the browser froze in the background, where fetch never settles
    browser.goto(f"https://www.nexusmods.com/{GAME}/mods/{mod_id}")
    # the site hands free users a signed CDN link only from a logged-in page
    link = lambda fid: browser.js("""fetch("/Core/Libs/Common/Managers/Downloads?GenerateDownloadUrl",
        {method: "POST", credentials: "include",
         headers: {"Content-Type": "application/x-www-form-urlencoded",
                   "X-Requested-With": "XMLHttpRequest"},
         body: "fid=%s&game_id=%s"}).then(r => r.json()).then(d => d.url)""" % (fid, game_id))
    url = link(file["file_id"])
    if not url:
        # a removed file and a logged-out session get the same empty answer, a file the page offers tells them apart
        main = [f for f in api1(f"/games/{GAME}/mods/{mod_id}/files.json")["files"] if f["category_name"] == "MAIN"]
        if main and main[0]["file_id"] != file["file_id"] and link(main[0]["file_id"]):
            sys.exit(f"File {file['file_id']} is unavailable on the site")
        sys.exit("Site returned no download url — logged out, or the endpoint changed")

    name = file["file_name"]  # the CDN path is a bare uuid on some mirrors
    path = os.path.join(data_dir, name)
    print(f"Downloading {name}...")
    r = requests.get(url, stream=True)
    r.raise_for_status()
    with open(path, "wb") as f:
        for chunk in r.iter_content(1 << 16):
            f.write(chunk)
    print(f"Saved to {path}")
    return data_dir, mod_id, name


def cmd_download(args):
    download_mod(args.mod, args.port, args.to, args.version, args.file_id)


def cmd_update(args):
    data_dir, mod_id, name = download_mod(args.mod, args.port)
    old_dir = os.path.join(data_dir, "_old")  # the game only loads zips at the top level
    for old in sorted(os.listdir(data_dir)):
        parsed = parse_zip_name(old)
        prefix = max((p for p in NEXUS_IDS if old.startswith(p)), key=len, default=None)
        if old != name and old.endswith(".zip") \
                and ((parsed and parsed[1] == mod_id) or NEXUS_IDS.get(prefix) == mod_id):
            os.makedirs(old_dir, exist_ok=True)
            os.replace(os.path.join(data_dir, old), os.path.join(old_dir, old))
            print(f"Moved {old} to {old_dir}")


parser = argparse.ArgumentParser()
sub = parser.add_subparsers(dest="cmd", required=True)

p = sub.add_parser("upload", help="upload latest release zip as a new version")
p.add_argument("url", nargs="?", help="mod page url or id")
p.add_argument("-d", "--description", default=None)
p.add_argument("-c", "--changelog", default=None, help="changelog text or file")
p.set_defaults(func=cmd_upload)

p = sub.add_parser("info", help="show mod info")
p.add_argument("url", nargs="?", help="mod page url or id")
p.set_defaults(func=cmd_info)

p = sub.add_parser("files", help="list mod files")
p.add_argument("url", nargs="?", help="mod page url or id")
p.set_defaults(func=cmd_files)

p = sub.add_parser("versions", help="list file versions")
p.add_argument("url", nargs="?", help="mod page url or id")
p.set_defaults(func=cmd_versions)

p = sub.add_parser("check-updates", help="check installed mods in DATA_DIR for updates")
p.add_argument("--local", action="store_true", help="only local checks, skip NexusMods")
p.set_defaults(func=cmd_check_updates)

for cmd, func, what in [("download", cmd_download, "download latest main file into DATA_DIR"),
                        ("update", cmd_update, "download it and drop the version it replaces")]:
    p = sub.add_parser(cmd, help=f"{what}, via a logged-in browser")
    p.add_argument("mod", help="mod page url or id — own mods are built locally, not downloaded")
    p.add_argument("--port", type=int, default=CDP_PORT, help="DevTools port of the running browser")
    if cmd == "download":
        p.add_argument("--to", help="save here instead of DATA_DIR")
        p.add_argument("--version", help="grab this version instead of the latest main")
        p.add_argument("--file-id", type=int, help="grab this file instead of the latest main")
    p.set_defaults(func=func)

p = sub.add_parser("describe", help="set the mod page description from README.md")
p.add_argument("url", nargs="?", help="mod page url or id")
p.add_argument("-n", "--dry-run", action="store_true", help="only print the BBCode")
p.set_defaults(func=cmd_describe)

p = sub.add_parser("add-changelog", help="add a changelog entry")
p.add_argument("version")
p.add_argument("text", help="changelog text or file")
p.add_argument("url", nargs="?", help="mod page url or id")
p.set_defaults(func=cmd_changelog)

if __name__ == "__main__":
    args = parser.parse_args()
    args.func(args)
