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
local function ring(_home, _dist) {
    local tiles = [_home];
    for (local d = 1; d <= _dist; d++) {
        local next = [];
        foreach (t in tiles)
            foreach (a in ::std.Tile.iterAdjacent(t))
                if (a.getDistanceTo(_home) == d && next.find(a) == null) next.push(a);
        tiles = next;
    }
    return tiles;
}
// _name fights alone, the others ignored; foes rooted _dist tiles off him, killed after round 6
// _setup runs before they are put there, _then after
local function alone(_t, _name, _dist = 2, _setup = @(_e, t) null, _then = @(_e, t) null) {
    ::Tales.toughen(null, true);
    ::APT.probeReset();
    foreach (bro in _t.roster()) if (bro.getName() != _name) bro.m._isIgnored <- true;
    local me = ::Tales.byName(_name);
    return ::APT.pilot({
        before = [_setup, function (_e, t) {
            local home = me.getTile(), hs = ::Tales.hostiles(), i = 0;
            foreach (tile in ring(home, _dist))
                if (i < hs.len() && tile.IsEmpty) {
                    ::Tactical.getNavigator().teleport(hs[i], tile, null, null, false);
                    hs[i++].getSkills().add(::new("scripts/skills/effects/rooted_effect"));
                }
        }, @(_e, t) ::Tales.hostiles().filter(
            @(_, h) h.getTile().getDistanceTo(me.getTile()) != _dist).len() == 0, _then],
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
    // Away from the others: he doesn't shoot at a foe with allies around
    local p = alone(t, "Torkel", 4);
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

test("nothing in hand, loaded crossbow in the bag, no bolts anywhere: drawn and shot once",
     function (t) {
    local torkel = ::Tales.byName("Torkel");
    local items = torkel.getItems();
    items.unequip(items.getItemAtSlot(::Const.ItemSlot.Mainhand));
    ammoSlot(torkel, "scripts/items/ammo/powder_bag", 2);
    ::APT.clearBag(torkel);
    t.state.crossbow <- ::APT.bag(torkel, "scripts/items/weapons/light_crossbow");
    // The game unloads those in the bag as a battle starts
    local p = alone(t, "Torkel", 6, @(_e, t) t.state.crossbow.setLoaded(true));
    yield t.battle({entities = ::Tales.thugs(2), player = p.fn, maxFrames = 30000});
    t.probe("picks", ::APT.autoBehaviors("Torkel").map(@(b) [b.round, b.what, b.scores]));
    local shots = ::APT.autoUses("Torkel").filter(@(_, u) u.what == "actives.shoot_bolt");
    t.eq(shots.len(), 1, "shots");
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

local function pikeAndCrossbow() {
    local torkel = ::Tales.byName("Torkel");
    ::Tales.equip(torkel, "scripts/items/weapons/pike");
    ammoSlot(torkel, "scripts/items/ammo/quiver_of_bolts", 10);
    ::APT.clearBag(torkel);
    ::APT.bag(torkel, "scripts/items/weapons/crossbow");
    return torkel;
}

test("KB46: pike in hand, crossbow in the bag, no foe in its range: not drawn yet", function (t) {
    pikeAndCrossbow();
    local p = alone(t, "Torkel", 7);
    yield t.battle({entities = ::Tales.thugs(1), player = p.fn, maxFrames = 30000});
    local picks = ::APT.autoBehaviors("Torkel");
    t.probe("picks", picks.map(@(b) [b.round, b.what, b.scores]));
    t.eq(picks[0].what, "ai_engage_melee", "his first AI action");
    t.eq(p.st.stuck, [], "no stuck turn");
});

test("KB47: pike in hand, crossbow in the bag, Quick Hands: drawn, reloaded and shot in a turn",
     function (t) {
    local torkel = pikeAndCrossbow();
    torkel.getSkills().add(::new("scripts/skills/perks/perk_quick_hands"));
    ::APT.noWalk(torkel);
    local p = alone(t, "Torkel", 4);
    yield t.battle({entities = ::Tales.thugs(1), player = p.fn, maxFrames = 30000});
    local picks = ::APT.autoBehaviors("Torkel");
    t.probe("picks", picks.map(@(b) [b.round, b.what, b.scores]));
    t.eq(picks.slice(0, 3).map(@(b) [b.round, b.what]),
         [[1, "ai_switchto_ranged"], [1, "ai_reload"], [1, "ai_attack_bow"]], "his first AI actions");
    t.eq(p.st.stuck, [], "no stuck turn");
});

test("empty javelins in hand, a full bundle in the bag: drawn and thrown", function (t) {
    local torkel = ::Tales.byName("Torkel");
    ::Tales.equip(torkel, "scripts/items/weapons/javelin").setAmmo(0);
    ::APT.clearBag(torkel);
    ::APT.bag(torkel, "scripts/items/weapons/javelin");
    local p = alone(t, "Torkel");
    yield t.battle({entities = ::Tales.thugs(2), player = p.fn, maxFrames = 30000});
    local picks = ::APT.autoBehaviors("Torkel");
    t.probe("picks", picks.map(@(b) [b.round, b.what, b.scores]));
    t.eq([picks[0].what, did("Torkel", "actives.throw_javelin")], ["ai_switchto_ranged", true],
         "drawn at once and thrown");
    t.eq(p.st.stuck, [], "no stuck turn");
});

// A miss at a foe 3 tiles off flies straight on, never to his sides
test("javelins: a foe 3 tiles off with an ally at his side is thrown at", function (t) {
    local torkel = ::Tales.byName("Torkel");
    ::Tales.equip(torkel, "scripts/items/weapons/javelin");
    ::APT.clearBag(torkel);
    local p = alone(t, "Torkel", 3, @(_e, t) null, function (_e, t) {
        local home = ::Tales.byName("Torkel").getTile(), tile = ::Tales.hostiles()[0].getTile();
        local behind = home.getDirectionTo(tile), side = null;
        foreach (a in ::std.Tile.iterAdjacent(tile)) {
            if (!a.IsEmpty || tile.getDirectionTo(a) == behind) continue;
            if (a.getDistanceTo(home) >= 3) side = a;
        }
        ::Tactical.getNavigator().teleport(::Tales.byName("Wendel"), side, null, null, false);
    });
    yield t.battle({entities = ::Tales.thugs(1), player = p.fn, maxFrames = 30000});
    local picks = ::APT.autoBehaviors("Torkel");
    t.probe("picks", picks.map(@(b) [b.round, b.what, b.scores]));
    t.eq(picks[0].what, "ai_attack_default", "his first AI action");
    t.eq(p.st.stuck, [], "no stuck turn");
});

// Torkel alone, staying put, and 3 tiles off him a thug out of javelins, with more in the bag
local function outOfJavelins(t) {
    ::Tales.byName("Bertel").setPlaceInFormation(18);
    ::Tales.byName("Wendel").setPlaceInFormation(19);
    ::APT.noWalk(::Tales.byName("Torkel"));
    local p = alone(t, "Torkel", 3, function (_e, t) {
        local foe = ::Tales.hostiles()[0];
        ::Tales.equip(foe, "scripts/items/weapons/javelin").setAmmo(0);
        ::APT.clearBag(foe);
        ::APT.bag(foe, "scripts/items/weapons/javelin");
        t.state.foe <- foe.getName();
    });
    return t.battle({entities = ::Tales.thugs(1), player = p.fn, maxFrames = 30000});
}
local function foeThrew(t) {
    local mine = @(_, x) !x.auto && x.who == t.state.foe, P = ::APProbe;
    t.probe("foe's picks", P.behaviors.filter(mine).map(@(b) [b.round, b.what, b.scores]));
    return [P.behaviors.filter(mine).filter(@(_, b) b.what == "ai_switchto_ranged").len() > 0,
            P.uses.filter(mine).filter(@(_, u) u.what == "actives.throw_javelin").len() > 0];
}

test("a foe out of javelins draws a full bundle and throws", function (t) {
    yield outOfJavelins(t);
    t.eq(foeThrew(t), [true, true], "drew, threw");
});

test("without enemy AI fixes a foe out of javelins idles, as in vanilla", function (t) {
    ::APT.setting("enemyFixes", false);
    yield outOfJavelins(t);
    ::APT.setting("enemyFixes", true);
    t.eq(foeThrew(t), [false, false], "drew, threw");
});
