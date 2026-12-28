local mod = ::HackflowsTranslations <- {
    ID = "mod_hackflows_translations"
    Name = "Hackflow's Translations"
    Version = "0.6.0"
    // FIX: add nexus, github urls and set up MSU update thing (only if MSU is present, not require it)
}
local mh = mod.mh <- ::Hooks.register(mod.ID, mod.Version, mod.Name);
mh.require("mod_rosetta >= 0.7.0");
mh.queue(function() {
    ::include("hackflows_translations/champion_beasts");
    ::include("hackflows_translations/settlement_prices_tooltip");
    ::include("hackflows_translations/background_bonuses");
    ::include("hackflows_translations/swifter");
    ::include("hackflows_translations/prepare_for_battle");
    ::include("hackflows_translations/shield_damage");
    ::include("hackflows_translations/the_shorn");
    ::include("hackflows_translations/resist_fx_resilient");
    ::include("hackflows_translations/crock_pot");
    ::include("hackflows_translations/pandoras_hobby");
    ::include("hackflows_translations/modular_vanilla");
});
// Their code comes before what we add to it. Not in the bucket above: they may wait for Reforged,
// and it for its translation, which waits for us.
mh.queue("<mod_compact_combat_log", function() {
    ::include("hackflows_translations/blazing_deserts_plus");
    ::include("hackflows_translations/compact_combat_log");
}, ::Hooks.QueueBucket.Late);
// Reforged composes its texts of theirs as it loads
mh.queue(">mod_msu", "<mod_reforged", function() {
    ::include("hackflows_translations/msu");
    ::include("hackflows_translations/nested_tooltips");
    ::include("hackflows_translations/dynamic_perks");
    ::include("hackflows_translations/upd");
});
// Of the patterns matching a string the first added wins, and theirs is a wider "Return to <town>"
mh.queue("<mod_cpack", function() {
    ::include("hackflows_translations/turn_it_in");
});
