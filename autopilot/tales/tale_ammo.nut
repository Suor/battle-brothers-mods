// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_autopilot_new@dev mod_ap_probe stdlib@dev
// include: lib/helpers.nut

// Ranged weapons and the ammo they shoot: arrows, bolts and powder are not interchangeable.

local function did(_who, _what) {
    return ::APT.autoUses(_who).filter(@(_, u) u.what == _what).len() > 0;
}
local function chose(_who, _what) {
    return ::APT.autoBehaviors(_who).filter(@(_, b) b.what == _what).len() > 0;
}
// The engine adds Reload to a crossbow equipped unloaded, as after a shot
local function unloadedCrossbow() {
    local crossbow = ::new("scripts/items/weapons/light_crossbow");
    crossbow.setLoaded(false);
    return crossbow;
}
local function ammoSlot(_bro, _script, _ammo) {
    ::Tales.equip(_bro, _script).setAmmo(_ammo);
}
// _name fights alone, the others ignored; foes rooted 2 tiles off him, killed after round 6
local function alone(_t, _name) {
    ::Tales.toughen(null, true);
    ::APT.probeReset();
    foreach (bro in _t.roster()) if (bro.getName() != _name) bro.m._isIgnored <- true;
    local me = ::Tales.byName(_name);
    return ::APT.pilot({
        before = [function (_e, t) {
            local home = me.getTile(), hs = ::Tales.hostiles(), i = 0;
            foreach (a in ::std.Tile.iterAdjacent(home))
                foreach (tile in ::std.Tile.iterAdjacent(a))
                    if (i < hs.len() && tile.IsEmpty && tile.getDistanceTo(home) == 2) {
                        ::Tactical.getNavigator().teleport(hs[i], tile, null, null, false);
                        hs[i++].getSkills().add(::new("scripts/skills/effects/rooted_effect"));
                    }
        }, @(_e, t) ::Tales.hostiles().filter(@(_, h) h.getTile().getDistanceTo(me.getTile()) != 2).len() == 0],
        each = function (_st, t) {
            if (::Time.getRound() > 6) ::Tales.killAll();
        }});
}

test("crossbow in hand, powder in the Ammo slot: bolts from the bag swapped in, reloaded and shot", function (t) {
    local torkel = ::Tales.byName("Torkel");
    ::Tales.equip(torkel, unloadedCrossbow());
    ammoSlot(torkel, "scripts/items/ammo/powder_bag", 2);
    ::APT.clearBag(torkel);
    ::APT.bag(torkel, "scripts/items/ammo/quiver_of_bolts");
    local p = alone(t, "Torkel");
    yield t.battle({entities = ::Tales.thugs(2), player = p.fn, maxFrames = 30000});
    t.probe("picks", ::APT.autoBehaviors("Torkel").map(@(b) [b.round, b.what, b.scores]));
    t.eq(::APT.autoBehaviors("Torkel")[0].what, "autopilot_swap_quiver", "his first AI action");
    t.eq([did("Torkel", "actives.reload_bolt"), did("Torkel", "actives.shoot_bolt")], [true, true], "reloaded, shot");
    t.eq(p.st.stuck, [], "no stuck turn");
});

test("melee in hand, unloaded crossbow and bolts in the bag, powder in the Ammo slot: drawn, bolts swapped in",
     {needs = ["map"]}, function (t) {
    local torkel = ::Tales.byName("Torkel");
    ::Tales.equip(torkel, "scripts/items/weapons/dagger");
    ammoSlot(torkel, "scripts/items/ammo/powder_bag", 2);
    ::APT.clearBag(torkel);
    torkel.getItems().addToBag(unloadedCrossbow());
    ::APT.bag(torkel, "scripts/items/ammo/quiver_of_bolts");
    local p = alone(t, "Torkel");
    yield t.battle({entities = ::Tales.thugs(2), player = p.fn, maxFrames = 30000});
    t.probe("picks", ::APT.autoBehaviors("Torkel").map(@(b) [b.round, b.what, b.scores]));
    t.eq([chose("Torkel", "ai_switchto_ranged"), chose("Torkel", "autopilot_swap_quiver")], [true, true], "drawn, bolts in");
    t.eq(p.st.stuck, [], "no stuck turn");
});

test("melee in hand, crossbow in the bag, no bolts anywhere: never drawn", function (t) {
    local torkel = ::Tales.byName("Torkel");
    ::Tales.equip(torkel, "scripts/items/weapons/dagger");
    ammoSlot(torkel, "scripts/items/ammo/powder_bag", 2);
    ::APT.clearBag(torkel);
    torkel.getItems().addToBag(unloadedCrossbow());
    local p = alone(t, "Torkel");
    yield t.battle({entities = ::Tales.thugs(2), player = p.fn, maxFrames = 30000});
    t.probe("picks", ::APT.autoBehaviors("Torkel").map(@(b) [b.round, b.what, b.scores]));
    t.eq(chose("Torkel", "ai_switchto_ranged"), false, "never drew the crossbow");
    t.eq(p.st.stuck, [], "no stuck turn");
});

test("unloaded crossbow in hand, no bolts anywhere, handgonne and powder in the bag: fires the handgonne", function (t) {
    local torkel = ::Tales.byName("Torkel");
    ::Tales.equip(torkel, unloadedCrossbow());
    ammoSlot(torkel, "scripts/items/ammo/quiver_of_bolts", 0);
    ::APT.clearBag(torkel);
    ::APT.bag(torkel, "scripts/items/weapons/oriental/handgonne");
    ::APT.bag(torkel, "scripts/items/ammo/powder_bag");
    local p = alone(t, "Torkel");
    yield t.battle({entities = ::Tales.thugs(2), player = p.fn, maxFrames = 30000});
    t.probe("picks", ::APT.autoBehaviors("Torkel").map(@(b) [b.round, b.what, b.scores]));
    t.eq([chose("Torkel", "ai_switchto_ranged"), did("Torkel", "actives.fire_handgonne")], [true, true],
         "handgonne drawn and fired");
    t.eq(p.st.stuck, [], "no stuck turn");
});
