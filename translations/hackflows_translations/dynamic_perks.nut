local rosetta = {
    mod = {id = "mod_dynamic_perks", version = "0.5.1"}
    author = "hackflow"
    lang = "ru"
    min_rosetta = "0.7.0"
}

if (!("Rosetta" in getroottable())) return;
if ("checkVersion" in ::Rosetta) { if (!::Rosetta.checkVersion(rosetta)) return }
else if (::Hooks.SQClass.ModVersion(::Rosetta.Version) < ::Hooks.SQClass.ModVersion(rosetta.min_rosetta)) return;

local pairs = [
    {
        en = "General"
        ru = "Основное"
    }
    {
        mode = "pattern"
        en = "[<pg:str>|PerkGroup+<id:str>] perk group"
        ru = "Группа навыков [<pg:t?>|PerkGroup+<id>]"
    }
    {
        en = "Available, but this character has no perk point to spend"
        ru = "Доступен, но у персонажа нет очков навыков"
    }
    {
        plural = "n"
        mode = "pattern"
        en = "Locked until <n:int> more perk points are spent"
        n1 = "Откроется, когда будет потрачено ещё <n> очко навыков"
        n2 = "Откроется, когда будет потрачено ещё <n> очка навыков"
        n5 = "Откроется, когда будет потрачено ещё <n> очков навыков"
    }
    {
        mode = "pattern"
        en = "Locked until <n:int> more perk point is spent"
        ru = "Откроется, когда будет потрачено ещё <n> очко навыков"
    }
    {
        en = "Highlight perk groups"
        ru = "Подсветка групп навыков"
    }
    {
        en = "Highlights all the perks that belong to a perk group."
        ru = "Подсвечивает все навыки одной группы."
    }
    {
        en = "Perk Group Highlighting"
        ru = "Подсветка группы навыков"
    }
    {
        en = "Highlight perks belonging to the same perk group when hovering over a perk in a character's perk tree."
        ru = "Подсвечивать навыки той же группы при наведении на навык в дереве навыков персонажа."
    }
    {
        en = "Close Overview Screen"
        ru = "Закрыть обзор навыков"
    }
    {
        en = "Dynamic Perks: You can press 'Shift' while hovering over a perk in your perk tree to highlight all other perks of the same group."
        ru = "Dynamic Perks: удерживая 'Shift' при наведении на навык в дереве навыков, можно подсветить все остальные навыки той же группы."
    }
    {
        en = "Dynamic Perks: You can access a complete perk overview with search function by clicking on the [DP] button when viewing a brother's perk tree."
        ru = "Dynamic Perks: полный обзор навыков с поиском открывается кнопкой [DP] в дереве навыков брата."
    }
    {
        mode = "pattern"
        en = "Tier <n:int>:"
        ru = "Ряд <n>:"
    }
    {
        en = "Special"
        ru = "Особые"
    }
    {
        en = "Loose Perks"
        ru = "Отдельные навыки"
    }
    // Not shown to the player
    // en = "no collection with ID '<_id>'"
    // en = "shift"
    // en = "Dynamic Perks Framework (DPF)"
    // en = "escape"
    // en = "PerkGroup+<perkGroup.getID()>"
    // en = "Not initialized Perk Group"
    // en = "Perk <_id> already exists in perk group <this.getID()> at tier <row + 1>"
    // en = "Uninitialized perk group collection"
    // en = "<groupID> is not a valid perk_group ID"
    // en = "integer"
    // en = "float"
    // en = "No perk group with id '<id>'"
    // en = "<perkID> is not a valid perk ID."
    // en = "No perk with ID: <_perkID>"
    // en = "special"
    // en = "looseperksgroup"
]
::Rosetta.add(rosetta, pairs);
::Rosetta.add(rosetta, {js = true}, [
    // dpf_perk_overview_screen.js
    {
        en = "Dynamic Perks"
        ru = "Обзор навыков"
    }
    {
        en = "Filter by name"
        ru = "Поиск по названию"
    }
    {
        en = "Leave"
        ru = "Уйти"
    }
]);
