// mode: campaign
// matrix: vanilla, reforged, legends
// mods: mod_fixes@dev stdlib@dev
//       reforged: mod_reforged
//       legends: mod_legends
// needs: ui worldgen

// A notch of the wheel comes to the page as 30 of jquery.mousewheel's, in the original too
local function notchTest(id, module) {
    test("a notch of the wheel moves the list in " + id + " by a row, not a page", function (t) {
        // Legends' campaign start leaves its legendary locations event on the menu stack a moment
        yield t.until(@() !::World.State.getMenuStack().hasBacksteps(), 300, "the world map idle");
        local town = ::Tales.townWith("building." + id);
        if (town == null) throw "no town with " + id;
        ::World.State.enterLocation(town);
        yield t.until(@(t) ::World.State.getTownScreen().isVisible()
            && !::World.State.getTownScreen().isAnimating(), 120, "the town screen is shown");
        town.getBuilding("building." + id).onClicked(::World.State.getTownScreen());
        module = "Screens.WorldTownScreen." + module;
        yield t.untilJs(module + ".isVisible()");

        t.js(module + ".mListScrollContainer.append('<div style=\"height: 5000px\"/>'), true");
        local scroll = "Math.round($('.aciSb_cnt', " + module + ".mListContainer).scrollTop())";
        t.eq(t.js(scroll), 0, "at the top");
        // The scroll bar measures the content on its own timer
        yield t.untilJs("(" + module + ".mListContainer.trigger('mousewheel', [-30]), "
            + scroll + ") > 0");
        t.eq(t.js(scroll), 106, "one notch");
    });
}
notchTest("temple", "mTempleDialogModule");
notchTest("training_hall", "mTrainingDialogModule");
notchTest("taxidermist", "mTaxidermistDialogModule");
