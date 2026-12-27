local rosetta = {
    mod = {id = "mod_nested_tooltips", version = "0.5.7"}
    author = "hackflow"
    lang = "ru"
    min_rosetta = "0.7.0"
}

if (!("Rosetta" in getroottable())) return;
if ("checkVersion" in ::Rosetta) { if (!::Rosetta.checkVersion(rosetta)) return }
else if (::Hooks.SQClass.ModVersion(::Rosetta.Version) < ::Hooks.SQClass.ModVersion(rosetta.min_rosetta)) return;

local pairs = [
    {
        en = "Lock Tooltip"
        ru = "Закрепить подсказку"
    }
    {
        en = "Instantly locks a tooltip, skipping the timer. Use a KEYBOARD key, not the mouse."
        ru = "Сразу закрепляет подсказку, не дожидаясь таймера. Назначайте клавишу КЛАВИАТУРЫ, не мыши."
    }
    {
        en = "Nested Tooltips"
        ru = "Вложенные подсказки"
    }
    {
        en = "Bold Text"
        ru = "Жирный текст"
    }
    {
        en = "If enabled, nested tooltip hyperlinks text is shown in bold."
        ru = "Если включено, ссылки на вложенные подсказки выделяются жирным."
    }
    {
        en = "Italic Text"
        ru = "Курсив"
    }
    {
        en = "If enabled, nested tooltip hyperlinks text is italicized."
        ru = "Если включено, ссылки на вложенные подсказки выделяются курсивом."
    }
    {
        en = "Underline Text"
        ru = "Подчёркивание"
    }
    {
        en = "If enabled, nested tooltip hyperlinks text is underlined."
        ru = "Если включено, ссылки на вложенные подсказки подчёркиваются."
    }
    {
        en = "Text Color"
        ru = "Цвет текста"
    }
    {
        en = "The color for nested tooltip hyperlinks text."
        ru = "Цвет ссылок на вложенные подсказки."
    }
    {
        en = "Show Time"
        ru = "Время появления"
    }
    {
        en = "The time in milliseconds until the tooltip appears after hovering an element."
        ru = "Через сколько миллисекунд после наведения появляется подсказка."
    }
    {
        en = "Hide Time"
        ru = "Время исчезновения"
    }
    {
        en = "The time in milliseconds until the tooltip disappears after leaving an element."
        ru = "Через сколько миллисекунд подсказка исчезает, когда курсор ушёл с элемента."
    }
    {
        en = "Hide Time when locked"
        ru = "Время исчезновения закреплённой"
    }
    {
        en = "The time in milliseconds until the tooltip disappears after leaving an element when the tooltip is locked."
        ru = "Через сколько миллисекунд исчезает закреплённая подсказка, когда курсор ушёл с элемента."
    }
    {
        en = "Lock Time"
        ru = "Время закрепления"
    }
    {
        en = "The time in milliseconds until the tooltip locks and allows you to enter it with your mouse to access nested tooltips."
        ru = "Через сколько миллисекунд подсказка закрепляется и в неё можно зайти курсором, чтобы открыть вложенные."
    }
    {
        mode = "pattern"
        en = "<v:str_tag> of damage ignores armor"
        ru = "<v> урона игнорирует броню"
    }
    // Not shown to the player
    // en = "Could not fetch nested tooltip for skill <this.getID()>, so returning base skill tooltip. Error: <error>"
    // en = "entity"
    // en = "ground"
    // en = "stash"
    // en = "NestedTooltipsJSConnection"
    // en = "color: rgba(<::getModSetting(mod_msu, NestedTooltips_Color).getValue()>);"
    // en = "font-weight: bold;"
    // en = "font-style: italic;"
    // en = "text-decoration: underline;"
    // en = "ctrl"
    // en = "character-stats.<_data.ExtraData>"
    // en = "skill"
    // en = "return <str>"
    // en = "CharacterStats+ActionPoints"
    // en = "CharacterStats+Hitpoints"
    // en = "CharacterStats+Morale"
    // en = "CharacterStats+Fatigue"
    // en = "CharacterStats+ArmorHead"
    // en = "CharacterStats+ArmorBody"
    // en = "CharacterStats+MeleeSkill"
    // en = "CharacterStats+RangeSkill"
    // en = "CharacterStats+MeleeDefense"
    // en = "CharacterStats+RangeDefense"
    // en = "CharacterStats+SightDistance"
    // en = "CharacterStats+RegularDamage"
    // en = "CharacterStats+CrushingDamage"
    // en = "CharacterStats+ChanceToHitHead"
    // en = "CharacterStats+Initiative"
    // en = "CharacterStats+Bravery"
    // en = "Perk+<filename>"
    // en = "tooltip"
    // en = "imgtooltip"
    // en = "[<tag>=<this.encodeString(modID.fullID)>]<text>[/<tag>]"
    // en = "Name"
    // en = "return @(_s) _s.<func>"
    // en = "coui://gfx/<imagePath>"
    // en = "MSU Dummy Player"
    // en = "Nested Tooltips Framework"
    // en = "MSU Dummy Player Background"
]
::Rosetta.add(rosetta, pairs);
