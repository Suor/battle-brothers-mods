local mod = ::HackFixes.mh;

// L in battle expands the combat log and folds it back, as its button does
mod.queue(">mod_msu", function () {
    ::Hooks.registerJS("ui/mods/fixes/log_key.js");

    mod.hook("scripts/states/tactical_state", function (q) {
        // Not onKeyInput: a mod with a text field keeps the keys typed there from getting here
        q.helper_handleContextualKeyInput = @(__original) function (_key) {
            if (_key.getKey() != 22 || _key.getState() != 0 || _key.getModifier() != 0
                || this.isInLoadingScreen() || this.isBattleEnded() || this.isInCharacterScreen()
                || this.m.MenuStack.hasBacksteps()) return __original(_key);
            ::Tactical.EventLog.m.JSHandle.asyncCall("fixesToggle", null);
            return true;
        }
    });
    mod.hook("scripts/ui/screens/tooltip/tooltip_events", function (q) {
        q.general_queryUIElementTooltipData = @(__original)
                function (_entityId, _elementId, _elementOwner) {
            local ret = __original(_entityId, _elementId, _elementOwner);
            if (_elementId == "tactical-screen.topbar.event-log-module.ExpandButton")
                ret[0].text += " (L)";
            return ret;
        }
    });
})
