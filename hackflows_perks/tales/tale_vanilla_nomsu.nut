// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_hackflows_perks@dev mod_hooks stdlib@dev
// include: lib/vanilla.nut

test("vanilla without MSU: Potential still grows", function (t) {
    t.eq(::Hooks.hasMod("mod_msu"), false, "no MSU");
    local bro = ::Tales.hire("beggar_background");
    ::HPV.pickPotential(bro).m.WillSucceed = true;
    ::HPV.levelTo(bro, 5);
    t.eq(::HPV.potentialID(bro), "perk.hackflows.potential_1", "stage at level 5");
});
