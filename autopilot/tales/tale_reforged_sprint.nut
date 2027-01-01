// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_reforged mod_autopilot_new@dev mod_ap_probe stdlib@dev
// include: lib/helpers.nut

// Reforged's Sprint used by a bro on AI, with an arming sword (4 AP a swing). One thug, put where the bro
// whose turn comes first walks up with AP left, but too few to swing, and sprints up with enough.

// Sprint saves 1 AP a tile, every tile costing 2 AP or more. A tile 3+ tiles off the walk to which leaves AP _left
local function sprintSwingTile(_e, _left = @(left, tiles) left < 4 && left + tiles >= 4) {
    local from = _e.getTile(), seen = {}, ring = [from];
    seen[from.ID] <- true;
    for (local d = 1; d <= 5; d++) {
        local next = [];
        foreach (r in ring) foreach (n in ::std.Tile.iterAdjacent(r))
            if (!(n.ID in seen)) { seen[n.ID] <- true; next.push(n); }
        ring = next;
        if (d < 3) continue;
        foreach (t in ring) {
            if (!t.IsEmpty) continue;
            local cost = ::Autopilot.walkCost(_e, t, 1);
            if (cost == null || !cost.IsComplete) continue;
            local left = _e.getActionPoints() - cost.ActionPointsRequired;
            if (left >= 0 && _left(left, cost.Tiles)) return {tile = t, tiles = cost.Tiles};
        }
    }
    return null;
}
// A tile the walk to which takes more than a turn, and the sprint leaves too few AP to swing
local function sprintNoSwingTile(_e) {
    local p = _e.getCurrentProperties(), tiles = [];
    ::Tactical.queryTilesInRange(_e.getTile(), 5, 8, false, [], @(_t, _tag) _tag.push(_t), tiles);
    foreach (t in tiles) {
        if (!t.IsEmpty || ::Autopilot.apLeftAfterWalk(_e, t, 1) >= 0) continue;
        p.MovementAPCostAdditional -= 1;
        local left = ::Autopilot.apLeftAfterWalk(_e, t, 1);
        p.MovementAPCostAdditional += 1;
        if (left >= 0 && left < 4) return {tile = t, tiles = null};
    }
    return null;
}
local function sprintBattle(_t, _opts = {}) {
    ::Tales.toughen(null, true);
    ::APT.probeReset();
    // Waiting for bandits he doesn't sprint up to them
    ::Autopilot.Orders.Against.bandit <- null;
    local seen = _t.state.seen <- {};
    local p = ::APT.pilot({before = [function (_e, t) {
        t.state.seen.bro <- _e.getName();
        ::Tales.equip(_e, "weapon" in _opts ? _opts.weapon : "scripts/items/weapons/arming_sword");
        _e.getSkills().add(::new("scripts/skills/actives/rf_sprint_skill"));
        _e.setFatigue(0);
        local spot = "spot" in _opts ? _opts.spot(_e)
            : "left" in _opts ? sprintSwingTile(_e, _opts.left) : sprintSwingTile(_e);
        t.state.seen.tile <- spot.tile;
        t.state.seen.tiles <- spot.tiles;
        ::Tactical.getNavigator().teleport(::Tales.hostiles()[0], spot.tile, null, null, false);
        if ("noWalk" in _opts) ::APT.noWalk(_e);
    }, @(_e, t) ::Tales.hostiles()[0].getTile().ID == t.state.seen.tile.ID]});
    return _t.battle({entities = ::Tales.thugs(1), player = p.fn, maxFrames = 30000});
}
// Hit or miss
local function round1(_who) {
    return ::APProbe.uses.filter(@(_, u) u.who == _who && u.round == 1).map(@(u) u.what);
}

test("sprint: no walk is rolled against a sprint that gives a swing", function (t) {
    yield sprintBattle(t);
    local bro = t.state.seen.bro, first = ::APT.autoBehaviors(bro)[0];
    t.probe("first pick scores", first.scores);
    t.eq(first.what, "autopilot_move_engage", "sprints");
    t.eq("ai_engage_melee" in first.scores ? first.scores.ai_engage_melee : 0, 0, "walk is out");
    t.eq(t.result.survivors.enemies, 0, "company wins");
});

test("sprint: no sprint to a foe with no AP left to swing", function (t) {
    yield sprintBattle(t, {noWalk = true, spot = sprintNoSwingTile});
    local bro = t.state.seen.bro, rounds = {};
    foreach (u in ::APProbe.uses) {
        if (u.who != bro) continue;
        if (!(u.round in rounds)) rounds[u.round] <- [];
        rounds[u.round].push(u.what);
    }
    t.probe("skills by round", rounds);
    local idle = [];
    foreach (round, used in rounds)
        if (used.find("actives.rf_sprint") != null && used.find("actives.slash") == null)
            idle.push(round);
    t.eq(idle, [], "rounds with a sprint and no swing");
    t.eq(t.result.survivors.enemies, 0, "company wins");
});

test("sprint: sprints up and swings the same turn", function (t) {
    yield sprintBattle(t, {noWalk = true});
    local bro = t.state.seen.bro;
    t.probe("round 1 picks", ::APT.autoBehaviors(bro).filter(@(_, b) b.round == 1).map(@(b) b.what));
    t.probe("round 1 skills", round1(bro));
    t.eq(round1(bro).slice(0, 2), ["actives.rf_sprint", "actives.slash"], "sprints, then swings");
    t.eq(t.result.survivors.enemies, 0, "company wins");
});

test("sprint: walks up when the walk leaves AP for a swing too", function (t) {
    yield sprintBattle(t, {left = @(left, tiles) left >= 4});
    local bro = t.state.seen.bro;
    t.probe("round 1 skills", round1(bro));
    t.eq(round1(bro).filter(@(_, s) s == "actives.rf_sprint"), [], "no sprint");
    t.eq(t.result.survivors.enemies, 0, "company wins");
});

test("sprint: sprints up for two dagger stabs where the walk leaves one", function (t) {
    yield sprintBattle(t, {weapon = "scripts/items/weapons/dagger", left = @(left, tiles) left >= 3 && left < 6 && left + tiles >= 6});
    local bro = t.state.seen.bro;
    t.probe("round 1 skills", round1(bro));
    t.eq(round1(bro)[0], "actives.rf_sprint", "sprints first");
    t.eq(t.result.survivors.enemies, 0, "company wins");
});
