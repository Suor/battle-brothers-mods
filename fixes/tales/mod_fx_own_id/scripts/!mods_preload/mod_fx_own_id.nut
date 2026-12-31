// Test-only: a skill making its ID as it's asked
local mod = ::Hooks.register("mod_fx_own_id", "1.0.0", "Own ID");
mod.queue(function () {
    mod.hook("scripts/skills/traits/bright_trait", function (q) {
        q.getID <- @() "trait.own_" + "id";
    });
});
