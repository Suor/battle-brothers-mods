import base
import mod

# A translation, then the mods it covers, from bbtales/mods/
TRANSLATIONS = [
    ("rosetta_ru.nut", "mod_reforged_core-0.10.0.zip"),
    ("msu_ru.nut", "mod_msu-1.9.0.zip"),
    ("dynamic_perks_ru.nut", "mod_dynamic_perks-0.5.1.zip"),
    ("nested_tooltips_ru.nut", "mod_nested_tooltips-0.5.7.zip"),
    ("upd_ru.nut", "mod_unified_perk_descriptions-0.1.2.zip"),
]


def check():
    base.test()
    for name, *paths in TRANSLATIONS:
        base.rosetta(f"translate_reforged/{name}", *[mod.ROOT / "bbtales/mods" / p for p in paths])
