local mod = ::HealRepairFix <- {
    ID = "mod_heal_repair_fix"
    Name = "Cool and Blacksmith Fix"
    Version = "0.6.0"
}
local mh = mod.mh <- ::Hooks.register(mod.ID, mod.Version, mod.Name);
mh.queue(function () {
    local inAssetManagerUpdate = false;
    // Our own private generator to not mess with nobody
    local seed = (::Time.getRealTimeF() * 1000).tointeger();
    local function nextFloat() {
        seed = seed * 1103515245 + 12345;
        return (seed >>> 16 & 0x7FFF) / 32768.0;
    }

    mh.hook("scripts/states/world/asset_manager", function (q) {
        q.update = @(__original) function (_worldState) {
            inAssetManagerUpdate = true;
            __original(_worldState);
            inAssetManagerUpdate = false;
        }
    })

    mh.hook("scripts/entity/tactical/actor", function (q) {
        q.setHitpoints = @(__original) function (_h) {
            if (!inAssetManagerUpdate || _h <= this.m.Hitpoints) return __original(_h);

            // Stohastically round it to store only ints unlike item condition below
            local floor = Math.floor(_h);
            _h = nextFloat() < _h - floor ? floor + 1 : floor;
            __original(_h);
        }
    })
    // Not a hook on items/item: helmets have setCondition of their own
    mh.hookTree("scripts/items/item", function (q) {
        q.setCondition = @(__original) function( _a ) {
            if (!inAssetManagerUpdate || _a <= this.m.Condition) return __original(_a);

            // Add back an old fractional part, which was dropped by .getCondition()
            _a += this.m.Condition - Math.floor(this.m.Condition);
            // We also add 0.015 to compensate for Blacksmith always repairing 3.99 outside camp
            // and 4.985 in, i.e. 3 or 5 first time and only 4 or 6 starting from second one.
            // NOTE: we save some tiny fraction of armor parts on this, which only compensates
            //       the rounding error of replacing 1/15 with 0.067 for ArmorPartsPerArmor when
            //       no camp no Blacksmith, otherwise it's less.
            _a += 0.015;
            // Finally make sure we don't overflow, as it shows "100%" in UI
            __original(Math.minf(this.m.ConditionMax, _a));
        }
    })

    // // Debug stuff
    // mh.hook("scripts/entity/tactical/actor", function (q) {
    //     q.setHitpoints = @(__original) function (_h) {
    //         local oldValue = this.m.Hitpoints;
    //         __original(_h);
    //         this.logInfo("hx: setHitpoints " + this.getName() + " " + oldValue
    //             + " -> " + _h + " really " + this.m.Hitpoints)
    //     }
    // })
    // mh.hookTree("scripts/items/item", function (q) {
    //     q.setCondition = @(__original) function( _a ) {
    //         local oldValue = this.m.Condition;
    //         __original(_a);
    //         this.logInfo("hx: setCondition " + this.getName() + " " + oldValue
    //              + " -> " + _a + " really " + this.m.Condition);
    //     }
    // })
})
