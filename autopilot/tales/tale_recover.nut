// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_autopilot_new@dev mod_ap_probe stdlib@dev
// include: lib/helpers.nut

local function score(_scores, _id) {
    return _id in _scores ? _scores[_id] : 0;
}
local function firstPick() {
    local b = ::APT.autoBehaviors("Wendel")[0];
    return {what = b.what, round = b.round, scores = b.scores};
}

test("recover: fresh, not weighed", function (t) {
    yield ::APT.recoverBattle(t, @(_max, _thrust) 0);
    local b = firstPick();
    t.probe("first pick", b);
    t.eq(score(b.scores, "ai_recover"), 0, "recover score");
});

test("recover: no Thrust left, he recovers at once", function (t) {
    yield ::APT.recoverBattle(t, @(_max, _thrust) _max);
    local b = firstPick();
    t.probe("first pick", b);
    t.eq([b.round, b.what], [1, "ai_recover"], "first pick");
});

// 1, 1, 2 Thrusts over three turns, 0, 2, 2 if he recovers: the same, Dodge aside, but those now count more
test("recover: one Thrust left and Dodge, he thrusts now", function (t) {
    yield ::APT.recoverBattle(t, @(_max, _thrust) _max - _thrust, ["effects/dodge_effect"]);
    local b = firstPick();
    t.probe("first pick", b);
    t.eq(score(b.scores, "ai_recover"), 0, "recover score");
});

test("recover: one Thrust left, no Dodge, he attacks", function (t) {
    yield ::APT.recoverBattle(t, @(_max, _thrust) _max - _thrust);
    local b = firstPick();
    t.probe("first pick", b);
    t.eq(score(b.scores, "ai_recover"), 0, "recover score");
});

// Four thugs around him with 10 HP: he is down before his next turn whatever he does
test("recover: one Thrust left, Dodge, surrounded and dying, he thrusts", function (t) {
    yield ::APT.recoverBattle(t, @(_max, _thrust) _max - _thrust, ["effects/dodge_effect"], 4, 10);
    local b = firstPick();
    t.probe("first pick", b);
    t.eq(score(b.scores, "ai_recover"), 0, "recover score");
});

// Four thugs around him, sturdy: Dodge makes recovering worth it, weighed against his Thrust
test("recover: one Thrust left, Dodge, surrounded, Recover outweighs Thrust", function (t) {
    yield ::APT.recoverBattle(t, @(_max, _thrust) _max - _thrust, ["effects/dodge_effect"], 4);
    local b = firstPick();
    t.probe("first pick", b);
    local recover = score(b.scores, "ai_recover"), attack = score(b.scores, "ai_attack_default");
    t.eq([recover > attack, recover <= 2 * attack], [true, true],
        "recover over attack, at most twice it");
});

// Weighing sets him to other fatigues, Dodge's defense going along with it
local function weighed(_t, _break) {
    local seen = _t.state.seen <- [], wendel = null;
    local look = @() [wendel.getFatigue(), wendel.getInitiative(),
        wendel.getCurrentProperties().getMeleeDefense()];
    local watch = function (b) {
        local gain = b.recoverGain;
        if (_break) b.play <- function (_entity, _fatigue, _recover) {
            this.measure(_entity, 0);
            throw "broken";
        }
        b.recoverGain <- function (_entity, _skill, _opponents) {
            _entity.getSkills().update();
            local before = look(), ret = 0;
            try {
                ret = gain.call(this, _entity, _skill, _opponents);
            } catch (e) {}
            seen.push([before, look()]);
            return ret;
        }
    }
    return ::APT.recoverBattle(_t, function (_max, _thrust) {
        wendel = ::Tales.byName("Wendel");
        local set = wendel.setAIAgent;
        // The autopilot's agent comes as it is turned on
        wendel.setAIAgent <- function (_agent) {
            set.call(this, _agent);
            local b = _agent == null ? null : _agent.getBehavior(::Const.AI.Behavior.ID.Recover);
            if (b != null) watch(b);
        }
        return _max - _thrust;
    }, ["effects/dodge_effect"], 4);
}
test("recover: weighed, he is as tired as before", function (t) {
    yield weighed(t, false);
    t.eq(t.state.seen.len() > 0, true, "weighed at all");
    foreach (s in t.state.seen) t.eq(s[1], s[0]);
});
test("recover: an error in weighing leaves him as tired as before", function (t) {
    t.expectErrors("broken");
    yield weighed(t, true);
    t.eq(t.state.seen.len() > 0, true, "weighed at all");
    foreach (s in t.state.seen) t.eq(s[1], s[0]);
});
