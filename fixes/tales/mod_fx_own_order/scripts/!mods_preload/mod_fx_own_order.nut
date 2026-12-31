// Test-only: a skill moving to the end once added, vanilla keeps in m.Order what it gave before
local mod = ::Hooks.register("mod_fx_own_order", "1.0.0", "Own order");
mod.queue(function () {
    mod.hook("scripts/skills/traits/bright_trait", function (q) {
        q.getOrder <- @() this.m.IsNew ? 1 : 1000000;
    });
});
