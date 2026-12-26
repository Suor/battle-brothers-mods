local def = ::Bard <- {
    ID = "mod_bard"
    Name = "Proper Bard"
    Version = "0.1.0"
    Play = {
        Range = 4
        FatigueRelief = 5
        Resolve = 10
        Turns = 2
    }
}

local mod = def.mh <- ::Hooks.register(def.ID, def.Version, def.Name);
// Reforged and Hardened replace lute.onEquip whole, we wrap it on top
mod.queue(">mod_reforged", ">mod_hardened", function () {
    ::include("bard/rosetta_ru");
    // Legends already gives its lute songs and minstrels a bard tree
    if (::Hooks.hasMod("mod_legends")) return;
    ::include("bard/hooks");
});
