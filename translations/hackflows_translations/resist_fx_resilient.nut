if (!("Rosetta" in getroottable())) return;
if (::Hooks.SQClass.ModVersion(::Rosetta.Version) < ::Hooks.SQClass.ModVersion("0.5.0")) return;

local rosetta = {
    mod = {id = "tnf_resistFXResilient", version = "1.3"}
    author = "hackflow"
    lang = "ru"
}
local pairs = [
    // FILE: scripts/!mods_preload/tnf_resistFXResilient.nut
    {
        en = "Resistance to effects for Resilient"
        ru = "Сопротивление эффектам для Выдержки"
    }
    {
        mode = "pattern"
        en = "Keep it together! Gain <chance:val_tag> chance to resist any negative status effect with a finite duration (e.g. Bleeding, Charmed). Unresisted effects have their duration reduced to <turns:val_tag> turn. Status effects that have their effects grow weaker over several turns (e.g. Goblin Poison) are at their weakest state from the start."
        ru = "Один за всех и все за одного! Даёт <chance> шанс избежать любого отрицательного эффекта, имеющего продолжительность (кровотечение, очарование). Время действия остальных таких эффектов сокращается до <turns> хода. Эффекты, слабеющие со временем (гоблинский яд и т.п.), ослабляются до своего минимума с самого начала действия."
    }
    {
        mode = "pattern"
        en = "<actor:str_tag> resisted the effect!"
        ru = "<actor> сопротивляется эффекту!"
    }
    // en = "<_actor.getName()> resisted the negative status effect thanks to Resilient!"
    // en = "acid"
    // en = "bleeding"
    // en = "chilled"
    // en = "dazed"
    // en = "disarmed"
    // en = "distracted"
    // en = "horrified"
    // en = "overwhelmed"
    // en = "shellshocked"
    // en = "sleeping"
    // en = "staggered"
    // en = "stunned"
]
::Rosetta.add(rosetta, pairs);
