// mode: campaign seed=bbtest-battle fresh=1
// matrix: vanilla, reforged
// mods: mod_background_perks@dev
//       blazing_deserts_plus@../../../3rdparty/blazing_deserts_plus
//       mod_nonhuman_recruits
//       mod_hooks mod_msu stdlib@dev
//       reforged: mod_reforged

// Backgrounds of Blazing Deserts+ and Non-Human Recruits get perks that fit them

local BDP = ["blade_dancer", "crownling", "indemnifier", "priest", "treasure_hunter"];
local NHR = ["alp", "geist", "goblin_ambusher", "goblin_shaman", "goblin_skirmisher",
    "goblin_wolfrider", "hexe", "nachzehrer", "necromancer", "necrosavant", "orc_berserker",
    "orc_warrior", "orc_young", "schrat", "unhold", "unhold_bog", "unhold_frost"];

local function chancesOf(_key) {
    return _key in ::BgPerks.chances ? ::BgPerks.chances[_key] : {};
}
// Everything a background may roll rolls
local function recruitLucky(_key) {
    local chances = chancesOf(_key), sure = {};
    foreach (perk, _ in chances) sure[perk] <- 100;
    ::BgPerks.chances[_key] <- sure;
    local bro = ::Tales.recruit(_key + "_background");
    ::BgPerks.chances[_key] <- chances;
    return bro;
}
local keys = clone BDP;
foreach (kind in NHR) keys.push("nhr_" + kind);

test("each background has perks to roll", function (t) {
    t.eq(keys.filter(@(_, key) chancesOf(key).len() == 0), [], "backgrounds with no chances");
});

test("each perk rolled is given, points untouched", function (t) {
    local missing = [], spent = [];
    local reforged = ::Hooks.hasMod("mod_reforged");
    foreach (key in keys) {
        local bro = recruitLucky(key);
        foreach (perk, _ in chancesOf(key)) {
            local id = "perk." + perk;
            // Trees of Reforged are random
            local can = reforged ? bro.getPerkTree().hasPerk(id)
                : ::Const.Perks.findById(id) != null;
            if (can && !bro.getSkills().hasSkill(id)) missing.push(key + " " + perk);
        }
        if (bro.m.PerkPoints != bro.m.Level - 1 || bro.m.PerkPointsSpent != 0) spent.push(key);
    }
    t.eq([missing, spent], [[], []], "not given, points differ");
});

test("nobody rolls what is in his blood", function (t) {
    local useless = [];
    local innate = {
        IsSpecializedInBows = "mastery.bow"
        IsSpecializedInSwords = "mastery.sword", IsSpecializedInSpears = "mastery.spear"
        IsSpecializedInThrowing = "mastery.throwing"
    };
    foreach (key in keys) {
        local saved = chancesOf(key), all = ::BgPerks.chances.ALL;
        ::BgPerks.chances[key] <- {};
        ::BgPerks.chances.ALL = {};
        local bro = ::Tales.recruit(key + "_background");
        ::BgPerks.chances[key] <- saved;
        ::BgPerks.chances.ALL = all;
        foreach (perk, _ in saved)
            if (bro.getSkills().hasSkill("perk." + perk)) useless.push(key + " " + perk);
        local props = bro.getCurrentProperties();
        foreach (prop, perk in innate)
            if (props[prop] && perk in saved) useless.push(key + " " + perk);
    }
    t.eq(useless, [], "perks he has without rolling");
});
