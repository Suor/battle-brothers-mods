// Test-only: spots for ambushes of its own, put before Fixes
local mod = ::Hooks.register("mod_fx_own_spots", "1.0.0", "Own spots");
mod.queue("<mod_fixes", function () {
    mod.hook("scripts/entity/world/entity_manager", function (q) {
        q.buildRoadAmbushSpots = @() function () { this.m.RoadAmbushTiles = ["own"]; }
    });
}, ::Hooks.QueueBucket.First);
