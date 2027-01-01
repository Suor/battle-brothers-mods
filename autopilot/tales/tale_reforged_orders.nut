// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_reforged mod_autopilot_new@dev mod_ap_probe stdlib@dev
// include: lib/helpers.nut

// Undead orcs of Reforged have orcs in their names, yet the company doesn't wait for them as for
// live ones.

local function meet(t, _type, _class) {
    ::Tales.toughen(null, true);
    t.state.seen <- null;
    local p = ::APT.pilot({each = function (_st, t) {
        local order = ::std.Table.get(::Tactical.State.m, "autopilot_Order");
        if (order == null || t.state.seen != null) return;
        t.state.seen = order.active;
        ::Tales.killAll();
    }});
    return t.battle({entities = array(3).map(@(_) ::Tales.unit(_type, "enemies/" + _class, 2)),
        player = p.fn, maxFrames = 30000, seed = 7, terrain = "tactical.plains",
        enemyAttacks = true});
}
test("waits for live orcs", {needs = ["map"]}, function (t) {
    yield meet(t, "OrcYoung", "orc_young");
    t.eq(t.state.seen, true, "the order is given");
});
test("doesn't wait for undead orcs", {needs = ["map"]}, function (t) {
    yield meet(t, "RF_ZombieOrcYoung", "rf_zombie_orc_young");
    t.eq(t.state.seen, false, "the order is given");
});
