if (!("Rosetta" in getroottable())) return;

local rosetta = {
    mod = {id = "mod_fixes", version = "0.5.0"}
    author = "hackflow"
    lang = "ru"
}
local pairs = [
    // FILE: scripts/!mods_preload/mod_fixes.nut
    {
        en = "Hackflow's Fixes"
        ru = "Фиксы от Hackflow"
    }
        // en = "<!isKindOf(item, , , ammo)&&!isKindOf(item, , , weapon)>"
    // en = "ironman"
    // en = "variety"
    // en = "seen"
    // en = "contract.<id.slice(0, -7)>"
    // en = "contract.<id>"
    // en = "Events"
    // en = "<this.m.Score*Variety.mult(Events, this.getID())>"
    // en = "Contracts"
    {
        // ret.top().text += format("\n\nShort of %s ammo to refill.",
        //                          ::HackFixes.Text.negative(ammoReq));
        mode = "pattern"
        en = "<prefix:str>\n\nShort of <n:int_tag> ammo to refill."
        ru = "<prefix>\n\nНе хватает <n> боеприпасов для полного пополнения."
    }
    {
        mode = "pattern"
        en = "Total fatigue of armor weared is <fat:int_tag>"
        ru = "Суммарный штраф от брони <fat>"
    }
    {
        mode = "pattern"
        en = "<name:str> (<n:int> day)"
        ru = "<name> (<n> день)"
    }
    {
        plural = "n"
        en = "<name:str> (<n:int> days)"
        n1 = "<name> (<n> день)"
        n2 = "<name> (<n> дня)"
        n5 = "<name> (<n> дней)"
    }
    {
        plural = "max"
        en = "<name:str> (<min:int>-<max:int> days)"
        n1 = "<name> (<min>-<max> день)"
        n2 = "<name> (<min>-<max> дня)"
        n5 = "<name> (<min>-<max> дней)"
    }
]
::Rosetta.add(rosetta, pairs);
