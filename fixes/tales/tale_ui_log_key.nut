// mode: campaign seed=bbtest-battle fresh=1
// matrix: vanilla, reforged, compact
// mods: mod_fixes@dev mod_msu stdlib@dev
//       reforged: mod_reforged
//       compact: mod_compact_combat_log@../../../3rdparty/mod_compact_combat_log
// needs: ui

local L = 22;
local log = "Screens.TacticalScreen.mTopbarEventLogModule";
local expanded = log + ".mIsExpanded";

local function press(_key, _modifier = 0) {
    ::Tactical.State.onKeyInput({
        getKey = @() _key, getState = @() 0, getModifier = @() _modifier
    });
}

// Runs steps on the first player's turn, the page gets a key's call a few frames later
local function inBattle(_steps) {
    local steps = [::Tales.wait(30)];
    foreach (s in _steps) steps.extend([s, ::Tales.wait(30)]);
    return {entities = ::Tales.thugs(1), maxFrames = 3000,
        player = ::Tales.scripted(steps, @() ::World.getPlayerRoster().getAll()[0], @() true)};
}

test("L expands the combat log and folds it back", function (t) {
    t.state.got <- [];
    local note = @(t) t.state.got.push(t.js(expanded));
    yield t.battle(inBattle([note, @(t) press(L), note, @(t) press(L), note]));
    t.eq(t.state.got, [false, true, false]);
});

test("the log unfolds and folds fast by its button too", function (t) {
    t.state.got <- [];
    local click = @(t) t.js(log + ".ExpandButton.click(), true");
    local note = @(t) t.state.got.push(t.js("[" + expanded + ", " + log + ".mExpandDelay]"));
    yield t.battle(inBattle([click, note, click, note]));
    t.eq(t.state.got, [[true, 80], [false, 80]]);
});

test("Ctrl+L and L on the character screen leave the log alone", function (t) {
    t.state.got <- [];
    local note = @(t) t.state.got.push(t.js(expanded));
    yield t.battle(inBattle([
        @(t) press(L, 2), note,
        @(t) ::Tactical.State.showCharacterScreen(), @(t) press(L), note,
        @(t) ::Tactical.State.hideCharacterScreen()
    ]));
    t.eq(t.state.got, [false, false]);
});

test("the button's tooltip tells the key", function (t) {
    local tip = ::TooltipScreen.m.TooltipEvents.general_queryUIElementTooltipData(
        null, "tactical-screen.topbar.event-log-module.ExpandButton", null);
    t.eq(tip[0].text, "Expand/Retract Event Log (L)");
});
