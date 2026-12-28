// mode: campaign seed=bbtest-battle fresh=1
// matrix: modern, reforged, ultrabros
// mods: mod_elite_few@dev mod_msu stdlib@dev
//       modern: !mod_hooks
//       reforged: mod_reforged
//       ultrabros: mod_ultrabros
// include: lib/helpers.nut

// Mods replacing what we wrap: Ultra Bros rolls talents anew in each new bro, Modular Vanilla of
// Reforged has its own player_party.updateStrength. Ours goes over both, and works without
// Adam's modhooks.

test("a master has a talent more and stars rerolled", function (t) {
    local made = function (_mult) {
        return ::EFT.with({multiplier = _mult}, function () {
            local n = 0;
            for (local i = 0; i < 20; i++) {
                local bro = ::Tales.recruit();
                if (::EFT.isMaster(bro)) n++;
                n += 100 * ::Tales.talentCount(bro);
            }
            return n;
        });
    };
    local none = made("none"), all = made("all");
    t.eq([none % 100, all % 100], [0, 20], "masters among 20");
    t.probe("talents", [none / 100, all / 100]);
    t.ok(all / 100 - none / 100 >= 10, "20 masters have more talents");
});

test("a master makes the party stronger", function (t) {
    local party = ::World.State.getPlayer(), bro = t.roster()[0];
    if (!::EFT.isMaster(bro)) bro.getSkills().add(::new("scripts/skills/traits/master_trait"));
    bro.m.Level = 5;
    local coef = ::Math.min(50, bro.getBackground().m.DailyCost * 0.5 + 25) / 100.0;
    local off = ::EFT.with({adjustStrength = false}, function () {
        party.updateStrength();
        return party.m.Strength;
    });
    party.updateStrength();
    t.near(party.m.Strength - off, 4 * coef * 2.0, 0.01, "strength added by a master of level 5");
});
