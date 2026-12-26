local mod = ::HackFixes.mh;

local READ = 1.0; // seconds: Space meant for the battle must not skip the results unread

// Leaving the battle's results abandons the loot not taken, the auto loot takes what fits
local function isLootSafe() {
    local loot = ::Tactical.CombatResultLoot.getNumberOfFilledSlots();
    return loot == 0 || ::Settings.getGameplaySettings().AutoLoot
        && loot <= ::Stash.getNumberOfEmptySlots();
}

// Space on the battle's results presses their button: on to the loot, then leave
mod.queue(">mod_msu", function () {
    ::Hooks.registerJS("ui/mods/fixes/space_results.js");

    mod.hook("scripts/ui/screens/tactical/tactical_combat_result_screen", function (q) {
        q.m.fx_ShownAt <- 0.0;
        q.onScreenShown = @(__original) function () {
            __original();
            this.m.fx_ShownAt = ::Time.getRealTimeF();
        }
    });
    mod.hook("scripts/states/tactical_state", function (q) {
        // Not onKeyInput: a window over the results keeps its keys from getting here
        q.helper_handleContextualKeyInput = @(__original) function (_key) {
            local results = this.m.TacticalCombatResultScreen;
            if (_key.getKey() != 40 || _key.getState() != 0 || this.isInLoadingScreen()
                || results == null || !results.isVisible() || results.isAnimating()
                || ::Time.getRealTimeF() - results.m.fx_ShownAt < READ) return __original(_key);
            results.m.JSHandle.asyncCall("fixesContinue", isLootSafe());
            return true;
        }
    });
})
