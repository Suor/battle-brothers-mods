// Parties flee with nobody around
local mod = ::Hooks.register("mod_fx_own_flee", "1.0.0", "Fixes test: own flight");
mod.queue(function () {
    mod.hook("scripts/ai/world/behaviors/ai_world_flee", function (q) {
        q.onEvaluate = @(__original) function (_entity) {
            __original(_entity);
            return ::Const.World.AI.Behavior.Score.Flee;
        }
    });
});
