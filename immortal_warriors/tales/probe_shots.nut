// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_immortal_warriors@dev mod_msu stdlib@dev
// needs: ui

// Screenshot of Immortal Warriors' MSU settings page. Run by name, with --env app.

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

// A soul jar's tooltip with what its immortal comes back with
test("jar tooltip", function (t) {
    local bro = ::World.getPlayerRoster().getAll()[0];
    local jar = ::World.Assets.getStash().getItems().filter(@(_, i) i != null && i.getID() == "misc.immortal_soul_jar")[0];
    jar.onUse(bro);
    ::World.Assets.getStash().remove(jar);
    foreach (s in ["effects/geist_potion_effect", "effects/wiederganger_potion_effect", "traits/arena_fighter_trait"])
        bro.getSkills().add(::new("scripts/skills/" + s));
    bro.getItems().transferToStash(::World.Assets.getStash());
    bro.getSkills().onDeath(::Const.FatalityType.None);
    ::World.getPlayerRoster().remove(bro);
    local stash = ::World.Assets.getStash();
    foreach (j in stash.getItems().filter(@(_, i) i != null && i.getID() == "misc.immortal_soul_jar"))
        if (j.m.immortal_Index != jar.m.immortal_Index) stash.remove(j);

    ::World.State.showCharacterScreen();
    yield t.until(@(t) !::World.State.m.CharacterScreen.isAnimating(), 300, "the screen faded in");
    yield t.frames(30);
    local at = t.js("(function () { var e = $(\"img[src$='jug_01.png']\").first(); e.attr('id', 'iw-jar');"
        + " var r = e[0].getBoundingClientRect(); return [Math.round(r.left + r.width / 2), Math.round(r.top + r.height / 2)]; })()");
    ::UI.setCursorPosition(at[0], at[1]);
    t.hover("#iw-jar");
    yield t.untilJs("$('.tooltip-module').hasClass('display-block') && $('.tooltip-module').css('opacity') > 0.95", 600);
    yield t.frames(10);
    t.shot("jar_tooltip");
});
