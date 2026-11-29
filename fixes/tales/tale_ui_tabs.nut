// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_fixes@dev mod_hooks mod_msu stdlib@dev
// needs: ui

local panel = "Screens.WorldCharacterScreen.mRightPanelModule";

test("P switches to perks, I back to the stash, then closes the screen", function (t) {
    ::World.State.showCharacterScreen();
    yield t.until(@(t) !::World.State.m.CharacterScreen.isAnimating(), 120, "the screen faded in");
    ::World.State.onKeyInput({getKey = @() 26, getState = @() 0});
    yield t.untilJs(panel + ".mPerksModule.isVisible()");
    t.shot("perks");
    ::World.State.onKeyInput({getKey = @() 19, getState = @() 0});
    yield t.untilJs(panel + ".mInventoryModule.isVisible()");
    t.shot("stash");
    t.eq(::World.State.m.CharacterScreen.isVisible(), true, "the screen stays open");
    ::World.State.onKeyInput({getKey = @() 19, getState = @() 0});
    yield t.until(@(t) !::World.State.isInCharacterScreen(), 120, "I closes it from the stash");
});
