// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_autopilot_new@dev mod_ap_probe stdlib@dev
// include: lib/helpers.nut

// A bro on AI gets the behaviors using his skills, whichever monster's or mage's they are.

// Behaviors _bro gets on AI with _skills on top of those he gets without
local function gains(_bro, _skills) {
    local had = {}, name = {};
    foreach (n, id in ::Const.AI.Behavior.ID) name[id] <- n;
    _bro.enableAIControl();
    foreach (b in _bro.getAIAgent().m.Behaviors) had[b.getID()] <- true;
    _bro.cancelAIControl();
    foreach (s in _skills) _bro.getSkills().add(::new("scripts/skills/actives/" + s));
    _bro.enableAIControl();
    local ret = _bro.getAIAgent().m.Behaviors.filter(@(_, b) !(b.getID() in had))
        .map(@(b) name[b.getID()]);
    _bro.cancelAIControl();
    ret.sort();
    return ret;
}

test("skills his agent has no behavior for bring theirs", function (t) {
    t.eq(gains(::Tales.byName("Bertel"), ["sleep_skill", "gruesome_feast", "horror_skill"]),
         ["GruesomeFeast", "Horror", "Sleep"], "Bertel's new behaviors");
});

test("a skill one of his behaviors uses already brings nothing", function (t) {
    t.eq(gains(::Tales.byName("Bertel"), ["charge", "lunge_skill"]), [], "Bertel's new behaviors");
});

test("bombs, nets, poisons go by their settings, an archer doesn't rotate, no one merges",
     function (t) {
    ::APT.setting("nets", false);
    ::APT.setting("bombs", false);
    ::APT.setting("poisons", false);
    t.eq(gains(::Tales.byName("Torkel"), ["throw_fire_bomb_skill", "throw_net", "rotation",
                                          "merge_golem_skill", "crack_the_whip_skill"]),
         [], "Torkel's new behaviors");
});
