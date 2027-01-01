// Counts plains made
local mod = ::Hooks.register("mod_fx_own_plains", "1.0.0", "Fixes test: own plains");
::FxPlains <- 0;
mod.queue(function () {
    mod.hook("scripts/mapgen/templates/world/tiles/tile_plains", function (q) {
        q.onFirstPass = @(__original) function (_rect) {
            ::FxPlains++;
            __original(_rect);
        }
    });
});
