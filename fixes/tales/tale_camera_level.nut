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
