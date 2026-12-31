// mode: campaign seed=bbtest-battle fresh=1
// matrix: vanilla, reforged, legends
// mods: mod_autopilot_new@dev stdlib@dev
//       reforged: mod_reforged
//       legends: mod_legends

// Reforged's heat stroke makes FatigueEffectMult 1.25, in vanilla it's never above 1
// (VANILLA_BUGS.md, V25)
local MULT = 1.25;

// The empty tile furthest from the player's men
local function farthest() {
    local best = null, dist = 0;
    local bros = ::Tactical.Entities.getInstancesOfFaction(::Const.Faction.Player);
    for (local x = 2; x < 30; x++)
        for (local y = 2; y < 30; y++) {
            local tile = ::Tactical.getTileSquare(x, y), d = 99;
            if (!tile.IsEmpty) continue;
            foreach (b in bros) d = ::Math.min(d, b.getTile().getDistanceTo(tile));
            if (d > dist) best = tile, dist = d;
        }
    return best;
}

test("an archer far off, too tired for a step, ends his turn", function (t) {
    ::Tales.toughen(null, true);
    t.state.out <- {frames = 0, turn = null, stuck = null, tired = 0};
    local archer = ::Tales.unit("BanditMarksman", "enemies/bandit_marksman", 0);
    yield t.battle({entities = [archer], maxFrames = 20000, player = function (t) {
        local e = ::Tactical.TurnSequenceBar.getActiveEntity(), out = t.state.out;
        if (e == null) return;
        local turn = [e.getID(), ::Time.getRound()];
        out.frames = ::Tales.equal(turn, out.turn) ? out.frames + 1 : 0;
        out.turn = turn;
        if (out.stuck != null || ::Time.getRound() > 2) return ::Tales.killAll();
        if (e.isPlayerControlled()) return ::Tactical.TurnSequenceBar.onNextTurnButtonPressed();
        if (out.frames > 600) out.stuck = e.getName();
        if (out.frames != 0) return;
        // As much is left as a step takes before the multiplier
        e.getBaseProperties().FatigueEffectMult = MULT;
        e.m.FatigueCosts = array(e.m.FatigueCosts.len(), 4);
        e.getSkills().update();
        e.setFatigue(e.getFatigueMax() - 4);
        ::Tactical.getNavigator().teleport(e, farthest(), null, null, false, 0.0);
        out.tired++;
    }});
    local out = t.state.out;
    t.eq(out.stuck, null, "whose turn took over 10 s");
    t.ok(out.tired >= 2, "had his turns");
});

test("a step takes as much fatigue as its path was said to", function (t) {
    t.state.seen <- [];
    yield t.battle({entities = ::Tales.thugs(1), fight = false, maxFrames = 6000,
            player = function (t) {
        local me = ::Tactical.TurnSequenceBar.getActiveEntity();
        if (me == null || !me.isPlayerControlled() || t.state.seen.len()) return;
        foreach (mult in [0.0, 1.0, MULT]) {
            me.getBaseProperties().FatigueEffectMult = mult;
            me.m.FatigueCosts = array(me.m.FatigueCosts.len(), 4);
            me.getSkills().update();
            foreach (climb in [0, 1]) {
                me.setActionPoints(9);
                me.setFatigue(0);
                local tile = me.getTile(), told = me.getFatigueCosts()[tile.Type]
                    + climb * me.getLevelFatigueCost();
                me.onMovementStep(tile, climb);
                t.state.seen.push([told, me.getFatigue()]);
            }
        }
        ::Tales.killAll();
    }});
    // Told and taken on a level and up, for each multiplier
    t.eq(t.state.seen, [[0, 0], [0, 0], [4, 4], [8, 8], [5, 5], [10, 10]]);
});
