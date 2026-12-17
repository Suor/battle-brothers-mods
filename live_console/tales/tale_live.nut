// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_live_console@dev mod_hooks mod_msu stdlib@dev

local name = function (_f) {
    local src = _f.getinfos().src;
    return src.find("live:") == 0 ? src.slice(5) : null;
}

test("a live hook reaches agents made before and after it, the battle's state, and replaces itself", function (t) {
    t.state.seen <- null;
    yield t.battle({entities = ::Tales.thugs(2), player = function (t) {
        if (!::Tales.inBattle() || ::Tactical.State.isBattleEnded()) return;
        local foes = ::Tactical.Entities.getAllInstancesAsArray().filter(@(_, a) !a.isPlayerControlled() && a.isAlive());
        if (t.state.seen == null) {
            local before = foes[0].getAIAgent();
            local mod = ::Live.mod("probe");
            mod.hook("scripts/ai/tactical/agent", function (q) {
                q.isReady = @(__original) function () { return __original(); }
            });
            mod.hook("scripts/states/tactical_state", function (q) {
                q.helper_handleContextualKeyInput = @(__original) function (_key) { return __original(_key); }
            });
            // sent again, as --watch does in each run
            ::Live.hook("probe", "scripts/ai/tactical/agent", function (q) {
                q.isReady = @(__original) function () { ::LiveProbeCalls++; return __original(); }
            });
            ::LiveProbeCalls <- 0;
            local after = ::new("scripts/ai/tactical/agents/bandit_melee_agent");
            t.state.seen = {
                before = name(before.isReady)
                after = name(after.isReady)
                state = name(::Tactical.State.get().helper_handleContextualKeyInput)
                orig = name(after.isReady.call(after, ::Live.Unwrap))
            };
            before.isReady();
            after.isReady();
            t.state.seen.calls <- ::LiveProbeCalls;
        }
        foreach (u in foes) u.kill(null, null, ::Const.FatalityType.None);
    }});
    t.eq(t.state.seen, {before = "probe", after = "probe", state = "probe", orig = null, calls = 2});
});
