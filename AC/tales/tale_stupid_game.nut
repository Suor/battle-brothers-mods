// mode: menu
// mods: mod_AC@dev mod_stupid_game@dev mod_msu stdlib@dev

test("Stupid Game makes taming 5 times likelier", function (t) {
    local chance = ::Const.Companions.TameChance;
    t.eq([chance.Default, chance.Beastmaster], [150.0, 225.0]);
});
