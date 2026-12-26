// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_autopilot_new@dev mod_ap_probe stdlib@dev
// include: lib/helpers.nut

// Wendel on a cliff has AP only for a 2-step detour to the tile right below, which is next to his
// own. One who may still wait cuts such a walk a tile short, i.e. to nothing, and vanilla then
// reads tiles of the empty path's cost (VANILLA_BUGS.md, V19).

local function around(_tile, _dist) {
    local res = [];
    for (local x = 0; x < 32; x++)
        for (local y = 0; y < 32; y++) {
            local tile = ::Tactical.getTileSquare(x, y);
            if (tile.getDistanceTo(_tile) <= _dist) res.push(tile);
        }
    return res;
}

// The bro 2 levels above the ground, a ledge next to him leads down, the foe 3 tiles off
local function cliff(_bro, _foe) {
    local nav = ::Tactical.getNavigator(), home = null;
    for (local x = 8; home == null && x < 24; x++)
        for (local y = 8; home == null && y < 24; y++) {
            local tile = ::Tactical.getTileSquare(x, y);
            local other = around(tile, 3).filter(@(_, a) !a.IsEmpty || a.Type != tile.Type);
            if (other.len() == 0) home = tile;
        }
    foreach (a in around(home, 5)) a.Level = 0;
    local below = home.getNextTile(0), ledge = home.getNextTile(1);
    home.Level = 2;
    ledge.Level = 1;
    ledge.getNextTile(0).Level = 3;
    nav.teleport(_bro, home, null, null, false);
    nav.teleport(_foe, below.getNextTile(0).getNextTile(0), null, null, false);
    _foe.getSkills().add(::new("scripts/skills/effects/rooted_effect"));
    return {home = home, below = below};
}

test("AP only for a detour to the next tile: a bro on AI waits, then walks it", function (t) {
    t.expectErrors("getCostForPath() called with no path calculated");
    t.expectErrors("the index 'IsEmpty' does not exist");
    ::Tales.toughen(null, true);
    ::APT.probeReset();
    local place = 18, wendel = ::Tales.byName("Wendel");
    foreach (bro in t.roster()) if (bro != wendel) bro.setPlaceInFormation(place++);
    wendel.getBaseProperties().Initiative = 300;
    local at = t.state.at <- {ends = null};
    local p = ::APT.pilot({
        before = [function (_e, t) {
            t.state.at.tiles <- cliff(_e, ::Tales.hostiles()[0]);
        }, function (_e, t) {
            if (::Tactical.getNavigator().IsTravelling) return false;
            _e.setActionPoints(6);
        }],
        each = function (_st, t) {
            local at = t.state.at;
            if (::Time.getRound() < 2) return;
            local here = ::Tales.byName("Wendel").getTile();
            if (at.ends == null) at.ends = here.isSameTileAs(at.tiles.below);
            ::Tales.killAll();
        }});
    yield t.battle({entities = ::Tales.thugs(1), player = p.fn, maxFrames = 30000});
    t.eq(p.st.stuck, [], "no stuck turn");
    local picks = ::APT.autoBehaviors("Wendel").filter(@(_, b) b.round == 1).map(@(b) b.what);
    t.eq(picks, ["ai_engage_melee", "ai_engage_melee", "ai_idle"],
         "his picks in round 1: wait, walk, end the turn");
    t.eq(at.ends, true, "he ends round 1 below the cliff");
});
