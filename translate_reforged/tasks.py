import base
import mod

# A translation, then the mods it covers, from bbtales/mods/
TRANSLATIONS = [
    ("rosetta_ru.nut", "mod_reforged_core-0.10.0.zip"),
]


def check():
    base.test()
    for name, *paths in TRANSLATIONS:
        base.rosetta(f"translate_reforged/{name}", *[mod.ROOT / "bbtales/mods" / p for p in paths])
