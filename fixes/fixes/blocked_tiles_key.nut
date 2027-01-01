local mod = ::HackFixes.mh;

// B and its button show blocked tiles on others' turns too, vanilla locks all the input then
mod.queue(">mod_msu", function () {
    mod.hook("scripts/states/tactical_state", function (q) {
        q.topbar_options_onToggleHighlightBlockedTilesButtonClicked = @(__original) function () {
            if (!this.isInputLocked() || this.isInLoadingScreen()) return __original();

            local settings = ::Settings.getTempGameplaySettings();
            settings.HighlightBlockedTiles = !settings.HighlightBlockedTiles;
            ::Tactical.setBlockedTileHighlightsVisibility(settings.HighlightBlockedTiles);
            this.m.TacticalScreen.getTopbarOptionsModule()
                .setToggleHighlightBlockedTilesListenerButtonState(settings.HighlightBlockedTiles);
        }
    });
})
