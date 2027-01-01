// Shows no daze over men, by the query of their skills
local mod = ::Hooks.register("mod_fx_own_query", "1.0.0", "Fixes test: own query()");
mod.queue(function () {
    mod.hook("scripts/skills/skill_container", function (q) {
        q.query = @(__original) function (_filter, _includeHidden = false, _ordered = false) {
            return __original(_filter, _includeHidden, _ordered)
                .filter(@(_, s) s.getID() != "effects.dazed");
        }
    });
});
