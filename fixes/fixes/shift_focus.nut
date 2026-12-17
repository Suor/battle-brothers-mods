local mod = ::HackFixes.mh;

// Shift centers the camera on the active actor only when pressed alone, not in a combo
// like Shift+Super+PrintScreen for a screenshot
local Shift = null; // while Shift is held: whether no other key came
local SkipFocus = false;

mod.queue(">mod_msu", function () {
    mod.hook("scripts/states/tactical_state", function (q) {
        q.onKeyInput = @(__original) function (_key) {
            if (_key.getKey() != 96) {
                if (Shift) Shift = false;
                return __original(_key);
            }
            if (_key.getState() != 0) {
                if (Shift == null) Shift = true;
                return __original(_key);
            }
            local alone = Shift != false;
            Shift = null;
            if (alone) return __original(_key);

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
