// mode: campaign seed=bbtest-battle
// stages: old -> dev
// matrix: ac21, ac22
// mods: mod_AC@dev mod_msu stdlib@dev mod_pandoras_hobby
//       old-ac21: mod_AC==2.1
//       old-ac22: mod_AC==2.2

// Pandora's Hobby's dreadwolf saved under an AC that rewrote its collar loads under this one.

stage("old", function () {
    test("a dreadwolf in the stash", function (t) {
        local stash = ::World.Assets.getStash();
        local wolf = ::new("scripts/items/accessory/ph_dreadwolf_item");
        t.eq(wolf.getID(), "", "the old AC broke it");
        stash.add(wolf);
        stash.add(::new("scripts/items/accessory/wardog_item"));
        t.save("company");
    });
});

test("loads named, a companion of level 1, the items after it too", function (t) {
    yield t.load("company");
    local got = [];
    foreach (item in ::World.Assets.getStash().getItems())
        if (item != null && item.getSlotType() == ::Const.ItemSlot.Accessory)
            got.push([item.getID(), item.getName().find(" the Dreadwolf") != null || item.getID() == "accessory.wardog",
                item.getLevel()]);
    t.eq(got, [["accessory.ph_dreadwolf", true, 1], ["accessory.wardog", true, 1]]);
});
