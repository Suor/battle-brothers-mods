// mode: campaign seed=bbtest-battle fresh=1 launch=ui
// mods: mod_autopilot_new@dev mod_ap_probe stdlib@dev
// needs: ui
// include: lib/helpers.nut

// Screenshots of the UI: the turn bar with Autopilot's buttons. Run with --env ui, by name (not a tale_ file, so
// suites skip it).

local BAR = "Screens.TacticalScreen.getModule('TurnSequenceBarModule')";

test("the turn bar", function (t) {
    t.state.shot <- null;
    yield t.battle({entities = ::Tales.thugs(3), fight = false, maxFrames = 6000, player = function (t) {
        if (!::APT.playerTurnReady() || t.state.shot != null) return;
        t.state.shot = t.shot("turn_bar");
        t.probe("bar", t.js("(function (b) { var o = b.offset(); return [o.left, o.top, b.outerWidth(), b.outerHeight()]; })("
            + BAR + ".mWaitAll.button.closest('.l-button').parent())"));
        ::Tales.killAll();
    }});
    t.probe("shot", t.state.shot);
});
