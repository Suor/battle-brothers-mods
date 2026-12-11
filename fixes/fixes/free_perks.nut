local mod = ::HackFixes.mh;

// Perks given to a bro being made are free, whoever gives them: The Shorn spent the point Background Bonuses added.
// The latest bucket wraps the other mods' setStartValuesEx hooks, The Shorn's is in it too.
mod.queue(">mod_the_shorn", function () {
    local making = 0;
    mod.hook("scripts/entity/tactical/player", function (q) {
        q.setStartValuesEx = @(__original) function (...) {
            local args = [this];
            args.extend(vargv);
            making++;
            try {
                __original.acall(args);
            } catch (err) {
                making--;
                throw err;
            }
            making--;
        }
        q.unlockPerk = @(__original) function (_id) {
            if (making == 0) return __original(_id);

            local points = m.PerkPoints, spent = m.PerkPointsSpent;
            local tier = ::Hooks.hasMod("mod_dynamic_perks") ? getPerkTier() : null;
            local ret = __original(_id);
            m.PerkPoints = points;
            m.PerkPointsSpent = spent;
            if (tier != null) setPerkTier(tier);
            return ret;
        }
    });
}, ::Hooks.QueueBucket.VeryLate);
