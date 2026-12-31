// mode: campaign seed=bbtest-battle fresh=1
// matrix: vanilla, reforged
// mods: mod_autopilot_new@dev stdlib@dev
//       reforged: mod_reforged

// Each man added to the turn bar makes the page bring its first one there anew, by steps, some
// 0.4 s. One who waits meanwhile is reported in the first slot when he has left it, which unlocks
// the bar early: the next one's turn ends before it starts (VANILLA_BUGS.md, V23).
local function driver(seen) {
    return function () {
        if (!::Tales.inBattle() || ::Tactical.State.isBattleEnded()) return;
        local bar = ::Tactical.TurnSequenceBar, e = bar.getActiveEntity();
        foreach (a in bar.m.AllEntities) {
            if (a.getID() in seen.watched) continue;
            seen.watched[a.getID()] <- true;
            local orig = a.onTurnEnd;
            a.onTurnEnd <- function () {
                if (this.isAlive() && !this.isTurnStarted() && !this.isWaitActionSpent())
                    seen.lost.push(this.getName());
                return orig.call(this);
            };
        }
        if (seen.waits == 4 || ++seen.frames == 15000) return ::Tales.killAll();
        if (e == null || !e.isPlayerControlled()) return;
        local queue = bar.m.CurrentEntities;
        // An AI agent counts its turn as done till the next one starts, so not in the first round
        if (::Time.getRound() < 2 || queue.len() < 10 || e.isWaitActionSpent())
            return bar.initNextTurn();
        if (seen.killed != e.getID()) {
            local foes = queue.filter(@(i, a) i > 1 && i < 7 && !a.isPlayerControlled());
            if (foes.len() == 0) return bar.initNextTurn();
            seen.killed = e.getID();
            seen.at = ::Time.getFrame();
            return foes[0].kill();
        }
        // Sooner the page drops him before it reports him
        if (::Time.getFrame() - seen.at >= 18 && bar.entityWaitTurn(e)) seen.waits++;
    };
}

test("a bro waits right after a kill: the next one keeps his turn", function (t) {
    t.expectErrors("(reading 'find')");  // late replies to the bar of a closed battle
    t.expectErrors("mSkillsContainer.find");  // the same in the original game
    t.expectErrors("mStatusEffectsContainer.find");
    t.expectErrors("Failed to query entity data");  // the active foe killed at the end
    ::Tales.toughen(null, true);
    local seen = t.state.seen <- {waits = 0, lost = [], watched = {}, frames = 0,
        killed = null, at = 0};
    local player = driver(seen);
    yield t.battle({entities = ::Tales.thugs(12), player = player, maxFrames = 20000});
    t.eq(seen.waits, 4, "waits right after a kill");
    t.eq(seen.lost, [], "turns ended before they started");
});
