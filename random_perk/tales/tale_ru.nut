// mode: menu
// mods: mod_random_perk@dev mod_msu mod_rosetta@dev stdlib@dev
// langs: ru

test("ru: the settings and the roll button's tooltip", function (t) {
    local panel = ::RandomPerk.Mod.ModSettings.getPanel().getUIData([]);
    local page = panel.pages[0];
    t.eq([panel.name, page.name], ["Случайный навык", "Общее"]);
    t.eq(page.settings.map(@(s) s.name),
        ["Навыков на выбор", "Особые шансы", "Предпочитать группы"]);

    t.eq(panel.pages[1].settings.map(@(s) s.name), ["Вытянуть навык"]);

    local function tip(_data) {
        return ::TooltipScreen.getTooltipEvents().onQueryMSUTooltipData(_data)
            .map(@(r) "text" in r ? r.text : null);
    }
    local function settingTip(_id) {
        return tip({modId = "mod_msu", elementId = "ModSettings.Element.Tooltip",
            elementModId = "mod_random_perk", settingsElementId = _id})[1];
    }
    t.eq(["choices", "special", "groups", "roll"].map(settingTip), [
        "Сколько навыков предлагается за раз.",
        "Некоторые навыки выпадают чаще: одни всегда, как навыки на броню, другие в зависимости "
            + "от снаряжения и уже изученных навыков.",
        "Каждый навык бойца повышает шанс остальных навыков той же группы.",
        "На экране навыков предлагает случайные навыки, из которых можно выбрать один."
    ]);
    t.eq(tip({modId = "mod_random_perk", elementId = "RollButton"}), ["Вытянуть навык",
        "Судьба предлагает навыки, которые этот боец может изучить сейчас, выберите один из них."]);
});
