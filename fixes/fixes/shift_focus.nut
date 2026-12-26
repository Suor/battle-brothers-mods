local mod = ::HackFixes.mh;

// Shift centers the camera on the active actor or the company only when tapped alone, not in
// a combo like Shift+Super+PrintScreen for a screenshot.
// Super and PrintScreen never reach the scripts: Shift held longer than a tap is a combo too.
local TapTime = 0.3;
local Tap = null; // while Shift is held: {Start, Last, Alone}, real time
local SkipFocus = false;

local function press() {
    local now = ::Time.getRealTimeF();
    // a held key comes each frame, a gap means its release was lost with the keyboard
    if (!Tap || now - Tap.Last > TapTime) Tap = {Start = now, Last = now, Alone = true};
    Tap.Last = now;
}
local function release() {
    local tapped = Tap && Tap.Alone && ::Time.getRealTimeF() - Tap.Start < TapTime;
    Tap = null;
    return tapped;
}

mod.queue(">mod_msu", function () {
    mod.hook("scripts/states/world_state", function (q) {
        q.onKeyInput = @(__original) function (_key) {
            if (Tap && _key.getKey() != 96) Tap.Alone = false;
            return __original(_key);
        }
        q.helper_handleContextualKeyInput = @(__original) function (_key) {
            if (_key.getKey() != 96) return __original(_key);

            // The map centers on the press, when a combo can't be told yet: it waits for the release
            if (_key.getState() != 0) return press();
            if (release()) __original({getKey = @() 96, getState = @() 1, getModifier = @() 1});
            return __original(_key);
        }
    });
    mod.hook("scripts/states/tactical_state", function (q) {
        q.onKeyInput = @(__original) function (_key) {
            if (_key.getKey() != 96) {
                if (Tap) Tap.Alone = false;
                return __original(_key);
            }
            if (_key.getState() != 0) {
                press();
                return __original(_key);
            }
            if (release()) return __original(_key);

            SkipFocus = true;
            try {
                local ret = __original(_key);
                SkipFocus = false;
                return ret;
            } catch (e) {
                SkipFocus = false;
                throw e;
            }
        }
    });
    mod.hook("scripts/ui/screens/tactical/modules/turn_sequence_bar/turn_sequence_bar", function (q) {
        q.focusActiveEntity = @(__original) function (_force) {
            if (!SkipFocus) return __original(_force);
        }
    });
})
