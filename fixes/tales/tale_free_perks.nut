// mode: campaign seed=bbtest-battle fresh=1 origin=scenario.shorn
// mods: mod_fixes@dev backgroundBonuses==1.16.1 mod_the_shorn@~/projects/bbm/3rdparty/the_shorn mod_hooks mod_msu stdlib@dev

local function make(_background) {
    local roster = ::World.getTemporaryRoster();
    local bro = roster.create("scripts/entity/tactical/player");
    bro.setStartValuesEx([_background]);
    local ret = [bro.m.PerkPoints, bro.m.PerkPointsSpent, bro.getSkills().hasSkill("perk.hold_out")];
    roster.remove(bro);
    return ret;
}

test("perks given to a bro being made cost no perk points", function (t) {
    t.eq(make("beggar_background"), [1, 0, true], "a beggar: points, spent, Hold Out");
    t.eq(make("daytaler_background"), [0, 0, true], "a daytaler");
});

test("a perk unlocked later costs a point as before", function (t) {
    local bro = t.roster()[0];
    local id = ["perk.colossus" "perk.fast_adaption" "perk.pathfinder"].filter(@(_, p) !bro.hasPerk(p))[0];
    bro.m.PerkPoints = 1;
    local spent = bro.m.PerkPointsSpent;
    bro.unlockPerk(id);
    t.eq([bro.m.PerkPoints, bro.m.PerkPointsSpent - spent], [0, 1], "points, spent");
});
