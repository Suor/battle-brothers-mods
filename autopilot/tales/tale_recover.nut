// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_autopilot_new@dev mod_ap_probe stdlib@dev
// include: lib/helpers.nut

// Recover on AI, in a foe's zone of control, where vanilla never recovers: Wendel with 300 HP more (militia spear: Thrust is
// 4 AP), who doesn't walk, next to one sturdy thug; on his first turn his fatigue is set to
// _fatigue(max, Thrust's fatigue cost); the others pass round 1. Recover comes with its perk, _effects are added mid-battle.

local function recoverBattle(_t, _fatigue, _effects = []) {
    ::APT.probeReset();
    local wendel = ::Tales.byName("Wendel");
    ::APT.noWalk(wendel);
    local p = ::APT.pilot({before = function (_e, t) {
        if (_e.getName() != "Wendel") return "pass";
        wendel.getSkills().add(::new("scripts/skills/perks/perk_recover"));
        foreach (effect in _effects) wendel.getSkills().add(::new("scripts/skills/effects/" + effect));
        wendel.getBaseProperties().Hitpoints += 300;
        wendel.getSkills().update();
        wendel.setHitpoints(wendel.getHitpointsMax());
        local thug = ::Tales.hostiles()[0];
        thug.getBaseProperties().Hitpoints += 300;
        thug.getSkills().update();
        thug.setHitpoints(thug.getHitpointsMax());
        local tiles = [];
        ::Tactical.queryTilesInRange(wendel.getTile(), 1, 1, false, [], @(_t, _tag) _tag.push(_t), tiles);
        ::Tactical.getNavigator().teleport(thug, tiles.filter(@(_, t) t.IsEmpty)[0], null, null, false);
        wendel.setFatigue(_fatigue(wendel.getFatigueMax(), wendel.getSkills().getSkillByID("actives.thrust").getFatigueCost()));
    }, each = function (_st, t) {
        if (::Time.getRound() > 2) ::Tales.killAll();
    }});
    return _t.battle({entities = ::Tales.thugs(1), player = p.fn, maxFrames = 30000});
}
local function score(_scores, _id) {
    return _id in _scores ? _scores[_id] : 0;
}
local function firstPick() {
    local b = ::APT.autoBehaviors("Wendel")[0];
    return {what = b.what, round = b.round, scores = b.scores};
}

test("recover: fresh, not weighed", function (t) {
    yield recoverBattle(t, @(_max, _thrust) 0);
    local b = firstPick();
    t.probe("first pick", b);
    t.eq(score(b.scores, "ai_recover"), 0, "recover score");
});

test("recover: no Thrust left, he recovers at once", function (t) {
    yield recoverBattle(t, @(_max, _thrust) _max);
    local b = firstPick();
    t.probe("first pick", b);
    t.eq([b.round, b.what], [1, "ai_recover"], "first pick");
});

test("recover: one Thrust left and Dodge, recovering outweighs it", function (t) {
    yield recoverBattle(t, @(_max, _thrust) _max - _thrust, ["dodge_effect"]);
    local b = firstPick();
    t.probe("first pick", b);
    t.eq(score(b.scores, "ai_recover") > score(b.scores, "ai_attack_default"), true, "recover above the attack");
});

test("recover: one Thrust left, no Dodge, he attacks", function (t) {
    yield recoverBattle(t, @(_max, _thrust) _max - _thrust);
    local b = firstPick();
    t.probe("first pick", b);
    t.eq(score(b.scores, "ai_recover"), 0, "recover score");
});
