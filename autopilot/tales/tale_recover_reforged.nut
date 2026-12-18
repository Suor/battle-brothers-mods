// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_reforged==0.9.3 mod_autopilot_new@dev mod_ap_probe stdlib@dev
// include: lib/helpers.nut

// Recover weighed under Reforged, in ::APT.recoverBattle: Wendel next to a thug, his fatigue set on his first turn
local function firstPick() {
    local b = ::APT.autoBehaviors("Wendel")[0];
    return {what = b.what, round = b.round, recover = "ai_recover" in b.scores ? b.scores.ai_recover : 0};
}

// Recover ends Unstoppable, its stacks give AP: tired, two Thrusts left, he spends them
test("recover: tired but Unstoppable x5, he keeps thrusting", function (t) {
    t.state.restore <- ::Tales.tolerateRfAI();
    local unstoppable = ::new("scripts/skills/perks/perk_rf_unstoppable");
    unstoppable.m.Stacks = 5;
    yield ::APT.recoverBattle(t, @(_max, _thrust) _max - 2 * _thrust, ["perks/perk_dodge", unstoppable]);
    t.state.restore();
    local b = firstPick();
    t.probe("first pick", b);
    t.eq(b.recover, 0, "recover score");
});

// The control: worn out, without the stacks he recovers
test("recover: worn out, no Unstoppable, he recovers", function (t) {
    t.state.restore <- ::Tales.tolerateRfAI();
    yield ::APT.recoverBattle(t, @(_max, _thrust) _max - _thrust, ["perks/perk_dodge"]);
    t.state.restore();
    local b = firstPick();
    t.probe("first pick", b);
    t.eq(b.what, "ai_recover", "first pick");
});
