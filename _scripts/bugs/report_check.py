#!/usr/bin/env python3
"""Check report.html in the browser over CDP (localhost:9222): report_check.py FILE [--shots DIR] [--note-test].
At 1100 and 400 px, ru and ?lang=en: JS errors, horizontal scroll, Cyrillic in en, the notes found by id.
--note-test writes a test note under bbreport-notes, reloads, checks it shows, removes only that entry."""
import asyncio, base64, json, sys, urllib.request
import websockets

FILE = sys.argv[1]
SHOTS = sys.argv[sys.argv.index("--shots") + 1] if "--shots" in sys.argv else None
TEST_ID = "N1"


async def new_tab():
    """A background tab (Target.createTarget), so the user's browser keeps its focus."""
    ver = json.load(urllib.request.urlopen("http://127.0.0.1:9222/json/version"))
    async with websockets.connect(ver["webSocketDebuggerUrl"]) as b:
        await b.send(json.dumps({"id": 1, "method": "Target.createTarget", "params": {"url": "about:blank", "background": True}}))
        while (r := json.loads(await b.recv())).get("id") != 1:
            pass
    tid = r["result"]["targetId"]
    return {"id": tid, "webSocketDebuggerUrl": f"ws://127.0.0.1:9222/devtools/page/{tid}"}


async def main():
    tab = await new_tab()
    try:
        async with websockets.connect(tab["webSocketDebuggerUrl"], max_size=None) as ws:
            n = 0
            errors = []

            async def call(method, **params):
                nonlocal n
                n += 1
                my = n
                await ws.send(json.dumps({"id": my, "method": method, "params": params}))
                while True:
                    msg = json.loads(await ws.recv())
                    if msg.get("method") == "Runtime.exceptionThrown":
                        errors.append(msg["params"]["exceptionDetails"].get("exception", {}).get("description"))
                    elif msg.get("method") == "Runtime.consoleAPICalled" and msg["params"]["type"] == "error":
                        errors.append(str(msg["params"]["args"]))
                    elif msg.get("method") == "Log.entryAdded" and msg["params"]["entry"]["level"] == "error":
                        e = msg["params"]["entry"]
                        if "fonts.g" not in e.get("url", ""):
                            errors.append(e["text"] + " " + e.get("url", ""))
                    if msg.get("id") == my:
                        return msg

            async def ev(expr):
                r = await call("Runtime.evaluate", expression=expr, returnByValue=True, awaitPromise=True)
                return r["result"].get("result", {}).get("value")

            await call("Runtime.enable")
            await call("Log.enable")
            await call("Page.enable")
            out = {}
            for width in (1100, 400):
                await call("Emulation.setDeviceMetricsOverride", width=width, height=900, deviceScaleFactor=1,
                           mobile=width < 500)
                for lang in ("ru", "en"):
                    errors.clear()
                    url = "file://" + FILE + ("?lang=en" if lang == "en" else "")
                    await call("Page.navigate", url=url)
                    await asyncio.sleep(1.5)
                    await ev("document.querySelectorAll('details').forEach(d => d.open = true)")
                    await asyncio.sleep(0.3)
                    r = await ev("""(() => {
                      const body = document.body.innerText;
                      const cyr = lang === 'en' ? [...new Set((body.match(/[^\\n]*[А-Яа-яЁё][^\\n]*/g) || []).map(s => s.slice(0, 80)))].slice(0, 8) : [];
                      const wide = [...document.querySelectorAll('.wrap *')].filter(e => e.getBoundingClientRect().right > innerWidth + 1
                        && !e.closest('.scroll') && !e.closest('pre')).slice(0, 5).map(e => e.tagName + '.' + e.className + ' ' + (e.textContent||'').slice(0, 40));
                      return {lang, scrollW: document.documentElement.scrollWidth, innerW: innerWidth, cyr, wide,
                        notes: [...document.querySelectorAll('.note textarea')].filter(t => t.value.trim()).map(t => t.dataset.id),
                        noteIds: [...new Set([...document.querySelectorAll('.note textarea')].map(t => t.dataset.id))].length};
                    })()""")
                    if SHOTS:
                        await ev("document.querySelectorAll('details').forEach(d => d.open = false)")
                        shot = await call("Page.captureScreenshot", captureBeyondViewport=False)
                        open(f"{SHOTS}/report_{width}_{lang}.png", "wb").write(base64.b64decode(shot["result"]["data"]))
                    r["errors"] = list(errors)
                    out[f"{width} {lang}"] = r
            if "--note-test" in sys.argv:
                await call("Page.navigate", url="file://" + FILE)
                await asyncio.sleep(1.5)
                before = await ev("localStorage.getItem('bbreport-notes')")
                await ev(f"""(() => {{ const n = JSON.parse(localStorage.getItem('bbreport-notes') || '{{}}');
                    if (n['Nicknames #1']) throw 'exists'; n['Nicknames #1'] = {{text: 'agent test note', ts: Date.now()}}; localStorage.setItem('bbreport-notes', JSON.stringify(n)); }})()""")
                await call("Page.reload")
                await asyncio.sleep(1.5)
                shown = await ev("[...document.querySelectorAll('.note textarea')].filter(t => t.value.trim()).map(t => t.dataset.id)")
                copy = await ev("document.getElementById('notes-copy').textContent")
                await ev("""(() => { const n = JSON.parse(localStorage.getItem('bbreport-notes')); delete n['Nicknames #1'];
                    localStorage.setItem('bbreport-notes', JSON.stringify(n)); })()""")
                after = await ev("localStorage.getItem('bbreport-notes')")
                out["notes"] = {"shown": shown, "copy": copy, "restored": json.loads(after) == json.loads(before or "{}"),
                                "count": len(json.loads(after))}
            print(json.dumps(out, ensure_ascii=False, indent=1))
    finally:
        urllib.request.urlopen(f"http://127.0.0.1:9222/json/close/{tab['id']}")


asyncio.run(main())
