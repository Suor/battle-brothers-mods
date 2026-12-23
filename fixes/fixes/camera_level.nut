local mod = ::HackFixes.mh;

// The camera level buttons' tooltips promise + and -, which nothing in battle handles
mod.queue(">mod_msu", function () {
    mod.hook("scripts/states/tactical_state", function (q) {
        q.helper_handleContextualKeyInput = @(__original) function (_key) {
            if (__original(_key)) return true;
            if (_key.getState() != 0 || this.isInputLocked() || this.isInCharacterScreen()
                || this.m.MenuStack.hasBacksteps()) return false;

            switch (_key.getKey()) {
                case 67: this.topbar_options_onSwitchMapLevelUpButtonClicked(); return true;
                case 68: this.topbar_options_onSwitchMapLevelDownButtonClicked(); return true;
            }
            return false;
        }
    });
})
