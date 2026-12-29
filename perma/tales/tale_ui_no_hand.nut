// mode: campaign seed=bbtest-battle fresh=1
// matrix: vanilla, reforged, legends
// mods: mod_perma_hackflow@dev mod_hooks mod_msu stdlib@dev
//       reforged: mod_reforged
//       legends: mod_legends
// include: lib/helpers.nut
// needs: ui

local module = "Screens.WorldCharacterScreen.mCharacterPanelModule.mPaperdollModule";
local picture = @(t) t.js(module + ".mRightEquipmentSlots.LeftHand.Container"
    + ".find('.image-layer img:first').attr('src').replace(/.*\\//, '')");
local next = @(t) t.js("Screens.WorldCharacterScreen.mDataSource.switchToNextBrother(), true");

test("a bro without a hand has a cross in place of a shield, others don't", function (t) {
    local bros = t.roster();
    ::PeT.loseHand(bros[0]);
    foreach (slot in [::Const.ItemSlot.Mainhand, ::Const.ItemSlot.Offhand]) {
        local items = bros[1].getItems(), item = items.getItemAtSlot(slot);
        if (item != null && item != -1) items.unequip(item);
    }
    ::World.State.showCharacterScreen();
    yield t.until(@(t) ::World.State.m.CharacterScreen.isVisible()
        && !::World.State.m.CharacterScreen.isAnimating(), 600, "the screen is shown");
    local seen = [picture(t)];
    for (local i = 1; i < bros.len(); i++) {
        next(t);
        yield t.frames(5);
        seen.push(picture(t));
    }
    next(t);
    yield t.frames(5);
    seen.push(picture(t));
    // Legends has its own picture of an empty slot
    local empty = t.js(module + ".mRightEquipmentSlots.LeftHand.BackgroundImage"
        + ".replace(/.*\\//, '')");
    local cross = "inventory_slot_no_hand.png";
    t.eq(seen.filter(@(_, p) p == cross).len(), 2, "only the first one, again after the others");
    t.eq([seen[0], seen[1], seen.top()], [cross, empty, cross]);
});
