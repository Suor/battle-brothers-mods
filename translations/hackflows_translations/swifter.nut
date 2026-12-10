local rosetta = {
    mod = {id = "mod_swifter", version = "1.3.2"}
    author = "hackflow"
    lang = "ru"
    min_rosetta = "0.6.0"
}

if (!("Rosetta" in getroottable())) return;
if ("checkVersion" in ::Rosetta) { if (!::Rosetta.checkVersion(rosetta)) return }
else if (::Hooks.SQClass.ModVersion(::Rosetta.Version) < ::Hooks.SQClass.ModVersion(rosetta.min_rosetta)) return;

local pairs = [
    // FILE: scripts/!mods_preload/mod_swifter.nut
    // en = "f1"
    // en = "f2"
    // en = "f3"
    // en = "f4"
    // en = "Swifter"
    // en = "mod_legends < 16.0.0-alpha"
    // en = "mod_autopilot [Use Hackflow's 'Autopilot New' instead]"
    // en = "quicker"
    {
        en = "World Keybinds"
        ru = "Клавиши мира"
    }
    {
        mode = "pattern"
        en = "<n:int>x World Speed"
        ru = "<n>x скорость мира"
    }
    {
        en = "Combat Keybinds"
        ru = "Клавиши боя"
    }
    {
        mode = "pattern"
        en = "<n:int>x Combat Speed"
        ru = "<n>x скорость боя"
    }
    {
        en = "General"
        ru = "Основное"
    }
    {
        en = "Combat Speed"
        ru = "Скорость боя"
    }
    {
        en = "Increases the animation speed of all engagements."
        ru = "Увеличивает скорость анимации в бою."
    }
    {
        en = "Event Frequency"
        ru = "Частота событий"
    }
    {
        en = "Multiplies the frequency of Events by this value"
        ru = "Умножает частоту событий на заданное значение"
    }
    {
        en = "Magda Mode"
        ru = "Режим Магды"
    }
    {
        en = "Don't throw up!"
        ru = "Только держись!"
    }
    // FILE: swifter/tooltip_events.nut
    {
        // text = "Super Fast Speed (" + ::getModSetting(::Swifter.ID, "superfastTime").getValue() + ")"
        mode = "pattern"
        en = "Super Fast Speed (<v:val>)"
        ru = "Сверхбыстро (<v>)"
    }
    {
        en = "Set time to pass super quickly. (8x Speed)"
        ru = "Время идёт сверхбыстро. (8x скорость)"
    }
]
::Rosetta.add(rosetta, pairs);
::Rosetta.add(rosetta, "<1.3.2", [
    {
        // text = "Very Fast Speed (" + ::getModSetting(::Swifter.ID, "veryfastTime").getValue() + ")"
        mode = "pattern"
        en = "Very Fast Speed (<v:val>)"
        ru = "Очень быстро (<v>)"
    }
    {
        en = "Set time to pass much faster than normal. (4x Speed)"
        ru = "Время идёт намного быстрее обычного. (4x скорость)"
    }
]);
