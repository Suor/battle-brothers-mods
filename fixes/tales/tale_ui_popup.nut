// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_fixes@dev mod_hooks mod_msu stdlib@dev
// needs: ui

test("Esc closes the perk unlock popup, not the character screen", function (t) {
    t.roster()[0].setPerkPoints(1);
    ::World.State.showCharacterScreen();
    yield t.untilJs("Screens.WorldCharacterScreen.mRightPanelModule.mPerksModule.mPerkTree");
    yield t.until(@(t) !::World.State.m.CharacterScreen.m.Animating, 120, "the screen faded in");
    t.js("Screens.WorldCharacterScreen.mRightPanelModule.switchToPerks(), true");
    t.js("Screens.WorldCharacterScreen.mRightPanelModule.mPerksModule.mPerkTree[0][0].Container.click(), true");
    yield t.untilJs("$('.unlock-perk-popup').length > 0");

    // The popup takes Esc's keyup first, then the game gets the key
    t.js("$(document).trigger($.Event('keyup', {which: 27, keyCode: 27})), true");
    ::World.State.helper_handleCharacterScreenKeyInput({getKey = @() 41});
    yield t.frames(30);
    t.eq(t.js("$('.unlock-perk-popup').length"), 0, "the popup closed");
    t.eq(::World.State.m.CharacterScreen.isVisible(), true, "the screen stays");
});
