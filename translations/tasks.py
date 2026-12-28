import base
import mod

# A translation, then the mods it covers, from 3rdparty/
TRANSLATIONS = [
    ("champion_beasts.nut", "champion_beasts"),
    ("settlement_prices_tooltip.nut", "settlement_prices_tooltip"),
    ("background_bonuses.nut", "BackgroundBonuses"),
    ("swifter.nut", "swifter"),
    ("swifter.nut", "swifter_1.1.3"),
    ("prepare_for_battle.nut", "prepare_for_battle"),
    ("shield_damage.nut", "shield_damage/scripts"),
    ("the_shorn.nut", "the_shorn", "the_shorn_legends", "the_shorn_ssu"),
    ("resist_fx_resilient.nut", "tnf_resistFXResilient"),
    ("crock_pot.nut", "crock_pot"),
    ("pandoras_hobby.nut", "pandoras_hobby/scripts", "pandoras_hobby/mod_pandoras_hobby"),
    ("blazing_deserts_plus.nut", "blazing_deserts_plus"),
    ("turn_it_in.nut", "turn_it_in"),
    ("modular_vanilla.nut", "mod_modular_vanilla"),
    ("msu.nut", "msu-1.9.0"),
    ("nested_tooltips.nut", "nested-tooltips"),
    ("dynamic_perks.nut", "Dynamic-Perks-Framework"),
    ("upd.nut", "upd"),
]


def check():
    base.test()
    for name, *paths in TRANSLATIONS:
        base.rosetta(f"hackflows_translations/{name}", *[mod.ROOT / "3rdparty" / p for p in paths])
