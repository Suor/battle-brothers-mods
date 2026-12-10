// mode: campaign seed=bbtest-battle
// stages: ac -> without
// mods: mod_msu stdlib@dev mod_pandoras_hobby
//       ac: mod_AC@dev

// A dreadwolf grown under AC loads with AC removed: Pandora's Hobby's own collar, its own name.
// Our own direwolf loads as a vanilla wardog with a clean name.

stage("ac", function () {
    test("a grown dreadwolf in the stash", function (t) {
        local wolf = ::new("scripts/items/accessory/ph_dreadwolf_item");
        wolf.addXP(3000);
        ::World.Assets.getStash().add(wolf);
        ::World.Assets.getStash().add(::new("scripts/items/weapons/knife"));
        ::World.Flags.set("ACT_name", wolf.getName());
        local ours = ::new("scripts/items/accessory/wardog_item");
        ours.setType(::Const.Companions.TypeList.Direwolf);
        ours.addXP(3000);
        ::World.Assets.getStash().add(ours);
        ::World.Flags.set("ACT_ours", ours.getName());
        t.save("company");
    });
});

test("loads, the items after it too", function (t) {
    yield t.load("company");
    local got = [];
    foreach (item in ::World.Assets.getStash().getItems())
        if (item != null && ["accessory.ph_dreadwolf", "weapon.knife", "accessory.wardog"].find(item.getID()) != null)
            got.push([item.getID(), item.getName()]);
    t.eq(got, [["accessory.ph_dreadwolf", ::World.Flags.get("ACT_name")], ["weapon.knife", "Knife"],
        ["accessory.wardog", ::World.Flags.get("ACT_ours")]]);
});
