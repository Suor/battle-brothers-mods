local mod = ::HackFixes.mh;

local ZOOM_STEP = 0.3; // vanilla's at 60 fps and more, a slow frame makes its step huge
local REST = 0.3; // seconds
local carried = false, lastWheel = 0;

// The camera level buttons' tooltips promise + and -, which nothing in battle handles.
// These and the wheel's zoom work on others' turns too, vanilla locks all the input then.
mod.queue(">mod_msu", function () {
    mod.hook("scripts/states/tactical_state", function (q) {
        q.helper_handleContextualKeyInput = @(__original) function (_key) {
            local key = _key.getKey();
            if (key != 67 && key != 68 || _key.getState() != 0 || this.isInLoadingScreen()
                || this.isBattleEnded() || this.isInCharacterScreen()
                || this.m.MenuStack.hasBacksteps()) return __original(_key);

            if (key == 67) this.topbar_options_onSwitchMapLevelUpButtonClicked();
            else this.topbar_options_onSwitchMapLevelDownButtonClicked();
            return true;
        }
        q.onMouseInput = @(__original) function (_mouse) {
            local wheel = _mouse.getID() != 7 ? 0 : _mouse.getState();
            if (wheel != 3 && wheel != 4) return __original(_mouse);

            // scrolling begun before the battle is not meant for it, till the fingers rest
            local now = ::Time.getRealTimeF();
            if (this.isInLoadingScreen()) carried = true;
            else if (now - lastWheel > REST) carried = false;
            lastWheel = now;
            if (carried) return true;

            if (!this.isBattleEnded() && this.isInputLocked())
                ::Tactical.getCamera().zoomBy(wheel == 3 ? -ZOOM_STEP : ZOOM_STEP);
            return __original(_mouse);
        }
    });
})
