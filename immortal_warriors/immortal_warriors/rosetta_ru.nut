if (!("Rosetta" in getroottable())) return;
if (::Hooks.SQClass.ModVersion(::Rosetta.Version) < ::Hooks.SQClass.ModVersion("0.5.0")) return;

local rosetta = {
    mod = {id = ::ImmortalWarriors.ID, version = ::ImmortalWarriors.Version}
    author = "hackflow"
    lang = "ru"
}
local pairs = [
    // FILE: scripts/!mods_preload/mod_immortal_warriors.nut
    {
        en = "Immortal Warriors"
        ru = "Бессмертные воины"
    }
    {
        en = "General"
        ru = "Общее"
    }
    {
        en = "Number of Immortals"
        ru = "Число бессмертных"
    }
    {
        en = "Start with this number of soul jars."
        ru = "Начать игру с таким числом кувшинов с душами."
    }
    // en = "half"
    // en = "none"
    // en = "all"
    {
        en = "Retain Levels Upon Rebirth"
        ru = "Сохранять уровни при перерождении"
    }
    {
        en = "Retain some levels upon death and resurrection."
        ru = "Часть уровней сохраняется после смерти и воскрешения."
    }
    {
        en = "Restore Background Upon Rebirth"
        ru = "Возвращать предысторию при перерождении"
    }
    {
        en = "The reborn immortal takes the background of his previous life."
        ru = "Переродившийся бессмертный получает предысторию из прошлой жизни."
    }
    {
        en = "Restore Looks Upon Rebirth"
        ru = "Возвращать облик при перерождении"
    }
    {
        en = "The reborn immortal looks as he did in his previous life."
        ru = "Переродившийся бессмертный выглядит так же, как в прошлой жизни."
    }
    // en = "power"
    {
        en = "Immortal Power"
        ru = "Сила бессмертных"
    }
    {
        en = "Extra Levels"
        ru = "Дополнительные уровни"
    }
    {
        en = "Give this number of levels."
        ru = "Даёт столько уровней."
    }
    {
        en = "Extra Traits"
        ru = "Дополнительные черты"
    }
    {
        en = "Give this number of good traits."
        ru = "Даёт столько хороших черт."
    }
    {
        en = "Boost Talents"
        ru = "Усиление талантов"
    }
    {
        en = "Give or improve talents this number of times."
        ru = "Столько раз даёт или улучшает таланты."
    }
    {
        en = "Extra AP"
        ru = "Дополнительные ОД"
    }
    {
        en = "Give this number of extra action points. Added gradually on levels 3, 6 and 9."
        ru = "Даёт столько дополнительных очков действия. Добавляются постепенно на 3, 6 и 9 уровнях."
    }
    {
        en = "Extra Fatigue Recovery"
        ru = "Доп. восстановление выносливости"
    }
    {
        en = "Bonus Skill"
        ru = "Бонус к навыку"
    }
    {
        en = "Give this amount of melee and ranged skill."
        ru = "Прибавляет столько к навыку ближнего и дальнего боя."
    }
    {
        en = "Bonus Defense"
        ru = "Бонус к защите"
    }
    {
        en = "Give this amount of melee and ranged defense."
        ru = "Прибавляет столько к защите в ближнем и дальнем бою."
    }
    {
        en = "Immortal overcomes"
        ru = "Бессмертный превозмогает"
    }
    // en = "<Str.startswith(id, , , effects.)&&Str.endswith(id, , , _potion)>"
    // en = "<Str.split(_, Str.cutprefix(_id, , , effects.)).map>"
    // en = "is<Str.join(, words)>Acquired"
    // en = "body"
    // en = "head"
    // en = "hair"
    // en = "beard"
    // FILE: scripts/i_immortal_warriors_levelup_changes.nut
    // en = " and "
    // en = ", "
    // FILE: scripts/items/special/immortal_soul_jar.nut
    {
        en = "Soul Jar of an Immortal Warrior"
        ru = "Кувшин с душой бессмертного воина"
    }
    {
        en = "This jar contains a soul of an immortal warrior, who fought numerous battles and slained countless enemies over the ages"
        ru = "В этом кувшине заключена душа бессмертного воина, что прошёл бессчётные битвы и сразил несметных врагов за минувшие века."
    }
    {
        // local desc = "This jar contains the soul of " + Text.ally(name)
        //     + ", who fought numerous battles and slained countless enemies over the ages.";
        mode = "pattern"
        en = "This jar contains the soul of <name:str_tag>, who fought numerous battles and slained countless enemies over the ages. <rest:str>"
        ru = "В этом кувшине заключена душа воина по имени <name>, что прошёл бессчётные битвы и сразил несметных врагов за минувшие века. <rest:t>"
    }
    {
        skip_unmatched = true  // the description is glued from fragments at runtime
        mode = "pattern"
        en = "He did not do much after that though and died being level <level:int_tag>. <rest:str>"
        ru = "С тех пор он мало чем отличился и погиб на <level> уровне. <rest:t>"
    }
    {
        // desc += " He also crushed " + Text.enemy(info.Kills) + " foe" + Text.plural(info.Kills)
        //      + " as you were counting";
        plural = "n"
        en = "He also crushed <n:int_tag> foe<_:str> as you were counting and died being level <level:int_tag>. <rest:str>"
        n1 = "На ваших глазах он сокрушил <n> врага и погиб на <level> уровне. <rest:t>"
        n2 = "На ваших глазах он сокрушил <n> врагов и погиб на <level> уровне. <rest:t>"
        n5 = "На ваших глазах он сокрушил <n> врагов и погиб на <level> уровне. <rest:t>"
    }
    // en = " It was his first death in new times."
    {
        skip_unmatched = true
        en = "It was his first death in new times."
        ru = "Это была его первая смерть в новые времена."
    }
    {
        // desc += " He managed to die " + Text.negative(info.Deaths) + " times recently.";
        plural = "n"
        en = "He managed to die <n:int_tag> times recently."
        n1 = "За последнее время он умудрился умереть <n> раз."
        n2 = "За последнее время он умудрился умереть <n> раза."
        n5 = "За последнее время он умудрился умереть <n> раз."
    }
    {
        // text = "Gives " + (levels == 1 ? "a level" : levels + " levels")
        en = "Gives a level"
        ru = "Даёт уровень"
    }
    {
        // text = "Gives " + (levels == 1 ? "a level" : levels + " levels")
        plural = "n"
        en = "Gives <n:int> levels"
        n1 = "Даёт <n> уровень"
        n2 = "Даёт <n> уровня"
        n5 = "Даёт <n> уровней"
    }
    {
        // text = "Boosts " + (talents == 1 ? "one talent" : talents + " talents")
        en = "Boosts one talent"
        ru = "Усиливает один талант"
    }
    {
        // text = "Boosts " + (talents == 1 ? "one talent" : talents + " talents")
        plural = "n"
        en = "Boosts <n:int> talents"
        n1 = "Усиливает <n> талант"
        n2 = "Усиливает <n> таланта"
        n5 = "Усиливает <n> талантов"
    }
    {
        // text = "Adds " + (traits == 1 ? "a good trait" : traits + " good traits")
        en = "Adds a good trait"
        ru = "Добавляет хорошую черту"
    }
    {
        // text = "Adds " + (traits == 1 ? "a good trait" : traits + " good traits")
        plural = "n"
        en = "Adds <n:int> good traits"
        n1 = "Добавляет <n> хорошую черту"
        n2 = "Добавляет <n> хорошие черты"
        n5 = "Добавляет <n> хороших черт"
    }
    {
        en = "Grants immortal power"
        ru = "Наделяет силой бессмертного"
    }
    {
        mode = "pattern"
        en = "Brings along: <names:str>"
        ru = "Принесёт с собой: <names>"
    }
    {
        // text = "Right-click or drag onto the currently selected character in order to use. "
        //      + "This item will be consumed in the process."
        en = "Right-click or drag onto the currently selected character in order to use. This item will be consumed in the process."
        ru = "Нажмите ПКМ или перетащите на выбранного персонажа, чтобы использовать. Исчезает после использования."
    }
    // FILE: scripts/skills/traits/immortal_warrior_trait.nut
    {
        en = "Immortal"
        ru = "Бессмертный"
    }
    {
        en = "A soul of an ancient warrior entered this character. Passing him the experience of countless battles."
        ru = "В этого персонажа вселилась душа древнего воина и передала ему опыт бессчётных битв."
    }
    {
        // text = "Was slain and reborn " + Text.damage(info.Deaths)
        //      + " time" + Text.plural(info.Deaths) + " under your command."
        plural = "n"
        en = "Was slain and reborn <n:int_tag> time<_:str> under your command."
        n1 = "Под вашим началом был убит и возрождён <n> раз."
        n2 = "Под вашим началом был убит и возрождён <n> раза."
        n5 = "Под вашим началом был убит и возрождён <n> раз."
    }
    // en = "fatigue"
    // en = "Fatigue Recovery per turn"
    // en = " He did not do much after that though"
    // en = " and died being level <Text.positive(info.Level)>."
    // en = "Melee and Ranged Skill"
    // en = "Melee and Ranged Defense"
    {
        // local name = i > 0 ? names[i] : "Action Point" + Text.plural(bonus);
        plural = "n"
        en = "<n:int_tag> Action Point<_:str>"
        n1 = "<n> очко действия"
        n2 = "<n> очка действия"
        n5 = "<n> очков действия"
    }
]
::Rosetta.add(rosetta, pairs);
