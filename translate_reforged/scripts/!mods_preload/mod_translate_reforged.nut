local mod = ::TranslateReforged <- {
    ID = "mod_translate_reforged"
    Name = "Translate Reforged"
    Version = "0.1.0"
}
local mh = mod.mh <- ::Hooks.register(mod.ID, mod.Version, mod.Name);
mh.require("mod_rosetta >= 0.7.0", "mod_reforged >= 0.10.0", "mod_hackflows_translations >= 0.6.0");

mh.queue(">mod_hackflows_translations", "<mod_reforged", function () {
    if (::Rosetta.active != "ru") return;
    ::include("translate_reforged/rosetta_ru");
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
