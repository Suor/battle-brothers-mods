// mode: campaign seed=bbtest-battle fresh=1 launch=ui
// mods: mod_autopilot_new@dev mod_rosetta@dev stdlib@dev
// needs: ui

// Screenshots of Autopilot's MSU settings page, in Russian and in English, and of the locked "Throw Backup Weapons"
// tooltip. Run with --env ui, by name (not a tale_ file, so suites skip it).

local SCREEN = "Screens.ModSettingsScreen";
local LINES = "$('.tooltip-module').find('.title, .text').map(function () { return $(this).text(); }).get()";

local function settingsPage(_lang, _shots, _backup, _dogs) {
    return function (t) {
        ::Rosetta.activate(_lang);
        ::MSU.SettingsScreen.show(::MSU.SettingsFlags.World);
        yield t.untilJs(SCREEN + ".mOrderedPanels.length > 0");
        t.js("(function (s) { var p = s.getPanel('mod_autopilot_new'); s.switchToPanel(p); s.switchToFirstPage(p); })("
            + SCREEN + ")");
        yield t.untilJs("$('.msu-settings-screen').css('opacity') == 1", 600);
        ::UI.setCursorPosition(1300, 780);
        yield t.frames(10);
        t.probe("page", t.shot(_shots + "settings_page"));

        t.js("$('.tooltip-module').addClass('display-none').removeClass('display-block')");
        t.hover(".msu-settings-screen label:contains('" + _backup + "')");
        yield t.untilJs("$('.tooltip-module').hasClass('display-block') && $('.tooltip-module').css('opacity') > 0.95", 600);
        local at = t.js("(function (e) { var o = e.offset(); return [o.left + e.outerWidth() * 0.5, o.top + e.outerHeight() * 0.95]; })($(\".msu-settings-screen label:contains('" + _backup + "')\"))");
        ::UI.setCursorPosition(at[0].tointeger(), at[1].tointeger());
        yield t.frames(10);
        t.probe("locked_tooltip", t.js(LINES));
        t.shot(_shots + "locked_tooltip");
        t.unhover(".msu-settings-screen label:contains('" + _backup + "')");
        t.js("$('.tooltip-module').addClass('display-none').removeClass('display-block')");
        t.hover(".msu-settings-screen .title:contains('" + _dogs + "')");
        yield t.untilJs("$('.tooltip-module').hasClass('display-block') && $('.tooltip-module').css('opacity') > 0.95", 600);
        yield t.frames(10);
        t.probe("dogs_tooltip", t.js(LINES));
        t.shot(_shots + "dogs_tooltip");
        t.unhover(".msu-settings-screen .title:contains('" + _dogs + "')");
        ::Rosetta.activate(null);
        ::MSU.SettingsScreen.hide();
        yield t.until(@() !::MSU.SettingsScreen.isVisible());
    }
}

test("settings page", settingsPage("ru", "", "Метать запасное оружие", "Спустить псов"));
test("english settings page", settingsPage(null, "en_", "Throw Backup Weapons", "Let The Dogs Out"));
