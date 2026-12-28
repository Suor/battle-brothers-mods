// mode: menu
// mods: mod_hackflows_translations@dev mod_rosetta@dev stdlib@dev mod_msu[default]==1.9.0
// langs: ru
// needs: ui

test("MSU's button in the main menu is Russian", function (t) {
    yield t.untilJs("$('.main-menu-module .button-1-text-font, .main-menu-module .label').length > 0");
    t.eq(t.js("$('.main-menu-module').text().match(/Mod Options|Настройки модов/g)"),
        ["Настройки модов"]);
});

test("buttons MSU renames in the new campaign's menu are Russian", function (t) {
    t.eq(t.js("(function () { var s = Object.create(MainMenuScreen.prototype), made = {};"
        + "['mCancelButton', 'mStartButton'].forEach(function (name) {"
        + "  made[name] = $('<div/>').createTextButton('x', function () {}, '', 1); });"
        + "['mOriginSelectionPanel', 'mCompanyCrisisSelectionPanel', 'mDifficultySelectionPanel']"
        + "  .forEach(function (name) { made[name] = $('<div/>'); });"
        + "made.show = function () {}; s.mNewCampaignModule = made; s.showNewCampaignModule();"
        + "return [made.mCancelButton.text(), made.mStartButton.text()]; })()"),
        ["Назад", "Начать"]);
});
