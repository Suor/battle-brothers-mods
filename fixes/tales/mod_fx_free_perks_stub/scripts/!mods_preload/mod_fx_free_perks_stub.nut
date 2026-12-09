// Test-only: gives perks to a bro being made as Background Bonuses and The Shorn do
local mod = ::Hooks.register("mod_fx_free_perks_stub", "1.0.0", "Free perks at bro making (bbtales)");
mod.queue(function () {
    // Background Bonuses: a beggar gets an extra perk point
    mod.hook("scripts/skills/backgrounds/beggar_background", function (q) {
        q.onAdded = @(__original) function () {
            local ret = __original();
            getContainer().getActor().m.PerkPoints++;
            return ret;
        }
    });
    // The Shorn: Hold Out to everyone, the points read only after unlockPerk() spent one
    mod.hook("scripts/entity/tactical/player", function (q) {
        q.setStartValuesEx = @(__original) function (_backgrounds, _addTraits = true) {
            __original(_backgrounds, _addTraits);
            unlockPerk("perk.hold_out");
            local points = m.PerkPoints;
            m.PerkPointsSpent = 0;
            m.PerkPoints = points;
        }
    });
});
