// mode: campaign seed=bbtest-battle fresh=1 launch=ui
// mods: mod_immortal_warriors@dev mod_msu stdlib@dev
// needs: ui

// Screenshot of Immortal Warriors' MSU settings page. Run by name, with --env ui.

local SCREEN = "Screens.ModSettingsScreen";

test("settings page", function (t) {
    ::MSU.SettingsScreen.show(::MSU.SettingsFlags.World);
    yield t.untilJs(SCREEN + ".mOrderedPanels.length > 0");
    t.js("(function (s) { var p = s.getPanel('mod_immortal_warriors'); s.switchToPanel(p); s.switchToFirstPage(p); })("
        + SCREEN + ")");
    yield t.untilJs("$('.msu-settings-screen').css('opacity') == 1", 600);
    ::UI.setCursorPosition(1300, 640);
    yield t.frames(10);
    t.shot("settings_page");
});
