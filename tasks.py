"""Tasks for all my mods, the sibling repos too: ../tasks.py links here."""
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

import base
import config
import mod
from build import installed, run

MODS = mod.ROOT / "mods"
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


# Besides the name of its zip, live.py needs a mod's build inside the game
def extra_files(build):
    id = mod.zip_name()
    # The game takes all after the first dot for the extension
    name = f"scripts/!mods_preload/zz_build_{id.replace('.', '_')}.nut"
    return {name: 'if (!("_HackflowBuilds" in getroottable())) ::_HackflowBuilds <- {};\n'
                  f'::_HackflowBuilds["{id}"] <- "{build}";\n'}


def install():
    """check and put the mod into the game's data dir; in mods/ see install_all"""
    if mod.MOD_NAME:
        base.install()
    else:
        install_all()


def install_all():
    """reinstall the _TMP zips in the game whose sources changed, all with FORCE=1

    A mod not installed stays so. A release we patch in 3rdparty/ gives way to our build and goes to
    replaced_mods/ next to the data dir.
    """
    data = config.data_dir()
    done, fresh, busy = [], 0, 0

    def make(dir):
        print(RULE.format(dir.name), flush=True)
        run("make", "-sC", dir, "install", stdin=subprocess.DEVNULL)

    makefiles = sorted((mod.ROOT / "3rdparty").glob("*/Makefile"))
    fixed = [m.parent for m in makefiles if re.search("MOD_NAME.*_FIXED", m.read_text())]
    rows = subprocess.run([sys.executable, SCRIPTS / "originals.py", data, *fixed],
                          capture_output=True, text=True, check=True).stdout.splitlines()
    for dir, path in ((Path(p) for p in row.split("\t")) for row in rows):
        # The game reads gfx from the zips it has open
        if subprocess.run(["fuser", "-s", path]).returncode == 0:
            print(f"Close the game to replace {path.name}")
            busy += 1
            continue
        make(dir)
        replaced = data.parent / "replaced_mods"
        replaced.mkdir(exist_ok=True)
        run("mv", "--backup=numbered", path, replaced)
        done.append(f"{dir.name} instead of {path.name}")

    siblings = [mod.ROOT / d for d in ("stdlib", "rosetta", "xbe", "vibe", "cpack")]
    for dir in [*sorted(p.parent for p in MODS.glob("*/Makefile")), *siblings,
                *(m.parent for m in makefiles)]:
        if not (dir / "Makefile").exists():
            continue
        mod.set_dir(dir)
        find = lambda: next(iter(installed("mod_" + mod.MOD_NAME) or installed(mod.MOD_NAME)), None)
        path = find()
        if not path:
            continue
        files = [f for d in mod.SOURCES for f in [dir / d, *(dir / d).rglob("*")] if f.is_file()]
        built = path.stat().st_mtime
        if not os.environ.get("FORCE") and all(f.stat().st_mtime <= built for f in files):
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
