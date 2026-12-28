// mode: campaign seed=bbtest-battle origin=scenario.bard fresh=1
// mods: mod_bard@dev stdlib@dev
// needs: ui

local Tavern = "Screens.WorldTownScreen.mTavernDialogModule";

// Steps into the tavern as a player does
local function enter(t) {
    local town = ::Tales.townWith("building.tavern");
    ::Tales.Autoplay = false;
    ::World.State.enterLocation(town);
    // The town screen takes a building only once it's shown
    yield t.until(@(t) ::World.State.getTownScreen().isVisible()
        && !::World.State.getTownScreen().isAnimating(), 200, "the town screen is shown");
    town.getBuilding("building.tavern").onClicked(::World.State.getTownScreen());
    yield t.untilJs(Tavern + ".isVisible()");
}

test("Sing: the coins thrown, back to the tavern with them", function (t) {
    foreach (step in enter(t)) yield step;
    local money = ::World.Assets.getMoney();
    t.js(Tavern + ".mBardSing.click(), true");
    yield t.untilJs("Screens.WorldEventScreen.isVisible()");
    local event = ::World.Events.getEvent("event.bard_tavern"), coins = event.getCoins();
    ::World.Events.processInput(0);
    yield t.untilJs(Tavern + ".isVisible()");
    t.eq(::World.Events.hasActiveEvent(), false);
    t.eq(t.js(Tavern + ".mAssets.getValues().Money"), money + coins);
});

test("Sing is not there without a bard", function (t) {
    ::World.getPlayerRoster().remove(t.roster()[0]);
    foreach (step in enter(t)) yield step;
    t.eq(t.js(Tavern + ".mBardSing.is(':visible')"), false);
});
