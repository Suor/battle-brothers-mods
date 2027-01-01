"""mkgrow.py tales OUT FROM TO: tales growing companies of twelve and spare men by Vibe's cards
mkgrow.py men OUT RUN_DIR...: what they logged into OUT/men.nut (by company: levels 7, 11, 15)
and OUT/trees.nut
mkgrow.py tales OUT 0 28 sergeant: the same for a man of `Sim.Second`, one a company
mkgrow.py second sergeant RUN_DIR...: into seconds/sergeant.nut, the last 14 are kept aside"""
import collections, json, re, sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
PINS = HERE.parents[2] / "mods/_sim/_work"
MEN = [("shield", 1), ("twohand", 2), ("shield", 3), ("dodge", 4), ("twohand", 5), ("nimble", 6),
       ("nimble", 7), ("shield", 8), ("back", 11), ("back", 12), ("back", 13), ("back", 15),
       ("bow", 14), ("bow", 16), ("xbow", 17), ("thrower", 10)]
WITH = {"bard": "mod_bard@dev"}  # a mod the role is of
SPENT = ("6", "10", "14")  # perks at levels 7, 11, 15


def tales(out, a, b, second=None):
    out = Path(out)
    out.mkdir(parents=True, exist_ok=True)
    pins = json.loads((PINS / "pins/mods.json").read_text())
    mods = " ".join(f"{id}@{PINS}/mods/{h}" for id, h in pins.items() if id != "runner")
    if second in WITH:
        mods += f" {WITH[second]}"
    for c in range(int(a), int(b)):
        # Vibe rolls traits and talents by std.rng, seeded by the clock
        grow = "".join(f'    ::std.rng.reset({c * 1009 + p * 17 + 4}); '
                       f'::Grow.man(null, "{r}", {p});\n'
                       for r, p in ([(second, 12)] if second else MEN))
        (out / f"tale_grow{c}.nut").write_text(
            f"// mode: campaign seed=bbtest-battle fresh=1\n"
            f"// mods: {mods} mod_reforged==0.10.0 mod_reforged_assets==0.1.5\n"
            + "".join(f"// include: {HERE}/{n}.nut\n"
                      for n in ("deal_tables", "deal", "grow", "raise",
                                *["seconds_grow"] * bool(second))) +
            f'test("company {c}", function (t) {{\n    ::Grow.Company = {c};\n{grow}}});\n')


def logged(runs):
    """Men by company and level, their trees"""
    out, trees = collections.defaultdict(dict), {}
    strs = lambda x: "[" + ", ".join(f'"{y}"' for y in x.split(",") if y) + "]"
    for log in (l for r in runs for l in Path(r).rglob("events.log")):
        for m in re.finditer(r"(MAN|TREE)\|(.*?)\|END", log.read_text(errors="replace")):
            f = m[2].split("|")
            if m[1] == "TREE":
                c, key, stars, rows, groups = f
                trees[int(c), key] = (f"stars = [{stars}],\n rows = ["
                                      + ", ".join(map(strs, rows.split("/")))
                                      + f"],\n groups = {strs(groups)}")
                continue
            c, role, place, n, w, bg, stats, traits, perks, alts = f[:10]
            out[int(c)].setdefault(n, {})[role + place] = (
                f'{{role = "{role}", w = "{w}", bg = "{bg}", stats = [{stats}], '
                f"traits = {strs(traits)}, perks = {strs(perks)}, alts = {strs(alts)}}}")
    return out, trees


def second(role, *runs):
    men, trees = logged(runs)
    one = lambda c, n: men[c][n][f"{role}12"][:-1] + f",\n {trees[c, role + '12']}}}"
    assert sorted(men) == list(range(28)), "not everybody has grown"
    (HERE / "seconds").mkdir(exist_ok=True)
    (HERE / "seconds" / f"{role}.nut").write_text(
        f"// Made by mkgrow.py: levels 7, 11 and 15 of each company's {role}\n"
        f"::Seconds.{role} <- [\n" + ",\n".join(
            "[" + ",\n ".join(one(c, n) for n in SPENT) + "]" for c in sorted(men)) + "];\n")


def men(to, *runs):
    out, trees = logged(runs)
    for c, levels in out.items():
        assert all(len(levels.get(n, {})) == len(MEN) for n in SPENT), f"company {c} isn't whole"
    of = {c: i for i, c in enumerate(sorted(out))}
    company = lambda levels: "[" + ", ".join(
        "{" + ",\n ".join(f"{k} = {v}" for k, v in levels[n].items()) + "}" for n in SPENT) + "]"
    (Path(to) / "men.nut").write_text(
        "::Men <- [\n" + ",\n".join(company(out[c]) for c in sorted(out)) + "];\n")
    (Path(to) / "trees.nut").write_text(
        "// Recruits' stars and perk trees, by company and man\n::Trees <- {\n"
        + ",\n".join(f'["{of[c]}|{key}"] = {{{t}}}' for (c, key), t in sorted(trees.items()))
        + "\n};\n")
    print(len(out), "companies,", len(trees), "trees")


if __name__ == "__main__":
    {"tales": tales, "men": men, "second": second}[sys.argv[1]](*sys.argv[2:])
