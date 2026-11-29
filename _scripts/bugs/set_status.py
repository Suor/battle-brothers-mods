#!/usr/bin/env python3
"""Sets a bug's status in bugs.json and report.html: set_status.py ID STATUS AFTER_RU AFTER_EN [--envs code,engine,...]

STATUS: open, coded (fixed, uncommitted), fixed (committed, unreleased), released, not-a-bug, investigated, no-repro. AFTER_*: the item's new "After the fixes." text (HTML).
For fixed, --envs (default: the envs where the bug was caught) go to regression.failed_before.
A served page picks the change up in place within seconds.
"""
import argparse, html, json, re
from pathlib import Path
from update import HERE, dump

CHIP = {"open": ("st-open", "открыт", "open"),
        "coded": ("st-fixed st-coded", "исправлен, не закоммичен", "fixed, uncommitted"), "fixed": ("st-fixed st-unrel", "исправлен", "fixed"),
        "released": ("st-fixed", "выпущен", "released"),
        "not-a-bug": ("st-nab", "не баг", "not a bug"), "investigated": ("st-inv", "изучен, не менялся", "investigated, not changed"),
        "no-repro": ("st-norepro", "не воспроизведён", "not reproduced")}

ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
ap.add_argument("id"); ap.add_argument("status", choices=CHIP); ap.add_argument("after_ru"); ap.add_argument("after_en")
ap.add_argument("--envs")
a = ap.parse_args()

cov_path, rep = HERE / "bugs.json", HERE / "report.html"
cov = json.loads(cov_path.read_text())
mod, _, short = a.id.rpartition(" ")
# Bugs left out of the coverage (see its rules) live only in the page
bug = next((b for b in cov["bugs"] if b["id"] == a.id), None)
status = "fixed" if a.status in ("released", "coded") else a.status
if bug:
    bug["status"] = status
if bug and status == "fixed" and "regression" not in bug:
    envs = a.envs.split(",") if a.envs else [e for e in ("code", "engine", "jsdom", "ui") if bug.get(e) == "caught"]
    bug["regression"] = {"failed_before": envs, "old_zip": None, "how": "the tree before the fix"}
text = dump(cov)
cov_path.write_text(text + "\n")

h = rep.read_text()
h = re.sub(r'(<script type="application/json" id="coverage-data">).*?(</script>)', lambda m: m[1] + text + m[2], h, flags=re.S)
li_id = "bug-" + (bug["mod"].replace("_", "-") if bug else mod.lower()) + "-" + (short or a.id).lower()
# A bug of the other mods' table is an entry of its row, with no chip
m = re.search(r'<li id="%s">.*?</li>' % re.escape(li_id), h, re.S) \
    or re.search(r'<div class="entry" id="%s">.*?</div>' % re.escape(li_id), h, re.S)
if not m:
    raise SystemExit(f"no <li id={li_id}> in report.html")
li = m[0]
cls, ru, en = CHIP[a.status]
li = re.sub(r'&lt;span class=&quot;chip st-[a-z -]+&quot;&gt;.*?&lt;/span&gt;',
            f'&lt;span class=&quot;chip {cls}&quot;&gt;{en}&lt;/span&gt;', li, count=1)
li = re.sub(r'<span class="chip st-[a-z -]+">.*?</span>', f'<span class="chip {cls}">{ru}</span>', li, count=1)
after = (f'<p data-en="{html.escape("<b>After the fixes.</b> " + a.after_en)}">'
         f'<b>После исправлений.</b> {a.after_ru}</p>')
li, n = re.subn(r'<p data-en="&lt;b&gt;After the fixes\..*?</p>', lambda _: after, li, count=1, flags=re.S)
if not n:
    li = li.replace('<p data-en="&lt;b&gt;Sources.', after + '<p data-en="&lt;b&gt;Sources.', 1)
rep.write_text(h[:m.start()] + li + h[m.end():])
print(f"{a.id}: {a.status}")
