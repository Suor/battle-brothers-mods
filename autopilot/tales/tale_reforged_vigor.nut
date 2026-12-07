// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_reforged==0.9.3 mod_autopilot_new@dev mod_ap_probe stdlib@dev
// include: lib/helpers.nut

// Reforged's Bestial Vigor used on AI by Bertel (woodcutter's axe: 5 AP and 15 fatigue a Split Man under
// Reforged), next to one thug sturdy enough to live through his round 1 swings.

local Vigor = "actives.rf_bestial_vigor";

local function vigorBattle(_t, _fatigue) {
    ::Tales.toughen(null, true);
    ::APT.probeReset();
    local p = ::APT.pilot({before = function (_e, t) {
        local bertel = ::Tales.byName("Bertel");
        bertel.getSkills().add(::new("scripts/skills/actives/rf_bestial_vigor_skill"));
        bertel.setFatigue((bertel.getFatigueMax() * _fatigue).tointeger());
        local thug = ::Tales.hostiles()[0];
        thug.getBaseProperties().Hitpoints += 300;
        thug.getSkills().update();
        thug.setHitpoints(thug.getHitpointsMax());
        local tiles = [];
        ::Tactical.queryTilesInRange(bertel.getTile(), 1, 1, false, [], @(_t, _tag) _tag.push(_t), tiles);
        ::Tactical.getNavigator().teleport(thug, tiles.filter(@(_, t) t.IsEmpty)[0], null, null, false);
    }});
    return _t.battle({entities = ::Tales.thugs(1), player = p.fn, maxFrames = 30000});
}
// Hits and misses, but the end-of-turn Recover try
local function uses(_who, _round) {
    return ::APProbe.uses.filter(@(_, u) u.auto && u.who == _who && u.round == _round
        && u.what != "actives.recover").map(@(u) u.what);
}

test("bestial vigor: tired and engaged, used after the swing fatigue allows, for another", function (t) {
    yield vigorBattle(t, 0.8);
    t.eq(uses("Bertel", 1), ["actives.split_man", Vigor, "actives.split_man"], "round 1 skills");
    t.eq(t.result.survivors.enemies, 0, "company wins");
});

test("bestial vigor: kept while fresh", function (t) {
    yield vigorBattle(t, 0.0);
    t.eq(uses("Bertel", 1), ["actives.split_man"], "round 1 skills");
    t.probe("vigor rounds", ::APT.autoUses("Bertel").filter(@(_, u) u.what == Vigor).map(@(u) u.round));
    t.eq(t.result.survivors.enemies, 0, "company wins");
});
