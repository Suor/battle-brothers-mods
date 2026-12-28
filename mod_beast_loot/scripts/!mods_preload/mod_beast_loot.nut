local mod = ::Hooks.register("mod_beast_loot", "0.11.0", "Beast Loot");
mod.queue(function() {
    this.logInfo("bl: loading mod_beast_loot");

    mod.hookTree("scripts/scenarios/world/starting_scenario", function(q) {
        // this.logInfo("bl: hook " + q.m.ID);
        q.onInit = @(__original) function() {
            __original();
            this.World.Assets.m.ExtraLootChance += 50;
            // this.logInfo("bl: init " + this.m.ID + " ExtraLootChance = " + this.World.Assets.m.ExtraLootChance);
        }
    });
});
