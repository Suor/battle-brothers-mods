// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_challenges@dev mod_hooks stdlib@dev
// needs: ui

// Screenshot of Challenges' "Loot" settings page, its sliders are MSU's. Run with --env app, by name.

local SCREEN = "Screens.ModSettingsScreen";

test("loot settings page", function (t) {
    ::MSU.SettingsScreen.show(::MSU.SettingsFlags.World);
    yield t.untilJs(SCREEN + ".mOrderedPanels.length > 0");
    t.js("(function (s) { var p = s.getPanel('mod_challenges'); s.switchToPage(p, s.getPage(p, 'Loot')); })("
        + SCREEN + ")");
    yield t.untilJs("$('.msu-settings-screen').css('opacity') == 1", 600);
    yield t.frames(10);
    t.probe("labels", t.js("$('.msu-settings-screen .scale-label:visible').map(function () { return $(this).text(); }).get()"));
    t.shot("settings_loot");
    ::MSU.SettingsScreen.hide();
    yield t.until(@() !::MSU.SettingsScreen.isVisible());
});
