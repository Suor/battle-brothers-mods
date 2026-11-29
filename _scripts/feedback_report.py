#!/usr/bin/env python3
"""From _data/feedback/items/*.jsonl: the suggestions report _data/feedback/report.html, and the open bugs not yet
in bugs/report.html as a table inside its Known bugs.

Ids are stable: given once, <mod prefix>-S<n> for suggestions, -B<n> for bugs, and kept in the items files.
The page's style and scripts (language, notes) are taken from bugs/report.html.
"""
import glob, json, os, re
from html import escape

HERE = os.path.dirname(os.path.abspath(__file__))
DATA = os.path.join(HERE, "../_data/feedback")
BUGS_REPORT = os.path.join(HERE, "bugs/report.html")
GUILDS = {"1006908336991645757": "Reforged", "547043336465154049": "Legends", "965324395851694140": "BB Modding"}
PREFIX = {
    "Autopilot New": "AP", "Camps and Artifacts (Reworked)": "CA", "Standout Enemies": "SE", "Fun Facts": "FF",
    "More Backgrounds and Events (Updated)": "MBE", "Retinue Promotions": "RU", "Bro Studio": "BS",
    "Hackflow's Permanent Injuries": "PI", "Proper Necromancer": "NE", "Rosetta Translations Framework": "RO",
    "Useful Things": "UT", "Starting Perks by Background (Updated)": "SP", "Bro Renamer": "BR",
    "Accessory Companions (fixed by hackflow)": "AC", "Fix Custom Backgrounds": "FCB", "Hackflow's Perks": "HP",
    "Immortal Warriors": "IW", "Better Beast Loot": "BL", "Elite Few - Master Bros (Updated)": "EF",
    "Events and Ambitions Delayed Fix": "ED", "The Anatomist: BB Log Check": "AN", "Challenges": "CH",
    "Nicknames for Everyone": "NN", "Proper Druid": "DR", "stdlib": "STD", "Veteran Attrs and Perks": "VAP",
    "Cook and Blacksmith Fix": "CB", "Cheap Meat": "CM", "More Blood (Compatible)": "MB",
}


def load_items():
    """All items, ids given to the new ones and written back."""
    files = {f: [json.loads(l) for l in open(f) if l.strip()] for f in sorted(glob.glob(f"{DATA}/items/*.jsonl"))}
    items = [it for rows in files.values() for it in rows]
    last = {}
    for it in items:
        if m := re.fullmatch(r"(.+?)(\d+)", it.get("id", "")):
            last[m[1]] = max(last.get(m[1], 0), int(m[2]))
    for it in items:
        if "id" not in it:
            base = f"{PREFIX[it['mod']]}-{'S' if it['kind'] == 'suggestion' else 'B'}"
            last[base] = last.get(base, 0) + 1
            it["id"] = f"{base}{last[base]}"
    for f, rows in files.items():
        with open(f, "w") as out:
            out.writelines(json.dumps({"id": r["id"], **r}, ensure_ascii=False) + "\n" for r in rows)
    return items


def bi(tag, ru, en, attrs=""):
    """A bilingual element: Russian shown, English in data-en."""
    return f'<{tag}{attrs} data-en="{escape(en)}">{ru}</{tag}>'


def source(s):
    m = re.search(r"discord\.com/channels/(\d+)/", s["url"])
    where = f"Discord {GUILDS.get(m.group(1), '')}".strip() if m else "Nexus"
    return f'<a href="{escape(s["url"])}">{where} {s.get("date", "")}</a>'


def entry(it, eid=True):
    ru = lambda k: escape(it.get(k + "_ru") or it.get(k) or "")
    en = lambda k: escape(it.get(k) or "")
    links = " · ".join(source(s) for s in it["sources"])
    parts = [
        bi("p", f"<b>{ru('title')}.</b> {ru('details')}", f"<b>{en('title')}.</b> {en('details')}"),
        bi("p", f"<b>Отчёт.</b> {links}", f"<b>Report.</b> {links}"),
    ]
    if it.get("quote"):
        q = f"<q>{escape(it['quote'])}</q>"
        parts.append(bi("p", f"<b>Цитата.</b> {q}", f"<b>Quote.</b> {q}"))
    for shot in it.get("shots", []):
        img = f'<br><img src="{escape(shot)}" alt="" style="max-width:100%">'
        parts.append(bi("p", f"<b>Снимок.</b>{img}", f"<b>Screenshot.</b>{img}"))
    if it.get("status_note"):
        unrel = (("<i>не закоммичено.</i> ", "<i>uncommitted.</i> ") if it.get("uncommitted") else
                 ("<i>не выпущено.</i> ", "<i>unreleased.</i> ") if it.get("unreleased") else ("", ""))
        parts.append(bi("p", f"<b>Статус.</b> {unrel[0]}{ru('status_note')}", f"<b>Status.</b> {unrel[1]}{en('status_note')}"))
    head = f' id="{it["id"]}"><b class="eid">{it["id"]}</b>' if eid else ">"
    return f'<div class="entry"{head}{"".join(parts)}</div>'


def cell(items):
    if not items:
        return "<td></td>"
    def summary(k):
        titles = [it.get(k) or it["title"] for it in items[:2]]
        rest = len(items) - len(titles)
        more = (f"; и ещё {rest}" if k.endswith("_ru") else f"; and {rest} more") if rest else ""
        return escape("; ".join(titles)) + more
    entries = "".join(entry(it) for it in items)
    return f'<td><details>{bi("summary", summary("title_ru"), summary("title"))}<div class="more">{entries}</div></details></td>'


def rows(items, columns):
    by_mod = {}
    for it in items:
        by_mod.setdefault(it["mod"], []).append(it)
    out = []
    for mod, its in sorted(by_mod.items(), key=lambda kv: -sum(i["status"] == "open" for i in kv[1])):
        col = lambda st: [i for i in its if (i["status"] if i["status"] in ("open", "fixed") else "declined") == st]
        out.append(f"      <tr><td>{escape(mod)}</td>{''.join(cell(col(st)) for st, _, _ in columns)}</tr>")
    return "\n".join(out)


def table(items, columns):
    head = "".join(bi("th", ru, en) for _, ru, en in columns)
    return f"""<div class="scroll"><table>
    <thead><tr>{bi("th", "Мод", "Mod")}{head}</tr></thead>
    <tbody>
{rows(items, columns)}
    </tbody>
  </table></div>"""


STATUS = {"open": ("st-open", "открыто", "open"), "progress": ("st-prog", "в работе", "in progress"),
          "watching": ("st-watch", "наблюдаем", "watching"),
          "postponed": ("st-nab", "отложено", "postponed"),
          "fixed": ("st-fixed", "выпущено", "released"),
          "unclear": ("st-inv", "неясно", "unclear"), "declined": ("st-nab", "отклонено", "declined"),
          "not_ours": ("st-nab", "не наше", "not ours")}


def card(mod, items):
    items = sorted(items, key=lambda i: list(STATUS).index(i["status"]))
    lis = []
    for it in items:
        cls, ru, en = STATUS[it["status"]]
        # A fix's stage: shipped, committed (unreleased) or only coded (uncommitted)
        if it["status"] == "fixed" and it.get("uncommitted"):
            cls, ru, en = cls + " st-coded", "сделано, не закоммичено", "done, uncommitted"
        elif it.get("unreleased"):
            cls, ru, en = cls + " st-unrel", "сделано", "done"
        last = max(s.get("date", "") for s in it["sources"])
        why = lambda word: f'<div class="why">{last} · {word}: {len(it["sources"])}</div>'
        summary = bi("div", f'<span class="chip {cls}">{ru}</span> {escape(it.get("title_ru") or it["title"])}{why("источников")}',
                     f'<span class="chip {cls}">{en}</span> {escape(it["title"])}{why("sources")}')
        lis.append(f'        <li id="{it["id"]}"><details><summary><b>{it["id"]}</b>{summary}</summary>'
                   f'<div class="more">{entry(it, eid=False)}</div></details></li>')
    return f"""    <article class="mod">
      <header><div class="head"><h3>{escape(mod)}</h3><span class="move">{bi("button", "↑", "↑", ' data-move="first" title="В начало" data-en-title="To the top"')}{bi("button", "↓", "↓", ' data-move="last" title="В конец" data-en-title="To the bottom"')}</span></div>
        <div class="meta"></div>
        <div class="bar"></div></header>
      <ul class="bugs">
{chr(10).join(lis)}
      </ul>
    </article>"""


def cards(items):
    by_mod = {}
    for it in items:
        by_mod.setdefault(it["mod"], []).append(it)
    order = sorted(by_mod.items(), key=lambda kv: (-sum(i["status"] == "open" for i in kv[1]), -len(kv[1])))
    return '<div class="modgrid">\n' + "\n".join(card(m, its) for m, its in order) + "\n  </div>"


def patch_notes(js):
    """The notes script of the bugs report, plus images in replies."""
    def sub(old, new):
        assert js.count(old) == 1, f"notes script changed: {old}"
        return js.replace(old, new)
    # ![alt](path): path relative to the report, served under <site>/f/; built via DOM, as the server rewrites
    # every literal src attribute of the page
    js += """
// Alt+↑ collapses all, as the header's «свернуть все»
document.addEventListener('keydown', e => {
  if (e.altKey && e.key === 'ArrowUp' && !e.ctrlKey && !e.metaKey && !e.shiftKey) {
    e.preventDefault();
    for (const d of document.querySelectorAll('details[open]')) d.open = false;
  }
});
"""
    js = sub("const fmt = t => esc(t).replace(", r"""const img = (alt, u) => {
  const i = document.createElement('img');
  i.setAttribute('src', /^(\/|[a-z][\w+.-]*:)/i.test(u) || !API ? u : API.replace(/\/api$/, '/f/') + u);
  i.alt = alt; i.style.cssText = 'display:block;max-width:100%;margin:6px 0';
  return i.outerHTML;
};
// Lines starting with "1)", "1." or "-" become a list, "|"-rows a table (a |---| row skipped);
// other lines keep their breaks (pre-line)
const lists = h => {
  let out = '', kind = null, plain = false;
  for (const line of h.split('\n')) {
    const m = line.match(/^\s*(?:(\d+)[.)]|[-•])\s+(.*)$/), row = /^\s*\|/.test(line);
    const k = row ? 'table' : m ? (m[1] ? 'ol' : 'ul') : null;
    if (kind && k !== kind) out += `</${kind}>`;
    if (row) {
      if (k !== kind) out += '<table>';
      if (!/^[\s|:-]+$/.test(line))
        out += '<tr>' + line.trim().replace(/^\||\|$/g, '').split('|').map(c => `<td>${c.trim()}</td>`).join('') + '</tr>';
    } else if (k) {
      if (k !== kind) out += k === 'ol' ? `<ol start="${m[1]}">` : '<ul>';
      out += `<li>${m[2]}</li>`;
    } else out += (plain ? '\n' : '') + line;
    plain = !k; kind = k;
  }
  return kind ? out + `</${kind}>` : out;
};
const fmt = t => lists(esc(t)).replace(/!\[([^\]]*)\]\(([^)\s]+)\)/g, (m, alt, u) => img(alt, u)).replace(""")
    return js


def suggestions_page(items, bugs_html):
    style = re.search(r"<style>.*?</style>", bugs_html, re.S)[0]
    fonts = re.search(r'<link rel="stylesheet"[^>]*>', bugs_html)[0]
    scripts = re.findall(r"<script>\n(.*?)</script>", bugs_html, re.S)
    lang_js = next(s for s in scripts if s.startswith("let lang"))
    notes_js = patch_notes(next(s for s in scripts if "THREAD_KEY" in s))
    lang_js = lang_js.replace("'Mod field trials' : 'Полевые испытания модов'", "'Mod suggestions' : 'Предложения по модам'")
    n_open = sum(i["status"] == "open" for i in items)
    return f"""<!doctype html>
<html lang="ru">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title data-en="Mod suggestions">Предложения по модам</title>
{fonts}
{style}
<style>
.wrap {{ max-width: 1680px; }}
.bugs li {{ grid-template-columns: 4.4rem 1fr; }}
.bugs summary {{ grid-template-columns: 4.4rem 1fr auto; }}
.msg-text ol, .msg-text ul {{ margin: 4px 0; padding-left: 1.4em; white-space: normal; }}
.msg-text li {{ display: list-item; font-size: inherit; }}
.msg-text table {{ white-space: normal; margin: 4px 0; font-size: inherit; }}
.msg-text td {{ padding: 2px 10px 2px 0; border-bottom: 1px solid var(--rule); overflow-wrap: normal; }}
</style>
</head>
<body>
<div class="wrap">

<header style="display:grid;gap:12px">
  <div class="eyebrow"><div class="seg lang" id="lang"><button data-lang="en">en</button><button data-lang="ru">ru</button></div><div class="seg lang" id="expand"><button data-open="1" data-en="expand all">раскрыть все</button><button data-open="" data-en="collapse all">свернуть все</button></div><div class="seg lang" id="notes-bar"><button id="notes-copy"></button><span id="notes-legend"></span></div><span data-en="hackflow mods · Nexus + Discord">Моды hackflow · Nexus + Discord</span></div>
  {bi("h1", "Предложения по модам", "Mod suggestions")}
  {bi("p", f"Пожелания игроков по всем модам: вкладки Bugs и Posts на Nexus и треды модов в Discord за всё время, каждое сверено с CHANGELOG и ответами автора. Всего {len(items)}, открытых {n_open}.",
      f"Players' requests for all mods: Nexus Bugs and Posts tabs and the mods' Discord threads, all time, each checked against CHANGELOG and the author's replies. {len(items)} in all, {n_open} open.", ' class="lede"')}
</header>

<section id="suggestions">
  {cards(items)}
</section>

</div>
<script>
const tr = (ru, en) => lang === 'en' ? en : ru;
const esc = t => t.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/"/g, '&quot;');
function renderCoverage() {{}}
</script>
<script>
// The ↑/↓ of a card moves it first/last; the order is kept on the server (per viewer in a file:// page),
// mods it doesn't know stay first.
{{
  const KEY = 'bbsugg-order', grid = document.querySelector('.modgrid');
  const API = document.querySelector('meta[name="dialog-api"]')?.content;
  const name = c => c.querySelector('h3').textContent.trim();
  const place = () => [...grid.children].forEach((c, i) => {{
    c.style.setProperty('--row', Math.floor(i / 3) + 1);
    c.style.setProperty('--col', Math.min(i % 3, 1) + 1);
  }});
  const cards = Object.fromEntries([...grid.children].map(c => [name(c), c]));
  const apply = order => {{ for (const n of order || []) if (cards[n]) grid.append(cards[n]); place(); }};
  if (API) fetch(API + '/state', {{cache: 'no-store'}}).then(r => r.json()).then(st => apply(st.prefs?.order)).catch(() => {{}});
  else try {{ apply(JSON.parse(localStorage.getItem(KEY))); }} catch (e) {{}}
  grid.addEventListener('click', e => {{
    const b = e.target.closest('.move button');
    if (!b) return;
    const c = b.closest('.mod');
    b.dataset.move === 'first' ? grid.prepend(c) : grid.append(c);
    place();
    const order = [...grid.children].map(name);
    if (API) fetch(API + '/sync', {{method: 'POST', headers: {{'Content-Type': 'application/json'}}, body: JSON.stringify({{prefs: {{order}}}})}});
    else try {{ localStorage.setItem(KEY, JSON.stringify(order)); }} catch (e) {{}}
  }});
}}
</script>
<script>
// Regenerated items show up without a reload: items and card headers present in both versions are updated in place,
// so open items and notes stay; a new or removed item still needs a reload.
{{
  let last = null;
  // The served markup of an element as the page shows it in Russian, its note box aside.
  const served = el => {{
    const c = el.cloneNode(true);
    c.querySelector(':scope > .note')?.remove();
    for (const x of [c, ...c.querySelectorAll('[data-en]')]) if (x.dataset.ru !== undefined) {{
      x.innerHTML = x.dataset.ru;
      delete x.dataset.ru;
    }}
    return c.innerHTML;
  }};
  // An element whose markup changed is rebuilt, its note box kept; a bilingual one in the current language.
  const sync = (from, to) => {{
    if (served(from) === served(to)) return;
    const box = to.querySelector(':scope > .note');
    for (const c of [...to.children]) if (c !== box) c.remove();
    for (const n of [...document.importNode(from, true).childNodes]) {{
      if (n.nodeType === 1) for (const x of [n, ...n.querySelectorAll('[data-en]')]) if (x.dataset.en !== undefined) {{
        x.dataset.ru = x.innerHTML;
        if (lang === 'en') x.innerHTML = x.dataset.en;
      }}
      to.insertBefore(n, box);
    }}
  }};
  // A reload for new page code keeps what the reader had open and where they were: the first item in view at its offset.
  const VIEW = 'bbsugg-view';
  const saveView = () => {{
    const lis = [...document.querySelectorAll('.bugs li[id]')];
    const anchor = lis.find(li => li.getBoundingClientRect().bottom > 0);
    try {{
      sessionStorage.setItem(VIEW, JSON.stringify({{open: lis.filter(li => li.querySelector('details')?.open).map(li => li.id),
                                                     anchor: anchor?.id, top: anchor?.getBoundingClientRect().top}}));
    }} catch (e) {{}}
  }};
  {{
    let v = null;
    try {{ v = JSON.parse(sessionStorage.getItem(VIEW)); sessionStorage.removeItem(VIEW); }} catch (e) {{}}
    if (v) {{
      for (const id of v.open) {{ const d = document.getElementById(id)?.querySelector('details'); if (d) d.open = true; }}
      // again once the card order from the server has moved things
      const at = () => {{ const a = v.anchor && document.getElementById(v.anchor); if (a) scrollBy(0, a.getBoundingClientRect().top - v.top); }};
      at(); setTimeout(at, 600);
    }}
  }}
  const poll = async () => {{
    try {{
      const html = await (await fetch(location.pathname, {{cache: 'no-store'}})).text();
      const page = html.replace(/<script type="application\\/json"[\\s\\S]*?<\\/script>/g, '');
      const doc = new DOMParser().parseFromString(html, 'text/html');
      // new page code cannot be synced in place, so it reloads
      const code = d => [...d.querySelectorAll('script:not([type])')].map(s => s.textContent).join('');
      if (code(doc) !== code(document)) {{ saveView(); return location.reload(); }}
      if (last !== null && page !== last) {{
        for (const li of doc.querySelectorAll('.bugs li[id]')) {{
          const old = document.getElementById(li.id);
          if (old) {{ sync(li.querySelector('summary'), old.querySelector('summary')); sync(li.querySelector('.entry'), old.querySelector('.entry')); }}
        }}
        const cards = Object.fromEntries([...document.querySelectorAll('.modgrid > .mod')].map(c => [c.querySelector('h3').textContent, c]));
        for (const c of doc.querySelectorAll('.modgrid > .mod')) {{
          const old = cards[c.querySelector('h3').textContent];
          if (!old) continue;
          sync(c.querySelector('header'), old.querySelector('header'));
        }}
      }}
      last = page;
    }} catch (e) {{}}
  }};
  if (location.protocol.startsWith('http')) {{ poll(); setInterval(poll, 10000); }}
}}
</script>
<script>
{lang_js}</script>
<script type="application/json" id="note-taken">{{}}</script>
<script type="application/json" id="note-replies">{{}}</script>
<script>
{notes_js}</script>
</body>
</html>
"""


def new_bugs_block(items):
    n = len(items)
    return f"""
<div id="known-bugs-new">
  {bi("h3", f"Новые, ещё не проверены <small>{n}</small>", f"New, not checked yet <small>{n}</small>")}
  {bi("p", "Открытые баги из полного прохода по Nexus и Discord, которых выше нет; тестами не проверялись.",
      "Open bugs from a full pass over Nexus and Discord that aren't above; not tried by tests.")}
  {table(items, [("open", "Открытые", "Open")])}
</div>
"""


def main():
    items = load_items()
    sugg = [i for i in items if i["kind"] == "suggestion"]
    html = open(BUGS_REPORT).read()
    open(f"{DATA}/report.html", "w").write(suggestions_page(sugg, html))

    new_bugs = [i for i in items if i["kind"] == "bug" and i["status"] == "open" and not i.get("known")]
    new = re.sub(r'<div id="known-bugs-new">.*?\n</div>\n', "", html, flags=re.S)
    kb = new.index('<section id="known-bugs">')
    at = new.index('  <div class="callout">', kb)
    new = new[:at] + new_bugs_block(new_bugs).lstrip("\n") + new[at:]
    if new != html:  # other sessions edit this report too: write only a real change
        open(BUGS_REPORT, "w").write(new)
    print(f"{len(sugg)} suggestions, {len(new_bugs)} new bugs")


if __name__ == "__main__":
    main()
