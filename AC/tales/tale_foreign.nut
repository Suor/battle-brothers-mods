// mode: menu
// mods: mod_AC@dev mod_msu stdlib@dev mod_ac_foreign_pet

// AC rewrites only its own collars; another mod's companion keeps its create (Pandora's Hobby dreadwolf).

test("another mod's companion keeps its own create", function (t) {
    local item = ::new("scripts/items/accessory/ac_foreign_pet_item");
    t.eq([item.getID(), item.getName(), item.getValue()], ["accessory.ac_foreign_pet", "Fang the Foreign", 1800]);
});

test("AC still names its own collars", function (t) {
    local item = ::new("scripts/items/accessory/wardog_item");
    t.eq([item.getID(), item.getType()], ["accessory.wardog", ::Const.Companions.TypeList.Wardog]);
});
