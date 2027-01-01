#!/usr/bin/env python3
"""The stand: fights the same battles under several versions of Autopilot New, tells who wins more.

    sim.py run base=master new=../mods_wt_foes [-n 16] [--kinds bandits,undead] [--land forest]
    sim.py table base=master new=../mods_wt_foes      the table of what is fought already
    sim.py calibrate base=master -n 16                find more even battles, 16 a kind
    sim.py trace base=master --own --kinds thugs      who went where, a file a fight
    sim.py strength                                 enemies' resources for a half of wins, as known
    sim.py pin                                      take the other mods anew: old results stay

An arm is name=SOURCE[?Knob.Path=value[&...]], SOURCE is a dir (a worktree or the mod itself) or
a git ref. The first arm is the base. See README.md.
"""
import argparse, collections, contextlib, fcntl, hashlib, io, itertools, json, math, os, random
import re, shutil, subprocess, sys, tarfile, time
from pathlib import Path

HERE = Path(__file__).resolve().parent
BBM = HERE.parents[1]
MODS = BBM / "mods"
WORK = MODS / "_sim" / "_work"  # one for all the worktrees, so that a battle is fought once
RESULTS, PINS = WORK / "results.jsonl", WORK / "pins"
# {version: [older ones]} whose fights are as good, though a few go other ways
LIKE = PINS / "like.json"
LOG = MODS / "_docs" / "autopilot_ai" / "log.md"
SLOTS = BBM / "tools" / "slots.py"
X1 = LOG.with_name("x1.py")
REFORGED = "mod_reforged==0.10.0 mod_reforged_assets==0.1.5"

# Resources for a half of wins at LEVELS or DAYS, only a start for strengths(): levels 11 and 15 are
# as the series bal21 saw them, others are guesses
KINDS = {
    "start": {"BanditRoamers": (120, 170, 215, 230),
              "BanditDefenders": (120, 170, 215, 230), "BanditRaiders": (120, 170, 215, 230)},
    "bandits": {"BanditRaiders": (380, 530, 740), "BanditBoss": (380, 530, 740)},
    "open": {"BanditRaiders": (380, 530, 740), "BanditBoss": (380, 530, 740)},
    "camp": dict.fromkeys(["BanditCamp", "BanditRuins", "BanditHideout"],
                          (350, 490, 680, 110, 155, 200, 215)),
    "barbarians": {"Barbarians": (440, 620, 785)},
    "orcs": {"OrcRaiders": (330, 460, 615)},
    "goblins": {"GoblinRaiders": (360, 505, 615)},
    "nomads": {"NomadRaiders": (420, 590, 740)},
    "zombies": {"Zombies": (380, 525, 645), "Necromancer": (260, 362, 500)},
    "shaman": {"GoblinRaiders": (360, 505, 615)},
    "geists": {"ZombiesAndGhosts": (380, 525, 645)},
    "ghosts": {"Ghosts": (300, 420, 560)},
    "necromancer": {"Necromancer": (260, 362, 500)},
    "undead": {"UndeadArmy": (330, 455, 700)},
    "draugr": {"RF_DraugrBarrows": (350, 490, 760)},
    "vampires": {"Vampires": (310, 430, 575)},
    "beasts": {"Ghouls": (370, 510, 590), "Unhold": (440, 610, 800)},
    "wolves": {"Direwolves": (370, 510, 650)},
    "alps": {"Alps": (330, 460, 615)},
    "nobles": {"Noble": (300, 420, 560)},
    "crowd": {"Zombies": (645,), "GoblinRaiders": (615,)},
}
WITH = {"shaman": "goblin_shaman"}  # whom a party of the kind is rolled till it has
WITHOUT = {"goblins": "goblin_shaman"}
MANY = {"crowd": 30}  # foes at least, the game has so many at the last level alone
LANDS = ["plains", "forest", "hills", "swamp"]
LANDS_OF = {"nomads": ["desert", "steppe", "hills_desert"],
            "barbarians": ["tundra", "hills_tundra", "snow", "hills_snow"],
            "open": ["steppe", "tundra", "snow", "desert"]}
LEVELS = [7, 11, 15]
DAYS = [3, 10, 20, 40]  # what stands for a level of a start company
levels_of = lambda kind: (LEVELS + DAYS if kind == "camp" else LEVELS[-1:] if kind in MANY else
                          LEVELS if kind in KINDS and kind != "start" else DAYS)
COMPANIES = 14
SIDES = ["ours", "theirs"]  # who came on whom on the world map
sides_of = lambda kind: ["ours"] if kind == "camp" else SIDES
# What the game itself makes of the first bandits: resources of the party of "Follow the Tracks",
# "Drive off Brigands" and of roamers, and how our strength scales them by day on Expert
OWN = {"BanditRaiders": 80, "BanditDefenders": 110, "BanditRoamers": 85}
SCALED = {3: 0.92, 10: 1.04, 20: 1.30, 40: 1.36, 7: 2.21, 11: 2.81, 15: 3.38}
# The same for a grown company: what most contracts against them have, and chances of 1, 2, 3 skulls
CONTRACTS = {"BanditRaiders": 100, "BanditBoss": 110, "BanditCamp": 110, "BanditRuins": 110,
             "BanditHideout": 110, "Barbarians": 110, "OrcRaiders": 110, "GoblinRaiders": 110,
             "NomadRaiders": 110, "Zombies": 100, "ZombiesAndGhosts": 100, "Necromancer": 115,
             "UndeadArmy": 120, "Vampires": 80, "Ghouls": 110, "Unhold": 100, "Direwolves": 110,
             "Alps": 100, "Noble": 120}
HARD = 1.33  # resources of hard battles to those of even ones
SKULLS = {(0.7, 0.85): 30, (0.95, 1.05): 50, (1.15, 1.35): 20}
# "Follow the Tracks" of the first days, 7 thugs, by our men and the day we have so many. Expert
# players lose it with 4 men and win with 6
THUGS = [(4, 3), (6, 3), (8, 10)]
SLOPE = 10.0  # of logit of a win by ln of resources


# ---- mods

def tree_hash(path):
    h = hashlib.sha1()
    for f in sorted(p for p in path.rglob("*") if p.is_file()):
        h.update(str(f.relative_to(path)).encode() + b"\0" + f.read_bytes())
    return h.hexdigest()[:12]


def snapshot(source, sub, parts, repo=MODS):
    """A copy of the mod's parts that won't change under a run, its dir is named by its contents."""
    WORK.mkdir(parents=True, exist_ok=True)
    tmp = WORK / f"tmp{os.getpid()}"
    shutil.rmtree(tmp, ignore_errors=True)
    tmp.mkdir()
    path = Path(source).expanduser()
    if path.is_dir():
        path = path / sub if (path / sub / "scripts").is_dir() else path
        for p in parts:
            if (path / p).exists():
                shutil.copytree(path / p, tmp / p)
    else:
        tar = subprocess.run(["git", "-C", repo, "archive", f"{source}:{sub}"], capture_output=True)
        if tar.returncode:
            sys.exit(f"{source}: neither a dir nor a git ref: {tar.stderr.decode().strip()}")
        with tarfile.open(fileobj=io.BytesIO(tar.stdout)) as t:
            t.extractall(tmp, filter="data")
        for p in tmp.iterdir():
            if p.name not in parts:
                shutil.rmtree(p) if p.is_dir() else p.unlink()
    if not (tmp / "scripts").is_dir():
        sys.exit(f"{source}: no mod there")
    out = WORK / "mods" / tree_hash(tmp)
    if out.exists():
        shutil.rmtree(tmp)
    else:
        out.parent.mkdir(exist_ok=True)
        tmp.rename(out)
    return out


def runner():
    """A copy of bbtales as committed with the engine it has built: battles don't change when those
    do. Work dirs but the runs and the store of mods stay common."""
    live = BBM / "bbtales"
    ask = "import config as c; print(c.engine_bin('bbtales')); print(c.ENGINE)"
    said = subprocess.run([sys.executable, "-c", ask], cwd=live, capture_output=True, text=True)
    if said.returncode:
        sys.exit(f"bbtales can't build the engine: {said.stderr}")
    bin, engine = map(Path, said.stdout.split("\n")[-3:-1])
    tmp = WORK / f"tmp{os.getpid()}"
    shutil.rmtree(tmp, ignore_errors=True)
    tmp.mkdir(parents=True)
    tar = subprocess.run(["git", "-C", live, "archive", "HEAD", ":!mods", ":!tales"],
                         capture_output=True, check=True)
    with tarfile.open(fileobj=io.BytesIO(tar.stdout)) as t:
        t.extractall(tmp, filter="data")
    # slots.py knows launches by this dir's name
    for f, to in [(bin, "release"), (engine / "bb-engine/src/harness.rs", "src/bb-engine/src"),
                  (engine / "bb-engine/tests/testdata/scripted_player.nut",
                   "src/bb-engine/tests/testdata")]:
        (tmp / to).mkdir(parents=True)
        shutil.copy2(f, tmp / to)
    out = WORK / "runners" / tree_hash(tmp)
    if out.exists():
        shutil.rmtree(tmp)
        return out
    config = [l for l in (live / "bbtales.toml").read_text().splitlines()
              if not re.match(r"(engine|bin)\s*=", l)]
    (tmp / "bbtales.toml").write_text("\n".join(
        [f'engine = "{out}/src"', f'bin = "{out}/release"', *config]) + "\n")
    (tmp / "mods").symlink_to(live / "mods")
    # Runs of its own: clearing those of a copy never reaches anybody else's
    (tmp / "work/runs").mkdir(parents=True)
    for shared in (live / "work").iterdir():
        if shared.name != "runs":
            (tmp / "work" / shared.name).symlink_to(shared)
    out.parent.mkdir(exist_ok=True)
    return tmp.rename(out)


def pin():
    """The mods common to all arms, by their last commits, and what runs the battles."""
    PINS.mkdir(parents=True, exist_ok=True)
    pins = {}
    for id, repo, sub, parts in [
            ("mod_vibe", BBM / "vibe", "", ["vibe", "scripts", "gfx", "ui", "sounds"]),
            ("mod_random_perk", MODS, "random_perk", ["random_perk", "scripts", "gfx", "ui"]),
            ("mod_fixes", MODS, "fixes", ["fixes", "scripts", "gfx", "ui"]),
            ("stdlib", BBM / "stdlib", "", ["stdlib", "scripts", "gfx", "ui"])]:
        pins[id] = snapshot("HEAD", sub, parts, repo).name
    pins["runner"] = runner().name
    (PINS / "mods.json").write_text(json.dumps(pins, indent=1))
    helpers = subprocess.run(["git", "-C", MODS, "show", "master:autopilot/tales/lib/helpers.nut"],
                             capture_output=True, check=True).stdout
    (PINS / "helpers.nut").write_bytes(helpers)
    return pins


def common(check=False):
    """The common mods, and the hash of all that is the same for every arm."""
    f = PINS / "mods.json"
    pins = json.loads(f.read_text()) if f.exists() else pin()
    h = hashlib.sha1(json.dumps([pins, REFORGED], sort_keys=True).encode())
    for f in nuts(check=check):
        h.update(f.read_bytes())
    env = h.hexdigest()[:8]
    if not nuts(env)[0].exists():
        nuts(env)[0].parent.mkdir(parents=True)
        for f, copy in zip(nuts(check=check), nuts(env)):
            shutil.copy(f, copy)
    return pins, env


def nuts(env=None, check=False):
    """The stand's own scripts, or the copies a run takes: these may change as it waits.
    The verdict is on men nobody tuned on."""
    men = ("grow", "men", "trees", "start_men", "company")
    dir = lambda n: HERE / "men" / ("check" if check and n in men[1:4] else "")
    all = [PINS / "helpers.nut", *(dir(n) / f"{n}.nut" for n in men),
           HERE / "battle.nut", HERE / "measure.nut",
           *(HERE / f"men/seconds/{n}.nut" for n in ("sergeant", "bard")),
           HERE / "intent.nut"]
    return [WORK / "nuts" / env / f.name for f in all] if env else all


def men_of(files):
    return hashlib.sha1(b"".join(f.read_bytes() for f in files[1:6])).hexdigest()[:8]


def commit(source):
    """What the arm was made of, for the log: a commit, + if there are changes over it."""
    path = Path(source).expanduser()
    git = lambda *args: subprocess.run(["git", "-C", path if path.is_dir() else MODS, *args],
                                       capture_output=True, text=True).stdout.strip()
    if not path.is_dir():
        return git("rev-parse", "--short", source)
    sub = path / "autopilot" if (path / "autopilot" / "scripts").is_dir() else path
    changed = git("status", "--porcelain", "--", sub.resolve())
    return git("rev-parse", "--short", "HEAD") + ("+" if changed else "")


class Arm:
    def __init__(self, spec):
        self.name, _, rest = spec.partition("=")
        source, _, knobs = rest.partition("?")
        if not rest:
            sys.exit(f"{spec}: an arm is name=SOURCE[?Knob=value]")
        self.dir = snapshot(source, "autopilot", ["autopilot", "scripts", "gfx", "ui"])
        self.commit = commit(source)
        self.knobs = dict(k.split("=", 1) for k in knobs.split("&") if k)
        set = "&".join(f"{k}={v}" for k, v in sorted(self.knobs.items()))
        self.key = f"{self.dir.name}?{set}"
        # Those who need them alone have these: Accessory Companions takes over everybody's dogs
        self.mods = ""
        for wanted, id, sub in [("Sim.Beasts" in self.knobs, "mod_AC", "AC"),
                                (self.knobs.get("Sim.Second") == "bard", "mod_bard", "bard")]:
            if wanted:
                mod = snapshot("master", sub, [sub, "scripts", "gfx", "ui", "sounds"])
                self.mods += f"{id}@{mod} "
                self.key += f"&{sub}={mod.name}"


# ---- battles

def load(path):
    return [json.loads(l) for l in open(path)] if path.exists() else []


def append(path, rows):
    with open(path, "a") as f:
        f.write("".join(json.dumps(r) + "\n" for r in rows))


won = lambda r: int(r["alive"] > 0 and not r["left"] and not r["late"])
margin = lambda r: r["alive"] / r["size"] - r["left"] / r["total"]
# Hitpoints and armor the company has left, the dead have none
health = lambda r: (r["end"][1] + r["end"][2]) / 2 / r["size"] if won(r) and r["end"] else 0


def features(b):
    return [f"{b['party']}:{b['level']}", f"land:{b['kind']}:{b['land']}",
            f"company:{b['company']}:{b['level']}", f"by:{b['kind']}:{b['by']}"]


def strengths(rows):
    """The logit of a win is SLOPE * (what we stand - ln resources), what we stand is a sum of
    features: a party at a level, its landscape, our company. The most likely ones."""
    w = {f"{p}:{l}": math.log(r[i]) for k, ps in KINDS.items()
         for p, r in ps.items() for i, l in enumerate(levels_of(k))}
    prior = dict(w)
    sd = lambda k: 0.06 if k not in prior else 0.3 if int(k.split(":")[1]) in (7, *DAYS) else 0.15
    by = collections.defaultdict(list)
    for b, r in rows:
        if not r["late"]:
            for k in features(b):
                by[k].append((features(b), math.log(b["res"]), won(r)))
                w.setdefault(k, 0.0)
    for _ in range(30):
        for k, obs in by.items():
            g, h = -(w[k] - prior.get(k, 0.0)) / sd(k) ** 2, 1 / sd(k) ** 2
            for fs, x, y in obs:
                p = 1 / (1 + math.exp(-SLOPE * (sum(w[f] for f in fs) - x)))
                g += SLOPE * (y - p)
                h += SLOPE ** 2 * p * (1 - p)
            # A whole step overshoots where wins are all but certain, each next one further
            w[k] += max(-0.2, min(0.2, g / h))
    return w


# Tries to tell an even battle: it goes on while the mean margin is within these. Most battles are
# decided before they start, whatever the rolls and the AI, and tell nothing about it.
SCREEN = [0.75, 0.5, 0.35]
SHIFT, SHIFTS = 0.2, 2  # of ln of resources by a margin of 1, how many times
SCREEN_REP = 100  # rolls apart from those compared, or chosen battles would flatter the base


class Bank:
    """Battles everybody fights, chosen by tries of a base, never by the results compared.
    Several may add to it at once: what was said of a battle first holds."""
    def __init__(self, a):
        self.args, self.men = a, men_of(nuts(check=a.check))
        self.path = WORK / f"bank-{self.men}.jsonl"
        self.kinds = a.kinds.split(",")
        self.levels = [int(l) for l in a.levels.split(",")] if a.levels else LEVELS + DAYS
        self.parties = a.party.split(",") if getattr(a, "party", None) else None
        hard = getattr(a, "hard", False)
        self.part = "own" if a.own else "hard" if hard else "check" if a.check else "tune"
        self.skip = set(Path(a.skip).read_text().split()) if getattr(a, "skip", None) else set()
        self.only = Path(a.only).read_text().split() if getattr(a, "only", None) else None
        self.read()

    def read(self):
        self.all = {}
        for r in load(self.path):
            b = self.all.setdefault(r["id"], {})
            b.update({k: v for k, v in r.items() if k not in b})

    @contextlib.contextmanager
    def locked(self):
        with open(self.path.with_suffix(".lock"), "w") as f:
            fcntl.flock(f, fcntl.LOCK_EX)
            self.read()
            yield

    def lands(self, kind):
        all = LANDS_OF.get(kind, LANDS)
        return [l for l in all if l in self.args.land.split(",")] if self.args.land else all

    def suits(self, b):
        """Whether it's one of those asked for, of any kind"""
        return (b["part"] == self.part and b["land"] in self.lands(b["kind"])
                and b["level"] in self.levels and (not self.parties or b["party"] in self.parties))

    def even(self, n=None):
        """The first n even battles of each kind, by each side alike, all kinds in turn."""
        if self.only:
            return [self.all[id] for id in self.only]
        out = [[b for b in self.all.values()
                if b.get("even") and self.suits(b) and (b["kind"], b["by"]) == (k, by)
                and b["id"] not in self.skip][:share(n, k)]
               for k in self.kinds for by in sides_of(k)]
        return [b for bs in itertools.zip_longest(*out) for b in bs if b]

    def fought(self):
        """[(battle, result)] of this bank in all versions of the stand: choosing battles stands a
        difference in rules, comparing arms doesn't."""
        rows = [r for r in load(RESULTS) if r["id"] in self.all]
        same = {e for e in {r["env"] for r in rows}
                if nuts(e)[0].exists() and men_of(nuts(e)) == self.men}
        return [(self.all[r["id"]], r) for r in rows if r["env"] in same]

    def tries(self, arm):
        """{battle: {try: result}}"""
        out = collections.defaultdict(dict)
        for b, r in self.fought():
            if r["arm"] == arm.key and r["rep"] >= SCREEN_REP:
                out[b["id"]][r["rep"] - SCREEN_REP] = r
        return out

    def propose(self, *args):
        with self.locked():
            return self._propose(*args)

    def _propose(self, kind, by, n, w):
        if self.part == "hard":
            new = [{**b, "id": f"hard-{b['id']}", "part": "hard", "res": round(b["res"] * HARD)}
                   for b in self.all.values() if b["part"] == "tune" and b.get("even")
                   and self.suits({**b, "part": "hard"}) and (b["kind"], b["by"]) == (kind, by)
                   and f"hard-{b['id']}" not in self.all][:n]
            append(self.path, new)
            self.all.update((b["id"], b) for b in new)
            return new
        new, have = [], sum((b["kind"], b["by"], b["part"]) == (kind, by, self.part)
                            for b in self.all.values())
        for i in range(have, have + n):
            rnd = random.Random(f"{self.part} {kind} {by} {i}")
            b = {"id": f"{self.part}-{kind}-{by}-{i}", "part": self.part, "kind": kind, "by": by,
                 "party": rnd.choice([p for p in KINDS.get(kind, "?")
                                      if not self.parties or p in self.parties]),
                 "land": rnd.choice(self.lands(kind)),
                 "level": rnd.choice([l for l in levels_of(kind) if l in self.levels]),
                 "company": rnd.randrange(COMPANIES), "seed": rnd.randrange(10 ** 6, 10 ** 9)}
            if kind in WITH:
                b["with"] = WITH[kind]
            if kind in WITHOUT:
                b["without"] = WITHOUT[kind]
            if kind in MANY:
                b["many"] = MANY[kind]
            if kind == "thugs":
                men, day = THUGS[i % len(THUGS)]
                b.update(party="Thugs", res=7, men=men, level=day, even=True)
            elif self.part == "own" and b["level"] in LEVELS:
                skulls = rnd.uniform(*rnd.choices(list(SKULLS), SKULLS.values())[0])
                b["res"] = round(CONTRACTS[b["party"]] * SCALED[b["level"]] * skulls)
                b["even"] = True
            elif self.part == "own":
                skulls = rnd.choice([rnd.uniform(0.7, 0.85), rnd.uniform(0.95, 1.05)])
                b["res"] = round(OWN[b["party"]] * SCALED[b["level"]] * skulls)
                b["even"] = True
            else:
                b["res"] = round(math.exp(sum(w.get(f, 0.0) for f in features(b))))
            new.append(b)
        append(self.path, new)
        self.all.update((b["id"], b) for b in new)
        return new

    def evened(self, b, by):
        """The battle once more, its foes stronger or weaker as it went: most of what makes a
        battle uneven is its men, ground and party, not the rolls."""
        id, _, times = b["id"].partition("~")
        if int(times or 0) < SHIFTS:
            old = {k: v for k, v in b.items() if k != "even"}
            return {**old, "id": f"{id}~{int(times or 0) + 1}",
                    "res": round(b["res"] * math.exp(SHIFT * by))}

    def calibrate(self, arm, n, pins, env, jobs):
        """Finds even battles till there are n of each kind."""
        # Foes are the same for the set kept aside, only men are others
        known = [] if self.part != "check" else [
            ({**b, "company": "tuned on"}, r)
            for b, r in Bank(argparse.Namespace(**{**vars(self.args), "check": False})).fought()]
        while True:
            have = collections.Counter((b["kind"], b["by"]) for b in self.even())
            short = {(k, by): share(n, k) - have[k, by] for k in self.kinds for by in sides_of(k)
                     if have[k, by] < share(n, k)}
            if self.part in ("own", "hard"):
                for k, m in short.items():
                    self.propose(*k, m, {})
                return
            if not short:
                return
            # One base or another, foes that make a battle even are about the same
            all = [(b, r) for b, r in self.fought() if r["rep"] >= SCREEN_REP]
            w, tried = strengths(all + known), self.tries(arm)
            known_of = collections.Counter((b["kind"], b["by"]) for b, _ in all + known)
            going = [b for b in self.all.values()
                     if "even" not in b and self.suits(b) and (b["kind"], b["by"]) in short]
            for k, m in short.items():
                # About a fifth turns out even
                waits = sum((b["kind"], b["by"]) == k for b in going)
                # As many as what is known of their strength bears
                going += self.propose(*k, max(0, min(max(8, known_of[k] // 2), 3 * m) - waits), w)
            fight([(arm, b, SCREEN_REP + len(tried[b["id"]])) for b in going], pins, env, jobs)
            tried, verdicts, again = self.tries(arm), [], []
            for b in going:
                ms = [margin(r) for r in tried[b["id"]].values()]
                if ms and abs(sum(ms) / len(ms)) > SCREEN[len(ms) - 1]:
                    verdicts.append({"id": b["id"], "even": False})
                    again.append(self.evened(b, sum(ms) / len(ms)))
                elif len(ms) == len(SCREEN):
                    verdicts.append({"id": b["id"], "even": True})
            append(self.path, verdicts + [b for b in again if b and b["id"] not in self.all])
            self.read()
            have = collections.Counter(b["kind"] for b in self.even())
            say("  even: " + ", ".join(f"{k} {have[k]}" for k in self.kinds))


share = lambda n, kind: None if n is None else math.ceil(n / len(sides_of(kind)))


def say(what):
    print(what, file=sys.stderr, flush=True)


def nut(v):
    if isinstance(v, dict):
        return "{" + ", ".join(f"[{json.dumps(k)}] = {nut(x)}" for k, x in v.items()) + "}"
    return json.dumps(v)


def knob(v):
    return v if re.fullmatch(r"-?\d+(\.\d+)?|true|false|null", v) else json.dumps(v)


def collect(out, arms, env):
    """The results of a bbtales run, by its output."""
    rows, now = [], time.strftime("%Y-%m-%d")
    at = re.search(r"runs in (\S+)", out.read_text())
    for log in Path(at[1]).rglob("events.log") if at else []:
        errors = []
        for l in open(log, errors="replace"):
            if "BBTALES_BEGIN" in l:
                errors = []
            elif l.startswith("SCRIPT_ERROR"):
                errors.append(l[13:].strip())
            m = re.search(r'BBTALES_PROBE (\d+)::[^|]* \| SIM = "(.*)"', l)
            if not m:
                continue
            f, arm = m[2].split("|"), arms[int(m[1])]
            ints = ["rep", "alive", "left", "total", "rounds", "late", "stuck", "errors"]
            ints = {k: int(x) for k, x in zip(ints, f[1:])}
            ints["errors"] += len(errors)
            rows.append({"env": env, "arm": arm.key, "id": f[0], **ints,
                         "track": [[int(x) for x in s.split(",")] for s in f[9].split(";") if s],
                         "end": [int(x) for x in f[10].split(",") if x],
                         "party": f[11].replace('\\"', '"'), "deaths": f[12].split(),
                         "size": int(f[13]), "risk": [float(x) for x in f[14].split(",")],
                         "cost": [int(x) for x in f[15].split(",") if x], "down": int(f[16]),
                         "lives": [float(x) for x in f[17].split(",") if x],
                         "meant": meant(f[18]),
                         "error": errors[0] if errors else f[19], "date": now,
                         "commit": arm.commit})
    return rows


def meant(cell):
    """{kind: [meant, done, {why not: times}]}, see intent.nut"""
    ret = {}
    for c in filter(None, cell.split(";")):
        kind, n, done, why = c.split(":")
        why = dict(w.rsplit("=", 1) for w in why.split(",") if w)
        ret[kind] = [int(n), int(done), {w: int(x) for w, x in why.items()}]
    return ret


def fight(todo, pins, env, jobs, trace=None, where="engine"):
    """Fights [(arm, battle, rep)] and keeps the results, or writes the fights down to a dir"""
    if not todo:
        return
    dir = WORK / "runs" / f"{time.strftime('%m%d-%H%M%S')}-{os.getpid()}-{len(todo)}"
    dir.mkdir(parents=True)
    at = WORK / "runners" / pins["runner"]
    byarm = collections.defaultdict(list)
    for arm, b, rep in todo:
        byarm[arm].append({**b, "rep": rep})
    for i, (arm, bs) in enumerate(byarm.items()):
        mods = " ".join(f"{id}@{WORK}/mods/{h}" for id, h in pins.items() if id != "runner")
        knobs = "".join(f"::Sim.Knobs[{json.dumps(k)}] <- {knob(v)};\n"
                        for k, v in arm.knobs.items())
        scripts = nuts(env) + [HERE / "trace.nut"] * bool(trace)
        (dir / f"tale_{i}.nut").write_text(
            f"// mode: campaign seed=bbtest-battle fresh=1 launch={i}\n"
            f"// mods: {mods} mod_autopilot_new@{arm.dir} {arm.mods}"
            f"mod_fast_battle@{at}/bench/mod_fast_battle {REFORGED}\n"
            + "".join(f"// include: {f}\n" for f in scripts) + knobs
            + "".join(f'test("{b["id"]} {b["rep"]}", function (t) {{ local b = {nut(b)}; '
                      "yield ::Sim.battle(t, b); ::Sim.report(t, b); });\n"
                      for b in bs))
    with open(dir / "out.txt", "w") as out:
        want = jobs if jobs in ("short", "x1") or int(jobs) <= 4 else f"4-{jobs}"
        # slots.py puts the number of threads it took in place of SLOTS
        bbtales = [sys.executable, at / "bbtales.py", "--env", where, "-j", "SLOTS"]
        command = [sys.executable, SLOTS, want, "nice", "-n", "10", *bbtales,
                   "--timeout", "7200", "--no-cache", dir]
        if jobs == "x1":
            command = [sys.executable, X1, at, dir]
        subprocess.run([str(x) for x in command], stdout=out, stderr=subprocess.STDOUT)
    rows = collect(dir / "out.txt", list(byarm), env)
    for r in rows:
        r["on"] = "x1" if jobs == "x1" else "p1"
    if trace:
        write_down(dir / "out.txt", list(byarm), trace)
    else:
        append(RESULTS, rows)
    lost = len(todo) - len(rows)
    lost = f", {lost} gave no result, see {dir}/out.txt" if lost else ""
    say(f"{time.strftime('%H:%M')} {len(rows)} battles{lost}")
    if not rows:
        sys.exit(1)
    return rows


def write_down(out, arms, dir):
    """Fights as trace.nut saw them, a file for each"""
    dir.mkdir(parents=True, exist_ok=True)
    for log in Path(re.search(r"runs in (\S+)", out.read_text())[1]).rglob("events.log"):
        arm = to = None
        for l in open(log, errors="replace"):
            if m := re.search(r"BBTALES_BEGIN (\d+)::", l):
                arm, to = arms[int(m[1])], None
            elif m := re.search(r"TRACE\|(.*)\|END", l):
                f = m[1].split("|")
                if f[0] == "battle":
                    to = dir / f"{arm.name}-{f[1]}-{f[2]}.txt"
                    to.write_text("")
                with open(to, "a") as file:
                    file.write(m[1] + "\n")


def trace(arms, bank, a, pins, env):
    """Fights the battles writing them down; a fight known already must end as it did."""
    if a.own or a.hard:
        bank.calibrate(None, a.n, pins, env, a.j)
    bs = bank.even(a.n)
    dir = WORK / "traces" / f"{time.strftime('%m%d-%H%M%S')}-{os.getpid()}"
    known = by_arm(env)[env]
    todo = [(arm, b, rep) for b in bs for rep in range(a.reps) for arm in arms]
    for r in fight(todo, pins, env, a.j, dir, a.env):
        old = known[r["arm"]].get((r["id"], r["rep"]))
        if old and (old["track"], old["alive"], old["left"]) != (r["track"], r["alive"], r["left"]):
            say(f"{r['id']} {r['rep']} went another way than untraced")
    print(dir)


# ---- tables

def quantile(n):
    """Student's, of 95 % for n values."""
    return 1.96 + 2.5 / (n - 1) + 3 / (n - 1) ** 2


def mean_ci(xs):
    n = len(xs)
    m = sum(xs) / n
    var = sum((x - m) ** 2 for x in xs) / (n - 1) if n > 1 else math.inf
    return m, quantile(n) * math.sqrt(var / n)


def odds(strata):
    """Odds of a win against the base's, Mantel-Haenszel by [(wins, fights, base's wins, fights)],
    the interval by leaving out a battle at a time, but not less than by the counts: a few battles
    all won by one side look too sure."""
    parts = [(w * (m - v) / (n + m), (n - w) * v / (n + m)) for w, n, v, m in strata]
    # A half of a win to each side keeps an odd at the edges finite
    up, down = sum(p[0] for p in parts) + 0.25, sum(p[1] for p in parts) + 0.25
    n, logs = len(parts), [math.log((up - a) / (down - b)) for a, b in parts]
    mid = sum(logs) / n
    counts = 0.0
    for (w, k, v, m), (a, b) in zip(strata, parts):
        p, q = (w + m - v) / (k + m), (k - w + v) / (k + m)
        counts += p * a / up ** 2 + (p * b + q * a) / (up * down) + q * b / down ** 2
    jackknife = (n - 1) / n * sum((x - mid) ** 2 for x in logs)
    e = quantile(n) * math.sqrt(max(jackknife, counts / 2)) if n > 1 else math.inf
    return up / down, up / down * math.exp(-e), up / down * math.exp(min(e, 50))


def by_arm(env):
    """{version: {arm: {(battle, rep): result}}}, of this version first, then of those whose
    pairs count too."""
    like = json.loads(LIKE.read_text()) if LIKE.exists() else {}
    out = {e: collections.defaultdict(dict) for e in [env, *like.get(env, [])]}
    for r in load(RESULTS):
        if r["env"] in out and "rep" in r:
            out[r["env"]][r["arm"]][r["id"], r["rep"]] = r
    return out


def compared(arm, base, battles, results):
    """[(battle, the arm's results, the base's)] of the battles both fought in one version: other
    rolls of another one aren't a difference of the arms."""
    rows = lambda x, b, of: [r for i in range(SCREEN_REP) if (r := of[x.key].get((b["id"], i)))]
    pairs = lambda b: ((b, x, y) for of in results.values()
                       if (x := rows(arm, b, of)) and (y := rows(base, b, of)))
    out = [p for b in battles if (p := next(pairs(b), None))]
    same = [ended(p) == ended(q) for _, x, y in out for p in x for q in y if p["rep"] == q["rep"]]
    # The base's tries the arm hasn't fought add noise if the arm mostly plays as the base does,
    # else they take some away
    if sum(same) * 3 < len(same) or not same:
        return out
    common = lambda x, y: [r for r in y if r["rep"] in {p["rep"] for p in x}]
    return [(b, x, common(x, y)) for b, x, y in out if common(x, y)]


ended = lambda r: (r["rounds"], r["end"])


mean = lambda rs, f: sum(map(f, rs)) / len(rs)


def differ(pairs, f):
    return mean_ci([mean(x, f) - mean(y, f) for _, x, y in pairs])


FEW = 8  # intervals of fewer battles are too rough to call


def line(name, pairs):
    if len(pairs) < 2:
        return f"{name:16} n{len(pairs)}, too few"
    o, lo, hi = odds([(sum(map(won, x)), len(x), sum(map(won, y)), len(y)) for _, x, y in pairs])
    star = lambda off: "*" if off and len(pairs) >= FEW else " "
    avg = lambda i, f: sum(mean(p[i], f) for p in pairs) / len(pairs)
    out = [f"{name:16} n{len(pairs):<4} {100 * avg(2, won):3.0f} → {100 * avg(1, won):3.0f} %",
           f"×{o:.2f} ({lo:.2f}–{hi:.2f}){star(lo > 1 or hi < 1)}"]
    for f, k, d in ((lambda r: r["alive"] * won(r), 1, 2), (health, 1, 1), (margin, 100, 1)):
        m, e = differ(pairs, f)
        out.append(f"{k * m:+.{d}f} ± {k * e:.{d}f}{star(abs(m) > e)}")
    return " | ".join(out)


# Of those struck down, by chances each had to live. Older versions of the stand know the roll alone
maimed = lambda r: sum(r["lives"]) if "lives" in r else r["down"]

# What a battle cost, less is better but for theirs
COSTS = [
    ("dead", lambda r: r["size"] - r["alive"] - maimed(r)),
    ("maimed", maimed),
    # Of one living: the more are left the more injuries they have
    ("injuries a man", lambda r: r["cost"][2] / r["alive"] if r["alive"] else None),
    # Results of older versions of the stand have none
    ("days to heal a man",
     lambda r: r["cost"][3] / r["alive"] if r["cost"][3:] and r["alive"] else None),
    ("hitpoints", lambda r: r["cost"][0]),
    ("armor", lambda r: r["cost"][1]),
    ("risk to fall", lambda r: r["risk"][0]),
    ("risk to die", lambda r: r["risk"][2] if r["risk"][2:] else None),
    ("theirs to fall", lambda r: r["risk"][1]),
]


def costs(name, pairs):
    pairs = [(b, *map(lambda rs: [r for r in rs if r["cost"]], p)) for b, *p in pairs]
    pairs = [p for p in pairs if p[1] and p[2]]
    if len(pairs) < 2:
        return f"{name:16} n{len(pairs)}, too few"
    out = [f"{name:16} n{len(pairs):<4}"]
    for _, f in COSTS:
        known = [(b, *([r for r in rs if f(r) is not None] for rs in p)) for b, *p in pairs]
        known = [p for p in known if p[1] and p[2]]
        if len(known) < 2:
            out.append("-")
            continue
        m, e = differ(known, f)
        d = 0 if e >= 10 else 2
        star = "*" if abs(m) > e and len(pairs) >= FEW else " "
        out.append(f"{m:+.{d}f} ± {e:.{d}f}{star}")
    return " | ".join(out)


# Counts of what is foolish by itself: nothing was meant, so there's no share
FOOLISH = {"back": "there and back", "back later": "there, back the next turn",
           "no blow": "idle with a blow", "no shot": "idle with a shot"}


def intentions(rows):
    """{kind: [meant, done, {why not: times}]} of fights together, those with no cell are skipped"""
    ret = {}
    for r in rows:
        for kind, (n, done, why) in r.get("meant", {}).items():
            t = ret.setdefault(kind, [0, 0, collections.Counter()])
            t[0] += n
            t[1] += done
            t[2].update(why)
    return ret


def show_meant(name, rows):
    rows = [r for r in rows if r.get("meant")]
    if not rows:
        return print(f"{name}: not recorded")
    told = intentions(rows)
    print(f"{name}, {len(rows)} fights")
    for kind, (n, done, why) in sorted(told.items(), key=lambda x: (x[0] in FOOLISH, -x[1][0])):
        if kind == "turns":
            continue
        share = "" if kind in FOOLISH else f"{100 * done / n:4.0f} %"
        why = ", ".join(f"{w} {100 * x / n:.0f} %" for w, x in why.most_common(5))
        print(f"  {FOOLISH.get(kind, kind):26}{n / len(rows):6.2f} {share:6} {why}")


DONE = 2 / 3  # orders that held had 94 % and more within a tile, those known broken 53 % at most
ENDED = 1 / 3  # orders off before the lines met
ENOUGH = 20  # intentions to tell a share by


def unfollowed(arm, base, pairs):
    """What to say of an arm whose AI didn't do as it meant. Told by kinds the arm changed"""
    mine, old = (intentions([r for p in pairs for r in p[i]]) for i in (1, 2))
    fights = [sum(bool(r.get("meant")) for p in pairs for r in p[i]) for i in (1, 2)]
    if not all(fights):
        return []
    out = []
    share = lambda t: t[1] / t[0]
    n, held, why = mine.get("order", (0, 0, {}))
    if n >= ENOUGH / 2 and held / n < 1 - ENDED:
        out.append(f"{arm.name}: the order ended by itself before the lines met in "
                   f"{100 * (1 - held / n):.0f} % of battles, look at its condition first: "
                   + ", ".join(f"{w} {x}" for w, x in why.most_common(3)))
    told = []
    for kind, t in mine.items():
        if kind in FOOLISH or kind in ("turns", "order", "on tile") or t[0] < ENOUGH:
            continue
        was = old.get(kind)
        # Of more or fewer of these, or done less often: that's what the arm is about
        if not was or abs(t[0] / fights[0] - was[0] / fights[1]) > 0.1 * was[0] / fights[1] \
                or share(t) < share(was) - 0.1:
            told.append((share(t), share(t) / share(was) if was and was[1] else share(t), kind, t))
    for s, _, kind, (n, _, why) in sorted(told, key=lambda x: x[0]):
        if s < DONE:
            out.append(f"{arm.name}: {kind} done in {100 * s:.0f} % only: "
                       + ", ".join(f"{w} {100 * x / n:.0f} %" for w, x in why.most_common(3)))
    if not told:
        return out
    m, e = differ(pairs, fallen)
    _, part, kind, _ = min(told, key=lambda x: x[1])
    best = (e - m) / part if part else math.inf
    # Done nearly as often as in the base, it's the move that gave nothing
    if part < 0.9 and e - m < SAVED <= best:
        out.append(f"{arm.name}: UNFOLLOWED, not NO: {kind} done by {100 * part:.0f} % saves "
                   f"{e - m:.2f} men at best, done by all maybe {best:.2f}, a rough guess: as if "
                   "the gain grew with the share")
    return out


# What a move may be switched by, each a block of rows
CONDITIONS = [
    lambda b: {"ours": "we attack", "theirs": "they attack"}[b["by"]],
    lambda b: f"day {b['level']:2}" if b["level"] in DAYS else f"level {b['level']:2}",
    lambda b: b["party"],
    lambda b: b["kind"],
    lambda b: b["land"],
]


def table(arms, battles, results):
    base, *others = arms
    for a in arms:
        fought = {}
        for of in results.values():
            fought = {**of[a.key], **fought}
        rs = [r for b in battles for (i, rep), r in fought.items()
              if i == b["id"] and rep < SCREEN_REP]
        if rs:
            print(f"{a.name}: {a.commit}, {a.key}; battles {len(rs)}, "
                  f"wins {100 * mean(rs, won):.0f} %, "
                  f"alive {mean(rs, lambda r: r['alive'] * won(r)):.1f}, "
                  f"rounds {mean(rs, lambda r: r['rounds']):.1f}, "
                  f"cut {sum(r['late'] for r in rs)}, stuck {sum(r['stuck'] for r in rs)}, "
                  f"with script errors {sum(r['errors'] > 0 for r in rs)}")
    if others:
        print("\nn even battles | wins | ×odds | men alive | health left, % "
              "| margin: share of ours alive minus theirs, %."
              "\nAgainst the base, 95 % intervals by battles, * is off zero")
    for a in others:
        pairs = compared(a, base, battles, results)
        rows = [("all", pairs)]
        for of in CONDITIONS:
            by = collections.defaultdict(list)
            for p in pairs:
                by[of(p[0])].append(p)
            if len(by) > 1:
                rows += sorted(by.items())
        print(f"\n== {a.name}")
        print("\n".join(line(*row) for row in rows))
        print("\nA battle's cost: " + " | ".join(name for name, _ in COSTS))
        print("\n".join(costs(*row) for row in rows))
    by = {b["id"] for b in battles}
    print("\nMeant and done, a fight")
    for a in arms:
        fought = {}
        for of in results.values():
            fought = {**of[a.key], **fought}
        show_meant(a.name, [r for (i, rep), r in fought.items() if i in by and rep < SCREEN_REP])
    for a in others:
        for warning in unfollowed(a, base, compared(a, base, battles, results)):
            print("!", warning)


# ---- series

LOOKS = 4
BOUND = 2.024  # O'Brien-Fleming, 4 looks, 5 % in all
SAVED, ODDS = 0.5, 1.3  # men a battle, odds of a win: about the same on even battles
fallen = lambda r: r["size"] - r["alive"]


def verdict(pairs, look):
    """Whether to stop at a look: men are surely saved or lost, or a useful gain is ruled out."""
    if len(pairs) < FEW:
        return None
    m, e = differ(pairs, fallen)
    top = odds([(sum(map(won, x)), len(x), sum(map(won, y)), len(y)) for _, x, y in pairs])[2]
    if e - m < SAVED or top < ODDS:
        return f"no use, at best {e - m:.2f} men saved and odds ×{top:.2f}"
    if look == LOOKS or not e:
        return None
    z, part = -quantile(len(pairs)) * m / e, look / LOOKS
    if abs(z) > BOUND / math.sqrt(part):
        return "better" if z > 0 else "worse"


def lacking(pairs):
    """What a series not stopped has told, and how many more fights would tell of SAVED men."""
    m, e = differ(pairs, fallen)
    fights = sum(len(x) for _, x, _ in pairs)
    more = math.ceil(fights * ((e / SAVED) ** 2 - 1))
    return f"men saved {-m:+.2f} ± {e:.2f}" + (
        f", ± {SAVED} takes some {more} more fights of it and the base each" if more > 0 else "")


def mixed(battles, w):
    """In such an order that each look sees kinds, sides and easy and hard ones alike."""
    stand = lambda b: sum(w.get(f, 0.0) for f in features(b))
    hard = lambda b: (-b.get("men", 0), math.log(b["res"]) - stand(b))
    by = collections.defaultdict(list)
    for b in battles:
        by[b["kind"], b["by"]].append(b)
    # The middle of each four by rank goes first, so that a part is no easier than the whole
    at = {b["id"]: ([2, 0, 1, 3][i % LOOKS], i) for bs in by.values()
          for i, b in enumerate(sorted(bs, key=hard))}
    return sorted(battles, key=lambda b: at[b["id"]])


def run(arms, bank, a, pins, env):
    base, *others = arms
    if not bank.only and len(bank.even(a.n)) < a.n * len(bank.kinds):
        bank.calibrate(base, a.n, pins, env, a.j)
    battles, stopped = mixed(bank.even(a.n), strengths(bank.fought())), {}
    for look in range(1, LOOKS + 1):
        now = battles[:math.ceil(len(battles) * look / LOOKS)]
        results = by_arm(env)
        going = [x for x in others if x.name not in stopped]
        reps = lambda x: range(max(a.base_reps, a.reps) if x is base else a.reps)
        lack = lambda x, b, of: [i for i in reps(x) if (b["id"], i) not in of[x.key]]
        # A pair whole in an older version is taken as it is, else both are fought in this one
        anew = {(x, b["id"]) for x in going or [base] for b in now
                if all(lack(x, b, of) or lack(base, b, of) for of in results.values())}
        todo = [(x, b, i) for x in [base, *going] for b in now
                if any((y, b["id"]) in anew for y in ([x] if x in going else going or [base]))
                for i in lack(x, b, results[env])]
        if going or not others:
            fight(todo, pins, env, a.j)
        results = by_arm(env)
        # The verdict on battles kept aside takes them all. Those of the game's own strength are
        # often won by any arm and hard ones lost, the first of them tell little
        for x in going if not (a.check or a.full or a.own or a.hard) else ():
            if v := verdict(compared(x, base, now, results), look):
                stopped[x.name] = f"{v}, stopped at {len(now)} battles of {len(battles)}"
                say(f"{x.name}: {stopped[x.name]}")
    results = by_arm(env)
    table(arms, battles, results)
    for x in others:
        pairs = compared(x, base, battles, results)
        if x.name not in stopped and len(pairs) > 1:
            stopped[x.name] = lacking(pairs)
        for warning in unfollowed(x, base, pairs) if x.name in stopped else ():
            stopped[x.name] += "; " + warning.removeprefix(f"{x.name}: ")
    for name, why in stopped.items():
        print(f"\n{name}: {why}")
    if a.log:
        with open(LOG, "a") as f:
            for x in others:
                pairs = compared(x, base, battles, results)
                _, *cells = line("", pairs).split(" | ")
                knobs = "&".join(f"{k}={v}" for k, v in x.knobs.items())
                f.write(f"| {time.strftime('%m-%d')} | {a.track} "
                        f"| {a.log}: `{x.name}` {x.commit} {knobs}"
                        f" over {base.commit}, {'kept aside' if a.check else 'usual'} battles, "
                        f"{', '.join(bank.kinds)}, stand {env} "
                        f"| {len(pairs)}, {sum(len(p[1]) for p in pairs)} fights "
                        f"| odds {cells[0]}, alive {cells[1]}, health {cells[2]}, margin {cells[3]}"
                        f"{'; ' + stopped[x.name] if x.name in stopped else ''} | - |\n")


def main():
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("cmd", choices=["run", "table", "trace", "calibrate", "strength", "pin"])
    ap.add_argument("arms", nargs="*")
    ap.add_argument("-n", type=int, default=16, help="even battles a kind")
    ap.add_argument("--kinds", help="of " + ", ".join(KINDS) + ", or all")
    ap.add_argument("--land", help=f"of {LANDS}, of nomads {LANDS_OF['nomads']}")
    ap.add_argument("--levels", help=f"of {LEVELS}, days {DAYS} for a start company")
    ap.add_argument("--party", help="of a kind's ones in KINDS, all by default")
    ap.add_argument("--reps", type=int, default=1, help="fights of a battle, other rolls each")
    ap.add_argument("--base-reps", type=int, default=3,
                    help="the same of the base, fought once for everybody, "
                    "not less than --reps")
    ap.add_argument("--check", action="store_true",
                    help="the battles kept aside: the verdict on what was tuned on the usual ones")
    ap.add_argument("--skip", metavar="FILE",
                    help="battles to leave out, their ids: a verdict is told by those not seen yet")
    ap.add_argument("--only", metavar="FILE", help="just these battles, their ids")
    ap.add_argument("--own", action="store_true",
                    help="against parties as strong as the game makes them")
    ap.add_argument("--hard", action="store_true",
                    help=f"even battles against foes ×{HARD} as strong")
    ap.add_argument("--full", action="store_true", help="don't stop early")
    ap.add_argument("--log", help="what is tried: a row for it in log.md")
    ap.add_argument("--track", default="-")
    ap.add_argument("--env", default="engine", choices=["engine", "game"],
                    help="for trace: the original game must fight as the engine does")
    ap.add_argument("-j", default="4",
                    help="threads at most, a series starts with 4 free; or 'short': the lane of "
                         "quick tries, 2 minutes at most; or 'x1': there, engine only")
    a = ap.parse_args()
    if a.j == "x1" and a.env == "game":
        ap.error("no original game on x1")
    a.kinds = a.kinds or ("start" if a.own else "start,bandits")
    a.kinds = ",".join(KINDS) if a.kinds == "all" else a.kinds
    if a.cmd == "pin":
        return print(pin())
    pins, env = common(a.check)
    bank = Bank(a)
    if a.cmd == "strength":
        for k, v in sorted(strengths(bank.fought()).items()):
            print(f"{k:28} {math.exp(v):.0f}" if k[0].isupper() else f"{k:28} ×{math.exp(v):.2f}")
        return
    arms = [Arm(s) for s in a.arms]
    if not arms or len({x.key for x in arms}) < len(arms):
        sys.exit("arms are the same or none: " + ", ".join(f"{x.name} {x.key}" for x in arms))
    if a.cmd == "calibrate":
        return bank.calibrate(arms[0], a.n, pins, env, a.j)
    if a.cmd == "table":
        return table(arms, bank.even(), by_arm(env))
    (trace if a.cmd == "trace" else run)(arms, bank, a, pins, env)


if __name__ == "__main__":
    main()
