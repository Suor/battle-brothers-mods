// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_autopilot_new@dev mod_ap_probe stdlib@dev
// include: lib/helpers.nut

// Cost of a marksman's target pick, ai_attack_bow.selectBestTargetAndSkill, against 8 bros on his turn: vanilla
// (enemyFixes off), Autopilot's fix (on), and queryTargetValue over all targets, what sorting them by value would add.
// Run by name with --env code, whose clock is the CPU's (not a tale_ file, so suites skip it).

local function perCall(_n, _f) {
    local best = 1e9;
    for (local r = 0; r < 5; r++) {
        local t0 = ::__ctClock();
        for (local i = 0; i < _n; i++) _f();
        best = ::Math.minf(best, (::__ctClock() - t0) / _n);
    }
    return (best * 1e6).tointeger();  // µs
}

test("bow target pick cost", function (t) {
    for (local i = 0; i < 5; i++) ::Tales.hire();
    ::Tales.toughen(null, true);
    t.state.res <- null;
    local p = ::APT.pilot({each = function (_st, t) {
        local e = ::Tactical.TurnSequenceBar.getActiveEntity();
        if (e == null || e.getName() != "Brigand Marksman" || t.state.res != null) return;
        local b = e.getAIAgent().getBehavior(::Const.AI.Behavior.ID.AttackBow);
        local skills = [];
        foreach (id in b.m.PossibleSkills) {
            local s = e.getSkills().getSkillByID(id);
            if (s != null && s.isUsable()) skills.push(s);
        }
        local targets = e.getAIAgent().getKnownOpponents();
        local pick = @() b.selectBestTargetAndSkill(e, targets, skills);
        ::APT.setting("enemyFixes", false);
        local vanilla = perCall(200, pick);
        ::APT.setting("enemyFixes", true);
        local fixed = perCall(200, pick);
        local values = perCall(200, function () { foreach (x in targets) b.queryTargetValue(e, x.Actor, null); });
        t.state.res = {targets = targets.len(), skills = skills.len(), vanilla = vanilla, fixed = fixed, values = values};
        ::Tales.killAll();
    }});
    yield t.battle({entities = [::Tales.unit("BanditMarksman", "enemies/bandit_marksman", 0)], player = p.fn,
        maxFrames = 30000});
    t.probe("µs per call", t.state.res);
});
