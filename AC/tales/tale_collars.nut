// mode: menu
// matrix: reforged, hardened
// mods: mod_AC@dev stdlib@dev
//       reforged: mod_reforged
//       hardened: mod_hardened

// AC replaces what the collars do, what Reforged and Hardened change in them stays on top.

local function collar(_script) {
    local item = ::new("scripts/items/accessory/" + _script);
    return [item.getID(), item.getType(), item.m.Value, item.getStaminaModifier(),
        "HD_ActionPointModifier" in item.m ? item.m.HD_ActionPointModifier : null];
}

test("collars are ours with the changes of others", function (t) {
    local T = ::Const.Companions.TypeList, got = {};
    foreach (name in ["wardog", "armored_wardog", "warhound", "wolf"])
        got[name] <- collar(name + "_item");
    t.eq(got, ::Tales.hasMod("mod_hardened") ? {
        wardog = ["accessory.wardog", T.Wardog, 250, 0, -2],
        armored_wardog = ["accessory.armored_wardog", T.WardogArmor, 450, 0, null],
        warhound = ["accessory.warhound", T.Warhound, 400, 0, -2],
        wolf = ["accessory.warwolf", T.Warwolf, 800, 0, -2]
    } : {
        wardog = ["accessory.wardog", T.Wardog, 200, -3, null],
        armored_wardog = ["accessory.armored_wardog", T.WardogArmor, 400, 0, null],
        warhound = ["accessory.warhound", T.Warhound, 250, -3, null],
        wolf = ["accessory.warwolf", T.Warwolf, 800, -3, null]
    }, "[ID, type, value, fatigue, Hardened's AP]");
});
