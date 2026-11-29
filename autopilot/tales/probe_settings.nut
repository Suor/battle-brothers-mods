// mode: campaign seed=bbtest-battle fresh=1 launch=ui
// mods: mod_autopilot_new@dev mod_rosetta@dev stdlib@dev
// needs: ui

// Screenshots of Autopilot's MSU settings page in Russian, and of the locked "Throw Backup Weapons" tooltip.
// Run with --env ui, by name (not a tale_ file, so suites skip it).

local SCREEN = "Screens.ModSettingsScreen";
local LINES = "$('.tooltip-module').find('.title, .text').map(function () { return $(this).text(); }).get()";

test("settings page", function (t) {
    ::Rosetta.activate("ru");
    ::MSU.SettingsScreen.show(::MSU.SettingsFlags.World);
    yield t.untilJs(SCREEN + ".mOrderedPanels.length > 0");
    t.js("(function (s) { var p = s.getPanel('mod_autopilot_new'); s.switchToPanel(p); s.switchToFirstPage(p); })("
        + SCREEN + ")");
    yield t.frames(30);
    t.probe("page", t.shot("settings_page"));

    t.js("$('.tooltip-module').addClass('display-none').removeClass('display-block')");
    t.hover(".msu-settings-screen label:contains('Метать запасное оружие')");
    yield t.untilJs("$('.tooltip-module').hasClass('display-block')", 120);
    yield t.frames(10);
    t.probe("locked_tooltip", t.js(LINES));
    t.shot("locked_tooltip");
    t.unhover(".msu-settings-screen label:contains('Метать запасное оружие')");
    t.js("$('.tooltip-module').addClass('display-none').removeClass('display-block')");
    t.hover(".msu-settings-screen .title:contains('Спустить псов')");
    yield t.untilJs("$('.tooltip-module').hasClass('display-block')", 120);
    yield t.frames(10);
    t.probe("dogs_tooltip", t.js(LINES));
    t.shot("dogs_tooltip");
    t.unhover(".msu-settings-screen .title:contains('Спустить псов')");
    ::Rosetta.activate(null);
});
