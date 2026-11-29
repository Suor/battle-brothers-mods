#!/usr/bin/env python3
"""Checks the notes' reply states in report.html over CDP; screenshots to OUTDIR. Restores bbreport-read."""
import asyncio, base64, json, sys, urllib.request
import websockets

f, outdir = sys.argv[1], sys.argv[2]
FF = "document.querySelector('.mod:nth-of-type(2)') && [...document.querySelectorAll('article.mod')].find(a => a.querySelector('h3').textContent === 'Fun Facts')"
STATE = """JSON.stringify({legend: document.getElementById('notes-legend').textContent, copy: document.getElementById('notes-copy').textContent,
 states: [...document.querySelectorAll('details[data-note]')].reduce((a, d) => (a[d.dataset.note] = (a[d.dataset.note] || 0) + 1, a), {}),
 kb2: document.querySelector('.note[data-id="Fun Facts #2"] .reply')?.dataset.state,
 kb3: document.querySelector('.note[data-id="Fun Facts #3"] .note-extra')?.textContent.slice(0, 80),
 read: localStorage.getItem('bbreport-read'), notesLen: Object.keys(JSON.parse(localStorage.getItem('bbreport-notes'))).length})"""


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
    errors = []
    try:
        async with websockets.connect(tab["webSocketDebuggerUrl"], max_size=None) as ws:
            i = 0

            async def call(m, **p):
                nonlocal i
                i += 1
                my = i
                await ws.send(json.dumps({"id": my, "method": m, "params": p}))
                while True:
                    r = json.loads(await ws.recv())
                    if r.get("method") == "Runtime.exceptionThrown":
                        errors.append(r["params"]["exceptionDetails"].get("exception", {}).get("description") or r["params"]["exceptionDetails"]["text"])
                    if r.get("method") == "Runtime.consoleAPICalled" and r["params"]["type"] == "error":
                        errors.append(str(r["params"]["args"]))
                    if r.get("id") == my:
                        return r

            async def ev(expr):
                r = await call("Runtime.evaluate", expression=expr, returnByValue=True)
                return r["result"]["result"].get("value")

            async def shot(name, width, dark=False, expr=""):
                await call("Emulation.setDeviceMetricsOverride", width=width, height=1100, deviceScaleFactor=1, mobile=width < 500)
                await call("Emulation.setEmulatedMedia", features=[{"name": "prefers-color-scheme", "value": "dark" if dark else "light"}])
                if expr:
                    await ev(expr)
                await asyncio.sleep(0.4)
                s = await call("Page.captureScreenshot")
                open(f"{outdir}/{name}.png", "wb").write(base64.b64decode(s["result"]["data"]))

            async def nav(lang):
                await call("Page.navigate", url="file://" + f + ("?lang=en" if lang == "en" else ""))
                await asyncio.sleep(1.5)

            await call("Page.enable")
            await call("Runtime.enable")
            await call("Emulation.setDeviceMetricsOverride", width=1000, height=1100, deviceScaleFactor=1, mobile=False)
            await nav("ru")
            backup_read = await ev("localStorage.getItem('bbreport-read')")
            print("backup read:", backup_read)
            print("ru fresh:", await ev(STATE))
            open_ff = f"(() => {{ const a = {FF}; for (const d of a.querySelectorAll('details')) d.open = /KB[2-4]/.test(d.querySelector('summary b')?.textContent || ''); a.scrollIntoView(); }})()"
            await shot("ru_unread", 1000, expr=open_ff)
            await ev("document.querySelector('.note[data-id=\"Fun Facts #2\"] .reply-head button').click()")
            # a note edited after its reply, in memory only: storage isn't written
            await ev("notes['Fun Facts #3'] = {...notes['Fun Facts #3'], ts: REPLIES['Fun Facts #3'].re + 1}; notesLang()")
            print("ru after read + edited:", await ev(STATE))
            await shot("ru_states", 1000, expr=open_ff + "; document.querySelector('.note[data-id=\"Fun Facts #2\"]').scrollIntoView({block: 'center'})")
            await shot("ru_states_dark", 1000, dark=True)
            await shot("ru_header_phone", 390, expr="scrollTo(0, 0)")
            await shot("ru_entry_phone", 390, dark=True, expr=open_ff + "; document.querySelector('.note[data-id=\"Fun Facts #4\"]').scrollIntoView({block: 'center'})")
            await nav("en")
            print("en (read kept, edit gone):", await ev(STATE))
            await shot("en_states", 1000, expr=open_ff + "; document.querySelector('.note[data-id=\"Fun Facts #2\"]').scrollIntoView({block: 'center'})")
            await shot("en_header", 1000, expr="scrollTo(0, 0)")
            # back to unread: the button toggles, then restore exactly
            await ev("document.querySelector('.note[data-id=\"Fun Facts #2\"] .reply-head button').click()")
            print("en after unread:", await ev(STATE))
            if backup_read is None:
                await ev("localStorage.removeItem('bbreport-read')")
            else:
                await ev(f"localStorage.setItem('bbreport-read', {json.dumps(backup_read)})")
            print("restored read:", await ev("localStorage.getItem('bbreport-read')"))
            print("notes:", await ev("localStorage.getItem('bbreport-notes')"))
    finally:
        urllib.request.urlopen(f"http://127.0.0.1:9222/json/close/{tab['id']}")
    print("errors:", errors)


asyncio.run(main())
