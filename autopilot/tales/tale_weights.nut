// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_reforged mod_autopilot_new@dev mod_ap_probe mod_msu stdlib@dev
// include: lib/helpers.nut

// A bro's own weights: how much he trusts his chances to hit and likes a behavior.

local ID = ::Const.AI.Behavior.ID, S = {seen = {}, weights = null};
local function think(_name) {
    local bro = ::Tales.byName(_name);
    bro.enableAIControl();
    local agent = bro.getAIAgent(), foe = ::Tales.hostiles()[0], skills = bro.getSkills();
    agent.onUpdate();
    agent.onUpdate();
    local r = {
        rally = agent.getProperties().BehaviorMult[ID.Rally]
        hitchance = agent.getProperties().TargetPriorityHitchanceMult
        odds = ::Autopilot.shotOdds(skills.getAttackOfOpportunity(), bro, foe).hit
    };
    bro.cancelAIControl();
    return r;
}
local function compare(_e, t) {
    local plain = think("Bertel");
    ::Autopilot.WeightsOf = @(_bro) _bro.getName() == "Bertel" ? {Rally = 3, hit = 0.5} : null;
    local own = think("Bertel"), other = think("Torkel");
    ::Autopilot.WeightsOf = @(_bro) null;
    S.seen = {rally = own.rally / plain.rally, hitchance = own.hitchance / plain.hitchance,
        odds = own.odds / plain.odds, otherRally = other.rally / plain.rally,
        otherHitchance = other.hitchance / plain.hitchance};
}
test("a bro's own weights bend his thinking only", {needs = ["map"]}, function (t) {
    ::Tales.toughen(null, true);
    foreach (name in ["Bertel", "Torkel"])
        ::Tales.equip(::Tales.byName(name), "scripts/items/weapons/arming_sword");
    local p = ::APT.pilot({before = [compare], each = @(_st, t) ::Tales.killAll()});
    yield t.battle({entities = ::Tales.thugs(1), player = p.fn, maxFrames = 30000,
        terrain = "tactical.plains"});
    t.eq(S.seen, {rally = 3.0, hitchance = 0.5, odds = 0.5, otherRally = 1.0, otherHitchance = 1.0},
        "times the plain");
});
