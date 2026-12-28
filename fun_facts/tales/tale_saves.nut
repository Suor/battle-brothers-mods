// mode: campaign seed=bbtest-battle
// stages: old -> dev
// mods: mod_fun_facts@dev stdlib@dev
//       old: mod_fun_facts
// include: lib/helpers.nut

// Facts of the living and the fallen saved under the released Fun Facts load under this one.

local function facts(t) {
    local out = {fallen = ::World.Statistics.getFallen().map(@(f) [f.Name, ::FFT.snapshot(f.FunFacts)]),
                 buys = ::FunFacts.Buys.Stats, battle = ::FunFacts.getBattleId()};
    foreach (bro in t.roster()) out[bro.getName()] <- ::FFT.snapshot(bro.m.FunFacts);
    return ::Tales.repr(out);
}

stage("old", function () {
    test("a battle with a bro killed and an injury", function (t) {
        ::Tales.toughen(null, true);
        ::FFT.setSurvival(t.roster()[2], false);
        yield t.battle({entities = ::Tales.thugs(2), player = ::Tales.scripted([
            @(t) t.roster()[1].getSkills().add(::new("scripts/skills/injury/broken_arm_injury")),
            @(t) t.roster()[2].kill(t.roster()[0], ::Tales.attack(t.roster()[0]), ::Const.FatalityType.Smashed),
            @(t) ::Tales.killAll(t.roster()[0])
        ])});
        ::FunFacts.Buys.record("Food", 25, 80);
        t.eq(::World.Statistics.getFallen().len(), 1, "the fallen");
        ::World.Flags.set("FFT_saved", facts(t));
        t.save("company");
    });
});

test("loads as it was", function (t) {
    yield t.load("company");
    t.eq(facts(t), ::World.Flags.get("FFT_saved"));
});
