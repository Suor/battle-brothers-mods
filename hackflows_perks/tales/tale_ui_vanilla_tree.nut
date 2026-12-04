// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_hackflows_perks@dev mod_necro@dev mod_druid@dev mod_hooks mod_msu stdlib@dev
// needs: ui

// A pauper's own tree in the character screen next to the older necro's and druid's: every switch between
// a stock bro, paupers, a necro and a druid shows the tree of the selected one.

local perks = "Screens.WorldCharacterScreen.mRightPanelModule.mPerksModule";
local stampJs = "(function (t) { return t.map(function (r) { return r.map(function (p) { return p.ID }).join(',') }).join('|') })";

local function stamp(_tree) {
    return ::Tales.join("|", _tree.map(@(row) ::Tales.join(",", row.map(@(p) p.ID))));
}
local function expectedTree(_bro) {
    local data = ::UIDataHelper.convertEntityToUIData(_bro, null);
    foreach (key in ["necro_perkTree" "druid_perkTree" "customPerkTree"])
        if (key in data) return stamp(data[key]);
    return stamp(::Const.Perks.Perks);
}

test("switching bros shows each one's tree", function (t) {
    local bros = {
        f = ::Tales.hire("farmhand_background")
        b = ::Tales.hire("beggar_background")
        b2 = ::Tales.hire("beggar_background")
        n = ::Tales.hire("necro_background")
        d = ::Tales.hire("druid_background")
    };
    bros.b.m.PerkPoints = 1;
    bros.b.unlockPerk("perk.hackflows.potential_0");
    t.eq(::Tales.uniq(["f" "b" "n" "d"].map(@(k) expectedTree(bros[k]))).len(), 4, "stock, pauper, necro and druid trees differ");

    ::World.State.showCharacterScreen();
    yield t.until(@(t) !::World.State.m.CharacterScreen.isAnimating(), 300, "the screen faded in");
    t.js("Screens.WorldCharacterScreen.mRightPanelModule.switchToPerks(), true");

    // Every ordered pair of f, b, n, d once
    local path = ["f" "b" "n" "d" "f" "n" "b" "d" "n" "f" "d" "b" "f"];
    local got = [], want = [];
    foreach (i, key in path) {
        t.js("Screens.WorldCharacterScreen.mDataSource.selectedBrotherById(" + bros[key].getID() + "), true");
        yield t.frames(2);
        local prev = i > 0 ? path[i - 1] : "-";
        got.push(prev + ">" + key + " " + (t.js(stampJs + "(" + perks + ".mPerkTree)") == expectedTree(bros[key])));
        want.push(prev + ">" + key + " true");
    }
    t.eq(got, want, "the shown tree is the selected bro's");

    // Both paupers have the same tree: no rebuild, only Potential's state changes
    t.js("Screens.WorldCharacterScreen.mDataSource.selectedBrotherById(" + bros.b.getID() + "), true");
    yield t.frames(2);
    t.js("window.__hpTree = " + perks + ".mPerkTree, true");
    local unlocked = "(function (m) { return [].concat.apply([], m.mPerkTree).filter(function (p) { return p.ID == 'perk.hackflows.potential_0' })[0].Unlocked })(" + perks + ")";
    local was = t.js(unlocked);
    t.js("Screens.WorldCharacterScreen.mDataSource.selectedBrotherById(" + bros.b2.getID() + "), true");
    yield t.frames(2);
    t.eq([was, t.js(unlocked), t.js(perks + ".mPerkTree === window.__hpTree")], [true, false, true],
        "[picked by one, not by another, same tree]");
    t.js("Screens.WorldCharacterScreen.mDataSource.selectedBrotherById(" + bros.b.getID() + "), true");
    yield t.frames(2);
    t.shot("pauper_tree");
});
