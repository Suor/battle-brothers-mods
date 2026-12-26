"""originals.py DATA_DIR DIR...: print "dir<TAB>zip" for each zip in DATA_DIR that a dir patches.

It is told by contents: all the scripts of the zip are in the dir's git history, so a release newer
than the patched one is left alone.
"""
import hashlib, subprocess, sys, zipfile
from pathlib import Path

PRELOAD = "scripts/!mods_preload/"


def git(dir, *args, **kw):
    return subprocess.run(["git", "-C", dir, *args], capture_output=True, text=True, **kw).stdout


def blob(data):
    return hashlib.sha1(b"blob %d\0" % len(data) + data).hexdigest()


def main(data_dir, dirs):
    preloads = {d: {f for f in git(d, "ls-files", "-z").split("\0") if f.startswith(PRELOAD)}
                for d in dirs}
    for path in sorted(Path(data_dir).glob("*.zip")):
        if path.name.endswith("_TMP.zip"):
            continue
        with zipfile.ZipFile(path) as z:
            names = {n for n in z.namelist() if n.endswith(".nut")}
            for d in dirs:
                if not preloads[d] & names:
                    continue
                shas = "\n".join(blob(z.read(n)) for n in names)
                if "missing" not in git(d, "cat-file", "--batch-check", input=shas):
                    print(d, path, sep="\t")


main(sys.argv[1], sys.argv[2:])
