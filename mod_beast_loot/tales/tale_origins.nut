// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_beast_loot@dev mod_crock_pot==0.10.6 stdlib@dev

// Origins of other mods: with and without an onInit of their own, one inheriting another's.

test("origins of Reforged and Crock Pot: +50% extra beast loot, once", function (t) {
    foreach (name in ["rf_random_solo", "rf_random_trio", "rf_old_swordmaster_scenario", "cp_lowborn_trio"]) {
        local origin = ::new("scripts/scenarios/world/" + name);
        ::World.Assets.m.ExtraLootChance = 0;
        origin.onInit();
        t.eq(::World.Assets.m.ExtraLootChance, 50, name);
    }
    ::World.Assets.resetToDefaults();
});
