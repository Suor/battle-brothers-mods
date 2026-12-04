// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_hooks mod_msu
// needs: ui

// Cost of a perk tree stamp vs rebuilding the tree's DOM, ms per call
test("tree stamp vs rebuild", function (t) {
    ::World.State.showCharacterScreen();
    yield t.until(@(t) !::World.State.m.CharacterScreen.isAnimating(), 300, "the screen faded in");
    t.js("Screens.WorldCharacterScreen.mRightPanelModule.switchToPerks(), true");
    local r = t.js("(function () {"
        + " var m = Screens.WorldCharacterScreen.mRightPanelModule.mPerksModule, tree = m.mDataSource.getPerkTrees();"
        + " var stamp = function (_t) { var s = ''; for (var r = 0; r < _t.length; ++r) {"
        + "   for (var i = 0; i < _t[r].length; ++i) s += _t[r][i].ID + ','; s += '|'; } return s; };"
        + " var n = 0; for (var r = 0; r < tree.length; ++r) n += tree[r].length;"
        + " var N = 2000, t0 = Date.now(); for (var k = 0; k < N; ++k) stamp(tree); var t1 = Date.now();"
        + " var M = 30; for (var k = 0; k < M; ++k) { m.resetPerkTree(m.mPerkTree); m.onPerkTreeLoaded(null, tree); }"
        + " var t2 = Date.now();"
        + " m.loadPerkTreesWithBrotherData(m.mDataSource.getSelectedBrother());"
        + " return JSON.stringify({perks: n, stampMs: (t1 - t0) / N, rebuildMs: (t2 - t1) / M, ua: navigator.userAgent}); })()");
    t.log("STAMP " + r);
    t.shot("after");
});
