// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_reforged==0.9.3 mod_autopilot_new@dev mod_ap_probe stdlib@dev
// include: lib/helpers.nut

// Recover weighed under Reforged, in ::APT.recoverBattle: Wendel next to a thug, his fatigue set on his first turn
local function firstPick() {
    local b = ::APT.autoBehaviors("Wendel")[0];
    local score = @(_id) _id in b.scores ? b.scores[_id] : 0;
    return {what = b.what, round = b.round, recover = score("ai_recover"),
        attack = score("ai_attack_default")};
}

// Worn out, one Thrust left: Recover outweighs it
test("recover: worn out, Dodge, Recover outweighs Thrust", {needs = ["map"]}, function (t) {
    t.state.restore <- ::Tales.tolerateRfAI();
    yield ::APT.recoverBattle(t, @(_max, _thrust) _max - _thrust, ["perks/perk_dodge"]);
    t.state.restore();
    local b = firstPick();
    t.probe("first pick", b);
    t.eq([b.recover > b.attack, b.recover <= 2 * b.attack], [true, true],
        "recover over attack, at most twice it");
});
