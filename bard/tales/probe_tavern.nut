// mode: campaign seed=bbtest-battle origin=scenario.bard fresh=1
// mods: mod_bard@dev stdlib@dev

// Screenshots of the origin's tavern song for the mod page.
// Run by _docs/screenshots.md.

local Tavern = "Screens.WorldTownScreen.mTavernDialogModule";

test("a tavern", function (t) {
    ::Tales.Autoplay = false;
    local town = t.state.town <- ::Tales.townWith("building.tavern");
    ::World.State.enterLocation(town);
    yield t.until(@(t) ::World.State.getTownScreen().isVisible()
        && !::World.State.getTownScreen().isAnimating(), 200, "the town screen is shown");
    t.state.town.getBuilding("building.tavern").onClicked(::World.State.getTownScreen());
    yield t.untilJs(Tavern + ".isVisible()");
    yield t.frames(90);
    t.shot("tavern");
    t.js(Tavern + ".mBardSing.click(), true");
    yield t.untilJs("Screens.WorldEventScreen.isVisible()");
    yield t.frames(90);
    t.shot("song");
    ::World.Events.processInput(1);
    yield t.frames(90);
    t.shot("round");
});
