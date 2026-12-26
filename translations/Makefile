MOD_NAME = hackflows_translations
TAG_NAME = trans
URL = https://www.nexusmods.com/battlebrothers/mods/1351
SOURCES = scripts hackflows_translations ui

include ../Makefile.common

check: test
	@set -e
	rosetta -qc hackflows_translations/champion_beasts.nut  ~/projects/bbm/3rdparty/champion_beasts
	rosetta -qc hackflows_translations/settlement_prices_tooltip.nut ~/projects/bbm/3rdparty/settlement_prices_tooltip
	rosetta -qc hackflows_translations/background_bonuses.nut ~/projects/bbm/3rdparty/BackgroundBonuses
	rosetta -qc hackflows_translations/swifter.nut ~/projects/bbm/3rdparty/swifter
	rosetta -qc hackflows_translations/swifter.nut ~/projects/bbm/3rdparty/swifter_1.1.3
	rosetta -qc hackflows_translations/prepare_for_battle.nut ~/projects/bbm/3rdparty/prepare_for_battle
	rosetta -qc hackflows_translations/shield_damage.nut ~/projects/bbm/3rdparty/shield_damage/scripts
	rosetta -qc hackflows_translations/the_shorn.nut ~/projects/bbm/3rdparty/the_shorn ~/projects/bbm/3rdparty/the_shorn_legends ~/projects/bbm/3rdparty/the_shorn_ssu
	rosetta -qc hackflows_translations/resist_fx_resilient.nut ~/projects/bbm/3rdparty/tnf_resistFXResilient
	rosetta -qc hackflows_translations/crock_pot.nut ~/projects/bbm/3rdparty/crock_pot
	rosetta -qc hackflows_translations/pandoras_hobby.nut ~/projects/bbm/3rdparty/pandoras_hobby/scripts ~/projects/bbm/3rdparty/pandoras_hobby/mod_pandoras_hobby
	rosetta -qc hackflows_translations/blazing_deserts_plus.nut ~/projects/bbm/3rdparty/blazing_deserts_plus
	rosetta -qc hackflows_translations/turn_it_in.nut ~/projects/bbm/3rdparty/turn_it_in
	rosetta -qc hackflows_translations/modular_vanilla.nut ~/projects/bbm/3rdparty/mod_modular_vanilla/mod_modular_vanilla/hooks
