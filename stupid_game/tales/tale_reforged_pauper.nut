// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_reforged==0.9.3 mod_stupid_game@dev mod_hooks stdlib@dev

test("cheap backgrounds get Reforged's pauper perk group", function (t) {
    local got = {};
    foreach (bg in ["beggar_background", "farmhand_background", "hedge_knight_background"]) {
        local bro = ::World.getPlayerRoster().create("scripts/entity/tactical/player");
        bro.setStartValuesEx([bg]);
        got[bg] <- [bro.getBackground().m.DailyCost <= 10, bro.getPerkTree().hasPerkGroup("pg.rf_pauper")];
        ::World.getPlayerRoster().remove(bro);
    }
    t.eq(got, {beggar_background = [true, true], farmhand_background = [false, false],
        hedge_knight_background = [false, false]}, "[cheap, has pauper]");
    t.eq(::Const.Perks.findById("perk.rf_discovered_talent").verifyPrerequisites(t.roster()[0], []), true,
         "Discovered Talent has no prerequisites");
});

test("Promised Potential and Discovered Talent go in any order", function (t) {
    local DT = "perk.rf_discovered_talent", PP = "perk.rf_promised_potential";
    local function open(first, second) {
        local bro = ::World.getPlayerRoster().create("scripts/entity/tactical/player");
        bro.setStartValuesEx(["beggar_background"]);
        foreach (id in [DT, PP, "perk.colossus"])
            if (!bro.getPerkTree().hasPerk(id)) bro.getPerkTree().addPerk(id, 1);
        bro.m.PerkPoints = 3;
        bro.m.PerkPointsSpent = 0;
        bro.unlockPerk(first);
        local ret = [bro.getPerkPointsSpent(), bro.isPerkUnlockable(second)];
        if (first == DT) {
            bro.unlockPerk("perk.colossus");
            ret.push(bro.isPerkUnlockable(second));
        }
        ::World.getPlayerRoster().remove(bro);
        return ret;
    }
    t.eq(open(PP, DT), [1, true], "Potential, then Talent");
    t.eq(open(DT, PP), [1, true, false], "Talent, then Potential, not after a third perk");
    t.eq(open("perk.colossus", PP), [1, false], "Potential after another perk");
});
