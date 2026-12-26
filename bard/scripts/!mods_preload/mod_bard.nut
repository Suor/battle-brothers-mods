local def = ::Bard <- {
    ID = "mod_bard"
    Name = "Proper Bard"
    Version = "0.1.0"
    Play = {
        Range = 4
        FatigueRelief = 5
        Resolve = 10
        Turns = 2
        SleepChance = 5
    }
    Horn = {Range = 3}
    Music = {
        Resolve = 15
        HornCost = 5
    }
    Rousing = {
        Initiative = 15
        Turns = 2
        Cures = ["effects.sleeping", "effects.dazed", "effects.horrified", "effects.staggered",
            "effects.distracted", "effects.shellshocked", "effects.rf_worn_down",
            "effects.rf_grieving_malaise"]
    }
}

local mod = def.mh <- ::Hooks.register(def.ID, def.Version, def.Name);
mod.require("stdlib >= 2.0");
// Reforged and Hardened replace lute.onEquip whole, we wrap it on top
mod.queue(">stdlib", ">mod_reforged", ">mod_hardened", ">mod_dynamic_perks", function () {
    ::include("bard/rosetta_ru");
    // Legends already gives its lute songs and minstrels a bard tree
    if (::Hooks.hasMod("mod_legends")) return;
    ::include("bard/hooks");
    ::include("bard/perks");
});
