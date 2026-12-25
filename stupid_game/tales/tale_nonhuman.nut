// mode: campaign seed=bbtest-battle fresh=1
// matrix: vanilla, reforged
// mods: mod_nonhuman_recruits==1.6.0 mod_stupid_game@dev mod_hooks stdlib@dev
//       vanilla: mod_hackflows_perks@dev mod_msu
//       reforged: mod_reforged==0.9.3

// Non-Human Recruits' DailyCost is 0, the real wage is in a flag
test("a non-human recruit is no pauper", function (t) {
    local town = ::World.EntityManager.getSettlements()[0], paupers = [];
    foreach (kind in ::NHR.Kinds) {
        local bro = ::World.getTemporaryRoster().create("scripts/entity/tactical/player");
        ::NHR[kind.Make](bro, town);
        local pauper = ::Hooks.hasMod("mod_reforged")
            ? bro.getPerkTree().hasPerkGroup("pg.rf_pauper") : ::HackflowsPerks.isPauper(bro);
        if (pauper) paupers.push(bro.getBackground().getID());
    }
    ::World.getTemporaryRoster().clear();
    t.eq(paupers, []);
});
