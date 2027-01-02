// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_translate_reforged@dev mod_hackflows_translations@dev mod_rosetta@dev stdlib@dev
//       mod_reforged[default]==0.10.1
// langs: ru
// needs: ui

test("titles of the character screen's and the hire dialog's perks are Russian", function (t) {
    local titles = @(_module) "(function () { var m = new " + _module + ";"
        + "m.createDIV($('<div/>'));"
        + " return m.mContainer.find('.name').map(function () { return $(this).text(); })"
        + ".get().filter(function (s) { return /Perk|авык/.test(s); }); })()";
    t.eq(t.js(titles("WorldTownScreenHireDialogModule(null)")), ["Навыки", "Группы навыков"]);
    t.eq(t.js(titles("CharacterScreenPerksModule(null, {addListener: function () {}})")),
        ["Группы навыков"]);
});

test("the pause message is Russian", function (t) {
    t.eq(t.js("(function () { var got, s = Object.create(TacticalScreen.prototype);"
        + "var div = function () { return {html: function (h) { this.h = h; }}; };"
        + "s.mRF_PausedDiv = div(); s.mRF_PausedSpacebarDiv = div();"
        + "s.mRF_PausedWrapper = {removeClass: function () {}};"
        + "s.RF_showMessage({Header: 'Paused', Subheader: '(Press Shift+P to unpause)'});"
        + "got = [s.mRF_PausedDiv.h, s.mRF_PausedSpacebarDiv.h];"
        + "s.RF_showMessage({Header: 'Paused', Subheader: null});"
        + "return got.concat(s.mRF_PausedSpacebarDiv.h); })()"),
        ["Пауза", "(Shift+P – продолжить)", null]);
});

test("choices of settings are Russian, their values stay as Reforged compares them", function (t) {
    ::MSU.SettingsScreen.show(::MSU.SettingsFlags.World);
    yield t.untilJs("Screens.ModSettingsScreen.mOrderedPanels.length > 0");
    // Of every choice of every setting: its label if there is any English in it, its value if wrong
    t.eq(t.js("(function (screen) {"
        + "var panel = screen.getPanel('mod_reforged'), seen = 0, bad = [];"
        + "screen.switchToPanel(panel);"
        + "panel.pages.forEach(function (page) {"
        + "  screen.switchToPage(panel, page);"
        + "  screen.mActiveSettings.forEach(function (setting) {"
        + "    if (!(setting instanceof EnumSetting)) return;"
        + "    setting.data.array.forEach(function () {"
        + "      seen++;"
        + "      if (/[A-Za-z]/.test(setting.button.text())) bad.push(setting.button.text());"
        + "      if (setting.data.value !== setting.data.array[setting.idx])"
        + "        bad.push(setting.data.value);"
        + "      setting.cycle(true); });"
        + "  }); });"
        + "return [seen > 28, bad]; })(Screens.ModSettingsScreen)"), [true, []]);
});
