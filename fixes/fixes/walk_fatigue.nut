// A path costs one whose fatigue builds up faster as much as its steps do. Counted cheaper, it's
// chosen by AI again and again, no step of it is made and the turn never ends.
::HackFixes.mh.hook("scripts/entity/tactical/actor", function (q) {
    q.getFatigueCosts = @(__original) function () {
        local mult = this.getCurrentProperties().FatigueEffectMult;
        return __original().map(@(c) ::Math.ceil(c * mult).tointeger());
    }
    q.getLevelFatigueCost = @(__original) function () {
        return ::Math.ceil(__original() * this.getCurrentProperties().FatigueEffectMult)
            .tointeger();
    }
})
