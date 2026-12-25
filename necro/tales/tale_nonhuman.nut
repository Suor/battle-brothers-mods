// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_nonhuman_recruits==1.6.0 mod_necro@dev mod_msu mod_hooks stdlib@dev

// Non-Human Recruits has a necromancer of its own, only ours should come for hire
test("Non-Human Recruits brings everyone but its necromancer", function (t) {
    local town = null;
    foreach (s in ::World.EntityManager.getSettlements()) if (!s.isSouthern()) town = s;
    local came = [];
    foreach (kind in clone ::NHR.Kinds) {
        // The only kind to come, and for sure
        local all = ::NHR.Kinds, chance = kind.Chance;
        if ("Check" in kind && !::NHR[kind.Check](town)) continue;
        ::NHR.Kinds = [kind];
        kind.Chance = [100, 100, 100];
        local roster = ::World.getTemporaryRoster();
        roster.clear();
        ::NHR.onRosterUpdated(town, roster);
        foreach (bro in roster.getAll()) came.push(bro.getBackground().getID());
        roster.clear();
        kind.Chance = chance;
        ::NHR.Kinds = all;
    }
    t.eq([came.len() > 0, came.find("background.nhr_necromancer")], [true, null], ::Tales.repr(came));
    t.eq(::NHR.MSUMod.ModSettings.hasSetting("Necromancers"), false, "no dead setting");
});
