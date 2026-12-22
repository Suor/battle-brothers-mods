local mod = ::HackFixes.mh;

// Space picks the only option of an event or a contract screen, and Ok of a dialog without Cancel
mod.queue(">mod_msu", function () {
    mod.hook("scripts/ui/screens/world/world_event_screen", function (q) {
        q.m.fx_Options <- 0;
        q.m.fx_ShownAt <- 0.0;
        q.convertEventToUIData = @(__original) function (_event) {
            local ret = __original(_event);
            this.m.fx_Options = ret == null ? 0 : ret.buttons.len();
            this.m.fx_ShownAt = ::Time.getRealTimeF();
            return ret;
        }
    });
    mod.hook("scripts/ui/screens/dialog_screen", function (q) {
        q.m.fx_IsMonologue <- false;
        q.show = @(__original) function (_title, _text, _doneCallback, _okCallback = null,
                _cancelCallback = null, _isMonologue = false) {
            if (!this.isVisible()) this.m.fx_IsMonologue = _isMonologue;
            __original(_title, _text, _doneCallback, _okCallback, _cancelCallback, _isMonologue);
        }
    });
    mod.hook("scripts/states/world_state", function (q) {
        q.onKeyInput = @(__original) function (_key) {
            if (_key.getKey() != 40 || _key.getState() != 0) return __original(_key);
            local ev = this.m.EventScreen, dialog = ::DialogScreen;
            // Not on a fresh screen: Space meant for pause must not skip it unread
            if (ev.isVisible() && !ev.isAnimating() && ev.m.fx_Options == 1
                && ::Time.getRealTimeF() - ev.m.fx_ShownAt >= 1.0) {
                ev.onButtonPressed(0);
                return true;
            }
            if (dialog.isVisible() && !dialog.isAnimating() && dialog.m.fx_IsMonologue) {
                dialog.onOkPressed();
                return true;
            }
            return __original(_key);
        }
    });
})
