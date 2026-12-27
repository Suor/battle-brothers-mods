local mod = ::TranslateReforged <- {
    ID = "mod_translate_reforged"
    Name = "Translate Reforged"
    Version = "0.1.0"
}
local mh = mod.mh <- ::Hooks.register(mod.ID, mod.Version, mod.Name);
mh.require("mod_rosetta >= 0.7.0", "mod_reforged >= 0.10.0");

mh.queue("<mod_reforged", function () {
    if (::Rosetta.active != "ru") return;
    foreach (file in ["msu_ru", "nested_tooltips_ru", "dynamic_perks_ru", "upd_ru", "rosetta_ru"])
        ::include("translate_reforged/" + file);
    ::include("translate_reforged/vanilla_phrases");
});
mh.queue(">mod_reforged", function () {
    if (::Rosetta.active != "ru") return;
    ::include("translate_reforged/hooks");
    ::Hooks.registerLateJS("ui/mods/translate_reforged/labels.js");
});
// Reforged makes its connection to JS in this bucket
mh.queue(">mod_reforged", function () {
    if (::Rosetta.active != "ru") return;
    local connection = ::Reforged.UI.JSConnection;
    local query = connection.queryItemComparisonTooltip;
    connection.queryItemComparisonTooltip <- function (_data) {
        local ret = query.call(this, _data);
        if (ret != null) ret.Tooltip = ::Rosetta.translateTooltip(ret.Tooltip);
        return ret;
    }
}, ::Hooks.QueueBucket.AfterHooks);
