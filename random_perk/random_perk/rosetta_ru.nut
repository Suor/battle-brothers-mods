local rosetta = {
    mod = {id = ::RandomPerk.ID, version = ::RandomPerk.Version}
    author = "hackflow"
    lang = "ru"
    min_rosetta = "0.6.0"
}

if (!("Rosetta" in getroottable())) return;
if ("checkVersion" in ::Rosetta) { if (!::Rosetta.checkVersion(rosetta)) return }
else if (::Hooks.SQClass.ModVersion(::Rosetta.Version) < ::Hooks.SQClass.ModVersion(rosetta.min_rosetta)) return;

local pairs = [
    // FILE: scripts/!mods_preload/mod_random_perk.nut
    {
        en = "Random Perk"
        ru = "Случайный навык"
    }
    // en = "roll"
    // en = "p"
    {
        en = "Roll a perk"
        ru = "Вытянуть навык"
    }
    {
        en = "On the perks screen, offers random perks to choose one from."
        ru = "На экране навыков предлагает случайные навыки, из которых можно выбрать один."
    }
    {
        en = "General"
        ru = "Общее"
    }
    {
        en = "Perks to Choose From"
        ru = "Навыков на выбор"
    }
    {
        en = "How many perks a roll offers."
        ru = "Сколько навыков предлагается за раз."
    }
    {
        en = "Special Weights"
        ru = "Особые шансы"
    }
    {
        //   "Some perks come up more often. Some just do, like armor ones, "
        // + "some come from your equipment or build so far.");
        en = "Some perks come up more often. Some just do, like armor ones, some come from your equipment or build so far."
        ru = "Некоторые навыки выпадают чаще: одни всегда, как навыки на броню, другие в зависимости от снаряжения и уже изученных навыков."
    }
    {
        en = "Favor Groups"
        ru = "Предпочитать группы"
    }
    {
        en = "Each perk a brother has makes the rest of its group likelier."
        ru = "Каждый навык бойца повышает шанс остальных навыков той же группы."
    }
    {
        en = "Roll a Perk"
        ru = "Вытянуть навык"
    }
    {
        en = "Fate offers perks this brother could learn now, pick one of them."
        ru = "Судьба предлагает навыки, которые этот боец может изучить сейчас, выберите один из них."
    }
    // en = "ranged"
    // en = "<diff<=->melee"
    // en = "backrow"
    // en = "banner"
    // en = "shield"
    // en = "throwing"
]
::Rosetta.add(rosetta, pairs);
