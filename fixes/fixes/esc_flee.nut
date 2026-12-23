local mod = ::HackFixes.mh;

// Esc cancels Retreat From Combat. The Enemy Retreats is the same screen, but has no Cancel
mod.queue(">mod_msu", function () {
    mod.hook("scripts/states/tactical_state", function (q) {
        q.m.fx_IsFleeDialog <- false;
        q.showFleeScreen = @(__original) function (_tag = null) {
            this.m.fx_IsFleeDialog = true;
            return __original(_tag);
        }
        q.showRetreatScreen = @(__original) function (_tag = null) {
            this.m.fx_IsFleeDialog = false;
            return __original(_tag);
        }
        q.onKeyInput = @(__original) function (_key) {
            local dialog = this.m.TacticalDialogScreen;
            if (_key.getKey() != 41 || _key.getState() != 0 || !this.m.fx_IsFleeDialog
                || !dialog.isVisible() || dialog.isAnimating()) return __original(_key);
            dialog.onNoPressed();
            return true;
        }
    });
})
