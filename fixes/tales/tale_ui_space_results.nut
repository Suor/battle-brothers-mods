// mode: campaign seed=bbtest-battle fresh=1
// matrix: vanilla, reforged, compact, legends
// mods: mod_fixes@dev mod_msu stdlib@dev
//       reforged: mod_reforged
//       compact: mod_compact_combat_log@../../../3rdparty/mod_compact_combat_log
//       legends: mod_legends
// needs: ui

local results = @() ::Tactical.State.m.TacticalCombatResultScreen;
local onLoot = "Screens.TacticalCombatResultScreen.mLootPanel.isVisible()";

local function space() {
    return ::Tactical.State.onKeyInput({
        getKey = @() 40, getState = @() 0, getModifier = @() 0
    });
}
// A battle won at once, its results left to the tale to go through
local function won(t, _autoLoot) {
    ::Settings.getGameplaySettings().AutoLoot = _autoLoot;
    return t.battle({entities = ::Tales.thugs(1), maxFrames = 6000, player = function (_t) {
        if (::Tactical.State.isInLoadingScreen()) return;
        ::Tactical.State.m.__autoplayLeft <- true;
        ::Tales.killAll();
    }});
}
local shown = @() ::Tales.inBattle() && results().isVisible() && !results().isAnimating();
local read = @() ::Time.getRealTimeF() - results().m.fx_ShownAt > 1.1;
local function setLoot(_items) {
    ::__lastCombatResult <- ::Tactical.Entities.getCombatResult();
    ::Tactical.CombatResultLoot.assign(_items);
}
local sword = @() ::new("scripts/items/weapons/arming_sword");

test("Space goes on to the loot, then leaves with it", function (t) {
    local battle = won(t, true);
    yield t.until(shown, 6000, "the results are shown");
    t.state.sword <- sword();
    setLoot([t.state.sword]);
    space();
    yield t.frames(20);
    t.eq(t.js(onLoot), false, "too early to have read it");

    yield t.until(read, 6000, "a second passed");
    space();
    yield t.untilJs(onLoot);
    t.eq(shown(), true, "still on the results");
    space();
    yield battle;
    local found = ::World.Assets.getStash()
        .getItemByInstanceID(t.state.sword.getInstanceID());
    t.eq(found != null, true, "the loot is taken");
});

test("Space doesn't leave loot behind", function (t) {
    local battle = won(t, false);
    yield t.until(shown, 6000, "the results are shown");
    setLoot([sword()]);
    yield t.until(read, 6000, "a second passed");
    space();
    yield t.untilJs(onLoot);
    space();
    yield t.frames(60);
    t.eq([shown(), t.js(onLoot)], [true, true], "auto loot is off");

    ::Settings.getGameplaySettings().AutoLoot = true;
    local free = ::Stash.getNumberOfEmptySlots();
    setLoot(array(free + 1).map(@(_) sword()));
    space();
    yield t.frames(60);
    t.eq([shown(), t.js(onLoot)], [true, true], "more than fits");

    setLoot([]);
    space();
    yield battle;
});
