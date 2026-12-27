// Reforged finds the texts of the game to drop or replace by their English phrases, so under its
// hooks the Russian ones are turned into them.
local mh = ::TranslateReforged.mh;

local function putEnglish(_tooltip, _id, _ru, _en) {
    foreach (entry in _tooltip)
        if (entry.id == _id && "text" in entry) entry.text = ::std.Str.replace(entry.text, _ru, _en);
    return _tooltip;
}

mh.hook("scripts/skills/actives/throw_smoke_bomb_skill", function (q) {
    q.getTooltip = @(__original) function () {
        return putEnglish(__original(), 5, "Увеличивает защиту в дальнем бою на ",
            "Increases Ranged Defense by ");
    }
});
mh.hook("scripts/skills/actives/cleave", function (q) {
    q.getTooltip = @(__original) function () {
        return putEnglish(__original(), 8, "Вызывает кровотечение", "bleeding damage per turn");
    }
});
mh.hook("scripts/ambitions/ambition", function (q) {
    q.getButtonTooltip = @(__original) function () {
        return putEnglish(__original(), 6,
            "Ваша известность увеличится, что в свою очередь откроет доступ к новым,"
                + " более выгодным контрактам.",
            "Your Renown will increase, which means higher pay for contracts and potentially"
                + " unlocking new types of contracts.");
    }
});
mh.hook("scripts/entity/world/location", function (q) {
    q.getTooltip = @(__original) function () {
        return putEnglish(__original(), 20, "Неизвестный враг", "Unknown garrison");
    }
});
mh.hook("scripts/ui/screens/tooltip/tooltip_events", function (q) {
    q.general_queryUIElementTooltipData = @(__original) function (_entityId, _elementId, _owner) {
        local ret = __original(_entityId, _elementId, _owner);
        if (_elementId == "character-stats.Bravery")
            putEnglish(ret, 2, "Смотри также: Боевой дух.", "See also: Morale.");
        return ret;
    }
});
