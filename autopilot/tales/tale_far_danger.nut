// mode: campaign seed=bbtest-battle fresh=1
// matrix: vanilla, reforged
// mods: mod_autopilot_new@dev stdlib@dev
//       reforged: mod_reforged

// A foe too far to be a danger to a shooter is told without a path search, the danger is the same

test("danger of each foe on each tile", function (t) {
    t.state.seen <- null;
    yield t.battle({entities = ::Tales.thugs(3), fight = false, maxFrames = 6000,
            player = function (t) {
        if (t.state.seen != null) return ::Tales.killAll();
        local seen = t.state.seen = {wrong = [], far = 0, near = 0};
        local b = ::new("scripts/ai/tactical/behaviors/ai_engage_ranged");
        local B = ::Const.AI.Behavior, entity = t.roster()[0];
        // vanilla's rule over a path really searched
        local danger = function (_foe, _tile) {
            local d = b.queryActorTurnsNearTarget(_foe, _tile, entity);
            if (d.Turns > B.RangedEngageKeepMinTurnsAway || d.InZonesOfControl >= 2) return 0.0;
            local rooted = _foe.getCurrentProperties().IsRooted;
            return d.InZonesOfOccupation != 0 || rooted ? 1.0 : (1.0 - d.Turns) * 6.0;
        }
        foreach (foe in ::Tales.hostiles()) for (local x = 0; x < 32; x++)
            for (local y = 0; y < 32; y++) {
                local tile = ::Tactical.getTileSquare(x, y);
                local got = b.getDangerFromActor(foe, tile, entity), want = danger(foe, tile);
                if (got != want) seen.wrong.push([x, y, got, want]);
                if (want > 0) seen.near++;
                if (::Autopilot.isOverTurnsAway(foe, tile, 1.0)) seen.far++;
            }
    }});
    local seen = t.state.seen;
    t.eq(seen.wrong, []);
    t.eq([seen.far > 0, seen.near > 0], [true, true], "there were both far and near tiles");
});
