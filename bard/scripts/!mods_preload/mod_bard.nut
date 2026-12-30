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
    HasDrum = false
    Drum = {FatigueRelief = 8}
    Barbarian = {Chance = 25}
    Music = {
        Resolve = 15
        HornCost = 5
        DrumRelief = 10
    }
    Rousing = {
        Initiative = 30
        Turns = 2
        ShockChance = 25
        Cures = ["effects.sleeping", "effects.dazed", "effects.horrified", "effects.staggered",
            "effects.distracted", "effects.shellshocked", "effects.rf_worn_down",
            "effects.rf_grieving_malaise"]
    }
    Origin = {
        ID = "scenario.bard"
        Relation = {Home = 30, Min = 35, Max = 65}
        FameMult = 1.5
        CostMults = {
            ["background.brawler"] = 0.7,
            ["background.barbarian"] = 0.7,
            ["background.monk"] = 1.3,
            ["background.witchhunter"] = 1.3
        }
        Songs = {
            Coins = 20 // Per the town's size
            CoinsPerLevel = 5
            RoundRelation = 5.0
            BrawlRelation = -5.0
            Brawl = 35
            BrawlMore = 20
            BrawlMax = 95
        }
    }
}

local mod = def.mh <- ::Hooks.register(def.ID, def.Version, def.Name);
mod.require("stdlib >= 2.7");
mod.conflictWith("mod_legends [it has lute songs and a bard tree of its own]");
// Reforged and Hardened replace lute.onEquip whole, we wrap it on top
mod.queue(">stdlib", ">mod_reforged", ">mod_hardened", ">mod_dynamic_perks",
          ">mod_background_perks", function () {
    ::include("bard/rosetta_ru");
    ::include("bard/hooks");
    ::include("bard/drum");
    ::include("bard/barbarians");
    ::include("bard/perks");
    ::include("bard/origin");

    if ("BgPerks" in getroottable()) {
        ::BgPerks.chances.minstrel["bard_music"] <- 10;
        ::BgPerks.chances.minstrel["bard_rousing"] <- 4;
    }
});
