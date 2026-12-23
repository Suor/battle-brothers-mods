local mod = ::HackFixes.mh;

// Esc in battle presses Cancel of a dialog, on the world map it closes them already
mod.queue(">mod_msu", function () {
    mod.hook("scripts/states/tactical_state", function (q) {
        q.onKeyInput = @(__original) function (_key) {
            if (_key.getKey() != 41 || _key.getState() != 0) return __original(_key);
            local common = ::DialogScreen, retreat = this.m.TacticalDialogScreen;
            if (common.isVisible() && !common.isAnimating()) {
                common.onCancelPressed();
                return true;
            }
            // The Enemy Retreats is the same screen, but has no Cancel
            if (retreat.isVisible() && !retreat.isAnimating()
                && !this.m.IsEnemyRetreatDialogShown) {
                retreat.onNoPressed();
                return true;
            }
            return __original(_key);
        }
    });
})
