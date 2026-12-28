local rosetta = {
    mod = {id = "mod_msu", version = "1.9.0"}
    author = "hackflow"
    lang = "ru"
    min_rosetta = "0.7.0"
}

if (!("Rosetta" in getroottable())) return;
if ("checkVersion" in ::Rosetta) { if (!::Rosetta.checkVersion(rosetta)) return }
else if (::Hooks.SQClass.ModVersion(::Rosetta.Version) < ::Hooks.SQClass.ModVersion(rosetta.min_rosetta)) return;

local pairs = [
    // FILE: msu/hooks/config/character.nut
    {
        en = "No Injuries"
        ru = "Урон без травм"
    }
    {
        en = "Unknown"
        ru = "Неизвестный урон"
    }
    // FILE: msu/hooks/config/items.nut
    {
        en = "Legendary Item"
        ru = "Легендарный предмет"
    }
    {
        en = "Famed Item"
        ru = "Знаменитый предмет"
    }
    {
        en = "Tool"
        ru = "Инструмент"
    }
    {
        en = "Crafting Item"
        ru = "Материал для изготовления"
    }
    {
        en = "Trade Good"
        ru = "Товар на продажу"
    }
    {
        en = "No Weapon Type"
        ru = "Оружие без типа"
    }
    {
        en = "Axe"
        ru = "Топор"
        fl = "топор"
    }
    {
        en = "Bow"
        ru = "Лук"
        fl = "лук"
    }
    {
        en = "Cleaver"
        ru = "Тесак"
        fl = "тесак"
    }
    {
        en = "Crossbow"
        ru = "Арбалет"
        fl = "арбалет"
    }
    {
        en = "Dagger"
        ru = "Кинжал"
        fl = "кинжал"
    }
    {
        en = "Firearm"
        ru = "Пищаль"
        fl = "пищаль"
    }
    {
        en = "Flail"
        ru = "Кистень"
        fl = "кистень"
    }
    {
        en = "Hammer"
        ru = "Молот"
        fl = "молот"
    }
    {
        en = "Mace"
        ru = "Булава"
        fl = "булава"
    }
    {
        en = "Polearm"
        ru = "Древковое оружие"
        fl = "древковое оружие"
    }
    {
        en = "Sling"
        ru = "Праща"
        fl = "праща"
    }
    {
        en = "Spear"
        ru = "Копьё"
        fl = "копьё"
    }
    {
        en = "Sword"
        ru = "Меч"
        fl = "меч"
    }
    {
        en = "Staff"
        ru = "Посох"
        fl = "посох"
    }
    {
        en = "Throwing Weapon"
        ru = "Метательное оружие"
        fl = "метательное оружие"
    }
    {
        en = "Musical Instrument"
        ru = "Музыкальный инструмент"
        fl = "музыкальный инструмент"
    }
    // Categories made of these. The one with fewer types matches more too, so goes later
    {
        mode = "pattern"
        en = "<a:str>/<b:str>/<c:str>, One-Handed"
        ru = "<a:t>/<b:fl>/<c:fl>, одноручное"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "<a:str>/<b:str>/<c:str>, Two-Handed"
        ru = "<a:t>/<b:fl>/<c:fl>, двуручное"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "<a:str>/<b:str>, One-Handed"
        ru = "<a:t>/<b:fl>, одноручное"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "<a:str>/<b:str>, Two-Handed"
        ru = "<a:t>/<b:fl>, двуручное"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "<a:str>, One-Handed"
        ru = "<a:t>, одноручное"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "<a:str>, Two-Handed"
        ru = "<a:t>, двуручное"
        skip_unmatched = true
    }
    // FILE: msu/hooks/states/tactical_state.nut
    {
        en = "Quit & Retire"
        ru = "Выйти и отступить"
    }
    {
        en = "Quit"
        ru = "Выйти"
    }
    // FILE: msu/msu_mod/msu_keybinds.nut
    {
        en = "Close MSU Popup"
        ru = "Закрыть подсказку MSU"
    }
    {
        en = "Show Popup"
        ru = "Показать подсказку"
    }
    // FILE: msu/msu_mod/msu_mod_modsettings.nut
    {
        en = "General"
        ru = "Основное"
    }
    {
        en = "Expanded Skill Tooltips"
        ru = "Расширенные всплывающие подсказки по умениям"
    }
    {
        en = "Show MSU-based information in skill tooltips e.g. Damage Type."
        ru = "Показывать информацию на основе данных MSU во всплывающих подсказках умений, например, тип урона."
    }
    {
        en = "Expanded Item Tooltips"
        ru = "Расширенные всплывающие подсказки по предметам"
    }
    {
        en = "Show MSU-based information in item tooltips e.g. Item Type."
        ru = "Показывать информацию на основе данных MSU во всплывающих подсказках по предметам, например, тип предмета."
    }
    {
        en = "Reset ALL Settings"
        ru = "Сброс всех настроек"
    }
    {
        en = "Reset all settings for every mod."
        ru = "Сбросить все настройки для каждого из модов."
    }
    {
        en = "Suppress base keybinds"
        ru = "Подавление привязки базовых клавиш"
    }
    {
        en = "Whether base keybinds should be suppressed. This means that only the MSU system will be used for keybinds.\nFor example, if you set 'Open Character Screen' from 'c' to 'tab' then without this setting, pressing 'c' will still open the character screen if no other MSU keybind is bound to c. With this setting, only 'tab' will open it."
        ru = "Определяет, будут ли подавляться базовые привязки клавиш. Это означает, что для привязок будет использоваться только система MSU.\nНапример, если вы для функции 'Открыть экран персонажа' назначите клавишу 'tab' вместо 'c', то без активации этой настройки нажатие 'c' все равно откроет экран персонажа, если в MSU к 'c' не привязана никакая другая клавиша. Если эта настройка активирована, то сработает только 'tab'."
    }
    {
        en = "Don't use keybinds when writing text"
        ru = "Не использовать привязки клавиш при написании текста"
    }
    {
        en = "Whether keybinds should be blocked when you are writing text.\nBy default, writing text in something like a 'change name' popup will still allow normal game keybinds to work. For example, writing a 'c' would open the stash screen.\nMSU disables game keybinds when you're writing something, but there might be issues with some mods.\nKeep this enabled unless you're having issues with keybinds not working properly."
        ru = "Эта настройка позволяет заблокировать горячие клавиши при написании текста.\nПо умолчанию, при написании текста во всплывающем окне 'Сменить имя' будут работать обычные игровые горячие клавиши. Например, если написать 'c', то откроется окно предметов.\nMSU отключает игровые горячие клавиши, когда вы что-то пишете, но с некоторыми модами могут быть проблемы.\nОставьте эту настройку включённой, если у вас нет проблем с неправильной работой горячих клавиш."
    }
    {
        en = "Enable Bold Vanilla Text"
        ru = "Включить курсивный и жирный текст"
    }
    {
        en = "Toggles vanilla bold font modifications being applied, in vanilla these don't work, but are still in the code for some reason, when MSU fixes this behavior to work for mods, suddenly these will apply in vanilla as well.\nThis will make some text look [mb]Bold[/mb]."
        ru = "Отключает применение ванильных модификаций курсивного и жирного шрифта, в ваниле они не работают, но по какой-то причине все еще находятся в коде. Когда MSU исправит это поведение для модов, внезапно они будут применяться и в ваниле.\nЭто заставит некоторые тексты выглядеть [mb]жирными[/mb] и [mi]курсивными[/mi].\n\nНекоторые тексты изменятся только после перезапуска игры."
    }
    {
        en = "Logging"
        ru = "Ведение логов"
    }
    {
        en = "MSU Logging"
        ru = "Ведение логов MSU"
    }
    {
        en = "Global Logging"
        ru = "Ведение общих логов"
    }
    {
        en = "AI Behavior logging"
        ru = "Ведение лога поведения ИИ"
    }
    {
        en = "If enabled, sets ::Const.AI.VerboseMode to true for AI related debugging."
        ru = "Если включено, то устанавливается режим ::Const.AI.VerboseMode в значение true для отладки, связанной с ИИ"
    }
    {
        en = "All mod logging"
        ru = "Ведение лога всех модов"
    }
    {
        en = "If enabled, considers every debug flag for every mod enabled, regardless of flag status."
        ru = "Если включено, то учитывается каждый флаг отладки для каждого включенного мода, независимо от статуса флага."
    }
    // FILE: msu/msu_mod/msu_tooltips.nut
    {
        en = "Cancel"
        ru = "Отмена"
    }
    {
        en = "Don't save changes."
        ru = "Не сохранять изменения."
    }
    {
        en = "Reset"
        ru = "Сброс"
    }
    {
        en = "Resets all settings on this page."
        ru = "Сброс всех настроек на этой странице."
    }
    {
        en = "Apply"
        ru = "Применить"
    }
    {
        en = "Save all changes from every page without closing the screen."
        ru = "Сохранить все изменения на каждой странице, не закрывая при этом экран."
    }
    {
        en = "Save all changes"
        ru = "Сохранить все изменения"
    }
    {
        en = "Save all changes from every page and close the screen."
        ru = "Сохранить все изменения на каждой странице."
    }
    {
        en = "Add"
        ru = "Добавить"
    }
    {
        en = "Add another keybind."
        ru = "Добавить ещё одну горячую клавишу."
    }
    {
        en = "Save"
        ru = "Сохранить"
    }
    {
        en = "Save changes."
        ru = "Сохранить изменения."
    }
    {
        en = "Modify"
        ru = "Изменить"
    }
    {
        en = "Modify this keybind."
        ru = "Изменить горячую клавишу."
    }
    {
        en = "Delete"
        ru = "Удалить"
    }
    {
        en = "Delete this keybind."
        ru = "Удалить горячую клавишу."
    }
    // FILE: msu/systems/keybinds/keybinds_mod_addon.nut
    {
        en = "Keybinds"
        ru = "Горячие клавиши"
    }
    // FILE: msu/systems/registry/mod_sources/mod_source.nut
    {
        en = "A link must be pointing to a specific mod."
        ru = "Ссылка должна указывать на конкретный мод."
    }
    // FILE: msu/vanilla_mod/setup_vanilla_mod.nut
    {
        en = "Vanilla (MSU)"
        ru = "Оригинальная игра"
    }
    // FILE: msu/vanilla_mod/vanilla_keybinds.nut
    {
        en = "Close Character Screen"
        ru = "Закрыть экран персонажа"
    }
    {
        en = "Open Character Screen"
        ru = "Открыть экран персонажа"
    }
    {
        en = "Switch to Previous Brother"
        ru = "Переключиться на предыдущего брата"
    }
    {
        en = "Switch to Next Brother"
        ru = "Переключиться на следующего брата"
    }
    {
        en = "Toggle Menu Screen"
        ru = "Переключить экран меню"
    }
    {
        en = "World Keybinds"
        ru = "Горячие клавиши на карте мира"
    }
    {
        en = "Close Campfire Screen"
        ru = "Закрыть экран лагеря"
    }
    {
        en = "Toggle Relations Screen"
        ru = "Переключить экран отношений"
    }
    {
        en = "Toggle Obituary Screen"
        ru = "Переключить экран зала славы"
    }
    {
        en = "Toggle Camping"
        ru = "Переключить экран лагеря"
    }
    {
        en = "Toggle Retinue SCreen"
        ru = "Переключить экран свиты"
    }
    {
        en = "Pause World"
        ru = "Пауза на карте мира"
    }
    {
        en = "Normal World Speed (1x)"
        ru = "Нормальная скорость игры (1x)"
    }
    {
        en = "Fast World Speed (2x)"
        ru = "Высокая скорость игры (2x)"
    }
    {
        en = "Very Fast World Speed (3x)"
        ru = "Очень высокая скорость игры (3x)"
    }
    {
        en = "Toggle Tracks"
        ru = "Переключить отображение следов"
    }
    {
        en = "Lock Camera on Party"
        ru = "Зафиксировать карту на отряде"
    }
    {
        en = "Quicksave"
        ru = "Быстрое сохранение"
    }
    {
        en = "Quickload"
        ru = "Быстрая загрузка"
    }
    {
        en = "Select Event Option 1"
        ru = "Выбрать вариант 1"
    }
    {
        en = "Click the first button from the top in a world event"
        ru = "Нажать на первую кнопку сверху в выборе вариантов исхода события"
    }
    {
        en = "Select Event Option 2"
        ru = "Выбрать вариант 2"
    }
    {
        en = "Click the second button from the top in a world event"
        ru = "Нажать на вторую кнопку сверху в выборе вариантов исхода события"
    }
    {
        en = "Select Event Option 3"
        ru = "Выбрать вариант 3"
    }
    {
        en = "Click the third button from the top in a world event"
        ru = "Нажать на третью кнопку сверху в выборе вариантов исхода события"
    }
    {
        en = "Select Event Option 4"
        ru = "Выбрать вариант 4"
    }
    {
        en = "Click the fourth button from the top in a world event"
        ru = "Нажать на четвёртую кнопку сверху в выборе вариантов исхода события"
    }
    {
        en = "Click the fifth button from the top in a world event"
        ru = "Нажать на пятую кнопку сверху в выборе вариантов исхода события"
    }
    {
        en = "Click the sixth button from the top in a world event"
        ru = "Нажать на шестую кнопку сверху в выборе вариантов исхода события"
    }
    {
        en = "Combat Keybinds"
        ru = "Горячие клавиши в бою"
    }
    {
        en = "Toggle Stats Overlay"
        ru = "Переключить отображение характеристик"
    }
    {
        en = "Toggle Trees"
        ru = "Переключить отображение деревьев"
    }
    {
        en = "Toggle Highlighting Blocked Tiles"
        ru = "Переключить подсветку заблокированных клеток"
    }
    {
        en = "End Turn for Character"
        ru = "Закончить ход данного персонажа"
    }
    {
        en = "End Turn for All Characters"
        ru = "Закончить ход всех персонажей"
    }
    {
        en = "Wait Character Turn"
        ru = "Ожидание хода"
    }
    {
        en = "Focus on Active Character"
        ru = "Сфокусировать камеру на активном персонаже"
    }
    // FILE: msu/hooks/skills/skill.nut
    {
        en = "Cutting"
        fm = "режущий"
        skip_unmatched = true
    }
    {
        en = "Piercing"
        fm = "колющий"
        skip_unmatched = true
    }
    {
        en = "Blunt"
        fm = "дробящий"
        skip_unmatched = true
    }
    {
        en = "Burning"
        fm = "огненный"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "<o:tag>Inflicts <w:word> Damage <c:tag>\n\n<text:str>"
        ru = "<o>Наносит <w:fm> урон<c>\n\n<text>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "<o:tag>Inflicts <p1:int>% <w1:word>, <p2:int>% <w2:word> Damage <c:tag>\n\n<text:str>"
        ru = "<o>Наносит урон: <p1>% <w1:fm>, <p2>% <w2:fm><c>\n\n<text>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "<o:tag>Inflicts <p1:int>% <w1:word>, <p2:int>% <w2:word>, <p3:int>% <w3:word> Damage <c:tag>\n\n<text:str>"
        ru = "<o>Наносит урон: <p1>% <w1:fm>, <p2>% <w2:fm>, <p3>% <w3:fm><c>\n\n<text>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Has a range of <r:val_tag> tiles on even ground, more if shooting downhill"
        ru = "Имеет дальность в <r> клеток на равнине. При стрельбе с возвышенности дальность увеличивается"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Has a range of <r:val_tag> tiles on even ground, less if shooting downhill"
        ru = "Имеет дальность в <r> клеток на равнине. При стрельбе с возвышенности дальность уменьшается"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Has a range of <r:val_tag> tiles on even ground or if shooting downhill"
        ru = "Имеет дальность в <r> клеток на равнине. При стрельбе с возвышенности дальность та же"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Has <a:val_tag> chance to hit"
        ru = "<a> к шансу на попадание"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Has <a:val_tag> chance to hit, and <b:val_tag> per tile of distance"
        ru = "<a> к шансу на попадание и <b> за каждую клетку до цели"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Has <b:val_tag> chance to hit  per tile of distance"
        ru = "<b> к шансу на попадание за каждую клетку до цели"
        skip_unmatched = true
    }
    // Not shown to the player
    // en = "Timer: <this.ID> stopped at <time> ms"
    // en = "Timer: <this.ID> currently at <time> ms"
    // en = " | Msg: <_msg>"
    // en = "Timer <this.ID> paused despite already being paused!"
    // en = "performance"
    // en = "Timer <this.ID> resumed despite not being paused!"
    // en = "integer"
    // en = "float"
    // en = "null"
    // en = "return function (<declarationParams>) { this.doInit(); return base.<k>(<wrappedParams>); }"
    // en = "Hand"
    // en = "Arm"
    // en = "Foot"
    // en = "Leg"
    // en = "Face"
    // en = "Head"
    // en = "Player"
    // en = "<_key> : Vanilla : <_vanilla> | Modded: <_modded>"
    // en = "movement"
    // en = "Movement Speed for party "
    // en = "<this.getName()> is NOT correct. Expected: <speed> , actual: <_moddedSpeed>"
    // en = "One-Handed"
    // en = "Two-Handed"
    // en = "Order"
    // en = "Type"
    // en = "[color=<::Const.UI.Color.NegativeValue>]Inflicts "
    // en = " Damage [/color]\n\n<__original()>"
    // en = ", more"
    // en = " or"
    // en = ", less"
    // en = "Has a range of [color=<::Const.UI.Color.PositiveValue>]<this.getMaxRange()>[/color] tiles on even ground<rangeBonus> if shooting downhill"
    // en = "Has"
    // en = ", and"
    // en = " chance to hit "
    // en = " per tile of distance"
    // en = " after moving"
    // en = " after using <this.getContainer().getSkillByID(skillID).getName()>"
    // en = "Fatigue[/color]"
    // en = "Fatigue[/color]<str>"
    // en = "<mod.getID()>Version"
    // en = "ui"
    // en = "systems"
    // en = "hooks"
    // en = "test"
    // en = "escape"
    // en = "ctrl+alt+p"
    // en = "debug"
    // en = "Log"
    // en = "default"
    // en = "Debug flag '<_flagID>' set to true for mod '<_modID>'."
    // en = "<_modID>::<_flagID> -- <si.src>:: : <si.line><br><_printText>"
    // en = "<_modID>::<_flagID> -- <si.src>::<si.func> : <si.line><br><_printText>"
    // en = "ModID: <this.getMod().getID()>, ID: <this.getID()>, KeyCombinations: <this.getKeyCombinations()>"
    // en = "leftclick"
    // en = "rightclick"
    // en = "a"
    // en = "b"
    // en = "c"
    // en = "d"
    // en = "e"
    // en = "f"
    // en = "g"
    // en = "h"
    // en = "i"
    // en = "j"
    // en = "k"
    // en = "l"
    // en = "m"
    // en = "n"
    // en = "o"
    // en = "p"
    // en = "q"
    // en = "r"
    // en = "s"
    // en = "t"
    // en = "u"
    // en = "v"
    // en = "w"
    // en = "x"
    // en = "y"
    // en = "z"
    // en = "backspace"
    // en = "tab"
    // en = "enter"
    // en = "space"
    // en = "end"
    // en = "home"
    // en = "pagedown"
    // en = "pageup"
    // en = "left"
    // en = "up"
    // en = "right"
    // en = "down"
    // en = "insert"
    // en = "delete"
    // en = "n0"
    // en = "n1"
    // en = "n2"
    // en = "n3"
    // en = "n4"
    // en = "n5"
    // en = "n6"
    // en = "n7"
    // en = "n8"
    // en = "n9"
    // en = "f1"
    // en = "f2"
    // en = "f3"
    // en = "f4"
    // en = "f5"
    // en = "f6"
    // en = "f7"
    // en = "f8"
    // en = "f9"
    // en = "f10"
    // en = "f11"
    // en = "f12"
    // en = "f13"
    // en = "f14"
    // en = "f15"
    // en = "f16"
    // en = "f17"
    // en = "f18"
    // en = "f19"
    // en = "f20"
    // en = "f21"
    // en = "f22"
    // en = "f23"
    // en = "f24"
    // en = "ctrl"
    // en = "shift"
    // en = "alt"
    // en = "<base.tostring()>, Keystate: <this.getKeyState()>, State: <this.getState()>"
    // en = "Adding keyCombination <key> for keybind <_keybind.getID()>"
    // en = "keybinds"
    // en = "Creating Keybind array for key: "
    // en = "Removing Keybind"
    // en = "Checking keybind: "
    // en = "Calling keybind"
    // en = "Returning after keybind call returned true."
    // en = "Final key string: "
    // en = "Keybind"
    // en = "system"
    // en = "registry"
    // en = "serialization"
    // en = "tooltips"
    // en = "mod"
    // en = "Mod <this.getID()>, Versions <this.getVersionString()>\n"
    // en = "Abstract"
    // en = "\n\n[color=<::Const.UI.Color.NegativeValue>]Locked[/color]\n"
    // en = "ModSetting.<this.getID()>"
    // en = "ModSetting.<_modID>.<this.getID()>.<_property>"
    // en = "Value"
    // en = "Locked"
    // en = "Type: <this.getType()> | ID: <this.getID()> | Name: <this.getName()> | Value: <this.getValue()>"
    // en = "Array"
    // en = "string"
    // en = "Type: <this.getType()> | ID: <this.getID()> | Name: <this.getName()> | Values: \n"
    // en = "null : <value[1]>\n"
    // en = "<value[0]> : <value[1]>\n"
    // en = "Boolean"
    // en = "Button"
    // en = "rgba("
    // en = "<base.tostring()> | Values: \n"
    // en = "Enum"
    // en = "<base.tostring()> | Array: \n"
    // en = "tabulator"
    // en = "Range"
    // en = "<base.tostring()> | Min: <this.getMin()> | Max: <this.getMax()> | Step: <this.getStep()>"
    // en = "Divider"
    // en = "Spacer"
    // en = "Title"
    // en = "Slider"
    // en = " | Labels: \n"
    // en = "String"
    // en = "<_lockReason> (<this.getMod().getID()> (<this.getMod().getName()>))"
    // en = "The mod <_modID> has been removed"
    // en = "Mod <_modID> no longer has the setting <_settingID>"
    // en = "Element"
    // en = "Name: <this.getName()> | ID: <this.getID()> | Settings:\n"
    // en = "<::MSU.System.PersistentData.FilePrefix><this.Mod.getID()>#"
    // en = "MSU#"
    // en = "Loading file '<_fileID>' for mod '<_modID>'."
    // en = "persistence"
    // en = "<this.Separator>BBPARSER<this.Separator><_fileID><this.Separator><_modID>"
    // en = "class"
    // en = "A GitHub link must be a link to a specific repository, e.g. 'https://github.com/MSUTeam/MSU' Check to make sure there's not an issue with your URL and that it is formatted the same way as the MSU URL."
    // en = "github"
    // en = "https://api.github.com/repos/<::MSU.regexMatch(capture, this.__BaseURL, 1)>/<::MSU.regexMatch(capture, this.__BaseURL, 2)>/releases/latest"
    // en = "A link must INCLUDE A TRAILING SLASH (/) and point into a Github repository, e.g. 'https://github.com/MSUteam/MSU/', or a subtree, e.g. 'https://github.com/Suor/battle-brothers-mods/tree/master/autopilot/'."
    // en = "A NexusMods link must be a link to a specific mod's main page, e.g. 'https://www.nexusmods.com/battlebrothers/mods/479' Check to make sure there's not an issue with your URL and that it is formatted the same way as the MSU URL."
    // en = "nexusmods"
    // en = "The version '<version>' from the mod <mod.getName()> (<modID>) isn't using <span style=\"color: lightblue; text-decoration: underline;\" onclick=\"openURL('https://semver.org')\">semantic versioning</span> for its online versions, despite registering to use the MSU update checker. Let the mod author know if you see this error"
    // en = "PATCH"
    // en = "MAJOR"
    // en = "MINOR"
    // en = "<startString>.data.<i>"
    // en = "<startString>.type.<i>"
    // en = "MSU.<this.Mod.getID()>.<this.ID>"
    // en = ".type."
    // en = ".data."
    // en = "The type being read <::MSU.Serialization.DataType.getKeyForValue(_type)> isn't the same as the type <::MSU.Serialization.DataType.getKeyForValue(this.SerializationData.getDataArray()[this.Idx].getType())> (with value: <data.getData() + >) stored in the Deserialization Emulator ( -> <stackinfos.src> : <stackinfos.line>)"
    // en = "The type being read <::MSU.Serialization.DataType.getKeyForValue(_type)> isn't the same as the type <::MSU.Serialization.DataType.getKeyForValue(this.SerializationData.getDataArray()[this.Idx].getType())> (with value: <data.getData() + >) stored in the Deserialization Emulator (<stackinfos.func> -> <stackinfos.src> : <stackinfos.line>)"
    // en = "serde"
    // en = "<this.Mod.getID()>Version"
    // en = "write<::MSU.Serialization.DataType.getKeyForValue(this.getType())>"
    // en = "read<::MSU.Serialization.DataType.getKeyForValue(this.getType())>"
    // en = " ( -> <src> : <infos.line>)"
    // en = " (<infos.func> -> <src> : <infos.line>)"
    // en = "Key<getInQuotes(_string)> not found"
    // en = "The screen<getInQuotes(_string)> does not have a JSHandle (make sure you connect your screens)"
    // en = "Trying to show already visible screen<getInQuotes(_string)> or hide an invisible one"
    // en = "The variable <getInQuotes(_string)> with the type <getInQuotes> is of the wrong type"
    // en = "The key<getInQuotes(_string)> is already present"
    // en = "The value of the variable<getInQuotes(_string)> is not acceptable"
    // en = "Register your mod<getInQuotes(_string)> with a system before trying to interact with it"
    // en = "Given version<getInQuotes(_string)> is not formatted according to Semantic Versioning guidelines (see https://semver.org/)"
    // en = "<div class=\"function-container\"><div style=\"color:green;\" class=\"label\">Function:</div><div class=\"value\">"
    // en = "<key> = <this.getLocalString(value, _maxLen, _maxDepth, _advanced, false)>, "
    // en = "<div class=\"function-container\"><div style=\"color:green;\" class=\"label\">Variables:</div><div class=\"valueVar\"><localsString>"
    // en = "<key.tostring()> = <this.getLocalString(value, _maxLen, _depth-1, _advanced, _printClasses)>, "
    // en = "<key> = <this.getLocalString(_value[key], _maxLen, _depth-1, _advanced, _printClasses)>, "
    // en = "\"<_value>\""
    // en = "None"
    // en = "Null"
    // en = "Bool"
    // en = "U8"
    // en = "U16"
    // en = "U32"
    // en = "I8"
    // en = "I16"
    // en = "I32"
    // en = "F32"
    // en = "Table"
    // en = "more"
    // en = "less"
    // en = "bool"
    // en = "<a>, <b>"
    // en = "green"
    // en = "red"
    // en = "<span style='color:<color>;'><entry.TimePerIteration> (+<diff>)</span>"
    // en = "<span style='color:<color>;'><entry.TimePerIteration> (<diff>)</span>"
    // en = "<span style='color:<color>;'><::Math.abs(100*diff/times[0].TotalTime)>%% faster</span>"
    // en = "<span style='color:<color>;'><::Math.abs(100*diff/times[0].TotalTime)>%% slower</span>"
    // en = "vanilla"
    // en = "quicksave"
    // en = "Select Event Option 5"
    // en = "Select Event Option 6"
    // en = "Modding Standards & Utilities (MSU)"
    // en = "MSUConnection"
    // en = "MSUPopup"
    // en = "hide"
    // en = "clear"
    // en = "show"
]
::Rosetta.add(rosetta, pairs);
::Rosetta.add(rosetta, {js = true}, [
    // The main menu, main_menu_module.js and main_menu_screen.js
    {
        en = "Mod Options"
        ru = "Настройки модов"
    }
    {
        en = "Previous"
        ru = "Назад"
    }
    {
        en = "Start"
        ru = "Начать"
    }
    // The settings screen, mod_settings/
    {
        en = "Mod Settings"
        ru = "Настройки модов"
    }
    {
        en = "Select a Mod From the List"
        ru = "Выберите мод из списка"
    }
    {
        en = "Change Keybind"
        ru = "Сменить клавишу"
    }
    {
        en = "Change Array"
        ru = "Изменить список"
    }
    {
        en = "Color Picker"
        ru = "Выбор цвета"
    }
    {
        en = "Cancel"
        ru = "Отмена"
    }
    {
        en = "Reset"
        ru = "Сбросить"
    }
    {
        en = "Apply"
        ru = "Применить"
    }
    {
        en = "Save"
        ru = "Сохранить"
    }
    {
        en = "Add"
        ru = "Добавить"
    }
    {
        en = "Delete"
        ru = "Удалить"
    }
    // The popup, popup.js and msu_connection.js
    {
        en = "Info Popup"
        ru = "Сообщения модов"
    }
    {
        en = "Quit Game"
        ru = "Выйти из игры"
    }
    {
        en = "Click to show patch notes"
        ru = "Показать список изменений"
    }
    {
        en = "Click to hide patch notes"
        ru = "Скрыть список изменений"
    }
]);

// The late ones come after the main menu is made
if (::Hooks.hasMod("mod_msu") && ::Rosetta.active == "ru")
    ::Hooks.registerJS("ui/mods/hackflows_translations/msu.js");
