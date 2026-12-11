local mod = ::HackFixes.mh;

// Fix huge Reforged shields
local conds = {};

mod.queue("<mod_reforged", function () {
    if (!::Hooks.hasMod("mod_reforged")) return;

    ::mods_hookDescendants("items/shields/shield", function (cls) {
        local create = cls.create;
        cls.create = function () {
            create();
            if (!(ClassName in conds) && m.Condition > 1) {
                conds[ClassName] <- {cond = m.Condition, condMax = m.ConditionMax}
            }
        }
    })
})
mod.queue(">mod_reforged", function () {
    if (!::Hooks.hasMod("mod_reforged")) return;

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
