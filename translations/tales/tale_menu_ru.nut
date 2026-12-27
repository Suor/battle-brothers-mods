// mode: menu
// mods: mod_hackflows_translations@dev mod_rosetta@dev stdlib@dev mod_msu[default]==1.9.0
// langs: ru
// needs: ui

test("MSU's button in the main menu is Russian", function (t) {
    yield t.untilJs("$('.main-menu-module .button-1-text-font, .main-menu-module .label').length > 0");
    t.eq(t.js("$('.main-menu-module').text().match(/Mod Options|Настройки модов/g)"),
        ["Настройки модов"]);
});
