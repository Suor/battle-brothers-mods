// mode: campaign seed=bbtest-battle
// stages: old -> dev
// matrix: ac126, ac20, ac21, ac22
// mods: mod_AC@dev mod_msu stdlib@dev
//       old-ac126: mod_AC==1.26
//       old-ac20: mod_AC==2
//       old-ac21: mod_AC==2.1
//       old-ac22: mod_AC==2.2
// include: lib/helpers.nut

// A company's companions saved under an older AC load under this one as they were.

local function companions(t) {
    local out = [t.roster()[0].getItems().getItemAtSlot(::Const.ItemSlot.Accessory)];
    foreach (item in ::World.Assets.getStash().getItems())
        if (item != null && "getQuirks" in item) out.push(item);
    return out.map(::ACT.describe);
}

stage("old", function () {
    test("a company with companions", function (t) {
        local dog = ::new("scripts/items/accessory/wardog_item");
        dog.setName("Ritter");
        dog.addXP(3000);
        ::Tales.equip(t.roster()[0], dog);
        local stash = ::World.Assets.getStash();
        foreach (script in ["warhound_item", "wolf_item", "armored_wardog_item"]) {
            local item = ::new("scripts/items/accessory/" + script);
            item.addXP(1500);
            stash.add(item);
        }
        stash.add(::ACT.collar(::Const.Companions.TypeList.Spider));
        t.probe("companions", companions(t));
        ::World.Flags.set("ACT_saved", ::Tales.repr(companions(t)));
        t.save("company");
    });
});

test("loads as it was", function (t) {
    yield t.load("company");
    t.eq(::Tales.repr(companions(t)), ::World.Flags.get("ACT_saved"));
});

test("saves and loads again", function (t) {
    yield t.load("company");
    local before = ::Tales.repr(companions(t));
    t.save("again");
    yield t.load("again");
    t.eq(::Tales.repr(companions(t)), before);
});
