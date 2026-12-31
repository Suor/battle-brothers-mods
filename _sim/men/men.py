"""men.py — men.txt into men.nut (by company: levels 7, 11, 15) and trees.nut"""
import collections
M = collections.defaultdict(dict); T = {}
q = lambda x: "[" + ", ".join('"%s"' % y for y in x.split(",") if y) + "]"
for l in open("men.txt"):
    f = l.strip().split("|")[:-1]
    if f[0] == "TREE":
        c, key, stars, rows, groups = f[1:]
        T[int(c), key] = f'["{c}|{key}"] = {{stars = [{stars}],\n rows = [{", ".join(q(r) for r in rows.split("/"))}],\n groups = {q(groups)}}}'
        continue
    c, role, place, n, w, bg, stats, traits, perks, alts = f[1:11]
    M[int(c)].setdefault(n, {})[role + place] = (f'{{role = "{role}", w = "{w}", bg = "{bg}", stats = [{stats}], '
        f'traits = {q(traits)}, perks = {q(perks)}, alts = {q(alts)}}}')
full = [c for c in sorted(M) if all(len(M[c].get(n, {})) == 16 for n in ("6", "10", "14"))]
print("complete", full, {c: [len(M[c].get(n, {})) for n in ("6", "10", "14")] for c in M if c not in full}, "trees", len(T))
assert full == list(range(len(full))), "a company is missing in the middle: keys of trees are by number"
open("men.nut", "w").write("::Men <- [\n" + ",\n".join("[" + ", ".join("{" + ",\n ".join(f"{k} = {v}"
    for k, v in M[c][n].items()) + "}" for n in ("6", "10", "14")) + "]" for c in full) + "];\n")
open("trees.nut", "w").write("// Recruits' stars and perk trees, by company and man\n::Trees <- {\n" + ",\n".join(T[k] for k in sorted(T)) + "\n};\n")
