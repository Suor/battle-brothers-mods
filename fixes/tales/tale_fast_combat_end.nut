// mode: campaign seed=bbtest-battle fresh=1
// matrix: vanilla, reforged, legends
// mods: mod_fixes@dev mod_hooks mod_msu stdlib@dev
//       reforged: mod_reforged
//       legends: mod_legends

// A battle is over once no foe is left to fight, by the count other mods may have changed

local legends = ::Tales.factor("legends");

local function isOver() {
    ::Tactical.Entities.checkCombatFinished();
    return ::Tactical.Entities.isCombatFinished();
}

test("over when only a non-combatant is left, and it dies", function (t) {
    t.state.seen <- null;
    yield t.battle({entities = ::Tales.thugs(2), fight = false, maxFrames = 6000,
            player = function (t) {
        if (t.state.seen != null) return;
        local foes = ::Tales.hostiles(), seen = t.state.seen = [isOver()];
        foes[0].m.IsNonCombatant = true;
        seen.push(isOver());
        foes[1].killSilently();
        seen.push(isOver());
        seen.push(::Tales.hostiles().len());
    }});
    t.eq(t.state.seen, [false, false, true, 0], "over with 2, 1 and 0 to fight; foes left");
});

test("Legends doesn't count a lindwurm's tail", function (t) {
    t.state.seen <- null;
    yield t.battle({entities = ::Tales.thugs(1), fight = false, maxFrames = 6000,
            player = function (t) {
        if (t.state.seen != null) return ::Tales.killAll();
        ::Tales.hostiles()[0].getFlags().add("tail");
        t.state.seen = isOver();
    }});
    t.eq(t.state.seen, legends);
});
