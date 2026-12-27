// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_translate_reforged@dev mod_rosetta@dev stdlib@dev mod_reforged[default]==0.10.0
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

test("labels of MSU's settings screen are Russian", function (t) {
    ::MSU.SettingsScreen.show(::MSU.SettingsFlags.Main);
    local screen = "Screens.ModSettingsScreen.mContainer";
    yield t.untilJs(screen + ".find('.button-1-text-font, .label').length > 0");
    t.eq(t.js(screen + ".text().match(/Cancel|Reset|Apply|Save|Select a Mod|Mod Settings/g)"),
        null);
});

test("labels of the overview of perks are Russian", function (t) {
    t.eq(t.js("(function () { var s = new DynamicPerksOverviewScreen(); s.createDIV($('<div/>'));"
        + "return s.mContainer.text().match(/[A-Za-z][A-Za-z ]+/g); })()"), null);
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
