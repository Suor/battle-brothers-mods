// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_fixes@dev stdlib@dev
// needs: ui

local function esc() {
    ::Tactical.State.onKeyInput({getKey = @() 41, getState = @() 0, getModifier = @() 0});
}

// Opens a dialog on the first player's turn, presses Esc and gives what came of it
local function pressEsc(_open) {
    local got = {step = 0};
    return {got = got, battle = {entities = ::Tales.thugs(1), maxFrames = 3000, player = function (t) {
        local ts = ::Tactical.State, dialog = ts.m.TacticalDialogScreen;
        if (got.step == 0) {
            _open(ts);
            got.step = 1;
        } else if (got.step == 1) {
            if (!dialog.isVisible() || dialog.isAnimating()) return;
            esc();
            got.step = 2;
            got.wait <- 0;
        } else if (got.step == 2) {
            // closing is animated
            if (dialog.isAnimating() || dialog.isVisible() && got.wait++ < 60) return;
            got.open <- dialog.isVisible();
            got.backsteps <- ts.m.MenuStack.hasBacksteps();
            got.retreating <- ts.m.IsAutoRetreat || ts.m.IsFleeing;
            if (got.open) dialog.onNoPressed();
            got.step = 3;
        } else {
            ::Tales.killAll();
        }
    }}};
}

test("Esc cancels Retreat From Combat", function (t) {
    local p = pressEsc(@(ts) ts.showFleeScreen());
    yield t.battle(p.battle);
    t.eq([p.got.open, p.got.backsteps, p.got.retreating], [false, false, false]);
});

test("Esc leaves The Enemy Retreats alone, it has no Cancel", function (t) {
    local p = pressEsc(function (ts) {
        // after the other dialog was used in the same battle
        ts.showFleeScreen();
        ts.m.MenuStack.pop(true);
        ts.showRetreatScreen();
    });
    yield t.battle(p.battle);
    t.eq([p.got.open, p.got.backsteps, p.got.retreating], [true, true, false]);
});
