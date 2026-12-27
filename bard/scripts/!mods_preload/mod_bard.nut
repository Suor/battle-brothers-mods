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
        LuckyFoeSleepChance = 10
    }
    Horn = {Range = 3, Fatigue = 15}
    Music = {
        Resolve = 15
        HornCost = 5
    }
    Rousing = {
        Initiative = 30
        Turns = 2
        Cures = ["effects.sleeping", "effects.dazed", "effects.horrified", "effects.staggered",
            "effects.distracted", "effects.shellshocked", "effects.rf_worn_down",
            "effects.rf_grieving_malaise"]
    }
}

local mod = def.mh <- ::Hooks.register(def.ID, def.Version, def.Name);
mod.require("stdlib >= 2.0");
mod.conflictWith("mod_legends [it has lute songs and a bard tree of its own]");
// Reforged and Hardened replace lute.onEquip whole, we wrap it on top
mod.queue(">stdlib", ">mod_reforged", ">mod_hardened", ">mod_dynamic_perks",
          ">mod_background_perks", function () {
    ::include("bard/rosetta_ru");
    ::include("bard/hooks");
    ::include("bard/perks");

    if ("BgPerks" in getroottable()) {
        ::BgPerks.chances.minstrel["bard_music"] <- 10;
        ::BgPerks.chances.minstrel["bard_rousing"] <- 4;
    }
});
