"""mkstart.py tales OUT FROM TO: tales growing companies of the first weeks, each in its campaign
mkstart.py men OUT RUN_DIR...: what they logged into OUT/start_men.nut"""
import json, re, sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
PINS = HERE.parents[2] / "mods/_sim/_work"
COLUMNS = ["role", "place", "level", "bg", "stats", "traits", "perks", "stars", "rows",
           "groups", "items"]


def tales(out, a, b):
    out = Path(out)
    out.mkdir(parents=True, exist_ok=True)
    pins = json.loads((PINS / "pins/mods.json").read_text())
    mods = " ".join(f"{id}@{PINS}/mods/{h}" for id, h in pins.items())
    for c in range(int(a), int(b)):
        (out / f"tale_start{c}.nut").write_text(
            f"// mode: campaign seed=start-{c} origin=scenario.early_access fresh=1\n"
            f"// mods: {mods} mod_reforged==0.10.0 mod_reforged_assets==0.1.5\n"
            + "".join(f"// include: {HERE}/{n}.nut\n"
                      for n in ("deal_tables", "deal", "grow", "raise", "start")) +
            "beforeCampaign(function () { foreach (k in "
            '["combatDifficulty", "economicDifficulty", "budgetDifficulty"]) '
            '::Tales.Campaign[k] <- 2; });\n'
            f'test("company {c}", function (t) {{ ::Start.grow({c}); }});\n')


def men(to, *runs):
    out = {}
    for log in (l for r in runs for l in Path(r).rglob("events.log")):
        for m in re.finditer(r"START\|(\d+)\|(\d+)\|(.*?)\|END", log.read_text(errors="replace")):
            f = m[3].split("|")
            if len(f) == len(COLUMNS):
                stage = out.setdefault(int(m[1]), {}).setdefault(int(m[2]), {})
                stage[f[1]] = dict(zip(COLUMNS, f))
    strs = lambda x: json.dumps([y for y in x.split(",") if y])
    show = {"role": json.dumps, "bg": json.dumps, "place": str, "level": str, 
            "stats": "[{}]".format, "stars": "[{}]".format,
            "rows": lambda x: "[" + ", ".join(map(strs, x.split("/"))) + "]"}
    assert all(len(c) == 3 for c in out.values()), \
        {c: len(s) for c, s in out.items()}
    man = lambda m: "{" + ",\n  ".join(f"{k} = {show.get(k, strs)(m[k])}" for k in COLUMNS) + "}"
    (Path(to) / "start_men.nut").write_text(
        "// By company, then by stage; what start.nut hired and bought\n::StartMen <- [\n"
        + ",\n".join(
            "[" + ",\n".join("[" + ",\n ".join(man(m) for m in s.values()) + "]"
                            for _, s in sorted(c.items())) + "]"
            for _, c in sorted(out.items())) + "\n];\n")
    print(len(out), "companies of", [len(s) for s in next(iter(out.values())).values()])


if __name__ == "__main__":
    {"tales": tales, "men": men}[sys.argv[1]](*sys.argv[2:])
