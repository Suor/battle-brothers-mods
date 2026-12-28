local mod = ::Hooks.register("mod_cheap_meat", "0.2.0", "Cheap Meat");

mod.queue(function() {
    this.logInfo("cheap_meat: run");

    mod.hook("scripts/states/world/asset_manager", function (q) {
        q.resetToDefaults = @(__original) function() {
            this.logInfo("cheap_meat: override defaults");
            __original();
            this.m.HiringCostMult *= 0.5;
            this.m.TryoutPriceMult *= 0.5;
        }
    })

    mod.hook("scripts/retinue/followers/recruiter_follower", function (q) {
        q.create = @(__original) function() {
            __original();
            this.logInfo("cheap_meat: set recruiter effects");
            this.m.Effects = [
                "Makes you pay 33% less up front for hiring new men, and 50% less for tryouts",
                "Makes between 3 and 6 additional men available to recruit in every settlement"
            ];
        }

        q.onUpdate = @() function() {
            this.logInfo("cheap_meat: recruiter update");
            this.World.Assets.m.HiringCostMult *= 0.667;
            this.World.Assets.m.TryoutPriceMult *= 0.5;
            this.World.Assets.m.RosterSizeAdditionalMin += 3;
            this.World.Assets.m.RosterSizeAdditionalMax += 6;
        }
    })
})
