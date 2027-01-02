"""Tasks for all my mods, the sibling repos too: ../tasks.py links here."""
import fcntl
import os
import re
import shlex
import shutil
import socket
import subprocess
import sys
from pathlib import Path

import base
import config
import mod
from build import git, has_repo, installed, is_known, run

MODS = Path(__file__).parent  # mods/ or its worktree
SCRIPTS = MODS / "_scripts"
RULE = "--------------------------- {} ---------------------------------"
SKIP = {"_includes", "tmp", "hook_check", "fix_reforged", "mod_vap", "stupid_game", "camps_LPE",
        "more_blood", "renamer", "_scripts", "__pycache__"}


def include():
    """copy INCLUDES from _includes/ as i_<mod>_<file>"""
    for name in mod.INCLUDES:
        src_dir = MODS / "_includes" / name
        for src in (p for p in src_dir.rglob("*") if p.is_file()):
            dst = mod.DIR / src.relative_to(src_dir).with_name(f"i_{mod.MOD_NAME}_{src.name}")
            if dst.exists() and src.stat().st_mtime <= dst.stat().st_mtime:
                continue
            print(f"COPY {src} -> {dst}")
            dst.parent.mkdir(parents=True, exist_ok=True)
            data = src.read_bytes()
            if src.suffix in {".nut", ".js", ".css"}:
                data = data.replace(b"<mod_name>", mod.MOD_NAME.encode())
            dst.write_bytes(data)
            shutil.copymode(src, dst)
        print(f"Include {name}")


def test():
    """check syntax and run test.nut"""
    mod.tasks["include"]()
    base.test()


def clean():
    """remove the *_MODIFIED.zip and included files"""
    base.clean()
    if mod.INCLUDES:
        for p in mod.DIR.rglob("i_*"):
            p.unlink()


def install():
    """check and put the mod into the game's data dir; in mods/ see install_all"""
    if mod.MOD_NAME:
        base.install()
    else:
        install_all()


def install_all():
    """reinstall the _TMP zips in the game whose sources changed, all with FORCE=1

    A mod not installed stays so. A release of ours or one we patch in 3rdparty/ gives way to
    our build, unless it's newer than the sources.
    """
    done, fresh, busy = [], 0, 0

    def make(dir):
        print(RULE.format(dir.name), flush=True)
        # Some authors' mods install in a way of their own
        own = dir in others and (dir / "Makefile").exists()
        run(*(["make", "-sC", dir] if own else [sys.executable, mod.ROOT / "bb.py", "-d", dir]),
            "install", stdin=subprocess.DEVNULL)

    others = sorted(p.parent.parent for p in mod.ROOT.glob("3rdparty/*/scripts/!mods_preload"))
    # Of several patched variants of a mod, as English and Russian, the installed one stays
    variants = {f"mod_{d.name.removeprefix('mod_')}_TMP.zip" for d in others}
    siblings = [mod.ROOT / d for d in ("stdlib", "rosetta", "xbe", "vibe", "cpack", "live_console",
                                       "bb-translations",
                                       os.environ.get("AUTOPILOT", "autopilot"))]
    for dir in [*sorted(p.parent for p in MODS.glob("*/Makefile")), *siblings, *others]:
        if not dir.exists():
            continue
        mod.set_dir(dir)
        find = lambda: next(iter(installed("mod_" + mod.MOD_NAME) or installed(mod.MOD_NAME)), None)
        path = find()
        copies = [p for p in base.copies() if p != path]
        if not path and not ((dir not in others or is_patched())
                             and any(is_known(p) for p in copies if p.name not in variants)):
            continue
        if packs := [p.name for p in copies if base.is_pack(p)]:
            print(f"SKIP {dir.name}, it's in a pack with other mods: " + ", ".join(packs))
            continue
        if any(map(base.in_use, copies)):
            busy += 1
            continue
        files = [f for d in mod.SOURCES for f in [dir / d, *(dir / d).rglob("*")] if f.is_file()]
        built = path.stat().st_mtime if path else 0
        # A file synced from the other laptop keeps its old mtime, its ctime is when it came
        current = not copies and all(max(f.stat().st_mtime, f.stat().st_ctime) <= built
                                     for f in files)
        if current and not (os.environ.get("FORCE") or os.environ.get("REBUILD")):
            fresh += 1
            continue
        make(dir)
        path = find()
        path.touch()
        done.append(path.name)
    mod.set_dir(MODS)

    if done:
        print("Installed:", *done, sep="\n    ")
    parts = [(len(done), "installed"), (fresh, "up to date"),
             (busy, "NOT REPLACED, the game is running")]
    print("DONE: " + ", ".join(f"{n} mod{'s' * (n != 1)} {what}" for n, what in parts if n))


HEALTH = Path("~/.cache/bbm-health").expanduser()


def health():
    """load my last campaign with all the mods as install would leave them, the game isn't touched

    In both the engine and the original game. The mods are those of the data dir, ours built anew,
    run in a worktree of mods/ or Autopilot from it.
    HEALTH_FROM=<host> in .env takes the mods and the campaign from there by ssh.
    """
    HEALTH.mkdir(parents=True, exist_ok=True)
    lock = open(HEALTH / "lock", "w")
    fcntl.flock(lock, fcntl.LOCK_EX)
    data = HEALTH / "data"
    _fetch_played(data)
    shutil.rmtree(HEALTH / "replaced_mods", ignore_errors=True)
    autopilot = mod.DIR if mod.DIR.name.startswith("autopilot_wt_") else mod.ROOT / "autopilot"
    of = f"{MODS} and {autopilot}"
    print(f"The mods are of {of}", flush=True)
    # A build of another worktree may be newer than the files here
    built_of = HEALTH / "built_of"
    same = built_of.exists() and built_of.read_text() == of
    built_of.unlink(missing_ok=True)
    run(sys.executable, mod.ROOT / "bb.py", "-d", MODS, "install", stdin=subprocess.DEVNULL,
        env=os.environ | {"DATA_DIR": str(data), "AUTOPILOT": str(autopilot)}
        | ({} if same else {"REBUILD": "1"}))
    built_of.write_text(of)
    tale = [sys.executable, mod.ROOT / "bbtales/bbtales.py", "--data", data,
            SCRIPTS / "tale_health.nut", "--env"]
    print("Loading the campaign, the original game may take a couple of minutes")
    runs = {name: subprocess.Popen([*tale, env], stdin=subprocess.DEVNULL,
                                   env=os.environ | {"PYTHONUNBUFFERED": "1"},
                                   stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
            for name, env in (("engine", "ui"), ("original game", "game"))}
    for name, p in runs.items():
        print(RULE.format(name), flush=True)
        while chunk := p.stdout.read1():
            sys.stdout.buffer.write(chunk)
            sys.stdout.flush()
        p.wait()
    if bad := [name for name, p in runs.items() if p.returncode]:
        sys.exit("BROKEN in the " + " and the ".join(bad))
    print("HEALTHY")


# The data dir and the last campaign, those fetched before if HEALTH_FROM is offline
def _fetch_played(to):
    data, host = config.data_dir(), config.value("HEALTH_FROM")
    if host and _is_here(host):
        host = None
    saves = (data.parents[2] / f"compatdata/{config.APPID}/pfx/drive_c/users/steamuser"
             / "Documents/Battle Brothers/savegames")
    find = f"cd {shlex.quote(str(saves))} && ls -t *.sav | grep -v '^MSU#' | head -1"
    shell = ["ssh", "-o", "ConnectTimeout=5", host] if host else ["sh", "-c"]
    p = subprocess.run([*shell, find], stdin=subprocess.DEVNULL, capture_output=True, text=True)
    campaign = p.stdout.rstrip("\n")
    if not campaign:
        if not host or not (HEALTH / "campaign.sav").exists():
            sys.exit(f"No campaign in {saves}{f' on {host}' if host else ''} {p.stderr}")
        print(f"WARNING: {host} is offline, its mods and campaign are those fetched before")
        return
    print(f"Campaign: {campaign}")
    root = f"{host}:" if host else ""
    # Files same here are linked, not copied: vanilla's archives are 1.6 GB
    run("rsync", "-a", "--delete", "--include=/*.zip", "--include=/*.dat", "--include=/gfx/***",
        "--exclude=*", f"--link-dest={data}", f"{root}{data}/", f"{to}/")
    run("rsync", "-a", f"{root}{saves / campaign}", HEALTH / "campaign.sav")


# .env may be shared with that host
def _is_here(host):
    p = subprocess.run(["ssh", "-G", host], capture_output=True, text=True)
    return f"hostname {socket.gethostname()}\n" in p.stdout


# Has our commits on its main branch: a clone made for a PR is on a branch of its own
def is_patched():
    main = git("rev-parse", "--abbrev-ref", "origin/HEAD").strip().removeprefix("origin/")
    return (has_repo() and main in {"HEAD", git("branch", "--show-current").strip()}
            and bool(git("rev-list", "-1", "HEAD", "--not", "--remotes=origin", "--tags")))


def update_all():
    """do install_all"""
    install_all()


def upload():
    """make a release zip and upload it to Nexus"""
    mod.tasks["zip"]()
    run(sys.executable, SCRIPTS / "nexus.py", "upload")


def status():
    """list my mods with unreleased commits or uncommitted changes"""
    for d, log, dirty in unreleased():
        parts = [f"{len(log)} commit{'s' * (len(log) > 1)}"] * bool(log)
        parts += ["uncommited"] * bool(dirty)
        if parts:
            print(f"{d + ':':21} {' + '.join(parts)}")


def cl():
    """list my mods' unreleased commits, for the changelogs"""
    rows = list(unreleased())
    for d, log, _ in rows:
        if log:
            print(RULE.format(d), *log, sep="\n")
    print(RULE.format("UNCOMMITED"))
    print(*[f"{d} ({len(dirty)})" for d, _, dirty in rows if dirty])


def unreleased():
    def git(*args):
        return subprocess.run(["git", *args], cwd=MODS, capture_output=True,
                              text=True).stdout.splitlines()

    for d in sorted(p.name for p in MODS.iterdir() if p.is_dir() and p.name[0] != "."):
        if d in SKIP:
            continue
        log = []
        for line in git("log", "--pretty=%s %d", "--", d, *[f":(exclude){d}/{f}" for f in (
                "tales", "README.md", "mocks.nut", "test.nut")]):
            if re.search(r"\btag:", line):
                break
            if ":" in line and not re.search("README|CHANGELOG|Makefile", line):
                log.append(line)
        yield d, log, git("status", "--porcelain", "--", d)
