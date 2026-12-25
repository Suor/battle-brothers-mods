local rosetta = {
    mod = {id = "mod_turn_it_in", version = "1.0"}
    author = "hackflow"
    lang = "ru"
    min_rosetta = "0.6.0"
}

if (!("Rosetta" in getroottable())) return;
if ("checkVersion" in ::Rosetta) { if (!::Rosetta.checkVersion(rosetta)) return }
else if (::Hooks.SQClass.ModVersion(::Rosetta.Version) < ::Hooks.SQClass.ModVersion(rosetta.min_rosetta)) return;

local pairs = [
    // FILE: scripts/!mods_preload/mod_turn_it_in.nut
    {
        // activeContract.m.BulletpointsObjectives.push("Return to any town of " + contract_faction.getName() + " to get paid")
        mode = "pattern"
        en = "Return to any town of <house:str> to get paid"
        ru = "Вернуться в любое поселение дома <house>, дабы получить награду"
    }
    {
        // activeContract.m.BulletpointsObjectives.push("Return to any town of " + contract_faction.getName())
        mode = "pattern"
        en = "Return to any town of <house:str>"
        ru = "Вернуться в любое поселение дома <house>"
    }
]
::Rosetta.add(rosetta, pairs);
