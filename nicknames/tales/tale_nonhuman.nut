// mode: campaign seed=bbtest-nick fresh=1
// mods: mod_nicknames@dev mod_nonhuman_recruits==1.6.0 stdlib@dev
// include: lib/helpers.nut

// Non-Human Recruits' bros: DailyCost is 0, the wage is in a flag, most attributes have no spread

local backgrounds = ["orc_young", "orc_warrior", "orc_berserker", "goblin_skirmisher",
    "goblin_ambusher", "goblin_shaman", "goblin_wolfrider", "hexe", "necromancer", "unhold",
    "unhold_bog", "unhold_frost", "alp", "nachzehrer", "schrat", "geist", "necrosavant"
].map(@(k) "nhr_" + k + "_background");

// No traits and no talents, so an attribute differs from its range by nothing
local function plain(_background) {
    local bro = ::World.getTemporaryRoster().create("scripts/entity/tactical/player");
    bro.setStartValuesEx([_background], false);
    bro.m.Talents = [];
    return bro;
}

test("KB8: cost factor follows the wage a non-human is hired for", function (t) {
    ::NickT.resetState();
    local town = ::World.EntityManager.getSettlements()[0], bad = [];
    foreach (kind in ::NHR.Kinds)
        for (local i = 0; i < 10; i++) {
            local bro = ::World.getTemporaryRoster().create("scripts/entity/tactical/player");
            local wage = ::NHR[kind.Make](bro, town).Wage;
            local got = ::NickT.factorsWithPrefix(::Nicknames.buildFactorSet(bro), "cost.");
            local want = wage >= 20 ? ["cost.high"] : wage <= 10 ? ["cost.low"] : [];
            if (!::Tales.equal(got, want))
                bad.push(bro.getBackground().getID() + " " + wage + ": " + ::Tales.repr(got));
        }
    t.eq(bad, []);
    ::World.getTemporaryRoster().clear();
});

test("KB9: an attribute with no spread isn't low", function (t) {
    ::NickT.resetState();
    local bad = [];
    foreach (name in backgrounds) {
        local bro = plain(name), change = bro.getBackground().onChangeAttributes();
        local fs = ::Nicknames.buildFactorSet(bro);
        foreach (attr, br in ::Nicknames.BaseAttrRanges)
            if (br[0] + change[attr][0] >= br[1] + change[attr][1]
                    && "attr." + attr + ".low" in fs)
                bad.push(name + " " + attr);
    }
    t.eq(bad, []);
    ::World.getTemporaryRoster().clear();
});

test("a trait still lowers an attribute with no spread", function (t) {
    ::NickT.resetState();
    local bro = plain("nhr_unhold_background");
    bro.getSkills().add(::new("scripts/skills/traits/fat_trait"));  // Stamina -10
    local fs = ::Nicknames.buildFactorSet(bro);
    t.eq(::NickT.factorsWithPrefix(fs, "attr."), ["attr.Stamina.low"]);
    ::World.getTemporaryRoster().clear();
});

test("a non-human gets the group of its kind", function (t) {
    ::NickT.resetState();
    local got = {};
    foreach (name in backgrounds) {
        local fs = ::NickT.factorsWithPrefix(::Nicknames.buildFactorSet(plain(name)), "group.");
        fs = fs.filter(@(_, f) f != "group.combat" && f != "group.lowborn");
        if (fs.len() > 0) got[name.slice(4, name.find("_background"))] <- fs;
    }
    t.eq(got, {
        orc_young = ["group.orc"], orc_warrior = ["group.orc"], orc_berserker = ["group.orc"]
        goblin_skirmisher = ["group.goblin"], goblin_ambusher = ["group.goblin"]
        goblin_shaman = ["group.goblin"], goblin_wolfrider = ["group.goblin"]
        unhold = ["group.unhold"], unhold_bog = ["group.unhold"], unhold_frost = ["group.unhold"]
        necromancer = ["group.necro"]
    });
    ::World.getTemporaryRoster().clear();
});

test("only orcs and goblins are called Greenie", function (t) {
    ::NickT.resetState();
    local got = [];
    foreach (name in backgrounds) {
        local titles = ::Nicknames.buildCandidates(plain(name)).map(@(c) c.title);
        if (titles.find("Greenie") != null) got.push(name.slice(4, name.find("_background")));
    }
    got.sort();
    t.eq(got, ["goblin_ambusher", "goblin_shaman", "goblin_skirmisher", "goblin_wolfrider",
        "orc_berserker", "orc_warrior", "orc_young"]);
    ::World.getTemporaryRoster().clear();
});
