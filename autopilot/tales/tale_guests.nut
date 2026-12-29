// mode: campaign seed=bbtest-battle fresh=1
// matrix: vanilla, reforged
// mods: mod_autopilot_new@dev mod_ap_probe stdlib@dev
//       reforged: mod_reforged
// needs: map
// include: lib/helpers.nut

// Guests of a contract: the armed ones fight as the bros do, those without a weapon are who we
// guard, an envoy or an elder's son, they keep away from the foes.

local function guest(_kind, _name) {
    local g = ::World.getGuestRoster().create("scripts/entity/tactical/humans/" + _kind);
    g.setFaction(::Const.Faction.Player);
    g.setName(_name);
    g.setTitle("");
    if ("assignRandomEquipment" in g && g.getItems().getItemAtSlot(::Const.ItemSlot.Body) == null)
        g.assignRandomEquipment();
    ::World.State.setUseGuests(true);
    return g;
}
local function fight(t, _foes) {
    ::Tales.toughen(null, true);
    ::APT.probeReset();
    t.state.auto <- {};
    t.state.pilot <- ::APT.pilot({each = function (_st, t) {
        foreach (b in ::APT.company())
            if (b.isGuest() && ::Autopilot.isUnderAIControl(b)) t.state.auto[b.getName()] <- true;
    }});
    return t.battle({entities = ::Tales.thugs(_foes), player = t.state.pilot.fn,
                     maxFrames = 30000});
}
local function chose(_who, _what) {
    return ::APT.autoBehaviors(_who).filter(@(_, b) b.what == _what).len() > 0;
}

test("armed guests fight as the bros do", function (t) {
    local spear = guest("militia_guest", "Spear"), bow = guest("militia_guest_ranged", "Bow");
    spear.setPlaceInFormation(6);
    bow.setPlaceInFormation(15);
    ::Tales.equip(spear, "scripts/items/weapons/militia_spear");
    foreach (g in [spear, bow]) g.getBaseProperties().Hitpoints += 200;
    yield fight(t, 4);
    t.probe("picks", ::APT.autoBehaviors("Bow").map(@(b) [b.round, b.what]));
    t.eq([::Tales.uniq(::std.Table.keys(t.state.auto), true), t.state.pilot.st.stuck],
         [["Bow", "Spear"], []]);
    t.eq([chose("Spear", "ai_engage_melee"), chose("Bow", "ai_attack_bow")], [true, true],
         "[Spear goes to the foes, Bow shoots]");
    t.eq(t.result.survivors.enemies, 0, "company wins");
});

test("a guest we guard keeps away from the foes", function (t) {
    guest("envoy", "Envoy");
    yield fight(t, 4);
    local picks = ::APT.autoBehaviors("Envoy").map(@(b) b.what);
    t.probe("picks", ::APT.autoBehaviors("Envoy").map(@(b) [b.round, b.what]));
    local allowed = ["ai_keep_safe", "ai_idle", "ai_flee", "ai_disengage", "ai_break_free",
                     "ai_attack_default"];
    t.eq([::std.Table.keys(t.state.auto), t.state.pilot.st.stuck], [["Envoy"], []]);
    t.eq(::Tales.uniq(picks.filter(@(_, w) allowed.find(w) == null), true), [],
         "never goes to fight");
    t.eq(t.result.survivors.enemies, 0, "company wins");
});

test("a foe coming to the guest we guard makes him step away", function (t) {
    guest("envoy", "Envoy");
    ::Tales.toughen(null, true);
    yield ::APT.behindLine(t, "Envoy", 3, function (_e, t) {
        local home = ::APT.company().filter(@(_, b) b.isGuest())[0].getTile(), near = null;
        for (local x = 0; x < 32; x++)
            for (local y = 0; y < 32; y++) {
                local tile = ::Tactical.getTileSquare(x, y);
                if (tile.IsEmpty && tile.getDistanceTo(home) == 3) near = tile;
            }
        ::Tactical.getNavigator().teleport(::Tales.hostiles()[0], near, null, null, false);
    });
    t.probe("turn ends", t.state.ends);
    t.probe("picks", ::APT.autoBehaviors("Envoy").map(@(b) [b.round, b.what]));
    t.eq([chose("Envoy", "ai_keep_safe"), t.state.ends.filter(@(_, e) e[1] > 0)], [true, []],
         "steps back, no turn ends within a foe's reach");
});
