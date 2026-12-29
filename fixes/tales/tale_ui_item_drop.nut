// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_fixes@dev mod_hooks mod_msu stdlib@dev
// needs: ui

// The right button sells or takes an item even while the left one holds it, the drag starts all the
// same. Any button released ends it, so the emptied slot is dropped onto itself.

local function drag(t, _slot) {
    t.js("window.fxSlot = " + _slot + ", window.fxMouse = function (type, which, dx) {"
        + "var at = window.fxSlot.offset(), w = window.fxSlot.width(), h = window.fxSlot.height();"
        + "(type === 'mousedown' ? window.fxSlot : $(document)).trigger($.Event(type,"
        + " {which: which, pageX: at.left + w / 2 + dx, pageY: at.top + h / 2}));"
        + "}, true");
    t.js("fxMouse('mousedown', 1, 0), fxMouse('mousemove', 1, 3), true");
    // Drop targets are looked for a moment after the move
    return t.untilJs("fxSlot.hasClass('is-drop-target')");
}
local function rightDown(t) {
    t.js("fxMouse('mousedown', 3, 3), true");
    return t.untilJs("fxSlot.data('item').isEmpty");
}
// A drop asks the game twice, then errors reach the log
local function rightUp(t) {
    t.js("fxMouse('mouseup', 3, 3), true");
    return t.frames(10);
}
local dragged = @(t) t.js("$('.is-proxy, .is-dragged').length");

test("an item sold while dragged isn't dropped after that", function (t) {
    local idx = ::World.Assets.getStash().add(::new("scripts/items/weapons/knife"));
    local town = ::Tales.townWith("building.weaponsmith");
    ::World.State.enterLocation(town);
    yield t.until(@(t) ::World.State.getTownScreen().isVisible()
        && !::World.State.getTownScreen().isAnimating(), 120, "the town screen is shown");
    town.getBuilding("building.weaponsmith").onClicked(::World.State.getTownScreen());
    local shop = "Screens.WorldTownScreen.mShopDialogModule";
    yield t.untilJs(shop + ".isVisible() && $('.velocity-animating').length === 0");

    yield drag(t, shop + ".mStashSlots[" + idx + "]");
    yield rightDown(t);
    local money = ::World.Assets.getMoney();
    yield rightUp(t);
    t.eq(dragged(t), 0, "nothing is left dragged");
    t.eq(::World.Assets.getMoney(), money, "sold once");
});

test("an item isn't dropped before its sale is done either", function (t) {
    local idx = ::World.Assets.getStash().add(::new("scripts/items/weapons/knife"));
    local town = ::Tales.townWith("building.weaponsmith");
    ::World.State.enterLocation(town);
    yield t.until(@(t) ::World.State.getTownScreen().isVisible()
        && !::World.State.getTownScreen().isAnimating(), 120, "the town screen is shown");
    town.getBuilding("building.weaponsmith").onClicked(::World.State.getTownScreen());
    local shop = "Screens.WorldTownScreen.mShopDialogModule";
    yield t.untilJs(shop + ".isVisible() && $('.velocity-animating').length === 0");

    drag(t, shop + ".mStashSlots[" + idx + "]");
    t.js("fxMouse('mousedown', 3, 3), true");
    yield rightUp(t);
    t.eq(dragged(t), 0, "nothing is left dragged");
    t.eq(t.js("fxSlot.data('item').isEmpty"), true, "it's sold");
});

local results = @() ::Tactical.State.m.TacticalCombatResultScreen;

test("an item left on a battlefield while dragged isn't dropped after that", function (t) {
    local idx = ::World.Assets.getStash().add(::new("scripts/items/weapons/knife"));
    ::Settings.getGameplaySettings().AutoLoot = false;
    local battle = t.battle({entities = ::Tales.thugs(1), maxFrames = 6000, player = function (_t) {
        if (::Tactical.State.isInLoadingScreen()) return;
        ::Tactical.State.m.__autoplayLeft <- true;
        ::Tales.killAll();
    }});
    yield t.until(@(t) ::Tales.inBattle() && results().isVisible() && !results().isAnimating(),
        6000, "the results are shown");
    ::__lastCombatResult <- ::Tactical.Entities.getCombatResult();
    t.js("Screens.TacticalCombatResultScreen.switchToLootPanel(), true");
    local loot = "Screens.TacticalCombatResultScreen.mLootPanel";
    yield t.untilJs(loot + ".isVisible() && $('.velocity-animating').length === 0");

    yield drag(t, loot + ".mStashSlots[" + idx + "]");
    yield rightDown(t);
    local left = ::Tactical.CombatResultLoot.getNumberOfFilledSlots();
    yield rightUp(t);
    t.eq(dragged(t), 0, "nothing is left dragged");
    t.eq(::Tactical.CombatResultLoot.getNumberOfFilledSlots(), left, "left once");

    results().onLeaveButtonPressed();
    yield battle;
});
