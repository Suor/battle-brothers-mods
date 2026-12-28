import base
import mod

# A translation, then the mods it covers, from 3rdparty/
TRANSLATIONS = [
    ("rosetta_ru.nut", "reforged"),
]


def check():
    base.test()
    for name, *paths in TRANSLATIONS:
        base.rosetta(f"translate_reforged/{name}", *[mod.ROOT / "3rdparty" / p for p in paths])
