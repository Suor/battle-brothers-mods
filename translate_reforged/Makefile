MOD_NAME = translate_reforged
TAG_NAME = tref
SOURCES = scripts translate_reforged ui

include ../Makefile.common

MODS = ~/projects/bbm/bbtales/mods

check: test
	@set -e
	rosetta -qc translate_reforged/rosetta_ru.nut $(MODS)/mod_reforged_core-0.10.0.zip
	rosetta -qc translate_reforged/msu_ru.nut $(MODS)/mod_msu-1.9.0.zip
	rosetta -qc translate_reforged/dynamic_perks_ru.nut $(MODS)/mod_dynamic_perks-0.5.1.zip
	rosetta -qc translate_reforged/nested_tooltips_ru.nut $(MODS)/mod_nested_tooltips-0.5.7.zip
	rosetta -qc translate_reforged/upd_ru.nut $(MODS)/mod_unified_perk_descriptions-0.1.2.zip
