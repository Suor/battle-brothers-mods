// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_reforged==0.9.3 mod_autopilot_new@dev mod_ap_probe stdlib@dev
// include: lib/helpers.nut

// Taunt under Reforged, whose defense debuff alone doesn't make it worth it: Wendel, who doesn't walk, with one sturdy
// foe next to him; _torkel(wendel, torkel, foeTile) places Torkel, toughened unlike Wendel.

local Taunt = "actives.taunt";

local function emptyAround(_tile, _dist, _pred) {
    local tiles = [];
    ::Tactical.queryTilesInRange(_tile, 1, _dist, false, [], @(_t, _tag) _tag.push(_t), tiles);
    foreach (t in tiles) if (t.IsEmpty && _pred(t)) return t;
    return null;
}
local function tauntBattle(_t, _torkel) {
    ::APT.probeReset();
    local wendel = ::Tales.byName("Wendel");
    ::APT.noWalk(wendel);
    local p = ::APT.pilot({before = function (_e, t) {
        local torkel = ::Tales.byName("Torkel");
        ::Tales.toughen([torkel], true);
        wendel.getSkills().add(::new("scripts/skills/actives/taunt"));
        local foe = ::Tales.hostiles()[0];
        foe.getBaseProperties().Hitpoints += 300;
        foe.getSkills().update();
        foe.setHitpoints(foe.getHitpointsMax());
        local tile = emptyAround(wendel.getTile(), 1, @(x) true);
        _torkel(wendel, torkel, tile);
        ::Tactical.getNavigator().teleport(foe, tile, null, null, false);
    }});
    return _t.battle({entities = ::Tales.thugs(1), player = p.fn, maxFrames = 30000});
}
local function taunts() {
    return ::APT.autoUses("Wendel").filter(@(_, u) u.round == 1 && u.what == Taunt).len();
}

test("taunt reforged: not off a sturdier ally onto him", function (t) {
    yield tauntBattle(t, function (wendel, torkel, tile) {
        local w = wendel.getTile();
        local spot = emptyAround(tile, 1, @(x) x.getDistanceTo(w) >= 2);
        ::Tactical.getNavigator().teleport(torkel, spot, null, null, false, 0.0);
    });
    t.eq(taunts(), 0, "round 1 taunts");
});

test("taunt reforged: not for a foe on him alone", {needs = ["map"]}, function (t) {
    yield tauntBattle(t, function (wendel, torkel, tile) {
        local spot = emptyAround(wendel.getTile(), 10, @(x) x.getDistanceTo(tile) >= 6);
        ::Tactical.getNavigator().teleport(torkel, spot, null, null, false, 0.0);
    });
    local sc = ::APT.autoBehaviors("Wendel")[0].scores;
    t.probe("first pick", sc);
    t.eq(sc.rawin("autopilot_taunt") ? sc.autopilot_taunt : 0, 0, "taunt score");
});
