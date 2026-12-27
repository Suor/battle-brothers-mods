// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_elite_few@dev mod_rosetta@dev stdlib@dev
// include: lib/helpers.nut
// langs: ru

test("ru: the settings", function (t) {
    local panel = ::EliteFew.Mod.ModSettings.getPanel().getUIData([]);
    local page = panel.pages[0];
    t.eq([panel.name, page.name], ["Отборные бойцы", "Общее"]);
    t.eq(page.settings.filter(@(_, s) s.type != "Divider").map(@(s) s.name), [
        "Шанс на мастера", "Шанс в событиях и контрактах", "Мастера среди рабов",
        "Влияние на игру", "Учитывать в силе отряда", "Без сомнительных черт"
    ]);
    local labels = page.settings[0].labels;
    t.eq([labels[0], labels.top()], ["нет", "все"]);
    t.eq(::EFT.with({multiplier = "all"}, @() ::EliteFew.conf("multiplier")), "all",
        "the value itself stays English");
});

test("ru: the setting tooltips", function (t) {
    local function tip(_id) {
        return ::TooltipScreen.getTooltipEvents().onQueryMSUTooltipData({modId = "mod_msu",
            elementId = "ModSettings.Element.Tooltip", elementModId = "mod_elite_few",
            settingsElementId = _id})[1].text;
    }
    t.eq(["eventMultiplier", "allowSlaves", "adjustStrength", "excludeDubious"].map(tip), [
        "То же, что шанс на мастера, но для бойцов из событий и контрактов."
            + "\n\n[color=#8f1e1e]все[/color] - все бойцы из событий будут мастерами.",
        "Пока это выключено, непрощённые никогда не становятся мастерами",
        "Мастера увеличивают силу отряда. От неё зависят враги: они будут приходить большим числом",
        "То есть таких, что плохи не во всём, как 'Толстяк' или 'Непоседа'"
    ]);
    t.eq(split(tip("multiplier"), "\n")[0],
        "Обычный боец окажется мастером с шансом N из 100, с хорошей предысторией шанс немного выше.");
});

test("ru: the master trait's tooltip", function (t) {
    local bro = ::EFT.with({multiplier = "all"}, @() ::Tales.recruit());
    local texts = ::TooltipScreen.getTooltipEvents()
        .onQueryStatusEffectTooltipData(bro.getID(), "trait.master").map(@(r) r.text);
    t.eq(texts, ["Мастер", "Второго такого не сыскать: почти любое дело спорится в руках.",
        "[color=" + ::Const.UI.Color.PositiveValue + "]+5[/color] к инициативе",
        "[color=" + ::Const.UI.Color.NegativeValue + "]+9[/color] к плате в день"]);
});
