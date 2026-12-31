"""mktables.py RANDOM_PERK_DIR VIBE_DIR — deal_tables.nut out of the constants of the mods' JS"""
import json, re, subprocess, sys
from pathlib import Path

rp = (Path(sys.argv[1]) / "ui/mods/random_perk.js").read_text()
vibe = (Path(sys.argv[2]) / "ui/mods/vibe/level_up.js").read_text()
code = rp[:rp.index("\nRandomPerk.Tune =")]
code += "\n" + re.search(r"var FAVORED = .*?;", vibe)[0] + re.search(r"var PERKS = \[.*?\n    \];", vibe, re.S)[0]
code += "\nRandomPerk.Vibe = {FAVORED: FAVORED, NEGLECTED: NEGLECTED, PERKS: PERKS};"
code += "\nconsole.log(JSON.stringify(RandomPerk));"
tables = json.loads(subprocess.run(["node", "-e", code], capture_output=True, text=True, check=True).stdout)


def nut(x):
    if isinstance(x, dict):
        return "{" + ", ".join(f"[{json.dumps(k)}] = {nut(v)}" for k, v in x.items()) + "}"
    return "[" + ", ".join(map(nut, x)) + "]" if isinstance(x, list) else json.dumps(x)


out = ",\n".join(f"    {k} = {nut(v)}" for k, v in tables.items())
Path(__file__).with_name("deal_tables.nut").write_text(
    "// Made by mktables.py out of Random Perk's and Vibe's JS\n::Deal <- {\n" + out + "\n};\n")
