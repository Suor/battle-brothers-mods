// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_fixes@dev stdlib@dev
// needs: ui

local function esc() {
    ::Tactical.State.onKeyInput({getKey = @() 41, getState = @() 0, getModifier = @() 0});
}

local function cancelled() { ::EscCancelled++; }

// Opens a dialog on the first player's turn, presses Esc and gives what came of it
local function pressEsc(_screen, _open, _enemyRetreats = false) {
    ::EscCancelled <- 0;
    local got = {step = 0};
    return {got = got, battle = {entities = ::Tales.thugs(1), maxFrames = 3000, player = function (t) {
        local ts = ::Tactical.State, dialog = _screen(ts);
        if (got.step == 0) {
            local active = ::Tactical.TurnSequenceBar.getActiveEntity();
            if (active == null || !active.isPlayerControlled()) return;
            _open(ts);
            got.step = 1;
        } else if (got.step == 1) {
            if (!dialog.isVisible() || dialog.isAnimating()) return;
            // Only for the press: seeing the flag, t.battle answers the dialog by itself
            ts.m.IsEnemyRetreatDialogShown = _enemyRetreats;
            esc();
            ts.m.IsEnemyRetreatDialogShown = false;
            got.step = 2;
            got.wait <- 0;
        } else if (got.step == 2) {
            // closing is animated
            if (dialog.isAnimating() || dialog.isVisible() && got.wait++ < 60) return;
            got.open <- dialog.isVisible();
            got.backsteps <- ts.m.MenuStack.hasBacksteps();
            got.retreating <- ts.m.IsAutoRetreat || ts.m.IsFleeing;
            got.skipping <- ::Tactical.TurnSequenceBar.m.IsSkippingRound;
            if (got.open) ts.m.MenuStack.pop(true);
            got.step = 3;
        } else {
            ::Tales.killAll();
        }
    }}};
}
local retreat = @(ts) ts.m.TacticalDialogScreen, common = @(ts) ::DialogScreen;

test("Esc cancels Retreat From Combat", function (t) {
    local p = pressEsc(retreat, @(ts) ts.showFleeScreen());
    yield t.battle(p.battle);
    t.eq([p.got.open, p.got.backsteps, p.got.retreating], [false, false, false]);
});

test("Esc leaves The Enemy Retreats alone, it has no Cancel", function (t) {
    local p = pressEsc(retreat, @(ts) ts.showRetreatScreen(), true);
    yield t.battle(p.battle);
    t.eq([p.got.open, p.got.backsteps, p.got.retreating], [true, true, false]);
});

test("Esc presses No of a common dialog in battle", function (t) {
    local p = pressEsc(common, @(ts) ts.showDialogPopup("Title", "Text", @() null, cancelled));
    yield t.battle(p.battle);
    t.eq([p.got.open, p.got.backsteps, ::EscCancelled], [false, false, 1]);
});

test("Esc closes End Round, nobody skips a turn", function (t) {
    local p = pressEsc(common, @(ts) ::Tactical.TurnSequenceBar.onEndTurnAllButtonPressed());
    yield t.battle(p.battle);
    t.eq([p.got.open, p.got.backsteps, p.got.skipping],
        [false, false, false]);
});
