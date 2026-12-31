"""mkgrow.py OUT FROM TO [ROLE...] — a tale of each company, its men grown by Vibe's cards"""
import os, sys
B = os.path.dirname(os.path.abspath(__file__)); out, a, b, *only = sys.argv[1:]
MEN = [("shield", 1), ("twohand", 2), ("shield", 3), ("dodge", 4), ("twohand", 5), ("nimble", 6), ("nimble", 7),
    ("shield", 8), ("back", 11), ("back", 12), ("back", 13), ("back", 15), ("bow", 14), ("bow", 16),
    ("xbow", 17), ("thrower", 10)]
mods = " ".join(f"{i}@{B}/mods/{d}" for i, d in [("mod_vibe", "vibe"), ("mod_random_perk", "random_perk"),
    ("stdlib", "stdlib")])
os.makedirs(out, exist_ok=True)
for c in range(int(a), int(b)):
    s = f"// mode: campaign seed=bbtest-battle fresh=1\n// mods: {mods} mod_reforged==0.10.0 mod_reforged_assets==0.1.5\n"
    s += f"// needs: ui\n// include: {B}/grow.nut\n"
    for r, p in MEN:
        if only and r not in only: continue
        s += f'test("{r} {p} of {c}", function (t) {{ ::Grow.Company = {c}; return ::Grow.man(t, "{r}", {p}); }});\n'
    open(f"{out}/tale_grow{c}.nut", "w").write(s)
