#!/usr/bin/env python3
"""Dump all user feedback on hackflow's mods, Nexus Bugs and Posts tabs and own Discord mod threads, to _data/feedback/raw.

Usage: feedback.py [nexus|discord]...   (both by default; each source is rewritten whole)
Needs the CDP browser logged into Nexus and Discord.
"""
import json, os, sys, time
import requests

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "../../service/prep"))
OUT = os.path.join(HERE, "../_data/feedback/raw")
ENV = dict(l.strip().split("=", 1) for l in open(os.path.join(HERE, "../../.env")) if "=" in l)

NEXUS_UPLOADER = "97435548"  # hackflow
DISCORD_FORUMS = {"Reforged": "1036776950397677630", "Legends": "1155096015926480947", "BB Modding": "1050068376178925609"}
# Threads started by others about our mods
DISCORD_EXTRA = ["1299045289574928396"]  # More Backgrounds and Events - Compatibility Mod for Reforged


def nexus_mods():
    q = """query($id: String!) { mods(filter: {uploaderId: [{value: $id, op: EQUALS}],
           gameDomainName: [{value: "battlebrothers", op: EQUALS}]}, count: 100) { nodes { modId name } } }"""
    r = requests.post("https://api.nexusmods.com/v2/graphql", headers={"apikey": ENV["NEXUSMODS_KEY"]}, timeout=30,
                      json={"query": q, "variables": {"id": NEXUS_UPLOADER}}).json()
    return r["data"]["mods"]["nodes"]


def fetch_nexus():
    import nexus_logs_bugs as bugs, nexus_logs_posts as posts
    from nexus_logs_cdp import tab, goto
    # their crawlers append to OUT and keep only activity since SINCE: point them here, all time
    bugs.OUT = posts.OUT = OUT
    bugs.SINCE = posts.SINCE = 0
    for name in ("bugs.jsonl", "posts.jsonl"):
        open(f"{OUT}/{name}", "w").close()
    b = None
    for m in nexus_mods():
        for attempt in range(3):
            try:
                if not b:
                    b = tab()
                    goto(b, "https://www.nexusmods.com/battlebrothers/mods/675?tab=bugs")
                print(m["modId"], m["name"], "bugs", bugs.crawl(b, m["modId"]),
                      "posts", posts.crawl(b, m["modId"]), flush=True)
                break
            except Exception as e:  # the CDP tab dies now and then
                print("  retry", m["modId"], repr(e), flush=True)
                b = None
        else:
            sys.exit(f"Nexus mod {m['modId']} failed")
    # a retried mod rewrites what it got before failing
    for name in ("bugs.jsonl", "posts.jsonl"):
        rows = {(r["mod_id"], r["id"]): r for r in map(json.loads, open(f"{OUT}/{name}"))}
        with open(f"{OUT}/nexus_{name}", "w") as f:
            f.writelines(json.dumps(r, ensure_ascii=False) + "\n" for r in rows.values())
        os.remove(f"{OUT}/{name}")


def fetch_discord():
    from discord import Discord
    d = Discord()
    get_js = 'fetch("/api/v9" + %s, {headers: {authorization: window.__auth}}).then(async r => [r.status, await r.json().catch(() => null)])'

    def get(path):
        while True:
            status, body = d.js(get_js % json.dumps(path))
            if status == 429:
                time.sleep(body.get("retry_after", 5) + 1)
                continue
            if status != 200:
                sys.exit(f"GET {path}: {status} {body}")
            return body

    me = get("/users/@me")["id"]
    threads = {}
    for server, forum in DISCORD_FORUMS.items():
        offset = 0
        while True:
            r = get(f"/channels/{forum}/threads/search?author_id={me}&limit=25&offset={offset}"
                    "&sort_by=last_message_time&sort_order=desc")
            threads.update({t["id"]: (server, t) for t in r["threads"] if t["owner_id"] == me})
            offset += len(r["threads"])
            if not r["threads"] or offset >= r["total_results"]:
                break
    for tid in DISCORD_EXTRA:
        t = get(f"/channels/{tid}")
        server = next(s for s, f in DISCORD_FORUMS.items() if f == t["parent_id"])
        threads[tid] = (server, t)

    with open(f"{OUT}/discord.jsonl.tmp", "w") as f:
        for tid, (server, t) in threads.items():
            msgs, before = [], ""
            while page := get(f"/channels/{tid}/messages?limit=100" + (f"&before={before}" if before else "")):
                msgs += page
                before = page[-1]["id"]
            for m in reversed(msgs):
                f.write(json.dumps({
                    "server": server, "thread": t["name"], "thread_id": tid, "id": m["id"], "time": m["timestamp"],
                    "who": m["author"]["username"], "text": m["content"],
                    "files": [a["filename"] for a in m.get("attachments", [])],
                    "reply_to": (m.get("message_reference") or {}).get("message_id"),
                }, ensure_ascii=False) + "\n")
            print(server, t["name"], len(msgs), flush=True)
    os.replace(f"{OUT}/discord.jsonl.tmp", f"{OUT}/discord.jsonl")


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    for source in sys.argv[1:] or ["nexus", "discord"]:
        {"nexus": fetch_nexus, "discord": fetch_discord}[source]()
