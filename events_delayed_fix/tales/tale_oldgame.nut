// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_events_delayed_fix@dev mod_edf_probe mod_modern_hooks mod_edf_oldgame
// include: lib/edf.nut

// The pre-1.5.1 branch, on a 1.5.2 game made to look 1.5.0.15 to the mod: its walking update stacks on vanilla's.

test("oldgame: the pre-1.5.1 walking update installs", function (t) {
    ::EDFProbe.maxPerEnterFrame = 0;
    ::EDFTales.walkToFarTown();
    yield t.days(0.2, {events = true});
    t.eq(::EDFProbe.maxPerEnterFrame, 2, "event_manager.update calls per frame");
});
