// mode: campaign
// mods: mod_fixes@dev mod_hooks mod_msu
// needs: worldgen

local Plus = 67, Minus = 68;

::CameraLevels <- [];

local function level(_key) {
    foreach (state in [1, 0])
        ::Tactical.State.onKeyInput({
            getKey = @() _key, getState = @() state, getModifier = @() 0
        });
    return ::Tactical.getCamera().Level;
}

test("+ and - change the camera level, as their buttons' tooltips say", function (t) {
    yield t.battle({entities = ::Tales.thugs(1), maxFrames = 3000, player = function (_t) {
        local state = ::Tactical.State;
        if (state.isInLoadingScreen() || state.isInputLocked()) return;
        ::Tactical.getCamera().Level = 1;
        ::CameraLevels = [level(Plus), level(Minus), level(Minus)];
        ::Tales.killAll();
    }});
    t.eq(::CameraLevels, [2, 1, 0]);
});

// Runs act() on the enemy's turn and gives what look() tells before it and some frames later
local function onEnemyTurn(_look, _act, _frames = 5) {
    ::CameraSeen <- [];
    local wait = 0;
    return {entities = ::Tales.thugs(1), maxFrames = 6000, player = function (t) {
        local state = ::Tactical.State, active = ::Tactical.TurnSequenceBar.getActiveEntity();
        if (state.isInLoadingScreen() || active == null) return;
        if (::CameraSeen.len() == 1) {
            if (wait++ < _frames) return;
            ::CameraSeen.push(_look());
            return ::Tales.killAll();
        }
        if (active.isPlayerControlled()) {
            if (!state.isInputLocked()) ::Tactical.TurnSequenceBar.initNextTurn();
        } else if (state.isInputLocked()) {
            ::Tactical.getCamera().Zoom = 2.0;
            ::Tactical.getCamera().Level = 1;
            ::CameraSeen.push(_look());
            _act();
        }
    }};
}
local zoom = @() ::Tactical.getCamera().Zoom;

local function wheel(_state) {
    ::Tactical.State.onMouseInput({
        getID = @() 7, getState = @() _state, getX = @() 0, getY = @() 0, getModifier = @() 0
    });
}

test("the wheel zooms while an enemy acts", function (t) {
    ::Tales.toughen();
    yield t.battle(onEnemyTurn(zoom, @() wheel(3)));
    t.eq([::CameraSeen[0], ::CameraSeen[1] < 2.0], [2.0, true], "in " + ::CameraSeen[1]);
    yield t.battle(onEnemyTurn(zoom, @() wheel(4)));
    t.eq([::CameraSeen[0], ::CameraSeen[1] > 2.0], [2.0, true], "out " + ::CameraSeen[1]);
});

test("+ and - change the camera level while an enemy acts", function (t) {
    ::Tales.toughen();
    // at once: the enemy's next move sets a level of its own
    yield t.battle(onEnemyTurn(@() null, @() ::CameraLevels = [level(Plus), level(Minus)]));
    t.eq(::CameraLevels, [2, 1]);
});

local isShown = @() ::Settings.getTempGameplaySettings().HighlightBlockedTiles;

test("B shows blocked tiles while an enemy acts, once more hides them", function (t) {
    ::Tales.toughen();
    ::Shown <- [isShown()];
    yield t.battle(onEnemyTurn(@() null, function () {
        foreach (_ in [1, 2]) {
            level(12);
            ::Shown.push(isShown());
        }
    }));
    t.eq(::Shown, [false, true, false]);
});

test("a slow frame doesn't make the wheel's step bigger", function (t) {
    ::Tales.toughen();
    ::GetDelta <- ::Time.getDelta;
    yield t.battle(onEnemyTurn(zoom, function () {
        ::Tactical.getCamera().Zoom = 1.0;
        ::Time.getDelta = @() 0.25;
        wheel(4);
        ::Time.getDelta = ::GetDelta;
    }, 100));
    t.eq(::CameraSeen[1] > 1.0 && ::CameraSeen[1] < 1.31, true, "zoom " + ::CameraSeen[1]);
});

test("scrolling begun before the battle doesn't zoom it out", function (t) {
    ::Tales.toughen();
    ::Scroll <- {start = null, carried = null, own = null};
    yield t.battle({entities = ::Tales.thugs(1), maxFrames = 6000, player = function (_t) {
        local now = ::Time.getRealTimeF(), s = ::Scroll;
        if (::Tactical.State.isInLoadingScreen()) return wheel(4);
        if (s.start == null) s.start = now;
        if (now < s.start + 0.5) return wheel(4);
        if (s.carried == null) s.carried = zoom();
        if (now < s.start + 1.2) return;
        if (now < s.start + 1.5) return wheel(4);
        s.own = zoom();
        ::Tales.killAll();
    }});
    t.eq([::Scroll.carried, ::Scroll.own > 1.0], [1.0, true], "after a pause " + ::Scroll.own);
});
