local def = ::FixReforged <- {
    ID = "mod_fix_reforged"
    Name = "Reforged Fix"
    Version = "0.1.0"
}
local mod = def.mh <- ::Hooks.register(def.ID, def.Version, def.Name);
mod.require("mod_reforged");

// Fix huge Reforged shields
local conds = {};

// Hooked before Reforged, so its own create hooks wrap ours and we see vanilla values
mod.queue("<mod_reforged", function () {
    foreach (file in ::IO.enumerateFiles("scripts/items/shields")) {
        local name = split(file, "/").top();
        mod.hook(file, function (q) {
            q.create = @(__original) function () {
                __original();
                // A parent's create runs inside the child's, before the child sets its own values
                if (ClassName == name && m.Condition > 1)
                    conds[ClassName] <- {cond = m.Condition, condMax = m.ConditionMax};
            }
        })
    }
})
mod.queue(">mod_reforged", function () {
    mod.hookTree("scripts/items/shields/shield", function (q) {
        q.create = @(__original) function () {
            __original();
            if (ClassName in conds) {
                m.Condition = conds[ClassName].cond;
                m.ConditionMax = conds[ClassName].condMax;
            }
        }
    })
    // Shield Expert will reduce shield damage again
    mod.hook("scripts/items/shields/shield", function (q) {
        q.applyShieldDamage = @(__original) function(_damage, _playHitSound = true) {
            if (getContainer().getActor().getCurrentProperties().IsSpecializedInShields)
                _damage /= 2;

            __original(_damage, _playHitSound);
        }
    })
    mod.hook("scripts/items/shields/special/craftable_schrat_shield", function(q) {
        q.m.SpawnSaplingConditionThreshold = 30;
        q.m.SpawnSaplingConditionLoss = 15;
    })
})
