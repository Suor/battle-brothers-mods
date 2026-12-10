// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_fixes@dev mod_hooks mod_msu stdlib@dev
// needs: ui

test("Alt+click repair of a whole stash item in a shop does nothing", function (t) {
    local town = ::Tales.townWith("building.weaponsmith");
    t.ok(town != null, "a town with a weaponsmith");
    ::World.State.enterLocation(town);
    // The town screen takes the shop only once it's shown
    yield t.until(@(t) ::World.State.getTownScreen().isVisible() && !::World.State.getTownScreen().isAnimating(), 120,
        "the town screen is shown");
    town.getBuilding("building.weaponsmith").onClicked(::World.State.getTownScreen());
    local item = ::new("scripts/items/weapons/knife");
    local idx = ::World.Assets.getStash().add(item);
    local money = ::World.Assets.getMoney();
    local shop = "Screens.WorldTownScreen.mShopDialogModule";
    yield t.untilJs(shop + ".isVisible()");

    t.js(shop + ".repairItem(" + idx + "), true");
    // The shop's answers come in order, so this one comes after the repair's
    t.js("SQ.call(" + shop + ".mSQHandle, 'queryShopInformation', null, function () { window.fxShopAnswered = true }), true");
    yield t.untilJs("window.fxShopAnswered");
    // Page errors reach the log a frame later
    yield t.frames(1);
    t.eq(item.getCondition(), item.getConditionMax(), "the item is whole");
    t.eq(::World.Assets.getMoney(), money, "no money spent");
});
