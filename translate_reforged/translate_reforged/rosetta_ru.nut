local rosetta = {
    mod = {id = "mod_reforged", version = "0.10.1"}
    author = "hackflow"
    lang = "ru"
    min_rosetta = "0.7.0"
}

if (!("Rosetta" in getroottable())) return;
if ("checkVersion" in ::Rosetta) { if (!::Rosetta.checkVersion(rosetta)) return }
else if (::Hooks.SQClass.ModVersion(::Rosetta.Version) < ::Hooks.SQClass.ModVersion(rosetta.min_rosetta)) return;

local pairs = [
    {  // noqa: unmatched, no-word (all of a line, no other ones have it)
        mode = "pattern"
        en = "[<name:str>|Skill+<id:str>] (<ap:str_tag>, <f:str_tag>)"
        ru = "[<name:t>|Skill+<id>] (<ap>, <f>)"
    }
    // Forms of words
    {  // noqa: unmatched
        mode = "pattern"
        en = "From all Sides (x<n:int>)"
        ru = "Со всех сторон (x<n>)"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "Feral Rage (x<n:int>)"
        ru = "Дикая ярость (x<n>)"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "The Rush of Battle (x<n:int>)"
        ru = "В пылу сражения (x<n>)"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "Vengeful Spite (x<n:int>)"
        ru = "Злобный мститель (x<n>)"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "Decisive (x<n:int>)"
        ru = "Полон решимости (x<n>)"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "Unstoppable (x<n:int>)"
        ru = "Неудержимый (x<n>)"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "Entrenched (x<n:int>)"
        ru = "Закрепиться (x<n>)"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "Tempo (x<n:int>)"
        ru = "Темп (x<n>)"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "Battle Fervor (x<n:int>)"
        ru = "Боевой пыл (x<n>)"
    }
    {  // noqa: unmatched
        en = "more"
        ru = "больше"
        fs = "+"
    }
    {  // noqa: unmatched
        en = "больше"
        fs = "+"
    }
    {  // noqa: unmatched
        en = "less"
        ru = "меньше"
        fs = "-"
    }
    {  // noqa: unmatched
        en = "меньше"
        fs = "-"
    }
    {  // noqa: unmatched
        mode = "pattern"
        // Patterns have no HTML tags, so their "<" goes into captures
        en = "<o:str>Base Attribute Ranges for this Background:<rows:str>"
        ru = "<o>Базовые диапазоны характеристик для этой предыстории:<rows>"
    }
    {  // noqa: unmatched
        en = "Unknown garrison"
        ru = "Неизвестный гарнизон"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "Уменьшает решимость любого противника в ближнем бою на <v:val_tag> during [morale checks|Concept.Morale]"
        ru = "Уменьшает [решимость|Concept.Bravery] любого противника, [вовлечённого|Concept.ZoneOfControl] в ближний бой, на <v> при [проверках боевого духа|Concept.Morale]"
    }
    {  // noqa: unmatched
        en = "Alp"
        ru = "Альп"
    }
    {  // noqa: unmatched
        en = "Ghost"
        ru = "Призрак"
    }
    {  // noqa: unmatched
        en = "Lindwurm"
        ru = "Линдвурм"
    }
    {  // noqa: unmatched
        en = "Schrat"
        ru = "Леший"
    }
    {  // noqa: unmatched
        en = "Serpent"
        ru = "Аспид"
    }
    {  // noqa: unmatched
        en = "Spider"
        ru = "Сетеплёт"
    }
    {  // noqa: unmatched
        en = "Unhold"
        ru = "Тролль"
    }
    {  // noqa: unmatched
        en = "Vampire"
        ru = "Некрокультист"
    }
    {  // noqa: unmatched
        en = "Armored Unhold"
        ru = "Тролль в броне"
    }
    {  // noqa: unmatched
        en = "Greatsword"
        ru = "Двуручный меч"
    }
    {  // noqa: unmatched
        en = "Polearm/Axe/Hammer, Two-Handed"
        ru = "Древковое оружие/топор/молот, двуручное"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "<text:str>\n[color=#bcad8c]Brave Hunters:[/color] All recruits have access to the Fortified Mind perk.<end:line>"
        ru = "<text>\n[color=#bcad8c]Храбрые охотники:[/color] Все новобранцы получают навык 'Сила воли'.<end>"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "<text:str>\n[color=#bcad8c]Militia:[/color] All recruits have access to the Militia perk group.<end:line>"
        ru = "<text>\n[color=#bcad8c]Ополчение:[/color] Все новобранцы получают группу навыков 'Ополченец'.<end>"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "<text:str>\n[color=#bcad8c]Adrenaline:[/color] All recruits have access to the Adrenaline perk.<end:line>"
        ru = "<text>\n[color=#bcad8c]Адреналин:[/color] Все новобранцы получают навык 'Адреналин'.<end>"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "<text:str>\n[color=#bcad8c]Pathfinders:[/color] All recruits have access to the Pathfinder perk.<end:line>"
        ru = "<text>\n[color=#bcad8c]Следопыты:[/color] Все новобранцы получают навык 'Следопыт'.<end>"
    }
    {  // noqa: unmatched
        en = "Talent"
        ru = "Талант"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "Full Belly (<who:str>)"
        ru = "Полный живот (<who:t?>)"
    }
    {  // noqa: unmatched
        en = "[u][size=15]Traits[/size][/u]"
        ru = "[u][size=15]Черты[/size][/u]"
    }
    {  // noqa: unmatched
        en = "[u][size=15]Effects[/size][/u]"
        ru = "[u][size=15]Эффекты[/size][/u]"
    }
    {  // noqa: unmatched
        en = "[u][size=15]Perks[/size][/u]"
        ru = "[u][size=15]Навыки[/size][/u]"
    }
    {  // noqa: unmatched
        en = "[u][size=15]Equipped Items[/size][/u]"
        ru = "[u][size=15]Снаряжение[/size][/u]"
    }
    {  // noqa: unmatched
        en = "[u][size=15]Items in bag[/size][/u]"
        ru = "[u][size=15]Предметы в сумке[/size][/u]"
    }
    {  // noqa: unmatched
        en = "[u][size=15]Items on ground[/size][/u]"
        ru = "[u][size=15]Предметы на земле[/size][/u]"
    }
    {  // noqa: unmatched
        en = "[u][size=15]Actives[/size][/u]"
        ru = "[u][size=15]Активные умения[/size][/u]"
    }
    {  // noqa: unmatched
        en = "Southern Sword"
        ru = "Южный меч"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "Двойной хват (<w:str>)"
        ru = "Двойной хват (<w:t>)"
    }
    {  // noqa: unmatched
        en = "Overlay: Labels next to opponents."
        ru = "На поле: Метки рядом с противниками."
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "<o:tag>Overlay: Labels next to opponents.<c:tag>"
        ru = "<o>На поле: Метки рядом с противниками.<c>"
    }
    {  // noqa: unmatched
        en = "Overlay + Tooltip: Labels next to opponents and a list in the tile tooltip during movement preview."
        ru = "На поле и в подсказке: Метки рядом с противниками и список в подсказке клетки при предпросмотре перемещения."
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "<o:tag>Overlay + Tooltip: Labels next to opponents and a list in the tile tooltip during movement preview.<c:tag>"
        ru = "<o>На поле и в подсказке: Метки рядом с противниками и список в подсказке клетки при предпросмотре перемещения.<c>"
    }
    {  // noqa: unmatched
        en = "Tooltip: A list in the tile tooltip during movement preview."
        ru = "В подсказке: Список в подсказке клетки при предпросмотре перемещения."
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "<o:tag>Tooltip: A list in the tile tooltip during movement preview.<c:tag>"
        ru = "<o>В подсказке: Список в подсказке клетки при предпросмотре перемещения.<c>"
    }
    {  // noqa: unmatched
        en = "Off: No hit chances are shown."
        ru = "Выключено: Шансы попадания не показываются."
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "<o:tag>Off: No hit chances are shown.<c:tag>"
        ru = "<o>Выключено: Шансы попадания не показываются.<c>"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "Costs <v:str> [Action Point(s)|Concept.ActionPoints] and builds <v2:str> [Fatigue|Concept.Fatigue] compared to the movement costs of the starting tile"
        ru = "Потребляет <v> [ОД|Concept.ActionPoints] и <v2> [выносливости|Concept.Fatigue] дополнительно к обычным затратам на передвижение в целевую клетку"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "Costs <v:str> [Action Points|Concept.ActionPoints] and builds <v2:str> [Fatigue|Concept.Fatigue] compared to the movement costs of the starting tile"
        ru = "Потребляет <v> [ОД|Concept.ActionPoints] и <v2> [выносливости|Concept.Fatigue] дополнительно к обычным затратам на передвижение в целевую клетку"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "Reach (<n:int>)"
        ru = "Досягаемость (<n>)"
    }
    {  // noqa: unmatched
        en = "Reach (Irrelevant)"
        ru = "Досягаемость (не важна)"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "Survival Instinct(x<n:int> misses)"
        ru = "Инстинкт выживания (промахов: <n>)"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "Survival Instinct(x<h:int> hits)"
        ru = "Инстинкт выживания (попаданий: <h>)"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "Survival Instinct(x<h:int> hits, x<m:int> misses)"
        ru = "Инстинкт выживания (попаданий: <h>, промахов: <m>)"
    }
    {
        en = "higher"
        ru = "выше"
    }
    {
        en = "lower"
        ru = "ниже"
    }
    {  // noqa: unmatched
        en = "one and a half days"
        ru = "полтора дня"
    }
    {
        en = "cutting"
        fadj = "режущая"
        fpl = "режущие"
        fgen = "режущих"
        fins = "режущей"
        fcap = "Режущие"
    }
    {  // noqa: unmatched
        en = "Cutting"
        fadj = "режущая"
        fpl = "режущие"
        fgen = "режущих"
        fins = "режущей"
        fcap = "Режущие"
    }
    {  // noqa: unmatched
        en = "Режущий урон"
        fadj = "режущая"
        fpl = "режущие"
        fgen = "режущих"
        fins = "режущей"
        fcap = "Режущие"
    }
    {  // noqa: unmatched
        en = "piercing"
        fadj = "колющая"
        fpl = "колющие"
        fgen = "колющих"
        fins = "колющей"
        fcap = "Колющие"
    }
    {  // noqa: unmatched
        en = "Piercing"
        fadj = "колющая"
        fpl = "колющие"
        fgen = "колющих"
        fins = "колющей"
        fcap = "Колющие"
    }
    {  // noqa: unmatched
        en = "Колющий урон"
        fadj = "колющая"
        fpl = "колющие"
        fgen = "колющих"
        fins = "колющей"
        fcap = "Колющие"
    }
    {  // noqa: unmatched
        en = "blunt"
        fadj = "дробящая"
        fpl = "дробящие"
        fgen = "дробящих"
        fins = "дробящей"
        fcap = "Дробящие"
    }
    {  // noqa: unmatched
        en = "Blunt"
        fadj = "дробящая"
        fpl = "дробящие"
        fgen = "дробящих"
        fins = "дробящей"
        fcap = "Дробящие"
    }
    {  // noqa: unmatched
        en = "Дробящий урон"
        fadj = "дробящая"
        fpl = "дробящие"
        fgen = "дробящих"
        fins = "дробящей"
        fcap = "Дробящие"
    }
    {  // noqa: unmatched
        en = "burning"
        fadj = "огненная"
        fpl = "огненные"
        fgen = "огненных"
        fins = "огненной"
        fcap = "Огненные"
    }
    {  // noqa: unmatched
        en = "Burning"
        fadj = "огненная"
        fpl = "огненные"
        fgen = "огненных"
        fins = "огненной"
        fcap = "Огненные"
    }
    {  // noqa: unmatched
        en = "Урон огнём"
        fadj = "огненная"
        fpl = "огненные"
        fgen = "огненных"
        fins = "огненной"
        fcap = "Огненные"
    }
    {  // noqa: unmatched
        en = "axe"
        fins = "топором"
    }
    {  // noqa: unmatched
        en = "Топор"
        fins = "топором"
    }
    {  // noqa: unmatched
        en = "bow"
        fins = "луком"
    }
    {  // noqa: unmatched
        en = "Лук"
        fins = "луком"
    }
    {  // noqa: unmatched
        en = "cleaver"
        fins = "тесаком"
    }
    {  // noqa: unmatched
        en = "Тесак"
        fins = "тесаком"
    }
    {
        en = "Crossbow"
        fins = "арбалетом"
    }
    {  // noqa: unmatched
        en = "crossbow"
        fins = "арбалетом"
    }
    {  // noqa: unmatched
        en = "Арбалет"
        fins = "арбалетом"
    }
    {  // noqa: unmatched
        en = "dagger"
        fins = "кинжалом"
    }
    {  // noqa: unmatched
        en = "Кинжал"
        fins = "кинжалом"
    }
    {  // noqa: unmatched
        en = "Firearm"
        fins = "пищалью"
    }
    {  // noqa: unmatched
        en = "firearm"
        fins = "пищалью"
    }
    {  // noqa: unmatched
        en = "Пищаль"
        fins = "пищалью"
    }
    {  // noqa: unmatched
        en = "flail"
        fins = "кистенем"
    }
    {  // noqa: unmatched
        en = "Кистень"
        fins = "кистенем"
    }
    {  // noqa: unmatched
        en = "hammer"
        fins = "молотом"
    }
    {  // noqa: unmatched
        en = "Молот"
        fins = "молотом"
    }
    {  // noqa: unmatched
        en = "mace"
        fins = "булавой"
    }
    {  // noqa: unmatched
        en = "Булава"
        fins = "булавой"
    }
    {  // noqa: unmatched
        en = "polearm"
        fins = "древковым оружием"
    }
    {  // noqa: unmatched
        en = "Древковое оружие"
        fins = "древковым оружием"
    }
    {
        en = "sling"
        fins = "пращой"
    }
    {  // noqa: unmatched
        en = "Праща"
        fins = "пращой"
    }
    {  // noqa: unmatched
        en = "spear"
        fins = "копьём"
    }
    {  // noqa: unmatched
        en = "Копьё"
        fins = "копьём"
    }
    {  // noqa: unmatched
        en = "sword"
        fins = "мечом"
    }
    {  // noqa: unmatched
        en = "Меч"
        fins = "мечом"
    }
    {  // noqa: unmatched
        en = "Staff"
        fins = "посохом"
    }
    {  // noqa: unmatched
        en = "staff"
        fins = "посохом"
    }
    {  // noqa: unmatched
        en = "Посох"
        fins = "посохом"
    }
    {  // noqa: unmatched
        en = "throwing"
        fins = "метательным оружием"
    }
    {  // noqa: unmatched
        en = "Метательное оружие"
        fins = "метательным оружием"
    }
    {  // noqa: unmatched
        en = "Musical"
        fins = "музыкальным инструментом"
    }
    {  // noqa: unmatched
        en = "musical"
        fins = "музыкальным инструментом"
    }
    {  // noqa: unmatched
        en = "Музыкальный инструмент"
        fins = "музыкальным инструментом"
    }
    // en = "s"
    // en = "entityId:<_owner.getID()>"
    // en = "entityId:<this.getContainer().getActor().getID()>"
    // en = "entityId:<_entity.getID()>"
    // FILE: mod_reforged/actor_tooltip_functions.nut
    // en = "<span class='rf_tacticalTooltipAttributeEntry'><_img> <span class='rf_tacticalTooltipAttributeValue'><_attributeCurrent></span><span class='rf_tacticalTooltipAttributeDelta'><attributeDeltaText></span></span>"
    // en = "<span class='rf_tacticalTooltipReach'><reachImg> Unaffected</span>"
    // en = "<span class='rf_tacticalTooltipReach'><reachImg> <reach> (<reachAtkImg> <reachAtk>, <reachDefImg> <reachDef>)</span>"
    // en = "<span class='rf_tacticalTooltipAttributeEntry rf_tacticalTooltipVision'><img src='coui://<_img>'/> <span class='rf_tacticalTooltipAttributeValue'><_attributeCurrent></span><span class='rf_tacticalTooltipAttributeDelta'><attributeDeltaText></span></span>"
    {
        en = "Effects"
        ru = "Эффекты"
    }
    // en = "entityId:<_actor.getID()>"
    {
        en = "Traits"
        ru = "Черты"
    }
    {
        en = "Perks"
        ru = "Навыки"
    }
    {
        en = "Equipped Items"
        ru = "Снаряжение"
    }
    // en = "[<mainhandItem.getName()>|Item+<mainhandItem.ClassName>,itemId:<mainhandItem.getInstanceID()>,itemOwner:entity,entityId:<actorID>]"
    // en = "[<offhandItem.getName()>|Item+<offhandItem.ClassName>,itemId:<offhandItem.getInstanceID()>,itemOwner:entity,entityId:<actorID>]"
    // en = "[<accessory.getName()>|Item+<accessory.ClassName>,itemId:<accessory.getInstanceID()>,itemOwner:entity,entityId:<actorID>]"
    {
        en = "Items in bag"
        ru = "Предметы в сумке"
    }
    // en = "[<bagItem.getName()>|Item+<bagItem.ClassName>,itemId:<bagItem.getInstanceID()>,itemOwner:entity,entityId:<actorID>]"
    {
        en = "Items on ground"
        ru = "Предметы на земле"
    }
    // en = "[<groundItem.getName()>|Item+<groundItem.ClassName>,itemId:<groundItem.getInstanceID()>,itemOwner:ground,entityId:<_actor.getID()>]"
    {
        en = "Actives"
        ru = "Активные умения"
    }
    // en = "<::Reforged.NestedTooltips.getNestedSkillName(skill, extraData)> (<::MSU.Text.colorNegative(skill.getActionPointCost())>, <::MSU.Text.colorPositive(skill.getFatigueCost())>)"
    // en = "[img]gfx/ui/icons/<_icon>[/img] <_currentValue>"
    // FILE: mod_reforged/config/config.nut
    {
        en = "Brigands"
        ru = "Разбойники"
    }
    {
        en = "Brigand"
        ru = "Разбойник"
    }
    {
        en = "Barbarians"
        ru = "Варвары"
    }
    {
        en = "Barbarian"
        ru = "Варвар"
    }
    {
        en = "Nomads"
        ru = "Кочевники"
    }
    {
        en = "Nomad"
        ru = "Кочевник"
    }
    {
        en = "Orcs"
        ru = "Орки"
    }
    {
        en = "Orc"
        ru = "Орк"
    }
    {
        en = "Goblins"
        ru = "Гоблины"
    }
    {
        en = "Goblin"
        ru = "Гоблин"
    }
    {
        en = "Ancient Dead"
        ru = "Древние мертвецы"
    }
    {
        en = "Undead"
        ru = "Нежить"
    }
    {
        en = "Barrowkin"
        ru = "Курганники"
    }
    {
        en = "Beasts"
        ru = "Звери"
    }
    {
        en = "Beast"
        ru = "Зверь"
    }
    // FILE: mod_reforged/config/globals.nut
    // en = "Debug"
    // FILE: mod_reforged/config/math/math.nut
    // en = "true"
    // en = "false"
    // FILE: mod_reforged/config/msu_excluded_injuries.nut
    // en = "Face"
    // FILE: mod_reforged/config/perk_defs.nut
    {
        en = "Locked because this character has already spent a perk point"
        ru = "Недоступно, потому что этот персонаж уже потратил очко навыков"
    }
    {
        en = "Locked because this character does not have access to at least 2 weapon perk groups"
        ru = "Недоступно, потому что у этого персонажа нет как минимум 2 групп оружейных навыков"
    }
    {
        en = "Locked until this character has unlocked at least 1 weapon perk"
        ru = "Недоступно до тех пор, пока у персонажа не будет хотя бы 1 оружейного навыка"
    }
    {
        en = "Locked because this character already has another Swordmaster perk"
        ru = "Недоступно, потому что у этого персонажа уже есть другой навык из группы 'Мастер меча'"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Locked because this character has the " + ::Reforged.NestedTooltips.getNestedPerkName(poison) + " perk")
        mode = "pattern"
        en = "Locked because this character has the <perk:tag> perk"
        ru = "Недоступно, потому что у этого персонажа есть навык <perk>"
    }
    // FILE: mod_reforged/config/text/text.nut
    {
        en = "zero"
        ru = "ноль"
    }
    {
        en = "negative "
        ru = "минус "
    }
    {
        en = "one"
        ru = "один"
        fd = "дня"
    }
    {
        en = "two"
        ru = "два"
        fd = "дня"
    }
    {
        en = "three"
        ru = "три"
        fd = "дня"
    }
    {
        en = "four"
        ru = "четыре"
        fd = "дня"
    }
    {
        en = "five"
        ru = "пять"
        fd = "дней"
    }
    {
        en = "six"
        ru = "шесть"
        fd = "дней"
    }
    {
        en = "seven"
        ru = "семь"
        fd = "дней"
    }
    {
        en = "eight"
        ru = "восемь"
        fd = "дней"
    }
    {
        en = "nine"
        ru = "девять"
        fd = "дней"
    }
    {
        en = "ten"
        ru = "десять"
        fd = "дней"
    }
    {
        en = "eleven"
        ru = "одиннадцать"
    }
    {
        en = "twelve"
        ru = "двенадцать"
    }
    {
        en = "thirteen"
        ru = "тринадцать"
    }
    {
        en = "fourteen"
        ru = "четырнадцать"
    }
    {
        en = "fifteen"
        ru = "пятнадцать"
    }
    {
        en = "sixteen"
        ru = "шестнадцать"
    }
    {
        en = "seventeen"
        ru = "семнадцать"
    }
    {
        en = "eighteen"
        ru = "восемнадцать"
    }
    {
        en = "nineteen"
        ru = "девятнадцать"
    }
    {
        en = "twenty"
        ru = "двадцать"
    }
    {
        en = "thirty"
        ru = "тридцать"
    }
    {
        en = "forty"
        ru = "сорок"
    }
    {
        en = "fifty"
        ru = "пятьдесят"
    }
    {
        en = "sixty"
        ru = "шестьдесят"
    }
    {
        en = "seventy"
        ru = "семьдесят"
    }
    {
        en = "eighty"
        ru = "восемьдесят"
    }
    {
        en = "ninety"
        ru = "девяносто"
    }
    // en = "<units[_n/100]> hundred"
    {
        en = " and "
        ru = " и "
    }
    // en = "<getPart(n/1000000)> million"
    // en = " "
    // en = "<getPart(n/1000)> thousand"
    {
        en = "1 day and "
        ru = "1 день и "
    }
    // en = "<days> days and "
    // en = "<hours> hours"
    {
        en = "a day"
        ru = "день"
    }
    {
        // return daysAndHalf + " days";
        plural = "d"
        en = "<d:int> days"
        n1 = "<d> день"
        n2 = "<d> дня"
        n5 = "<d> дней"
    }
    {
        // return this.getNumberAsText(daysAndHalf.tointeger()) + " and a half days";
        mode = "pattern"
        en = "<n:str> and a half days"
        ru = "<n:t> с половиной <n:fd>"
    }
    {
        en = "a long while"
        ru = "очень долго"
    }
    {
        en = "another week or so"
        ru = "около недели"
    }
    {
        en = "several more days"
        ru = "ещё несколько дней"
    }
    {
        en = "a couple more days"
        ru = "ещё пару дней"
    }
    {
        en = "another day or so"
        ru = "около дня"
    }
    {
        en = "less than a day"
        ru = "менее дня"
    }
    {
        en = "a long time ago"
        ru = "очень давно"
    }
    {
        en = "a week or so ago"
        ru = "около недели назад"
    }
    {
        en = "several days ago"
        ru = "несколько дней назад"
    }
    {
        en = "a couple days ago"
        ru = "пару дней назад"
    }
    {
        en = "yesterday"
        ru = "вчера"
    }
    {
        en = "today"
        ru = "сегодня"
    }
    // FILE: mod_reforged/dynamic_spawns/parties/bandit_parties.nut
    // en = "UnitBlock.RF.BanditBalanced"
    // en = "UnitBlock.RF.BanditFast"
    // en = "UnitBlock.RF.BanditTough"
    // en = "UnitBlock.RF.BanditRanged"
    // en = "UnitBlock.RF.BanditDog"
    // en = "UnitBlock.RF.BanditElite"
    // en = "UnitBlock.RF.BanditBoss"
    // en = "Unit.RF.BanditThug"
    // en = "Unit.RF.RF_BanditThugTough"
    // en = "Unit.RF.RF_BanditBaron"
    // en = "UnitBlock.RF.BanditDisguisedDirewolf"
    // FILE: mod_reforged/dynamic_spawns/parties/barbarian_parties.nut
    // en = "UnitBlock.RF.BarbarianFrontline"
    // en = "UnitBlock.RF.BarbarianSupport"
    // en = "UnitBlock.RF.BarbarianDog"
    // en = "UnitBlock.RF.BarbarianBeastmaster"
    // en = "Unit.RF.BarbarianThrall"
    // en = "UnitBlock.RF.BarbarianHunterFrontline"
    // en = "Unit.RF.BarbarianChosen"
    // en = "UnitBlock.RF.BarbarianUnhold"
    // en = "UnitBlock.RF.BarbarianUnholdFrost"
    // FILE: mod_reforged/dynamic_spawns/parties/beast_parties.nut
    // en = "Direwolves"
    // en = "UnitBlock.RF.Direwolf"
    // en = "Unit.RF.Direwolf"
    // en = "Unit.RF.DirewolfHIGH"
    // en = "Ghouls"
    // en = "UnitBlock.RF.Ghoul"
    // en = "Unit.RF.GhoulLOW"
    // en = "Unit.RF.Ghoul"
    // en = "Unit.RF.GhoulHIGH"
    // en = "UnitBlock.RF.Lindwurm"
    // en = "UnitBlock.RF.Unhold"
    // en = "UnitBlock.RF.UnholdFrost"
    // en = "UnitBlock.RF.UnholdBog"
    // en = "Spiders"
    // en = "UnitBlock.RF.Spider"
    // en = "Alps"
    // en = "UnitBlock.RF.Alp"
    // en = "Animals"
    // en = "UnitBlock.RF.Hollenhund"
    // en = "Schrats"
    // en = "UnitBlock.RF.Schrat"
    // en = "UnitBlock.RF.Hexe"
    // en = "Bandits"
    // en = "UnitBlock.RF.DirewolfBodyguard"
    // en = "UnitBlock.RF.SpiderBodyguard"
    // en = "Unholds"
    // en = "Hexen"
    // en = "Hyenas"
    // en = "UnitBlock.RF.Hyena"
    // en = "Serpents"
    // en = "UnitBlock.RF.Serpent"
    // en = "UnitBlock.RF.SandGolem"
    // en = "Unit.RF.SandGolemHIGH"
    // en = "Unit.RF.SandGolemMEDIUM"
    // FILE: mod_reforged/dynamic_spawns/parties/draugr_parties.nut
    // en = "Unit.RF.RF_DraugrHuskarl"
    // en = "UnitBlock.RF.DraugrStandard"
    // en = "UnitBlock.RF.DraugrShaman"
    // en = "Unit.RF.RF_DraugrThrall"
    // en = "Unit.RF.RF_DraugrWarrior"
    // en = "Unit.RF.RF_DraugrHero"
    // en = "Unit.RF.RF_DraugrHeroChampion"
    // en = "UnitBlock.RF.DraugrBodyguard"
    // FILE: mod_reforged/dynamic_spawns/parties/goblin_parties.nut
    // en = "UnitBlock.RF.GoblinFrontline"
    // en = "UnitBlock.RF.GoblinRanged"
    // en = "UnitBlock.RF.GoblinFlank"
    // en = "UnitBlock.RF.GoblinBoss"
    // en = "UnitBlock.RF.GoblinSupport"
    // FILE: mod_reforged/dynamic_spawns/parties/greenskin_parties.nut
    // en = "UnitBlock.RF.OrcYoung"
    // en = "UnitBlock.RF.OrcBerserker"
    // en = "UnitBlock.RF.OrcWarrior"
    // en = "UnitBlock.RF.OrcBoss"
    // FILE: mod_reforged/dynamic_spawns/parties/human_parties.nut
    // en = "Cultists"
    // en = "UnitBlock.RF.CultistAmbush"
    // en = "Peasants"
    // en = "UnitBlock.RF.Peasant"
    // en = "UnitBlock.RF.PeasantArmed"
    // en = "UnitBlock.RF.SouthernPeasant"
    // en = "UnitBlock.RF.BountyHunter"
    // en = "UnitBlock.RF.BountyHunterRanged"
    // en = "UnitBlock.RF.Wardog"
    // en = "Mercenaries"
    // en = "UnitBlock.RF.MercenaryFrontline"
    // en = "UnitBlock.RF.MercenaryRanged"
    // en = "UnitBlock.RF.MercenaryElite"
    // en = "Militia"
    // en = "UnitBlock.RF.MilitiaFrontline"
    // en = "UnitBlock.RF.MilitiaRanged"
    // en = "UnitBlock.RF.MilitiaCaptain"
    // en = "Caravan"
    // en = "Unit.RF.CaravanDonkey"
    // en = "UnitBlock.RF.CaravanDonkey"
    // en = "UnitBlock.RF.CaravanHand"
    // en = "UnitBlock.RF.CaravanGuard"
    // FILE: mod_reforged/dynamic_spawns/parties/noble_parties.nut
    // en = "Noble"
    // en = "UnitBlock.RF.NobleFrontline"
    // en = "UnitBlock.RF.NobleBackline"
    // en = "UnitBlock.RF.NobleRanged"
    // en = "UnitBlock.RF.NobleElite"
    // en = "UnitBlock.RF.NobleSupport"
    // en = "UnitBlock.RF.NobleOfficer"
    // en = "UnitBlock.RF.NobleLeader"
    // en = "UnitBlock.RF.NobleFlank"
    // en = "Unit.RF.NobleCaravanDonkey"
    // en = "UnitBlock.RF.NobleDonkey"
    // FILE: mod_reforged/dynamic_spawns/parties/nomad_parties.nut
    // en = "UnitBlock.RF.NomadFrontline"
    // en = "UnitBlock.RF.NomadRanged"
    // en = "UnitBlock.RF.NomadLeader"
    // en = "UnitBlock.RF.NomadElite"
    // en = "Unit.RF.NomadArcher"
    // FILE: mod_reforged/dynamic_spawns/parties/scourge_parties.nut
    // en = "Skeletons"
    // en = "UnitBlock.RF.SkeletonFrontline"
    // en = "UnitBlock.RF.SkeletonBackline"
    // en = "UnitBlock.RF.SkeletonElite"
    // en = "UnitBlock.RF.SkeletonSupport"
    // en = "UnitBlock.RF.SkeletonDecanus"
    // en = "UnitBlock.RF.SkeletonCenturion"
    // en = "UnitBlock.RF.SkeletonLegatus"
    // en = "UnitBlock.RF.Vampire"
    // en = "Zombies"
    // en = "UnitBlock.RF.ZombieFrontline"
    // en = "UnitBlock.RF.NecromancerUpgrade"
    // en = "UnitBlock.RF.GhoulMedium"
    // en = "UnitBlock.RF.Ghost"
    // en = "UnitBlock.RF.Banshee"
    // FILE: mod_reforged/dynamic_spawns/parties/southern_parties.nut
    {
        en = "Southern"
        ru = "Южный предмет"
    }
    // en = "UnitBlock.RF.SouthernFrontline"
    // en = "UnitBlock.RF.SouthernBackline"
    // en = "UnitBlock.RF.SouthernRanged"
    // en = "UnitBlock.RF.Assassin"
    // en = "UnitBlock.RF.Officer"
    // en = "UnitBlock.RF.Siege"
    // en = "UnitBlock.RF.Slave"
    // en = "Unit.RF.SouthernDonkey"
    // en = "UnitBlock.RF.SouthernCaravanDonkey"
    // en = "Slaves"
    // en = "Assassins"
    // en = "UnitBlock.RF.Engineer"
    // FILE: mod_reforged/dynamic_spawns/parties/undead_parties.nut
    // en = "Vampires"
    // en = "UnitBlock.RF.VampireOnly"
    // en = "Unit.RF.SkeletonHeavyBodyguard"
    // en = "Unit.RF.RF_SkeletonHeavyEliteBodyguard"
    // FILE: mod_reforged/dynamic_spawns/parties/zombie_parties.nut
    // en = "UnitBlock.RF.ZombieOrcYoung"
    // en = "UnitBlock.RF.ZombieOrcBerserker"
    // en = "UnitBlock.RF.ZombieOrcWarrior"
    // en = "UnitBlock.RF.ZombieOrcWarlord"
    // en = "Ghosts"
    // en = "UnitBlock.RF.GhoulLowOnly"
    // en = "Unit.RF.ZombieKnight"
    // en = "Unit.RF.RF_ZombieHero"
    // en = "Necromancer"
    // en = "UnitBlock.RF.NecromancerWithBodyguards"
    // en = "UnitBlock.RF.NecromancerWithBodyguardsOrc"
    // en = "UnitBlock.RF.NecromancerWithBodyguardsNomad"
    // en = "UnitBlock.RF.ZombieFrontlineSouthern"
    // en = "UnitBlock.RF.ZombieLight"
    // en = "UnitBlock.RF.ZombieBodyguard"
    // en = "UnitBlock.RF.ZombieBodyguardOrc"
    // en = "UnitBlock.RF.ZombieBodyguardNomad"
    // FILE: mod_reforged/dynamic_spawns/unit_blocks/bandit_blocks.nut
    // en = "Unit.RF.RF_BanditPillager"
    // en = "Unit.RF.BanditRaider"
    // en = "Unit.RF.BanditMarauder"
    // en = "Unit.RF.RF_BanditVandal"
    // en = "Unit.RF.RF_BanditOutlaw"
    // en = "Unit.RF.RF_BanditHighwayman"
    // en = "Unit.RF.RF_BanditPillagerTough"
    // en = "Unit.RF.RF_BanditRaiderTough"
    // en = "Unit.RF.RF_BanditMarauderTough"
    // en = "Unit.RF.BanditMarksmanLOW"
    // en = "Unit.RF.BanditMarksman"
    // en = "Unit.RF.RF_BanditSharpshooter"
    // en = "Unit.RF.Wardog"
    // en = "Unit.RF.ArmoredWardog"
    // en = "Unit.RF.MasterArcher"
    // en = "Unit.RF.HedgeKnight"
    // en = "Unit.RF.Swordmaster"
    // en = "Unit.RF.BanditLeader"
    // en = "Unit.RF.BanditRaiderWolf"
    // FILE: mod_reforged/dynamic_spawns/unit_blocks/barbarian_blocks.nut
    // en = "Unit.RF.BarbarianMarauder"
    // en = "Unit.RF.BarbarianChampion"
    // en = "Unit.RF.BarbarianDrummer"
    // en = "Unit.RF.Warhound"
    // en = "Unit.RF.BarbarianBeastmasterU"
    // en = "Unit.RF.BarbarianBeastmasterF"
    // en = "Unit.RF.BarbarianBeastmasterUU"
    // en = "Unit.RF.BarbarianBeastmasterFF"
    // en = "Unit.RF.BarbarianUnhold"
    // en = "Unit.RF.BarbarianUnholdFrost"
    // FILE: mod_reforged/dynamic_spawns/unit_blocks/beast_blocks.nut
    // en = "Unit.RF.Lindwurm"
    // en = "Unit.RF.Unhold"
    // en = "Unit.RF.UnholdFrost"
    // en = "Unit.RF.UnholdBog"
    // en = "Unit.RF.Spider"
    // en = "Unit.RF.Alp"
    // en = "Unit.RF.Schrat"
    // en = "Unit.RF.Hyena"
    // en = "Unit.RF.HyenaHIGH"
    // en = "Unit.RF.Serpent"
    // en = "Unit.RF.SandGolem"
    // en = "Unit.RF.Hexe"
    // en = "UnitBlock.RF.HexeNoBodyguard"
    // en = "UnitBlock.RF.HexeWithBodyguard"
    // en = "Unit.RF.HexeOneSpider"
    // en = "Unit.RF.HexeTwoSpider"
    // en = "Unit.RF.HexeOneDirewolf"
    // en = "Unit.RF.HexeTwoDirewolf"
    // en = "UnitBlock.RF.HexeNoSpider"
    // en = "UnitBlock.RF.HexeBandit"
    // en = "UnitBlock.RF.HexeBanditRanged"
    // en = "Unit.RF.SpiderBodyguard"
    // en = "Unit.RF.DirewolfBodyguard"
    // FILE: mod_reforged/dynamic_spawns/unit_blocks/draugr_blocks.nut
    // en = "Unit.RF.RF_DraugrShaman"
    // en = "Unit.RF.RF_DraugrShamanWithBodyguards"
    // en = "UnitBlock.RF.DraugrShamanWithBodyguards"
    // en = "Unit.RF.RF_DraugrThrallBodyguard"
    // en = "Unit.RF.RF_DraugrWarriorBodyguard"
    // FILE: mod_reforged/dynamic_spawns/unit_blocks/goblin_blocks.nut
    // en = "Unit.RF.GoblinSkirmisher"
    // en = "Unit.RF.GoblinAmbusher"
    // en = "Unit.RF.GoblinWolfrider"
    // en = "Unit.RF.GoblinOverseer"
    // en = "Unit.RF.GoblinShaman"
    // FILE: mod_reforged/dynamic_spawns/unit_blocks/greenskin_blocks.nut
    // en = "UnitBlock.RF.GoblinRegular"
    // FILE: mod_reforged/dynamic_spawns/unit_blocks/human_blocks.nut
    // en = "Unit.RF.Mercenary"
    // en = "Unit.RF.MercenaryRanged"
    // en = "Unit.RF.BountyHunter"
    // en = "Unit.RF.BountyHunterRanged"
    // en = "Unit.RF.Slave"
    // en = "Unit.RF.CultistAmbush"
    // en = "Unit.RF.Peasant"
    // en = "Unit.RF.SouthernPeasant"
    // en = "Unit.RF.PeasantArmed"
    // en = "Unit.RF.CaravanHand"
    // en = "Unit.RF.CaravanGuard"
    // en = "Unit.RF.Militia"
    // en = "Unit.RF.MilitiaVeteran"
    // en = "Unit.RF.MilitiaRanged"
    // en = "Unit.RF.MilitiaCaptain"
    // FILE: mod_reforged/dynamic_spawns/unit_blocks/noble_blocks.nut
    // en = "Unit.RF.Footman"
    // en = "Unit.RF.RF_FootmanHeavy"
    // en = "Unit.RF.Billman"
    // en = "Unit.RF.RF_BillmanHeavy"
    // en = "Unit.RF.Arbalester"
    // en = "Unit.RF.RF_ArbalesterHeavy"
    // en = "Unit.RF.ManAtArms"
    // en = "Unit.RF.Greatsword"
    // en = "Unit.RF.RF_Fencer"
    // en = "Unit.RF.StandardBearer"
    // en = "Unit.RF.RF_Herald"
    // en = "Unit.RF.Sergeant"
    // en = "Unit.RF.RF_Marshal"
    // en = "Unit.RF.Knight"
    // en = "Unit.RF.RF_KnightAnointed"
    // FILE: mod_reforged/dynamic_spawns/unit_blocks/nomad_blocks.nut
    // en = "Unit.RF.NomadCutthroat"
    // en = "Unit.RF.NomadOutlaw"
    // en = "Unit.RF.NomadSlinger"
    // en = "Unit.RF.NomadLeader"
    // en = "Unit.RF.Executioner"
    // en = "Unit.RF.DesertStalker"
    // en = "Unit.RF.DesertDevil"
    // FILE: mod_reforged/dynamic_spawns/unit_blocks/orc_blocks.nut
    // en = "Unit.RF.OrcYoung"
    // en = "Unit.RF.OrcWarrior"
    // en = "Unit.RF.OrcBerserker"
    // en = "Unit.RF.OrcWarlord"
    // FILE: mod_reforged/dynamic_spawns/unit_blocks/scourge_blocks.nut
    // en = "UnitBlock.RF.ScourgeSupport"
    // en = "Unit.RF.SkeletonPriestPH"
    // en = "Unit.RF.SkeletonPriestHH"
    // en = "Unit.RF.NecromancerWithBodyguards"
    // en = "UnitBlock.RF.ScourgeSupportOrc"
    // en = "Unit.RF.NecromancerWithBodyguardsOrc"
    // FILE: mod_reforged/dynamic_spawns/unit_blocks/southern_blocks.nut
    // en = "Unit.RF.Conscript"
    // en = "Unit.RF.Conscript_Polearm"
    // en = "Unit.RF.Assassin"
    // en = "Unit.RF.Officer"
    // en = "Unit.RF.Gunner"
    // en = "Unit.RF.Mortar"
    // en = "Unit.RF.Engineer"
    // FILE: mod_reforged/dynamic_spawns/unit_blocks/undead_blocks.nut
    // en = "Unit.RF.SkeletonLight"
    // en = "Unit.RF.SkeletonMedium"
    // en = "Unit.RF.RF_SkeletonMediumElite"
    // en = "Unit.RF.SkeletonMediumPolearm"
    // en = "Unit.RF.RF_SkeletonMediumElitePolearm"
    // en = "Unit.RF.SkeletonHeavy"
    // en = "Unit.RF.RF_SkeletonHeavyElite"
    // en = "Unit.RF.SkeletonPriestP"
    // en = "Unit.RF.SkeletonPriestPP"
    // en = "Unit.RF.Vampire"
    // en = "Unit.RF.RF_VampireLord"
    // en = "Unit.RF.RF_SkeletonDecanus"
    // en = "Unit.RF.RF_SkeletonCenturion"
    // en = "Unit.RF.RF_SkeletonLegatus"
    // FILE: mod_reforged/dynamic_spawns/unit_blocks/zombie_blocks.nut
    // en = "Unit.RF.Zombie"
    // en = "Unit.RF.ZombieYeoman"
    // en = "Unit.RF.ZombieNomad"
    // en = "UnitBlock.RF.ZombieElite"
    // en = "UnitBlock.RF.ZombieSouthern"
    // en = "Unit.RF.RF_ZombieOrcYoung"
    // en = "Unit.RF.RF_ZombieOrcBerserker"
    // en = "Unit.RF.RF_ZombieOrcWarrior"
    // en = "Unit.RF.RF_ZombieOrcWarlord"
    // en = "UnitBlock.RF.Necromancer"
    // en = "Unit.RF.Necromancer"
    // en = "Unit.RF.NecromancerWithBodyguardsNomad"
    // en = "Unit.RF.ZombieBodyguard"
    // en = "Unit.RF.ZombieYeomanBodyguard"
    // en = "Unit.RF.ZombieKnightBodyguard"
    // en = "Unit.RF.RF_ZombieHeroBodyguard"
    // en = "Unit.RF.ZombieNomadBodyguard"
    // en = "Unit.RF.RF_ZombieOrcYoungBodyguard"
    // en = "Unit.RF.RF_ZombieOrcWarriorBodyguard"
    // en = "Unit.RF.Ghost"
    // en = "Unit.RF.RF_Hollenhund"
    // en = "Unit.RF.RF_Banshee"
    // FILE: mod_reforged/dynamic_spawns/units/bandit_units.nut
    // en = "Wardog"
    // FILE: mod_reforged/dynamic_spawns/units/barbarian_units.nut
    // en = "Warhound"
    // FILE: mod_reforged/dynamic_spawns/units/beast_units.nut
    // en = "Direwolf"
    // en = "DirewolfHIGH"
    // en = "GhoulLOW"
    // en = "Ghoul"
    // en = "GhoulHIGH"
    // en = "Unit.RF.Kraken"
    // en = "Kraken"
    // en = "Hyena"
    // en = "HyenaHIGH"
    // en = "Hexe"
    // FILE: mod_reforged/dynamic_spawns/units/draugr_units.nut
    // en = "Unit.RF.RF_DraugrHuskarlBodyguard"
    // FILE: mod_reforged/dynamic_spawns/units/human_units.nut
    // en = "Peasant"
    // en = "Unit.RF.NorthernSlave"
    // en = "Mercenary"
    // en = "Swordmaster"
    // FILE: mod_reforged/dynamic_spawns/units/noble_units.nut
    // en = "Footman"
    // en = "Billman"
    {
        en = "Arbalester"
        ru = "Тяжёлый арбалетчик"
    }
    // en = "Sergeant"
    // en = "Knight"
    // en = "Unit.RF.RF_Squire"
    // en = "Unit.RF.RF_HeraldsBodyguard"
    // FILE: mod_reforged/dynamic_spawns/units/nomad_units.nut
    // en = "Executioner"
    // FILE: mod_reforged/dynamic_spawns/units/southern_units.nut
    // en = "Conscript"
    // en = "Officer"
    // en = "Gunner"
    // en = "Engineer"
    // en = "Mortar"
    // en = "Assassin"
    // en = "Slave"
    // FILE: mod_reforged/dynamic_spawns/units/undead_units.nut
    // en = "Unit.RF.SkeletonPriest"
    // FILE: mod_reforged/dynamic_spawns/units/zombie_units.nut
    // en = "Zombie"
    // FILE: mod_reforged/hitchance_overlay.nut
    {
        en = "Overlay"
        ru = "На поле"
    }
    {
        en = "Labels next to opponents."
        ru = "Метки рядом с противниками."
    }
    {
        en = "Overlay + Tooltip"
        ru = "На поле и в подсказке"
    }
    {
        en = "Labels next to opponents and a list in the tile tooltip during movement preview."
        ru = "Метки рядом с противниками и список в подсказке клетки при предпросмотре перемещения."
    }
    {
        en = "Tooltip"
        ru = "В подсказке"
    }
    {
        en = "A list in the tile tooltip during movement preview."
        ru = "Список в подсказке клетки при предпросмотре перемещения."
    }
    {
        en = "Off"
        ru = "Выключено"
    }
    {
        en = "No hit chances are shown."
        ru = "Шансы попадания не показываются."
    }
    // en = "Move"
    // en = "Skill"
    // en = "Hover"
    // en = "<_subject.Entity.getID()>|<_subject.Tile.Coords.X>,<_subject.Tile.Coords.Y>|<_subject.Mode>|"
    // en = "<_subject.Entity.getID()>|<_subject.Tile.Coords.X>,<_subject.Tile.Coords.Y>|<_subject.Mode>|<_subject.Skill.getID()>"
    // en = "<_camera.X>,<_camera.Y>,<_camera.Zoom>,<_camera.Level>,<_camera.UIScale>,<_camera.ShowOverlayStats + >"
    // en = "right"
    // en = "above"
    // en = "left"
    // en = "center"
    // en = "at the tile he is about to move to"
    {  // noqa: unmatched
        // case this.__SubjectMode.Skill: where = "at his current tile using " + snapshot.SkillName; break;
        mode = "pattern"
        en = "Predicted chances for <who:str> at his current tile using <skill:str>."
        ru = "Прогноз шансов: <who>, на своей клетке, умение '<skill:t?>'."
    }
    // en = "at his current tile using <snapshot.SkillName>"
    // en = "at his current tile"
    {  // noqa: unmatched
        // { id = 2, type = "description", text = format("Predicted chances for %s %s.", subjectName, where) }
        mode = "pattern"
        en = "Predicted chances for <who:str> at the tile he is about to move to."
        ru = "Прогноз шансов: <who>, после перехода на выбранную клетку."
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "Predicted chances for <who:str> at his current tile."
        ru = "Прогноз шансов: <who>, на своей клетке."
    }
    // en = "Predicted chances for <subjectName> <where>."
    // en = "an attack"
    {
        // text = ::Reforged.Mod.Tooltips.parseString(format("%s to hit with %s", ::MSU.Text.colorPositive(entry.ToHit + "%"), skillLink(entry.ToHitSkill, subject)))
        mode = "pattern"
        en = "<v:val_tag> to hit with <skill:tag>"
        ru = "<v> шанс попасть умением <skill>"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "<v:val_tag> to hit with an attack"
        ru = "<v> шанс попасть атакой"
    }
    {  // noqa: unmatched
        // text = ::Reforged.Mod.Tooltips.parseString(format("%s to be hit by %s%s", ::MSU.Text.colorNegative(entry.ToBeHit + "%"), skillLink(entry.ToBeHitSkill, enemy), this.getNextTurnSuffix(enemy)))
        mode = "pattern"
        en = "<v:val_tag> to be hit by <skill:tag>"
        ru = "<v> шанс попасть под <skill>"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "<v:val_tag> to be hit by an attack"
        ru = "<v> шанс попасть под атаку"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "<v:val_tag> to be hit by <skill:tag> (next turn)"
        ru = "<v> шанс попасть под <skill> (в следующий ход)"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "<v:val_tag> to be hit by an attack (next turn)"
        ru = "<v> шанс попасть под атаку (в следующий ход)"
    }
    // en = "<::MSU.Text.colorNegative(entry.ToBeHit + %)> to be hit by <skillLink(entry.ToBeHitSkill, enemy)><this.getNextTurnSuffix(enemy)>"
    {
        // text = ::Reforged.Mod.Tooltips.parseString(format("[Attacks on movement|Concept.ZoneOfControl] when %s leaves his tile: %s to hit with %s", subjectName, ::MSU.Text.colorNegative(entry.LeaveAttack.Hitchance + "%"), skillLink(entry.LeaveAttack.Skill, enemy)))
        mode = "pattern"
        en = "[Attacks on movement|Concept.ZoneOfControl] when <who:str> leaves his tile: <v:val_tag> to hit with <skill:tag>"
        ru = "[Атака при перемещении|Concept.ZoneOfControl], если <who> покинет свою клетку: <v> шанс попасть умением <skill>"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "[Attacks on movement|Concept.ZoneOfControl] when <who:str> leaves his tile: <v:val_tag> to hit with an attack"
        ru = "[Атака при перемещении|Concept.ZoneOfControl], если <who> покинет свою клетку: <v> шанс попасть атакой"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(format("Attacks on arrival at the previewed tile: %s to hit with %s", ::MSU.Text.colorNegative(entry.ArriveAttack.Hitchance + "%"), skillLink(entry.ArriveAttack.Skill, enemy)))
        mode = "pattern"
        en = "Attacks on arrival at the previewed tile: <v:val_tag> to hit with <skill:tag>"
        ru = "Атака по прибытии на выбранную клетку: <v> шанс попасть умением <skill>"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "Attacks on arrival at the previewed tile: <v:val_tag> to hit with an attack"
        ru = "Атака по прибытии на выбранную клетку: <v> шанс попасть атакой"
    }
    // en = " (next turn)"
    // FILE: mod_reforged/hooks/ambitions/ambition.nut
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorizeValue(this.getRenownOnSuccess(), {AddSign = true}) + " [Renown|Concept.BusinessReputation]")
        mode = "pattern"
        en = "<v:val_tag> [Renown|Concept.BusinessReputation]"
        ru = "<v> к [известности|Concept.BusinessReputation]"
    }
    // FILE: mod_reforged/hooks/config/character.nut
    {
        en = "Spent"
        ru = "Вымотанный"
    }
    {
        en = "Slowing Down"
        ru = "Замедленный"
    }
    {
        en = "Measured"
        ru = "Размеренный"
    }
    {
        en = "Primed"
        ru = "Заряженный"
    }
    // FILE: mod_reforged/hooks/config/character_heads.nut
    // en = "grey"
    // en = "black"
    // FILE: mod_reforged/hooks/config/character_names.nut
    {
        en = "Sybilla"
        ru = "Сибилла"
    }
    {
        en = "Elsbeth"
        ru = "Эльсбет"
    }
    {
        en = "Roheline"
        ru = "Рохелина"
    }
    {
        en = "Velda"
        ru = "Вельда"
    }
    {
        en = "Gertrun"
        ru = "Гертрун"
    }
    {
        en = "Brida"
        ru = "Брида"
    }
    {
        en = "Marga"
        ru = "Марга"
    }
    {
        en = "Elswin"
        ru = "Эльсвин"
    }
    {
        en = "Hilda"
        ru = "Хильда"
    }
    {
        en = "Freya"
        ru = "Фрейя"
    }
    {
        en = "Mechthild"
        ru = "Мехтхильда"
    }
    {
        en = "Brunhild"
        ru = "Брунхильда"
    }
    {
        en = "Kunigunde"
        ru = "Кунигунда"
    }
    {
        en = "Ursula"
        ru = "Урсула"
    }
    {
        en = "Margarethe"
        ru = "Маргарет"
    }
    {
        en = "Gudrun"
        ru = "Гудрун"
    }
    {
        en = "Isolde"
        ru = "Изольда"
    }
    {
        // more.push("Lady " + n);
        mode = "pattern"
        en = "Lady <n:word>"
        ru = "Леди <n:t>"
    }
    {
        // more.push("Mother " + n);
        mode = "pattern"
        en = "Mother <n:word>"
        ru = "Мать <n:t>"
    }
    {
        // more.push("Old " + n);
        mode = "pattern"
        en = "Old <n:word>"
        ru = "Старуха <n:t>"
    }
    {
        // more.push("Dame " + n )
        mode = "pattern"
        en = "Dame <n:word>"
        ru = "Дама <n:t>"
    }
    {
        en = "the Unmourned"
        ru = "Неоплаканная"
    }
    {
        en = "of the Ruined Womb"
        ru = "Разрушенного чрева"
    }
    {
        en = "the Severed"
        ru = "Отсеченная"
    }
    {
        en = "the Hollow"
        ru = "Полая"
    }
    {
        en = "the Unburied"
        ru = "Непогребенная"
    }
    {
        en = "the Widow"
        ru = "Вдова"
    }
    {
        en = "the Mourner"
        ru = "Отпевальщица"
    }
    {
        en = "the Dirgewife"
        ru = "Плакальщица"
    }
    {
        en = "the Screaming Matron"
        ru = "Вопиющая матрона"
    }
    {
        en = "the Loveless"
        ru = "Нелюбимая"
    }
    {
        en = "the Vowless"
        ru = "Безобетная"
    }
    {
        en = "the Veiled"
        ru = "Сокрытая"
    }
    {
        en = "Cynfael"
        ru = "Синфаэль"
    }
    {
        en = "Duradel"
        ru = "Дюрадель"
    }
    {
        en = "Auberon"
        ru = "Оберон"
    }
    {
        en = "Lestat"
        ru = "Лестат"
    }
    {
        en = "Ichabod"
        ru = "Икабод"
    }
    {
        en = "Mortas"
        ru = "Мортас"
    }
    {
        en = "Draven"
        ru = "Дрейвен"
    }
    {
        en = "Dregan"
        ru = "Дреган"
    }
    {
        en = "Zadimus"
        ru = "Задимус"
    }
    {
        en = "Malachi"
        ru = "Малахия"
    }
    {
        en = "Davorin"
        ru = "Даворин"
    }
    {
        en = "Raphael"
        ru = "Рафаэль"
    }
    {
        en = "Melchior"
        ru = "Мельхиор"
    }
    {
        en = "Vladimir"
        ru = "Владимир"
    }
    {
        en = "Zaros"
        ru = "Зарос"
    }
    {
        en = "Orpheus"
        ru = "Орфей"
    }
    {
        en = "the Impaler"
        ru = "Пронзатель"
    }
    {
        en = "the Immortal"
        ru = "Бессмертный"
    }
    {
        en = "the Everliving"
        ru = "Вечный"
    }
    {
        en = "the Bloodletter"
        ru = "Кровопускатель"
    }
    {
        en = "the Deathless"
        ru = "Бессмертный"
    }
    {
        en = "the Crimson"
        ru = "Багровый"
    }
    {
        en = "the Scourge"
        ru = "Истязатель"
    }
    {
        en = "the Nightmare"
        ru = "Кошмар"
    }
    {
        en = "the Terror"
        ru = "Кошмар"
    }
    {
        en = "the Devil"
        ru = "Нечестивый"
    }
    {
        en = "the Fiend"
        ru = "Изверг"
    }
    {
        en = "the Demon"
        ru = "Злой дух"
    }
    {
        en = "the Sadist"
        ru = "Садист"
    }
    {
        en = "the Vicious"
        ru = "Порочный"
    }
    {
        en = "the Returned"
        ru = "Вернувшийся"
    }
    {
        en = "the Restorator"
        ru = "Воскресший"
    }
    {
        en = "the Ancient"
        ru = "Древний"
    }
    {
        en = "the Destroyer"
        ru = "Разрушитель"
    }
    {
        en = "the Herald"
        ru = "Провозвестник"
    }
    {
        en = "the Unearthed"
        ru = "Откопанный"
    }
    {
        en = "the Honored"
        ru = "Прославленный"
    }
    {
        en = "the Defender"
        ru = "Заступник"
    }
    {
        en = "the Glorious"
        ru = "Прославленный"
    }
    {
        en = "the Favored"
        ru = "Избранный"
    }
    {
        en = "the Bull of %factionname%"
        ru = "Бык дома %factionname%"
    }
    {
        en = "the Shield of %factionname%"
        ru = "Щит дома %factionname%"
    }
    {
        en = "the Sword of %factionname%"
        ru = "Меч дома %factionname%"
    }
    {
        en = "the Hammer of %factionname% "
        ru = "Молот дома %factionname%"
    }
    {
        en = "the Hero of %factionname% "
        ru = "Герой дома %factionname%"
    }
    {
        en = "the Butcher"
        ru = "Мясник"
    }
    {
        en = "the Ox"
        ru = "Вол"
    }
    {
        en = "the Bear"
        ru = "Медведь"
    }
    {
        en = "the Proud"
        ru = "Гордый"
    }
    {
        en = "the Hero"
        ru = "Герой"
    }
    {
        en = "the Brave"
        ru = "Храбрый"
    }
    {
        en = "Steelwielder"
        ru = "Сталеносец"
    }
    {
        en = "Orcslayer"
        ru = "Оркобой"
    }
    {
        en = "the Greenskins' Bane"
        ru = "Бич зеленокожих"
    }
    {
        en = "the Crusader"
        ru = "Крестоносец"
    }
    {
        en = "the Indestructable"
        ru = "Несокрушимый"
    }
    {
        en = "the Bitter Blade"
        ru = "Жгучий клинок"
    }
    {
        en = "Bittersteel"
        ru = "Горечь стали"
    }
    {
        en = "the Lion"
        ru = "Лев"
    }
    {
        en = "the Courageous"
        ru = "Отважный"
    }
    {
        en = "Brightblade"
        ru = "Сияющее лезвие"
    }
    {
        en = "the Gallant"
        ru = "Галантный"
    }
    {
        en = "the Oathkeeper"
        ru = "Хранитель клятвы"
    }
    {
        en = "the Undefeated"
        ru = "Непобедимый"
    }
    {
        en = "Ironborn"
        ru = "Железнорождённый"
    }
    {
        en = "the Wolf"
        ru = "Волк"
    }
    {
        en = "the Quick"
        ru = "Быстрый"
    }
    {
        en = "Quickblade"
        ru = "Скорорез"
    }
    {
        en = "the Thorn"
        ru = "Шип"
    }
    {
        en = "the Heartpiercer"
        ru = "Сердцеед"
    }
    {
        en = "the Skewer"
        ru = "Шампур"
    }
    {
        en = "Longblade"
        ru = "Длинный меч"
    }
    {
        en = "the Falcon"
        ru = "Сокол"
    }
    {
        en = "the Hawk"
        ru = "Ястреб"
    }
    {
        en = "the Eagle"
        ru = "Орёл"
    }
    {
        en = "the Blade of %factionname% "
        ru = "Клинок дома %factionname%"
    }
    {
        en = "the Singing Blade"
        ru = "Поющий клинок"
    }
    {
        en = "the Greenskin's Bane"
        ru = "Бич зеленокожих"
    }
    {
        en = "the Whirlwind"
        ru = "Вихрь"
    }
    {
        en = "the Tempest"
        ru = "Буря"
    }
    {
        en = "Coldsteel"
        ru = "Холодная сталь"
    }
    {
        en = "Skarn"
        ru = "Скарн"
    }
    {
        en = "Hrod"
        ru = "Хрод"
    }
    {
        en = "Varr"
        ru = "Варр"
    }
    {
        en = "Keld"
        ru = "Кельд"
    }
    {
        en = "Rask"
        ru = "Раск"
    }
    {
        en = "Uld"
        ru = "Ульд"
    }
    {
        en = "Threg"
        ru = "Трег"
    }
    {
        en = "Morn"
        ru = "Морн"
    }
    {
        en = "Grith"
        ru = "Грит"
    }
    {
        en = "Jarnh"
        ru = "Ярнх"
    }
    {
        en = "Valk"
        ru = "Вальк"
    }
    {
        en = "Husk"
        ru = "Хуск"
    }
    {
        en = "Dreng"
        ru = "Дренг"
    }
    {
        en = "Orm"
        ru = "Орм"
    }
    {
        en = "Ruun"
        ru = "Руун"
    }
    {
        en = "Kael"
        ru = "Каэль"
    }
    {
        en = "Fjor"
        ru = "Фьор"
    }
    {
        en = "Stenn"
        ru = "Стенн"
    }
    {
        en = "Yr"
        ru = "Ир"
    }
    {
        en = "Kroth"
        ru = "Кроф"
    }
    {
        en = "Hrimr"
        ru = "Хримр"
    }
    {
        en = "Bal"
        ru = "Бал"
    }
    {
        en = "Skeldr"
        ru = "Скельдр"
    }
    {
        en = "Vor"
        ru = "Форр"
    }
    {
        en = "Dagrun"
        ru = "Дагрун"
    }
    {
        en = "Karn"
        ru = "Карн"
    }
    {
        en = "Ulth"
        ru = "Ульт"
    }
    {
        en = "Reth"
        ru = "Рет"
    }
    {
        en = "Brann"
        ru = "Бранн"
    }
    {
        en = "Gol"
        ru = "Гол"
    }
    {
        en = "the Barrowbound"
        ru = "Курганник"
    }
    {
        en = "the Unburned"
        ru = "Несожженный"
    }
    {
        en = "the Hill Watcher"
        ru = "Холмовой"
    }
    {
        en = "the Stone Sworn"
        ru = "Связанный клятвой с камнем"
    }
    {
        en = "the Last of His Kin"
        ru = "Последний из рода"
    }
    {
        en = "the Cold Eyed"
        ru = "Хладноглазый"
    }
    {
        en = "the Cairn King"
        ru = "Курганный король"
    }
    {
        en = "the Silent Champion"
        ru = "Безмолвный чемпион"
    }
    {
        en = "the Frostbound"
        ru = "Скованный морозом"
    }
    {
        en = "the Frost Held"
        ru = "Замёрзший"
    }
    {
        en = "the Tomb Lord"
        ru = "Повелитель гробниц"
    }
    {
        en = "the Ever Waking"
        ru = "Пробуждённый"
    }
    {
        en = "the Barrow Lord"
        ru = "Курганный владыка"
    }
    {
        en = "the Bone Crowned"
        ru = "Костяная корона"
    }
    {
        en = "the Sleepless"
        ru = "Бессонный"
    }
    {
        en = "the Grave Kept"
        ru = "Хранимый могилой"
    }
    {
        en = "the Kinbound"
        ru = "Связанный родством"
    }
    {
        en = "the Remembered"
        ru = "Памятный"
    }
    {
        en = "the Unresting"
        ru = "Неутомимый"
    }
    {
        en = "the Stone Blooded"
        ru = "Каменнокровный"
    }
    {
        en = "Agnar"
        ru = "Агнар"
    }
    {
        en = "Alard"
        ru = "Алард"
    }
    {
        en = "Alaric"
        ru = "Аларик"
    }
    {
        en = "Albert"
        ru = "Альберт"
    }
    {
        en = "Albterus"
        ru = "Альбтерус"
    }
    {
        en = "Aldwin"
        ru = "Олдвин"
    }
    {
        en = "Ansgar"
        ru = "Ансгар"
    }
    {
        en = "Badulf"
        ru = "Бадульф"
    }
    {
        en = "Baldarich"
        ru = "Бальдарих"
    }
    {
        en = "Baldo"
        ru = "Бальдо"
    }
    {
        en = "Baldovin"
        ru = "Балдовин"
    }
    {
        en = "Baldwin"
        ru = "Болдуин"
    }
    {
        en = "Baranor"
        ru = "Баранор"
    }
    {
        en = "Bertilo"
        ru = "Бертило"
    }
    {
        en = "Bjorn"
        ru = "Бьорн"
    }
    {
        en = "Brando"
        ru = "Брандо"
    }
    {
        en = "Burchard"
        ru = "Бурхард"
    }
    {
        en = "Carolus"
        ru = "Каролус"
    }
    {
        en = "Cenric"
        ru = "Сенрик"
    }
    {
        en = "Conrad"
        ru = "Конрад"
    }
    {
        en = "Dagfinn"
        ru = "Дагфинн"
    }
    {
        en = "Dunstan"
        ru = "Дунстан"
    }
    {
        en = "Eckhart"
        ru = "Экхарт"
    }
    {
        en = "Edgar"
        ru = "Эдгар"
    }
    {
        en = "Egino"
        ru = "Эджино"
    }
    {
        en = "Elof"
        ru = "Элоф"
    }
    {
        en = "Emelrich"
        ru = "Эмельрих"
    }
    {
        en = "Eswig"
        ru = "Эсвиг"
    }
    {
        en = "Faramund"
        ru = "Фарамунд"
    }
    {
        en = "Farvald"
        ru = "Фарвальд"
    }
    {
        en = "Filibert"
        ru = "Филиберт"
    }
    {
        en = "Franco"
        ru = "Франко"
    }
    {
        en = "Friduhelm"
        ru = "Фридхельм"
    }
    {
        en = "Gaufrid"
        ru = "Гофрид"
    }
    {
        en = "Gautvin"
        ru = "Гоутвин"
    }
    {
        en = "Gerbold"
        ru = "Гербольд"
    }
    {
        en = "Gilbert"
        ru = "Гилберт"
    }
    {
        en = "Giselbert"
        ru = "Гизельберт"
    }
    {
        en = "Gismund"
        ru = "Гизмунд"
    }
    {
        en = "Godric"
        ru = "Годрик"
    }
    {
        en = "Grimm"
        ru = "Гримм"
    }
    {
        en = "Hadubert"
        ru = "Хадуберт"
    }
    {
        en = "Hagano"
        ru = "Хагано"
    }
    {
        en = "Harold"
        ru = "Гарольд"
    }
    {
        en = "Hartwin"
        ru = "Хартвин"
    }
    {
        en = "Heidrich"
        ru = "Хайдрих"
    }
    {
        en = "Helmfried"
        ru = "Хельмфрид"
    }
    {
        en = "Helmo"
        ru = "Хельмо"
    }
    {
        en = "Helmut"
        ru = "Хельмут"
    }
    {
        en = "Herman"
        ru = "Герман"
    }
    {
        en = "Kuno"
        ru = "Куно"
    }
    {
        en = "Lambert"
        ru = "Ламберт"
    }
    {
        en = "Landulf"
        ru = "Ландульф"
    }
    {
        en = "Lanzo"
        ru = "Ланцо"
    }
    {
        en = "Leofric"
        ru = "Леофрик"
    }
    {
        en = "Leonard"
        ru = "Леонард"
    }
    {
        en = "Leudagar"
        ru = "Леудагар"
    }
    {
        en = "Leuthar"
        ru = "Лейтар"
    }
    {
        en = "Leutwin"
        ru = "Лютвин"
    }
    {
        en = "Manno"
        ru = "Манно"
    }
    {
        en = "Meino"
        ru = "Мейно"
    }
    {
        en = "Meinrad"
        ru = "Майнхард"
    }
    {
        en = "Milo"
        ru = "Майло"
    }
    {
        en = "Norbert"
        ru = "Норберт"
    }
    {
        en = "Odo"
        ru = "Одо"
    }
    {
        en = "Olvir"
        ru = "Ольвир"
    }
    {
        en = "Oswin"
        ru = "Освин"
    }
    {
        en = "Pipin"
        ru = "Пипин"
    }
    {
        en = "Randulf"
        ru = "Рандульф"
    }
    {
        en = "Regin"
        ru = "Регин"
    }
    {
        en = "Reinald"
        ru = "Рейнальд"
    }
    {
        en = "Reinhard"
        ru = "Рейнхард"
    }
    {
        en = "Richard"
        ru = "Ричард"
    }
    {
        en = "Roland"
        ru = "Роланд"
    }
    {
        en = "Sigimar"
        ru = "Сигимар"
    }
    {
        en = "Silvan"
        ru = "Сильван"
    }
    {
        en = "Siward"
        ru = "Сивард"
    }
    {
        en = "Svenn"
        ru = "Свенн"
    }
    {
        en = "Theo"
        ru = "Тео"
    }
    {
        en = "Theodar"
        ru = "Теодар"
    }
    {
        en = "Thiemo"
        ru = "Тьемо"
    }
    {
        en = "Valdemar"
        ru = "Вальдемар"
    }
    {
        en = "Veremund"
        ru = "Веремунд"
    }
    {
        en = "Waldo"
        ru = "Уолдо"
    }
    {
        en = "Waldomar"
        ru = "Уолдомар"
    }
    {
        en = "Walther"
        ru = "Вальтер"
    }
    {
        en = "Widald"
        ru = "Видальд"
    }
    {
        en = "Wido"
        ru = "Видо"
    }
    {
        en = "Wigand"
        ru = "Виганд"
    }
    {
        en = "Wighart"
        ru = "Вигхарт"
    }
    {
        en = "Wilfred"
        ru = "Уилфред"
    }
    {
        en = "Wolfhart"
        ru = "Вольфхарт"
    }
    {
        en = "Wulfric"
        ru = "Вулфрик"
    }
    {
        en = "the Leopard"
        ru = "Леопард"
    }
    {
        en = "the Keen"
        ru = "Колкий"
    }
    {
        en = "Bladesage"
        ru = "Мудрый клинок"
    }
    {
        en = "the Duelist"
        ru = "Дуэлянт"
    }
    {
        en = "the Iron Tempest"
        ru = "Железная буря"
    }
    {
        en = "the Dancing Steel"
        ru = "Танцующая сталь"
    }
    {
        // ::Const.Strings.KnightNames.push("Sir " + characterName);
        mode = "pattern"
        en = "Sir <n:str>"
        ru = "Сэр <n:t?>"
    }
    {
        en = "Sir"
        ru = "Сэр"
    }
    {
        en = "Lord"
        ru = "Господин"
    }
    {
        en = "The Robber Baron"
        ru = "Разбойный барон"
    }
    {
        en = "the Fencer"
        ru = "Фехтовальщик"
    }
    {
        en = "Bladedancer"
        ru = "Танцор клинка"
    }
    {
        en = "Adil"
        ru = "Адил"
    }
    {
        en = "Akil"
        ru = "Акил"
    }
    {
        en = "Akram"
        ru = "Акрам"
    }
    {
        en = "Amin"
        ru = "Амин"
    }
    {
        en = "Anwar"
        ru = "Анвар"
    }
    {
        en = "Asim"
        ru = "Азим"
    }
    {
        en = "Badr"
        ru = "Бадр"
    }
    {
        en = "Bashir"
        ru = "Башир"
    }
    {
        en = "Fahad"
        ru = "Фахад"
    }
    {
        en = "Faisal"
        ru = "Фейсал"
    }
    {
        en = "Farid"
        ru = "Фарид"
    }
    {
        en = "Ghassan"
        ru = "Гассан"
    }
    {
        en = "Habib"
        ru = "Хабиб"
    }
    {
        en = "Hadi"
        ru = "Хади"
    }
    {
        en = "Hakim"
        ru = "Хаким"
    }
    {
        en = "Harith"
        ru = "Харит"
    }
    {
        en = "Idris"
        ru = "Идрис"
    }
    {
        en = "Ihsan"
        ru = "Ихсан"
    }
    {
        en = "Imad"
        ru = "Имад"
    }
    {
        en = "Imran"
        ru = "Имран"
    }
    {
        en = "Ishaq"
        ru = "Исхак"
    }
    {
        en = "Jafar"
        ru = "Джафар"
    }
    {
        en = "Jamal"
        ru = "Джамал"
    }
    {
        en = "Jibril"
        ru = "Джибрил"
    }
    {
        en = "Karim"
        ru = "Карим"
    }
    {
        en = "Khalid"
        ru = "Халид"
    }
    {
        en = "Khalil"
        ru = "Халил"
    }
    {
        en = "Latif"
        ru = "Латиф"
    }
    {
        en = "Layth"
        ru = "Лайх"
    }
    {
        en = "Mahdi"
        ru = "Махди"
    }
    {
        en = "Mahir"
        ru = "Махир"
    }
    {
        en = "Marwan"
        ru = "Марван"
    }
    {
        en = "Munir"
        ru = "Мунир"
    }
    {
        en = "Nadir"
        ru = "Надир"
    }
    {
        en = "Najeeb"
        ru = "Наджиб"
    }
    {
        en = "Naji"
        ru = "Наджи"
    }
    {
        en = "Nawfal"
        ru = "Нафаль"
    }
    {
        en = "Qadir"
        ru = "Кадир"
    }
    {
        en = "Qasim"
        ru = "Касим"
    }
    {
        en = "Qays"
        ru = "Каис"
    }
    {
        en = "Rafiq"
        ru = "Рафик"
    }
    {
        en = "Saad"
        ru = "Саад"
    }
    {
        en = "Safwan"
        ru = "Сафван"
    }
    {
        en = "Salah"
        ru = "Салах"
    }
    {
        en = "Salim"
        ru = "Салим"
    }
    {
        en = "Samir"
        ru = "Самир"
    }
    {
        en = "Suhayl"
        ru = "Сухейль"
    }
    {
        en = "Talib"
        ru = "Талиб"
    }
    {
        en = "Thabit"
        ru = "Табит"
    }
    {
        en = "Wahid"
        ru = "Вахид"
    }
    {
        en = "Waqas"
        ru = "Вакас"
    }
    {
        en = "Yasir"
        ru = "Ясир"
    }
    {
        en = "Zafar"
        ru = "Зафар"
    }
    {
        en = "Zayd"
        ru = "Зайд"
    }
    {
        en = "Zeeshan"
        ru = "Зеешан"
    }
    {
        en = "Ziyad"
        ru = "Зияд"
    }
    {
        en = "Zuhayr"
        ru = "Зухаир"
    }
    {
        en = "Zahid"
        ru = "Захид"
    }
    {
        en = "Zubayr"
        ru = "Зубайр"
    }
    // en = "Ibn <name>"
    // en = "Al-<name>"
    // en = "Al-<name> Ibn <::MSU.Array.rand(::Const.Strings.SouthernNames)>"
    // FILE: mod_reforged/hooks/config/faction_bandits.nut
    {
        en = "Brigand Pillager"
        ru = "Грабитель"
    }
    {
        en = "Brigand Pillagers"
        ru = "грабителей"
        ns = "+vanilla"
        fgen = "грабителей"
    }
    {
        en = "Brigand Marauder"
        ru = "Мародёр"
    }
    {
        en = "Brigand Marauders"
        ru = "мародёров"
        ns = "+vanilla"
        fgen = "мародёров"
    }
    {
        en = "Brigand Vandal"
        ru = "Громила"
    }
    {
        en = "Brigand Vandals"
        ru = "громил"
        ns = "+vanilla"
        fgen = "громил"
    }
    {
        en = "Brigand Outlaw"
        ru = "Изгой"
    }
    {
        en = "Brigand Outlaws"
        ru = "изгоев"
        ns = "+vanilla"
        fgen = "изгоев"
    }
    {
        en = "Brigand Highwayman"
        ru = "Разбойник с большой дороги"
    }
    {
        en = "Brigand Highwaymen"
        ru = "разбойников с большой дороги"
        ns = "+vanilla"
        fgen = "разбойников с большой дороги"
    }
    {
        en = "Brigand Sharpshooter"
        ru = "Снайпер"
    }
    {
        en = "Brigand Sharpshooters"
        ru = "снайперов"
        ns = "+vanilla"
        fgen = "снайперов"
    }
    {
        en = "Robber Baron"
        ru = "Барон-разбойник"
    }
    {
        en = "Robber Barons"
        ru = "баронов-разбойников"
        ns = "+vanilla"
        fgen = "баронов-разбойников"
    }
    // FILE: mod_reforged/hooks/config/faction_civilian.nut
    // en = "Oathbringer"
    // FILE: mod_reforged/hooks/config/faction_military.nut
    {
        en = "Heavy Footman"
        ru = "Тяжёлый пехотинец"
    }
    {
        en = "Heavy Footmen"
        ru = "тяжёлых пехотинцев"
        ns = "+vanilla"
        fgen = "тяжёлых пехотинцев"
    }
    {
        en = "Halberdier"
        ru = "Второрядник"
    }
    {
        en = "Halberdiers"
        ru = "второрядников"
        ns = "+vanilla"
        fgen = "второрядников"
    }
    {
        en = "Crossbowman"
        ru = "Арбалетчик"
    }
    {
        en = "Crossbowmen"
        ru = "арбалетчиков"
        ns = "+vanilla"
        fgen = "арбалетчиков"
    }
    {
        en = "Arbalesters"
        ru = "тяжёлых арбалетчиков"
        ns = "+vanilla"
        fgen = "тяжёлых арбалетчиков"
    }
    {
        en = "Man at Arms"
        ru = "Дружинник"
    }
    {
        en = "Men at Arms"
        ru = "дружинников"
        ns = "+vanilla"
        fgen = "дружинников"
    }
    {
        en = "Fencer"
        ru = "Фехтовальщик"
    }
    {
        en = "Fencers"
        ru = "фехтовальщиков"
        ns = "+vanilla"
        fgen = "фехтовальщиков"
    }
    {
        en = "Anointed Knight"
        ru = "Помазанный рыцарь"
    }
    {
        en = "Anointed Knights"
        ru = "помазанных рыцарей"
        ns = "+vanilla"
        fgen = "помазанных рыцарей"
    }
    {
        en = "Squire"
        ru = "Сквайр"
    }
    {
        en = "Squires"
        ru = "сквайров"
        ns = "+vanilla"
        fgen = "сквайров"
    }
    {
        en = "Marshal"
        ru = "Капитан"
    }
    {
        en = "Marshals"
        ru = "капитанов"
        ns = "+vanilla"
        fgen = "капитанов"
    }
    {
        en = "Herald"
        ru = "Герольд"
    }
    {
        en = "Heralds"
        ru = "герольдов"
        ns = "+vanilla"
        fgen = "герольдов"
    }
    {
        en = "Herald's Bodyguard"
        ru = "Защитник герольда"
    }
    {
        en = "Herald's Bodyguards"
        ru = "защитников герольда"
        ns = "+vanilla"
        fgen = "защитников герольда"
    }
    // FILE: mod_reforged/hooks/config/faction_southern.nut
    // en = "Gladiator"
    // FILE: mod_reforged/hooks/config/faction_undead.nut
    {
        en = "Ancient Triarius"
        ru = "Древний триарий"
    }
    {
        en = "Ancient Triarii"
        ru = "древних триариев"
        ns = "+vanilla"
        fgen = "древних триариев"
    }
    {
        en = "Ancient Praetorian"
        ru = "Древний преторианец"
    }
    {
        en = "Ancient Praetorians"
        ru = "древних преторианцев"
        ns = "+vanilla"
        fgen = "древних преторианцев"
    }
    {
        en = "Ancient Honor Guard"
        ru = "Древний почётный страж"
    }
    {
        en = "Ancient Honor Guards"
        ru = "древних почётных стражей"
        ns = "+vanilla"
        fgen = "древних почётных стражей"
    }
    {
        en = "Ancient Decanus"
        ru = "Древний декан"
    }
    {
        en = "Ancient Decani"
        ru = "древних деканов"
        ns = "+vanilla"
        fgen = "древних деканов"
    }
    {
        en = "Ancient Centurion"
        ru = "Древний центурион"
    }
    {
        en = "Ancient Centurions"
        ru = "древних центурионов"
        ns = "+vanilla"
        fgen = "древних центурионов"
    }
    {
        en = "Ancient Legatus"
        ru = "Древний легат"
    }
    {
        en = "Ancient Legati"
        ru = "древних легатов"
        ns = "+vanilla"
        fgen = "древних легатов"
    }
    {
        en = "Necrosavant Lord"
        ru = "Некрокультист лорд"
    }
    {
        en = "Necrosavant Lords"
        ru = "некрокультистов лордов"
        ns = "+vanilla"
        fgen = "некрокультистов лордов"
    }
    {
        en = "Barrowkin Thrall"
        ru = "Курганник раб"
    }
    {
        en = "Barrowkin Thralls"
        ru = "курганников рабов"
        ns = "+vanilla"
        fgen = "курганников рабов"
    }
    {
        en = "Barrowkin Drengr"
        ru = "Курганник дренгр"
        ns = "+vanilla"
        fgen = "курганников дренгров"
    }
    {
        en = "Barrowkin Huskarl"
        ru = "Курганник хускарл"
    }
    {
        en = "Barrowkin Huskarls"
        ru = "курганников хускарлов"
        ns = "+vanilla"
        fgen = "курганников хускарлов"
    }
    {
        en = "Barrowkin Hero"
        ru = "Курганник герой"
    }
    {
        en = "Barrowkin Heroes"
        ru = "курганников героев"
        ns = "+vanilla"
        fgen = "курганников героев"
    }
    {
        en = "Barrow Seer"
        ru = "Курганник провидец"
    }
    {
        en = "Barrow Seers"
        ru = "курганников провидцев"
        ns = "+vanilla"
        fgen = "курганников провидцев"
    }
    {
        en = "Fallen Knight"
        ru = "Падший рыцарь"
    }
    {
        en = "Fallen Knights"
        ru = "падших рыцарей"
        ns = "+vanilla"
        fgen = "падших рыцарей"
    }
    {
        en = "Fallen Hero"
        ru = "Падший герой"
    }
    {
        en = "Fallen Heroes"
        ru = "падших героев"
        ns = "+vanilla"
        fgen = "падших героев"
    }
    {
        en = "Hollenhund"
        ru = "Адская гончая"
    }
    {
        en = "Hollenhunds"
        ru = "адских гончих"
        ns = "+vanilla"
        fgen = "адских гончих"
    }
    {
        en = "Klagmutter"
        ru = "Скорбная мать"
    }
    {
        en = "Klagmutters"
        ru = "скорбных матерей"
        ns = "+vanilla"
        fgen = "скорбных матерей"
    }
    {
        en = "Wiederganger Orc Young"
        ru = "Восставший молодой орк"
        ns = "+vanilla"
        fgen = "восставших молодых орков"
    }
    {
        en = "Wiederganger Orc Berserker"
        ru = "Восставший орк-берсерк"
    }
    {
        en = "Wiederganger Orc Berserkers"
        ru = "восставших орков-берсерков"
        ns = "+vanilla"
        fgen = "восставших орков-берсерков"
    }
    {
        en = "Wiederganger Orc Warrior"
        ru = "Восставший орк-воин"
    }
    {
        en = "Wiederganger Orc Warriors"
        ru = "восставших орков-воинов"
        ns = "+vanilla"
        fgen = "восставших орков-воинов"
    }
    {
        en = "Wiederganger Orc Warlord"
        ru = "Восставший вождь орков"
    }
    {
        en = "Wiederganger Orc Warlords"
        ru = "восставших вождей орков"
        ns = "+vanilla"
        fgen = "восставших вождей орков"
    }
    // FILE: mod_reforged/hooks/config/item_names.nut
    {
        en = "Bardiche"
        ru = "Бердыш"
    }
    {
        en = "Voulge"
        ru = "Вульж"
    }
    {
        en = "Betrayer"
        ru = "Предатель"
    }
    {
        en = "Scorpion"
        ru = "Предатель"
    }
    {
        en = "Ironsight"
        ru = "Скорпион"
    }
    {
        en = "Thunderbolt"
        ru = "Железный взгляд"
    }
    {
        en = "Ravenshrike"
        ru = "Раскат грома"
    }
    {
        en = "Bloodbolt"
        ru = "Вороний крик"
    }
    {
        en = "Grimshot"
        ru = "Багряный болт"
    }
    {
        en = "Wyrmfang"
        ru = "Мрачнострел"
    }
    {
        en = "Blackthorn"
        ru = "Драконий клык"
    }
    {
        en = "Stormbreaker"
        ru = "Терновник"
    }
    {
        en = "Steelwind"
        ru = "Громобой"
    }
    {
        en = "Estoc"
        ru = "Эсток"
    }
    {
        en = "Deafener"
        ru = "Предатель"
    }
    {
        en = "Eisenknall"
        ru = "Оглушитель"
    }
    {
        en = "Volcano"
        ru = "Стальной звон"
    }
    {
        en = "Ironspark"
        ru = "Вулкан"
    }
    {
        en = "Thundermuzzle"
        ru = "Железная искра"
    }
    {
        en = "Stormfire"
        ru = "Громодел"
    }
    {
        en = "Inferno"
        ru = "Огненная буря"
    }
    {
        en = "Blazeburst"
        ru = "Инферно"
    }
    {
        en = "Culler"
        ru = "Вспышка"
    }
    {
        en = "Bloodmoon"
        ru = "Убойник"
    }
    {
        en = "Ghoul's Bane"
        ru = "Кровавая луна"
    }
    {
        en = "Soulstrike"
        ru = "Упыребойца"
    }
    {
        en = "Shadowreaper"
        ru = "Душегуб"
    }
    {
        en = "Death's Hand"
        ru = "Теневой жнец"
    }
    {
        en = "Grimharvest"
        ru = "Рука смерти"
    }
    {
        en = "Bloodstorm"
        ru = "Скорбный жнец"
    }
    {
        en = "Warbringer"
        ru = "Кровавый шторм"
    }
    {
        en = "Deathwind"
        ru = "Вестник войны"
    }
    {
        en = "Kriegsmesser"
        ru = "Гросс-мессер"
    }
    {
        en = "Slavedriver"
        ru = "Гросс-мессер"
    }
    {
        en = "Tendril"
        ru = "Погонщик рабов"
    }
    {
        en = "Vine"
        ru = "Плеть"
    }
    {
        en = "Bloodletter"
        ru = "Лоза"
    }
    {
        en = "Spikelash"
        ru = "Кровопускатель"
    }
    {
        en = "Thornwhip"
        ru = "Колючая плеть"
    }
    {
        en = "Bloodlash"
        ru = "Терновый хлыст"
    }
    {
        en = "Ripper"
        ru = "Потрошитель"
    }
    {
        en = "Slicer"
        ru = "Измельчитель"
    }
    {
        en = "Cutter"
        ru = "Резак"
    }
    {
        en = "Beheader"
        ru = "Обезглавливатель"
    }
    {
        en = "Ravager"
        ru = "Опустошитель"
    }
    {
        en = "Bloodspiller"
        ru = "Кровопийца"
    }
    {
        en = "Bloodthirster"
        ru = "Кровохлёб"
    }
    {
        en = "Madness"
        ru = "Безумец"
    }
    {
        en = "Carver"
        ru = "Резчик"
    }
    {
        en = "War Cleaver"
        ru = "Фальшион"
    }
    {
        en = "Lacerator"
        ru = "Раздиратель"
    }
    {
        en = "Mangler"
        ru = "Врагодав"
    }
    {
        en = "Gasher"
        ru = "Разрезатель"
    }
    {
        en = "Mutilator"
        ru = "Терзатель"
    }
    {
        en = "Maimer"
        ru = "Палач"
    }
    {
        en = "Tormentor"
        ru = "Мучитель"
    }
    {
        en = "Render"
        ru = "Воздаватель"
    }
    {
        en = "Beidhander"
        ru = "Фламберг"
    }
    {
        en = "Blade"
        ru = "Клинок"
    }
    {
        en = "Slayer"
        ru = "Истребитель"
    }
    {
        en = "Vanquisher"
        ru = "Истребитель"
    }
    {
        en = "Calamity"
        ru = "Уравнитель"
    }
    {
        en = "Fleshripper"
        ru = "Плотерез"
    }
    {
        en = "Fleshrender"
        ru = "Плотеруб"
    }
    {
        en = "Slasher"
        ru = "Секач"
    }
    {
        en = "Sword"
        ru = "Меч"
        fins = "мечом"
    }
    {
        en = "Deathdealer"
        ru = "Умертвитель"
    }
    {
        en = "Mercy"
        ru = "Произвол"
    }
    {
        en = "Edge"
        ru = "Клинок"
    }
    {
        en = "Warblade"
        ru = "Боевой клинок"
    }
    {
        en = "Oathkeeper"
        ru = "Хранящий клятву"
    }
    {
        en = "Glimmer"
        ru = "Огонёк"
    }
    {
        en = "Reckoning"
        ru = "Расчёт"
    }
    {
        en = "Avenger"
        ru = "Мститель"
    }
    {
        en = "Red Rivers"
        ru = "Кровопийца"
    }
    {
        en = "Stinger"
        ru = "Шинкователь"
    }
    {
        en = "Lightning"
        ru = "Проблеск"
    }
    {
        en = "Striker"
        ru = "Резак"
    }
    {
        en = "Razor"
        ru = "Клык"
    }
    {
        en = "Windblade"
        ru = "Клинок ветра"
    }
    {
        en = "Swiftblade"
        ru = "Верный меч"
    }
    {
        en = "Vengeance"
        ru = "Мститель"
    }
    {
        en = "Honor"
        ru = "Долг"
    }
    // FILE: mod_reforged/hooks/config/items.nut
    {
        en = "Fencing Item"
        ru = "Фехтовальный меч"
    }
    // FILE: mod_reforged/hooks/config/rumors.nut
    {
        en = "overwhelming"
        ru = "поразительное"
    }
    {
        en = "mystical"
        ru = "таинственное"
    }
    {
        en = "mindblowing"
        ru = "ошеломляющее"
    }
    {
        en = "never before seen"
        ru = "невиданное"
    }
    {
        en = "spectacular"
        ru = "впечатляющее"
    }
    {
        en = "surreal"
        ru = "невероятное"
    }
    {
        en = "{Some guy from %randomtown% | %randomname%} told me 'bout %location% the other day. He said it was {%direction% | %wrongDirection% | %wrongDirection%} from here. {But he was drunk so I wouldn't trust his word | I'm probably remembering it wrong}."
        ru = "{Какой-то парень из %randomtown% | %randomname%} на днях рассказал мне о %location%. Говорил, что оно к {%direction% | %wrongDirection% | %wrongDirection%} отсюда. {Но он был пьян, так что я бы не стал доверять его словам | Но я мог неправильно всё запомнить}."
    }
    {
        en = "There is an {urban | old} {tale | legend | story} about a {place | location} called %location%. {Some | Some folk} {say | insist} it's {%distance% from here %terrain% while others estimate it %wrongDistance% from here %wrongTerrain% | %wrongDistance% from here %wrongTerrain% while others estimate it %distance% from here %terrain%}."
        ru = "Существует {городская | старая} {сказка | легенда | история} о {месте | местечке} под названием %location%. {Некоторые люди| Здешние парни} {рассказывают | утверждают}, что оно {%distance% отсюда, %terrain%, а другие считают, что на самом деле оно %wrongDistance% отсюда, %wrongTerrain% | %wrongDistance% отсюда, %wrongTerrain%, а другие считают, что на самом деле оно %distance% отсюда, %terrain%}."
    }
    // FILE: mod_reforged/hooks/config/strings.nut
    {
        en = "Angler"
        ru = "Удильщик"
    }
    {
        en = "Battle Fervor"
        ru = "Боевой пыл"
    }
    {
        en = "Back to Basics"
        ru = "Возврат к истокам"
    }
    {
        en = "Calculated Strikes"
        ru = "Расчётливые выпады"
    }
    {
        en = "Cheap Trick"
        ru = "Дешёвый трюк"
    }
    {
        en = "Command"
        ru = "Приказ"
    }
    {
        en = "Skirmisher"
        ru = "Застрельщик"
    }
    {
        en = "Bear Down"
        ru = "Навалиться"
    }
    {
        en = "Bestial Vigor"
        ru = "Звериная суть"
    }
    {
        en = "Between the Eyes"
        ru = "Промеж глаз"
    }
    {
        en = "Between the Ribs"
        ru = "Промеж рёбер"
    }
    {
        en = "Blitzkrieg"
        ru = "Быстрое наступление"
    }
    {
        en = "Bloodlust"
        ru = "Жажда крови"
    }
    {
        en = "Death Dealer"
        ru = "Торговец смертью"
    }
    {
        en = "Bolster"
        ru = "Содействие"
    }
    {
        en = "Bone Breaker"
        ru = "Костолом"
    }
    {
        en = "Bully"
        ru = "Хулиган"
    }
    {
        en = "Bulwark"
        ru = "Оплот"
    }
    {
        en = "Finesse"
        ru = "Изящность"
    }
    {
        en = "Centurion"
        ru = "Центурион"
    }
    {
        en = "Combo"
        ru = "Череда ударов"
    }
    {
        en = "Concussive Strikes"
        ru = "Сотрясающие удары"
    }
    {
        en = "Decanus"
        ru = "Декан"
    }
    {
        en = "Decisive"
        ru = "Полон решимости"
    }
    {
        en = "Deep Cuts"
        ru = "Глубокие разрезы"
    }
    {
        en = "Deep Impact"
        ru = "Тяжёлое сотрясение"
    }
    {
        en = "Dent Armor"
        ru = "Мятая броня"
    }
    {
        en = "Discovered Talent"
        ru = "Скрытый талант"
    }
    {
        en = "Dismantle"
        ru = "Демонтаж"
    }
    {
        en = "Dismemberment"
        ru = "Расчленение"
    }
    {
        en = "Double Strike"
        ru = "Двойной удар"
    }
    {
        en = "Dynamic Duo"
        ru = "Неразлучная пара"
    }
    {
        en = "En Garde"
        ru = "На страже"
    }
    {
        en = "Entrenched"
        ru = "Закрепиться"
    }
    {
        en = "Exploit Opening"
        ru = "Слабое место"
    }
    {
        en = "Exude Confidence"
        ru = "Излучающий уверенность"
    }
    {
        en = "Failed Potential"
        ru = "Нереализованный потенциал"
    }
    {
        en = "Family Pride"
        ru = "Семейная гордость"
    }
    {
        en = "Feral Rage"
        ru = "Дикая ярость"
    }
    {
        en = "Flail Spinner"
        ru = "Вращатель цепей"
    }
    {
        en = "Flaming Arrows"
        ru = "Пылающие стрелы"
    }
    {
        en = "Follow Up"
        ru = "На подхвате"
    }
    {
        en = "Formidable Approach"
        ru = "Угрожающий вид"
    }
    {
        en = "Fresh and Furious"
        ru = "Свежий и яростный"
    }
    {
        en = "From all Sides"
        ru = "Со всех сторон"
    }
    {
        en = "Fruits of Labor"
        ru = "Плоды труда"
    }
    {
        en = "Ghostlike"
        ru = "Призрачный"
    }
    {
        en = "Hale and Hearty"
        ru = "Здоровый и бодрый"
    }
    {
        en = "Trickster's Purses"
        ru = "Кошельки фокусника"
    }
    {
        en = "Hip Shooter"
        ru = "Стрельба навскидку"
    }
    {
        en = "Hold Steady"
        ru = "Держаться"
    }
    {
        en = "Hybridization"
        ru = "Скрещивание"
    }
    {
        en = "Supporter"
        ru = "Сторонник"
    }
    {
        en = "Inspiring Presence"
        ru = "Вдохновляющая речь"
    }
    {
        en = "Iron Sights"
        ru = "Железный прицел"
    }
    {
        en = "Kingfisher"
        ru = "Король рыбаков"
    }
    {
        en = "King of all Weapons"
        ru = "Владыка оружия"
    }
    {
        en = "Legatus"
        ru = "Легат"
    }
    {
        en = "Leverage"
        ru = "Рычаг"
    }
    {
        en = "Line Breaker"
        ru = "Прорвать строй"
    }
    {
        en = "Poise"
        ru = "Пластичность"
    }
    {
        en = "Long Reach"
        ru = "Длинное древко"
    }
    {
        en = "Man of Steel"
        ru = "Человек из стали"
    }
    {
        en = "Marksmanship"
        ru = "Меткая стрельба"
    }
    {
        en = "Mauler"
        ru = "Мучитель"
    }
    {
        en = "Menacing"
        ru = "Угрожающий вид"
    }
    {
        en = "Mentor"
        ru = "Наставник"
    }
    {
        en = "Nailed It"
        ru = "Пригвозди его!"
    }
    {
        en = "Offhand Training"
        ru = "Амбидекстр"
    }
    {
        en = "Opportunist"
        ru = "Без принципов"
    }
    {
        en = "Passing Step"
        ru = "Финт ногами"
    }
    {
        en = "Pattern Recognition"
        ru = "Распознавание поведения"
    }
    {
        en = "Phalanx"
        ru = "Строй"
    }
    {
        en = "Professional"
        ru = "Профессионал"
    }
    {
        en = "Promised Potential"
        ru = "Ожидаемый потенциал"
    }
    {
        en = "Onslaught"
        ru = "Натиск"
    }
    {
        en = "Rattle"
        ru = "Потеря равновесия"
    }
    {
        en = "Realized Potential"
        ru = "Реализованный потенциал"
    }
    {
        en = "Rebuke"
        ru = "Отпор"
    }
    {
        en = "Rising Star"
        ru = "Восходящая звезда"
    }
    {
        en = "Sanguinary"
        ru = "Кровожадность"
    }
    {
        en = "Savage Strength"
        ru = "Дикая сила"
    }
    {
        en = "Second Wind"
        ru = "Второе дыхание"
    }
    {
        en = "Shield Sergeant"
        ru = "Сержант-щитоносец"
    }
    {
        en = "Small Target"
        ru = "Малая цель"
    }
    {
        en = "Soul Link"
        ru = "Связь душ"
    }
    {
        en = "Steady Brace"
        ru = "Крепкая скоба"
    }
    {
        en = "Strength in Numbers"
        ru = "Сила в числе"
    }
    {
        en = "Survival Instinct"
        ru = "Инстинкт выживания"
    }
    {
        en = "Sweeping Strikes"
        ru = "Стремительные удары"
    }
    {
        en = "Swift Stabs"
        ru = "Быстрые уколы"
    }
    {
        en = "Blade Dancer"
        ru = "Танцующий с клинком"
    }
    {
        en = "Grappler"
        ru = "Захват"
    }
    {
        en = "Juggernaut"
        ru = "Неумолимая сила"
    }
    {
        en = "Metzger"
        ru = "Мясник"
    }
    {
        en = "Precise"
        ru = "Точность"
    }
    {
        en = "Reaper"
        ru = "Жнец"
    }
    {
        en = "Versatile Swordsman"
        ru = "Универсальный фехтовальщик"
    }
    {
        en = "Target Practice"
        ru = "Стрельба по мишеням"
    }
    {
        en = "Tempo"
        ru = "Темп"
    }
    {
        en = "Terrifying Visage"
        ru = "Пугающий взгляд"
    }
    {
        en = "The Rush of Battle"
        ru = "В пылу сражения"
    }
    {
        en = "Through the Gaps"
        ru = "Сквозь щели"
    }
    {
        en = "Through the Ranks"
        ru = "По служебной лестнице"
    }
    {
        en = "Trick Shooter"
        ru = "Стрелок с трюками"
    }
    {
        en = "Trip Artist"
        ru = "Мастер падений"
    }
    {
        en = "Unstoppable"
        ru = "Неудержимый"
    }
    {
        en = "Retribution"
        ru = "Возмездие"
    }
    {
        en = "Vengeful Spite"
        ru = "Злобный мститель"
    }
    {
        en = "Vigilant"
        ru = "Бдительный"
    }
    {
        en = "Vigorous Assault"
        ru = "Решительный штурм"
    }
    {
        en = "Weapon Master"
        ru = "Мастер оружия"
    }
    {
        en = "Wear Them Down"
        ru = "Измотай его!"
    }
    {
        en = "Wears it Well"
        ru = "Носи с удовольствием"
    }
    {
        en = "Whirling Death"
        ru = "Вихрь смерти"
    }
    {
        en = "Specialize in heavy armor!"
        ru = "Стань специалистом по тяжёлой броне!"
    }
    {
        // "Armor damage taken is reduced by a percentage equal to " + ::MSU.Text.colorPositive("5%") + " of the current total armor value of both body and head armor.",
        mode = "pattern"
        en = "Armor damage taken is reduced by a percentage equal to <v:val_tag> of the current total armor value of both body and head armor."
        ru = "Урон, наносимый броне персонажа, снижается на величину, равную <v> от текущей суммарной прочности надетых доспехов и шлема."
    }
    {
        en = "When attacking a target against whom you have a [Reach Disadvantage|Concept.ReachDisadvantage], reduce this disadvantage by 1 for every 300 current combined head and body armor durability you have."
        ru = "При атаке с [недостатком досягаемости|Concept.ReachDisadvantage] по противнику, недостаток уменьшается на 1 за каждые 300 единиц текущей суммарной прочности надетых шлема и доспеха."
    }
    {
        en = "Does not affect damage from mental attacks or status effects."
        ru = "Не влияет на урон от ментальных атак или эффектов состояния."
    }
    {
        en = "Cannot be learned if you have [$ $|Perk+perk_nimble] or [$ $|Perk+perk_rf_poise]."
        ru = "Невозможно выучить, если у персонажа есть навык [Ловкач|Perk+perk_nimble] или [Пластичность|Perk+perk_rf_poise]"
    }
    // en = "Bullseye"
    {
        en = "One in the hand is worth two in the bush."
        ru = "Один в руке - два в кустах."
    }
    {
        en = "Ranged Weapon"
        ru = "Оружие дальнего боя"
    }
    {
        // "The penalty to hitchance when shooting at a target you have no clear line of shooting to is reduced from " + ::MSU.Text.colorNegative("75%") + " to " + ::MSU.Text.colorNegative("50%") + ".",
        mode = "pattern"
        en = "The penalty to hitchance when shooting at a target you have no clear line of shooting to is reduced from <v:val_tag> to <v2:val_tag>."
        ru = "Штраф к точности попадания по цели вне прямой линии огня снижается с <v> до <v2>."
    }
    {
        // "Against targets who are not in cover, gain " + ::MSU.Text.colorPositive("+10%") + " armor penetration when using a bow and " + ::MSU.Text.colorPositive("+20%") + " otherwise."
        mode = "pattern"
        en = "Against targets who are not in cover, gain <v:val_tag> armor penetration when using a bow and <v2:val_tag> otherwise."
        ru = "Против целей, не находящихся в укрытии, персонаж получает <v> к урону, проникающему сквозь броню при использовании лука и <v2> с другим оружием."
    }
    // en = "Rotation"
    {
        en = "And they say mercenaries can't dance."
        ru = "А ещё говорят, что наёмники не умеют танцевать."
    }
    {
        en = "Unlocks the [$ $|Skill+rotation] skill which allows you to switch places with an adjacent allied character while ignoring [Zone of Control|Concept.ZoneOfControl]."
        ru = "Становится доступным умение [Рокировка|Skill+rotation], позволяющее поменяться местами с любым союзником, находящимся рядом, игнорируя [зоны контроля|Concept.ZoneOfControl]"
    }
    {
        en = "Cannot be used if either character is [$ $|Skill+stunned_effect], [$ $|Skill+rooted_effect] or otherwise disabled."
        ru = "Нельзя использовать, если один из персонажей [оглушен|Skill+stunned_effect], [обездвижен|Skill+rooted_effect] или по иной причине [отключён|Concept.Disabled] и не участвует в бою."
    }
    // en = "Fearsome"
    {
        en = "Make them scatter and flee!"
        ru = "Пусть они бегут в ужасе!"
    }
    {
        en = "The damage threshold for triggering [morale checks|Concept.Morale] with your attacks is reduced to 1."
        ru = "Порог урона, вызывающий [проверку боевого духа|Concept.Morale] при любой атаке персонажа, снижен до 1 ОЗ."
    }
    {
        // "These morale checks now have an additional penalty to [Resolve|Concept.Bravery] of " + ::MSU.Text.colorPositive("20%") + " of your [Resolve|Concept.Bravery]."
        mode = "pattern"
        en = "These morale checks now have an additional penalty to [Resolve|Concept.Bravery] of <v:val_tag> of your [Resolve|Concept.Bravery]."
        ru = "Эта проверка боевого духа запускается со штрафом к [решимости|Concept.Bravery] противника в размере <v> от [решимости|Concept.Bravery] персонажа"
    }
    // en = "Footwork"
    {
        en = "Slip right from an opponent's grasp!"
        ru = "Выскользни из вражеской хватки!"
    }
    {
        en = "Unlocks the [$ $|Skill+footwork] skill which allows you to leave a [Zone of Control|Concept.ZoneOfControl] without triggering free attacks."
        ru = "Становится доступным умение [Изворотливость|Skill+footwork], позволяющее покидать зону контроля противника без его свободной атаки."
    }
    {
        en = "Unlocks the [$ $|Skill+rf_sprint_skill] skill that allows you to travel longer distances during your [turn|Concept.Turn]."
        ru = "Становится доступным умение [Бег|Skill+rf_sprint_skill], позволяющее преодолеть большое расстояние во время [хода|Concept.Turn] персонажа"
    }
    {
        en = "A friendly horn of war has never ceased to steel the hearts of men."
        ru = "Дружелюбный рог войны никогда не переставал закалять сердца людей."
    }
    {
        en = "Unlocks the [$ $|Skill+rally_the_troops] skill which can raise [morale|Concept.Morale] of all nearby allies of your faction to a steady level."
        ru = "Становится доступным умение [Воодушевление|Skill+rally_the_troops], которое способно поднять [боевой дух|Concept.Morale] всех ближайших бойцов отряда до [уравновешенного|Concept.Morale]."
    }
    {
        en = "The higher the [Resolve|Concept.Bravery] of the character using this skill, the higher the chance to succeed."
        ru = "Чем выше [решимость|Concept.Bravery]персонажа, который применяет умение, тем выше шанс на успех."
    }
    // en = "Adrenaline"
    {
        en = "Feel the adrenaline rushing through your veins!"
        ru = "Почувствуй пульсацию адреналина в своих венах!"
    }
    {
        en = "Unlocks the [$ $|Skill+adrenaline_skill] skill which puts you first in the [turn|Concept.Turn] order for the next [round|Concept.Round], to have another [turn|Concept.Turn] before your enemies do."
        ru = "Становится доступным умение [Адреналин|Skill+adrenaline_skill], благодаря которому персонаж становится первым в очерёдности [ходов|Concept.Turn] следующего [хода боя|Concept.Round], успевая таким образом выполнить [ход|Concept.Turn] до того, как это сделают враги."
    }
    {
        en = "Under the effects of [$ $|Skill+adrenaline_effect] you cannot receive and are not affected by [temporary injuries|Concept.InjuryTemporary]."
        ru = "Во время действия умения [Адреналин|Skill+adrenaline_effect] персонаж не может получить [временные травмы|Concept.InjuryTemporary] и не подвержен их влиянию"
    }
    // en = "Anticipation"
    {
        en = "I saw that coming!"
        ru = "Я это предвидел!"
    }
    {
        // "When being attacked with ranged weapons, gain " + ::MSU.Text.colorPositive("1 + 10%") + " of your [base|Concept.BaseAttribute] [Ranged Defense|Concept.RangeDefense] as additional [Ranged Defense|Concept.RangeDefense] per tile that the attacker is away, and always at least " + ::MSU.Text.colorPositive("+10") + " + [Ranged Defense|Concept.RangeDefense]."
        mode = "pattern"
        en = "When being attacked with ranged weapons, gain <o:tag>1 + 10%<c:tag> of your [base|Concept.BaseAttribute] [Ranged Defense|Concept.RangeDefense] as additional [Ranged Defense|Concept.RangeDefense] per tile that the attacker is away, and always at least <v2:val_tag> + [Ranged Defense|Concept.RangeDefense]."
        ru = "При атаке дальнобойным оружием персонаж получает <o>1 + 10%<c> от своей [базовой|Concept.BaseAttribute] [защиты в дальнем бою|Concept.RangeDefense] в качестве дополнительной [защиты в дальнем бою|Concept.RangeDefense] за каждую клетку расстояния до атакующего, но не менее <v2> к [защите в дальнем бою|Concept.RangeDefense]."
    }
    {
        en = "Preparedness is the key to victory."
        ru = "Готовность - ключ к победе."
    }
    {
        en = "Unlock two extra [bag slots|Concept.BagSlots]."
        ru = "Становятся доступны две дополнительные [ячейки сумок|Concept.BagSlots]"
    }
    {
        en = "Items placed in [bags|Concept.BagSlots] no longer apply a penalty to [Maximum Fatigue|Concept.MaximumFatigue], except for two-handed weapons."
        ru = "Помещённые в поясные [сумки|Concept.BagSlots] вещи, за исключением двуручного оружия, больше не дают штрафов к [выносливости|Concept.MaximumFatigue]."
    }
    // en = "Taunt"
    {
        en = "Look at this filly fiddler!"
        ru = "Вы только взгляните на эту кобылку!"
    }
    {
        en = "Unlocks the [$ $|Skill+taunt] skill which makes the targeted opponent take offensive actions instead of defensive ones, and attack the taunting character over another, potentially more vulnerable one."
        ru = "Становится доступным умение [Провокация|Skill+taunt], которое заставляет противников забыть о защите и броситься в атаку на персонажа, применившего умение, вместо более предпочтительных целей"
    }
    {
        // "When used on an adjacent target, reduces their [Melee Defense|Concept.MeleeDefense] and [Ranged Defense|Concept.RangeDefense] by " + ::MSU.Text.colorPositive("20%") + " of the user's [Resolve|Concept.Bravery]."
        mode = "pattern"
        en = "When used on an adjacent target, reduces their [Melee Defense|Concept.MeleeDefense] and [Ranged Defense|Concept.RangeDefense] by <v:val_tag> of the user's [Resolve|Concept.Bravery]."
        ru = "При использовании на рядом стоящую цель снижает её защиту в [ближнем|Concept.MeleeDefense] и [дальнем|Concept.RangeDefense] бою на <v> от [решимости|Concept.Bravery] персонажа"
    }
    // en = "Recover"
    {
        en = "Better to rest for a moment than lose your head forever."
        ru = "Лучше отдохнуть мгновение, чем потерять голову навсегда."
    }
    {
        en = "Unlocks the [$ $|Skill+recover_skill] skill which allows for resting a [turn|Concept.Turn] in order to reduce accumulated [Fatigue|Concept.Fatigue]."
        ru = "Становится доступным умение [Передышка|Skill+recover_skill], позволяющее пропустить [ход|Concept.Turn], чтобы снизить накопленную [усталость|Concept.Fatigue]"
    }
    // en = "Underdog"
    {
        en = "I'm used to it."
        ru = "Да ладно, я уже привык."
    }
    {
        en = "The defense malus due to being [surrounded|Concept.Surrounding] by opponents no longer applies to this character."
        ru = "Штрафы к защите при [окружении|Concept.Surrounding] врагами больше не действуют на данного персонажа."
    }
    {
        en = "If an attacker has the [$ $|Perk+perk_backstabber] perk, the effect of that perk is negated, and the normal defense malus due to being [surrounded|Concept.Surrounding] is applied instead."
        ru = "Эффект от навыка [Командная работа|Perk+perk_backstabber] отменяется для атакующего, вместо этого шанс попадания рассчитывается по обычной механике [окружения|Concept.Surrounding]."
    }
    {
        en = "'Off with their heads!'"
        ru = "'Отрубить им головы!'"
    }
    {
        // "Damage is increased by " + ::MSU.Text.colorPositive("20%") + " against enemies who have sustained an [injury|Concept.Injury] or are [$ $|Skill+sleeping_effect], [$ $|Skill+stunned_effect], [$ $|Skill+net_effect], [$ $|Skill+web_effect], or [$ $|Skill+rooted_effect]."
        mode = "pattern"
        en = "Damage is increased by <v:val_tag> against enemies who have sustained an [injury|Concept.Injury] or are [$ $|Skill+sleeping_effect], [$ $|Skill+stunned_effect], [$ $|Skill+net_effect], [$ $|Skill+web_effect], or [$ $|Skill+rooted_effect]."
        ru = "Наносит на <v> больше урона врагам с [травмой|Concept.Injury] или под эффектом [$ $|Skill+sleeping_effect], [$ $|Skill+stunned_effect], [$ $|Skill+net_effect], [$ $|Skill+web_effect] или [$ $|Skill+rooted_effect]."
    }
    {
        en = "Make sure to give it a nice twist when it's in there!"
        ru = "И не забудь провернуть лезвие в ране!"
    }
    {
        // "Lowers the [threshold|Concept.InjuryThreshold] to inflict [injuries|Concept.Injury] by " + ::MSU.Text.colorNegative("33%") + " for both melee and ranged attacks."
        mode = "pattern"
        en = "Lowers the [threshold|Concept.InjuryThreshold] to inflict [injuries|Concept.Injury] by <v:val_tag> for both melee and ranged attacks."
        ru = "Снижает [порог урона|Concept.InjuryThreshold], необходимый для нанесения [травм|Concept.Injury], на <v> для ближних и дальних атак."
    }
    // en = "Duelist"
    {
        en = "Become one with your weapon and go for the weak spots!"
        ru = "Стань единым целым со своим оружием и поражай уязвимые точки в защите противника!"
    }
    {
        en = "Weapon whose primary melee attack has a Base [Action Point|Concept.ActionPoints] cost of 4 or less"
        ru = "Оружие с основной атакой ближнего боя, равной 4 или менее [ОД|Concept.ActionPoints]"
    }
    {
        // "Additional damage ignores armor. This bonus is " + ::MSU.Text.colorPositive("25%") + " for one-handed weapons, " + ::MSU.Text.colorPositive("35%") + " for one-handed weapon with shield, and " + ::MSU.Text.colorPositive("15%") + " for two-handed weapons.",
        mode = "pattern"
        en = "Additional damage ignores armor. This bonus is <v:val_tag> for one-handed weapons, <v2:val_tag> for one-handed weapon with shield, and <v3:val_tag> for two-handed weapons."
        ru = "Дополнительный урон игнорирует броню. Этот бонус составляет <v> для одноручного оружия, <v2> для одноручного оружия со щитом и <v3> для двуручного оружия."
    }
    {
        en = "Shields now also negate the [Reach Advantage|Concept.ReachAdvantage] of the target when attacking."
        ru = "Щиты теперь также отменяют [преимущество досягаемости|Concept.ReachAdvantage] цели при атаке."
    }
    {
        // Footer = ::MSU.Text.colorNegative("This perk ONLY works with melee non-AOE attacks that have a Base Maximum Range of 1 tile, with the exception of [$ $|Skill+lunge_skill].")
        mode = "pattern"
        en = "<o:tag>This perk ONLY works with melee non-AOE attacks that have a Base Maximum Range of 1 tile, with the exception of [$ $|Skill+lunge_skill].<c:tag>"
        ru = "<o>Этот навык действует ТОЛЬКО на атаки ближнего боя по одной цели (не атаки по области), имеющие базовую максимальную дальность в 1 клетку, за исключением умения [Выпад|Skill+lunge_skill]<c>"
    }
    {
        en = "Keep it together!"
        ru = "Один за всех и все за одного!"
    }
    {
        // "Any negative [status effect|Concept.StatusEffect] with a finite duration (e.g. [$ $|Skill+disarmed_effect], [$ $|Skill+charmed_effect]) has its duration reduced to " + ::MSU.Text.colorPositive(1) + " [turn|Concept.Turn].",
        mode = "pattern"
        en = "Any negative [status effect|Concept.StatusEffect] with a finite duration (e.g. [$ $|Skill+disarmed_effect], [$ $|Skill+charmed_effect]) has its duration reduced to <v:val_tag> [turn|Concept.Turn]."
        ru = "Время действия любого отрицательного [эффекта|Concept.StatusEffect], имеющего продолжительность (например, [Разоружён,|Skill+disarmed_effect] или [Очарован|Skill+charmed_effect]) сокращается до <v> [хода|Concept.Turn]."
    }
    {
        en = "[Status effects|Concept.StatusEffect] that have their effects grow weaker over several [turns|Concept.Turn] (e.g. [$ $|Skill+goblin_poison_effect]) are at their weakest state from the start."
        ru = "[Эффекты|Concept.StatusEffect], которые ослабевают в течение нескольких [ходов|Concept.Turn] (например, [яд гоблинов|Skill+goblin_poison_effect]), имеют минимальное значение с самого начала действия."
    }
    {
        // "The effects of [$ $|Skill+bleeding_effect] are " + ::MSU.Text.colorPositive("halved") + "."
        mode = "pattern"
        en = "The effects of [$ $|Skill+bleeding_effect] are <o:tag>halved<c:tag>."
        ru = "Эффект [Кровотечение|Skill+bleeding_effect] снижен <o>вдвое<c>."
    }
    // en = "Indomitable"
    {
        en = "'Mountains cannot be moved, nor taken down!'"
        ru = "Горы нельзя ни сдвинуть, ни снести!"
    }
    {
        en = "Unlocks the [$ $|Skill+indomitable] skill that reduces incoming damage and grants immunity to being [$ $|Skill+stunned_effect], knocked back or grabbed."
        ru = "Становится доступным умение [Непоколебимый|Skill+indomitable], снижающее получаемый урон и дающее невосприивость к [оглушению|Skill+stunned_effect], отталкиванию и захвату."
    }
    {
        en = "I work best alone."
        ru = "Я лучше справляюсь в одиночку."
    }
    {
        // "When no members of your faction are adjacent to you nor are there more than 1 within 2 tiles of distance from you, gain a " + ::MSU.Text.colorPositive("15%") + " bonus to [Melee Skill|Concept.MeleeSkill], [Ranged Skill|Concept.RangeSkill], [Melee Defense|Concept.MeleeDefense], [Ranged Defense|Concept.RangeDefense], and [Resolve|Concept.Bravery]."
        mode = "pattern"
        en = "When no members of your faction are adjacent to you nor are there more than 1 within 2 tiles of distance from you, gain a <v:val_tag> bonus to [Melee Skill|Concept.MeleeSkill], [Ranged Skill|Concept.RangeSkill], [Melee Defense|Concept.MeleeDefense], [Ranged Defense|Concept.RangeDefense], and [Resolve|Concept.Bravery]."
        ru = "При отсутствии союзников рядом с персонажем и не более одного в пределах 2-х клеток, персонаж получает бонус в <v> к [навыку ближнего боя|Concept.MeleeSkill], [навыку дальнего боя|Concept.RangeSkill], к [защите в ближнем бою|Concept.MeleeDefense], [защите в дальнем бою|Concept.RangeDefense] и [решимости|Concept.Bravery]"
    }
    {
        en = "Master combat with axes and disable enemy armaments."
        ru = "Персонаж становится мастером топора и знает как вывести из строя вражеское вооружение."
    }
    {
        en = "Axe"
        ru = "Топор"
        fins = "топором"
    }
    {
        // "Skills build up " + ::MSU.Text.colorPositive("25%") + " less [Fatigue|Concept.Fatigue].",
        mode = "pattern"
        en = "Skills build up <v:val_tag> less [Fatigue|Concept.Fatigue]."
        ru = "Умения тратят на <v> меньше [выносливости|Concept.Fatigue]."
    }
    {
        // "[$ $|Skill+round_swing] gains " + ::MSU.Text.colorPositive("+5%") + " chance to hit."
        mode = "pattern"
        en = "[$ $|Skill+round_swing] gains <v:val_tag> chance to hit."
        ru = "Шанс попасть умением [Круговой удар|Skill+round_swing] увеличивается на <v>."
    }
    {
        en = "The [$ $|Item+longaxe] no longer has a penalty for attacking targets directly adjacent."
        ru = "[$ $|Item+longaxe] больше не получает штраф при атаке целей на соседних клетках."
    }
    {
        en = "Unlocks the [$ $|Skill+rf_bearded_blade_skill] skill which allows you to disarm your opponents during an attack or when they miss attacks against you."
        ru = "Становится доступным умение [Бородовидное лезвие|Skill+rf_bearded_blade_skill], позволяющее обезоруживать противников особой атакой или же после их неудачного удара по персонажу."
    }
    {
        en = "Unlocks the [$ $|Skill+rf_hook_shield_skill] skill which allows you to reduce the effectiveness of your target's shield."
        ru = "Становится доступным умение [Отдёрнуть щит|Skill+rf_hook_shield_skill], позволяющее снизить эффективность щита цели."
    }
    {
        en = "Master the art of archery and pelting your opponents with arrows from afar."
        ru = "Персонаж становится мастером лука и знает как издалека осыпать врагов градом из стрел."
    }
    {
        en = "Bow"
        ru = "Лук"
        fins = "луком"
    }
    {
        // "[Vision|Concept.SightDistance] and maximum shooting range with bows is increased by " + ::MSU.Text.colorPositive("+1") + "."
        mode = "pattern"
        en = "[Vision|Concept.SightDistance] and maximum shooting range with bows is increased by <v:val_tag>."
        ru = "Радиус [обзора|Concept.SightDistance] и максимальная дальность стрельбы из лука увеличиваются на <v>."
    }
    {
        en = "Unlocks the [$ $|Skill+rf_arrow_to_the_knee_skill] skill to debilitate your opponents' capability to move around the battlefield."
        ru = "Становится доступным умение [Стрела в колене|Skill+rf_arrow_to_the_knee_skill], способное лишить противника возможности передвигаться по полю боя."
    }
    {
        en = "Master cleavers and fight with a bloodlust."
        ru = "Персонаж становится мастером тесака и сражается с жаждой крови."
    }
    {
        en = "Cleaver"
        ru = "Тесак"
        fins = "тесаком"
    }
    {
        en = "Gain the [$ $|Perk+perk_rf_bloodlust] perk."
        ru = "Персонаж получает навык [Жажда крови|Perk+perk_rf_bloodlust]."
    }
    {
        en = "Attacks from cleavers apply an additional stack of [$ $|Skill+bleeding_effect]."
        ru = "Удары тесаков накладывают дополнительный уровень эффекта [Кровотечение|Skill+bleeding_effect]"
    }
    {
        en = "[$ $|Skill+disarm_skill] only has half the penalty to hit."
        ru = "Умение [Обезоруживание|Skill+disarm_skill] теперь имеет лишь 10% штрафа к попаданию вместо исходных 20%."
    }
    {
        // "[$ $|Skill+rf_gouge_skill] has a " + ::MSU.Text.colorNegative("50%") + " lower [threshold|Concept.InjuryThreshold] to inflict [injuries|Concept.InjuryTemporary].",
        mode = "pattern"
        en = "[$ $|Skill+rf_gouge_skill] has a <v:val_tag> lower [threshold|Concept.InjuryThreshold] to inflict [injuries|Concept.InjuryTemporary]."
        ru = "Умение [Изувечить|Skill+rf_gouge_skill] уменьшает [порог|Concept.InjuryThreshold] нанесения [травм|Concept.InjuryTemporary] на <v>."
    }
    {
        en = "The [$ $|Item+rf_voulge] no longer has a penalty for attacking targets directly adjacent."
        ru = "[Вульж|Item+rf_voulge] теперь не получает штрафа к шансу на попадание при атаке рядом стоящих целей."
    }
    {
        en = "Master crossbows and firearms, and how best to aim."
        ru = "Станьте мастером арбалета и пищали, научившись правильно прицеливаться."
    }
    {
        en = "Crossbow or Firearm"
        ru = "Арбалет или пищаль"
    }
    {
        // "[$ $|Item+heavy_crossbow] now require " + ::MSU.Text.colorNegative("4") + " [Action Points|Concept.ActionPoints] to [$ $|Skill+reload_bolt], just like regular crossbows, allowing you to shoot, reload and move.",
        mode = "pattern"
        en = "[$ $|Item+heavy_crossbow] now require <v:val_tag> [Action Points|Concept.ActionPoints] to [$ $|Skill+reload_bolt], just like regular crossbows, allowing you to shoot, reload and move."
        ru = "[Тяжёлые арбалеты|Item+heavy_crossbow] теперь требуют <v> [ОД|Concept.ActionPoints] для [перезарядки|Skill+reload_bolt], позволяя персонажу выстрелить, перезарядиться и переместиться, как и обычные арбалеты."
    }
    {
        // "[$ $|Item+handgonne] now require " + ::MSU.Text.colorNegative("6") + " [Action Points|Concept.ActionPoints] to [$ $|Skill+reload_handgonne_skill] and can be fired every turn instead of every other turn."
        mode = "pattern"
        en = "[$ $|Item+handgonne] now require <v:val_tag> [Action Points|Concept.ActionPoints] to [$ $|Skill+reload_handgonne_skill] and can be fired every turn instead of every other turn."
        ru = "[Ручницы|Item+handgonne] отныне требуют лишь <v> [ОД|Concept.ActionPoints] для [перезарядки|Skill+reload_handgonne_skill] и могут стрелять каждый ход вместо каждого второго."
    }
    {
        en = "Unlocks the [$ $|Skill+rf_take_aim_skill] skill which allows you to target opponents behind obstacles with a [$ $|Item+crossbow] or hit more targets with a [$ $|Item+handgonne]."
        ru = "Становится доступным умение [Под прицелом|Skill+rf_take_aim_skill], которое позволяет персонажу с [арбалетом|Item+crossbow] выцеливать противников за препятствиями, а также поражать больше целей из [ручницы|Item+handgonne]"
    }
    {
        en = "Master swift and deadly daggers."
        ru = "Персонаж становится мастером быстрого и смертоносного кинжала."
    }
    {
        en = "Dagger"
        ru = "Кинжал"
        fins = "кинжалом"
    }
    {
        en = "Attacks from daggers against targets who act after you in the current [round|Concept.Round] ignore all of the target's [reach advantage|Concept.ReachAdvantage]."
        ru = "Удары кинжала против целей, действующих после этого персонажа в текущем [ходе боя|Concept.Round], игнорируют любое [преимущество досягаемости|Concept.ReachAdvantage] противника"
    }
    {
        en = "[$ $|Skill+stab], [$ $|Skill+puncture] and [$ $|Skill+deathblow_skill] have a reduced [Action Point|Concept.ActionPoints] cost to allow for an additional attack each turn."
        ru = "Умения [Укол|Skill+stab], [Прокол|Skill+puncture] и [Убийственный удар|Skill+deathblow_skill] теперь тратят меньше [ОД|Concept.ActionPoints], что даёт возможность проводить дополнительную атаку в каждом ходу."
    }
    {
        en = "Master flails and circumvent your opponent's shield."
        ru = "Персонаж становится мастером кистеня и знает как обходить щит противника."
    }
    {
        en = "Flail"
        ru = "Кистень"
        fins = "кистенем"
    }
    {
        en = "[$ $|Skill+lash_skill] and [$ $|Skill+hail_skill] ignore the defense bonus granted by shields but not by [$ $|Skill+shieldwall_effect]."
        ru = "Умения [Удар в голову|Skill+lash_skill] и [Град|Skill+hail_skill] теперь игнорируют прибавку защиты от щитов, но не от умения [Стена щитов.|Skill+shieldwall_effect]."
    }
    {
        en = "Gain the [$ $|Perk+perk_rf_from_all_sides] perk."
        ru = "Персонаж получает навык [Со всех сторон|Perk+perk_rf_from_all_sides]."
    }
    {
        // "[$ $|Skill+pound] ignores an additional " + ::MSU.Text.colorPositive("+10%") + " of armor on head hits.",
        mode = "pattern"
        en = "[$ $|Skill+pound] ignores an additional <v:val_tag> of armor on head hits."
        ru = "При ударах по голове умение [Отбивная|Skill+pound] игнорирует дополнительно <v> брони."
    }
    {
        // "[$ $|Skill+thresh] gains " + ::MSU.Text.colorPositive("+5%") + " chance to hit.",
        mode = "pattern"
        en = "[$ $|Skill+thresh] gains <v:val_tag> chance to hit."
        ru = "Шанс попасть умением [Мельница|Skill+thresh] увеличивается на <v>."
    }
    {
        en = "Poleflails no longer have a penalty for attacking targets directly adjacent."
        ru = "Молотила теперь не получают штрафа к попаданию при атаке рядом стоящих целей"
    }
    {
        en = "Master hammers and fighting against heavily armored opponents."
        ru = "Персонаж становится мастером молота и знает как сражаться с противниками в тяжёлой броне."
    }
    {
        en = "Hammer"
        ru = "Молот"
        fins = "молотом"
    }
    {
        // "[$ $|Skill+shatter_skill] gains " + ::MSU.Text.colorPositive("+5%") + " chance to hit.",
        mode = "pattern"
        en = "[$ $|Skill+shatter_skill] gains <v:val_tag> chance to hit."
        ru = "Шанс попасть умением [Разрушение|Skill+shatter_skill] увеличивается на <v>."
    }
    {
        en = "The [$ $|Item+polehammer] no longer has a penalty for attacking targets directly adjacent."
        ru = "[Полекс|Item+polehammer] теперь не получает штрафа к попаданию при атаке рядом стоящих целей"
    }
    {
        en = "When using two-handed hammers gain the [$ $|Skill+rf_pummel_skill] skill."
        ru = "При использовании двуручных молотов персонаж приобретёт умение [Утрамбовать|Skill+rf_pummel_skill]."
    }
    {
        en = "Master maces to beat your opponents into submission, armored or not."
        ru = "Персонаж становится мастером булавы и знает как поразить своих врагов, бронированных или нет."
    }
    {
        en = "Mace"
        ru = "Булава"
        fins = "булавой"
    }
    {
        en = "Gain the [$ $|Perk+perk_rf_bear_down] perk."
        ru = "Персонаж получает навык [Навалиться|Perk+perk_rf_bear_down]."
    }
    {
        // "[$ $|Skill+knock_out], [$ $|Skill+knock_over_skill] and [$ $|Skill+strike_down_skill] have a " + ::MSU.Text.colorPositive("100%") + " chance to inflict [$ $|Skill+stunned_effect] the target if not immune.",
        mode = "pattern"
        en = "[$ $|Skill+knock_out], [$ $|Skill+knock_over_skill] and [$ $|Skill+strike_down_skill] have a <v:val_tag> chance to inflict [$ $|Skill+stunned_effect] the target if not immune."
        ru = "Оглушающие умения получают <v> шанс срабатывания, если противник не обладает невосприимчивостью к [оглушению|Skill+stunned_effect]."
    }
    {
        en = "The Polemace no longer has a penalty for attacking targets directly adjacent."
        ru = "Буздыхан теперь не получает штрафа к попаданию при атаке рядом стоящих целей"
    }
    {
        en = "Master polearms and supporting your allies."
        ru = "Персонаж становится мастером древкового оружия и знает как оказать поддержку союзникам."
    }
    {
        en = "Polearm"
        ru = "Древковое оружие"
        fins = "древковым оружием"
    }
    {
        en = "Gain the [$ $|Perk+perk_rf_bolster] perk."
        ru = "Персонаж получает навык [Содействие|Perk+perk_rf_bolster]."
    }
    {
        // "All skills with two-handed weapons, with a range of 2 tiles, having an [Action Point|Concept.ActionPoints] cost of " + ::MSU.Text.colorNegative("6") + " have their [Action Point|Concept.ActionPoints] cost reduced to " + ::MSU.Text.colorNegative("5") + ".",
        mode = "pattern"
        en = "All skills with two-handed weapons, with a range of 2 tiles, having an [Action Point|Concept.ActionPoints] cost of <v:val_tag> have their [Action Point|Concept.ActionPoints] cost reduced to <v2:val_tag>."
        ru = "У всех умений двуручного оружия с радиусом действия в 2 клетки и затратами [ОД|Concept.ActionPoints] <v>, затраты [ОД|Concept.ActionPoints] снижаются до <v2>."
    }
    {
        // "[$ $|Skill+assault_skill] and [$ $|Skill+smite_skill] with a [$ $|Item+poleaxe] also have their [Action Point|Concept.ActionPoints] cost reduced to " + ::MSU.Text.colorNegative("5") + ".",
        mode = "pattern"
        en = "[$ $|Skill+assault_skill] and [$ $|Skill+smite_skill] with a [$ $|Item+poleaxe] also have their [Action Point|Concept.ActionPoints] cost reduced to <v:val_tag>."
        ru = "Затраты [ОД|Concept.ActionPoints] умений [$ $|Skill+assault_skill] и [$ $|Skill+smite_skill] с [алебардой|Item+poleaxe] также снижены до <v>."
    }
    {
        en = "Polearms no longer have a penalty for attacking targets directly adjacent."
        ru = "Молотило теперь не получают штрафа к попаданию при атаке рядом стоящих целей"
    }
    {
        en = "Master fighting with spears and keeping the enemy at bay."
        ru = "Персонаж становится мастером копья и знает как держать врага на расстоянии."
    }
    {
        en = "Spear"
        ru = "Копьё"
        fins = "копьём"
    }
    {
        en = "[$ $|Skill+spearwall] is no longer disabled once an opponent manages to overcome it. Instead, [$ $|Skill+spearwall] can still be used and continues to give free attacks on any further opponent attempting to enter the [Zone of Control|Concept.ZoneOfControl]"
        ru = "Умение [Стена копий|Skill+spearwall] продолжает действовать и наносить удары всем, кто входит в [зону контроля|Concept.ZoneOfControl], даже если противник смог приблизиться к персонажу с активированным умением"
    }
    {
        // "When starting your [turn|Concept.Turn] with a spear equipped, the first piercing spear attack costs " + ::MSU.Text.colorPositive("no") + " [Action Points|Concept.ActionPoints] and builds " + ::MSU.Text.colorPositive("50%") + " less [Fatigue|Concept.Fatigue]. This expires upon moving from your position if using a two-handed spear, or moving more than 1 tile if using a one-handed spear.",
        mode = "pattern"
        en = "When starting your [turn|Concept.Turn] with a spear equipped, the first piercing spear attack costs <o:tag>no<c:tag> [Action Points|Concept.ActionPoints] and builds <v:val_tag> less [Fatigue|Concept.Fatigue]. This expires upon moving from your position if using a two-handed spear, or moving more than 1 tile if using a one-handed spear."
        ru = "Если персонаж начинает свой [ход|Concept.Turn] с копьём в руке, то его первая колющая атака потратит <o>0<c> [ОД|Concept.ActionPoints] и на <v> меньше [выносливости|Concept.Fatigue]. Действие эффекта заканчивается, если персонаж сдвинется с места, используя двуручное копьё, или если он переместится более чем на 1 клетку, используя одноручное копье."
    }
    {
        en = "The [$ $|Item+spetum] and [$ $|Item+warfork] no longer have a penalty for attacking targets directly adjacent."
        ru = "[Рунка|Item+spetum] и [боевая коса|Item+warfork] теперь не получают штрафа к попаданию при атаке рядом стоящих целей"
    }
    {
        en = "Master the art of swordfighting and using your opponent's mistakes to your advantage."
        ru = "Персонаж становится мастером искусства боя на мечах и знает как превратить ошибки противника в своё преимущество."
    }
    {
        en = "[$ $|Skill+riposte] no longer has a penalty to hitchance."
        ru = "Умение [Контратака|Skill+riposte] теперь не имеет штрафа к шансу попадания."
    }
    {
        // "[$ $|Skill+gash_skill] has a " + ::MSU.Text.colorNegative("50%") + " lower [threshold|Concept.InjuryThreshold] to inflict [injuries|Concept.InjuryTemporary].",
        mode = "pattern"
        en = "[$ $|Skill+gash_skill] has a <v:val_tag> lower [threshold|Concept.InjuryThreshold] to inflict [injuries|Concept.InjuryTemporary]."
        ru = "Умение [Вспарывание|Skill+gash_skill] уменьшает [порог|Concept.InjuryThreshold] нанесения [травм|Concept.InjuryTemporary] на <v>."
    }
    {
        // "[$ $|Skill+split] and [$ $|Skill+swing] no longer have a penalty to hitchance and gain " + ::MSU.Text.colorPositive("+5%") + " chance to hit."
        mode = "pattern"
        en = "[$ $|Skill+split] and [$ $|Skill+swing] no longer have a penalty to hitchance and gain <v:val_tag> chance to hit."
        ru = "Умения [Рассекание|Skill+split] и [Размах|Skill+swing] вместо штрафа получают <v> к шансу на попадание."
    }
    {
        // "Unlocks the [$ $|Skill+rf_passing_step_skill] skill which, immediately after a successful attack, allows you to move one tile ignoring [Zone of Control|Concept.ZoneOfControl] with reduced [Action Point|Concept.ActionPoints] cost but " + ::MSU.Text.colorNegative("+2") + " [Fatigue|Concept.Fatigue] cost.",
        mode = "pattern"
        en = "Unlocks the [$ $|Skill+rf_passing_step_skill] skill which, immediately after a successful attack, allows you to move one tile ignoring [Zone of Control|Concept.ZoneOfControl] with reduced [Action Point|Concept.ActionPoints] cost but <v:val_tag> [Fatigue|Concept.Fatigue] cost."
        ru = "Становится доступным умение [Финт ногами|Skill+rf_passing_step_skill], позволяющее персонажу сразу после атаки и с меньшими затратами [ОД|Concept.ActionPoints], но повышенными на <v> затратами [выносливости|Concept.Fatigue], переместиться на одну клетку игнорируя при этом [зоны контроля|Concept.ZoneOfControl]."
    }
    {
        en = "The target tile for the movement must be adjacent to an enemy."
        ru = "Целевая клетка для перемещения должна находиться рядом с противником."
    }
    {
        en = "Requires a cutting attack from a two-handed or double-gripped sword."
        ru = "Требуется режущая атака двуручным мечом или двуручным хватом."
    }
    {
        en = "Master throwing weapons to wound or kill the enemy before they even get close."
        ru = "Стань мастером метательного оружия, чтобы измотать и уничтожить врага, прежде чем он приблизится."
    }
    {
        en = "Throwing Weapon"
        ru = "Метательное оружие"
    }
    {
        // "Damage is increased by " + ::MSU.Text.colorPositive("30%") + " when attacking at a distance of 2 tiles and by " + ::MSU.Text.colorPositive("20%") + " when attacking at a distance of 3 tiles.",
        mode = "pattern"
        en = "Damage is increased by <v:val_tag> when attacking at a distance of 2 tiles and by <v2:val_tag> when attacking at a distance of 3 tiles."
        ru = "Метательные атаки наносят на <v> больше урона при атаке цели на расстоянии 2-х клеток и на <v2> - на расстоянии 3-х клеток."
    }
    {
        // "Hits from throwing attacks now apply certain debuffs on the target. Piercing type attacks have a " + ::MSU.Text.colorPositive("50%") + " chance to inflict the [$ $|Skill+rf_arrow_to_the_knee_debuff_effect] effect. Cutting type attacks always apply the [$ $|Skill+overwhelmed_effect] effect. Blunt type attacks have a " + ::MSU.Text.colorPositive("50%") + " chance to inflict [$ $|Skill+staggered_effect] and if the target is already [$ $|Skill+staggered_effect], " + ::MSU.Text.colorPositive("100%") + " chance to inflict [$ $|Skill+stunned_effect]."
        mode = "pattern"
        en = "Hits from throwing attacks now apply certain debuffs on the target. Piercing type attacks have a <v:val_tag> chance to inflict the [$ $|Skill+rf_arrow_to_the_knee_debuff_effect] effect. Cutting type attacks always apply the [$ $|Skill+overwhelmed_effect] effect. Blunt type attacks have a <v2:val_tag> chance to inflict [$ $|Skill+staggered_effect] and if the target is already [$ $|Skill+staggered_effect], <v3:val_tag> chance to inflict [$ $|Skill+stunned_effect]."
        ru = "Попадания метательных атак теперь накладывают на цель определённые штрафы. Колющие атаки имеют <v> шанс наложить эффект [Стрела в колене|Skill+rf_arrow_to_the_knee_debuff_effect]. Режущие атаки всегда накладывают эффект [Подавлен|Skill+overwhelmed_effect]. Дробящие атаки имеют <v2> шанс наложить эффект [Ошеломление|Skill+staggered_effect], а если цель уже [ошеломлена|Skill+staggered_effect], <v3> шанс наложить эффект [Оглушение|Skill+stunned_effect]"
    }
    // en = "Student"
    {
        en = "Everything can be learned if you put your mind to it."
        ru = "Всё можно изучить, если прикладывать усилия."
    }
    {
        en = "At the eleventh character level, you gain an additional perk point and this perk becomes inert."
        ru = "По достижении одиннадцатого уровня персонаж получит дополнительный навык, а этот станет неактивным."
    }
    {
        en = "Playing the 'Manhunters' origin, your indebted get the perk point refunded at the seventh character level."
        ru = "При выборе происхождения 'Погонщики рабов' непрощённые получат дополнительный навык на седьмом уровне."
    }
    {
        // "Gain additional " + ::MSU.Text.colorPositive("20%") + " experience from battle."
        mode = "pattern"
        en = "Gain additional <v:val_tag> experience from battle."
        ru = "Персонаж с навыком 'Ученик' получает дополнительно <v> опыта за бой"
    }
    {
        mode = "pattern"
        en = "<o:tag>This perk cannot be refunded.<c:tag>"
        ru = "<o>Этот навык не может быть возмещён.<c>"
    }
    // en = "Gifted"
    {
        en = "Mercenary life comes easy when you're naturally gifted."
        ru = "Одарённому наёмнику живётся легче."
    }
    {
        en = "Instantly gain a levelup to increase this character's attributes with maximum rolls, but without talents."
        ru = "Персонаж моментально получит уровень, позволяющий увеличить его характеристики на максимально возможное значение без учёта талантов."
    }
    // en = "Nimble"
    {
        en = "Specialize in light armor! By nimbly dodging or deflecting blows, convert any hits to glancing hits."
        ru = "Стань специалистом по лёгкой броне! Ловко уклоняясь или отклоняя удары, превращайте все попадания в скользящие."
    }
    {
        // "Damage to [Hitpoints|Concept.Hitpoints] is reduced by " + ::MSU.Text.colorPositive("50%") + " and that to armor by " + ::MSU.Text.colorPositive("25%") + ".",
        mode = "pattern"
        en = "Damage to [Hitpoints|Concept.Hitpoints] is reduced by <v:val_tag> and that to armor by <v2:val_tag>."
        ru = "Урон по [ОЗ|Concept.Hitpoints] снижается на <v>, а по броне - на <v2>."
    }
    {
        en = "The bonus drops exponentially when wearing head and body armor whose total penalty to [Maximum Fatigue|Concept.MaximumFatigue] exceeds 15 and is more than 15% of your [Base|Concept.BaseAttribute] [Maximum Fatigue|Concept.Fatigue] including the effects of [traits|Concept.Trait] and [permanent injuries|Concept.InjuryPermanent]."
        ru = "Бонус экспоненциально снижается с ростом штрафа к [выносливости|Concept.MaximumFatigue] от доспехов и шлема, если штраф превышает 15 единиц и если он больше 15% от [базовой|Concept.BaseAttribute] [максимальной выносливости|Concept.Fatigue] персонажа, включая эффекты от [черт|Concept.Trait] и [постоянных травм|Concept.InjuryPermanent]."
    }
    {
        en = "Does not affect damage from mental attacks or status effects, but can help to avoid receiving them."
        ru = "Не влияет на урон от ментальных атак или эффектов состояния, но может помочь избежать их получения."
    }
    {
        // "When attacking a target against whom you have a [Reach Disadvantage|Concept.ReachAdvantage], reduce this disadvantage by " + ::MSU.Text.colorPositive(1) + " if your [Initiative|Concept.Initiative] is greater than that of your target."
        mode = "pattern"
        en = "When attacking a target against whom you have a [Reach Disadvantage|Concept.ReachAdvantage], reduce this disadvantage by <v:val_tag> if your [Initiative|Concept.Initiative] is greater than that of your target."
        ru = "При атаке цели, против которой у персонажа есть [недостаток досягаемости|Concept.ReachAdvantage], та уменьшается на <v>, если [инициатива|Concept.Initiative] персонажа больше вражеской."
    }
    {
        en = "[$ $|Perk+perk_brawny] does not affect this perk."
        ru = "[Двужильный|Perk+perk_brawny] не влияет на этот навык."
    }
    {
        en = "Cannot be learned if you have [$ $|Perk+perk_rf_poise] or [$ $|Perk+perk_battle_forged]."
        ru = "Невозможно выучить, если у персонажа есть навык [Пластичность|Perk+perk_rf_poise] или [Закалённый в боях|Perk+perk_battle_forged]"
    }
    // en = "Overwhelm"
    {
        en = "Learn to take advantage of your high [Initiative|Concept.Initiative] and prevent the enemy from attacking effectively by overwhelming them with your attacks!"
        ru = "Персонаж обучается использовать преимущества высокой [инициативы|Concept.Initiative] для подавления противников, лишая их концентрации и вынуждая совершать ошибки в нападении."
    }
    {
        // "With every attack, hit or miss, against an opponent that acts after you in the current round, inflict the [$ $|Skill+overwhelmed_effect] status effect which lowers both [Melee Skill|Concept.MeleeSkill] and [Ranged Skill|Concept.RangeSkill] by " + ::MSU.Text.colorNegative("-10%") + " for one [turn|Concept.Turn].",
        mode = "pattern"
        en = "With every attack, hit or miss, against an opponent that acts after you in the current round, inflict the [$ $|Skill+overwhelmed_effect] status effect which lowers both [Melee Skill|Concept.MeleeSkill] and [Ranged Skill|Concept.RangeSkill] by <v:val_tag> for one [turn|Concept.Turn]."
        ru = "Каждая атака по противнику, который будет действовать после персонажа в текущем ходу, успешная или нет, накладывает на него эффект [Подавлен|Skill+overwhelmed_effect], который снижает на <v> [навык ближнего боя|Concept.MeleeSkill] и [навык дальнего боя|Concept.RangeSkill] на один [ход|Concept.Turn]"
    }
    {
        en = "The effect stacks with each attack, up to a maximum of 7 times, and can be applied to multiple targets at once with a single attack."
        ru = "Эффект суммируется с каждой атакой вплоть до максимума в 7 уровней, и может быть применён за один удар сразу к нескольким целям."
    }
    // en = "Pathfinder"
    {
        en = "Learn to move on difficult terrain."
        ru = "Научитесь передвигаться по труднопроходимой местности."
    }
    {
        // "[Action Point|Concept.ActionPoints] costs for movement on all terrain is reduced by " + ::MSU.Text.colorPositive("1") + " to a minimum of 2 [Action Points|Concept.ActionPoints] per tile, and [Fatigue|Concept.Fatigue] cost is reduced to half.",
        mode = "pattern"
        en = "[Action Point|Concept.ActionPoints] costs for movement on all terrain is reduced by <v:val_tag> to a minimum of 2 [Action Points|Concept.ActionPoints] per tile, and [Fatigue|Concept.Fatigue] cost is reduced to half."
        ru = "Персонажу с этим навыком понадобится на <v> [ОД|Concept.ActionPoints] меньше при передвижении по любой местности вплоть до минимума в 2 [ОД|Concept.ActionPoints] за клетку, а затраты [выносливости|Concept.Fatigue] снижены в 2 раза"
    }
    {
        en = "Changing height levels also has no additional [Action Point|Concept.ActionPoints] cost anymore."
        ru = "Смена высоты теперь не требует дополнительных затрат [ОД|Concept.ActionPoints]."
    }
    {
        en = "Fastest hands in the West."
        ru = "Самые быстрые руки на западе."
    }
    {
        en = "Swapping any item in battle becomes a free action with no [Action Point|Concept.ActionPoints] cost once every [turn|Concept.Turn]."
        ru = "Смена любого предмета в бою происходит без затрат [ОД|Concept.ActionPoints] один раз за [ход|Concept.Turn]"
    }
    {
        en = "Does not work when swapping a shield, or when swapping from one Two-Handed melee weapon to another Two-Handed melee weapon."
        ru = "Не работает при смене щита или при смене одного двуручного оружия ближнего боя на другое подобное."
    }
    {
        en = "Does not stack with other free swap skills."
        ru = "Не суммируется с другими навыками обмена предметов."
    }
    {
        en = "Learn to better deflect hits to the side instead of blocking them head on."
        ru = "Научись уводить удары в сторону, а не блокировать их в лоб."
    }
    {
        en = "Shield"
        ru = "Щит"
    }
    {
        // "The shield defense bonus is increased by " + ::MSU.Text.colorPositive("25%") + ". This also applies to the additional defense bonus of the [$ $|Skill+shieldwall] skill.",
        mode = "pattern"
        en = "The shield defense bonus is increased by <v:val_tag>. This also applies to the additional defense bonus of the [$ $|Skill+shieldwall] skill."
        ru = "Бонус защиты щитом увеличен на <v>. Это также относится к дополнительному бонусу к защите от умения [Стена щитов|Skill+shieldwall]."
    }
    {
        // "The drop in shield defense bonus at maximum [fatigue|Concept.Fatigue] is reduced from " + ::MSU.Text.colorNegative("50%") + " to " + ::MSU.Text.colorNegative("25%") + ".",
        mode = "pattern"
        en = "The drop in shield defense bonus at maximum [fatigue|Concept.Fatigue] is reduced from <v:val_tag> to <v2:val_tag>."
        ru = "Снижение бонуса к защите щита при полной потере [выносливости|Concept.Fatigue] уменьшено с <v> до <v2>."
    }
    {
        en = "Missed attacks against you no longer increase your [Fatigue|Concept.Fatigue]."
        ru = "Промахи врагов по персонажу больше не увеличивают его [усталость|Concept.Fatigue]"
    }
    {
        en = "Unlocks the [$ $|Skill+rf_cover_ally_skill] skill which allows you to target an ally to allow them to move 1 tile ignoring [Zone of Control|Concept.ZoneOfControl] on their [turn|Concept.Turn] while improving their position in the turn order in the next [round|Concept.Round]."
        ru = "Становится доступным умение [Прикрыть союзника|Skill+rf_cover_ally_skill], позволяющее союзному персонажу в свой [ход|Concept.Turn] переместиться на 1 клетку, игнорируя [зоны контроля|Concept.ZoneOfControl] противников, одновременно улучшая свою позицию в очерёдности действий следующего [хода боя|Concept.Round]"
    }
    {
        en = "'I can take it!'"
        ru = "'Я выдержу!'"
    }
    {
        en = "Hits to the head no longer cause critical damage to this character, which also lowers the risk of sustaining debilitating head [injuries|Concept.Injury] significantly."
        ru = "Удары по голове больше не наносят критического урона этому персонажу, что также значительно снижает риск получения ослабляющих [травм|Concept.Injury] головы."
    }
    {
        en = "Curiosity may have killed the cat but it sure took awhile."
        ru = "Любопытство, может, и сгубило кошку - но времени на это ушло немало."
    }
    {
        en = "Once per battle, upon receiving a killing blow, survive instead with a few [Hitpoints|Concept.Hitpoints] left and have all damage over time effects (e.g. [$ $|Skill+bleeding_effect], [$ $|Skill+spider_poison_effect]) cured."
        ru = "Один раз за бой, получив добивающий удар, персонаж выживет с несколькими [ОЗ|Concept.Hitpoints]. Все отрицательные эффекты наносящие урон, такие как ([кровотечение|Skill+bleeding_effect] и [отравление|Skill+spider_poison_effect]), при этом излечиваются."
    }
    {
        en = "Upon triggering, gain [$ $|Skill+nine_lives_effect] until the start of your next [turn|Concept.Turn]."
        ru = "После срабатывания персонаж получает эффект [Усиленные рефлексы|Skill+nine_lives_effect] до начала следующего [хода|Concept.Turn]"
    }
    // en = "Brawny"
    {
        en = "Wear your armor like a tortoise wears its shell."
        ru = "Облачись в свой доспех подобно панцирю черепахи."
    }
    {
        // "The fatigue and initiative penalty from wearing armor and helmet is reduced by " + ::MSU.Text.colorNegative("30%") + "."
        mode = "pattern"
        en = "The fatigue and initiative penalty from wearing armor and helmet is reduced by <v:val_tag>."
        ru = "Штраф к выносливости и инициативе от надетых доспехов и шлема сокращается на <v>."
    }
    {
        en = "Throw nets in a way that perfectly billows around your targets."
        ru = "Умело забрасывайте сеть, опутывая ей врагов."
    }
    {
        en = "Throwing Net"
        ru = "Метательная сеть"
    }
    {
        en = "You can [$ $|Skill+throw_net] one further tile away up to a maximum of 3 tiles."
        ru = "Можно [бросать сети|Skill+throw_net] на одну клетку дальше, максимум на 3 клетки."
    }
    {
        // "Enemies [$ $|Skill+net_effect] by you at a distance of 2 or fewer tiles have a " + ::MSU.Text.colorNegative("50%") + " increased [Action Point|Concept.ActionPoints] cost for using the [$ $|Skill+break_free_skill] skill."
        mode = "pattern"
        en = "Enemies [$ $|Skill+net_effect] by you at a distance of 2 or fewer tiles have a <v:val_tag> increased [Action Point|Concept.ActionPoints] cost for using the [$ $|Skill+break_free_skill] skill."
        ru = "У врагов, [пойманных в сеть|Skill+net_effect] этим персонажем на расстоянии одной или двух клеток, на <v> увеличиваются затраты [ОД|Concept.ActionPoints] при использовании умения [Освобождение|Skill+break_free_skill]."
    }
    {
        en = "Unlocks the [$ $|Skill+rf_net_pull_skill] skill that allows you to pull a target and [net|Skill+net_effect] it."
        ru = "Становится доступным умение [Притянуть сеть|Skill+rf_net_pull_skill], позволяющее [поймать в сеть|Skill+net_effect] противника и притянуть его поближе."
    }
    {
        en = "It is our destiny!"
        ru = "Это наша судьба!"
    }
    {
        // "Receive a [morale check|Concept.Morale] at the start of every [turn|Concept.Turn] if you are [Confident|Concept.Morale] and if successful, gain a stack, up to a maximum of 4. For each stack, [Resolve|Concept.Bravery], [Melee Skill|Concept.MeleeSkill], [Ranged Skill|Concept.RangeSkill], [Melee Defense|Concept.MeleeDefense] and [Ranged Defense|Concept.RangeDefense] are increased by " + ::MSU.Text.colorPositive("5%") + ".",
        mode = "pattern"
        en = "Receive a [morale check|Concept.Morale] at the start of every [turn|Concept.Turn] if you are [Confident|Concept.Morale] and if successful, gain a stack, up to a maximum of 4. For each stack, [Resolve|Concept.Bravery], [Melee Skill|Concept.MeleeSkill], [Ranged Skill|Concept.RangeSkill], [Melee Defense|Concept.MeleeDefense] and [Ranged Defense|Concept.RangeDefense] are increased by <v:val_tag>."
        ru = "В начале каждого [хода|Concept.Turn] запускается [проверка боевого духа|Concept.Morale] для персонажа с [решительным|Concept.Morale] боевым духом. Если проверка успешна, то персонаж получает уровень эффекта, максимум 4 уровня. За каждый уровень эффекта, [решимость|Concept.Bravery], [навык ближнего боя|Concept.MeleeSkill], [навык дальнего боя|Concept.RangeSkill], [защита в ближнем бою|Concept.MeleeDefense] и [защита в дальнем бою|Concept.RangeDefense] увеличиваются на <v>."
    }
    {
        // "Lose " + ::MSU.Text.colorNegative(1) + " stack upon ending a [turn|Concept.Turn] without having attacked.",
        mode = "pattern"
        en = "Lose <v:val_tag> stack upon ending a [turn|Concept.Turn] without having attacked."
        ru = "Эффект уменьшается на <v> уровень в конце [хода|Concept.Turn], если персонаж не нанёс удара."
    }
    {
        en = "Lose all stacks immediately upon losing Confident [morale|Concept.Morale]."
        ru = "Нельзя накопить больше, чем 4 уровня эффекта."
    }
    {
        en = "Captain told you to focus on the basics, trying fancy stuff is only going to get you killed!"
        ru = "Командир велел тебе сосредоточиться на основах, всевозможные выкрутасы тебя просто убьют!"
    }
    {
        en = "Gain 2 perk points."
        ru = "Персонаж получает 2 очка навыков."
    }
    {
        // "Drop your [perk tier|Concept.PerkTier] down to " + ::MSU.Text.colorNegative(2) + "."
        mode = "pattern"
        en = "Drop your [perk tier|Concept.PerkTier] down to <v:val_tag>."
        ru = "[Уровень навыка|Concept.PerkTier] снижается до <v>."
    }
    {
        en = "Gain increased speed and endurance by balancing your armor and mobility."
        ru = "Получи повышенную скорость и выносливость, найдя идеальный баланс защиты и подвижности."
    }
    {
        // "The penalty to [Initiative|Concept.Initiative] from head and body armor is reduced by " + ::MSU.Text.colorPositive("30%") + ".",
        mode = "pattern"
        en = "The penalty to [Initiative|Concept.Initiative] from head and body armor is reduced by <v:val_tag>."
        ru = "Снижает штраф к [инициативе|Concept.Initiative] от шлема и доспеха на <v>."
    }
    {
        // "At all times your [Initiative|Concept.Initiative] is reduced only by " + ::MSU.Text.colorPositive("50%") + " of accumulated [Fatigue|Concept.Fatigue], instead of all of it.",
        mode = "pattern"
        en = "At all times your [Initiative|Concept.Initiative] is reduced only by <v:val_tag> of accumulated [Fatigue|Concept.Fatigue], instead of all of it."
        ru = "[Инициатива|Concept.Initiative] снижается только на <v> накопленной [усталости|Concept.Fatigue] вместо обычных 100%."
    }
    {
        en = "Stacks [multiplicatively|Concept.StackMultiplicatively] with the [$ $|Perk+perk_relentless] perk."
        ru = "Складывается [мультипликативно|Concept.StackMultiplicatively] с навыком [Упорный|Perk+perk_relentless]."
    }
    {
        en = "On to the next!"
        ru = "Переходим к следующему!"
    }
    {
        // "Once per [turn|Concept.Turn], killing an opponent reduces current [Fatigue|Concept.Fatigue] by " + ::MSU.Text.colorPositive("10%") + " of [Base|Concept.BaseAttribute] [Maximum Fatigue|Concept.MaximumFatigue]."
        mode = "pattern"
        en = "Once per [turn|Concept.Turn], killing an opponent reduces current [Fatigue|Concept.Fatigue] by <v:val_tag> of [Base|Concept.BaseAttribute] [Maximum Fatigue|Concept.MaximumFatigue]."
        ru = "Один раз за [ход|Concept.Turn] убийство противника уменьшает текущую [усталость|Concept.Fatigue] на <v> от [базовой|Concept.BaseAttribute] [максимальной выносливости|Concept.MaximumFatigue]."
    }
    {
        en = "'Give their 'ed a nice knock, then move in for the kill!'"
        ru = "'Хорошенько врежь ему, а затем добей!'"
    }
    {
        // "Gain " + ::MSU.Text.colorPositive("+15%") + " chance to hit the head and " + ::MSU.Text.colorPositive("33%") + " reduced [threshold|Concept.InjuryThreshold] to inflict [injuries|Concept.InjuryTemporary] when attacking a [$ $|Skill+rf_rattled_effect], [$ $|Skill+stunned_effect], [$ $|Skill+dazed_effect], [$ $|Skill+net_effect], [$ $|Skill+sleeping_effect], [$ $|Skill+staggered_effect], [$ $|Skill+web_effect], or [$ $|Skill+rooted_effect] target."
        mode = "pattern"
        en = "Gain <v:val_tag> chance to hit the head and <v2:val_tag> reduced [threshold|Concept.InjuryThreshold] to inflict [injuries|Concept.InjuryTemporary] when attacking a [$ $|Skill+rf_rattled_effect], [$ $|Skill+stunned_effect], [$ $|Skill+dazed_effect], [$ $|Skill+net_effect], [$ $|Skill+sleeping_effect], [$ $|Skill+staggered_effect], [$ $|Skill+web_effect], or [$ $|Skill+rooted_effect] target."
        ru = "Персонаж получает <v> к шансу попадания в голову, а при атаке [потерявшего равновесие|Skill+rf_rattled_effect], [оглушённого|Skill+stunned_effect], [с выбитым духом|Skill+dazed_effect], [пойманного в сеть|Skill+net_effect], [уснувшего|Skill+sleeping_effect], [ошеломлённого|Skill+staggered_effect], [оплетённого паутиной|Skill+web_effect] или [обездвиженного|Skill+rooted_effect] противника [порог|Concept.InjuryThreshold] нанесения [травм|Concept.InjuryTemporary] уменьшается на <v2>."
    }
    {
        en = "Unleash the beast within!"
        ru = "Дай волю внутреннему зверю!"
    }
    {
        en = "Unlocks the [$ $|Skill+rf_bestial_vigor_skill] skill which can be used to reduce [Fatigue|Concept.Fatigue] and gain [Action Points|Concept.ActionPoints] during combat."
        ru = "Становится доступным умение [Звериная суть|Skill+rf_bestial_vigor_skill], которое можно использовать для снижения [усталости|Concept.Fatigue] и получения [ОД|Concept.ActionPoints] во время боя."
    }
    {
        en = "Like splitting butter!"
        ru = "Как нож по маслу!"
    }
    {
        en = "Melee Attack"
        ru = "Атака в ближнем бою"
    }
    {
        en = "Unlocks the [$ $|Skill+rf_between_the_eyes_skill] skill."
        ru = "Становится доступным умение [Промеж глаз|Skill+rf_between_the_eyes_skill]."
    }
    {
        en = "Striking when an enemy is distracted allows this character to aim for the vulnerable bits!"
        ru = "Нанесение ударов, когда враг отвлечён, позволяет этому персонажу целиться в уязвимые места!"
    }
    {
        en = "Piercing Attack with Dagger"
        ru = "Колющая атака с кинжалом"
    }
    {
        // "Attacks against [surrounded|Concept.Surrounding] targets deal " + ::MSU.Text.colorPositive("10%") + " more damage and have " + ::MSU.Text.colorPositive("+10%") + " armor penetration per character surrounding the target."
        mode = "pattern"
        en = "Attacks against [surrounded|Concept.Surrounding] targets deal <v:val_tag> more damage and have <v2:val_tag> armor penetration per character surrounding the target."
        ru = "Атаки против [окружённых|Concept.Surrounding] противников наносят на <v> больше урона и <v2> урона, проходящего сквозь броню, за каждого союзного персонажа, окружившего цель."
    }
    {
        en = "It will be over in a flash!"
        ru = "Всё закончится в мгновение ока!"
    }
    {
        en = "When surrounded by carnage, you feel revitalized and right at home!"
        ru = "В гуще резни персонаж чувствует себя как дома!"
    }
    {
        // "After inflicting a fatality, gain " + ::MSU.Text.colorPositive("2") + " stacks of Bloodlust, up to a maximum of 2 stacks.",
        plural = "v"
        en = "After inflicting a fatality, gain <v:val_tag> stacks of Bloodlust, up to a maximum of 2 stacks."
        n1 = "После [смертельного удара|Concept.Fatality] персонаж получает <v> уровень эффекта [Жажда крови|Perk+perk_rf_bloodlust], но не больше 2."
        n2 = "После [смертельного удара|Concept.Fatality] персонаж получает <v> уровня эффекта [Жажда крови|Perk+perk_rf_bloodlust], но не больше 2."
        n5 = "После [смертельного удара|Concept.Fatality] персонаж получает <v> уровней эффекта [Жажда крови|Perk+perk_rf_bloodlust], но не больше 2."
    }
    {
        // "For each stack [Resolve|Concept.Bravery], [Initiative|Concept.Initiative] and [Fatigue Recovery|Concept.FatigueRecovery] rate are increased by " + ::MSU.Text.colorPositive("15%") + " stacking [additively|Concept.StackAdditively].",
        mode = "pattern"
        en = "For each stack [Resolve|Concept.Bravery], [Initiative|Concept.Initiative] and [Fatigue Recovery|Concept.FatigueRecovery] rate are increased by <v:val_tag> stacking [additively|Concept.StackAdditively]."
        ru = "За каждый уровень эффекта [решимость|Concept.Bravery], [инициатива|Concept.Initiative] и величина [восстановления выносливости|Concept.FatigueRecovery] персонажа увеличивается на <v> при [аддитивном|Concept.StackAdditively] росте бонуса"
    }
    {
        // "You lose " + ::MSU.Text.colorNegative("1") + " stack at the start of every [turn|Concept.Turn]."
        mode = "pattern"
        en = "You lose <v:val_tag> stack at the start of every [turn|Concept.Turn]."
        ru = "Персонаж теряет <v> уровень эффекта в начале каждого [хода|Concept.Turn]"
    }
    {
        en = "'You shall do it!'"
        ru = "'Ты справишься!'"
    }
    {
        en = "Take your time and strike true!"
        ru = "Не торопись - бей наверняка!"
    }
    {
        // "Deal " + ::MSU.Text.colorPositive("20%") + " more damage against anyone who has not started their [turn|Concept.Turn] yet in the current [round|Concept.Round]."
        mode = "pattern"
        en = "Deal <v:val_tag> more damage against anyone who has not started their [turn|Concept.Turn] yet in the current [round|Concept.Round]."
        ru = "Наносит на <v> больше урона всем противникам, ещё не сделавшим свой [ход|Concept.Turn] в текущем [ходе боя|Concept.Round]"
    }
    {
        // "[Initiative|Concept.Initiative] is reduced by " + ::MSU.Text.colorNegative("20%") + "."
        mode = "pattern"
        en = "[Initiative|Concept.Initiative] is reduced by <v:val_tag>."
        ru = "[Инициатива|Concept.Initiative] уменьшается на <v>."
    }
    {
        en = "Fighting dirty? We call that winning."
        ru = "Грязная борьба? Мы называем это победой."
    }
    {
        en = "Unlocks the [$ $|Skill+rf_cheap_trick_skill] skill which increases the hitchance of your next attack but reduces its damage."
        ru = "Становится доступным умение [Дешёвый трюк|Skill+rf_cheap_trick_skill], которое увеличивает шанс попадания следующей атаки, но уменьшает её урон."
    }
    {
        en = "Like wheat before a scythe!"
        ru = "Как колосья под косой!"
    }
    {
        en = "Melee AOE Attack"
        ru = "Атака по области ближнего боя"
    }
    {
        // "Melee [AOE|Concept.AOE] attacks gain " + ::MSU.Text.colorPositive("+10%") + " chance to hit and deal " + ::MSU.Text.colorPositive("10%") + " increased damage."
        mode = "pattern"
        en = "Melee [AOE|Concept.AOE] attacks gain <v:val_tag> chance to hit and deal <v2:val_tag> increased damage."
        ru = "Атаки ближнего боя [по области|Concept.AOE] получают <v> к шансу попадания и наносят увеличенный на <v2> урон."
    }
    {
        en = "Your battle brothers feel confident when you're there backing them up!"
        ru = "Боевые братья чувствуют себя увереннее, когда вы их поддерживаете!"
    }
    {
        en = "Weapon with 6 or more [Reach|Concept.Reach]"
        ru = "Оружие с 6 или более [досягаемостью|Concept.Reach]"
    }
    {
        en = "While not [engaged in melee|Concept.ZoneOfControl], whenever you attack, hit or miss, trigger a Positive [Morale Check|Concept.Morale] for adjacent members of your company who are not [fleeing|Concept.Morale]."
        ru = "Пока персонаж не [вовлечён в ближний бой|Concept.ZoneOfControl], всякий раз при его атаке, успешной или нет, запускается положительная проверка [боевого духа|Concept.Morale] для рядом стоящих братьев вашего отряда, если они не [бегут с поля боя|Concept.Morale]."
    }
    {
        en = "Snap, crunch, crumble. Music to your ears!"
        ru = "Треск, хруст, чавкание - музыка для ушей!"
    }
    {
        en = "Blunt Attack with Mace"
        ru = "Дробящая атака с булавой"
    }
    {
        // "Attacks that do at least " + ::MSU.Text.colorNegative(::Const.Combat.MinDamageToApplyBleeding) + " damage to [Hitpoints|Concept.Hitpoints] and apply a valid [status effect|Concept.StatusEffect] or are against characters with a valid [status effect|Concept.StatusEffect] have a chance to inflict an [injury|Concept.Injury]. This chance is " + ::MSU.Text.colorPositive("100%") + " for two-handed maces and " + ::MSU.Text.colorPositive("50%") + " for one-handed maces.",
        mode = "pattern"
        en = "Attacks that do at least <v:val_tag> damage to [Hitpoints|Concept.Hitpoints] and apply a valid [status effect|Concept.StatusEffect] or are against characters with a valid [status effect|Concept.StatusEffect] have a chance to inflict an [injury|Concept.Injury]. This chance is <v2:val_tag> for two-handed maces and <v3:val_tag> for one-handed maces."
        ru = "Атаки, наносящие <v> и более урона по [ОЗ|Concept.Hitpoints] и накладывающие на цель определённые [эффекты|Concept.StatusEffect] или направленные против целей, которые уже имеют эти [эффекты|Concept.StatusEffect], могут с некоторым шансом нанести [травму|Concept.Injury]. Для двуручных булав шанс составляет <v2>, для одноручных булав шанс составляет <v3>."
    }
    {
        en = "If the damage was sufficient to inflict an [injury|Concept.Injury], it inflicts an additional [injury|Concept.Injury]."
        ru = "Если повреждение было достаточным для нанесения [травмы|Concept.Injury], оно наносит дополнительную [травму|Concept.Injury]"
    }
    {
        en = "In a single turn, cannot trigger more than once on the same target."
        ru = "За один ход не может срабатывать более одного раза на одну и ту же цель."
    }
    {
        en = "Valid status effects include: [$ $|Skill+stunned_effect], [$ $|Skill+net_effect], [$ $|Skill+web_effect], [$ $|Skill+rooted_effect], [$ $|Skill+sleeping_effect]."
        ru = "К таким эффектам относятся: [Оглушён|Skill+stunned_effect], [Пойман в сеть|Skill+net_effect] [Оплетён паутиной|Skill+web_effect], [Обездвижен|Skill+rooted_effect] и [Сон|Skill+sleeping_effect]"
    }
    {
        en = "Did you say stop?"
        ru = "Ты сказал остановиться?"
    }
    {
        // "Attacks against characters with a lower [morale|Concept.Morale] than you deal " + ::MSU.Text.colorPositive("10%") + " more damage per level of [morale|Concept.Morale] difference."
        mode = "pattern"
        en = "Attacks against characters with a lower [morale|Concept.Morale] than you deal <v:val_tag> more damage per level of [morale|Concept.Morale] difference."
        ru = "Атаки против целей с более низким [боевым духом|Concept.Morale], чем у персонажа, наносят на <v> больше урона за каждый уровень разницы [боевого духа|Concept.Morale]."
    }
    {
        en = "'Not much to be afraid of behind a suit of plate!'"
        ru = "'Мне нечего бояться в этом доспехе!'"
    }
    {
        // "Gain " + ::MSU.Text.colorPositive("5%") + " of your current combined head and body armor durability as [Resolve|Concept.Bravery] during [morale checks|Concept.Morale]. This is doubled against negative [morale checks|Concept.Morale].",
        mode = "pattern"
        en = "Gain <v:val_tag> of your current combined head and body armor durability as [Resolve|Concept.Bravery] during [morale checks|Concept.Morale]. This is doubled against negative [morale checks|Concept.Morale]."
        ru = "[Решимость|Concept.Bravery] увеличивается на <v> от текущей суммарной прочности надетых доспехов и шлема в ходе [проверки боевого духа|Concept.Morale]. Этот бонус удваивается при негативных [проверках боевого духа|Concept.Morale]."
    }
    {
        en = "Does nothing against mental attacks."
        ru = "Не влияет на ментальные атаки."
    }
    {
        en = "Years of combat training have given you insight into the most efficient way of carrying yourself on the battlefield."
        ru = "Годы боевой подготовки дали вам представление о наиболее эффективном поведении на поле боя."
    }
    {
        // "[Fatigue|Concept.Fatigue] cost of skills is reduced by " + ::MSU.Text.colorPositive("20%") + "."
        mode = "pattern"
        en = "[Fatigue|Concept.Fatigue] cost of skills is reduced by <v:val_tag>."
        ru = "Накопление [усталости|Concept.Fatigue] при использовании умений снижается на <v>."
    }
    {
        en = "Faster!"
        ru = "Пошевеливайтесь!"
    }
    {
        en = "Triggers the [$ $|Skill+rf_centurion_command_effect] effect for allied skeletons up to 6 tiles away."
        ru = "Союзные скелеты на расстоянии до 6 клеток получают эффект [Под командованием центуриона|Skill+rf_centurion_command_effect]."
    }
    {
        en = "The good ole' one-two."
        ru = "Старый добрый 'раз-два'."
    }
    {
        // "Using any skill that costs [Action Points|Concept.ActionPoints] reduces the [Action Point|Concept.ActionPoints] cost of all skills by " + ::MSU.Text.colorPositive("1") + " to a minimum of 3.",
        mode = "pattern"
        en = "Using any skill that costs [Action Points|Concept.ActionPoints] reduces the [Action Point|Concept.ActionPoints] cost of all skills by <v:val_tag> to a minimum of 3."
        ru = "Использование любого умения с затратами [ОД|Concept.ActionPoints] уменьшает затраты [ОД|Concept.ActionPoints] всех умений на <v>, до минимума в 3 [ОД|Concept.ActionPoints]."
    }
    {
        en = "The effect expires upon using any non-free skill, [waiting|Concept.Wait] or ending your [turn|Concept.Turn]."
        ru = "Действие эффекта заканчивается при использовании любого небесплатного умения, после [ожидания|Concept.Wait] или завершения [хода|Concept.Turn]."
    }
    {
        en = "A strike to the head from this character means goodnight!"
        ru = "Получив удар по голове от этого персонажа - вы проспите всю ночь!"
    }
    {
        en = "Hits to the head with one-handed maces [stun|Skill+stunned_effect] for 1 [turn|Concept.Turn] if the target is already [$ $|Skill+dazed_effect] or if the attack inflicts [$ $|Skill+dazed_effect]. Otherwise inflict [$ $|Skill+dazed_effect] for 1 [turn|Concept.Turn] instead."
        ru = "Удары по голове одноручными булавами [оглушают|Skill+stunned_effect] цель на 1 [ход|Concept.Turn], если у цели уже [Выбит дух|Skill+dazed_effect] или если атака наносит эффект [Выбит дух|Skill+dazed_effect]. В противном случае вместо этого накладывается эффект [Выбит дух|Skill+dazed_effect] на 1 [ход|Concept.Turn]."
    }
    {
        en = "Hits to the head with two-handed maces [stun|Skill+stunned_effect] the target for 1 [turn|Concept.Turn]."
        ru = "Попадания двуручными булавами по голове противника накладывают на него эффект [Оглушение|Skill+stunned_effect] на 1 [ход|Concept.Turn]."
    }
    {
        en = "Fight in formation!"
        ru = "Держать строй!"
    }
    {
        en = "Triggers the [$ $|Skill+rf_decanus_command_effect] effect for allied skeletons up to 4 tiles away."
        ru = "Союзные скелеты на расстоянии до 4 клеток получают эффект [Под командованием декана|Skill+rf_decanus_command_effect]."
    }
    {
        en = "There is no time to wait!"
        ru = "Нет времени ждать!"
    }
    {
        en = "Gain a stack whenever you end your [turn|Concept.Turn] without having used [Wait|Concept.Wait], up to a maximum of 3 stacks."
        ru = "Персонаж получает 1 уровень эффекта при каждом завершении своего [хода|Concept.Turn] без использования [ожидания|Concept.Wait], вплоть до максимума в 3 уровня."
    }
    {
        // "[Resolve|Concept.Bravery] and [Initiative|Concept.Initiative] are both increased by " + ::MSU.Text.colorPositive("15%") + " while you have at least 1 stack.",
        mode = "pattern"
        en = "[Resolve|Concept.Bravery] and [Initiative|Concept.Initiative] are both increased by <v:val_tag> while you have at least 1 stack."
        ru = "[Решимость|Concept.Bravery] и [инициатива|Concept.Initiative] увеличены на <v>, пока есть хотя бы один уровень эффекта."
    }
    {
        // "Skills build up " + ::MSU.Text.colorPositive("15%") + " less [Fatigue|Concept.Fatigue] while you have at least 2 stacks.",
        mode = "pattern"
        en = "Skills build up <v:val_tag> less [Fatigue|Concept.Fatigue] while you have at least 2 stacks."
        ru = "Умения затрачивают на <v> меньше [выносливости|Concept.Fatigue], пока у персонажа есть хотя бы 2 уровня эффекта."
    }
    {
        // "Deal " + ::MSU.Text.colorPositive("15%") + " more damage while you have 3 stacks.",
        mode = "pattern"
        en = "Deal <v:val_tag> more damage while you have 3 stacks."
        ru = "Наносит на <v> больше урона при наличии 3-х уровней эффекта."
    }
    {
        en = "You lose all stacks if you use [Wait|Concept.Wait]."
        ru = "Персонаж потеряет все уровни эффекта при использовании [ожидания|Concept.Wait]."
    }
    {
        en = "You know the best whetstone techniques to get your cutting edge wickedly sharp!"
        ru = "Вы знаете, как использовать точильный камень, чтобы сделать кромку лезвия безупречно острой!"
    }
    {
        en = "Cutting Damage"
        ru = "Режущий урон"
    }
    {
        en = "The effect expires upon switching your target, moving, swapping an item, waiting or ending a [turn|Concept.Turn], or using any skill except a cutting attack."
        ru = "Действие эффекта заканчивается при использовании любых умений, кроме атаки по одной цели, промахе, при перемещении, смене любого предмета, после [ожидания|Concept.Wait] или завершения [хода|Concept.Turn]."
    }
    {
        en = "'Roll out the barrel, feel it in your bones!'"
        ru = "'Сегодня у нас праздник - будем отрабатывать удары, пока ты не будешь чувствовать их своими костями!'"
    }
    {
        en = "Blunt Attack with Hammer"
        ru = "Дробящая атака с молотом"
    }
    {
        en = "Unlocks the [$ $|Skill+rf_deep_impact_skill] skill which allows you to debilitate a target."
        ru = "Становится доступным умение [Тяжёлое сотрясение|Skill+rf_deep_impact_skill], позволяющее ослабить противника."
    }
    {
        en = "'Can't fight if they can't walk.'"
        ru = "Невозможно сражаться, если не можешь ходить."
    }
    {
        en = "Blunt Damage"
        ru = "Дробящий урон"
    }
    {
        en = "You don't know where it came from, but you've suddenly started excelling at everything you do!"
        ru = "Причина вам неведома, но внезапно вы начали преуспевать во всех делах!"
    }
    {
        // "Every time you spend a level-up, gain between " + ::MSU.Text.colorPositive(1) + " and " + ::MSU.Text.colorPositive(3) + " [talent|Concept.Talent] stars in a random attribute in which you have fewer than 3 stars.",
        mode = "pattern"
        en = "Every time you spend a level-up, gain between <v:val_tag> and <v2:val_tag> [talent|Concept.Talent] stars in a random attribute in which you have fewer than 3 stars."
        ru = "При каждом повышении уровня персонаж получает от <v> до <v2> звёзд [таланта|Concept.Talent] в случайной характеристике, если в ней менее 3 звёзд."
    }
    {
        en = "Can only trigger once per attribute and cannot increase the number of [talent|Concept.Talent] stars in an attribute beyond 3."
        ru = "Срабатывает однократно для каждой характеристики и не может увеличить количество звёзд [таланта|Concept.Talent] выше 3."
    }
    {
        mode = "pattern"
        en = "<o:tag>This perk cannot be picked after you have spent a perk point elsewhere. This perk cannot be refunded.<c:tag>"
        ru = "<o>Этот навык недоступен после выбора иного навыка. Этот навык не может быть возмещён.<c>"
    }
    {
        en = "Strip them of their protection while they still wear it!"
        ru = "Лишай врага защиты, пока он ещё её носит!"
    }
    {
        en = "Cutting Attack with Axe"
        ru = "Режущая атака с топором"
    }
    {
        // "Every successful hit has a chance to apply the [$ $|Skill+rf_dismantled_effect] effect, which causes the target to receive a stacking " + ::MSU.Text.colorNegative("+20%") + " damage received ignoring armor on the body part hit for the remainder of the combat.",
        mode = "pattern"
        en = "Every successful hit has a chance to apply the [$ $|Skill+rf_dismantled_effect] effect, which causes the target to receive a stacking <v:val_tag> damage received ignoring armor on the body part hit for the remainder of the combat."
        ru = "Каждое успешное попадание имеет шанс наложить эффект [Сломанная броня|Skill+rf_dismantled_effect], благодаря чему цель получает накапливаемые <v> к урону, проходящему сквозь броню поражённой части тела, до конца боя."
    }
    {
        en = "The chance is equal to the ratio of armor damage inflicted to remaining armor on the body part hit."
        ru = "Шанс равен отношению наносимого броне повреждения к оставшейся броне на поражённой части тела."
    }
    {
        en = "Welcome to the chopping block!"
        ru = "Добро пожаловать в мясницкую!"
    }
    {
        en = "When inflicting an [injury|Concept.InjuryTemporary] with an attack, if you meet the [threshold|Concept.InjuryThreshold] for the lowest possible injury, instead inflict one with the highest [threshold|Concept.InjuryThreshold]."
        ru = "Если при атаке и нанесении [травмы|Concept.InjuryTemporary] достигнут [порог|Concept.InjuryThreshold] лишь наиболее слабой травмы, то вместо неё цель получит серьёзную [травму|Concept.InjuryTemporary]"
    }
    {
        // "This [injury|Concept.InjuryTemporary] triggers at least one additional [morale check|Concept.Morale] on the target and can trigger up to " + ::MSU.Text.colorNegative(3) + " [morale checks|Concept.Morale], one for every " + ::MSU.Text.colorPositive("33%") + " of [Hitpoints|Concept.Hitpoints] damage dealt compared to remaining [Hitpoints|Concept.Hitpoints]."
        mode = "pattern"
        en = "This [injury|Concept.InjuryTemporary] triggers at least one additional [morale check|Concept.Morale] on the target and can trigger up to <v:val_tag> [morale checks|Concept.Morale], one for every <v2:val_tag> of [Hitpoints|Concept.Hitpoints] damage dealt compared to remaining [Hitpoints|Concept.Hitpoints]."
        ru = "Эта [травма|Concept.InjuryTemporary] вызывает как минимум одну дополнительную [проверку боевого духа|Concept.Morale] у цели и может вызвать ещё до <v> [проверок боевого духа|Concept.Morale], по одной за каждые <v2> нанесённого урона от текущих [ОЗ|Concept.Hitpoints] противника"
    }
    {
        en = "Here, have another!"
        ru = "Получи ещё!"
    }
    {
        // "A successful hit increases the damage of your next attack by " + ::MSU.Text.colorNegative("20%") + ".",
        mode = "pattern"
        en = "A successful hit increases the damage of your next attack by <v:val_tag>."
        ru = "Успешное попадание увеличивает урон следующей атаки персонажа на <v>."
    }
    {
        en = "The effect is lost upon moving, swapping an item, using any skill except a single-target attack, missing an attack, or [waiting|Concept.Wait] or ending your [turn|Concept.Turn]."
        ru = "Действие эффекта заканчивается при использовании любых умений, кроме атаки по одной цели, промахе, при перемещении, смене любого предмета, после [ожидания|Concept.Wait] или завершения [хода|Concept.Turn]"
    }
    {
        en = "You've learned that you fight best with a buddy to watch your back!"
        ru = "Вы узнали, что лучше всего сражаться с напарником, который прикрывает твою спину!"
    }
    {
        en = "Allows you to choose another member of your company as your partner. You will remain partners until one of you dies or leaves the company. You and your partner gain the following bonuses when there is no ally next to you or your partner."
        ru = "Позволяет выбрать другого члена отряда в качестве напарника. Персонажи останутся напарниками до тех пор, пока один из них не погибнет или не покинет отряд. Если рядом с напарниками нет союзников, то они получают следующие бонусы."
    }
    {
        // "Gain " + ::MSU.Text.colorPositive("+10") + " [Melee Skill|Concept.MeleeSkill] against enemies that attack your partner, and " + ::MSU.Text.colorPositive("+10") + " [Melee Defense|Concept.MeleeDefense] against enemies attacked by your partner, for one [turn|Concept.Turn].",
        mode = "pattern"
        en = "Gain <v:val_tag> [Melee Skill|Concept.MeleeSkill] against enemies that attack your partner, and <v2:val_tag> [Melee Defense|Concept.MeleeDefense] against enemies attacked by your partner, for one [turn|Concept.Turn]."
        ru = "Даёт <v> к [навыку ближнего боя|Concept.MeleeSkill] против врагов, атакующих напарника, и <v2> к [защите в ближнем бою|Concept.MeleeDefense] против врагов, атакованных напарником, на один [ход|Concept.Turn]"
    }
    {
        // "A partner\'s melee [AOE|Concept.AOE] attacks never have more than " + ::MSU.Text.colorPositive(::Const.Combat.MV_HitChanceMin + "%") + " chance to hit their partner and inflict " + ::MSU.Text.colorPositive("50%") + " less damage.",
        mode = "pattern"
        en = "A partner's melee [AOE|Concept.AOE] attacks never have more than <v:val_tag> chance to hit their partner and inflict <v2:val_tag> less damage."
        ru = "[Атаки по области|Concept.AOE] напарника в ближнем бою не могут иметь больше, чем <v> шанс на попадание в напарника и при этом наносят на <v2> меньше урона."
    }
    {
        en = "The partner does not need to learn this [perk|Concept.Perk] in order to gain the benefits."
        ru = "Напарнику не нужно изучать этот [навык|Concept.Perk], чтобы получить его преимущества."
    }
    {
        en = "Gain the [$ $|Skill+rf_dynamic_duo_shuffle_skill] skill that allows you to swap places with your partner once per [turn|Concept.Turn] and put them next in the [turn|Concept.Turn] order immediately after you."
        ru = "Становится доступным умение [Замена|Skill+rf_dynamic_duo_shuffle_skill], позволяющее персонажу один раз за [ход|Concept.Turn] без затрат поменяться местами с напарником, поставиве его следующим после себя в очередности [ходов|Concept.Turn]."
    }
    {
        en = "You've become so well-practiced with a blade that attacking and defending are done congruously!"
        ru = "Вы настолько овладели мастерством клинка, что можете атаковать и защищаться одновременно!"
    }
    {
        // "With less than " + ::MSU.Text.colorNegative("10") + " weight in your offhand, southern swords retain their double grip bonus and use [$ $|Skill+gash_skill] instead of [$ $|Skill+slash] when performing free attacks."
        mode = "pattern"
        en = "With less than <v:val_tag> weight in your offhand, southern swords retain their double grip bonus and use [$ $|Skill+gash_skill] instead of [$ $|Skill+slash] when performing free attacks."
        ru = "Если вес снаряжения в левой руке менее <v>, то южные мечи сохраняют бонус за двойной хват и используют умение [$ $|Skill+gash_skill] вместо [$ $|Skill+slash] при выполнении свободных атак."
    }
    {
        // "Use [$ $|Skill+riposte] for free at the end of your [turn|Concept.Turn] if you have access to [$ $|Skill+riposte]. Otherwise, gain [$ $|Perk+perk_rf_rebuke] instead for one [turn|Concept.Turn], with an additional chance of " + ::MSU.Text.colorPositive("+15%") + " for returning a missed attack. The attacks triggered from this [$ $|Perk+perk_rf_rebuke] do not build [Fatigue|Concept.Fatigue].",
        mode = "pattern"
        en = "Use [$ $|Skill+riposte] for free at the end of your [turn|Concept.Turn] if you have access to [$ $|Skill+riposte]. Otherwise, gain [$ $|Perk+perk_rf_rebuke] instead for one [turn|Concept.Turn], with an additional chance of <v:val_tag> for returning a missed attack. The attacks triggered from this [$ $|Perk+perk_rf_rebuke] do not build [Fatigue|Concept.Fatigue]."
        ru = "Персонаж будет бесплатно использовать умение [$ $|Skill+riposte] в конце своего [хода|Concept.Turn], если у него есть умение [$ $|Skill+riposte]. В противном случае вместо этого на один [ход|Concept.Turn], используется навык [$ $|Perk+perk_rf_rebuke], с дополнительным шансом <v> проведения свободной атаки против врага, промахнувшегося по персонажу в ближнем бою. Атаки, вызванные навыком [$ $|Perk+perk_rf_rebuke], не тратят [выносливость|Concept.Fatigue]."
    }
    {
        // "You only gain the free [$ $|Skill+riposte_effect] or [$ $|Perk+perk_rf_rebuke] if you have at least " + ::MSU.Text.colorNegative(15) + " [Fatigue|Concept.Fatigue] remaining, but this does not cost any [Action Points|Concept.ActionPoints] nor builds any [Fatigue|Concept.Fatigue]."
        mode = "pattern"
        en = "You only gain the free [$ $|Skill+riposte_effect] or [$ $|Perk+perk_rf_rebuke] if you have at least <v:val_tag> [Fatigue|Concept.Fatigue] remaining, but this does not cost any [Action Points|Concept.ActionPoints] nor builds any [Fatigue|Concept.Fatigue]."
        ru = "Персонаж получает бесплатное использование умения [$ $|Skill+riposte_effect] или навыка [$ $|Perk+perk_rf_rebuke] только в том случае, если у него осталось не менее <v> [выносливости|Concept.Fatigue], но при этом он не тратит [ОД|Concept.ActionPoints] или [выносливость|Concept.Fatigue]."
    }
    {
        en = "You've learned to fight in formation, trusting in the comrades to your front and sides to keep you safe while you go to work!"
        ru = "Вы научились сражаться строем, доверяя товарищам спереди и сбоку, которые прикроют тыл, пока вы выполняете свою задачу!"
    }
    {
        // "When standing adjacent to an ally wielding a melee weapon who is not [engaged in melee|Concept.ZoneOfControl], gain " + ::MSU.Text.colorPositive("+7") + " [Ranged Skill|Concept.RangeSkill], [Ranged Defense|Concept.RangeDefense], and [Resolve|Concept.Bravery]. The bonus increases by " + ::MSU.Text.colorPositive("+2") + " every [turn|Concept.Turn] up to a maximum of " + ::MSU.Text.colorPositive("+15") + " as long as you continue to start your [turn|Concept.Turn] adjacent to any ally wielding a melee weapon who is not [engaged in melee|Concept.ZoneOfControl]."
        mode = "pattern"
        en = "When standing adjacent to an ally wielding a melee weapon who is not [engaged in melee|Concept.ZoneOfControl], gain <v:val_tag> [Ranged Skill|Concept.RangeSkill], [Ranged Defense|Concept.RangeDefense], and [Resolve|Concept.Bravery]. The bonus increases by <v2:val_tag> every [turn|Concept.Turn] up to a maximum of <v3:val_tag> as long as you continue to start your [turn|Concept.Turn] adjacent to any ally wielding a melee weapon who is not [engaged in melee|Concept.ZoneOfControl]."
        ru = "Стоя рядом с союзником, владеющим оружием ближнего боя, но не [вовлечённым в ближний бой|Concept.ZoneOfControl], персонаж получает <v> к [навыку дальнего боя|Concept.RangeSkill], [защите в дальнем бою|Concept.RangeDefense] и [решимости|Concept.Bravery]. В дальнейшем, пока персонаж начинает свой [ход|Concept.Turn] рядом с таким союзником, бонус увеличивается на <v2> за [ход|Concept.Turn], вплоть до максимума в <v3>."
    }
    {
        en = "A low shield. A slobby stab. A fake stumble. All are ways that you've learned to tempt your opponent into a fatal false move!"
        ru = "Слишком низко опущенный щит. Слишком размашистый удар. Притворное спотыкание. Персонаж хорошо научился провоцировать противника к фатальной для него ошибке!"
    }
    {
        // "Against opponents who have missed a melee attack against you gain " + ::MSU.Text.colorPositive("+10%") + " chance to hit or ignore the defense granted by shield, whichever is greater, and deal " + ::MSU.Text.colorPositive("20%") + " more damage. Expires upon your next attack or [waiting|Concept.Wait] or ending your [turn|Concept.Turn]."
        mode = "pattern"
        en = "Against opponents who have missed a melee attack against you gain <v:val_tag> chance to hit or ignore the defense granted by shield, whichever is greater, and deal <v2:val_tag> more damage. Expires upon your next attack or [waiting|Concept.Wait] or ending your [turn|Concept.Turn]."
        ru = "Против врага, промахнувшегося по персонажу атакой ближнего боя, персонаж получает <v> к шансу на попадание или к игнорированию бонуса защиты щита противника, в зависимости от того, какой из этих показателей больше, и наносит на <v2> больше урона. Эффект пропадает после нанесения удара, использования [ожидания|Concept.Wait] или окончания [хода|Concept.Turn] персонажа."
    }
    {
        en = "With you by their side, your comrades feel they can conquer mountains!"
        ru = "С вами рядом братья готовы горы свернуть!"
    }
    {
        // "At the start of your [turn|Concept.Turn], if you have at least Steady [morale|Concept.Morale], improve the [morale state|Concept.Morale] of adjacent allies by " + ::MSU.Text.colorPositive(1) + " as long as their [morale state|Concept.Morale] is lower than yours."
        mode = "pattern"
        en = "At the start of your [turn|Concept.Turn], if you have at least Steady [morale|Concept.Morale], improve the [morale state|Concept.Morale] of adjacent allies by <v:val_tag> as long as their [morale state|Concept.Morale] is lower than yours."
        ru = "В начале [хода|Concept.Turn] персонажа, если его [боевой дух|Concept.Morale] не ниже уравновешенного, [боевой дух|Concept.Morale] стоящих рядом союзников увеличивается на <v>, до тех пор, пока он остаётся ниже, чем у персонажа."
    }
    {
        // Fluff = "This character looked promising, but either due to bad luck or simply lack of talent, they have not fulfilled the potential you thought they had. " + ::MSU.Text.colorNegative("This perk does nothing."),
        mode = "pattern"
        en = "This character looked promising, but either due to bad luck or simply lack of talent, they have not fulfilled the potential you thought they had. <o:tag>This perk does nothing.<c:tag>"
        ru = "Этот персонаж выглядел многообещающе, но либо из-за невезения, либо из-за отсутствия талантов он не реализовал потенциал, который вы в нём видели. <o>Этот навык ничего не даёт<c>"
    }
    {
        en = "Death before dishonor!"
        ru = "Смерть лучше бесчестия!"
    }
    {
        en = "Always start battles at Confident [morale|Concept.Morale]."
        ru = "Персонаж всегда начинает сражения с 'решительным' [боевым духом|Concept.Morale]"
    }
    {
        // "[Resolve|Concept.Bravery] is increased by " + ::MSU.Text.colorPositive("50%") + " against negative [morale checks|Concept.Morale]."
        mode = "pattern"
        en = "[Resolve|Concept.Bravery] is increased by <v:val_tag> against negative [morale checks|Concept.Morale]."
        ru = "[Решимость|Concept.Bravery] увеличивается на <v> против отрицательных [проверок боевого духа|Concept.Morale]"
    }
    {
        en = "Removes the [$ $|Skill+insecure_trait] and [$ $|Skill+dastard_trait] traits."
        ru = "Удаляет черты [Неуверенный в себе|Skill+insecure_trait] и [Подлец|Skill+dastard_trait]."
    }
    {
        en = "Master the art of fighting with a nimble sword."
        ru = "Овладейте искусством боя с фехтовальным мечом."
    }
    {
        en = "Fencing Sword"
        ru = "Фехтовальный меч"
    }
    {
        // "[$ $|Skill+lunge_skill] and [$ $|Skill+skewer_skill] gain " + ::MSU.Text.colorPositive("+10%") + " chance to hit.",
        mode = "pattern"
        en = "[$ $|Skill+lunge_skill] and [$ $|Skill+skewer_skill] gain <v:val_tag> chance to hit."
        ru = "Умения [$ $|Skill+lunge_skill] и [$ $|Skill+skewer_skill] получают <v> к шансу попасть."
    }
    {
        en = "The Damage Type requirement from [$ $|Skill+rf_passing_step_skill] is removed."
        ru = "Удалено требование типа урона для умения [Финт ногами|Skill+rf_passing_step_skill]."
    }
    {
        en = "Gain the [$ $|Skill+perforate_skill] skill."
        ru = "Становится доступным умение [$ $|Skill+perforate_skill]."
    }
    {
        en = "Like sheep before a wolf!"
        ru = "Как овца при виде волка!"
    }
    {
        en = "Gain stacking rage during combat. You gain 1 rage for getting hit, 3 for killing a target, and 2 for every successful hit against an adjacent target. You lose 3 rage at the start of every [turn|Concept.Turn]."
        ru = "Во время боя накапливается ярость. Персонаж получает 1 уровень ярости за полученный удар, 3 уровня за убийство врага, 2 уровня за каждое успешное попадание по рядом стоящей цели. Персонаж теряет 3 уровня ярости в начале каждого [хода|Concept.Turn]"
    }
    {
        // "Each stack of rage increases [Resolve|Concept.Bravery] and [Initiative|Concept.Initiative] by " + ::MSU.Text.colorPositive("+2") + " and Melee Damage by " + ::MSU.Text.colorPositive("2%") + ". Each stack lowers [Melee Defense|Concept.MeleeDefense] by " + ::MSU.Text.colorNegative("-1") + " and lowers damage received by " + ::MSU.Text.colorPositive("2%") + ", up to a maximum of 70%."
        mode = "pattern"
        en = "Each stack of rage increases [Resolve|Concept.Bravery] and [Initiative|Concept.Initiative] by <v:val_tag> and Melee Damage by <v2:val_tag>. Each stack lowers [Melee Defense|Concept.MeleeDefense] by <v3:val_tag> and lowers damage received by <v4:val_tag>, up to a maximum of 70%."
        ru = "Каждый уровень ярости увеличивает [решимость|Concept.Bravery] и [инициативу|Concept.Initiative] на <v>, урон в [ближнем бою|Concept.MeleeSkill] на <v2>, снижает [защиту в ближнем бою|Concept.MeleeDefense] на <v3> и уменьшает входящий урон на <v4>, вплоть до максимума в 70%."
    }
    {
        en = "Use the momentum of your flail to enable quick follow-up blows!"
        ru = "Используйте ускорение цепа, чтобы наносить быстрые постоянные удары!"
    }
    {
        // "During your turn, attacks have a " + ::MSU.Text.colorPositive("50%") + " chance to perform a free extra attack of the same type with " + ::MSU.Text.colorNegative("50%") + " reduced damage."
        mode = "pattern"
        en = "During your turn, attacks have a <v:val_tag> chance to perform a free extra attack of the same type with <v2:val_tag> reduced damage."
        ru = "Атаки цепами имеют <v> шанс вызвать дополнительную бесплатную атаку того же типа, со сниженным на <v2> уроном."
    }
    {
        en = "Burn them all!"
        ru = "Сожги их всех!"
    }
    {
        en = "Unlocks the [$ $|Skill+rf_flaming_arrows_skill] skill."
        ru = "Становится доступным умение [Пылающие стрелы|Skill+rf_flaming_arrows_skill]."
    }
    {
        en = "'When your buddy's hittin' 'em, you hit 'em too!'"
        ru = "Когда твой приятель бьёт врага - бей его тоже!"
    }
    {
        en = "Make them think twice about getting close!"
        ru = "Заставьте врага дважды подумать, прежде чем приблизиться!"
    }
    {
        // "Gain " + ::MSU.Text.colorPositive("+1") + " [Reach|Concept.Reach].",
        mode = "pattern"
        en = "Gain <v:val_tag> [Reach|Concept.Reach]."
        ru = "Персонаж получает <v> к [досягаемости|Concept.Reach]"
    }
    {
        // "The bonus from each point of [Reach Advantage|Concept.ReachAdvantage] you have is increased by " + ::MSU.Text.colorPositive("+1") + " against enemies in your [Zone of Control|Concept.ZoneOfControl] until they hit you. After being hit this effect expires, but is reset if the [Zone of Control|Concept.ZoneOfControl] is broken."
        mode = "pattern"
        en = "The bonus from each point of [Reach Advantage|Concept.ReachAdvantage] you have is increased by <v:val_tag> against enemies in your [Zone of Control|Concept.ZoneOfControl] until they hit you. After being hit this effect expires, but is reset if the [Zone of Control|Concept.ZoneOfControl] is broken."
        ru = "Бонус от каждого очка [преимущества досягаемости|Concept.ReachAdvantage], которое имеет персонаж, увеличивается на <v> против врагов в [зоне контроля|Concept.ZoneOfControl], пока они не ударят персонажа. После попадания эффект истекает, но сбрасывается, если [зона контроля|Concept.ZoneOfControl] разрушена."
    }
    {
        en = "The period of vigor at the beginning of the fight is when you do the most damage!"
        ru = "Вы полны энергии в начале боя - это возможность нанести наибольший урон!"
    }
    {
        // "The effect becomes disabled if you start a [turn|Concept.Turn] with " + ::MSU.Text.colorNegative("30%") + " or more [Fatigue|Concept.Fatigue] built and remains disabled until you use [$ $|Skill+recover_skill]."
        mode = "pattern"
        en = "The effect becomes disabled if you start a [turn|Concept.Turn] with <v:val_tag> or more [Fatigue|Concept.Fatigue] built and remains disabled until you use [$ $|Skill+recover_skill]."
        ru = "Эффект прекращает действие, когда текущая [усталость|Concept.Fatigue] персонажа в начале [хода|Concept.Turn] превышает <v> от максимальной - и остается отключённым до использования умения [Передышка|Skill+recover_skill]"
    }
    {
        en = "You've learned to use the unpredictable swings of your flail to keep your enemies guessing!"
        ru = "Вы научились использовать непредсказуемые взмахи своего цепа, чтобы заставлять врагов гадать, откуда прилетит по щам!"
    }
    {
        // "Successful hits from Flails progressively reduce the target's [Melee Defense|Concept.MeleeDefense] and [Ranged Defense|Concept.RangeDefense] by a stacking " + ::MSU.Text.colorNegative(-5) + " for one [turn|Concept.Turn].",
        mode = "pattern"
        en = "Successful hits from Flails progressively reduce the target's [Melee Defense|Concept.MeleeDefense] and [Ranged Defense|Concept.RangeDefense] by a stacking <v:val_tag> for one [turn|Concept.Turn]."
        ru = "Успешные удары кистенями постепенно снижают защиту в [ближнем|Concept.MeleeDefense] и [дальнем|Concept.RangeDefense] бою противника на <v> в течение одного [хода|Concept.Turn]. Эффект суммируется."
    }
    {
        en = "The effect is doubled if the attacks hit the head."
        ru = "Эффект удваивается при попадании в голову."
    }
    {
        en = "You've quickly realized that your years of hard labor give you an edge in mercenary work!"
        ru = "Вы быстро поняли, что годы тяжёлого труда дают преимущество в деле наёмника!"
    }
    {
        // "[Hitpoints|Concept.Hitpoints] and [Maximum Fatigue|Concept.MaximumFatigue] are increased by " + ::MSU.Text.colorPositive("10%") + " of their respective base values."
        mode = "pattern"
        en = "[Hitpoints|Concept.Hitpoints] and [Maximum Fatigue|Concept.MaximumFatigue] are increased by <v:val_tag> of their respective base values."
        ru = "[ОЗ|Concept.Hitpoints] и [выносливость|Concept.MaximumFatigue] увеличиваются на <v> от своих базовых значений."
    }
    {
        en = "Blink and you'll miss me."
        ru = "Моргнёшь - и я исчезну!"
    }
    {
        en = "Total armor weight up to 20"
        ru = "Общий вес брони до 20"
    }
    {
        en = "When the number of adjacent allies is greater than or equal to the number of adjacent enemies, you may ignore [Zone of Control|Concept.ZoneOfControl] for your next movement action."
        ru = "Если число союзников рядом с персонажем больше или равно количества врагов рядом с ним, он может игнорировать их [зоны контроля|Concept.ZoneOfControl] при следующем передвижении."
    }
    {
        en = "'Who's this chunk of meat?'"
        ru = "'Кто этот кусок мяса?'"
    }
    {
        // "Fatigue Recovery is increased by " + ::MSU.Text.colorPositive("5%") + " of your [Maximum Fatigue|Concept.MaximumFatigue] after gear."
        mode = "pattern"
        en = "Fatigue Recovery is increased by <v:val_tag> of your [Maximum Fatigue|Concept.MaximumFatigue] after gear."
        ru = "[Восстановление выносливости|Concept.FatigueRecovery] увеличивается на <v> от [максимальной выносливости|Concept.MaximumFatigue] персонажа после учёта штрафов от снаряжения."
    }
    {
        en = "My bags contain goodies of all sorts..."
        ru = "В моих сумках чего только нет."
    }
    {
        en = "Unlocks the [$ $|Skill+rf_pocket_sand_skill] skill which allows you to store sand in your empty [bag slots|Concept.BagSlots] to distract nearby enemies with."
        ru = "Становится доступным умение [Песок в сумке|Skill+rf_pocket_sand_skill], позволяющее хранить песок в пустых [ячейках сумок|Concept.BagSlots] и использовать его для отвлечения врагов."
    }
    {
        en = "They shall cower in the shade of your arrows!"
        ru = "Они укроются под тенью твоих стрел!"
    }
    {
        // "The [Action Point|Concept.ActionPoints] cost of [$ $|Skill+quick_shot] is reduced by " + ::MSU.Text.colorPositive(1) + ".",
        mode = "pattern"
        en = "The [Action Point|Concept.ActionPoints] cost of [$ $|Skill+quick_shot] is reduced by <v:val_tag>."
        ru = "Затраты [ОД|Concept.ActionPoints] на умение [Быстрый выстрел|Skill+quick_shot] уменьшаются на <v>."
    }
    {
        // "Each subsequent [$ $|Skill+quick_shot] in a [turn|Concept.Turn] builds " + ::MSU.Text.colorNegative("10%") + " more [Fatigue|Concept.Fatigue]."
        mode = "pattern"
        en = "Each subsequent [$ $|Skill+quick_shot] in a [turn|Concept.Turn] builds <v:val_tag> more [Fatigue|Concept.Fatigue]."
        ru = "Каждое последующее использование умения [Быстрый выстрел|Skill+quick_shot] в текущем [ходу|Concept.Turn] затрачивает на <v> больше [выносливости|Concept.Fatigue]"
    }
    {
        en = "Direct your troops to stand their ground!"
        ru = "Призвать соратников удерживать свои позиции."
    }
    {
        en = "Unlocks the [$ $|Skill+rf_hold_steady_skill] skill which allows you and nearby allies to gain increased [Melee Defense|Concept.MeleeDefense], [Ranged Defense|Concept.RangeDefense] and [Resolve|Concept.Bravery] and immunity to being [$ $|Skill+stunned_effect], knocked back or grabbed."
        ru = "Становится доступным умение [Держаться|Skill+rf_hold_steady_skill], которое даёт персонажу и ближайшим союзникам повышенную [защиту в ближнем бою|Concept.MeleeDefense], [защиту в дальнем бою|Concept.RangeDefense], [решимость|Concept.Resolve] и невосприимчивость к [оглушению|Skill+stunned_effect], отталкиванию и захвату."
    }
    {
        en = "'Hatchet, throwing axe, spear, javelin... they all kill just the same!'"
        ru = "'Топорик, метательный топор, копьё, сулица... все они убивают одинаково!'"
    }
    {
        // "Gain " + ::MSU.Text.colorPositive("10%") + " of your Base [Ranged Skill|Concept.RangeSkill] as additional [Melee Skill|Concept.MeleeSkill] and [Melee Defense|Concept.MeleeDefense].",
        mode = "pattern"
        en = "Gain <v:val_tag> of your Base [Ranged Skill|Concept.RangeSkill] as additional [Melee Skill|Concept.MeleeSkill] and [Melee Defense|Concept.MeleeDefense]."
        ru = "Персонаж получает <v> от базового показателя [навыка дальнего боя|Concept.RangeSkill] в качестве бонуса к [навыку ближнего боя|Concept.MeleeSkill] и [защите в ближнем бою|Concept.MeleeDefense]"
    }
    {
        // "Throwing attacks gain " + ::MSU.Text.colorPositive("20%") + " of your current [Melee Skill|Concept.MeleeSkill] as additional chance to hit."
        mode = "pattern"
        en = "Throwing attacks gain <v:val_tag> of your current [Melee Skill|Concept.MeleeSkill] as additional chance to hit."
        ru = "Атаки метательным оружием получают <v> от текущего [навыка ближнего боя|Concept.MeleeSkill] персонажа в качестве бонуса к шансу попадания."
    }
    {
        en = "Can switch to or from a throwing weapon for free once per [turn|Concept.Turn]. Does not stack with other free swap skills."
        ru = "Один раз за [ход|Concept.Turn] может бесплатно заменять оружие ближнего боя метательным - и наоборот. Не суммируется с другими навыками обмена предметов."
    }
    {
        en = "I've got your back!"
        ru = "Я тебя прикрою!"
    }
    {
        // "Once per [turn|Concept.Turn], after you use a skill targeting an adjacent ally, recover " + ::MSU.Text.colorPositive("3") + " [Action Points|Concept.ActionPoints]."
        mode = "pattern"
        en = "Once per [turn|Concept.Turn], after you use a skill targeting an adjacent ally, recover <v:val_tag> [Action Points|Concept.ActionPoints]."
        ru = "Один раз за [ход|Concept.Turn] после использования умения, направленного на рядом стоящего союзника, восстанавливается <v> [ОД|Concept.ActionPoints]"
    }
    {
        en = "Gain the [$ $|Skill+rf_encourage_skill] skill which allows you to increase the [morale|Concept.Morale] of an ally."
        ru = "Персонаж получает умение [Ободрение|Skill+rf_encourage_skill], позволяющее повысить [боевой дух|Concept.Morale] союзника."
    }
    {
        en = "Standing next to the company's banner inspires your men to go beyond their limits!"
        ru = "Под знаменем отряда ваши люди смогут достичь новых свершений!"
    }
    {
        en = "Banner"
        ru = "Знамя"
    }
    {
        // "Any ally who is adjacent to an enemy, or is adjacent to an ally who is adjacent to an enemy, gains " + ::MSU.Text.colorPositive("+3") + " [Action Points|Concept.ActionPoints] as long as they start their [turn|Concept.Turn] adjacent to you.",
        mode = "pattern"
        en = "Any ally who is adjacent to an enemy, or is adjacent to an ally who is adjacent to an enemy, gains <v:val_tag> [Action Points|Concept.ActionPoints] as long as they start their [turn|Concept.Turn] adjacent to you."
        ru = "Любой союзник, стоящий рядом с врагом или с союзником, находящимся рядом с врагом, получает <v> к [ОД|Concept.ActionPoints], если начинает свой [ход|Concept.Turn] рядом со знаменосцем."
    }
    {
        en = "Only members of your company are considered allies for this [perk|Concept.Perk]."
        ru = "Для этого [навыка|Concept.Perk] союзниками считаются только члены отряда."
    }
    {
        en = "With a little tinkering, you've managed to rig up sighting methods for your ranged weapons that allow more focused shots!"
        ru = "Немного потрудившись, вы смогли создать прицел для своего оружия, позволяющий гораздо точнее стрелять!"
    }
    {
        // "Attacks have an additional " + ::MSU.Text.colorPositive("25%") + " chance to hit the head.",
        mode = "pattern"
        en = "Attacks have an additional <v:val_tag> chance to hit the head."
        ru = "Шанс попадания в голову увеличен на <v>."
    }
    {
        // "Headshots from firearms apply the [$ $|Skill+shellshocked_effect] effect except on characters with " + ::Const.MoraleStateName[::Const.MoraleState.Ignore] + " [morale|Concept.Morale]."
        mode = "pattern"
        en = "Headshots from firearms apply the [$ $|Skill+shellshocked_effect] effect except on characters with <m:str> [morale|Concept.Morale]."
        ru = "Выстрелы в голову из огнестрельного оружия накладывают эффект [$ $|Skill+shellshocked_effect], кроме персонажей с [боевым духом|Concept.Morale] '<m:t?>'."
    }
    {
        en = "'Teach a man to fish and he'll be worth his salt to the end of his days.'"
        ru = "'Научи человека ловить рыбу - и он будет обеспечен до конца дней своих'."
    }
    {
        en = "During your [turn|Concept.Turn], while holding a [net|Item+throwing_net], every successful melee attack against an adjacent target has a chance, equal to the hit chance, to [trap|Skill+net_effect] the target without expending the [net|Item+throwing_net]."
        ru = "Если персонаж во время своего [хода|Concept.Turn] держит в руках [сеть|Item+throwing_net], то каждая его успешная атака ближнего боя по стоящей рядом цели имеет шанс, равный шансу на попадание, [поймать в сеть|Skill+net_effect] противника, не тратя саму [сеть|Item+throwing_net]."
    }
    {
        en = "You cannot use or swap this [net|Item+throwing_net] until the target breaks free or dies. Attempts to break free are always successful."
        ru = "[Сеть|Item+throwing_net] нельзя использовать или сменить, пока противник не освободится или не погибнет. Попытки освободиться от сети всегда заканчиваются успехом."
    }
    {
        en = "If you move away from the target, the target remains [trapped|Skill+net_effect] but you lose the [net|Item+throwing_net]."
        ru = "Если персонаж отойдёт от цели, то она останется [в сети|Skill+net_effect], но персонаж потеряет [сеть|Item+throwing_net]."
    }
    {
        // "Gain " + ::MSU.Text.colorPositive("+2") + " [Reach|Concept.Reach] while holding a [net|Item+throwing_net] and not currently [trapping|Skill+net_effect] a target."
        mode = "pattern"
        en = "Gain <v:val_tag> [Reach|Concept.Reach] while holding a [net|Item+throwing_net] and not currently [trapping|Skill+net_effect] a target."
        ru = "Увеличивает [досягаемость|Concept.Reach] на <v>, если персонаж держит в руке [сеть|Item+throwing_net] и в данный момент не [поймал в сеть|Skill+net_effect] какого-либо противника."
    }
    {
        en = "One King to rule them all!"
        ru = "Один владыка, дабы всех воедино созвать!"
    }
    {
        en = "Piercing Attack with Spear"
        ru = "Колющая атака с копьём"
    }
    {
        // "Attacks have a chance equal to " + ::MSU.Text.colorPositive("66%") + " of your current [Melee Skill|Concept.MeleeSkill] to target the body part with the lower armor."
        mode = "pattern"
        en = "Attacks have a chance equal to <v:val_tag> of your current [Melee Skill|Concept.MeleeSkill] to target the body part with the lower armor."
        ru = "Атаки имеют шанс в <v> от текущего [навыка ближнего боя|Concept.MeleeSkill] персонажа на попадание в часть тела противника, менее защищённую бронёй."
    }
    {
        en = "Conquer them all!"
        ru = "Покорим их всех!"
    }
    {
        en = "Triggers the [$ $|Skill+rf_legatus_command_effect] effect for allied skeletons up to 8 tiles away."
        ru = "Вызывает эффект [Под командованием легата|Skill+rf_legatus_command_effect] на союзных скелетах на расстоянии до 8 клеток."
    }
    {
        en = "Use the reach of your weapon to find an angle on the head!"
        ru = "Воспользуйтесь длиной своего оружия для удара в голову противника!"
    }
    {
        en = "Weapon with a Max Range of 2 tiles"
        ru = "Оружие с максимальным радиусом действия в 2 клетки"
    }
    {
        // "When attacking a target at a range of 2 tiles, gain " + ::MSU.Text.colorNegative("+20%") + " chance to hit the head."
        mode = "pattern"
        en = "When attacking a target at a range of 2 tiles, gain <v:val_tag> chance to hit the head."
        ru = "При атаках цели на расстоянии в 2 клетки шанс попадания в голову увеличивается на <v>."
    }
    {
        en = "'Make way for the bad guy!'"
        ru = "'Дайте дорогу плохому парню!'"
    }
    {
        // "[$ $|Skill+knock_back] gains " + ::MSU.Text.colorPositive("+15%") + " chance to hit."
        mode = "pattern"
        en = "[$ $|Skill+knock_back] gains <v:val_tag> chance to hit."
        ru = "Умение [Отбрасывание|Skill+knock_back] получает <v> к шансу на попадание."
    }
    {
        en = "Unlocks the [$ $|Skill+rf_shield_bash_skill] skill which allows you to [daze|Skill+dazed_effect] a target."
        ru = "Становится доступным умение [Отбрасывание|Skill+rf_shield_bash_skill], который позволяет [выбить дух|Skill+dazed_effect] из цели."
    }
    {
        en = "Unlocks the [$ $|Skill+rf_line_breaker_skill] skill which allows you to knock back an enemy and take their place, all in one action."
        ru = "Становится доступным умение [Прорвать строй|Skill+rf_line_breaker_skill], позволяющее одним действием [отбросить|Skill+knock_back] врага и занять его место."
    }
    {
        en = "Specialize in Medium Armor! Not as nimble as some but more lithe than others!"
        ru = "Стань специалистом по средней броне! Не такой ловкий, как некоторые, но более гибкий, чем другие!"
    }
    {
        // "Damage to [Hitpoints|Concept.Hitpoints] is reduced by " + ::MSU.Text.colorPositive("30%") + " and to Armor by " + ::MSU.Text.colorPositive("20%") + ".",
        mode = "pattern"
        en = "Damage to [Hitpoints|Concept.Hitpoints] is reduced by <v:val_tag> and to Armor by <v2:val_tag>."
        ru = "Урон по [ОЗ|Concept.Hitpoints] снижается на <v>, а по броне - на <v2>."
    }
    {
        en = "The bonus drops exponentially when wearing head and body armor whose total penalty to [Maximum Fatigue|Concept.MaximumFatigue] exceeds 35 and is more than 30% of your [Base|Concept.BaseAttribute] [Maximum Fatigue|Concept.Fatigue] including the effects of [traits|Concept.Trait] and [permanent injuries|Concept.InjuryPermanent]."
        ru = "Бонус экспоненциально снижается с ростом штрафа к [выносливости|Concept.MaximumFatigue] от доспехов и шлема, если штраф превышает 35 единиц и если он более 30% от [базовой|Concept.BaseAttribute] [максимальной выносливости|Concept.Fatigue] персонажа, включая эффекты от [черт|Concept.Trait] и [постоянных травм|Concept.InjuryPermanent]."
    }
    {
        en = "Cannot be learned if you have [$ $|Perk+perk_nimble] or [$ $|Perk+perk_battle_forged]."
        ru = "Невозможно выучить, если у персонажа есть навык [Ловкач|Perk+perk_nimble] или [Закалённый в боях|Perk+perk_battle_forged]"
    }
    {
        en = "'If the target is watchin' the head of yer pike, they're sure not watchin' their back!'"
        ru = "Если противник следит за остриём твоей пики, то она точно не смотрит назад!"
    }
    {
        en = "Enemies within 2 tiles are considered [surrounded|Concept.Surrounding] by you for the purposes of hit-chance bonus for any allies attacking that target."
        ru = "Враги в пределах 2 клеток считаются [окруженными|Concept.Surrounding] вами, что увеличивает шанс попадания по ним для всех союзников."
    }
    {
        en = "'S' is the symbol for 'Hope'"
        ru = "'S' - это символ надежды"
    }
    {
        // "Armor penetrating damage received is reduced by a percentage equal to " + ::MSU.Text.colorPositive("10%") + " of the current durability of the armor piece hit."
        mode = "pattern"
        en = "Armor penetrating damage received is reduced by a percentage equal to <v:val_tag> of the current durability of the armor piece hit."
        ru = "Входящий урон, проникающий сквозь броню, уменьшается на процент, равный <v> от текущей прочности доспеха поражённой части тела."
    }
    {
        en = "Flesh is the canvas on which you paint!"
        ru = "Плоть - это холст, на котором можно рисовать!"
    }
    {
        en = "Cutting Attack with Cleaver"
        ru = "Режущая атака тесаком"
    }
    {
        en = "Attacks from cleavers apply an additional stack of [$ $|Skill+bleeding_effect] on the target."
        ru = "Удары тесаком наносят дополнительные уровни эффекта [Кровотечение|Skill+bleeding_effect]."
    }
    {
        // "When attacking a target which already has at least 3 stacks of [$ $|Skill+bleeding_effect], you have a " + ::MSU.Text.colorPositive("33%") + " chance to apply an injury. If the attack already applied an injury, this applies an additional injury."
        mode = "pattern"
        en = "When attacking a target which already has at least 3 stacks of [$ $|Skill+bleeding_effect], you have a <v:val_tag> chance to apply an injury. If the attack already applied an injury, this applies an additional injury."
        ru = "При атаке цели с 3 и более уровнями [кровотечения|Skill+bleeding_effect], у персонажа есть <v> шанс нанести травму. Если урона удара достаточно для нанесения травмы, то наносится дополнительная травма."
    }
    {
        en = "Intuitively calculate wind velocity and distance to target your enemies' weak spots!"
        ru = "Интуитивно рассчитывайте скорость ветра и расстояние, чтобы поразить слабые места ваших врагов!"
    }
    {
        // "Gain " + ::MSU.Text.colorPositive("10%") + " of your Base [Ranged Skill|Concept.RangeSkill] as additional Minimum and Maximum Damage."
        mode = "pattern"
        en = "Gain <v:val_tag> of your Base [Ranged Skill|Concept.RangeSkill] as additional Minimum and Maximum Damage."
        ru = "Персонаж получает <v> от базового [навыка дальнего боя|Concept.RangeSkill] в качестве прибавки к минимальному и максимальному урону."
    }
    {
        en = "Your appearance gives your enemies a bit of doubt!"
        ru = "Ваш внешний вид вызывает у врагов нерешительность!"
    }
    {
        // "Lower the [Resolve|Concept.Bravery] of adjacent enemies by " + ::MSU.Text.colorNegative("-10") + " during [morale checks|Concept.Morale]."
        mode = "pattern"
        en = "Lower the [Resolve|Concept.Bravery] of adjacent enemies by <v:val_tag> during [morale checks|Concept.Morale]."
        ru = "[Решимость|Concept.Bravery] соседних врагов уменьшается на <v> в ходе [проверки боевого духа|Concept.Morale]."
    }
    {
        en = "I shall guide you to greatness!"
        ru = "Я приведу вас к величию!"
    }
    {
        en = "The student of this character gains the [$ $|Skill+rf_mentors_presence_effect] effect."
        ru = "Ученик этого персонажа получает эффект [Присутствие наставника|Skill+rf_mentors_presence_effect]."
    }
    {
        // "If the student dies, this character will immediately recover " + ::MSU.Text.colorPositive("50%") + " of built [Fatigue|Concept.Fatigue] and gain the [$ $|Skill+adrenaline_effect] effect."
        mode = "pattern"
        en = "If the student dies, this character will immediately recover <v:val_tag> of built [Fatigue|Concept.Fatigue] and gain the [$ $|Skill+adrenaline_effect] effect."
        ru = "Если ученик умирает, накопленная [усталость|Concept.Fatigue] этого персонажа немедленно уменьшается на <v>, и он получает эффект [Адреналин|Skill+adrenaline_effect]."
    }
    {
        en = "'One javelin to the head will take 'em right out!'"
        ru = "'Им хватит одной сулицы в голову!'"
    }
    {
        en = "Ranged attack"
        ru = "Атака дальнего боя"
    }
    {
        // "The penalty to hitchance from obstructed line of sight is reduced by " + ::MSU.Text.colorPositive("50%") + " at a distance of 2 tiles."
        mode = "pattern"
        en = "The penalty to hitchance from obstructed line of sight is reduced by <v:val_tag> at a distance of 2 tiles."
        ru = "Штраф к попаданию из-за препятствий снижается на <v> на расстоянии в 2 клетки."
    }
    {
        en = "Frequent use of tools with your offhand has given you an enviable level of ambidexterity!"
        ru = "Частое использование инструментов левой рукой дало вам завидный уровень владения обеими руками!"
    }
    {
        en = "Offhand Item weighing less than 10"
        ru = "Предмет в левой руке весом менее 10"
    }
    {
        // "Once per [turn|Concept.Turn], the first use of your offhand item weighing less than " + ::MSU.Text.colorNegative(10) + " costs no [Action Points|Concept.ActionPoints].",
        mode = "pattern"
        en = "Once per [turn|Concept.Turn], the first use of your offhand item weighing less than <v:val_tag> costs no [Action Points|Concept.ActionPoints]."
        ru = "Один раз за [ход|Concept.Turn], первое использование предмета в левой руке весом менее <v> не тратит [ОД|Concept.ActionPoints]"
    }
    {
        en = "When equipped with a net, gain the [$ $|Skill+rf_trip_artist_effect] effect."
        ru = "Взяв в руки сеть, персонаж получает эффект [Мастер падений|Skill+rf_trip_artist_effect]."
    }
    {
        en = "'I'm not lootin' Captain! Just grabbing my javelin!'"
        ru = "'Я не мародёрствую, командир! Просто забираю своё метательное копьё!'"
    }
    {
        // "The first two throwing attacks during a battle have their [Action Point|Concept.ActionPoints] costs " + ::MSU.Text.colorPositive("halved") + ". This effect only lasts until the end of your second [turn|Concept.Turn].",
        mode = "pattern"
        en = "The first two throwing attacks during a battle have their [Action Point|Concept.ActionPoints] costs <o:tag>halved<c:tag>. This effect only lasts until the end of your second [turn|Concept.Turn]."
        ru = "Первые две метательные атаки во время боя затрачивают <o>наполовину<c> меньше [ОД|Concept.ActionPoints]. Этот эффект длится до конца второго [хода|Concept.Turn]"
    }
    {
        // "When using a throwing weapon which uses ammo, whenever you end your movement over an enemy\'s corpse during your [turn|Concept.Turn], recover " + ::MSU.Text.colorPositive(1) + " ammo. Immediately afterward, the next throwing attack costs " + ::MSU.Text.colorPositive("no") + " [Action Points|Concept.ActionPoints] and builds " + ::MSU.Text.colorPositive("50%") + " less [Fatigue|Concept.Fatigue].",
        plural = "v"
        en = "When using a throwing weapon which uses ammo, whenever you end your movement over an enemy's corpse during your [turn|Concept.Turn], recover <v:val_tag> ammo. Immediately afterward, the next throwing attack costs <o:tag>no<c:tag> [Action Points|Concept.ActionPoints] and builds <v2:val_tag> less [Fatigue|Concept.Fatigue]."
        n1 = "При использовании метательного оружия, тратящего боеприпасы, персонаж при каждом окончании движения над телом противника в течение своего [хода|Concept.Turn], восстанавливает <v> боеприпас. Сразу после этого следующая метательная атака затрачивает <o>0<c> [ОД|Concept.ActionPoints] и на <v2> меньше [выносливости|Concept.Fatigue]"
        n2 = "При использовании метательного оружия, тратящего боеприпасы, персонаж при каждом окончании движения над телом противника в течение своего [хода|Concept.Turn], восстанавливает <v> боеприпаса. Сразу после этого следующая метательная атака затрачивает <o>0<c> [ОД|Concept.ActionPoints] и на <v2> меньше [выносливости|Concept.Fatigue]"
        n5 = "При использовании метательного оружия, тратящего боеприпасы, персонаж при каждом окончании движения над телом противника в течение своего [хода|Concept.Turn], восстанавливает <v> боеприпасов. Сразу после этого следующая метательная атака затрачивает <o>0<c> [ОД|Concept.ActionPoints] и на <v2> меньше [выносливости|Concept.Fatigue]"
    }
    {
        en = "A corpse can only be used once per combat and cannot be used by multiple characters with this perk."
        ru = "Труп может быть использован подобным образом только один раз за бой и не может быть использован повторно несколькими персонажами с этим навыком."
    }
    {
        en = "Practiced footwork allows you to dance around your opponents!"
        ru = "Умелая работа ног позволит вам танцевать вокруг противников!!"
    }
    {
        en = "Your experience in battle has led to you being able to quickly adapt to an opponent's fighting style!"
        ru = "Ваш боевой опыт позволяет быстро приспосабливаться к стилю боя противника!"
    }
    {
        // "Every time an opponent attacks you in melee or you attack an opponent, gain a stacking " + ::MSU.Text.colorPositive("+3") + " [Melee Skill|Concept.MeleeSkill] and [Melee Defense|Concept.MeleeDefense] against that opponent for the remainder of the combat.",
        mode = "pattern"
        en = "Every time an opponent attacks you in melee or you attack an opponent, gain a stacking <v:val_tag> [Melee Skill|Concept.MeleeSkill] and [Melee Defense|Concept.MeleeDefense] against that opponent for the remainder of the combat."
        ru = "Каждый раз, когда персонаж атакует кого-то или защищается в ближнем бою, до конца боя он получает накапливаемый бонус в <v> к [навыку ближнего боя|Concept.MeleeSkill] и [защите в ближнем бою|Concept.MeleeDefense] против этого противника."
    }
    {
        // "Once the total bonus reaches " + ::MSU.Text.colorPositive(15) + ", all subsequent attacks increase it by " + ::MSU.Text.colorPositive("+1") + " only."
        mode = "pattern"
        en = "Once the total bonus reaches <v:val_tag>, all subsequent attacks increase it by <v2:val_tag> only."
        ru = "Как только общий бонус достигает <v>, все последующие атаки увеличивают его только на <v2>."
    }
    {
        en = "Learn the ancient art of fighting in a formation."
        ru = "Научитесь древнему искусству боя в строю."
    }
    {
        en = "Two-Handed Weapon with Piercing Attack, or Shield"
        ru = "Двуручное оружие с колющей атакой или щит"
    }
    {
        // "When attacking or defending in melee, gain " + ::MSU.Text.colorPositive("+1") + " [Reach|Concept.Reach] per adjacent ally who is wielding a two-handed weapon with a piercing attack or a shield.",
        mode = "pattern"
        en = "When attacking or defending in melee, gain <v:val_tag> [Reach|Concept.Reach] per adjacent ally who is wielding a two-handed weapon with a piercing attack or a shield."
        ru = "Атакуя или защищаясь в ближнем бою, персонаж получает <v> к [досягаемости|Concept.Reach] за каждого рядом стоящего союзника, владеющего двуручным оружием с колющей атакой или щитом."
    }
    {
        en = "Ignore the defense malus from being [surrounded|Concept.Surrounding] by enemies up to the number of such adjacent allies. This includes enemies with the [$ $|Perk+perk_backstabber] perk."
        ru = "Уменьшает штраф к защите от количества [окружающих|Concept.Surrounding] врагов за счёт количества находящихся рядом союзников. В том числе касается и врагов с навыком [Командная работа|Perk+perk_backstabber]."
    }
    {
        en = "Does not work with bucklers."
        ru = "Не работает с баклерами."
    }
    {
        en = "You're a professional, experienced fighter!"
        ru = "Ты стал настоящим опытным воином!"
    }
    {
        en = "Gain the first two [perks|Concept.Perk] in a random melee perk group that you have access to."
        ru = "Персонаж получает первые два [навыка|Concept.Perk] в случайной доступной ему группе навыков ближнего боя."
    }
    {
        en = "The Captain said he'd take a gamble on you, but you'd better not disappoint!"
        ru = "Командир сделал на тебя ставку, так что не вздумай разочаровать его!"
    }
    {
        // "Upon reaching level 11, this perk has a " + ::MSU.Text.colorPositive("50%") + " chance of being replaced with [$ $|Perk+perk_rf_realized_potential].",
        mode = "pattern"
        en = "Upon reaching level 11, this perk has a <v:val_tag> chance of being replaced with [$ $|Perk+perk_rf_realized_potential]."
        ru = "С шансом <v> при достижении 11 уровня этот навык будет заменён на [Реализованный потенциал|Perk+perk_rf_realized_potential]."
    }
    {
        en = "If unsuccessful, this perk is replaced by [$ $|Perk+perk_rf_failed_potential] which does nothing."
        ru = "В случае неудачи этот навык заменяется на [Нереализованный потенциал|Perk+perk_rf_failed_potential], который не имеет никакого эффекта."
    }
    {
        // "A [$ $|Skill+player_character_trait] has a " + ::MSU.Text.colorPositive("100%") + " chance to succeed."
        mode = "pattern"
        en = "A [$ $|Skill+player_character_trait] has a <v:val_tag> chance to succeed."
        ru = "[Персонаж игрока|Skill+player_character_trait] имеет <v> шанс на успех."
    }
    {
        en = "Break their ranks, break their backs, break them all!"
        ru = "Сломайте их ряды, сломайте их спины, сломайте их!"
    }
    {
        en = "Unlocks the [$ $|Skill+rf_onslaught_skill] skill which allows you and nearby members of your company to gain increased [Initiative|Concept.Initiative], [Melee Skill|Concept.MeleeSkill] and one use of the [$ $|Skill+rf_line_breaker_skill] skill for 2 [rounds|Concept.Round]. This use of [$ $|Skill+rf_line_breaker_skill] has a reduced [Action Point|Concept.ActionPoints] and [Fatigue|Concept.Fatigue] cost."
        ru = "Становится доступным умение [Натиск|Skill+rf_onslaught_skill], позволяющее персонажу и стоящим рядом братьям повысить [инициативу|Concept.Initiative], [навык ближнего боя|Concept.MeleeSkill] и получить одно использование умения [Прорвать строй|Skill+rf_line_breaker_skill] на один [раунд|Concept.Round]. При этом затраты [ОД|Concept.ActionPoints] и [выносливости|Concept.Fatigue] на применение умения [Прорвать строй|Skill+rf+line_breaker_skill] снижены."
    }
    {
        en = "Rattle your enemies to their bones to weaken them!"
        ru = "Сотрясите врагов до костей, чтобы ослабить их!"
    }
    {
        en = "Every hit applies the [$ $|Skill+rf_rattled_effect] effect for one [turn|Concept.Turn]."
        ru = "Каждое попадание накладывает эффект [Потеря равновесия|Skill+rf_rattled_effect] на один [ход|Concept.Turn]."
    }
    {
        en = "From bones to brawn! This character has truly come a long way. Who was once a dreg of society is now a full-fledged mercenary."
        ru = "Из грязи в князи! Этот персонаж действительно прошёл долгий путь. Тот, кто некогда был отбросом общества, ныне стал матёрым наёмником."
    }
    {
        // "Require " + ::MSU.Text.colorNegative("100%") + " more daily wage.",
        mode = "pattern"
        en = "Require <v:val_tag> more daily wage."
        ru = "Требует жалование на <v> выше."
    }
    {
        en = "Refund all spent Perk Points."
        ru = "Верните все потраченные очки навыков."
    }
    {
        // "Gain " + ::MSU.Text.colorPositive("+1") + " Perk Point.",
        mode = "pattern"
        en = "Gain <v:val_tag> Perk Point."
        ru = "Даёт <v> очко навыков"
    }
    {
        // "Gain " + ::MSU.Text.colorPositive("1") + " random Shared Perk Group.",
        plural = "v"
        en = "Gain <v:val_tag> random Shared Perk Group."
        n1 = "Даёт <v> случайную группу общих навыков."
        n2 = "Даёт <v> случайные группы общих навыков."
        n5 = "Даёт <v> случайных групп общих навыков."
    }
    {
        // "Gain " + ::MSU.Text.colorPositive("2") + " random Weapon Perk Groups.",
        plural = "v"
        en = "Gain <v:val_tag> random Weapon Perk Groups."
        n1 = "Даёт <v> случайную группу оружейных навыков."
        n2 = "Даёт <v> случайные группы оружейных навыков."
        n5 = "Даёт <v> случайных групп оружейных навыков."
    }
    {
        // "All Attributes are increased by " + ::MSU.Text.colorPositive("+15") + "."
        mode = "pattern"
        en = "All Attributes are increased by <v:val_tag>."
        ru = "Все характеристики увеличиваются на <v>."
    }
    {
        en = "Show 'em how it's done!"
        ru = "Покажите им, как это делается!"
    }
    {
        // "Gain a " + ::MSU.Text.colorPositive("25%") + " chance to perform an attack against an adjacent opponent who misses a melee attack against you. This attack costs no [Action Points|Concept.ActionPoints] but can only trigger if you have enough [Fatigue|Concept.Fatigue] to afford it. A resolve check is triggered for you, and if successful, the attack builds no [Fatigue|Concept.Fatigue].",
        mode = "pattern"
        en = "Gain a <v:val_tag> chance to perform an attack against an adjacent opponent who misses a melee attack against you. This attack costs no [Action Points|Concept.ActionPoints] but can only trigger if you have enough [Fatigue|Concept.Fatigue] to afford it. A resolve check is triggered for you, and if successful, the attack builds no [Fatigue|Concept.Fatigue]."
        ru = "Во время боя персонаж получает эффект [Отпор|Skill+rf_rebuke_effect], дающий шанс <v> провести атаку против рядом стоящего противника, промахнувшегося по персонажу в ближнем бою. Эта атака не тратит [ОД|Concept.ActionPoints], но производится только при наличии достаточной для удара [выносливости|Concept.Fatigue]. У персонажа срабатывает проверка боевого духа, а успешная атака не расходует [выносливости|Concept.Fatigue]."
    }
    {
        // "When wielding a shield, the chance is increased by an additional " + ::MSU.Text.colorPositive("+15%") + " and the attack does not build or require any [Fatigue|Concept.Fatigue]."
        mode = "pattern"
        en = "When wielding a shield, the chance is increased by an additional <v:val_tag> and the attack does not build or require any [Fatigue|Concept.Fatigue]."
        ru = "При использовании щита шанс увеличивается ещё на <v>, а атака не расходует [выносливости|Concept.Fatigue]."
    }
    {
        en = "Captain said take it slow and steady and I could become a legend someday!"
        ru = "Командир сказал, если я не буду торопиться и буду упорным, то когда-нибудь стану легендой!"
    }
    {
        // "[Experience|Concept.Experience] gained is increased by " + ::MSU.Text.colorPositive("20%") + " for the next 5 [levels|Concept.Level] and by " + ::MSU.Text.colorPositive("5%") + " after that."
        mode = "pattern"
        en = "[Experience|Concept.Experience] gained is increased by <v:val_tag> for the next 5 [levels|Concept.Level] and by <v2:val_tag> after that."
        ru = "Получаемый [опыт|Concept.Experience] увеличивается на <v> на следующие 5 [уровней|Concept.Level] и на <v2> после этого."
    }
    {
        // "Gain " + ::MSU.Text.colorPositive(2) + " perk points upon completing your next 5 [levels|Concept.Level] after picking this perk."
        plural = "v"
        en = "Gain <v:val_tag> perk points upon completing your next 5 [levels|Concept.Level] after picking this perk."
        n1 = "Персонаж дополнительно получает <v> очко навыков после набора следующих 5 [уровней|Concept.Level] от момента изучения этого навыка."
        n2 = "Персонаж дополнительно получает <v> очка навыков после набора следующих 5 [уровней|Concept.Level] от момента изучения этого навыка."
        n5 = "Персонаж дополнительно получает <v> очков навыков после набора следующих 5 [уровней|Concept.Level] от момента изучения этого навыка."
    }
    {
        en = "Make it rain blood!"
        ru = "Да прольётся кровавый дождь!"
    }
    {
        // "The first 2 [fatalities|Concept.Fatality] during your [turn|Concept.Turn] instantly restore " + ::MSU.Text.colorPositive(3) + " [Action Points|Concept.ActionPoints] each.",
        mode = "pattern"
        en = "The first 2 [fatalities|Concept.Fatality] during your [turn|Concept.Turn] instantly restore <v:val_tag> [Action Points|Concept.ActionPoints] each."
        ru = "Первые 2 [смертельных удара|Concept.Fatality] во время [хода|Concept.Turn] персонажа мгновенно восстанавливают <v> [ОД|Concept.ActionPoints] за каждый."
    }
    {
        en = "Can only trigger once per attack."
        ru = "Срабатывает однократно за одну атаку."
    }
    {
        en = "Orcs call me brother!"
        ru = "Орки зовут меня братом!"
    }
    {
        // "The [Fatigue|Concept.Fatigue] cost of weapon skills is reduced by " + ::MSU.Text.colorNegative("25%") + "."
        mode = "pattern"
        en = "The [Fatigue|Concept.Fatigue] cost of weapon skills is reduced by <v:val_tag>."
        ru = "Затраты [выносливости|Concept.Fatigue] на применение умений оружия снижаются на <v>."
    }
    {
        en = "I'm not done yet."
        ru = "Я ещё не закончил."
    }
    {
        // "When you use [Wait|Concept.Wait], recover [Action Points|Concept.ActionPoints] until you have " + ::MSU.Text.colorPositive("4") + " [Action Points|Concept.ActionPoints]."
        mode = "pattern"
        en = "When you use [Wait|Concept.Wait], recover [Action Points|Concept.ActionPoints] until you have <v:val_tag> [Action Points|Concept.ActionPoints]."
        ru = "При использовании умения [Ожидание|Concept.Wait], дополнительно восстанавливаются [ОД|Concept.ActionPoints], до уровня в <v> [ОД|Concept.ActionPoints]"
    }
    {
        en = "SHIELDWAAAAAAAALL!!!"
        ru = "СТЕНА ЩИТО-О-О-ОВ!!!"
    }
    {
        en = "Allies with a shield will use [$ $|Skill+shieldwall] for free at the start of each battle."
        ru = "Союзники с щитом будут бесплатно использовать умение [Стена щитов|Skill+shieldwall] в начале каждого боя."
    }
    {
        // "Allies within 2 tiles have the [Action Point|Concept.ActionPoints] and [Fatigue|Concept.Fatigue] costs of [$ $|Skill+shieldwall] halved. Cannot reduce the [Action Point|Concept.ActionPoints] cost below " + ::MSU.Text.colorNegative(2) + ".",
        mode = "pattern"
        en = "Allies within 2 tiles have the [Action Point|Concept.ActionPoints] and [Fatigue|Concept.Fatigue] costs of [$ $|Skill+shieldwall] halved. Cannot reduce the [Action Point|Concept.ActionPoints] cost below <v:val_tag>."
        ru = "У союзников в пределах 2 клеток затраты [ОД|Concept.ActionPoints] и [выносливости|Concept.Fatigue] на умение [Стена щитов|Skill+shieldwall] уменьшаются вдвое. Невозможно снизить затраты [ОД|Concept.ActionPoints] ниже <v>."
    }
    {
        en = "If you have the [$ $|Skill+shieldwall] skill available, any ally who starts or ends their [turn|Concept.Turn] adjacent to you will use [$ $|Skill+shieldwall] for free."
        ru = "Если у персонажа есть умение [Стена щитов|Skill+shieldwall], любой союзник, который начинает или заканчивает свой [ход|Concept.Turn] рядом с ним, использует [Стена щитов|Skill+shieldwall] бесплатно."
    }
    {
        en = "You will use [$ $|Skill+shieldwall] for free as long as you start or end your [turn|Concept.Turn] adjacent to an ally who has the [$ $|Skill+shieldwall] skill available."
        ru = "Персонаж со щитом будет бесплатно использовать умение [Стена щитов|Skill+shieldwall], если начинает или заканчивает свой [ход|Concept.Turn] рядом с союзником, у которого доступно умение [Стена щитов|Skill+shieldwall]."
    }
    {
        en = "Only members of your company are considered allies for the purposes of this [perk|Concept.Perk]."
        ru = "Для этого [навыка|Concept.Perk] союзниками считаются только члены отряда"
    }
    {
        en = "Training against melons of all types has given you a penchant for hitting heads!"
        ru = "Тренировка на дынях всех сортов дала персонажу опыт ударов по головам!"
    }
    {
        // "All attacks, melee or ranged, gain " + ::MSU.Text.colorPositive("+10%") + " chance to hit the head."
        mode = "pattern"
        en = "All attacks, melee or ranged, gain <v:val_tag> chance to hit the head."
        ru = "Все атаки, ближние или дальние, получают <v> к шансу попадания в голову."
    }
    {
        en = "Till death do us part!"
        ru = "Пока смерть не разлучит нас!"
    }
    {
        en = "Link your soul with adjacent allies redirecting a portion of all incoming damage to [Hitpoints|Concept.Hitpoints] to a random adjacent ally. Does not work with allies that also have this perk."
        ru = "Свяжите свою душу с рядом стоящими союзниками, перенаправляя часть всего входящего урона по [ОЗ|Concept.Hitpoints] случайному рядом стоящему союзнику. Не работает с союзниками, у которых также есть этот навык."
    }
    {
        en = "Hold your ground and take your time to line up a more accurate shot."
        ru = "Укрепиться на позиции и выровнять дыхание, чтобы сделать более точный выстрел."
    }
    {
        en = "'Yeah, skill doesn't mean so much when you're surrounded by 10 angry townsfolk with sharp pitchforks!'"
        ru = "'Да, мастерство не многое решает, когда тебя окружает дюжина разгневанных горожан с острыми вилами!'"
    }
    {
        // "For each adjacent ally, gain " + ::MSU.Text.colorPositive("+2") + " [Melee Skill|Concept.MeleeSkill], [Ranged Skill|Concept.RangeSkill], [Melee Defense|Concept.MeleeDefense] and [Ranged Defense|Concept.RangeDefense] and " + ::MSU.Text.colorPositive("+5") + " [Resolve|Concept.Bravery]."
        mode = "pattern"
        en = "For each adjacent ally, gain <v:val_tag> [Melee Skill|Concept.MeleeSkill], [Ranged Skill|Concept.RangeSkill], [Melee Defense|Concept.MeleeDefense] and [Ranged Defense|Concept.RangeDefense] and <v2:val_tag> [Resolve|Concept.Bravery]."
        ru = "За каждого стоящего рядом союзника персонаж получает <v> к [навыку ближнего боя|Concept.MeleeSkill], [навыку дальнего боя|Concept.RangeSkill], [защите в ближнем бою|Concept.MeleeDefense], [защите в дальнем бою|Concept.RangeDefense] и <v2> к [решимости|Concept.Bravery]."
    }
    {
        en = "Your will to live is strong!"
        ru = "Твоя воля к жизни сильна!"
    }
    {
        // "Whenever you are attacked, gain a stacking bonus to [Melee Defense|Concept.MeleeDefense] and [Ranged Defense|Concept.RangeDefense] of " + ::MSU.Text.colorPositive("+2") + " on a miss and " + ::MSU.Text.colorPositive("+5") + " on a hit. This can stack up to " + ::MSU.Text.colorPositive("5") + " times for misses and up to " + ::MSU.Text.colorPositive("2") + " times for hits.",
        mode = "pattern"
        en = "Whenever you are attacked, gain a stacking bonus to [Melee Defense|Concept.MeleeDefense] and [Ranged Defense|Concept.RangeDefense] of <v:val_tag> on a miss and <v2:val_tag> on a hit. This can stack up to <v3:val_tag> times for misses and up to <v4:val_tag> times for hits."
        ru = "Всякий раз, когда персонажа атакуют, он получает суммирующийся бонус к защите в [ближнем|Concept.MeleeDefense] и [дальнем|Concept.RangeDefense] бою в размере <v> при промахе и <v2> при попадании по нему. Бонус может складываться до <v3> раз при промахах и до <v4> раз при попаданиях."
    }
    {
        en = "At the start of every [turn|Concept.Turn] the bonus is reset except the bonus gained from getting hit which is retained for the remainder of the combat."
        ru = "В начале каждого [хода|Concept.Turn] бонус сбрасывается, за исключением бонуса от попаданий, который сохраняется до конца боя."
    }
    {
        en = "Keep your enemies at bay with the sweeping swings of your weapon!"
        ru = "Держите врагов на расстоянии с помощью взмахов своего оружия!"
    }
    {
        en = "Melee [AOE|Concept.AOE] attack"
        ru = "Атака ближнего боя [по области|Concept.AOE]"
    }
    {
        // "AOE attacks, hit or miss, increase your [Reach|Concept.Reach] by " + ::MSU.Text.colorPositive("+3") + ". Additionally, the targeted enemies\' [Reach|Concept.Reach] is reduced by " + ::MSU.Text.colorPositive("-3") + " for their attacks against you.",
        mode = "pattern"
        en = "AOE attacks, hit or miss, increase your [Reach|Concept.Reach] by <v:val_tag>. Additionally, the targeted enemies' [Reach|Concept.Reach] is reduced by <v2:val_tag> for their attacks against you."
        ru = "Выполнение атаки [по области|Concept.AOE], успешной или нет, увеличивает [досягаемость|Concept.Reach] персонажа на <v>. Кроме того, у целевых противников [досягаемость|Concept.Reach] уменьшена <v2> для их атак по персонажу."
    }
    {
        en = "The [effect|Concept.StatusEffect] does not stack and lasts until the start of your next [turn|Concept.Turn]."
        ru = "[Эффект|Concept.StatusEffect] не складывается и длится до начала следующего [хода|Concept.Turn] персонажа."
    }
    {
        en = "Create an opening, then finish them!"
        ru = "Продырявь врага, а затем прикончи его!"
    }
    {
        // "A successful attack with your mainhand dagger reduces the [Action Point|Concept.ActionPoints] cost of all its skills by " + ::MSU.Text.colorPositive("2") + " to a minimum of " + ::MSU.Text.colorPositive("2") + " for the remainder of this [turn|Concept.Turn].",
        mode = "pattern"
        en = "A successful attack with your mainhand dagger reduces the [Action Point|Concept.ActionPoints] cost of all its skills by <v:val_tag> to a minimum of <v2:val_tag> for the remainder of this [turn|Concept.Turn]."
        ru = "Успешная атака кинжалом в правой руке снижает затраты [ОД|Concept.ActionPoints] для всех его умений на <v>, вплоть до минимума в <v2>, до конца текущего [хода|Concept.Turn]"
    }
    {
        en = "The effect expires upon missing an attack, switching your weapon, switching the target, killing the target, or using any skill that is not a dagger attack."
        ru = "Действие эффекта заканчивается при промахе, смене оружия, убийстве цели или использовании любого умения, кроме атак кинжалом."
    }
    {
        en = "Let's Dance!"
        ru = "Давай потанцуем!"
    }
    {
        en = "Gain additional [Initiative|Concept.Initiative] equal to the armor ignore percentage of your equipped sword."
        ru = "Персонаж получает дополнительный процент к [инициативе|Concept.Initiative], равный урону меча в руке, который игнорирует броню."
    }
    {
        // "When using a non-fencing sword, the [Action Point|Concept.ActionPoints] cost of non-AOE skills is reduced by " + ::MSU.Text.colorPositive(1) + " and these skills build up " + ::MSU.Text.colorPositive("25%") + " less [Fatigue|Concept.Fatigue].",
        mode = "pattern"
        en = "When using a non-fencing sword, the [Action Point|Concept.ActionPoints] cost of non-AOE skills is reduced by <v:val_tag> and these skills build up <v2:val_tag> less [Fatigue|Concept.Fatigue]."
        ru = "При использовании нефехтовального меча затраты [ОД|Concept.ActionPoints] умений, не имеющих атак по области, снижаются на <v>, а затраты [выносливости|Concept.Fatigue] снижаются на <v2>."
    }
    {
        en = "Allows [$ $|Skill+rf_passing_step_skill] to be usable even while holding something, e.g. a shield, in your offhand."
        ru = "Позволяет использовать умение [Финт ногами|Skill+rf_passing_step_skill], даже при наличии снаряжения (например, щита) в левой руке."
    }
    {
        // "[$ $|Skill+rf_passing_step_skill] costs " + ::MSU.Text.colorPositive(2) + " fewer [Action Points|Concept.ActionPoints] and builds " + ::MSU.Text.colorPositive(2) + " less [Fatigue|Concept.Fatigue], both down to a minimum of 0."
        mode = "pattern"
        en = "[$ $|Skill+rf_passing_step_skill] costs <v:val_tag> fewer [Action Points|Concept.ActionPoints] and builds <v2:val_tag> less [Fatigue|Concept.Fatigue], both down to a minimum of 0."
        ru = "Умение [Финт ногами|Skill+rf_passing_step_skill] тратит на <v> меньше [ОД|Concept.ActionPoints] и на <v2> меньше [выносливости|Concept.Fatigue], вплоть до минимума в 0."
    }
    {
        // Footer = ::MSU.Text.colorNegative("You can only pick ONE perk from the Swordmaster perk group.")
        mode = "pattern"
        en = "<o:tag>You can only pick ONE perk from the Swordmaster perk group.<c:tag>"
        ru = "<o>Вы можете выбрать только ОДИН навык из группы навыков 'Мастер меча'.<c>"
    }
    {
        en = "You have to fight for your place in this world."
        ru = "Ты должен сражаться за своё место в этом мире."
    }
    {
        en = "Unlocks the [$ $|Skill+rf_swordmaster_kick_skill] skill which allows you to stagger a target, perform a free attack against them. If the attack is successful, the target is knocked back a tile."
        ru = "Становится доступным умение [Пинок|Skill+rf_swordmaster_kick_skill], позволяющее провести бесплатную атаку по противнику и ошеломить его. При успешной атаке цель отбрасывается на одну клетку назад."
    }
    {
        en = "Unlocks the [$ $|Skill+rf_swordmaster_push_through_skill] skill which allows you to stagger a target and perform a free attack against them. If the attack is successful, the target is knocked back a tile and you move into their place."
        ru = "Становится доступным умение [Прорвать ряды|Skill+rf_swordmaster_push_through_skill], которое позволяет провести свободную атаку по цели, чтобы оттолкнуть её и занять освободившуюся клетку."
    }
    {
        en = "Unlocks the [$ $|Skill+rf_swordmaster_tackle_skill] which performs a free attack against the target. If the attack is successful, the target is [$ $|Skill+stunned_effect] and you exchange positions with the target."
        ru = "Становится доступным умение [Перехват|Skill+rf_swordmaster_tackle_skill], позволяющее провести бесплатную атаку по противнику. При попадании цель будет [оглушена|Skill+stunned_effect], а персонаж обменяется с ней местами."
    }
    {
        en = "There's a fine line between bravery and stupidity."
        ru = "Существует тонкая грань между храбростью и глупостью."
    }
    {
        en = "Two-Handed Non-Fencing Sword"
        ru = "Двуручный (не фехтовальный) меч"
    }
    {
        en = "Unlocks the [$ $|Skill+rf_swordmaster_charge_skill] that allows you to close the gap with your opponents, and attack, all in one action."
        ru = "Становится доступным умение [Неумолимый выпад|Skill+rf_swordmaster_charge_skill], позволяющее персонажу сократить разрыв с противниками и атаковать за одно действие."
    }
    {
        en = "A sword, too, can take someone's head off just fine!"
        ru = "Меч тоже может запросто снести кому-нибудь голову!"
    }
    {
        en = "Non-Fencing Sword"
        ru = "Нефехтовальный меч"
    }
    {
        en = "Gain the [$ $|Skill+decapitate] skill with swords."
        ru = "Персонаж получает умение [Обезглавливание|Skill+decapitate] при использовании мечей."
    }
    {
        en = "Gain all the perks of the Cleaver perk group when using a sword. Swords now additionally qualify as Cleavers for the purposes of these perks."
        ru = "При использовании меча вы получаете все преимущества группы навыков 'Тесаки'. Мечи теперь дополнительно считаются тесаками для этих навыков."
    }
    {
        en = "Attacks from swords inflict [$ $|Skill+bleeding_effect] on the target."
        ru = "Атаки мечом вызывают у цели [кровотечение|Skill+bleeding_effect]"
    }
    {
        en = "Adds the Cleaver perk group to this character's perk tree."
        ru = "Добавляет группу навыков 'Тесаки' в дерево навыков этого персонажа."
    }
    {
        en = "Let me show you how to thread a needle... blindfolded!"
        ru = "Позволь, я покажу тебе, как вдевать нитку в иголку... с завязанными глазами!"
    }
    {
        // "Gain " + ::MSU.Text.colorPositive("+1") + " [Melee Skill|Concept.MeleeSkill] and [Melee Defense|Concept.MeleeDefense] and " + ::MSU.Text.colorPositive("+1%") + " additional damage ignoring armor per character level.",
        mode = "pattern"
        en = "Gain <v:val_tag> [Melee Skill|Concept.MeleeSkill] and [Melee Defense|Concept.MeleeDefense] and <v2:val_tag> additional damage ignoring armor per character level."
        ru = "Персонаж получает <v> к [навыку ближнего боя|Concept.MeleeSkill] и [защите в ближнем бою|Concept.MeleeDefense], а также <v2> дополнительного урона, игнорирующего броню, за уровень персонажа."
    }
    {
        // "While wielding a fencing type sword an additional " + ::MSU.Text.colorPositive("25%") + " of damage ignores armor."
        mode = "pattern"
        en = "While wielding a fencing type sword an additional <v:val_tag> of damage ignores armor."
        ru = "При использовании фехтовального меча дополнительные <v> урона игнорируют броню."
    }
    {
        en = "Bring in the harvest!"
        ru = "Сбор жатвы!"
    }
    {
        // "The [Action Point|Concept.ActionPoints] costs of AOE sword skills is reduced by " + ::MSU.Text.colorPositive(2) + " and the [Fatigue|Concept.Fatigue] cost by " + ::MSU.Text.colorPositive("10%") + "."
        mode = "pattern"
        en = "The [Action Point|Concept.ActionPoints] costs of AOE sword skills is reduced by <v:val_tag> and the [Fatigue|Concept.Fatigue] cost by <v2:val_tag>."
        ru = "Затраты [ОД|Concept.ActionPoints] атак меча по области уменьшаются на <v>, а затраты [выносливости|Concept.Fatigue] - на <v2>."
    }
    {
        en = "King of all trades. Jack of none."
        ru = "Подмастерье всех ремёсел, мастер ни одного."
    }
    {
        en = "Unlocks three stances which can be switched to during combat for a small [Action Point|Concept.ActionPoints] and [Fatigue|Concept.Fatigue] cost to gain different effects that last as long as the stance is kept."
        ru = "Становятся доступными три стойки, между которыми можно переключаться в бою за небольшие затраты [ОД|Concept.ActionPoints] и [выносливости|Concept.Fatigue]. Каждая даёт свои эффекты, пока персонаж её держит."
    }
    {
        en = "Time in training has allowed you to come up with an efficient way to organize your ammo, while increasing your accuracy!"
        ru = "Время, проведенное в тренировках, позволило вам найти эффективный способ хранения боеприпасов, а также повысить точность!"
    }
    {
        // "Ranged attacks gain " + ::MSU.Text.colorPositive("+10%") + " chance to hit against enemies wielding ranged weapons or enemies not in cover."
        mode = "pattern"
        en = "Ranged attacks gain <v:val_tag> chance to hit against enemies wielding ranged weapons or enemies not in cover."
        ru = "Атаки дальнего боя дают <v> к шансу попадания по врагам с оружием дальнего боя или врагам без укрытия."
    }
    {
        en = "By keeping ahead of your opponent, you set the terms of engagement!"
        ru = "Опережая противника, вы устанавливаете условия боя!"
    }
    {
        // "Gain " + ::MSU.Text.colorPositive(1) + " stack for every hit or miss against any target during your [turn|Concept.Turn]."
        plural = "v"
        en = "Gain <v:val_tag> stack for every hit or miss against any target during your [turn|Concept.Turn]."
        n1 = "Даёт персонажу <v> уровень бонуса за каждое попадание или промах по любой цели во время своего [хода|Concept.Turn]."
        n2 = "Даёт персонажу <v> уровня бонуса за каждое попадание или промах по любой цели во время своего [хода|Concept.Turn]."
        n5 = "Даёт персонажу <v> уровней бонуса за каждое попадание или промах по любой цели во время своего [хода|Concept.Turn]."
    }
    {
        // "Each stack increases your [Initiative|Concept.Initiative] by " + ::MSU.Text.colorPositive("+15") + ". This bonus is carried over into your next [turn|Concept.Turn] but only until the first skill used or upon [waiting|Concept.Wait] that [turn|Concept.Turn].",
        mode = "pattern"
        en = "Each stack increases your [Initiative|Concept.Initiative] by <v:val_tag>. This bonus is carried over into your next [turn|Concept.Turn] but only until the first skill used or upon [waiting|Concept.Wait] that [turn|Concept.Turn]."
        ru = "Каждый уровень бонуса увеличивает [инициативу|Concept.Initiative] персонажа на <v>. Этот бонус переносится на следующий [ход|Concept.Turn], но только до первого использования умения или [ожидания|Concept.Wait]."
    }
    {
        // "During a [turn|Concept.Turn] gain " + ::MSU.Text.colorPositive("half") + " of the stacks gained during the previous [turn|Concept.Turn] as additional [Action Points|Concept.ActionPoints] and attacks build up " + ::MSU.Text.colorPositive("5%") + " less [Fatigue|Concept.Fatigue] per such stack."
        mode = "pattern"
        en = "During a [turn|Concept.Turn] gain <o:tag>half<c:tag> of the stacks gained during the previous [turn|Concept.Turn] as additional [Action Points|Concept.ActionPoints] and attacks build up <v:val_tag> less [Fatigue|Concept.Fatigue] per such stack."
        ru = "Во время [хода|Concept.Turn] персонаж получает <o>половину<c> уровней бонуса, полученных во время предыдущего [хода|Concept.Turn], в качестве дополнительных [ОД|Concept.ActionPoints], а атаки затрачивают на <v> меньше [выносливости|Concept.Fatigue] за каждый такой уровень."
    }
    {
        en = "Gaze upon your death!"
        ru = "Узри свою смерть!"
    }
    {
        en = "Each attack that does damage to [Hitpoints|Concept.Hitpoints] triggers a mental [morale check|Concept.Bravery] for the target. If the target fails the morale check, it gains the [$ $|Skill+horrified_effect] effect."
        ru = "Каждая атака, наносящая урон по [ОЗ|Concept.Hitpoints], вызывает у цели проверку [боевого духа|Concept.Bravery]. При провале проверки, цель получает эффект [Охвачен ужасом|Skill+horrified_effect]."
    }
    {
        en = "'It's not uncommon to make it to the end of the battle not remembering any details, just that you slew many men!'"
        ru = "'Не редкость дойти до конца битвы, не помня никаких подробностей, кроме убийства многих людей!'"
    }
    {
        // "Whenever you attack or are attacked, hit or miss, gain a stacking " + ::MSU.Text.colorPositive("+5") + " [Initiative|Concept.Initiative] and " + ::MSU.Text.colorPositive("+5%") + " reduction to the [Fatigue|Concept.Fatigue] cost of skills until the end of your next [turn|Concept.Turn], up to a maximum of " + ::MSU.Text.colorPositive("+25") + " and " + ::MSU.Text.colorPositive("+25%") + " respectively.",
        mode = "pattern"
        en = "Whenever you attack or are attacked, hit or miss, gain a stacking <v:val_tag> [Initiative|Concept.Initiative] and <v2:val_tag> reduction to the [Fatigue|Concept.Fatigue] cost of skills until the end of your next [turn|Concept.Turn], up to a maximum of <v3:val_tag> and <v4:val_tag> respectively."
        ru = "При каждой атаке, персонажа или противника, успешной или нет, персонаж получает суммирующийся бонус <v> к [инициативе|Concept.Initiative] и <v2> к снижению затрат [выносливости|Concept.Fatigue] на использование умений до конца следующего [хода|Concept.Turn], вплоть до максимума в <v3> и <v4> соответственно."
    }
    {
        en = "Stacks gained during each [turn|Concept.Turn] are tracked separately."
        ru = "Уровни эффекта, полученные во время разных [ходов|Concept.Turn], рассчитываются отдельно."
    }
    {
        en = "Learn to call your strikes and target gaps in your opponents' armor!"
        ru = "Научитесь правильно наносить удары и находить бреши в броне противника!"
    }
    {
        // "Attacks have a random " + ::MSU.Text.colorPositive("+10%") + " to " + ::MSU.Text.colorPositive("+25%") + " armor penetration."
        mode = "pattern"
        en = "Attacks have a random <v:val_tag> to <v2:val_tag> armor penetration."
        ru = "Атаки имеют случайный бонус от <v> до <v2> к урону, проходящему сквозь броню."
    }
    {
        en = "'My projectiles find their own way'"
        ru = "'Мои снаряды сами находят дорогу'."
    }
    {
        en = "Learn to shoot hot and fast!"
        ru = "Научись быстро и метко стрелять!"
    }
    {
        en = "Gain the [$ $|Perk+perk_rf_hip_shooter] and [$ $|Perk+perk_rf_flaming_arrows] perks."
        ru = "Персонаж получает навыки [Стрельба навскидку|Perk+perk_rf_hip_shooter] и [Пылающие стрелы|Perk+perk_rf_flaming_arrows]."
    }
    {
        en = "'Let me take you on a trip to the floor.'"
        ru = "'Позволь пригласить тебя в увлекательное путешествие по земле.'"
    }
    {
        en = "Equipped Net"
        ru = "Сеть в руках"
    }
    {
        en = "The first successful melee attack every [turn|Concept.Turn] against an adjacent target will apply the [$ $|Skill+staggered_effect] effect."
        ru = "Каждый [ход|Concept.Turn] первая успешная атака ближнего боя по стоящему рядом противнику накладывает эффект [Ошеломлён|Skill+staggered_effect]."
    }
    {
        en = "When wielding a weapon with a [Reach|Concept.Reach] of less than 4, gain the difference in [Reach|Concept.Reach] up to 4."
        ru = "Если персонаж снаряжён оружием с [досягаемостью|Concept.Reach] менее 4, {0}увеличивает{1} преимущество персонажа в [досягаемости|Concept.Reach] до 4"
    }
    {
        en = "Once you get going, you cannot be stopped!"
        ru = "Когда вы начнёте, вас уже не остановить!"
    }
    {
        en = "As long as you have attacked at least once during your [turn|Concept.Turn], if you end the [turn|Concept.Turn] with half or fewer of your [Action Points|Concept.ActionPoints] remaining, gain a stack, up to a maximum of 5 stacks."
        ru = "Если персонаж атаковал хотя бы раз за свой [ход|Concept.Turn] и к завершению [хода|Concept.Turn] у него осталась половина или меньше [ОД|Concept.ActionPoints], даётся один уровень эффекта, вплоть до максимума в 5 уровней."
    }
    {
        // "Each stack increases [Action Points|Concept.ActionPoints] by " + ::MSU.Text.colorPositive("+1") + " and [Initiative|Concept.Initiative] by " + ::MSU.Text.colorPositive("+10") + ".",
        mode = "pattern"
        en = "Each stack increases [Action Points|Concept.ActionPoints] by <v:val_tag> and [Initiative|Concept.Initiative] by <v2:val_tag>."
        ru = "Каждый уровень эффекта увеличивает [ОД|Concept.ActionPoints] на <v> и [инициативу|Concept.Initiative] на <v2>."
    }
    {
        en = "Who's next?"
        ru = "Кто следующий?"
    }
    {
        // "Once per [turn|Concept.Turn], immediately after killing an opponent, if you move into the tile of the killed target, the [Action Point|Concept.ActionPoints] cost of the next skill used is " + ::MSU.Text.colorPositive("halved") + "."
        mode = "pattern"
        en = "Once per [turn|Concept.Turn], immediately after killing an opponent, if you move into the tile of the killed target, the [Action Point|Concept.ActionPoints] cost of the next skill used is <o:tag>halved<c:tag>."
        ru = "Один раз за [ход|Concept.Turn], сразу после убийства противника, при перемещении персонажа на клетку убитой цели, затраты [ОД|Concept.ActionPoints] на использование следующего умения сокращаются <o>наполовину<c>."
    }
    {
        en = "Unlocks the [$ $|Skill+rf_gain_ground_skill] skill which, immediately after killing an adjacent opponent, allows you to move into their tile ignoring [Zone of Control|Concept.ZoneOfControl] and with reduced [Action Point|Concept.ActionPoints] cost."
        ru = "Становится доступным умение [Укрепить позицию|Skill+rf_gain_ground_skill], позволяющее персонажу сразу после убийства рядом стоящего противника переместиться на его клетку, игнорируя [зоны контроля|Concept.ZoneOfControl], со сниженными затратами [ОД|Concept.ActionPoints]."
    }
    {
        en = "Revenge is a dish best served with a vengeance."
        ru = "Месть - это блюдо, которое лучше всего подавать с возмездием."
    }
    {
        // "Every time you are hit, gain a stacking " + ::MSU.Text.colorPositive("25%") + " damage bonus for your next attack.",
        mode = "pattern"
        en = "Every time you are hit, gain a stacking <v:val_tag> damage bonus for your next attack."
        ru = "При каждом получении удара персонаж получает суммирующийся бонус <v> к урону его следующей атаки."
    }
    {
        en = "The effect lasts until your next attack or the end of your [turn|Concept.Turn]."
        ru = "Эффект длится до следующей атаки персонажа или до конца его [хода|Concept.Turn]"
    }
    {
        en = "They shall pay for this!"
        ru = "Они заплатят за это!"
    }
    {
        en = "'On the battlefield, you must always be ready to defend at a moment's notice, or strike at a narrow opportunity!'"
        ru = "'На поле боя ты должен быть готов защищаться в любой момент и нанести ответный удар при малейшей возможности!'"
    }
    {
        // "At the end of your [turn|Concept.Turn], gain " + ::MSU.Text.colorPositive("half") + " of your remaining [Action Points|Concept.ActionPoints], rounded down, as additional [Action Points|Concept.ActionPoints] during your next [turn|Concept.Turn]."
        mode = "pattern"
        en = "At the end of your [turn|Concept.Turn], gain <o:tag>half<c:tag> of your remaining [Action Points|Concept.ActionPoints], rounded down, as additional [Action Points|Concept.ActionPoints] during your next [turn|Concept.Turn]."
        ru = "В конце [хода|Concept.Turn] персонаж получит <o>половину<c> оставшихся [ОД|Concept.ActionPoints], с округлением вниз, в качестве дополнительных [ОД|Concept.ActionPoints] на следующий [ход|Concept.Turn]."
    }
    {
        en = "You've learned to use the very momentum of your movement as a weapon unto itself!"
        ru = "Вы научились использовать свои движения как оружие!"
    }
    {
        en = "Melee or Throwing Attack"
        ru = "Атака ближнего боя или метательная атака"
    }
    {
        // "For every 2 tiles moved, the [Action Point|Concept.ActionPoints] cost of your next attack is reduced by " + ::MSU.Text.colorPositive(1) + " to a minimum of " + ::MSU.Text.colorPositive(1) + ", and the [Fatigue|Concept.Fatigue] cost is reduced by " + ::MSU.Text.colorPositive("10%") + ".",
        mode = "pattern"
        en = "For every 2 tiles moved, the [Action Point|Concept.ActionPoints] cost of your next attack is reduced by <v:val_tag> to a minimum of <v2:val_tag>, and the [Fatigue|Concept.Fatigue] cost is reduced by <v3:val_tag>."
        ru = "За каждые 2 пройденные клетки затраты [ОД|Concept.ActionPoints] на следующую атаку персонажа уменьшаются на <v>, вплоть до минимума в <v2>, а затраты [выносливости|Concept.Fatigue] сокращаются на <v3>."
    }
    {
        en = "The bonus is lost upon waiting or ending your [turn|Concept.Turn], using any skill, or swapping your weapon except to or from a throwing weapon."
        ru = "Действие эффекта заканчивается после [ожидания|Concept.Wait] или завершения [хода|Concept.Turn], а также при смене оружия, за исключением метательного."
    }
    {
        en = "You've learned well that weapons are like tools, tailor-made to accomplish specific tasks. Therefore, you carry a small arsenal, ready to handle any situation!"
        ru = "Вы хорошо усвоили, что оружие - лишь инструмент, созданный для выполнения вполне определённых задач. Поэтому вы носите с собой небольшой арсенал, способный соответствовать любой ситуации!"
    }
    {
        en = "Upon equipping a weapon, temporarily gain the first and second [perk|Concept.Perk] of all of its [perk|Concept.Perk] groups if you have the corresponding [perk|Concept.Perk] in any weapon [perk|Concept.Perk] group regardless of tier."
        ru = "Когда персонаж берёт в руки оружие, он временно получает первый и второй [навык|Concept.Perk] из всех имеющихся у оружия групп [навыков|Concept.Perk], если у персонажа есть соответствующий [навык|Concept.Perk] в любой группе оружейных [навыков|Concept.Perk], независимо от уровня навыка."
    }
    {
        en = "For [non-hybrid|Concept.HybridWeapon] weapons, this extends to the third [perk|Concept.Perk] as well."
        ru = "Для [негибридного|Concept.HybridWeapon] оружия это правило распространяется ещё и на третий [навык|Concept.Perk]."
    }
    {
        en = "Overwhelm your foes with metal and meat!"
        ru = "Захлестните врагов волной закованных в железо воинов!"
    }
    {
        // "Gain a stacking " + ::MSU.Text.colorPositive("20%") + " chance that an enemy requires two successful rolls to hit you per negative status effect affecting the enemy. Valid status effects include: [$ $|Skill+rf_worn_down_effect], [$ $|Skill+stunned_effect], [$ $|Skill+dazed_effect], [$ $|Skill+rf_rattled_effect], [$ $|Skill+net_effect], [$ $|Skill+sleeping_effect], [$ $|Skill+staggered_effect], [$ $|Skill+rooted_effect], [$ $|Skill+web_effect]."
        mode = "pattern"
        en = "Gain a stacking <v:val_tag> chance that an enemy requires two successful rolls to hit you per negative status effect affecting the enemy. Valid status effects include: [$ $|Skill+rf_worn_down_effect], [$ $|Skill+stunned_effect], [$ $|Skill+dazed_effect], [$ $|Skill+rf_rattled_effect], [$ $|Skill+net_effect], [$ $|Skill+sleeping_effect], [$ $|Skill+staggered_effect], [$ $|Skill+rooted_effect], [$ $|Skill+web_effect]."
        ru = "Врагам с некоторым шансом потребуется повторный успешный бросок, чтобы поразить персонажа. Этот шанс составляет <v> за каждый действующий на противника негативный эффект состояния ([Измотан|Skill+rf_worn_down_effect], [Оглушён|Skill+stunned_effect], [Выбит дух|Skill+dazed_effect], [Потеря равновесия|Skill+rf_rattled_effect], [Пойман в сеть|Skill+net_effect], [Сон|Skill+sleeping_effect], [Ошеломлён|Skill+staggered_effect], [Обездвижен|Skill+rooted_effect], [Оплетён паутиной|Skill+web_effect])"
    }
    {
        en = "Years of carrying heavy loads has given you the capability to carry the burden of your mercenary gear with ease!"
        ru = "Годы ношения тяжестей дали вам возможность с лёгкостью нести бремя снаряжения наёмника!"
    }
    {
        // "The penalty to [Maximum Fatigue|Concept.MaximumFatigue] and [Initiative|Concept.Initiative] from equipped items in your head, body, mainhand and offhand slots is reduced by " + ::MSU.Text.colorPositive("20%") + ". This effect stacks with [$ $|Perk+perk_brawny]."
        mode = "pattern"
        en = "The penalty to [Maximum Fatigue|Concept.MaximumFatigue] and [Initiative|Concept.Initiative] from equipped items in your head, body, mainhand and offhand slots is reduced by <v:val_tag>. This effect stacks with [$ $|Perk+perk_brawny]."
        ru = "Штраф к [выносливости|Concept.MaximumFatigue] и [инициативе|Concept.Initiative] от предметов на голове, теле и в обеих руках персонажа снижается на <v>. Складывается с эффектом от навыка [Двужильный|Perk+perk_brawny]."
    }
    {
        en = "Create a whirlwind of death with the spinning head of your flail!"
        ru = "Закрути смертельный вихрь билом своего кистеня!"
    }
    {
        // "Every attack with flails increases your current [Reach|Concept.Reach] by " + ::MSU.Text.colorPositive("+1") + " until your next [turn|Concept.Turn].",
        mode = "pattern"
        en = "Every attack with flails increases your current [Reach|Concept.Reach] by <v:val_tag> until your next [turn|Concept.Turn]."
        ru = "Каждая атака кистенем увеличивает текущую [досягаемость|Concept.Reach] персонажа на <v> до его следующего [хода|Concept.Turn]"
    }
    {
        // "With two-handed flails, when attacking a target who has lower current [Reach|Concept.Reach] than you, gain " + ::MSU.Text.colorPositive("+10%") + " chance to hit the head per difference in current [Reach|Concept.Reach] between you and the target.",
        mode = "pattern"
        en = "With two-handed flails, when attacking a target who has lower current [Reach|Concept.Reach] than you, gain <v:val_tag> chance to hit the head per difference in current [Reach|Concept.Reach] between you and the target."
        ru = "При атаке двуручным кистенем противника с текущей [досягаемостью|Concept.Reach] меньше, чем у персонажа, шанс попадания в голову увеличивается на <v> за разницу в текущей [досягаемости|Concept.Reach]."
    }
    {
        // "During your [turn|Concept.Turn], when attacking with one-handed flails, perform a free extra attack with " + ::MSU.Text.colorNegative("50%") + " less damage against a different adjacent enemy who has lower current [Reach|Concept.Reach] than you. This extra attack does not increase your [Reach|Concept.Reach].",
        mode = "pattern"
        en = "During your [turn|Concept.Turn], when attacking with one-handed flails, perform a free extra attack with <v:val_tag> less damage against a different adjacent enemy who has lower current [Reach|Concept.Reach] than you. This extra attack does not increase your [Reach|Concept.Reach]."
        ru = "Во время своего [хода|Concept.Turn] персонаж при атаке одноручным кистенем проводит бесплатную дополнительную атаку, наносящую на <v> меньше урона, по другому рядом стоящему противнику, с меньшей текущей [досягаемостью|Concept.Reach], чем у персонажа. Эта дополнительная атака не увеличивает текущую [досягаемость|Concept.Reach] персонажа."
    }
    {
        en = "Does not take into account abilities which ignore or modify [Reach|Concept.Reach] during an attack."
        ru = "Не учитывает способности, которые игнорируют или изменяют [досягаемость|Concept.Reach] во время атаки."
    }
    {
        en = "far away"
        ru = "очень далеко"
    }
    {
        en = "very far away"
        ru = "чрезвычайно далеко"
    }
    // FILE: mod_reforged/hooks/config/tip_of_the_day.nut
    {
        en = "Reforged: Similar to Flails, Bolas ignore the defense bonus of shields but not of 'Shieldwall'."
        ru = "Reforged: Подобно копьям, болы игнорируют бонус к защите от щитов - кроме умения 'Стена щитов'."
    }
    {
        en = "Non-player controlled characters will never run out of ammunition for bows, crossbows, and guns."
        ru = "У персонажей, не управляемых игроком, никогда не закончатся боеприпасы для луков, арбалетов и ручниц."
    }
    {
        en = "Reforged: While on a caravan mission, you can enter towns up to 2 tiles away instead of only on the same tile."
        ru = "Reforged: Находясь в караване, вы можете входить в города на расстоянии до 2 клеток от них, а не только на той же клетке."
    }
    {
        en = "The Mod Options have a lot of customizations regarding quality of life."
        ru = "В разделе 'Настройки модов' есть множество параметров, позволяющих настроить удобство игры."
    }
    {
        en = "Morale Checks are harder for every adjacent enemy and easier for every adjacent ally."
        ru = "Проверки боевого духа становятся сложнее за каждого рядом стоящего врага и проще за каждого рядом стоящего союзника."
    }
    {
        en = "Reforged: Click on an active contract to focus on its target on the world map, if it is known to you."
        ru = "Reforged: Нажмите ЛКМ по активному контракту, чтобы сфокусироваться на его цели на карте мира - если она вам известна."
    }
    {
        en = "Reforged: Tavern rumors will never be about legendary locations you have already discovered."
        ru = "Reforged: Слухи в таверне никогда не будут касаться легендарных мест, которые вы уже открыли."
    }
    {
        en = "Reforged: Enemies will drop loot only if your faction has dealt at least 50% of the total damage received by that enemy, regardless of the killer."
        ru = "Reforged: Добыча с противника станет вашей в том случае, если отряд нанёс не менее 50% от общего урона, полученного противником, независимо от того, кто в итоге нанёс последний удар."
    }
    {
        en = "Reforged: Experience from slain enemies is awarded depending on how much damage was dealt to them by your brothers."
        ru = "Reforged: Опыт, полученный от убитых врагов, начисляется в зависимости от того, сколько урона нанесли им ваши братья."
    }
    {
        en = "Reforged: You can customize the tactical tooltips of your characters and enemies in the Mod Options."
        ru = "Reforged: Вы можете настроить тактические подсказки персонажей и врагов в настройках мода."
    }
    {
        en = "Reforged: Undead can receive specific injuries, although it takes more damage than usual to inflict one."
        ru = "Reforged: Нежить может получать определённые травмы, хотя для этого требуется больше урона, чем обычно."
    }
    {
        en = "Reforged: Oathtaker brothers will regularly take a new random oath when playing regular origins."
        ru = "Reforged: Братья с происхождением 'Принёсшие обет' будут регулярно принимать новый случайный обет при игре в обычном режиме."
    }
    {
        en = "If you see colorful squares, do NOT save the game or you might end up with a corrupted save file."
        ru = "Если вы видите разноцветные квадраты, то НЕ сохраняйте игру, иначе вы можете повредить файл сохранения. Перезапустите игру и установите патч 4Gb."
    }
    {
        en = "Reforged: Weapons worn by your characters will always drop and be recovered after the battle, even if they break."
        ru = "Reforged: Оружие, которым экипированы ваши персонажи, всегда будет выпадать вам как добыча после боя, даже если сломается."
    }
    // FILE: mod_reforged/hooks/config/world_entity_common.nut
    // en = "factionname"
    // FILE: mod_reforged/hooks/config/world_location_names.nut
    {
        en = "Barrows of the Old Wyrd"
        ru = "Курганы суровой судьбы"
    }
    {
        en = "Frozen Cairns"
        ru = "Ледяные каирны"
    }
    {
        en = "Veiled Barrows"
        ru = "Тайные курганы"
    }
    {
        en = "Barrow-Moot Meadows"
        ru = "Курганные луга"
    }
    {
        en = "Snowmarked Ruin"
        ru = "Заснеженные развалины"
    }
    {
        en = "Drowned Hearth Graves"
        ru = "Погребённые очаги"
    }
    {
        en = "Whisperfen Hollow"
        ru = "Шепчущая лощина"
    }
    {
        en = "Duskfield Graves"
        ru = "Могилы сумеречных полей"
    }
    {
        en = "Helskeld"
        ru = "Хельскельд"
    }
    {
        en = "Coldshade Hollow"
        ru = "Тёмнохладная лощина"
    }
    {
        en = "The Howling Mound"
        ru = "Воющий курган"
    }
    {
        en = "Gravenhill"
        ru = "Могильный холм"
    }
    {
        en = "Barrowmark"
        ru = "Курганная марка"
    }
    {
        en = "Oathstone Barrows"
        ru = "Курганы рунных камней"
    }
    {
        en = "Vigil of the First Sons"
        ru = "Дозор первенцев"
    }
    {
        en = "Ironwake Barrows"
        ru = "Курганы железного следа"
    }
    {
        en = "Whispering Stones"
        ru = "Шепчущие камни"
    }
    {
        en = "Ancestor's Reach"
        ru = "Равнины предков"
    }
    {
        en = "Elder's Hollow"
        ru = "Лощина праотцев"
    }
    {
        en = "Barrow of the Nine Shields"
        ru = "Курган девяти щитов"
    }
    {
        en = "Sigfrid's Longrest"
        ru = "Сон Зигфрида"
    }
    {
        en = "The King's Bonehill"
        ru = "Королевский курган"
    }
    {
        en = "Kinmourne Hollow"
        ru = "Лощина родовой скорби"
    }
    {
        en = "Grove of Remembering"
        ru = "Роща воспоминаний"
    }
    {
        en = "Dreadwake Mound"
        ru = "Курган поминального ужаса"
    }
    {
        en = "Hollow Cairn"
        ru = "Полый каирн"
    }
    {
        en = "Barrow of Ash and Bone"
        ru = "Курган костяного пепла"
    }
    {
        en = "Stonefather's Mound"
        ru = "Курган отца камней"
    }
    {
        en = "Coldwake Barrow"
        ru = "Курган поминального хлада"
    }
    {
        en = "The Shaded Hill"
        ru = "Тёмный холм"
    }
    {
        en = "Silentwatch Cairn"
        ru = "Каирн безмолвного дозора"
    }
    {
        en = "Dustbound Hollow"
        ru = "Пыльный курган"
    }
    {
        en = "Windgrave"
        ru = "Могила ветров"
    }
    {
        en = "The Elder's Rest"
        ru = "Покой старейшины"
    }
    {
        en = "Wyrdstone Mound"
        ru = "Вещий курган"
    }
    {
        en = "Pale Hearth Barrow"
        ru = "Курган бледного очага"
    }
    {
        en = "Gravenrise"
        ru = "Подъятые могилы"
    }
    {
        en = "Whispering Barrow"
        ru = "Шепчущий курган"
    }
    {
        en = "The Moss-Touched Cairn"
        ru = "Замшелый каирн"
    }
    {
        en = "Hill of Broken Names"
        ru = "Холм забытых имён"
    }
    {
        en = "Kinwatch Mound"
        ru = "Курган родового дозора"
    }
    {
        en = "Rootwound Hollow"
        ru = "Лощина истерзанных корней"
    }
    {
        en = "Emberrest"
        ru = "Пепельный покой"
    }
    {
        en = "The Frost Cairn"
        ru = "Морозный каирн"
    }
    {
        en = "The Cracked Barrow"
        ru = "Треснувший курган"
    }
    {
        en = "Quietwake"
        ru = "Тихий помин"
    }
    {
        en = "Thawgrave"
        ru = "Оттаявшая могила"
    }
    {
        en = "Hushed Earth"
        ru = "Притихшая земля"
    }
    {
        en = "Barrow of Bitter Sleep"
        ru = "Курган горького сна"
    }
    {
        en = "The Low Cairn"
        ru = "Низкий каирн"
    }
    {
        en = "Rest of the Faded Banner"
        ru = "Покой поблекшего знамени"
    }
    {
        en = "The Hollow Step"
        ru = "Полый шаг"
    }
    {
        en = "Cairn of the Lost Sons"
        ru = "Каирн потерянных сыновей"
    }
    {
        en = "The Unearthed Place"
        ru = "Вскрытое место"
    }
    {
        en = "Crypt of the Oath-Bound"
        ru = "Крипта связанных клятвой"
    }
    {
        en = "Hall of the Flame-Taker"
        ru = "Зал пожирателя пламени"
    }
    {
        en = "Grave of the Last Duel"
        ru = "Могила последней дуэли"
    }
    {
        en = "The Fellblade Crypt"
        ru = "Крипта павшего клинка"
    }
    {
        en = "Chamber of the Unburned"
        ru = "Камера несожженного"
    }
    {
        en = "Rest of the Sable Fang"
        ru = "Покой саблезубого"
    }
    {
        en = "The Broken Shield Crypt"
        ru = "Крипта разбитого щита"
    }
    {
        en = "Vault of the Swordfather"
        ru = "Усыпальница отца мечей"
    }
    {
        en = "Hero's Hollow"
        ru = "Лощина героя"
    }
    {
        en = "Crypt of Red Valor"
        ru = "Крипта красной доблести"
    }
    {
        en = "Halls of Bitter Triumph"
        ru = "Залы горького триумфа"
    }
    {
        en = "Deepgrave"
        ru = "Глубокая могила"
    }
    {
        en = "The War-Sleepers"
        ru = "Колыбель войны"
    }
    {
        en = "The Vowkeeper's Vault"
        ru = "Усыпальница хранителя клятвы"
    }
    {
        en = "Bladewake Crypt"
        ru = "Крипта клинков"
    }
    {
        en = "The Thorn-Bound Grave"
        ru = "Скованная терниями могила"
    }
    {
        en = "Vault of the Silver Helm"
        ru = "Хранилище серебряного шлема"
    }
    {
        en = "Stone-Watch of the Dead"
        ru = "Каменная стража мертвых"
    }
    {
        en = "Rest of the Storm-Kin"
        ru = "Привал бурерожденных"
    }
    {
        en = "Crypt of the Drowned Banner"
        ru = "Крипта утонувшего знамени"
    }
    {
        en = "Deepwatch Hold"
        ru = "Усыпальница дозора глубин"
    }
    {
        en = "Grave of the Ice-Bitten"
        ru = "Могила ледяных клыков"
    }
    {
        en = "Wyrdsinger's Tomb"
        ru = "Гробница вещего скальда"
    }
    {
        en = "Crypt of the Raven-Haired"
        ru = "Крипта врановласых"
    }
    {
        en = "The Fireless Pyre"
        ru = "Угасший погребальный костёр"
    }
    {
        en = "Oathstone Chamber"
        ru = "Залы рунных камней"
    }
    {
        en = "Deathwake Hall"
        ru = "Зал смертного следа"
    }
    {
        en = "Vault of the Lost Reaver"
        ru = "Усыпальница забытого разорителя"
    }
    {
        en = "Ironrest Crypt"
        ru = "Железный покой"
    }
    {
        en = "The Bound Hall"
        ru = "Залы скованных"
    }
    {
        en = "Thane's Rest"
        ru = "Покой тэна"
    }
    {
        en = "Thane's Watch"
        ru = "Дозор тана"
    }
    {
        en = "The Wyrd-King's Fane"
        ru = "Святилище вещего владыки"
    }
    {
        en = "Hall of the Broken Line"
        ru = "Залы прерванного рода"
    }
    {
        en = "Fane of the Silent Crown"
        ru = "Святилище безмолвной короны"
    }
    {
        en = "The Dusk-Hallowed Hall"
        ru = "Сумеречные залы"
    }
    {
        en = "King's End Watch"
        ru = "Дозор королевского предела"
    }
    {
        en = "Thronewake"
        ru = "Опустевший трон"
    }
    {
        en = "Fane of the Flame-Entombed"
        ru = "Гробница поглощённого пламенем"
    }
    {
        en = "The Vault of Kingsunder"
        ru = "Усыпальница убийцы королей"
    }
    {
        en = "Fane of Wyrdstone and Ash"
        ru = "Святилище пепельного камня"
    }
    {
        en = "Hall of the Shattered Oath"
        ru = "Зал разбитой клятвы"
    }
    {
        en = "The Barrowhold"
        ru = "Курганная цитадель"
    }
    {
        en = "Crowngrave"
        ru = "Могильный венец"
    }
    {
        en = "The Last High Seat"
        ru = "Последний трон"
    }
    {
        en = "Fane of the Pale King"
        ru = "Святилище бледного короля"
    }
    {
        en = "Hall of the Gilded Bones"
        ru = "Зал позолоченных костей"
    }
    {
        en = "Rest of the Kingsblood"
        ru = "Покой королевской крови"
    }
    {
        en = "The Cold Throne"
        ru = "Хладный трон"
    }
    {
        en = "The Hollow Hall of Vengeance"
        ru = "Опустевшие залы возмездия"
    }
    {
        en = "Fane of the Silent Host"
        ru = "Святилище безмолвного воинства"
    }
    {
        en = "Gravekeep of the Godsworn"
        ru = "Гробница клятвы богов"
    }
    {
        en = "Frostwarden Hall"
        ru = "Залы хладного дозора"
    }
    {
        en = "Fane of the Iron Sleep"
        ru = "Святилище железного сна"
    }
    {
        en = "The Ancestor's Vigil"
        ru = "Стража предков"
    }
    {
        en = "The Everwake Fane"
        ru = "Святилище вечнободрствующих"
    }
    {
        en = "Fane of the Burnt Sigil"
        ru = "Святилище сожженной печати"
    }
    {
        en = "Dreadwake of the Firstborn"
        ru = "Погибель перворожденных"
    }
    {
        en = "Hall of the Deep Kings"
        ru = "Зал глубинных королей"
    }
    {
        en = "Fane of the Barrowlord"
        ru = "Святилище курганного владыки"
    }
    {
        en = "The Longrest Fane"
        ru = "Святилище вечного отдыха"
    }
    {
        en = "The Throne Hall"
        ru = "Тронный зал"
    }
    {
        en = "Just a hump of stone in the hills, overgrown and wind-worn. Still, the crows won't go near it."
        ru = "Обычная каменная вершина среди холмов, источённая ветром и покрытая травой. Но вороны почему-то избегают её."
    }
    {
        en = "Some old barrow cracked open by frost or fools. Smells of cold iron and old prayers."
        ru = "Старый курган, расколотый морозом или глупцами. Пахнет хладным железом и старыми молитвами."
    }
    {
        en = "They say it's just a family mound. But if so, it's a loud one."
        ru = "Говорят, это просто семейный курган. Вот только слишком уж в нём оживлённо..."
    }
    {
        en = "It looks like nothing but a lumpy hill until you see the stones laid in a circle beneath the moss."
        ru = "Сперва этот холм кажется вполне обычным, - пока вы не замечаете каменную кладку под мхом."
    }
    {
        en = "No one's tended the graves for generations, but there's fresh scratch marks on the stones."
        ru = "За этими могилами поколениями никто не ухаживал, но на надгробиях видны свежие царапины..."
    }
    {
        en = "One of the men saw smoke curling from the mound at dawn. There's no chimney under earth, is there?"
        ru = "Какой-то парень видел дымок, вьющийся из кургана на рассвете. Но под землей же нет печных труб, правда?"
    }
    {
        en = "That's where the cold seeps from, they say. Cold and something else."
        ru = "Говорят, оттуда исходит холод. Холод... и что-то ещё..."
    }
    {
        en = "Barbarians used to bury their kin up there. Now they don't even look that way."
        ru = "Варварский род когда-то хоронил там своих соплеменников. Теперь они опасаются даже взглянуть в эту сторону."
    }
    {
        en = "You'll find old coins and maybe a blade or two in the dirt. Just mind what you wake up reaching for them."
        ru = "Вы найдете старые монеты и, возможно, пару клинков в грязи. Но не забывайте о тех, кого вы разбудите, потянувшись за ними."
    }
    {
        en = "Go ahead and dig. Just don't expect to be the only one moving when the shovel hits stone."
        ru = "Просто начинай копать. Но не удивляйся, если не ты один начнешь шевелиться, когда лопата ударит о камень."
    }
    {
        en = "Locals say a hero sleeps there with his blade across his chest. Others say he's not sleeping anymore."
        ru = "Местные говорят, что там спит герой с мечом на груди. Другие говорят, что он больше не спит."
    }
    {
        en = "The place was sealed with a rune-stone none could read. Now the door's open, and something watches from within."
        ru = "Место было запечатано руническим камнем, который никто не мог прочесть. Теперь дверь открыта, и что-то наблюдает изнутри."
    }
    {
        en = "It's not just bones in that crypt. It's names, titles, honors long turned sour."
        ru = "В той крипте не просто кости. Там имена, титулы, почести, давно ставшие горькими."
    }
    {
        en = "Used to be folks came from leagues around to pay respects. Now even the crows keep their distance."
        ru = "Раньше люди приходили сюда издалека, дабы выразить своё почтение. Теперь даже вороны держатся подальше."
    }
    {
        en = "There's a name above the lintel, worn smooth by time. Might be best it stayed unread."
        ru = "Над входом вырезано имя, стёртое временем. Возможно, будет даже лучше, если оно останется непрочитанным."
    }
    {
        en = "That crypt wasn't just built. It was sealed, like someone wanted what's inside to stay there for good."
        ru = "Эта крипта была не просто построена. Она была запечатана, словно кто-то хотел, чтобы то, что находится внутри, осталось там навсегда."
    }
    {
        en = "The grave goods were stolen long ago. Or so the last band of thieves said before they disappeared."
        ru = "Посмертные дары уже давно украдены. Во всяком случае, так говорила последняя шайка грабителей - перед тем, как бесследно исчезнуть."
    }
    {
        en = "The warriors buried there followed their chieftain even into death. Trouble is, they still do."
        ru = "Воины, похороненные там, последовали за своим вождем даже в смерть. Беда в том, что они всё идут за ним."
    }
    {
        en = "You can still see runes on the walls if you bring a torch. Just don't read them aloud."
        ru = "Вы всё ещё можете увидеть руны на стенах, если принесёте факел. Только не читайте их вслух."
    }
    {
        en = "Steel echoes down there, like someone's still practicing with a blade he should've laid down centuries ago."
        ru = "Внизу раздается эхо стали, словно кто-то всё ещё тренируется с мечом, который должен был положить столетия назад."
    }
    {
        en = "Built into the mountain itself. Bigger than a lord's hall. But no fires burn within. Just echoes."
        ru = "Залы высечены прямо в горе, большие, словно замок благородного дома. Но внутри не горят огни. Лишь эхо."
    }
    {
        en = "That place was meant to last till the end of the world. Might be the dead inside think it already ended."
        ru = "Это место должно было встретить конец света. Быть может, мертвецы внутри думают, что он уже наступил."
    }
    {
        en = "They say kings lie there with their tribes. All of them with eyes that never close."
        ru = "Говорят, там лежат короли со своими племенами. И их глаза всё ещё открыты."
    }
    {
        en = "The walls are carved with stories in stone. Kings, battles, fires. But the last story never ends."
        ru = "Стены украшены каменными барельефами. Короли, битвы, пожары. Но последняя история ещё не закончена."
    }
    {
        en = "No one builds like that anymore. Maybe no one should."
        ru = "Сейчас так никто не строит. Возможно, у этого есть веские причины."
    }
    {
        en = "The dead there weren't buried to rest. They were buried to wait."
        ru = "Мертвые были здесь похоронены не ради покоя. Они ждут..."
    }
    {
        en = "You hear music sometimes. Horns and drums, like a feast starting. There's no feast."
        ru = "Иногда изнутри слышна музыка. Рога и барабаны, будто в начале пира. Но пир ещё не начался..."
    }
    {
        en = "Even the air inside that mountain feels heavy, like the mountain's trying to keep its secrets."
        ru = "Даже воздух внутри этой горы кажется тяжёлым, словно гора пытается сохранить свои секреты."
    }
    {
        en = "A chieftain sleeps there with his entire warband around him. Or maybe they just pretend to sleep."
        ru = "Там спит вождь со всей своей дружиной. Но быть может, они лишь притворяются спящими..."
    }
    {
        en = "The bones are dressed in gold and furs, same as in life. And they guard it with the same hands, too."
        ru = "Кости одеты в золото и меха, как при жизни. И они охраняют их теми же руками."
    }
    // FILE: mod_reforged/hooks/contracts/contract.nut
    {
        en = "Negotiation"
        ru = "Переговоры"
    }
    {
        // local characterString = ::MSU.isNull(this.getCharacter()) ? "someone" : format("[%s|Tooltip+%s]", this.getCharacter().getName(), ::Reforged.Mod.Tooltips.parseTooltip([{id = 1, type = "title", text = this.getCharacter().getName()}]));
        en = "someone"
        ru = "кто-то"
    }
    // en = "[<this.getCharacter().getName()>|Tooltip+<::Reforged.Mod.Tooltips.parseTooltip([{id=1, type=title, text=this.getCharacter().getName()}])>]"
    {
        en = " somewhere"
        ru = " где-то"
    }
    // en = " in <::Reforged.NestedTooltips.getNestedWorldEntityName(this.getHome())>"
    // en = " of <::Reforged.NestedTooltips.getNestedFactionName(faction)>"
    {  // noqa: unmatched
        // return ::Reforged.Mod.Tooltips.parseString(format("Offered by %s%s%s", characterString, factionString, homeString));
        mode = "pattern"
        en = "Offered by <c:tag>"
        ru = "Заказчик: <c>"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "Offered by <c:tag> in <h:tag>"
        ru = "Заказчик: <c>, <h>"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "Offered by <c:tag> somewhere"
        ru = "Заказчик: <c>"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "Offered by <c:tag> of <f:tag>"
        ru = "Заказчик: <c>, <f>"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "Offered by <c:tag> of <f:tag> in <h:tag>"
        ru = "Заказчик: <c>, <f>, <h>"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "Offered by <c:tag> of <f:tag> somewhere"
        ru = "Заказчик: <c>, <f>"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "Offered by someone"
        ru = "Заказчик: неизвестный"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "Offered by someone of <f:tag>"
        ru = "Заказчик: неизвестный, <f>"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "Offered by someone of <f:tag> in <h:tag>"
        ru = "Заказчик: неизвестный, <f>, <h>"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "Offered by someone of <f:tag> somewhere"
        ru = "Заказчик: неизвестный, <f>"
    }
    // en = "Offered by <characterString><factionString><homeString>"
    {
        en = " then "
        ru = " затем "
    }
    {
        // ret += i == 0 ? "Around " : "around ";
        en = "Around "
        ru = "Неподалёку "
    }
    {
        // ret += i == 0 ? "Around " : "around ";
        en = "around "
        ru = "неподалёку "
    }
    {
        // ret += i == 0 ? "Around the " : "around the ";
        en = "Around the "
        ru = "Неподалёку от "
    }
    {
        // ret += i == 0 ? "Around the " : "around the ";
        en = "around the "
        ru = "неподалёку от "
    }
    {  // noqa: unmatched
        // ret += ::Const.Strings.TerrainShort[destRegion.Type] + " region of " + destRegion.Name;
        mode = "pattern"
        en = "Around the <t:str> region of <r:str>"
        ru = "Поблизости: край '<r>' <t:t?>"
    }
    // en = "<::Const.Strings.TerrainShort[destRegion.Type]> region of <destRegion.Name>"
    {  // noqa: unmatched
        // ret += format("%s about %s %s of ",
        //     destRegion != null ? "" : ::Reforged.NestedTooltips.getNestedWorldEntityName(d),
        //     ::Reforged.Text.getDaysAndHalf(this.RF_getDaysRequiredToTravel(this.RF_getTile(origin), this.RF_getTile(d)) * ::World.getTime().SecondsPerDay),
        //     ::Const.Strings.Direction8[this.RF_getTile(origin).getDirection8To(this.RF_getTile(d))]);
        mode = "pattern"
        en = "Around the <t:str> region of <r:str> about <d:str> <dir:word> of here"
        ru = "Поблизости: край '<r>' <t:t?>, примерно <d:t> пути к <dir:t?> отсюда"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "Around the <t:str> region of <r:str> about <d:str> <dir:word> of <h:tag>"
        ru = "Поблизости: край '<r>' <t:t?>, примерно <d:t> пути к <dir:t?> от <h>"
    }
    // en = " about <::Reforged.Text.getDaysAndHalf(this.RF_getDaysRequiredToTravel(this.RF_getTile(origin), this.RF_getTile(d))*::World.getTime().SecondsPerDay)> <::Const.Strings.Direction8[this.RF_getTile(origin).getDirection8To(this.RF_getTile(d))]> of "
    {  // noqa: unmatched
        // ret += format("%s about %s %s of ",
        //     destRegion != null ? "" : ::Reforged.NestedTooltips.getNestedWorldEntityName(d),
        //     ::Reforged.Text.getDaysAndHalf(this.RF_getDaysRequiredToTravel(this.RF_getTile(origin), this.RF_getTile(d)) * ::World.getTime().SecondsPerDay),
        //     ::Const.Strings.Direction8[this.RF_getTile(origin).getDirection8To(this.RF_getTile(d))]);
        en = "Around here"
        ru = "Неподалёку отсюда"
    }
    {  // noqa: unmatched
        en = "around there"
        ru = "неподалёку оттуда"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "Around <a:tag>"
        ru = "Поблизости: <a>"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "<a:tag> about <d:str> <dir:word> of here"
        ru = "<a>, примерно <d:t> пути к <dir:t?> отсюда"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "<a:tag> about <d:str> <dir:word> of there"
        ru = "<a>, примерно <d:t> пути к <dir:t?> оттуда"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "<a:tag> about <d:str> <dir:word> of <h:tag>"
        ru = "<a>, примерно <d:t> пути к <dir:t?> от <h>"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "<a:str> then <b:str>"
        ru = "<a:t>, затем <b:t>"
    }
    // en = "<::Reforged.NestedTooltips.getNestedWorldEntityName(d)> about <::Reforged.Text.getDaysAndHalf(this.RF_getDaysRequiredToTravel(this.RF_getTile(origin), this.RF_getTile(d))*::World.getTime().SecondsPerDay)> <::Const.Strings.Direction8[this.RF_getTile(origin).getDirection8To(this.RF_getTile(d))]> of "
    {
        en = "there"
        ru = "там"
    }
    {  // noqa: unmatched
        // ret += ::Const.Strings.TerrainShort[originRegion.Type] + " region of " + originRegion.Name;
        mode = "pattern"
        en = "Around Around the <t:str> region of <r:str>"
        ru = "Поблизости: край '<r>' <t:t?>"
    }
    // en = "<::Const.Strings.TerrainShort[originRegion.Type]> region of <originRegion.Name>"
    {
        // ret += ::MSU.isEqual(::World.State.getCurrentTown(), origin) ? "here" : ::Reforged.NestedTooltips.getNestedWorldEntityName(origin);
        en = "here"
        ru = "отсюда"
    }
    {  // noqa: unmatched
        // ret += format(" about %s %s of ", ::Reforged.Text.getDaysAndHalf(this.RF_getDaysRequiredToTravel(this.RF_getTile(origin), this.getHome().getTile()) * ::World.getTime().SecondsPerDay), ::Const.Strings.Direction8[this.getHome().getTile().getDirection8To(this.RF_getTile(origin))]);
        mode = "pattern"
        en = "Around here about <d:str> <dir:word> of <h:tag>"
        ru = "Неподалёку отсюда, примерно <d:t> пути к <dir:t?> от <h>"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "Around <a:tag> about <d:str> <dir:word> of here"
        ru = "Поблизости: <a>, примерно <d:t> пути к <dir:t?> отсюда"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "Around <a:tag> about <d:str> <dir:word> of <h:tag>"
        ru = "Поблизости: <a>, примерно <d:t> пути к <dir:t?> от <h>"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "<a:tag> about <d:str> <dir:word> of here about <d2:str> <dir2:word> of <h:tag>"
        ru = "<a>, примерно <d:t> пути к <dir:t?> отсюда, примерно <d2:t> пути к <dir2:t?> от <h>"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "<a:tag> about <d:str> <dir:word> of <b:tag> about <d2:str> <dir2:word> of here"
        ru = "<a>, примерно <d:t> пути к <dir:t?> от <b>, примерно <d2:t> пути к <dir2:t?> отсюда"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "<a:tag> about <d:str> <dir:word> of <b:tag> about <d2:str> <dir2:word> of <h:tag>"
        ru = "<a>, примерно <d:t> пути к <dir:t?> от <b>, примерно <d2:t> пути к <dir2:t?> от <h>"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "Around Around the <t:str> region of <r:str> about <d:str> <dir:word> of here"
        ru = "Поблизости: край '<r>' <t:t?>, примерно <d:t> пути к <dir:t?> отсюда"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "Around Around the <t:str> region of <r:str> about <d:str> <dir:word> of <h:tag>"
        ru = "Поблизости: край '<r>' <t:t?>, примерно <d:t> пути к <dir:t?> от <h>"
    }
    // en = " about <::Reforged.Text.getDaysAndHalf(this.RF_getDaysRequiredToTravel(this.RF_getTile(origin), this.getHome().getTile())*::World.getTime().SecondsPerDay)> <::Const.Strings.Direction8[this.getHome().getTile().getDirection8To(this.RF_getTile(origin))]> of "
    {
        // text = daysRemaining < 0 ? "Is likely no longer available" : "Will be available for " + ::Reforged.Text.getDaysRemainingText(daysRemaining)
        en = "Is likely no longer available"
        ru = "Вероятно, больше не доступен"
    }
    {
        // text = daysRemaining < 0 ? "Is likely no longer available" : "Will be available for " + ::Reforged.Text.getDaysRemainingText(daysRemaining)
        mode = "pattern"
        en = "Will be available for <d:str>"
        ru = "Будет доступен ещё <d:t>"
    }
    // en = "<::String.replace(this.getUIDifficultySmall(), difficulty, rf_difficulty)>_tooltip.png"
    {
        // strs.push(advance + " crowns in advance");
        plural = "a"
        en = "<a:int> crowns in advance"
        n1 = "<a> крона авансом"
        n2 = "<a> кроны авансом"
        n5 = "<a> крон авансом"
    }
    {  // noqa: unmatched
        plural = "a"
        en = "<a:int> crowns in advance and <c:int> on completion"
        n1 = "<a> крона авансом и <c> по завершении"
        n2 = "<a> кроны авансом и <c> по завершении"
        n5 = "<a> крон авансом и <c> по завершении"
    }
    {  // noqa: unmatched
        plural = "a"
        en = "<a:int> crowns in advance and <h:int> per head"
        n1 = "<a> крона авансом и <h> за голову"
        n2 = "<a> кроны авансом и <h> за голову"
        n5 = "<a> крон авансом и <h> за голову"
    }
    {  // noqa: unmatched
        plural = "a"
        en = "<a:int> crowns in advance, <c:int> on completion and <h:int> per head"
        n1 = "<a> крона авансом, <c> по завершении и <h> за голову"
        n2 = "<a> кроны авансом, <c> по завершении и <h> за голову"
        n5 = "<a> крон авансом, <c> по завершении и <h> за голову"
    }
    {
        // strs.push(completion + " crowns on completion");
        plural = "c"
        en = "<c:int> crowns on completion"
        n1 = "<c> крона по завершении"
        n2 = "<c> кроны по завершении"
        n5 = "<c> крон по завершении"
    }
    {  // noqa: unmatched
        plural = "c"
        en = "<c:int> crowns on completion and <h:int> per head"
        n1 = "<c> крона по завершении и <h> за голову"
        n2 = "<c> кроны по завершении и <h> за голову"
        n5 = "<c> крон по завершении и <h> за голову"
    }
    {
        // strs.push(perCount + " crowns per head");
        plural = "h"
        en = "<h:int> crowns per head"
        n1 = "<h> крона за голову"
        n2 = "<h> кроны за голову"
        n5 = "<h> крон за голову"
    }
    {
        // local str = format("%s %s", this.isNegotiated() ? "You negotiated this contract for" : "Offering", strs[0]);
        mode = "pattern"
        en = "You negotiated this contract for <p:str>"
        ru = "Вы договорились об этом контракте за <p:t>"
    }
    {
        // local str = format("%s %s", this.isNegotiated() ? "You negotiated this contract for" : "Offering", strs[0]);
        mode = "pattern"
        en = "Offering <p:str>"
        ru = "Предлагают <p:t>"
    }
    {
        en = "crowns "
        ru = "крон "
    }
    // en = "contentType:settlement-status-effect"
    // en = "WorldEntity+<this.m.Destination.getID()>"
    // en = "EventActor+<v.getID()>"
    // en = "Faction+<f.getID()>"
    // en = "EventActor+<this.m.EmployerID>"
    // en = "Faction+<::World.FactionManager.getFaction(this.getFaction()).getID()>"
    // FILE: mod_reforged/hooks/contracts/contracts/decisive_battle_contract.nut
    {
        // format("Against %s about %s %s of %s",
        //  ::Reforged.NestedTooltips.getNestedFactionName(::World.FactionManager.getFaction(this.m.Flags.get("EnemyNobleHouse"))),
        //  ::Reforged.Text.getDaysAndHalf(this.RF_getDaysRequiredToTravel(this.RF_getTile(this.getHome()), this.m.WarcampTile) * ::World.getTime().SecondsPerDay),
        //  ::Const.Strings.Direction8[this.getHome().getTile().getDirection8To(this.m.WarcampTile)],
        //  ::MSU.isEqual(::World.State.getCurrentTown(), this.getHome()) ? "here" : ::Reforged.NestedTooltips.getNestedWorldEntityName(this.getHome())
        // )
        mode = "pattern"
        en = "Against <f:tag> about <d:str> <dir:word> of here"
        ru = "Против: <f>, примерно <d:t> пути к <dir:t?> отсюда"
    }
    {
        // format("Against %s about %s %s of %s",
        //  ::Reforged.NestedTooltips.getNestedFactionName(::World.FactionManager.getFaction(this.m.Flags.get("EnemyNobleHouse"))),
        //  ::Reforged.Text.getDaysAndHalf(this.RF_getDaysRequiredToTravel(this.RF_getTile(this.getHome()), this.m.WarcampTile) * ::World.getTime().SecondsPerDay),
        //  ::Const.Strings.Direction8[this.getHome().getTile().getDirection8To(this.m.WarcampTile)],
        //  ::MSU.isEqual(::World.State.getCurrentTown(), this.getHome()) ? "here" : ::Reforged.NestedTooltips.getNestedWorldEntityName(this.getHome())
        // )
        mode = "pattern"
        en = "Against <f:tag> about <d:str> <dir:word> of <h:tag>"
        ru = "Против: <f>, примерно <d:t> пути к <dir:t?> от <h>"
    }
    // FILE: mod_reforged/hooks/contracts/contracts/deliver_item_contract.nut
    // en = "To <__original()>"
    // FILE: mod_reforged/hooks/contracts/contracts/discover_location_contract.nut
    {  // noqa: unmatched
        // format("%s %s %s of %s around the region of %s",
        //  this.m.Location.getName(),
        //  ::Const.Strings.Distance[::Math.min(::Const.Strings.Distance.len() - 1, distance / 30.0 * (::Const.Strings.Distance.len() - 1))], // same equation as in the vanilla contract
        //  ::Const.Strings.Direction8[this.getHome().getTile().getDirection8To(this.m.Location.getTile())],
        //  ::MSU.isEqual(::World.State.getCurrentTown(), this.getHome()) ? "here" : ::Reforged.NestedTooltips.getNestedWorldEntityName(this.getHome()),
        //  this.m.Flags.get("Region")
        // )
        mode = "pattern"
        en = "<loc:str> <dir:word> of here around the region of <r:str>"
        ru = "<loc> к <dir:t?> отсюда, край '<r>'"
    }
    // en = "<this.m.Location.getName()> <::Const.Strings.Distance[::Math.min(::Const.Strings.Distance.len()-1, distance/30.0*::Const.Strings.Distance.len()-1)]> <::Const.Strings.Direction8[this.getHome().getTile().getDirection8To(this.m.Location.getTile())]> of here around the region of <this.m.Flags.get(Region)>"
    {  // noqa: unmatched
        // format("%s %s %s of %s around the region of %s",
        //  this.m.Location.getName(),
        //  ::Const.Strings.Distance[::Math.min(::Const.Strings.Distance.len() - 1, distance / 30.0 * (::Const.Strings.Distance.len() - 1))], // same equation as in the vanilla contract
        //  ::Const.Strings.Direction8[this.getHome().getTile().getDirection8To(this.m.Location.getTile())],
        //  ::MSU.isEqual(::World.State.getCurrentTown(), this.getHome()) ? "here" : ::Reforged.NestedTooltips.getNestedWorldEntityName(this.getHome()),
        //  this.m.Flags.get("Region")
        // )
        mode = "pattern"
        en = "<loc:str> <dir:word> of <h:tag> around the region of <r:str>"
        ru = "<loc> к <dir:t?> от <h>, край '<r>'"
    }
    // en = "<this.m.Location.getName()> <::Const.Strings.Distance[::Math.min(::Const.Strings.Distance.len()-1, distance/30.0*::Const.Strings.Distance.len()-1)]> <::Const.Strings.Direction8[this.getHome().getTile().getDirection8To(this.m.Location.getTile())]> of <::Reforged.NestedTooltips.getNestedWorldEntityName(this.getHome())> around the region of <this.m.Flags.get(Region)>"
    // FILE: mod_reforged/hooks/contracts/contracts/privateering_contract.nut
    {
        // return ::Reforged.Mod.Tooltips.parseString(format("Against %s", ::Reforged.NestedTooltips.getNestedFactionName(::World.FactionManager.getFaction(this.m.Flags.get("FeudingHouseID")))));
        mode = "pattern"
        en = "Against <link:tag>"
        ru = "Против <link>"
    }
    // FILE: mod_reforged/hooks/contracts/contracts/raid_caravan_contract.nut
    {  // noqa: unmatched
        // format("Of %s that is going from %s about %s %s of %s to %s about %s %s from there",
        //  ::Reforged.NestedTooltips.getNestedFactionName(::World.FactionManager.getFaction(this.m.Flags.get("EnemyNobleHouse"))),
        //  ::Reforged.NestedTooltips.getNestedWorldEntityName(interceptStart),
        //  ::Reforged.Text.getDaysAndHalf(this.RF_getDaysRequiredToTravel(this.getHome().getTile(), interceptStart.getTile()) * ::World.getTime().SecondsPerDay),
        //  ::Const.Strings.Direction8[this.getHome().getTile().getDirection8To(interceptStart.getTile())],
        //  ::MSU.isEqual(::World.State.getCurrentTown(), this.getHome()) ? "here" : ::Reforged.NestedTooltips.getNestedWorldEntityName(this.getHome()),
        //  ::Reforged.NestedTooltips.getNestedWorldEntityName(interceptDest),
        //  ::Reforged.Text.getDaysAndHalf(this.RF_getDaysRequiredToTravel(interceptStart.getTile(), interceptDest.getTile()) * ::World.getTime().SecondsPerDay),
        //  ::Const.Strings.Direction8[interceptStart.getTile().getDirection8To(interceptDest.getTile())]
        // )
        mode = "pattern"
        en = "Of <f:tag> that is going from <a:tag> about <d:str> <dir:word> of here to <b:tag> about <d2:str> <dir2:word> from there"
        ru = "Караван (<f>) идёт из <a>, примерно <d:t> пути к <dir:t?> отсюда, в <b>, примерно <d2:t> пути к <dir2:t?> оттуда"
    }
    // en = "Of <::Reforged.NestedTooltips.getNestedFactionName(::World.FactionManager.getFaction(this.m.Flags.get(EnemyNobleHouse)))> that is going from <::Reforged.NestedTooltips.getNestedWorldEntityName(interceptStart)> about <::Reforged.Text.getDaysAndHalf(this.RF_getDaysRequiredToTravel(this.getHome().getTile(), interceptStart.getTile())*::World.getTime().SecondsPerDay)> <::Const.Strings.Direction8[this.getHome().getTile().getDirection8To(interceptStart.getTile())]> of here to <::Reforged.NestedTooltips.getNestedWorldEntityName(interceptDest)> about <::Reforged.Text.getDaysAndHalf(this.RF_getDaysRequiredToTravel(interceptStart.getTile(), interceptDest.getTile())*::World.getTime().SecondsPerDay)> <::Const.Strings.Direction8[interceptStart.getTile().getDirection8To(interceptDest.getTile())]> from there"
    {  // noqa: unmatched
        // format("Of %s that is going from %s about %s %s of %s to %s about %s %s from there",
        //  ::Reforged.NestedTooltips.getNestedFactionName(::World.FactionManager.getFaction(this.m.Flags.get("EnemyNobleHouse"))),
        //  ::Reforged.NestedTooltips.getNestedWorldEntityName(interceptStart),
        //  ::Reforged.Text.getDaysAndHalf(this.RF_getDaysRequiredToTravel(this.getHome().getTile(), interceptStart.getTile()) * ::World.getTime().SecondsPerDay),
        //  ::Const.Strings.Direction8[this.getHome().getTile().getDirection8To(interceptStart.getTile())],
        //  ::MSU.isEqual(::World.State.getCurrentTown(), this.getHome()) ? "here" : ::Reforged.NestedTooltips.getNestedWorldEntityName(this.getHome()),
        //  ::Reforged.NestedTooltips.getNestedWorldEntityName(interceptDest),
        //  ::Reforged.Text.getDaysAndHalf(this.RF_getDaysRequiredToTravel(interceptStart.getTile(), interceptDest.getTile()) * ::World.getTime().SecondsPerDay),
        //  ::Const.Strings.Direction8[interceptStart.getTile().getDirection8To(interceptDest.getTile())]
        // )
        mode = "pattern"
        en = "Of <f:tag> that is going from <a:tag> about <d:str> <dir:word> of <h:tag> to <b:tag> about <d2:str> <dir2:word> from there"
        ru = "Караван (<f>) идёт из <a>, примерно <d:t> пути к <dir:t?> от <h>, в <b>, примерно <d2:t> пути к <dir2:t?> оттуда"
    }
    // en = "Of <::Reforged.NestedTooltips.getNestedFactionName(::World.FactionManager.getFaction(this.m.Flags.get(EnemyNobleHouse)))> that is going from <::Reforged.NestedTooltips.getNestedWorldEntityName(interceptStart)> about <::Reforged.Text.getDaysAndHalf(this.RF_getDaysRequiredToTravel(this.getHome().getTile(), interceptStart.getTile())*::World.getTime().SecondsPerDay)> <::Const.Strings.Direction8[this.getHome().getTile().getDirection8To(interceptStart.getTile())]> of <::Reforged.NestedTooltips.getNestedWorldEntityName(this.getHome())> to <::Reforged.NestedTooltips.getNestedWorldEntityName(interceptDest)> about <::Reforged.Text.getDaysAndHalf(this.RF_getDaysRequiredToTravel(interceptStart.getTile(), interceptDest.getTile())*::World.getTime().SecondsPerDay)> <::Const.Strings.Direction8[interceptStart.getTile().getDirection8To(interceptDest.getTile())]> from there"
    // FILE: mod_reforged/hooks/contracts/contracts/raze_attached_location_contract.nut
    {  // noqa: unmatched
        // format("%s near %s about %s %s of %s",
        //  ::Reforged.NestedTooltips.getNestedWorldEntityName(this.m.Destination),
        //  ::Reforged.NestedTooltips.getNestedWorldEntityName(this.m.Settlement),
        //  ::Reforged.Text.getDaysAndHalf(this.RF_getDaysRequiredToTravel(this.getHome().getTile(), this.m.Settlement.getTile()) * ::World.getTime().SecondsPerDay),
        //  ::Const.Strings.Direction8[this.getHome().getTile().getDirection8To(this.m.Destination.getTile())],
        //  ::MSU.isEqual(::World.State.getCurrentTown(), this.getHome()) ? "here" : ::Reforged.NestedTooltips.getNestedWorldEntityName(this.getHome())
        // )
        mode = "pattern"
        en = "<a:tag> near <s:tag> about <d:str> <dir:word> of here"
        ru = "<a>, рядом с <s>, примерно <d:t> пути к <dir:t?> отсюда"
    }
    // en = "<::Reforged.NestedTooltips.getNestedWorldEntityName(this.m.Destination)> near <::Reforged.NestedTooltips.getNestedWorldEntityName(this.m.Settlement)> about <::Reforged.Text.getDaysAndHalf(this.RF_getDaysRequiredToTravel(this.getHome().getTile(), this.m.Settlement.getTile())*::World.getTime().SecondsPerDay)> <::Const.Strings.Direction8[this.getHome().getTile().getDirection8To(this.m.Destination.getTile())]> of here"
    {  // noqa: unmatched
        // format("%s near %s about %s %s of %s",
        //  ::Reforged.NestedTooltips.getNestedWorldEntityName(this.m.Destination),
        //  ::Reforged.NestedTooltips.getNestedWorldEntityName(this.m.Settlement),
        //  ::Reforged.Text.getDaysAndHalf(this.RF_getDaysRequiredToTravel(this.getHome().getTile(), this.m.Settlement.getTile()) * ::World.getTime().SecondsPerDay),
        //  ::Const.Strings.Direction8[this.getHome().getTile().getDirection8To(this.m.Destination.getTile())],
        //  ::MSU.isEqual(::World.State.getCurrentTown(), this.getHome()) ? "here" : ::Reforged.NestedTooltips.getNestedWorldEntityName(this.getHome())
        // )
        mode = "pattern"
        en = "<a:tag> near <s:tag> about <d:str> <dir:word> of <h:tag>"
        ru = "<a>, рядом с <s>, примерно <d:t> пути к <dir:t?> от <h>"
    }
    // en = "<::Reforged.NestedTooltips.getNestedWorldEntityName(this.m.Destination)> near <::Reforged.NestedTooltips.getNestedWorldEntityName(this.m.Settlement)> about <::Reforged.Text.getDaysAndHalf(this.RF_getDaysRequiredToTravel(this.getHome().getTile(), this.m.Settlement.getTile())*::World.getTime().SecondsPerDay)> <::Const.Strings.Direction8[this.getHome().getTile().getDirection8To(this.m.Destination.getTile())]> of <::Reforged.NestedTooltips.getNestedWorldEntityName(this.getHome())>"
    // FILE: mod_reforged/hooks/contracts/contracts/restore_location_contract.nut
    {  // noqa: unmatched
        // format("Ruined [%s|WorldEntity+%i] %s",
        //  this.m.Location.getRealName(),
        //  this.m.Location.getID(),
        //  ::MSU.isEqual(::World.State.getCurrentTown(), this.getHome()) ? "nearby" : "near " + ::Reforged.NestedTooltips.getNestedWorldEntityName(this.getHome())
        // )
        mode = "pattern"
        en = "Ruined <a:tag> nearby"
        ru = "Неподалёку: разрушено, <a>"
    }
    // en = "Ruined [<this.m.Location.getRealName()>|WorldEntity+<this.m.Location.getID()>] nearby"
    {  // noqa: unmatched
        // format("Ruined [%s|WorldEntity+%i] %s",
        //  this.m.Location.getRealName(),
        //  this.m.Location.getID(),
        //  ::MSU.isEqual(::World.State.getCurrentTown(), this.getHome()) ? "nearby" : "near " + ::Reforged.NestedTooltips.getNestedWorldEntityName(this.getHome())
        // )
        mode = "pattern"
        en = "Ruined <a:tag> near <h:tag>"
        ru = "Разрушено: <a>, рядом с <h>"
    }
    // en = "Ruined [<this.m.Location.getRealName()>|WorldEntity+<this.m.Location.getID()>] near <::Reforged.NestedTooltips.getNestedWorldEntityName(this.getHome())>"
    // FILE: mod_reforged/hooks/contracts/contracts/return_item_contract.nut
    {
        en = "Return Stolen Item"
        ru = "Вернуть украденный предмет"
    }
    {
        en = "We're paid %reward_completion% to return it, and that's what we'll do."
        ru = "Нам платят %reward_completion% за возвращение артефакта, так что мы выполним обещанное."
    }
    {
        // return ::Reforged.Mod.Tooltips.parseString(format("Follow the thieves\' tracks around %s", ::MSU.isEqual(::World.State.getCurrentTown(), this.getHome()) ? "here" : ::Reforged.NestedTooltips.getNestedWorldEntityName(this.getHome())));
        en = "Follow the thieves' tracks around here"
        ru = "Выследить воров неподалёку от поселения отсюда"
    }
    {
        // return ::Reforged.Mod.Tooltips.parseString(format("Follow the thieves\' tracks around %s", ::MSU.isEqual(::World.State.getCurrentTown(), this.getHome()) ? "here" : ::Reforged.NestedTooltips.getNestedWorldEntityName(this.getHome())));
        mode = "pattern"
        en = "Follow the thieves' tracks around <link:tag>"
        ru = "Выследить воров неподалёку от поселения <link>"
    }
    // FILE: mod_reforged/hooks/contracts/contracts/siege_fortification_contract.nut
    {  // noqa: unmatched
        // format("Against %s at %s about %s %s of %s",
        //  ::Reforged.NestedTooltips.getNestedFactionName(::World.FactionManager.getFaction(this.m.Flags.get("RivalHouseID"))),
        //  ::Reforged.NestedTooltips.getNestedWorldEntityName(this.getOrigin()),
        //  ::Reforged.Text.getDaysAndHalf(this.RF_getDaysRequiredToTravel(this.getHome().getTile(), this.getOrigin().getTile()) * ::World.getTime().SecondsPerDay),
        //  ::Const.Strings.Direction8[this.getHome().getTile().getDirection8To(this.getOrigin().getTile())],
        //  ::MSU.isEqual(::World.State.getCurrentTown(), this.getHome()) ? "here" : ::Reforged.NestedTooltips.getNestedWorldEntityName(this.getHome())
        // )
        mode = "pattern"
        en = "Against <f:tag> at <a:tag> about <d:str> <dir:word> of here"
        ru = "Против: <f>. Место: <a>, примерно <d:t> пути к <dir:t?> отсюда"
    }
    // en = "Against <::Reforged.NestedTooltips.getNestedFactionName(::World.FactionManager.getFaction(this.m.Flags.get(RivalHouseID)))> at <::Reforged.NestedTooltips.getNestedWorldEntityName(this.getOrigin())> about <::Reforged.Text.getDaysAndHalf(this.RF_getDaysRequiredToTravel(this.getHome().getTile(), this.getOrigin().getTile())*::World.getTime().SecondsPerDay)> <::Const.Strings.Direction8[this.getHome().getTile().getDirection8To(this.getOrigin().getTile())]> of here"
    {  // noqa: unmatched
        // format("Against %s at %s about %s %s of %s",
        //  ::Reforged.NestedTooltips.getNestedFactionName(::World.FactionManager.getFaction(this.m.Flags.get("RivalHouseID"))),
        //  ::Reforged.NestedTooltips.getNestedWorldEntityName(this.getOrigin()),
        //  ::Reforged.Text.getDaysAndHalf(this.RF_getDaysRequiredToTravel(this.getHome().getTile(), this.getOrigin().getTile()) * ::World.getTime().SecondsPerDay),
        //  ::Const.Strings.Direction8[this.getHome().getTile().getDirection8To(this.getOrigin().getTile())],
        //  ::MSU.isEqual(::World.State.getCurrentTown(), this.getHome()) ? "here" : ::Reforged.NestedTooltips.getNestedWorldEntityName(this.getHome())
        // )
        mode = "pattern"
        en = "Against <f:tag> at <a:tag> about <d:str> <dir:word> of <h:tag>"
        ru = "Против: <f>. Место: <a>, примерно <d:t> пути к <dir:t?> от <h>"
    }
    // en = "Against <::Reforged.NestedTooltips.getNestedFactionName(::World.FactionManager.getFaction(this.m.Flags.get(RivalHouseID)))> at <::Reforged.NestedTooltips.getNestedWorldEntityName(this.getOrigin())> about <::Reforged.Text.getDaysAndHalf(this.RF_getDaysRequiredToTravel(this.getHome().getTile(), this.getOrigin().getTile())*::World.getTime().SecondsPerDay)> <::Const.Strings.Direction8[this.getHome().getTile().getDirection8To(this.getOrigin().getTile())]> of <::Reforged.NestedTooltips.getNestedWorldEntityName(this.getHome())>"
    // FILE: mod_reforged/hooks/crafting/blueprints/acid_flask_blueprint.nut
    // en = "<__original()> (x2)"
    // FILE: mod_reforged/hooks/entity/tactical/actor.nut
    {
        en = " [again|Concept.Wait] "
        ru = " [снова|Concept.Wait] "
    }
    // FILE: mod_reforged/hooks/entity/tactical/enemies/kraken.nut
    {
        en = "Beast of Beasts"
        ru = "Кракен"
    }
    // FILE: mod_reforged/hooks/entity/tactical/humans/militia_guest.nut
    {
        en = "the Militiaman"
        ru = "Ополченец"
    }
    // FILE: mod_reforged/hooks/entity/tactical/player.nut
    // en = "Stamina"
    // en = "get<_attributeName>Max"
    // en = "get<_attributeName>"
    // FILE: mod_reforged/hooks/entity/world/entity_manager.nut
    // en = "randomname"
    // en = "randomnoble"
    // FILE: mod_reforged/hooks/entity/world/location.nut
    {
        en = "No garrison"
        ru = "Гарнизона нет"
    }
    {
        en = "This location has fortifications"
        ru = "Эта локация укреплена"
    }
    {
        // text = garrisonScore >= 100.0 ? "Scouted" : (isCampingNearby ? "Scouting" : "Camp nearby to scout the garrison")
        en = "Scouted"
        ru = "Разведано"
    }
    {
        // text = garrisonScore >= 100.0 ? "Scouted" : (isCampingNearby ? "Scouting" : "Camp nearby to scout the garrison")
        en = "Scouting"
        ru = "Идёт разведка"
    }
    {
        // text = garrisonScore >= 100.0 ? "Scouted" : (isCampingNearby ? "Scouting" : "Camp nearby to scout the garrison")
        en = "Camp nearby to scout the garrison"
        ru = "Встаньте лагерем рядом, чтобы разведать гарнизон"
    }
    {
        // text = format("Faction: %i%%", ::Math.floor(factionScore).tointeger())
        mode = "pattern"
        en = "Faction: <v:int>%"
        ru = "Фракция: <v>%"
    }
    // en = "Faction: <::Math.floor(factionScore).tointeger()>%%"
    {
        // text = format("Garrison: %i%%", ::Math.floor(garrisonScore).tointeger())
        mode = "pattern"
        en = "Garrison: <v:int>%"
        ru = "Гарнизон: <v>%"
    }
    // en = "Garrison: <::Math.floor(garrisonScore).tointeger()>%%"
    {  // noqa: unmatched
        // Name = format("<span style=\"color:%s\">Unknown garrison</span>", ::Const.UI.Color.NegativeValue),
        en = "<span style=\"color:#8f1e1e\">Unknown garrison</span>"
        ru = "<span style=\"color:#8f1e1e\">Неизвестный гарнизон</span>"
    }
    // en = "<span style=\"color:<::Const.UI.Color.NegativeValue>\">Unknown garrison</span>"
    // en = "<span style=\"color:<::Const.UI.Color.NegativeValue>\"><_s></span>"
    {  // noqa: unmatched
        // return singular != null
        //  ? colorNeg("An unknown") + " " + singular
        //  : colorNeg("An unknown unit") + " of " + _faction.RF_getScoutingName();
        mode = "pattern"
        en = "<o:str>span style=\"color:<h:str>An unknown unit<c:str> of <who:str>"
        ru = "<o>span style=\"color:<h>Неизвестный боец<c>: <who:t?>"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "<o:tag>An unknown unit<c:tag> of <who:str>"
        ru = "<o>Неизвестный боец<c>: <who:t?>"
    }
    // en = "<colorNeg(An unknown)> <singular>"
    {  // noqa: unmatched, no-word (a pattern has no "<" of HTML)
        // return singular != null
        //  ? colorNeg("An unknown") + " " + singular
        //  : colorNeg("An unknown unit") + " of " + _faction.RF_getScoutingName();
        mode = "pattern"
        en = "<o:str>span style=\"color:<h:str>An unknown<c:str> <who:str>"
        ru = "<o>span style=\"color:<h>Неизвестный противник<c>: <who:t?>"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "<o:tag>An unknown<c:tag> <who:str>"
        ru = "<o>Неизвестный противник<c>: <who:t?>"
    }
    // en = "<colorNeg(An unknown unit)> of <_faction.RF_getScoutingName()>"
    {  // noqa: unmatched
        // return singular != null
        //  ? colorNeg(num + " unknown") + " " + _faction.RF_getScoutingName()
        //  : colorNeg(num + " unknown units") + " of " + _faction.RF_getScoutingName();
        mode = "pattern"
        en = "<o:str>span style=\"color:<h:str> unknown units<c:str> of <who:str>"
        ru = "<o>span style=\"color:<h> неизвестных бойцов<c>: <who:t?>"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "<o:tag><n:str> unknown units<c:tag> of <who:str>"
        ru = "<o><n:t?> неизвестных бойцов<c>: <who:t?>"
    }
    // en = "<colorNeg(num +  unknown)> <_faction.RF_getScoutingName()>"
    {  // noqa: unmatched, no-word (a pattern has no "<" of HTML)
        // return singular != null
        //  ? colorNeg(num + " unknown") + " " + _faction.RF_getScoutingName()
        //  : colorNeg(num + " unknown units") + " of " + _faction.RF_getScoutingName();
        mode = "pattern"
        en = "<o:str>span style=\"color:<h:str> unknown<c:str> <who:str>"
        ru = "<o>span style=\"color:<h> неизвестных<c>: <who:t?>"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "<o:tag><n:str> unknown<c:tag> <who:str>"
        ru = "<o><n:t?> неизвестных<c>: <who:t?>"
    }
    // en = "<colorNeg(num +  unknown units)> of <_faction.RF_getScoutingName()>"
    // FILE: mod_reforged/hooks/entity/world/locations/legendary/black_monolith_location.nut
    {
        en = "Black Monolith"
        ru = "Чёрный монолит"
    }
    // FILE: mod_reforged/hooks/entity/world/settlement.nut
    {  // noqa: unmatched
        mode = "pattern"
        en = "You were there <d:str> and noticed"
        ru = "Вы были там <d:t> и заметили"
    }
    {
        // text = format("You were there %s", ::Reforged.Text.getDaysAgoAsText(::World.getTime().Days - this.getFlags().get("RF_LastVisitDay")))
        mode = "pattern"
        en = "You were there <d:str>"
        ru = "Вы были там <d:t>"
    }
    {
        en = " and noticed"
        ru = " и заметили"
    }
    // en = "func:RF_getTooltip,contentType:settlement-status-effect"
    // FILE: mod_reforged/hooks/entity/world/settlements/buildings/situations/situation.nut
    // en = "<__original()> (x<num>)"
    {
        // str = format("Is likely %s by now", stackedSituations.len() == 1 || (contracts.len() == 0 && i == 0) ? "finished" : "partially resolved");
        en = "Is likely finished by now"
        ru = "Скорее всего ситуация 'завершена' к настоящему моменту"
    }
    {
        // str = format("Is likely %s by now", stackedSituations.len() == 1 || (contracts.len() == 0 && i == 0) ? "finished" : "partially resolved");
        en = "Is likely partially resolved by now"
        ru = "Скорее всего ситуация 'частично решена' к настоящему моменту"
    }
    {  // noqa: unmatched
        // str = format("Is expected to %s " + ::Reforged.Text.getDaysRemainingText(d), stackedSituations.len() == 1 || (contracts.len() == 0 && i == 0) ? "last" : "be partially resolved in");
        mode = "pattern"
        en = "Is expected to last <d:str>"
        ru = "Ожидается, что продлится ещё <d:t>"
    }
    // en = "<format(Is expected to %s  + ::Reforged.Text.getDaysRemainingText(d), last)>"
    {  // noqa: unmatched
        // str = format("Is expected to %s " + ::Reforged.Text.getDaysRemainingText(d), stackedSituations.len() == 1 || (contracts.len() == 0 && i == 0) ? "last" : "be partially resolved in");
        mode = "pattern"
        en = "Is expected to be partially resolved in <d:str>"
        ru = "Ожидается частичное завершение: через <d:t>"
    }
    // en = "<format(Is expected to %s  + ::Reforged.Text.getDaysRemainingText(d), be partially resolved in)>"
    // FILE: mod_reforged/hooks/entity/world/settlements/buildings/tavern_building.nut
    {
        en = "The patrons talk about this and that."
        ru = "Завсегдатаи беседуют о том, о сём."
    }
    // FILE: mod_reforged/hooks/entity/world/world_entity.nut
    {
        // text = ::World.Retinue.hasFollower("follower.agent") ? "Relevant contracts" : "Known relevant contracts",
        en = "Relevant contracts"
        ru = "Соответствующие контракты"
    }
    {
        // text = ::World.Retinue.hasFollower("follower.agent") ? "Relevant contracts" : "Known relevant contracts",
        en = "Known relevant contracts"
        ru = "Известные соответствующие контракты"
    }
    {
        // text = format("Cost / Strength / Combats: %i / %i / %i", cost.tointeger(), strength.tointeger(), this.getFlags().has("RF_NumCombats") ? this.getFlags().get("RF_NumCombats") : 0)
        mode = "pattern"
        en = "Cost / Strength / Combats: <c:int> / <s:int> / <n:int>"
        ru = "Стоимость / Сила / Боёв: <c> / <s> / <n>"
    }
    // en = "Cost / Strength / Combats: <cost.tointeger()> / <strength.tointeger()> / <0>"
    {
        // text = format("Spawned on Day: %i", this.getFlags().has("RF_SpawnDay") ? this.getFlags().get("RF_SpawnDay") : 0)
        mode = "pattern"
        en = "Spawned on Day: <d:int>"
        ru = "Появился в день: <d>"
    }
    // en = "Spawned on Day: <0>"
    {
        // text = "Spawnlist: " + spawnListID
        mode = "pattern"
        en = "Spawnlist: <s:str>"
        ru = "Список отряда: <s>"
    }
    // FILE: mod_reforged/hooks/events/events/dlc2/location/witchhut_destroyed_event.nut
    // en = "115.png[/img]{"
    {  // noqa: unmatched
        mode = "pattern"
        en = "<a:str>Before leaving, you notice an old mirror standing in the corner beneath a cloth. The witch looks at it for a long moment before telling you to take it. She does not explain why.\n\n<b:str>"
        ru = "<a:t?>Перед уходом вы замечаете в углу под тканью старое зеркало. Ведьма долго смотрит на него, а потом велит вам его забрать. Почему – она не объясняет.\n\n<b:t?>"
    }
    // en = "115.png[/img]{Before leaving, you notice an old mirror standing in the corner beneath a cloth. The witch looks at it for a long moment before telling you to take it. She does not explain why.\n\n"
    {  // noqa: unmatched
        mode = "pattern"
        en = "You gain  <item:str>"
        ru = "Вы получаете <item:t>"
    }
    {
        // text = "You gain " + ::Const.Strings.getArticle(item.getName()) + item.getName()
        mode = "pattern"
        en = "You gain <item:str>"
        ru = "Вы получаете <item:t>"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "<a:str>\n\nA final search of the hut reveals a mirror standing in the corner beneath an old cloth. The frame is plain, the craftsmanship good, and the glass clearer than any you have seen in a long while."
        ru = "<a:t?>\n\nОбыскав хижину напоследок, вы находите в углу под старой тканью зеркало. Рама простая, работа добротная, а стекло чище любого, что вы видели за долгое время."
    }
    // en = "\n\nA final search of the hut reveals a mirror standing in the corner beneath an old cloth. The frame is plain, the craftsmanship good, and the glass clearer than any you have seen in a long while."
    // FILE: mod_reforged/hooks/events/special/choose_ambition_event.nut
    // en = "Icon"
    // FILE: mod_reforged/hooks/experimental_modules/ai_agent_fixes.nut
    // en = "AgentState.declareExecution() -- <this.Agent.getActor().getName()> (<this.Agent.getActor().getID()>)"
    // en = "AgentState.invalidate() -- <this.Agent.getActor().getName()> (<this.Agent.getActor().getID()>) - Cause: <_cause>"
    // en = "AgentState.invalidate() -- <this.Agent.getActor().getName()> (<this.Agent.getActor().getID()>) - Cause: <split(::getstackinfos(2).src, /).top()>.<::getstackinfos(2).func>"
    // en = "get<attrName>"
    // en = "execute -- <this.getActor().getName()> (<this.getActor().getID()>), ActiveBehavior: null"
    // en = "execute -- <this.getActor().getName()> (<this.getActor().getID()>), ActiveBehavior: <this.m.ActiveBehavior.getName()>"
    // en = "RF_reset -- <this.getActor().getName()> (<this.getActor().getID()>)"
    // en = "<this.getName()> (<this.getID()>).onMovementFinish"
    // en = "<this.getName()> (<this.getID()>).onMovementStart"
    // en = "<this.getName()> (<this.getID()>).onRemovedFromMap"
    // en = "<this.getName()> (<this.getID()>).onPlacedOnMap"
    // en = "<this.ClassName>.onRemoved"
    // FILE: mod_reforged/hooks/experimental_modules/onAnySkillExecutedFully.nut
    // en = "this"
    // en = "null"
    // en = "unknown"
    // en = "__sqrat_ol_ teleport_6"
    // en = "OTHER -- "
    // en = "<prefix>Not scheduling due to <reason> -- Caller: <info.Skill.ClassName>.<info.Func> (<info.Src> : <info.Line>), Callback: <info.Callback>"
    // en = "<prefix>Not scheduling due to <reason> -- Caller: <split(info.Src, /).top()>.<info.Func> (<info.Src> : <info.Line>), Callback: <info.Callback>"
    // en = "teleport"
    // en = "__sqrat_ol_ teleport_5"
    // en = "<format(%sNot scheduling due to navigator already traveling -- Caller: %s.%s (%s : %i), Callback: %s, prefix, reason, info.Skill.ClassName, info.Func, info.Src, info.Line, info.Callback)>"
    // en = "<format(%sNot scheduling due to navigator already traveling -- Caller: %s.%s (%s : %i), Callback: %s, prefix, reason, split(info.Src, /).top(), info.Func, info.Src, info.Line, info.Callback)>"
    {
        en = "There is important debugging information in the game's log. Please send your log.html to the developers for debugging. You can share the file on the Reforged Discord server. Your log.html is found in C:\\Users\\YourName\\Documents\\Battle Brothers\\log.html"
        ru = "В журнале игры есть важные отладочные сведения. Пожалуйста, отправьте свой log.html разработчикам. Файлом можно поделиться на сервере Reforged в Discord. Он лежит в C:\\Users\\ВашеИмя\\Documents\\Battle Brothers\\log.html"
    }
    {
        // ::Tactical.EventLog.log(::MSU.Text.colorNegative("Already executing a skill!"));
        mode = "pattern"
        en = "<o:tag>Already executing a skill!<c:tag>"
        ru = "<o>Умение уже выполняется!<c>"
    }
    // FILE: mod_reforged/hooks/factions/faction.nut
    {
        // id = 10, type = "hint", icon = this.getUIBanner(), text = "Relations: " + this.getPlayerRelationAsText()
        mode = "pattern"
        en = "Relations: <r:str>"
        ru = "Отношения: <r:t?>"
    }
    {
        en = "Known settlements:"
        ru = "Известные поселения:"
    }
    // en = "[<_s.getName()>|Obj+<::Reforged.Mod.Tooltips.parseObject(_s)>]"
    // FILE: mod_reforged/hooks/factions/faction_manager.nut
    {
        en = "Beckoned"
        ru = "Услышавший зов"
    }
    // FILE: mod_reforged/hooks/items/accessory/accessory.nut
    {
        // entry.text = "Maximum Fatigue " + ::MSU.Text.colorizeValue(this.getStaminaModifier(), {AddSign = true})
        mode = "pattern"
        en = "Maximum Fatigue <v:val_tag>"
        ru = "Выносливость <v>"
    }
    // FILE: mod_reforged/hooks/items/accessory/iron_will_potion_item.nut
    {
        en = "Not affected by, and cannot receive, [temporary injuries|Concept.InjuryTemporary]"
        ru = "Не подвержен влиянию и не может получать [временные травмы|Concept.InjuryTemporary]"
    }
    // FILE: mod_reforged/hooks/items/ammo/legendary/quiver_of_coated_arrows.nut
    // FILE: mod_reforged/hooks/items/armor/footman_armor.nut
    {
        en = "A transitional armor consisting of a long mail shirt and a riveted leather gambeson."
        ru = "Переходный доспех, состоящий из длинной кольчужной рубахи и кожаного гамбезона с заклепками."
    }
    // FILE: mod_reforged/hooks/items/armor_upgrades/direwolf_pelt_upgrade.nut
    {
        en = "Resolve"
        ru = "решимость"
    }
    {
        en = "[Resolve|Concept.Bravery]"
        ru = "[решимость|Concept.Bravery]"
    }
    {
        en = "engaged"
        ru = "вовлечён"
    }
    {
        en = "[engaged|Concept.ZoneOfControl]"
        ru = "[вовлечён|Concept.ZoneOfControl]"
    }
    {
        en = " during [morale checks|Concept.Morale]"
        ru = " во время [проверки боевого духа|Concept.Morale]"
    }
    // FILE: mod_reforged/hooks/items/helmets/sallet_helmet.nut
    {
        en = "Open Faced Sallet Helmet"
        ru = "Салад с открытым забралом"
    }
    // FILE: mod_reforged/hooks/items/item.nut
    // en = "[<_b.getName()>|Item+<_b.m.PreviewCraftable.ClassName>]"
    {
        en = "Can be used to craft items"
        ru = "Можно использовать для создания предметов"
    }
    // en = " (<::MSU.Text.colorPositive(skill.m.ActionPointCost)>, <::MSU.Text.colorNegative(skill.m.FatigueCost)>)"
    // en = "- [<skill.getName()>|<identifier>+<::IO.scriptFilenameByHash(skill.ClassNameHash)>,itemId:<itemID>,entityId:default]<suffix>\n"
    {
        // text = ::Reforged.Mod.Tooltips.parseString(format("Skills: (%s, %s)\n%s", ::MSU.Text.colorPositive("AP"), ::MSU.Text.colorNegative("Fatigue"), skillsString))
        mode = "pattern"
        en = "Skills: (<o:tag>AP<c:tag>, <o2:tag>Fatigue<c2:tag>)\n<list:str>"
        ru = "Умения: (<o>ОД<c>, <o2>Выносливость<c2>)\n<list>"
    }
    // FILE: mod_reforged/hooks/items/misc/anatomist/hyena_potion_item.nut
    {
        // entry.text = ::Reforged.Mod.Tooltips.parseString("The effects of [$ $|Skill+bleeding_effect] are " + ::MSU.Text.colorPositive("halved"));
        mode = "pattern"
        en = "The effects of [$ $|Skill+bleeding_effect] are <o:tag>halved<c:tag>"
        ru = "Эффект [$ $|Skill+bleeding_effect] снижен <o>вдвое<c>"
    }
    // FILE: mod_reforged/hooks/items/shields/buckler_shield.nut
    {
        en = "Retain the double grip bonus if [engaged in melee|Concept.ZoneOfControl] with a single opponent"
        ru = "Сохраняет бонус двойного хвата, если персонаж [связан ближним боем|Concept.ZoneOfControl] с одним противником"
    }
    // FILE: mod_reforged/hooks/items/shields/named/named_shield.nut
    // en = "<this.getContainer().getActor().getName()>'s <::MSU.Array.rand(this.m.NameList)>"
    // FILE: mod_reforged/hooks/items/shields/oriental/metal_round_shield.nut
    {
        en = "Sipar"
        ru = "Металлический щит"
    }
    // FILE: mod_reforged/hooks/items/shields/oriental/southern_light_shield.nut
    {
        en = "Adarga"
        ru = "Сердцевидный щит"
    }
    // FILE: mod_reforged/hooks/items/shields/shield.nut
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Except when using [$ $|Skill+shieldwall], the defense values drop linearly as you build [Fatigue|Concept.Fatigue] up to " + ::MSU.Text.colorizeMult(this.RF_getDefenseMult()) + " at maximum [Fatigue|Concept.Fatigue]")
        mode = "pattern"
        en = "Except when using [$ $|Skill+shieldwall], the defense values drop linearly as you build [Fatigue|Concept.Fatigue] up to <v:val_tag> at maximum [Fatigue|Concept.Fatigue]"
        ru = "За исключением использования умения [Стена щитов|Skill+shieldwall], прибавка к защите линейно снижается по мере уменьшения [выносливости|Concept.Fatigue], вплоть до <v> при минимальной [выносливости|Concept.Fatigue]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Ignores " + ::MSU.Text.colorPositive(this.getReachIgnore()) + " [Reach Advantage|Concept.ReachAdvantage]")
        mode = "pattern"
        en = "Ignores <v:val_tag> [Reach Advantage|Concept.ReachAdvantage]"
        ru = "Игнорирует <v> [преимущества досягаемости|Concept.ReachAdvantage]"
    }
    // FILE: mod_reforged/hooks/items/shields/special/craftable_kraken_shield.nut
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Reduces the [Resolve|Concept.Bravery] of any adjacent opponent by " + ::MSU.Text.colorNegative(10) + " during [morale checks|Concept.Morale]")
        mode = "pattern"
        en = "Reduces the [Resolve|Concept.Bravery] of any adjacent opponent by <v:val_tag> during [morale checks|Concept.Morale]"
        ru = "Снижает [решимость|Concept.Bravery] любого рядом стоящего противника на <v> через [проверку боевого духа|Concept.Morale]"
    }
    // FILE: mod_reforged/hooks/items/shields/special/craftable_lindwurm_shield.nut
    {
        en = "This sturdy shield fashioned from the shimmering scales of a Lindwurm weighs little but makes for protection nigh indestructible."
        ru = "Этот прочный щит, созданный из мерцающей чешуи линдвурма, весит немного, но обеспечивает практически несокрушимую защиту."
    }
    // FILE: mod_reforged/hooks/items/shields/special/craftable_schrat_shield.nut
    {
        // text = ::Reforged.Mod.Tooltips.parseString("When hit in melee while it is not your [turn|Concept.Turn] and having at least " + ::MSU.Text.colorPositive(this.m.SpawnSaplingConditionThreshold) + " durability, spawns a small " + ::Const.Strings.EntityName[::Const.EntityType.Schrat] + " on an adjacent tile, losing " + ::MSU.Text.colorNegative(this.m.SpawnSaplingConditionLoss) + " points of durability")
        mode = "pattern"
        en = "When hit in melee while it is not your [turn|Concept.Turn] and having at least <v:val_tag> durability, spawns a small <who:str> on an adjacent tile, losing <v2:val_tag> points of durability"
        ru = "При попадании в ближнем бою не в свой [ход|Concept.Turn] и при прочности не менее <v> порождает на соседней клетке маленького врага: <who:t?>, теряя <v2> единиц прочности"
    }
    // FILE: mod_reforged/hooks/items/weapons/estoc.nut
    {
        en = "Sword, Two-Handed"
        ru = "Меч, двуручное"
    }
    // FILE: mod_reforged/hooks/items/weapons/greatsword.nut
    {
        en = "Zweihander"
        ru = "Цвайхандер"
    }
    // FILE: mod_reforged/hooks/items/weapons/greenskins/goblin_spiked_balls.nut
    {
        en = "Bundle of Spiked Bolas"
        ru = "Набор шипованных бол"
    }
    {
        en = "Bundle of Spiked Bolas (Empty)"
        ru = "Набор шипованных бол (пустой)"
    }
    // FILE: mod_reforged/hooks/items/weapons/legendary/obsidian_dagger.nut
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Applies [$ $|Skill+withered_effect] when inflicting at least " + ::MSU.Text.color(::Const.UI.Color.DamageValue, ::Const.Combat.PoisonEffectMinDamage) + " damage to [Hitpoints|Concept.Hitpoints]")
        mode = "pattern"
        en = "Applies [$ $|Skill+withered_effect] when inflicting at least <v:val_tag> damage to [Hitpoints|Concept.Hitpoints]"
        ru = "Накладывает [$ $|Skill+withered_effect] при нанесении не менее <v> урона по [ОЗ|Concept.Hitpoints]"
    }
    // FILE: mod_reforged/hooks/items/weapons/named/named_weapon.nut
    {
        en = "Reach"
        ru = "Досягаемость"
    }
    // FILE: mod_reforged/hooks/items/weapons/weapon.nut
    {  // noqa: unmatched
        // text = ::Reforged.Mod.Tooltips.parseString("Has a [reach|Concept.Reach] of ") + this.m.Reach
        mode = "pattern"
        en = "Has a <o:tag>reach<c:tag> of <v:int>"
        ru = "<o>Досягаемость<c>: <v>"
    }
    // en = "<::Reforged.Mod.Tooltips.parseString(Has a [reach|Concept.Reach] of ) + this.m.Reach>"
    {
        en = "The first swap every [turn|Concept.Turn] to/from this weapon costs no [Action Points|Concept.ActionPoints]"
        ru = "Первая замена этого оружия в каждом ходе [ход|Concept.Turn] не затрачивает [ОД|Concept.ActionPoints]"
    }
    {
        en = "One-Handed"
        ru = "Одноручное"
    }
    {
        en = "Two-Handed"
        ru = "Двуручное"
    }
    // FILE: mod_reforged/hooks/misc.nut
    // FILE: mod_reforged/hooks/mods/mod_dpf/classes/perk_group.nut
    // en = "[tooltip=mod_msu.Perk+<split(perkDef.Script, /).top()>]<perkDef.Name>[/tooltip]"
    {
        // text = "Tier " + (i + 1) + ":",
        mode = "pattern"
        en = "Tier <n:int>:"
        ru = "Уровень <n>:"
    }
    // FILE: mod_reforged/hooks/mods/mod_dpf/classes/perk_tree.nut
    // en = "get<attributeName>Max"
    // en = "get<attributeName>"
    // FILE: mod_reforged/hooks/retinue/followers/blacksmith_follower.nut
    // FILE: mod_reforged/hooks/retinue/followers/drill_sergeant_follower.nut
    {
        en = "Makes your men gain 40% more experience at level 1, with 4% less at each further level"
        ru = "Ваши бойцы получают на 40% больше опыта на первом уровне и на 4% меньше за каждый последующий"
    }
    // FILE: mod_reforged/hooks/retinue/followers/lookout_follower.nut
    {
        en = "Doubles the speed of scouting hidden garrisons while camping"
        ru = "Удваивает скорость разведки скрытых гарнизонов, пока отряд стоит лагерем"
    }
    // FILE: mod_reforged/hooks/scenarios/world/beast_hunters_scenario.nut
    {
        en = "\n[color=#bcad8c]Brave Hunters:[/color] All recruits have access to the Fortified Mind perk."
        ru = "\n[color=#bcad8c]Храбрые охотники:[/color] Все новобранцы получают навык 'Сила воли'."
    }
    // FILE: mod_reforged/hooks/scenarios/world/militia_scenario.nut
    {
        en = "\n[color=#bcad8c]Militia:[/color] All recruits have access to the Militia perk group."
        ru = "\n[color=#bcad8c]Ополчение:[/color] Все новобранцы получают группу навыков 'Ополченец'."
    }
    // FILE: mod_reforged/hooks/scenarios/world/raiders_scenario.nut
    {
        en = "\n[color=#bcad8c]Adrenaline:[/color] All recruits have access to the Adrenaline perk."
        ru = "\n[color=#bcad8c]Адреналин:[/color] Все новобранцы получают навык 'Адреналин'."
    }
    // FILE: mod_reforged/hooks/scenarios/world/rangers_scenario.nut
    {
        en = "\n[color=#bcad8c]Pathfinders:[/color] All recruits have access to the Pathfinder perk."
        ru = "\n[color=#bcad8c]Следопыты:[/color] Все новобранцы получают навык 'Следопыт'."
    }
    // FILE: mod_reforged/hooks/skills/actives/adrenaline_skill.nut
    {
        en = "Not affected by, and cannot receive, [temporary injuries|Concept.InjuryTemporary] while active"
        ru = "Персонаж не подвержен влиянию и не может получать [временные травмы|Concept.InjuryTemporary], пока активно умение"
    }
    // FILE: mod_reforged/hooks/skills/actives/aimed_shot.nut
    {
        // text = "Has " + ::MSU.Text.colorPositive(ammo) + " arrows left"
        mode = "pattern"
        en = "Has <v:val_tag> arrows left"
        ru = "Осталось стрел: <v>"
    }
    {
        // text = ::MSU.Text.colorNegative("Needs a non-empty quiver of arrows equipped")
        mode = "pattern"
        en = "<o:tag>Needs a non-empty quiver of arrows equipped<c:tag>"
        ru = "<o>Необходим колчан, заполненный стрелами<c>"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorNegative("Cannot be used because this character is [engaged in melee|Concept.ZoneOfControl]"))
        mode = "pattern"
        en = "<o:tag>Cannot be used because this character is [engaged in melee|Concept.ZoneOfControl]<c:tag>"
        ru = "<o>Нельзя использовать, потому что этот персонаж [вовлечён в ближний бой|Concept.ZoneOfControl]<c>"
    }
    // FILE: mod_reforged/hooks/skills/actives/alp_teleport_skill.nut
    {
        en = "Will teleport to a random tile when any Alp is attacked."
        ru = "Телепортируется на случайную клетку при попадании по любому альпу."
    }
    // FILE: mod_reforged/hooks/skills/actives/barbarian_fury_skill.nut
    {
        en = "Switch places with an adjacent ally, provided neither you nor the ally is [$ $|Skill+stunned_effect] or rooted. Rotate the battle line to keep fresh troops in front!"
        ru = "Позволяет поменяться местами с любым союзником, находящимся рядом, если только он не [оглушен|Skill+stunned_effect] или [обездвижен|Skill+rooted_effect]. Всегда держите свежих бойцов в переднем ряду!"
    }
    // FILE: mod_reforged/hooks/skills/actives/charge.nut
    {
        en = "Hurl yourself forward, crashing into your enemies with overwhelming force!"
        ru = "Броситься вперёд, чтобы врезаться в своих врагов с огромной силой!"
    }
    {
        en = "Move to the target tile"
        ru = "Перемещается на целевую клетку"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Has a " + ::MSU.Text.colorPositive("100%") + " chance to stun a random adjacent enemy upon arrival, reduced by the defense granted by target\'s shield and [$ $|Skill+shieldwall_effect]")
        mode = "pattern"
        en = "Has a <v:val_tag> chance to stun a random adjacent enemy upon arrival, reduced by the defense granted by target's shield and [$ $|Skill+shieldwall_effect]"
        ru = "Имеет <v> шанс оглушить случайного рядом стоящего противника при его наличии. Этот шанс уменьшается защитой от щита цели и от умения [Стена щитов|Skill+shieldwall_effect]."
    }
    {
        // text = "Has a range of " + ::MSU.Text.colorizeValue(this.getMaxRange()) + " tiles"
        plural = "v"
        en = "Has a range of <v:val_tag> tiles"
        n1 = "Дальность: <v> клетка"
        n2 = "Дальность: <v> клетки"
        n5 = "Дальность: <v> клеток"
    }
    {
        en = "Cannot be used because this character is [engaged|Concept.ZoneOfControl] in melee"
        ru = "Нельзя использовать, потому что этот персонаж [вовлечён|Concept.ZoneOfControl] в ближний бой"
    }
    // FILE: mod_reforged/hooks/skills/actives/charm_skill.nut
    {
        en = "Try to charm a character, forcing him to turn on his allies and obey you instead. The higher a character's [Resolve|Concept.Bravery], the higher the chance to resist being charmed."
        ru = "Пытается очаровать персонажа, заставляя его повернуться против своих союзников и подчиниться вам. Чем выше [решимость|Concept.Bravery] персонажа, тем выше его шанс не поддаться очарованию."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Will trigger " + ::MSU.Text.colorNegative("2") + " [morale checks|Concept.Morale] on the target and if both are successful, the target gains the [$ $|Skill+charmed_effect] effect")
        mode = "pattern"
        en = "Will trigger <v:val_tag> [morale checks|Concept.Morale] on the target and if both are successful, the target gains the [$ $|Skill+charmed_effect] effect"
        ru = "<v> [проверки боевого духа|Concept.Morale] цели, и если обе успешны, она получает эффект [Очарован|Skill+charmed_effect]"
    }
    {
        en = "Used in melee range only"
        ru = "Используется только в ближнем бою"
    }
    // FILE: mod_reforged/hooks/skills/actives/cleave.nut
    {
        en = "Inflicts stacking [$ $|Skill+bleeding_effect] for additional damage"
        ru = "Вызывает суммирующийся эффект [Кровотечение|Skill+bleeding_effect], наносящий дополнительный урон"
    }
    // FILE: mod_reforged/hooks/skills/actives/corpse_explosion_skill.nut
    // FILE: mod_reforged/hooks/skills/actives/corpse_hurl_skill.nut
    {
        en = "Throw a decayed mass at a target tile, dealing damage on impact to all adjacent characters and leaving behind a corpse at the target location."
        ru = "Бросить разлагающуюся массу на выбранную клетку, нанося урон всем рядом стоящим персонажам и оставляя в месте попадания труп."
    }
    // FILE: mod_reforged/hooks/skills/actives/crack_the_whip_skill.nut
    {
        en = "Crack your whip to keep your wild pets obedient."
        ru = "Хлестнуть кнутом, дабы держать диких питомцев в послушании."
    }
    {
        en = "Will prevent your animals from going wild for their next [turn|Concept.Turn]"
        ru = "Не позволит питомцам выйти из повиновения во время их следующего [хода|Concept.Turn]"
    }
    // FILE: mod_reforged/hooks/skills/actives/darkflight.nut
    {
        en = "Transform into a swarm of bats to quickly navigate the field of battle ignoring [Zone of Control|Concept.ZoneOfControl]."
        ru = "Превращается в рой летучих мышей, способный быстро перемещаться по полю боя, игнорируя [зоны контроля|Concept.ZoneOfControl]."
    }
    // FILE: mod_reforged/hooks/skills/actives/decapitate.nut
    {
        // text = ::MSU.Text.colorizePct(bonusDamage) + " more damage"
        mode = "pattern"
        en = "<v:val_tag> more damage"
        ru = "на <v> больше урона"
    }
    // FILE: mod_reforged/hooks/skills/actives/drums_of_war_skill.nut
    {
        en = "Strike a vigorous rhythm making your allies feel less tired and more eager to fight."
        ru = "Играет бодрую мелодию, даруя союзникам прилив сил и готовность к бою."
    }
    {
        en = "Every other ally on the battlefield gains the [$ $|Skill+drums_of_war_effect] effect"
        ru = "Каждый другой союзник на поле боя получает эффект [Песнь войны|Skill+drums_of_war_effect]"
    }
    // FILE: mod_reforged/hooks/skills/actives/explode_skill.nut
    {
        en = "Explode into a shrapnel of bone damaging everyone next to you."
        ru = "Взрывается осколками костей, наносящими урон всем окружающим."
    }
    {
        en = "Deals a small amount of damage to everyone on adjacent tiles"
        ru = "Наносит небольшое количество урона всем персонажам на соседних клетках"
    }
    // FILE: mod_reforged/hooks/skills/actives/fire_handgonne_skill.nut
    {
        // text = takeAim == null ? "Can hit up to 6 targets" : "Can hit up to 9 targets at a distance of 2 tiles, or up to 6 targets at a greater distance"
        en = "Can hit up to 6 targets"
        ru = "Может задеть до 6 целей"
    }
    {
        en = ". This chance is unaffected by objects or characters in the line of fire"
        ru = ". На этот шанс не влияют предметы или персонажи на линии огня."
    }
    {
        // text = "Has " + ::MSU.Text.colorPositive(ammo) + " shots left"
        mode = "pattern"
        en = "Has <v:val_tag> shots left"
        ru = "Осталось выстрелов: <v>"
    }
    {
        // text = ::MSU.Text.colorNegative("Needs a non-empty powder bag equipped")
        mode = "pattern"
        en = "<o:tag>Needs a non-empty powder bag equipped<c:tag>"
        ru = "<o>Необходима сумка с порохом<c>"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorNegative("Cannot be used because this character is [engaged|Concept.ZoneOfControl] in melee"))
        mode = "pattern"
        en = "<o:tag>Cannot be used because this character is [engaged|Concept.ZoneOfControl] in melee<c:tag>"
        ru = "<o>Нельзя использовать, потому что этот персонаж [вовлечён|Concept.ZoneOfControl] в ближний бой<c>"
    }
    // FILE: mod_reforged/hooks/skills/actives/fire_mortar_skill.nut
    {
        en = "Fire a shell high in the air to wreak havoc upon returning to earth with a blasting impact."
        ru = "Выстреливает снаряд высоко в небеса, дабы затем сокрушить твердь мощным взрывом."
    }
    {
        en = "Will mark a tile and its surrounding tiles for impact for this character's next [turn|Concept.Turn]. Upon impact, characters in the tiles take damage and may be [$ $|Skill+shellshocked_effect]"
        ru = "Помечает целевую клетку и окружающие её клетки местом удара, который произойдёт на следующий [ход|Concept.Turn] этого персонажа. При ударе персонажи, находящиеся на клетках, получают урон и могут быть [контужены|Skill+shellshocked_effect]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Can only be used once every " + ::MSU.Text.colorNegative(2) + " [turns|Concept.Turn]")
        plural = "v"
        en = "Can only be used once every <v:val_tag> [turns|Concept.Turn]"
        n1 = "Можно использовать только раз в <v> [ход|Concept.Turn]"
        n2 = "Можно использовать только раз в <v> [хода|Concept.Turn]"
        n5 = "Можно использовать только раз в <v> [ходов|Concept.Turn]"
    }
    // FILE: mod_reforged/hooks/skills/actives/flail_skill.nut
    {
        // entry.text = ::Reforged.Mod.Tooltips.parseString(format("Ignores the bonus to [Melee Defense|Concept.MeleeDefense] granted by shields but not by [$ $|Skill+shieldwall_effect]"));
        en = "Ignores the bonus to [Melee Defense|Concept.MeleeDefense] granted by shields but not by [$ $|Skill+shieldwall_effect]"
        ru = "Игнорирует бонус к [защите в ближнем бою|Concept.MeleeDefense] от щита, но не от умения [Стена щитов|Skill+shieldwall_effect]"
    }
    // FILE: mod_reforged/hooks/skills/actives/flesh_pull_skill.nut
    {
        en = "Harnessing dark forces, you pull a target toward a corpse or allied flesh golem that is at most 3 tiles away, [staggering|Skill+staggered_effect] it on arrival."
        ru = "Используя тёмные силы, подтянуть цель к трупу или союзному мясному голему, находящемуся на расстоянии не более 3 клеток, [ошеломляя|Skill+staggered_effect] её по прибытии."
    }
    // FILE: mod_reforged/hooks/skills/actives/fling_back_skill.nut
    {
        en = "Fling a character backwards and move into their position!"
        ru = "Отбросьте персонажа назад и переместитесь на его место!"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("The target builds " + ::MSU.Text.colorNegative("10") + " [fatigue|Concept.Fatigue]")
        mode = "pattern"
        en = "The target builds <v:val_tag> [fatigue|Concept.Fatigue]"
        ru = "Цель получает <v> [усталости|Concept.Fatigue]"
    }
    {
        en = "The target is flung backwards and receives damage upon landing"
        ru = "Цель отбрасывается назад и получает урон при приземлении"
    }
    {
        en = "The target loses effects such as [$ $|Skill+shieldwall_effect], [$ $|Skill+spearwall_effect] and [$ $|Skill+riposte_effect]"
        ru = "Цель теряет эффекты [Стена щитов|Skill+shieldwall_effect], [Стена копий|Skill+spearwall_effect] и [Контратака|Skill+riposte_effect]."
    }
    {
        en = "You move into the target tile ignoring [Zone of Control|Concept.ZoneOfControl]"
        ru = "Вы перемещаетесь на целевую клетку, игнорируя [зоны контроля|Concept.ZoneOfControl]"
    }
    // FILE: mod_reforged/hooks/skills/actives/flurry_skill.nut
    {
        en = "An unpredictable melee blunt attack that strikes six times, distributing the hits evenly among all adjacent enemies."
        ru = "Непредсказуемая дробящая атака ближнего боя, которая содержит шесть ударов, равномерно распределяя их между всеми рядом стоящими противниками."
    }
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_user) + " unleashes a flurry of blows around it");
        mode = "pattern"
        en = "<who:str_tag> unleashes a flurry of blows around it"
        ru = "<who> наносит серию ударов вокруг себя"
    }
    // FILE: mod_reforged/hooks/skills/actives/gash_skill.nut
    {
        // text = "Has " + ::MSU.Text.colorizeValue(this.m.HitChanceBonus, {AddSign = true, AddPercent = true}) + " chance to hit"
        mode = "pattern"
        en = "Has <v:val_tag> chance to hit"
        ru = "<v> к шансу попасть"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Has a " + ::MSU.Text.colorNegative("50%") + " lower [threshold|Concept.InjuryThreshold] to inflict [injuries|Concept.InjuryTemporary]")
        mode = "pattern"
        en = "Has a <v:val_tag> lower [threshold|Concept.InjuryThreshold] to inflict [injuries|Concept.InjuryTemporary]"
        ru = "На <v> уменьшен [порог|Concept.InjuryThreshold] нанесения [травм|Concept.InjuryTemporary]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Applies " + ::MSU.Text.colorPositive(this.m.BleedStacks) + " stacks of [$ $|Skill+bleeding_effect] when inflicting at least " + ::MSU.Text.color(::Const.UI.Color.DamageValue, ::Const.Combat.MinDamageToApplyBleeding) + " damage to [Hitpoints|Concept.Hitpoints]")
        plural = "n"
        en = "Applies <n:int_tag> stacks of [$ $|Skill+bleeding_effect] when inflicting at least <v:val_tag> damage to [Hitpoints|Concept.Hitpoints]"
        n1 = "Накладывает <n> уровень эффекта [$ $|Skill+bleeding_effect] при нанесении не менее <v> урона по [ОЗ|Concept.Hitpoints]"
        n2 = "Накладывает <n> уровня эффекта [$ $|Skill+bleeding_effect] при нанесении не менее <v> урона по [ОЗ|Concept.Hitpoints]"
        n5 = "Накладывает <n> уровней эффекта [$ $|Skill+bleeding_effect] при нанесении не менее <v> урона по [ОЗ|Concept.Hitpoints]"
    }
    // FILE: mod_reforged/hooks/skills/actives/ghastly_touch.nut
    {
        en = "Attack the very soul of an opponent, damaging them through their armor."
        ru = "Поразите саму душу противника, нанося ему урон сквозь броню."
    }
    // FILE: mod_reforged/hooks/skills/actives/goblin_whip.nut
    {
        en = "Crack the whip and ensure your goblins' motivation for the battle."
        ru = "Хлестнуть кнутом, дабы придать гоблинам рвения в битве."
    }
    {
        en = "Raises the target's [morale|Concept.Morale] to Confident unless they are Fleeing in which case raises it to Steady instead"
        ru = "Повышает [боевой дух|Concept.Morale] обычных целей до 'решительного', а у бегущих с поля боя союзников - до 'уравновешенного'."
    }
    // FILE: mod_reforged/hooks/skills/actives/golem_grapple_skill.nut
    {
        en = "A melee attack that deals no damage but [disarms|Skill+disarmed_effect] the target on a hit."
        ru = "Атака ближнего боя, не наносящая урона, но [обезоруживающая|Skill+disarmed_effect] цель при попадании."
    }
    // FILE: mod_reforged/hooks/skills/actives/gore_skill.nut
    {
        en = "Charge forward with unnatural spiritual energy and gore the enemy on your massive horns."
        ru = "Дух бросается вперёд с чудовищной силой, нанизывая врагов на свои огромные рога."
    }
    {
        en = "Will [stagger|Skill+staggered_effect] and knock back all targets around the target tile"
        ru = "[Ошеломляет|Skill+staggered_effect] и [отбрасывает|Skill+knock_back] все цели вокруг целевой клетки"
    }
    // FILE: mod_reforged/hooks/skills/actives/gorge_skill.nut
    {
        en = "A forceful bite intended to crush and maul the target to pieces!"
        ru = "Сильный укус, призванный раздавить и разорвать цель на куски!"
    }
    // FILE: mod_reforged/hooks/skills/actives/grant_night_vision_skill.nut
    {
        en = "Grant your allies the ability to see clearly in the dark!"
        ru = "Наделите своих союзников способностью ясно видеть в темноте!"
    }
    {
        en = "The target and allies adjacent to the target will no longer be affected by [$ $|Skill+night_effect] for the course of this battle"
        ru = "Цель и союзники рядом с ней более не будут подвержены влиянию эффекта [Ночное время|Skill+night_effect] в течение этого боя"
    }
    // FILE: mod_reforged/hooks/skills/actives/greater_flesh_golem_attack_skill.nut
    {
        en = "A heavy blunt melee attack that [stuns|Skill+stunned_effect] the target on hit."
        ru = "Тяжёлая тупая атака ближнего боя, которая [оглушает|Skill+stunned_effect] цель при попадании."
    }
    // FILE: mod_reforged/hooks/skills/actives/grow_shield_skill.nut
    {
        en = "Regrow your shield to protect your most vulnerable parts!"
        ru = "Восстановить щит, дабы защитить уязвимые места!"
    }
    {
        en = "Gain a [$ $|Item+schrat_shield]"
        ru = "Даёт [щит лешего|Item+schrat_shield]."
    }
    // FILE: mod_reforged/hooks/skills/actives/gruesome_feast.nut
    {
        en = "Feast on a corpse to heal yourself and grow larger!"
        ru = "Утолить голод трупом, дабы восстановиться и вырасти!"
    }
    {
        en = "All [Hitpoints|Concept.Hitpoints] and [injuries|Concept.InjuryTemporary] are fully healed"
        ru = "Все [ОЗ|Concept.Hitpoints] и [травмы|Concept.InjuryTemporary] полностью исцеляются"
    }
    {
        en = "Gain the [$ $|Skill+gruesome_feast_effect] effect"
        ru = "Персонаж получает эффект [Насыщен|Skill+gruesome_feast_effect]"
    }
    // FILE: mod_reforged/hooks/skills/actives/headbutt_skill.nut
    {
        en = "A forceful attack to inflict blunt trauma."
        ru = "Чудовищно сильная атака, наносящая дробящие травмы."
    }
    // FILE: mod_reforged/hooks/skills/actives/hex_skill.nut
    {
        en = "Curse a target to suffer every bit of scratch, itch and pain that dares affect you!"
        ru = "Проклянуть цель, дабы она получала любую царапину и боль, что посмеют вам нанести!"
    }
    {
        en = "The target gains the [$ $|Skill+hex_slave_effect]"
        ru = "Цель получает эффект [Порча|Skill+hex_slave_effect]"
    }
    // FILE: mod_reforged/hooks/skills/actives/horrific_scream.nut
    {
        en = "Let loose a scream causing your enemies to flee and scatter!"
        ru = "Издать вопль, заставляющий врагов бежать в ужасе!"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("The target receives " + ::MSU.Text.colorNegative(4) + " mental [morale checks|Concept.Morale]")
        plural = "v"
        en = "The target receives <v:val_tag> mental [morale checks|Concept.Morale]"
        n1 = "Цель проходит <v> ментальную [проверку боевого духа|Concept.Morale]"
        n2 = "Цель проходит <v> ментальные [проверки боевого духа|Concept.Morale]"
        n5 = "Цель проходит <v> ментальных [проверок боевого духа|Concept.Morale]"
    }
    // FILE: mod_reforged/hooks/skills/actives/horror_skill.nut
    {
        en = "Trigger your targets' deepest fears, causing them to freeze with fright!"
        ru = "Вызовите самые глубокие страхи ваших целей, заставив их замереть от ужаса!"
    }
    // FILE: mod_reforged/hooks/skills/actives/hyena_bite_skill.nut
    {
        en = "An attack adept at piercing through armor to get to the flesh beneath!"
        ru = "Укус, способный пробить броню и добраться до плоти под ней!"
    }
    {
        // entry.text = ::Reforged.Mod.Tooltips.parseString("Inflicts [$ $|Skill+bleeding_effect] when dealing at least " + ::MSU.Text.colorDamage(::Const.Combat.MinDamageToApplyBleeding) + " damage to [Hitpoints|Concept.Hitpoints]")
        mode = "pattern"
        en = "Inflicts [$ $|Skill+bleeding_effect] when dealing at least <v:val_tag> damage to [Hitpoints|Concept.Hitpoints]"
        ru = "Накладывает на цель эффект [Кровотечение|Skill+bleeding_effect], если нанесено <v> и более урона по [ОЗ|Concept.Hitpoints]"
    }
    // FILE: mod_reforged/hooks/skills/actives/insects_skill.nut
    {
        en = "Summon a swarm of insects to surround an enemy, reducing their ability to focus on combat!"
        ru = "Вызывает рой насекомых, окружающий врага и лишающий его возможности сосредоточиться на сражении!"
    }
    {
        en = "The target gains the [$ $|Skill+insect_swarm_effect] effect"
        ru = "Цель получает эффект [Рой насекомых|Skill+insect_swarm_effect]"
    }
    // FILE: mod_reforged/hooks/skills/actives/kraken_bite_skill.nut
    {
        en = "Mangle the target with your massive maw!"
        ru = "Терзает врага в огромной пасти!"
    }
    // FILE: mod_reforged/hooks/skills/actives/kraken_devour_skill.nut
    {
        en = "Eat them alive!"
        ru = "Пожрать их заживо!"
    }
    // FILE: mod_reforged/hooks/skills/actives/kraken_ensnare_skill.nut
    {
        en = "Trap the target using a giant tentacle to slowly drag them towards you!"
        ru = "Обвивает цель огромным щупальцем, дабы неспешно подтащить к ненасытной пасти!"
    }
    {
        en = "The target gains the [$ $|Skill+kraken_ensnare_effect] effect"
        ru = "Цель получает эффект [Оплетён|Skill+kraken_ensnare_effect]"
    }
    // FILE: mod_reforged/hooks/skills/actives/kraken_move_ensnared_skill.nut
    {
        en = "This character is being dragged towards the Kraken!"
        ru = "Этого персонажа тащат к кракену!"
    }
    {
        en = "Every turn you are moved towards the Kraken"
        ru = "Каждый ход персонаж приближается к кракену"
    }
    // FILE: mod_reforged/hooks/skills/actives/kraken_move_skill.nut
    {
        en = "Move a tentacle from one place to another."
        ru = "Перемещает щупальце с одного места на другое."
    }
    // FILE: mod_reforged/hooks/skills/actives/lesser_flesh_golem_attack_skill.nut
    // FILE: mod_reforged/hooks/skills/actives/line_breaker.nut
    {
        en = "Shove them out of your way and move forward, breaking their ranks."
        ru = "Персонаж будет двигаться вперёд, ломая ряды и отбрасывая врага."
    }
    {
        en = "Pushes back the target and moves you into their position"
        ru = "Персонаж отталкивает цель и встаёт на её место"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Inflicts " + ::MSU.Text.colorNegative("10") + " extra [fatigue|Concept.Fatigue]")
        mode = "pattern"
        en = "Inflicts <v:val_tag> extra [fatigue|Concept.Fatigue]"
        ru = "Наносит дополнительно <v> урона по [выносливости|Concept.Fatigue]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorNegative("Cannot be used while [rooted|Concept.Rooted]"))
        mode = "pattern"
        en = "<o:tag>Cannot be used while [rooted|Concept.Rooted]<c:tag>"
        ru = "<o>Нельзя использовать, пока персонаж [обездвижен|Concept.Rooted]<c>"
    }
    // FILE: mod_reforged/hooks/skills/actives/load_mortar_skill.nut
    {
        en = "Load a large shell into an adjacent mortar."
        ru = "Загрузить огромный заряд в стоящую рядом мортиру."
    }
    // FILE: mod_reforged/hooks/skills/actives/lunge_skill.nut
    {
        en = "Moves the user next to the target, ignoring [Zone of Control|Concept.ZoneOfControl]"
        ru = "Перемещает персонажа ближе к цели, игнорируя вражеские [зоны контроля|Concept.ZoneOfControl]."
    }
    {
        en = "Inflicts additional damage, the higher the user's current [Initiative|Concept.Initiative]"
        ru = "Наносит дополнительный урон пропорционально текущей [инициативе|Concept.Initiative] персонажа"
    }
    {
        en = "Requires a clear path and cannot change height levels more than once along the path"
        ru = "Требует свободного пути и не может менять уровень высоты более одного раза по пути"
    }
    // FILE: mod_reforged/hooks/skills/actives/merge_golem_skill.nut
    {
        en = "Grow larger by bringing together the living sands and stone around you!"
        ru = "Вырасти, объединив оживший песок и камни вокруг себя!"
    }
    {
        en = "Fully heals all [Hitpoints|Concept.Hitpoints]"
        ru = "Полностью восстанавливает [ОЗ|Concept.Hitpoints]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Consumes 2 adjacent " + ::Const.Strings.EntityNamePlural[entityType] + " and makes you [$ $|Skill+golem_racial] larger")
        mode = "pattern"
        en = "Consumes 2 adjacent <who:str> and makes you [$ $|Skill+golem_racial] larger"
        ru = "Поглощает двух соседей (<who:t?>), и персонаж [вырастает|Skill+golem_racial]"
    }
    // FILE: mod_reforged/hooks/skills/actives/miasma_skill.nut
    {
        en = "Summon a toxic miasma in the target area dealing damage to anything that lives and breathes!"
        ru = "Призывает ядовитые миазмы, наносящие урон всему живому и дышащему!"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("The targeted tiles gain miasma that lasts " + ::MSU.Text.colorPositive(3) + " [rounds|Concept.Round]")
        plural = "v"
        en = "The targeted tiles gain miasma that lasts <v:val_tag> [rounds|Concept.Round]"
        n1 = "На указанных клетках появляются миазмы на <v> [ход боя|Concept.Round]"
        n2 = "На указанных клетках появляются миазмы на <v> [хода боя|Concept.Round]"
        n5 = "На указанных клетках появляются миазмы на <v> [ходов боя|Concept.Round]"
    }
    {
        en = "Blows away existing tile effects like Fire or Smoke"
        ru = "Убирает существующие эффекты клетки, такие как огонь или дым"
    }
    // FILE: mod_reforged/hooks/skills/actives/move_tail_skill.nut
    {
        en = "Bring your tail along with you wherever you go!"
        ru = "Куда бы ты ни отправился - возьми с собой хвост!"
    }
    {
        en = "Brings your tail next to you ignoring [zone of control|Concept.ZoneOfControl]"
        ru = "Подтягивает хвост к себе, игнорируя вражеские [зоны контроля|Concept.ZoneOfControl]"
    }
    // FILE: mod_reforged/hooks/skills/actives/nightmare_skill.nut
    {
        en = "Plunge your target into a world of nightmares and feast upon their souls while they sleep!"
        ru = "Погрузи свою цель в мир кошмаров - и сожри её душу, пока она спит!"
    }
    {
        en = "Can only be used on [$ $|Skill+sleeping_effect] targets"
        ru = "Может быть использован только на [спящие|Skill+sleeping_effect] цели"
    }
    // FILE: mod_reforged/hooks/skills/actives/perforate_skill.nut
    {
        en = "A series of two or more thrusts made in quick succession. The faster you are compared to your opponent, the more times you can attack."
        ru = "Серия из двух и более выпадов, следующих один за другим. Чем персонаж быстрее противника, тем больше раз он успевает атаковать."
    }
    {
        en = "Will perform two quick thrusts"
        ru = "Наносит два быстрых укола"
    }
    {
        en = "Performs an additional attack for every 75 [Initiative|Concept.Initiative] higher than the target"
        ru = "Наносит дополнительную атаку за каждые 75 [инициативы|Concept.Initiative] сверх инициативы цели"
    }
    // en = "<count>x <::Reforged.NestedTooltips.getNestedSkillName(this, entityId: + this.getContainer().getActor().getID())>"
    // FILE: mod_reforged/hooks/skills/actives/possess_undead_skill.nut
    {
        en = "Concentrate on one of your wiedergangers to grant him great boons!"
        ru = "Сосредоточиться на одном из своих восставших, усиливая его!"
    }
    {
        en = "You gain the [$ $|Skill+possessing_undead_effect] effect and the target gains the [$ $|Skill+possessed_undead_effect] effect"
        ru = "Персонаж получает эффект [Власть над нежитью|Skill+possessing_undead_effect], а цель получает эффект [Одержим|Skill+possessed_undead_effect]"
    }
    // FILE: mod_reforged/hooks/skills/actives/raise_undead.nut
    {
        en = "Reanimate a corpse to do your bidding!"
        ru = "Оживляет труп, дабы он выполнял ваши приказы!"
    }
    {
        en = "Raises the targeted resurrectable corpse as a wiederganger"
        ru = "Поднимает выбранный труп в виде восставшего"
    }
    // FILE: mod_reforged/hooks/skills/actives/recover_skill.nut
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Will set your [Action Points|Concept.ActionPoints] to " + ::MSU.Text.colorNegative(0) + " and end your [turn|Concept.Turn]")
        mode = "pattern"
        en = "Will set your [Action Points|Concept.ActionPoints] to <v:val_tag> and end your [turn|Concept.Turn]"
        ru = "Устанавливает значение [ОД|Concept.ActionPoints] на <v> и завершает [ход|Concept.Turn]"
    }
    {
        en = "Cannot be used after movement or having used a skill"
        ru = "Нельзя использовать после перемещения или использования умения"
    }
    // FILE: mod_reforged/hooks/skills/actives/release_falcon_skill.nut
    {
        // text = ::Reforged.Mod.Tooltips.parseString(format("Allies who are not [$ $|Skill+stunned_effect], rooted, or [fleeing|Concept.Morale] gain the %s effect", ::Reforged.NestedTooltips.getNestedSkillName(effect))),
        mode = "pattern"
        en = "Allies who are not [$ $|Skill+stunned_effect], rooted, or [fleeing|Concept.Morale] gain the <link:tag> effect"
        ru = "Союзники, у которых нет эффекта [$ $|Skill+stunned_effect], [Обездвижен|Concept.Rooted] или статуса [бежит с поля боя|Concept.Morale], получают эффект <link>"
    }
    // FILE: mod_reforged/hooks/skills/actives/root_skill.nut
    {
        en = "Raise thick vines from the ground to trap your enemies in place, hampering their ability to move and defend themselves."
        ru = "Земля исторгает толстые корни, оплетая ноги врагов, лишая их возможности двигаться и защищаться."
    }
    {
        en = "The target and all adjacent enemies receive the [$ $|Skill+rooted_effect] effect"
        ru = "Цель и все рядом стоящие враги получают эффект [Обездвижен|Skill+rooted_effect]"
    }
    // FILE: mod_reforged/hooks/skills/actives/rupture.nut
    // FILE: mod_reforged/hooks/skills/actives/serpent_bite_skill.nut
    {
        en = "Use your fangs to bite and pierce your target's flesh."
        ru = "Использует клыки, дабы протыкать и вцепляться в плоть цели."
    }
    // FILE: mod_reforged/hooks/skills/actives/serpent_hook_skill.nut
    {
        en = "Wrap your body around the target and pull them towards a more vulnerable position!"
        ru = "Обхватывает цель хвостом и притягивает её в более уязвимое положение!"
    }
    {
        en = "Will grab the target and pull it to a tile next to you"
        ru = "Захватывает цель и перетаскивает её ближе к персонажу"
    }
    {
        en = "The target becomes [$ $|Skill+staggered_effect]"
        ru = "Цель получает эффект [Ошеломлён|Skill+staggered_effect]"
    }
    {
        en = "The target loses the [$ $|Skill+shieldwall_effect], [$ $|Skill+spearwall_effect] and [$ $|Skill+riposte_effect] effects"
        ru = "Цель теряет эффекты [Стена щитов|Skill+shieldwall_effect], [Стена копий|Skill+spearwall_effect] и [Контратака|Skill+riposte_effect]"
    }
    {
        en = "The target will receive damage when being pulled to a lower elevation"
        ru = "Цель получает урон при притягивании с высоты"
    }
    // FILE: mod_reforged/hooks/skills/actives/shieldwall.nut
    {
        en = "Removes the penalty to shield defenses from built [Fatigue|Concept.Fatigue]"
        ru = "Снимает штраф к защите от щита из-за потери [выносливости|Concept.Fatigue]"
    }
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(actor) + " uses Shieldwall due to " + ::Const.UI.getColorizedEntityName(hasPerk ? actor : ally) + "\'s Shield Sergeant perk");
        mode = "pattern"
        en = "<who:str_tag> uses Shieldwall due to <who2:str_tag>'s Shield Sergeant perk"
        ru = "<who> использует умение 'Стена щитов' благодаря навыку 'Сержант-щитоносец' персонажа <who2>"
    }
    // FILE: mod_reforged/hooks/skills/actives/shoot_bolt.nut
    {
        // text = "Has " + ::MSU.Text.colorPositive(ammo) + " bolts left"
        mode = "pattern"
        en = "Has <v:val_tag> bolts left"
        ru = "Осталось болтов: <v>"
    }
    {
        // text = ::MSU.Text.colorNegative("Needs a non-empty quiver of bolts equipped")
        mode = "pattern"
        en = "<o:tag>Needs a non-empty quiver of bolts equipped<c:tag>"
        ru = "<o>Необходим колчан, заполненный болтами<c>"
    }
    {
        // text = ::MSU.Text.colorNegative("Must be reloaded before shooting again")
        mode = "pattern"
        en = "<o:tag>Must be reloaded before shooting again<c:tag>"
        ru = "<o>Требуется перезарядка<c>"
    }
    // FILE: mod_reforged/hooks/skills/actives/sleep_skill.nut
    {
        en = "Put your enemies to sleep, making them vulnerable to soul-shattering nightmares!"
        ru = "Усыпляет врагов, делая их уязвимыми для пожирающих душу кошмаров!"
    }
    {
        en = "The target receives a mental [morale check|Concept.Morale] with a greater penalty to [Resolve|Concept.Bravery] the closer they are to you. If successful, the target falls [$ $|Skill+sleeping_effect]"
        ru = "Цель получает ментальную [проверку боевого духа|Concept.Morale] с тем большим штрафом к [решимости|Concept.Bravery], чем ближе она к персонажу. Если проверка успешна, то цель [засыпает|Skill+sleeping_effect]"
    }
    // FILE: mod_reforged/hooks/skills/actives/sling_stone_skill.nut
    // FILE: mod_reforged/hooks/skills/actives/spearwall.nut
    {
        // text = ::Reforged.Mod.Tooltips.parseString(format("Attacks do not suffer from %s when it is not your [turn|Concept.Turn]", ::Reforged.NestedTooltips.getNestedSkillName(crowded)))
        mode = "pattern"
        en = "Attacks do not suffer from [<name:str>|<id:str>] when it is not your [turn|Concept.Turn]"
        ru = "Вне своего [хода|Concept.Turn] атаки не страдают от эффекта [<name:t>|<id>]"
    }
    // FILE: mod_reforged/hooks/skills/actives/spider_bite_skill.nut
    {
        en = "Impale them with your fangs and inject your deadly venom!"
        ru = "Поражает врага клыками, впрыскивая яд в его жилы!"
    }
    // FILE: mod_reforged/hooks/skills/actives/spike_skill.nut
    // FILE: mod_reforged/hooks/skills/actives/split_shield.nut
    {
        // text = "Inflicts " + ::MSU.Text.colorDamage(this.getContainer().getActor().getMainhandItem().getShieldDamage()) + " damage to shields"
        mode = "pattern"
        en = "Inflicts <v:val_tag> damage to shields"
        ru = "Наносит <v> урона щитам"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Inflicts " + ::MSU.Text.colorDamage(this.RF_getFatigueDamage()) + " [Fatigue|Concept.Fatigue] on the target")
        mode = "pattern"
        en = "Inflicts <v:val_tag> [Fatigue|Concept.Fatigue] on the target"
        ru = "Наносит <v> урона по [выносливости|Concept.Fatigue] цели"
    }
    {
        en = "Smash Shield"
        ru = "Разбить щит"
    }
    {
        en = "An attack specifically aimed at an opponent's shield. Can only be used against targets that carry a shield. Will always hit and do damage to the shield, while tiring the target."
        ru = "Атака, направленная на щит противника. Может быть использована только против целей с щитом. Всегда попадает в щит и наносит ему урон, одновременно утомляя цель."
    }
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_user) + " uses Smash Shield and destroys " + ::Const.UI.getColorizedEntityName(_targetTile.getEntity()) + "\'s shield");
        mode = "pattern"
        en = "<who:str_tag> uses Smash Shield and destroys <foe:str_tag>'s shield"
        ru = "<who> использует умение 'Разбить щит' и уничтожает щит противника <foe>"
    }
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_user) + " uses Smash Shield and hits " + ::Const.UI.getColorizedEntityName(_targetTile.getEntity()) + "\'s shield for [b]" + (conditionBefore - shield.getCondition()) + "[/b] damage");
        mode = "pattern"
        en = "<who:str_tag> uses Smash Shield and hits <foe:str_tag>'s shield for [b]<n:int>[/b] damage"
        ru = "<who> использует умение 'Разбить щит' и наносит щиту противника <foe> [b]<n>[/b] урона"
    }
    // FILE: mod_reforged/hooks/skills/actives/swallow_whole_skill.nut
    {
        en = "Devour an adjacent target whole!"
        ru = "Пожрать заживо стоящую рядом цель!"
    }
    {
        en = "The target goes inside your belly, gaining the [$ $|Skill+swallowed_whole_effect] effect"
        ru = "Цель попадает в живот персонажа, получая эффект [Проглочен целиком|Skill+swallowed_whole_effect]"
    }
    {
        en = "The target's [morale|Concept.Morale] is set to [Breaking|Concept.Morale]"
        ru = "[Боевой дух|Concept.Morale] цели становится [сломленным|Concept.Morale]"
    }
    // FILE: mod_reforged/hooks/skills/actives/sweep_skill.nut
    {
        en = "Swing your fists in a wide arc, hitting up to three adjacent characters in counter-clockwise order!"
        ru = "Взмахивает кулаком по широкой дуге, поражая до трёх стоящих рядом персонажей против часовой стрелки!"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Can hit up to " + ::MSU.Text.colorPositive(3) + " targets")
        mode = "pattern"
        en = "Can hit up to <v:val_tag> targets"
        ru = "Может поразить до <v> целей"
    }
    {
        en = "Will knock back targets who are not immune to being knocked back or being rooted. Upon being knocked back, the targets lose the [$ $|Skill+shieldwall_effect], [$ $|Skill+spearwall_effect] and [$ $|Skill+riposte_effect] effects"
        ru = "Отбрасывает назад цели, не имеющие невосприимчивости к [отбрасыванию|Skill+knock_back] или [обездвиживанию|Skill+rooted_effect]. Если цель отброшена назад, то она теряет эффекты [Стена щитов|Skill+shieldwall_effect], [Стена копий|Skill+spearwall_effect] и [Контратака|Skill+riposte_effect]"
    }
    {
        en = "Targets immune to being knocked back or rooted are [$ $|Skill+staggered_effect] instead"
        ru = "Цели, невосприимчивые к [отбрасыванию|Skill+knock_back] или [обездвиживанию|Skill+rooted_effect], вместо этого получают эффект [Ошеломлён|Skill+staggered_effect]"
    }
    // FILE: mod_reforged/hooks/skills/actives/sweep_zoc_skill.nut
    {
        en = "Swing your fists at a character who tries to move [away|Concept.ZoneOfControl] from you."
        ru = "Бьёт кулаком пытающегося [отойти|Concept.ZoneOfControl] персонажа."
    }
    {
        en = "Will [stagger|Skill+staggered_effect] the target on a hit"
        ru = "Накладывает на цель эффект [Ошеломление|Skill+staggered_effect] при попадании"
    }
    // FILE: mod_reforged/hooks/skills/actives/tail_slam_big_skill.nut
    {
        en = "Tail Thresh"
        ru = "Удар хвостом"
    }
    {
        en = "Swing your tail in a reckless round swing, threshing all the targets around you, friend and foe alike!"
        ru = "Безрассудно вращающийся хвост молотит всех вокруг: и врагов и друзей."
    }
    {
        en = "Will randomly either [daze|Skill+dazed_effect], [stun|Skill+stunned_effect] or knock back the target"
        ru = "Случайным образом либо [выбьет дух|Skill+dazed_effect], либо [оглушит|Skill+stunned_effect], либо [отбросит|Skill+knock_back] цель"
    }
    // FILE: mod_reforged/hooks/skills/actives/tail_slam_skill.nut
    // FILE: mod_reforged/hooks/skills/actives/tail_slam_split_skill.nut
    {
        en = "Tail Split"
        ru = "Выпад хвостом"
    }
    {
        en = "Slam your tail in a wide-swinging overhead attack that can hit two tiles in a straight line."
        ru = "Размашистый удар хвостом, позволяющий атаковать сразу две цели, стоящие друг за другом."
    }
    {
        en = "Will randomly either [daze|Skill+dazed_effect] or [stun|Skill+stunned_effect] the target"
        ru = "Случайным образом либо [выбьет дух|Skill+dazed_effect], либо [оглушит|Skill+stunned_effect] цель"
    }
    // FILE: mod_reforged/hooks/skills/actives/taunt.nut
    {
        // text = ::Reforged.Mod.Tooltips.parseString("When used on an adjacent target, reduces its [Melee Defense|Concept.MeleeDefense] and [Ranged Defense|Concept.RangeDefense] by " + ::MSU.Text.colorizePct(this.m.DefenseModifierFraction) + " of your current [Resolve|Concept.Bravery]")
        mode = "pattern"
        en = "When used on an adjacent target, reduces its [Melee Defense|Concept.MeleeDefense] and [Ranged Defense|Concept.RangeDefense] by <v:val_tag> of your current [Resolve|Concept.Bravery]"
        ru = "При использовании на рядом стоящую цель снижает её [защиту в ближнем бою|Concept.MeleeDefense] и [защиту в дальнем бою|Concept.RangeDefense] на <v> от текущей [решимости|Concept.Bravery] персонажа"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("When used on an adjacent target, reduces its [Melee Defense|Concept.MeleeDefense] and [Ranged Defense|Concept.RangeDefense] by " + ::MSU.Text.colorizeValue(this.calculateDefenseModifier()) + " (" + ::MSU.Text.colorizePct(this.m.DefenseModifierFraction) + " of your current [Resolve|Concept.Bravery])")
        mode = "pattern"
        en = "When used on an adjacent target, reduces its [Melee Defense|Concept.MeleeDefense] and [Ranged Defense|Concept.RangeDefense] by <v:val_tag> (<v2:val_tag> of your current [Resolve|Concept.Bravery])"
        ru = "При использовании на рядом стоящую цель снижает её защиту в [ближнем|Concept.MeleeDefense] и [дальнем|Concept.RangeDefense] бою на <v> (<v2> от текущей [решимости|Concept.Bravery] персонажа)"
    }
    // FILE: mod_reforged/hooks/skills/actives/teleport_skill.nut
    {
        en = "Travel between the planes to appear at another location in this dimension."
        ru = "Путешествуя между измерениями, персонаж возникает в другом месте сего мира."
    }
    {
        en = "Will transform the terrain around the beginning and end of the teleportation to Snow"
        ru = "Преобразует местность вокруг начальной и конечной клеток телепортации в заснеженную."
    }
    // FILE: mod_reforged/hooks/skills/actives/throw_axe.nut
    {
        // text = "Has " + ::MSU.Text.colorPositive(ammo) + " axes left"
        mode = "pattern"
        en = "Has <v:val_tag> axes left"
        ru = "Осталось топоров: <v>"
    }
    {
        // text = ::MSU.Text.colorNegative("No axes left")
        mode = "pattern"
        en = "<o:tag>No axes left<c:tag>"
        ru = "<o>Топоры закончились<c>"
    }
    // FILE: mod_reforged/hooks/skills/actives/throw_balls.nut
    {
        // text = "Has " + ::MSU.Text.colorPositive(ammo) + " spiked balls left"
        mode = "pattern"
        en = "Has <v:val_tag> spiked balls left"
        ru = "Осталось шипастых шаров: <v>"
    }
    {
        // text = ::MSU.Text.colorNegative("No spiked balls left")
        mode = "pattern"
        en = "<o:tag>No spiked balls left<c:tag>"
        ru = "<o>Шипастые шары закончились<c>"
    }
    {
        en = "Ignores the bonus to [Ranged Defense|Concept.RangeDefense] granted by shields"
        ru = "Игнорирует бонус к [защите в дальнем бою|Concept.RangeDefense] от щита"
    }
    // FILE: mod_reforged/hooks/skills/actives/throw_dirt_skill.nut
    {
        en = "This character hides a substantial amount of sand in their pockets, ready to be thrown at someone."
        ru = "Этот персонаж прячет в сумке песок, готовый бросить его в кого-нибудь."
    }
    {
        en = "Applies the [$ $|Skill+distracted_effect] effect on the target"
        ru = "Накладывает на цель эффект [Отвлечён|Skill+distracted_effect]"
    }
    // FILE: mod_reforged/hooks/skills/actives/throw_golem_skill.nut
    {
        en = "Throw a boulder of your sand and stone at a target, splitting yourself into smaller living bits!"
        ru = "Бросить в цель глыбу из своего песка и камня, разделив себя на более мелкие живые части!"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "Will spawn  <who:str> adjacent to the target"
        ru = "Порождает рядом с целью: <who:t?>"
    }
    {  // noqa: unmatched
        // text = format("Will spawn %s%s adjacent to the target", ::Const.Strings.getArticle(name), name)
        mode = "pattern"
        en = "Will spawn <who:str> adjacent to the target"
        ru = "Порождает рядом с целью: <who:t?>"
    }
    // en = "Will spawn <::Const.Strings.getArticle(::Const.Strings.EntityName[entityType])><::Const.Strings.EntityName[entityType]> adjacent to the target"
    // FILE: mod_reforged/hooks/skills/actives/throw_javelin.nut
    {
        // text = "Has " + ::MSU.Text.colorPositive(ammo) + " javelins left"
        mode = "pattern"
        en = "Has <v:val_tag> javelins left"
        ru = "Осталось копий: <v>"
    }
    {
        // text = ::MSU.Text.colorNegative("No javelins left")
        mode = "pattern"
        en = "<o:tag>No javelins left<c:tag>"
        ru = "<o>Копья закончились<c>"
    }
    // FILE: mod_reforged/hooks/skills/actives/throw_net.nut
    {
        en = "Apply [$ $|Skill+net_effect] to the target"
        ru = "Применяет эффект [$ $|Skill+net_effect] к цели"
    }
    // FILE: mod_reforged/hooks/skills/actives/throw_smoke_bomb_skill.nut
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorNegative("50%") + " less [Ranged Skill|Concept.RangeSkill] for anyone inside")
        mode = "pattern"
        en = "<v:val_tag> less [Ranged Skill|Concept.RangeSkill] for anyone inside"
        ru = "-<v> к [навыку дальнего боя|Concept.RangeSkill] для стоящих в дыму"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorPositive("+30") + " [Ranged Defense|Concept.RangeDefense] for anyone inside")
        mode = "pattern"
        en = "<v:val_tag> [Ranged Defense|Concept.RangeDefense] for anyone inside"
        ru = "<v> к [защите в дальнем бою|Concept.RangeDefense] для стоящих в дыму"
    }
    // FILE: mod_reforged/hooks/skills/actives/throw_spear_skill.nut
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Inflicts " + ::MSU.Text.colorDamage(this.m.FatigueDamage) + " [Fatigue|Concept.Fatigue] when hitting a shield")
        mode = "pattern"
        en = "Inflicts <v:val_tag> [Fatigue|Concept.Fatigue] when hitting a shield"
        ru = "Наносит <v> урона по [выносливости|Concept.Fatigue] при попадании в щит"
    }
    // FILE: mod_reforged/hooks/skills/actives/unstoppable_charge_skill.nut
    {
        en = "Charge into a tile with unstoppable force, wreaking havoc in the area!"
        ru = "Ворвитесь в клетку с неостановимой силой, сея хаос в округе!"
    }
    {
        en = "Will move you into the target tile and randomly [stun|Skill+stunned_effect], or [stagger|Skill+staggered_effect] and knock back enemies around that tile"
        ru = "Персонаж переместится на целевую клетку и случайным образом [оглушит|Skill+stunned_effect] или [ошеломит|Skill+staggered_effect] и [отбросит|Skill+knock_back] врагов на этой клетке"
    }
    {
        en = "Knocked back targets will lose the [$ $|Skill+shieldwall_effect], [$ $|Skill+spearwall_effect] and [$ $|Skill+riposte_effect] effects"
        ru = "Отброшенные назад цели теряют эффекты [Стена щитов|Skill+shieldwall_effect], [Стена копий|Skill+spearwall_effect] и [Контратака|Skill+riposte_effect]"
    }
    // FILE: mod_reforged/hooks/skills/actives/uproot_skill.nut
    {
        en = "Raise large thorny roots from the ground to smash and impale multiple targets."
        ru = "Колючие корни вздымаются из земли, поражая и прокалывая несколько целей."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Will attack up to " + ::MSU.Text.colorPositive(3) + " targets in a straight line")
        mode = "pattern"
        en = "Will attack up to <v:val_tag> targets in a straight line"
        ru = "Атакует до <v> противников по прямой линии"
    }
    {
        en = "Targets become [$ $|Skill+staggered_effect] on a hit"
        ru = "Цели становятся [ошеломленными|Skill+staggered_effect] при попадании"
    }
    {
        en = "Does not damage or affect other Schrats"
        ru = "Не повреждает и не влияет на других леших"
    }
    // FILE: mod_reforged/hooks/skills/actives/uproot_small_skill.nut
    {
        en = "Raise thorny roots from the ground to smash and impale multiple targets."
        ru = "Колючие корни вздымаются из земли, поражая и прокалывая несколько целей."
    }
    {
        en = "The target becomes [$ $|Skill+staggered_effect] on a hit"
        ru = "Цель становится [ошеломленной|Skill+staggered_effect] при попадании"
    }
    // FILE: mod_reforged/hooks/skills/actives/uproot_small_zoc_skill.nut
    {
        en = "Raise thorny roots from the ground to attack someone trying to move [away|Concept.ZoneOfControl] from you!"
        ru = "Прорастить из земли колючие корни, чтобы атаковать тех, кто пытается [отойти|Concept.ZoneOfControl] от персонажа!"
    }
    // FILE: mod_reforged/hooks/skills/actives/uproot_zoc_skill.nut
    {
        en = "Raise large thorny roots from the ground to attack someone trying to move [away|Concept.ZoneOfControl] from you!"
        ru = "Прорастить из земли колючие корни, чтобы атаковать тех, кто пытается [отойти|Concept.ZoneOfControl] от персонажа!"
    }
    {
        en = "The target becomes [$ $|Skill+staggered_effect] and [$ $|Skill+rooted_effect] on a hit"
        ru = "Цель становится [ошеломленной|Skill+staggered_effect] и [обездвиженной|Skill+rooted_effect] при попадании"
    }
    // FILE: mod_reforged/hooks/skills/actives/warcry.nut
    {
        en = "Let out a bellowing roar to bolster the [morale|Concept.Morale] of your allies while giving your enemies [second thoughts|Concept.Morale]!"
        ru = "Персонаж издаст оглушительный рёв, поднимающий [боевой дух|Concept.Morale] союзников и приводящий в [смятение|Concept.Morale] врагов!"
    }
    {
        en = "All allies and enemies receive positive and negative [morale checks|Concept.Morale] respectively, with those closer to you receiving stronger checks"
        ru = "Все союзники и враги получают положительные и отрицательные [проверки боевого духа|Concept.Morale] соответственно, причём чем ближе персонаж, тем сильнее проверка"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("All allies on the battlefield recover " + ::MSU.Text.colorPositive(20) + " [Fatigue|Concept.Fatigue]")
        mode = "pattern"
        en = "All allies on the battlefield recover <v:val_tag> [Fatigue|Concept.Fatigue]"
        ru = "Все союзники на поле боя восстанавливают <v> [выносливости|Concept.Fatigue]"
    }
    // FILE: mod_reforged/hooks/skills/actives/wardog_bite.nut
    {
        en = "Lash at them with your muzzle, biting and tearing apart flesh."
        ru = "Набрасывается на врага, терзая и разрывая зубами его плоть."
    }
    // FILE: mod_reforged/hooks/skills/actives/warhound_bite.nut
    {
        en = "Lash at them with your large muzzle, biting and tearing apart flesh."
        ru = "Набрасывается на врага, терзая и разрывая огромными зубами его плоть."
    }
    // FILE: mod_reforged/hooks/skills/actives/web_skill.nut
    {
        en = "Spin a web around a target, trapping them in place and hindering their ability to fight and defend themselves."
        ru = "Заплетает паутину вокруг цели, приковывая её к земле и лишая возможности сражаться и защищаться."
    }
    {
        en = "The target becomes [$ $|Skill+web_effect]"
        ru = "Цель получит эффект [$ $|Skill+web_effect]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Can only be used once every " + ::MSU.Text.colorNegative(3) + " turns")
        plural = "v"
        en = "Can only be used once every <v:val_tag> turns"
        n1 = "Можно использовать только раз в <v> ход"
        n2 = "Можно использовать только раз в <v> хода"
        n5 = "Можно использовать только раз в <v> ходов"
    }
    // FILE: mod_reforged/hooks/skills/actives/werewolf_bite.nut
    {
        en = "Tear into an enemy with your powerful jaw and sharp teeth."
        ru = "Разорвать врага мощной челюстью и острыми клыками."
    }
    // FILE: mod_reforged/hooks/skills/actives/wither_skill.nut
    {
        en = "Curse the target, causing its body to wither away."
        ru = "Проклинает цель, заставляя её тело увядать."
    }
    {
        en = "The target becomes [$ $|Skill+withered_effect]"
        ru = "Цель становится [иссушенной|Skill+withered_effect]"
    }
    {
        en = "Only affects living targets"
        ru = "Действует только на живых"
    }
    // FILE: mod_reforged/hooks/skills/actives/zombie_bite.nut
    {
        en = "Use your rotten teeth to deliver a painful bite."
        ru = "Наносит болезненный укус гнилыми зубами."
    }
    // FILE: mod_reforged/hooks/skills/backgrounds/butcher_background.nut
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorPositive("+10%") + " chance to hit with [$ $|Item+butchers_cleaver]")
        mode = "pattern"
        en = "<v:val_tag> chance to hit with [$ $|Item+butchers_cleaver]"
        ru = "<v> к шансу попадания [тесаком мясника|Item+butchers_cleaver]."
    }
    // FILE: mod_reforged/hooks/skills/backgrounds/character_background.nut
    // en = "<span class='attributePredictionItem'><img src='coui://<_img>'/> <span class='attributePredictionSingle'><min + max/2></span> <span class='attributePredictionRange'>[<min> - <max>]</span></span>"
    {  // noqa: unmatched
        mode = "pattern"
        en = "<o:str>Projection of this character's [base|Concept.BaseAttribute] [attributes|Concept.CharacterAttribute] at [level|Concept.Level] <n:int> including the effects of traits and [permanent injuries|Concept.InjuryPermanent].<c:str>"
        ru = "<o>Прогноз [базовых|Concept.BaseAttribute] [характеристик|Concept.CharacterAttribute] персонажа на [уровне|Concept.Level] <n> с учётом черт и [увечий|Concept.InjuryPermanent].<c>"
    }
    // en = "<div class='attributePredictionHeader'>Projection of this character's [base|Concept.BaseAttribute] [attributes|Concept.CharacterAttribute] at [level|Concept.Level] <::Const.XP.MaxLevelWithPerkpoints> including the effects of traits and [permanent injuries|Concept.InjuryPermanent].</div>"
    // en = "<span class='attributePredictionItem'><img src='coui://<_img>'/> <span class='attributePredictionSingle'><baseValue></span> <span class='attributePredictionRange'>[<minValue> - <maxValue>]</span></span>"
    // en = "<div class='attributePredictionHeader'>Base Attribute Ranges for this Background:</div>"
    // en = "<formatString(gfx/ui/icons/health.png, Hitpoints)>"
    // en = "<formatString(gfx/ui/icons/fatigue.png, Stamina)>"
    // en = "<formatString(gfx/ui/icons/bravery.png, Bravery)>"
    // en = "<formatString(gfx/ui/icons/initiative.png, Initiative)>"
    // FILE: mod_reforged/hooks/skills/backgrounds/executioner_background.nut
    {
        en = "Has the [$ $|Perk+perk_coup_de_grace] perk permanently for free"
        ru = "Навсегда даёт бесплатный навык [$ $|Perk+perk_coup_de_grace]"
    }
    // FILE: mod_reforged/hooks/skills/backgrounds/farmhand_background.nut
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorPositive("+10%") + " chance to hit with [$ $|Item+pitchfork] and " + ::MSU.Text.colorPositive("+5%") + " chance to hit with [$ $|Item+hooked_blade]")
        mode = "pattern"
        en = "<v:val_tag> chance to hit with [$ $|Item+pitchfork] and <v2:val_tag> chance to hit with [$ $|Item+hooked_blade]"
        ru = "<v> к шансу на попадание [Вилами|Item+pitchfork] и <v2> - [Совной|Item+hooked_blade]"
    }
    // FILE: mod_reforged/hooks/skills/backgrounds/hedge_knight_background.nut
    {
        en = "Has access to the [$ $|Perk+perk_lone_wolf] [perk|Concept.Perk] at tier 1 of the perk tree"
        ru = "Персонаж получает доступ к навыку [Одинокий волк|Perk+perk_lone_wolf] [навыку|Concept.Perk] на 1 [уровне|Concept.PerkTier] дерева навыков"
    }
    // FILE: mod_reforged/hooks/skills/backgrounds/lumberjack_background.nut
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorPositive("+10%") + " chance to hit with [$ $|Item+woodcutters_axe] and [$ $|Item+hatchet]")
        mode = "pattern"
        en = "<v:val_tag> chance to hit with [$ $|Item+woodcutters_axe] and [$ $|Item+hatchet]"
        ru = "<v> к шансу на попадание [топором дровосека|Item+woodcutters_axe] и [плотницким топором|Item+hatchet]"
    }
    // FILE: mod_reforged/hooks/skills/backgrounds/miner_background.nut
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorPositive("+10%") + " chance to hit with [$ $|Item+pickaxe]")
        mode = "pattern"
        en = "<v:val_tag> chance to hit with [$ $|Item+pickaxe]"
        ru = "<v> к шансу на попадание [киркой|Item+pickaxe]."
    }
    // FILE: mod_reforged/hooks/skills/backgrounds/regent_in_absentia_background.nut
    {
        en = "Has the [$ $|Perk+perk_rf_family_pride] perk permanently for free"
        ru = "Персонаж навсегда получает навык [Семейная гордость|Perk+perk_rf_family_pride]"
    }
    // FILE: mod_reforged/hooks/skills/backgrounds/shepherd_background.nut
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorPositive("+10%") + " chance to hit with slings")
        mode = "pattern"
        en = "<v:val_tag> chance to hit with slings"
        ru = "<v> к шансу на попадание из [пращи|Item+sling]"
    }
    // FILE: mod_reforged/hooks/skills/backgrounds/swordmaster_background.nut
    {
        en = "Has the [$ $|Perk+perk_mastery_sword] perk permanently for free"
        ru = "Персонаж навсегда получает навык [Мастерство меча|Perk+perk_mastery_sword]"
    }
    // FILE: mod_reforged/hooks/skills/effects/berserker_rage_effect.nut
    {
        en = "This character is in a berserking rage."
        ru = "Этот персонаж растворился в ярости берсерка."
    }
    {
        // text = "All damage received is reduced by " + ::MSU.Text.colorNegative((100.0 - (this.calcDamageTakenMult() * 100.0)) + "%")
        mode = "pattern"
        en = "All damage received is reduced by <v:val_tag>"
        ru = "Весь получаемый урон уменьшается на <v>"
    }
    {
        // text = ::MSU.Text.colorPositive("+" + this.m.RageStacks) + " Damage"
        mode = "pattern"
        en = "<v:val_tag> Damage"
        ru = "<v> к урону"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorPositive("+" + this.m.RageStacks) + " [Resolve|Concept.Bravery]")
        mode = "pattern"
        en = "<v:val_tag> [Resolve|Concept.Bravery]"
        ru = "<v> к [решимости|Concept.Bravery]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorPositive("+" + this.m.RageStacks) + " [Initiative|Concept.Initiative]")
        mode = "pattern"
        en = "<v:val_tag> [Initiative|Concept.Initiative]"
        ru = "<v> к [инициативе|Concept.Initiative]"
    }
    // FILE: mod_reforged/hooks/skills/effects/bleeding_effect.nut
    {
        en = "This character is bleeding profusely and will lose hitpoints each turn while acting slower and losing courage."
        ru = "Этот персонаж истекает кровью и будет терять ОЗ каждый ход, действуя медленнее и теряя боевой дух."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Receive " + ::MSU.Text.colorNegative(this.getDamage()) + " damage per [turn|Concept.Turn]")
        mode = "pattern"
        en = "Receive <v:val_tag> damage per [turn|Concept.Turn]"
        ru = "Получает <v> урона за [ход|Concept.Turn]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("[Initiative|Concept.Initiative] and [Resolve|Concept.Bravery] are reduced per stack, up to a maximum of " + ::MSU.Text.colorizeMult(this.m.MaxMalusMult) + ". The reduction per stack is more for characters with lower current [Hitpoints|Concept.Hitpoints]")
        mode = "pattern"
        en = "[Initiative|Concept.Initiative] and [Resolve|Concept.Bravery] are reduced per stack, up to a maximum of <v:val_tag>. The reduction per stack is more for characters with lower current [Hitpoints|Concept.Hitpoints]"
        ru = "[Инициатива|Concept.Initiative] и [решимость|Concept.Bravery] уменьшаются за каждый уровень эффекта, вплоть до максимума в <v>. Уменьшение за уровень эффекта возрастает пропорционально уменьшению [ОЗ|Concept.Hitpoints]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorizeMult(malusMult) + " less [Resolve|Concept.Bravery]")
        mode = "pattern"
        en = "<v:val_tag> less [Resolve|Concept.Bravery]"
        ru = "-<v> к [решимости|Concept.Bravery]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorizeMult(malusMult) + " less [Initiative|Concept.Initiative]")
        mode = "pattern"
        en = "<v:val_tag> less [Initiative|Concept.Initiative]"
        ru = "-<v> к [инициативе|Concept.Initiative]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("If at least " + ::MSU.Text.colorNegative(this.getStacksForMoraleCheck()) + " stacks are received in a single [turn|Concept.Turn], a negative [morale check|Concept.Morale] is immediately triggered")
        mode = "pattern"
        en = "If at least <v:val_tag> stacks are received in a single [turn|Concept.Turn], a negative [morale check|Concept.Morale] is immediately triggered"
        ru = "Если за один [ход|Concept.Turn] получено уровней эффекта не меньше <v>, немедленно запускается отрицательная [проверка боевого духа|Concept.Morale]"
    }
    // en = "<this.m.Name> (x<this.m.Stacks>)"
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(actor) + " had his bleeding wound quickly close thanks to his unnatural physiology");
        mode = "pattern"
        en = "<who:str_tag> had his bleeding wound quickly close thanks to his unnatural physiology"
        ru = "<who> быстрее избавляется от кровоточащих ран, благодаря неестественной физиологии"
    }
    // FILE: mod_reforged/hooks/skills/effects/chilled_effect.nut
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(actor) + " resists being chilled thanks to " + warmth.getName());
        mode = "pattern"
        en = "<who:str_tag> resists being chilled thanks to <eff:str>"
        ru = "<who> не поддаётся холоду благодаря эффекту <eff:t?>"
    }
    // FILE: mod_reforged/hooks/skills/effects/drums_of_war_effect.nut
    {
        en = "This character is feeling more energetic, thanks to the vigorous rhythm of his allies' war drums."
        ru = "Этот персонаж чувствует прилив сил благодаря бодрой мелодии боевых барабанов его союзников."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Built [Fatigue|Concept.Fatigue] is reduced by " + ::MSU.Text.colorPositive("15") + " when this effect is received")
        mode = "pattern"
        en = "Built [Fatigue|Concept.Fatigue] is reduced by <v:val_tag> when this effect is received"
        ru = "Накопленная [усталость|Concept.Fatigue] уменьшается на <v> при получении этого эффекта"
    }
    {
        en = "Cannot receive this effect more than once per [turn|Concept.Turn]"
        ru = "Этот эффект можно получить не более одного раза за [ход|Concept.Turn]."
    }
    // FILE: mod_reforged/hooks/skills/effects/fake_charmed_effect.nut
    {
        en = "Enthralled"
        ru = "Зачарованный"
    }
    {
        en = "This character has been enthralled. They no longer have any control over their actions and are a puppet that has no choice but to obey his master."
        ru = "Этот персонаж очарован и более не управляет своими действиями. Ныне он - лишь кукла, у которой нет иного выбора, кроме как подчиниться своему хозяину"
    }
    // FILE: mod_reforged/hooks/skills/effects/gruesome_feast_effect.nut
    {
        en = "Having feasted on a corpse, this monster has grown larger and more powerful."
        ru = "Пожирая трупы, этот монстр становится больше и мощнее."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorPositive("+120") + " [Hitpoints|Concept.Hitpoints]")
        mode = "pattern"
        en = "<v:val_tag> [Hitpoints|Concept.Hitpoints]"
        ru = "<v> к [ОЗ|Concept.Hitpoints]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorPositive("+10") + " [Melee Skill|Concept.MeleeSkill]")
        mode = "pattern"
        en = "<v:val_tag> [Melee Skill|Concept.MeleeSkill]"
        ru = "<v> к [навыку ближнего боя|Concept.MeleeSkill]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorPositive("+5") + " [Melee Defense|Concept.MeleeDefense]")
        mode = "pattern"
        en = "<v:val_tag> [Melee Defense|Concept.MeleeDefense]"
        ru = "<v> к [защите в ближнем бою|Concept.MeleeDefense]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorNegative("-5") + " [Ranged Defense|Concept.RangeDefense]")
        mode = "pattern"
        en = "<v:val_tag> [Ranged Defense|Concept.RangeDefense]"
        ru = "<v> к [защите в дальнем бою|Concept.RangeDefense]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorPositive("+15") + " Minimum Damage")
        mode = "pattern"
        en = "<v:val_tag> Minimum Damage"
        ru = "<v> к минимальному урону"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorPositive("+20") + " Maximum Damage")
        mode = "pattern"
        en = "<v:val_tag> Maximum Damage"
        ru = "<v> к максимальному урону"
    }
    // FILE: mod_reforged/hooks/skills/effects/hex_master_effect.nut
    {
        en = "This character has cursed a victim to suffer all the pain inflicted upon this character - a strong deterrent against those who would have hostile intentions."
        ru = "Этот персонаж проклял жертву, дабы она испытала всю боль, причинённую ему, - сильный оберег фактор против враждебных намерений."
    }
    {  // noqa: unmatched
        // text = "Victim: " + ::Reforged.Mod.Tooltips.parseString(::Reforged.NestedTooltips.getNestedEntityName(victim)),
        mode = "pattern"
        en = "Victim: <o:tag><n:str><c:tag>"
        ru = "Жертва: <o><n><c>"
    }
    // en = "Victim: <::Reforged.Mod.Tooltips.parseString(::Reforged.NestedTooltips.getNestedEntityName(victim))>"
    {
        en = "All incoming [Hitpoints|Concept.Hitpoints] damage is inflicted in full to the victim as well"
        ru = "Весь входящий урон по [ОЗ|Concept.Hitpoints] в полном объеме наносится и жертве."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Will expire in " + ::MSU.Text.colorNegative(this.m.TurnsLeft) + " [turns|Concept.Turn]")
        plural = "v"
        en = "Will expire in <v:val_tag> [turns|Concept.Turn]"
        n1 = "Истечёт через <v> [ход|Concept.Turn]"
        n2 = "Истечёт через <v> [хода|Concept.Turn]"
        n5 = "Истечёт через <v> [ходов|Concept.Turn]"
    }
    // FILE: mod_reforged/hooks/skills/effects/lone_wolf_effect.nut
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorizeMultWithText(this.m.BonusMult) + " [Melee Skill|Concept.MeleeSkill]")
        mode = "pattern"
        en = "<v:val_tag> <w:word> [Melee Skill|Concept.MeleeSkill]"
        ru = "<w:fs><v> к [навыку ближнего боя|Concept.MeleeSkill]"
    }
    // MSU leaves a zero plain. Not `:str`, it is slow in rules with no word to be found by
    {  // noqa: unmatched
        mode = "pattern"
        en = "0% <w:word> [Melee Skill|Concept.MeleeSkill]"
        ru = "<w:fs>0% к [навыку ближнего боя|Concept.MeleeSkill]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorizeMultWithText(this.m.BonusMult) + " [Ranged Skill|Concept.RangeSkill]")
        mode = "pattern"
        en = "<v:val_tag> <w:word> [Ranged Skill|Concept.RangeSkill]"
        ru = "<w:fs><v> к [навыку дальнего боя|Concept.RangeSkill]"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "0% <w:word> [Ranged Skill|Concept.RangeSkill]"
        ru = "<w:fs>0% к [навыку дальнего боя|Concept.RangeSkill]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorizeMultWithText(this.m.BonusMult) + " [Melee Defense|Concept.MeleeDefense]")
        mode = "pattern"
        en = "<v:val_tag> <w:word> [Melee Defense|Concept.MeleeDefense]"
        ru = "<w:fs><v> к [защите в ближнем бою|Concept.MeleeDefense]"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "0% <w:word> [Melee Defense|Concept.MeleeDefense]"
        ru = "<w:fs>0% к [защите в ближнем бою|Concept.MeleeDefense]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorizeMultWithText(this.m.BonusMult) + " [Ranged Defense|Concept.RangeDefense]")
        mode = "pattern"
        en = "<v:val_tag> <w:word> [Ranged Defense|Concept.RangeDefense]"
        ru = "<w:fs><v> к [защите в дальнем бою|Concept.RangeDefense]"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "0% <w:word> [Ranged Defense|Concept.RangeDefense]"
        ru = "<w:fs>0% к [защите в дальнем бою|Concept.RangeDefense]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorizeMultWithText(this.m.BonusMult) + " [Resolve|Concept.Bravery]")
        mode = "pattern"
        en = "<v:val_tag> <w:word> [Resolve|Concept.Bravery]"
        ru = "<w:fs><v> к [решимости|Concept.Bravery]"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "0% <w:word> [Resolve|Concept.Bravery]"
        ru = "<w:fs>0% к [решимости|Concept.Bravery]"
    }
    // FILE: mod_reforged/hooks/skills/effects/net_effect.nut
    {
        // text = ::MSU.Text.colorNegative("Unable to move")
        mode = "pattern"
        en = "<o:tag>Unable to move<c:tag>"
        ru = "<o>Не может двигаться<c>"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorizeMultWithText(this.m.InitiativeMult) + " [Initiative|Concept.Initiative]")
        mode = "pattern"
        en = "<v:val_tag> <w:word> [Initiative|Concept.Initiative]"
        ru = "<w:fs><v> к [инициативе|Concept.Initiative]"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "0% <w:word> [Initiative|Concept.Initiative]"
        ru = "<w:fs>0% к [инициативе|Concept.Initiative]"
    }
    // FILE: mod_reforged/hooks/skills/effects/nine_lives_effect.nut
    {
        en = "Heightened Reflexes (Nine Lives)"
        ru = "Усиленные рефлексы (девять жизней)"
    }
    // FILE: mod_reforged/hooks/skills/effects/possessed_undead_effect.nut
    {
        en = "This character is possessed until the end of their [turn|Concept.Turn]."
        ru = "Этот персонаж одержим до конца своего [хода|Concept.Turn]."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Maximum [Action Points|Concept.ActionPoints] are set to " + ::MSU.Text.colorPositive("12"))
        mode = "pattern"
        en = "Maximum [Action Points|Concept.ActionPoints] are set to <v:val_tag>"
        ru = "Количество [ОД|Concept.ActionPoints] увеличено до <v>"
    }
    // FILE: mod_reforged/hooks/skills/effects/possessing_undead_effect.nut
    {
        en = "This character has mysteriously taken direct control of a wiederganger."
        ru = "Этот персонаж таинственным образом получил прямой контроль над восставшим мертвецом."
    }
    {  // noqa: unmatched
        // text = "Possessing " + ::Reforged.Mod.Tooltips.parseString(::Reforged.NestedTooltips.getNestedEntityName(this.m.Possessed)),
        mode = "pattern"
        en = "Possessing <o:tag><n:str><c:tag>"
        ru = "Управляет: <o><n><c>"
    }
    // en = "Possessing <::Reforged.Mod.Tooltips.parseString(::Reforged.NestedTooltips.getNestedEntityName(this.m.Possessed))>"
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Will be lost upon receiving " + ::MSU.Text.colorDamage(::Const.Combat.InjuryMinDamage) + " damage to [Hitpoints|Concept.Hitpoints] or if the possessed character dies")
        mode = "pattern"
        en = "Will be lost upon receiving <v:val_tag> damage to [Hitpoints|Concept.Hitpoints] or if the possessed character dies"
        ru = "Эффект будет потерян при получении персонажем урона по [ОЗ|Concept.Hitpoints] в количестве <v>, или если находящийся под его властью мертвец погибнет"
    }
    // FILE: mod_reforged/hooks/skills/effects/shellshocked_effect.nut
    {
        en = "Triggers a negative [morale check|Concept.Morale] when added"
        ru = "При наложении вызывает отрицательную [проверку боевого духа|Concept.Morale]"
    }
    // FILE: mod_reforged/hooks/skills/effects/shieldwall_effect.nut
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(actor) + " retains Shieldwall due to " + ::Const.UI.getColorizedEntityName(hasPerk ? actor : ally) + "\'s Shield Sergeant perk");
        mode = "pattern"
        en = "<who:str_tag> retains Shieldwall due to <who2:str_tag>'s Shield Sergeant perk"
        ru = "<who> сохраняет эффект 'Стена щитов' благодаря навыку 'Сержант-щитоносец' персонажа <who2>"
    }
    // FILE: mod_reforged/hooks/skills/effects/smoke_effect.nut
    // FILE: mod_reforged/hooks/skills/effects/swallowed_whole_effect.nut
    {
        en = "Full Belly"
        ru = "Полный живот"
    }
    {
        en = "This character has just devoured another character. The only way to free them is killing this character and slicing its belly open."
        ru = "Этот персонаж только что сожрал другое существо. Единственный способ освободить его - убить этого персонажа и вспороть ему живот."
    }
    // FILE: mod_reforged/hooks/skills/effects/taunted_effect.nut
    {
        en = "This character is taunted by another character and is much more likely to engage and attack them."
        ru = "Этот персонаж спровоцирован противником и, скорее всего, вступит в бой именно с ним."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("[Melee|Concept.MeleeDefense] and [Ranged|Concept.RangeDefense] defenses are reduced by " + ::MSU.Text.colorizePct(resolveFraction) + " of the [$ $|Skill+taunt] [Resolve|Concept.Bravery]")
        mode = "pattern"
        en = "[Melee|Concept.MeleeDefense] and [Ranged|Concept.RangeDefense] defenses are reduced by <v:val_tag> of the [$ $|Skill+taunt] [Resolve|Concept.Bravery]"
        ru = "Защита в [ближнем|Concept.MeleeDefense] и [дальнем|Concept.RangeDefense] бою уменьшаются на <v> от [решимости|Concept.Bravery] [провокатора|Skill+taunt]."
    }
    {
        // text = "This character has been taunted by " + ::MSU.Text.colorNegative(this.getTauntSource().getName())
        mode = "pattern"
        en = "This character has been taunted by <name:str_tag>"
        ru = "Этот персонаж был спровоцирован противником <name>"
    }
    // FILE: mod_reforged/hooks/skills/perks/perk_battle_forged.nut
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Ignore " + ::MSU.Text.colorPositive(reachIgnore) + " [Reach Disadvantage|Concept.ReachAdvantage] when attacking")
        mode = "pattern"
        en = "Ignore <v:val_tag> [Reach Disadvantage|Concept.ReachAdvantage] when attacking"
        ru = "Игнорирует <v> [недостатка досягаемости|Concept.ReachDisadvantage] при атаке"
    }
    // FILE: mod_reforged/hooks/skills/perks/perk_inspiring_presence.nut
    {
        en = "This character has an inspiring presence on the battlefield."
        ru = "Этот персонаж вдохновляет других на поле боя."
    }
    {
        en = "Allies who start their [turn|Concept.Turn] adjacent to this character when they are [engaged|Concept.ZoneOfControl] in melee or are adjacent to an ally [engaged|Concept.ZoneOfControl] in melee will gain the [$ $|Skill+rf_inspiring_presence_buff_effect] effect"
        ru = "Союзники, начинающие свой [ход|Concept.Turn] рядом с этим персонажем, получают эффект [вдохновлён|Skill+rf_inspiring_presence_buff_effect], если он [вовлечён|Concept.ZoneOfControl] в ближний бой, или если сами союзники стоящие рядом с этим персонажем [вовлечены|Concept.ZoneOfControl] в ближний бой."
    }
    {
        en = "Only same faction members are considered allies for this [perk|Concept.Perk]"
        ru = "Только члены той же фракции считаются союзниками для этого [навыка|Concept.Perk]"
    }
    // FILE: mod_reforged/hooks/skills/perks/perk_mastery_cleaver.nut
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Inflicts additional [$ $|Skill+bleeding_effect] due to " + ::Reforged.NestedTooltips.getNestedPerkName(this) + " when dealing at least " + ::MSU.Text.color(::Const.UI.Color.DamageValue, ::Const.Combat.MinDamageToApplyBleeding) + " damage to [Hitpoints|Concept.Hitpoints]")
        mode = "pattern"
        en = "Inflicts additional [$ $|Skill+bleeding_effect] due to <perk:tag> when dealing at least <v:val_tag> damage to [Hitpoints|Concept.Hitpoints]"
        ru = "Благодаря навыку <perk> накладывает дополнительный уровень эффекта [$ $|Skill+bleeding_effect] при нанесении не менее <v> урона по [ОЗ|Concept.Hitpoints]"
    }
    // FILE: mod_reforged/hooks/skills/perks/perk_mastery_hammer.nut
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Applies the [$ $|Skill+rf_dented_armor_effect] effect on hitting an armor piece with at least " + this.m.MinArmorToDent + " maximum durability")
        mode = "pattern"
        en = "Applies the [$ $|Skill+rf_dented_armor_effect] effect on hitting an armor piece with at least <n:int> maximum durability"
        ru = "Накладывает эффект [$ $|Skill+rf_dented_armor_effect] при попадании в броню с максимальной прочностью не менее <n>"
    }
    // FILE: mod_reforged/hooks/skills/perks/perk_mastery_spear.nut
    {
        en = "This character has mastered the art of fighting with the spear allowing him to perform an extra attack once per [turn|Concept.Turn]."
        ru = "Этот персонаж овладел искусством боя с копьём, что позволяет ему совершать дополнительную атаку раз в [ход|Concept.Turn]."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("The next piercing spear attack costs " + ::MSU.Text.colorPositive("0") + " [Action Points|Concept.ActionPoints] and builds " + ::MSU.Text.colorizeMult(this.m.FatigueCostMultMult, {InvertColor = true}) + " less [Fatigue|Concept.Fatigue]")
        mode = "pattern"
        en = "The next piercing spear attack costs <v:val_tag> [Action Points|Concept.ActionPoints] and builds <v2:val_tag> less [Fatigue|Concept.Fatigue]"
        ru = "Следующая колющая атака копьём потратит <v> [ОД|Concept.ActionPoints] и на <v2> меньше [выносливости|Concept.Fatigue]"
    }
    {
        // text = "Will expire upon switching your weapon or moving" + (maxTilesAllowed == 0 ? "" : " more than " + maxTilesAllowed + " tile(s)")
        en = "Will expire upon switching your weapon or moving"
        ru = "Пропадёт при смене оружия или перемещении"
    }
    // FILE: mod_reforged/hooks/skills/perks/perk_mastery_throwing.nut
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(actor) + " has stunned " + ::Const.UI.getColorizedEntityName(_targetEntity) + " for " + effect.m.TurnsLeft + " turn");
        plural = "n"
        en = "<who:str_tag> has stunned <foe:str_tag> for <n:int> turn"
        n1 = "<who> оглушает противника <foe> на <n> ход"
        n2 = "<who> оглушает противника <foe> на <n> хода"
        n5 = "<who> оглушает противника <foe> на <n> ходов"
    }
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(actor) + " has staggered " + ::Const.UI.getColorizedEntityName(_targetEntity) + " for " + effect.m.TurnsLeft + " turn");
        plural = "n"
        en = "<who:str_tag> has staggered <foe:str_tag> for <n:int> turn"
        n1 = "<who> ошеломляет противника <foe> на <n> ход"
        n2 = "<who> ошеломляет противника <foe> на <n> хода"
        n5 = "<who> ошеломляет противника <foe> на <n> ходов"
    }
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(actor) + " has impaled " + ::Const.UI.getColorizedEntityName(_targetEntity) + " for " + effect.m.TurnsLeft + " turns");
        plural = "n"
        en = "<who:str_tag> has impaled <foe:str_tag> for <n:int> turns"
        n1 = "<who> пронзает противника <foe> на <n> ход"
        n2 = "<who> пронзает противника <foe> на <n> хода"
        n5 = "<who> пронзает противника <foe> на <n> ходов"
    }
    // FILE: mod_reforged/hooks/skills/perks/perk_nimble.nut
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Damage to [Hitpoints|Concept.Hitpoints] from attacks is reduced by " + ::MSU.Text.colorPositive((100-hpBonus) + "%"))
        mode = "pattern"
        en = "Damage to [Hitpoints|Concept.Hitpoints] from attacks is reduced by <v:val_tag>"
        ru = "Урон по [ОЗ|Concept.Hitpoints] от атак противников уменьшается на <v>"
    }
    {
        // text = "Damage to armor from attacks is reduced by " + ::MSU.Text.colorPositive((100-armorBonus) + "%")
        mode = "pattern"
        en = "Damage to armor from attacks is reduced by <v:val_tag>"
        ru = "Урон по броне от атак противников уменьшается на <v>"
    }
    {  // noqa: unmatched
        // text = ::MSU.Text.colorNegative("This character\'s body and head armor are too heavy to gain any benefit from " + this.m.Name)
        mode = "pattern"
        en = "<o:tag>This character's body and head armor are too heavy to gain any benefit from <perk:str><c:tag>"
        ru = "<o>Доспех и шлем этого персонажа слишком тяжелы, чтобы получить пользу от навыка '<perk:t?>'<c>"
    }
    // en = "<::MSU.Text.colorNegative(This character's body and head armor are too heavy to gain any benefit from  + this.m.Name)>"
    {
        en = "Ignore 1 [Reach Disadvantage|Concept.ReachAdvantage] when attacking a target with lower [Initiative|Concept.Initiative] than yours"
        ru = "Игнорирует единицу [недостатка досягаемости|Concept.ReachAdvantage] при атаке цели с более низкой [инициативой|Concept.Initiative], чем у персонажа."
    }
    {  // noqa: unmatched
        // text = ::MSU.Text.colorPositive("Effective Hitpoints: ") + currHPString + " / " + maxHPString
        mode = "pattern"
        en = "<o:tag>Effective Hitpoints: <c:tag><v:int> / <v2:int>"
        ru = "<o>Эффективные ОЗ: <c><v> / <v2>"
    }
    // en = "<::MSU.Text.colorPositive(Effective Hitpoints: ) + currHPString> / <maxHPString>"
    {
        // text = format("The effectiveness drops above combined head and body armor weight of %i (Current: %i)", this.getStaminaModifierThreshold(), -actor.getItems().getStaminaModifier([::Const.ItemSlot.Body, ::Const.ItemSlot.Head]))
        mode = "pattern"
        en = "The effectiveness drops above combined head and body armor weight of <n:int> (Current: <n2:int>)"
        ru = "Действует слабее, если шлем и доспех вместе весят больше <n> (сейчас: <n2>)"
    }
    // FILE: mod_reforged/hooks/skills/perks/perk_nine_lives.nut
    // FILE: mod_reforged/hooks/skills/racial/alp_racial.nut
    {
        // text = ::MSU.Text.colorNegative("50%") + " less melee piercing damage received"
        mode = "pattern"
        en = "<v:val_tag> less melee piercing damage received"
        ru = "На <v> меньше колющего урона в ближнем бою"
    }
    {
        // text = ::MSU.Text.colorNegative("66%") + " less ranged piercing and ranged blunt damage received"
        mode = "pattern"
        en = "<v:val_tag> less ranged piercing and ranged blunt damage received"
        ru = "На <v> меньше колющего и дробящего урона в дальнем бою"
    }
    {
        // text = ::MSU.Text.colorNegative("66%") + " less cutting damage received from dogs and wolves"
        mode = "pattern"
        en = "<v:val_tag> less cutting damage received from dogs and wolves"
        ru = "На <v> меньше режущего урона от собак и волков"
    }
    {
        en = "Whenever this character receives damage to [Hitpoints|Concept.Hitpoints], teleport all Alps to new random locations close to enemies"
        ru = "Когда этот персонаж получает урон по [ОЗ|Concept.Hitpoints], все альпы переносятся в новые случайные места рядом с врагами"
    }
    {
        en = "Not affected by [$ $|Skill+night_effect]"
        ru = "Не подвержен эффекту [$ $|Skill+night_effect]"
    }
    {
        en = "Immune to [$ $|Skill+bleeding_effect]"
        ru = "Невосприимчив к эффекту [$ $|Skill+bleeding_effect]"
    }
    {
        en = "Immune to Poison"
        ru = "Невосприимчив к яду"
    }
    {
        en = "Immune to being knocked back or grabbed"
        ru = "Нельзя отбросить или подтянуть"
    }
    {
        en = "Immune to being [$ $|Skill+disarmed_effect]"
        ru = "Невосприимчив к эффекту [$ $|Skill+disarmed_effect]"
    }
    // FILE: mod_reforged/hooks/skills/racial/champion_racial.nut
    {
        // text = ::MSU.Text.colorPositive("15%") + " more damage dealt"
        mode = "pattern"
        en = "<v:val_tag> more damage dealt"
        ru = "+<v> к наносимому урону"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorPositive("15%") + " more [Melee Skill|Concept.MeleeSkill]")
        mode = "pattern"
        en = "<v:val_tag> more [Melee Skill|Concept.MeleeSkill]"
        ru = "+<v> к [навыку ближнего боя|Concept.MeleeSkill]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorPositive("15%") + " more [Ranged Skill|Concept.RangeSkill]")
        mode = "pattern"
        en = "<v:val_tag> more [Ranged Skill|Concept.RangeSkill]"
        ru = "+<v> к [навыку дальнего боя|Concept.RangeSkill]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorPositive(::Math.floor((this.getDefenseMultiplier() - 1.0) * 100) + "%") + " more [Melee Defense|Concept.MeleeDefense]")
        mode = "pattern"
        en = "<v:val_tag> more [Melee Defense|Concept.MeleeDefense]"
        ru = "+<v> к [защите в ближнем бою|Concept.MeleeDefense]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorPositive(::Math.floor((this.getDefenseMultiplier() - 1.0) * 100) + "%") + " more [Ranged Defense|Concept.RangeDefense]")
        mode = "pattern"
        en = "<v:val_tag> more [Ranged Defense|Concept.RangeDefense]"
        ru = "+<v> к [защите в дальнем бою|Concept.RangeDefense]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorPositive(::Math.floor((this.getHitpointMult() - 1.0) * 100) + "%") + " more Maximum [Hitpoints|Concept.Hitpoints]")
        mode = "pattern"
        en = "<v:val_tag> more Maximum [Hitpoints|Concept.Hitpoints]"
        ru = "+<v> к максимуму [ОЗ|Concept.Hitpoints]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorPositive("50%") + " more Maximum [Fatigue|Concept.Fatigue]")
        mode = "pattern"
        en = "<v:val_tag> more Maximum [Fatigue|Concept.Fatigue]"
        ru = "+<v> к [выносливости|Concept.MaximumFatigue]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorPositive("50%") + " more [Resolve|Concept.Bravery]")
        mode = "pattern"
        en = "<v:val_tag> more [Resolve|Concept.Bravery]"
        ru = "+<v> к [решимости|Concept.Bravery]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorPositive("15%") + " more [Initiative|Concept.Initiative]")
        mode = "pattern"
        en = "<v:val_tag> more [Initiative|Concept.Initiative]"
        ru = "+<v> к [инициативе|Concept.Initiative]"
    }
    // FILE: mod_reforged/hooks/skills/racial/flesh_golem_racial.nut
    {
        en = "Flesh Golem"
        ru = "Мясной голем"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorizeMultWithText(this.m.InjuryThresholdMult) + " [Injury Threshold|Concept.InjuryThreshold]")
        mode = "pattern"
        en = "<v:val_tag> <w:word> [Injury Threshold|Concept.InjuryThreshold]"
        ru = "<w:fs><v> к [порогу нанесения травмы|Concept.InjuryThreshold]"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "0% <w:word> [Injury Threshold|Concept.InjuryThreshold]"
        ru = "<w:fs>0% к [порогу нанесения травмы|Concept.InjuryThreshold]"
    }
    {  // noqa: unmatched
        // text = "Moving costs " + ::MSU.Text.colorizeValue(this.m.MovementAPCostModifier, {AddSign = true, InvertColor = true}) + ::Reforged.Mod.Tooltips.parseString(" [Action Points|Concept.ActionPoints] per tile")
        mode = "pattern"
        en = "Moving costs <v:val_tag> <o:tag>Action Points<c:tag> per tile"
        ru = "Перемещение затрачивает <v> <o>ОД<c> за клетку"
    }
    // en = "Moving costs <::MSU.Text.colorizeValue(this.m.MovementAPCostModifier, {AddSign=true, InvertColor=true}) + ::Reforged.Mod.Tooltips.parseString( [Action Points|Concept.ActionPoints] per tile)>"
    // FILE: mod_reforged/hooks/skills/racial/ghost_racial.nut
    {
        // text = ::Reforged.Mod.Tooltips.parseString("When being attacked, gain " + ::MSU.Text.colorPositive("+10") + " [Melee Defense|Concept.MeleeDefense] and [Ranged Defense|Concept.RangeDefense] for each tile between you and the attacker")
        mode = "pattern"
        en = "When being attacked, gain <v:val_tag> [Melee Defense|Concept.MeleeDefense] and [Ranged Defense|Concept.RangeDefense] for each tile between you and the attacker"
        ru = "При атаке на персонажа он получает <v> к [защите в ближнем бою|Concept.MeleeDefense] и [защите в дальнем бою|Concept.RangeDefense] за каждую клетку между ним и атакующим"
    }
    {
        en = "Immune to fire"
        ru = "Невосприимчив к огню"
    }
    {
        en = "Immune to being [rooted|Concept.Rooted]"
        ru = "Нельзя [обездвижить|Concept.Rooted]"
    }
    {
        en = "Immune to being [$ $|Skill+stunned_effect]"
        ru = "Невосприимчив к эффекту [$ $|Skill+stunned_effect]"
    }
    {
        en = "Not affected by [Morale|Concept.Morale]"
        ru = "Не подвержен влиянию [боевого духа|Concept.Morale]"
    }
    // FILE: mod_reforged/hooks/skills/racial/golem_racial.nut
    {
        en = "Golem"
        ru = "Голем"
    }
    {
        // text = ::MSU.Text.colorNegative("90%") + " less fire damage received"
        mode = "pattern"
        en = "<v:val_tag> less fire damage received"
        ru = "На <v> меньше урона от огня"
    }
    {
        en = "Cannot receive hits to the head"
        ru = "Нельзя попасть в голову"
    }
    // FILE: mod_reforged/hooks/skills/racial/grand_diviner_racial.nut
    {
        // text = ::Reforged.Mod.Tooltips.parseString("[$ $|Skill+censer_castigate_skill] and [$ $|Skill+censer_strike] cost " + ::MSU.Text.colorizeValue(this.m.APAdjust, {AddSign = true, InvertColor = true}) + " [Action Points|Concept.ActionPoints]")
        mode = "pattern"
        en = "[$ $|Skill+censer_castigate_skill] and [$ $|Skill+censer_strike] cost <v:val_tag> [Action Points|Concept.ActionPoints]"
        ru = "Умения [Бичевание|Skill+censer_castigate_skill] и [Удар кадилом|Skill+censer_strike] затрачивают <v> [ОД|Concept.ActionPoints]"
    }
    // FILE: mod_reforged/hooks/skills/racial/lindwurm_racial.nut
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Upon receiving a hit from an adjacent enemy that deals at least " + ::MSU.Text.colorPositive("11") + " damage to [Hitpoints|Concept.Hitpoints], apply [$ $|Skill+lindwurm_acid_effect] to them")
        mode = "pattern"
        en = "Upon receiving a hit from an adjacent enemy that deals at least <v:val_tag> damage to [Hitpoints|Concept.Hitpoints], apply [$ $|Skill+lindwurm_acid_effect] to them"
        ru = "Получив от врага на соседней клетке не менее <v> урона по [ОЗ|Concept.Hitpoints], накладывает на него [$ $|Skill+lindwurm_acid_effect]"
    }
    // FILE: mod_reforged/hooks/skills/racial/schrat_racial.nut
    {
        // if (this.getContainer().getActor().isArmedWithShield()) return (this.skill.getName() + " (Shielded)");
        mode = "pattern"
        en = "<n:str> (Shielded)"
        ru = "<n:t?> (защищён щитом)"
    }
    {
        // text = ::MSU.Text.colorNegative("75%") + " less ranged piercing damage received"
        mode = "pattern"
        en = "<v:val_tag> less ranged piercing damage received"
        ru = "На <v> меньше колющего урона в дальнем бою"
    }
    {
        // text = ::MSU.Text.colorPositive("100%") + " more burning damage received"
        mode = "pattern"
        en = "<v:val_tag> more burning damage received"
        ru = "На <v> больше урона от горения"
    }
    {
        // text = ::MSU.Text.colorNegative("70%") + " reduced damage received while this character is shielded"
        mode = "pattern"
        en = "<v:val_tag> reduced damage received while this character is shielded"
        ru = "-<v> к получаемому урону, пока персонаж защищён щитом"
    }
    // FILE: mod_reforged/hooks/skills/racial/serpent_racial.nut
    {
        en = "This character is a serpent"
        ru = "Этот персонаж - аспид."
    }
    {
        // text = ::MSU.Text.colorNegative("33%") + " less burning damage received"
        mode = "pattern"
        en = "<v:val_tag> less burning damage received"
        ru = "Получает на <v> меньше урона от огня"
    }
    // FILE: mod_reforged/hooks/skills/racial/skeleton_racial.nut
    {
        en = "Skeleton"
        ru = "Скелет"
    }
    {
        en = "Cannot receive [temporary injuries|Concept.InjuryTemporary]"
        ru = "Не получает [временные травмы|Concept.InjuryTemporary]"
    }
    // FILE: mod_reforged/hooks/skills/racial/spider_racial.nut
    {
        // text = ::Reforged.Mod.Tooltips.parseString("[Resolve|Concept.Bravery] is increased by " + ::MSU.Text.colorPositive("+3") + " for every other ally on the battlefield of the same faction")
        mode = "pattern"
        en = "[Resolve|Concept.Bravery] is increased by <v:val_tag> for every other ally on the battlefield of the same faction"
        ru = "<v> к [решимости|Concept.Bravery] за каждого союзника той же фракции на поле боя"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("When attacking a [$ $|Skill+web_effect] target, the damage that ignores armor is increased by " + ::MSU.Text.colorPositive("100%"))
        mode = "pattern"
        en = "When attacking a [$ $|Skill+web_effect] target, the damage that ignores armor is increased by <v:val_tag>"
        ru = "При атаке цели под эффектом [$ $|Skill+web_effect] урон, игнорирующий броню, увеличен на <v>"
    }
    // FILE: mod_reforged/hooks/skills/racial/unhold_racial.nut
    {
        // text = ::Reforged.Mod.Tooltips.parseString("At the start of each [turn|Concept.Turn], this character heals by " + ::MSU.Text.colorPositive("15%") + " of Maximum [Hitpoints|Concept.Hitpoints]")
        mode = "pattern"
        en = "At the start of each [turn|Concept.Turn], this character heals by <v:val_tag> of Maximum [Hitpoints|Concept.Hitpoints]"
        ru = "В начале каждого [хода|Concept.Turn] персонаж восстанавливает <v> от максимума [ОЗ|Concept.Hitpoints]"
    }
    // en = "few"
    {
        // text = ::Reforged.Mod.Tooltips.parseString("[Turn|Concept.Turn] order is determined with " + ::MSU.Text.colorPositive("+40") + " [Initiative|Concept.Initiative] during the first " + roundsForInitiativeBonus + " [rounds|Concept.Round]")
        plural = "n"
        en = "[Turn|Concept.Turn] order is determined with <v:val_tag> [Initiative|Concept.Initiative] during the first <n:int> [rounds|Concept.Round]"
        n1 = "Очерёдность [ходов|Concept.Turn] определяется с <v> к [инициативе|Concept.Initiative] в первый <n> [раунд|Concept.Round]"
        n2 = "Очерёдность [ходов|Concept.Turn] определяется с <v> к [инициативе|Concept.Initiative] в первые <n> [раунда|Concept.Round]"
        n5 = "Очерёдность [ходов|Concept.Turn] определяется с <v> к [инициативе|Concept.Initiative] в первые <n> [раундов|Concept.Round]"
    }
    {
        en = "Immune to being disarmed"
        ru = "Нельзя обезоружить"
    }
    {
        en = "Immune to being [$ $|Skill+rotation]"
        ru = "Нельзя переставить умением [$ $|Skill+rotation]"
    }
    {
        // this.m.Name = "Armored " + this.m.Name;
        mode = "pattern"
        en = "Armored <n:str>"
        ru = "<n:t?> в броне"
    }
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(actor) + " had some of his bleeding wounds close");
        mode = "pattern"
        en = "<who:str_tag> had some of his bleeding wounds close"
        ru = "<who> излечивает несколько кровоточащих ран"
    }
    // FILE: mod_reforged/hooks/skills/racial/vampire_racial.nut
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Heal " + ::MSU.Text.colorPositive("100%") + " of [Hitpoint|Concept.Hitpoints] damage inflicted on enemies")
        mode = "pattern"
        en = "Heal <v:val_tag> of [Hitpoint|Concept.Hitpoints] damage inflicted on enemies"
        ru = "Восстанавливает [ОЗ|Concept.Hitpoints] в размере <v> от урона, нанесённого врагам по [ОЗ|Concept.Hitpoints]"
    }
    // FILE: mod_reforged/hooks/skills/skill.nut
    {
        // ret[index].text = ::MSU.Text.colorNegative((::Const.Combat.LevelDifferenceToHitMalus * (_targetTile.Level - this.m.Container.getActor().getTile().Level)) + "% ") + " Height Disadvantage";
        mode = "pattern"
        en = "<v:val_tag> Height Disadvantage"
        ru = "<v> Цель находится выше"
    }
    {
        // ret[index].text = ::MSU.Text.colorPositive(::Const.Combat.LevelDifferenceToHitBonus + "% ") + " Height Advantage";
        mode = "pattern"
        en = "<v:val_tag> Height Advantage"
        ru = "<v> Цель находится ниже"
    }
    {
        // if (bonus > 0) ret[index].text = ::MSU.Text.colorPositive(bonus + "%") + " Surrounded";
        mode = "pattern"
        en = "<v:val_tag> Surrounded"
        ru = "<v> Окружён"
    }
    {
        // text = ::MSU.Text.colorPositive(bonus + "%") + " Ignores Shield"
        mode = "pattern"
        en = "<v:val_tag> Ignores Shield"
        ru = "<v> Игнорирует щит"
    }
    {
        // text = format("No chance to hit head")
        en = "No chance to hit head"
        ru = "Нет шанса попасть в голову"
    }
    {
        // text = format("%s chance to hit head for %s damage", ::MSU.Text.colorizeValue(headshotChance, {AddPercent = true}), ::MSU.Text.colorizeMultWithText(headshotDamageMult))
        mode = "pattern"
        en = "<v:val_tag> chance to hit head for <v2:val_tag> <w:word> damage"
        ru = "<v> шанс попасть в голову и нанести на <v2> <w:t?> урона"
    }
    {
        // text = format("Hold %s when selecting to %s",
        //     ::Reforged.Mod.ModSettings.getSetting("ConfirmSkillUseKeybind").getValue(),
        //     ::Reforged.Mod.ModSettings.getSetting("ConfirmSkillUse").getValue() ? "use immediately" : "preview usage")
        mode = "pattern"
        en = "Hold <k:str> when selecting to use immediately"
        ru = "Удерживайте <k> при выборе, чтобы применить сразу"
    }
    {
        // text = format("Hold %s when selecting to %s",
        //     ::Reforged.Mod.ModSettings.getSetting("ConfirmSkillUseKeybind").getValue(),
        //     ::Reforged.Mod.ModSettings.getSetting("ConfirmSkillUse").getValue() ? "use immediately" : "preview usage")
        mode = "pattern"
        en = "Hold <k:str> when selecting to preview usage"
        ru = "Удерживайте <k> при выборе, чтобы увидеть предпросмотр"
    }
    // FILE: mod_reforged/hooks/skills/special/double_grip.nut
    {
        en = "With the second hand free, this character can adopt a more versatile fighting style or get a firm double grip on his weapon to inflict additional damage."
        ru = "Поскольку у этого персонажа свободна вторая рука, он может использовать более подвижные боевые стойки либо взять оружие двойным хватом и наносить дополнительный урон."
    }
    {
        // text = ::MSU.Text.colorPositive("+15%") + " damage ignores armor"
        mode = "pattern"
        en = "<v:val_tag> damage ignores armor"
        ru = "<v> к урону, игнорирующему броню"
    }
    {
        // text = ::MSU.Text.colorPositive("+20%") + " chance to hit the head"
        mode = "pattern"
        en = "<v:val_tag> chance to hit the head"
        ru = "<v> к шансу на попадание в голову"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Skills build up " + ::MSU.Text.colorPositive("25%") + " less [Fatigue|Concept.Fatigue]")
        mode = "pattern"
        en = "Skills build up <v:val_tag> less [Fatigue|Concept.Fatigue]"
        ru = "Умения затрачивают на <v> меньше [выносливости|Concept.Fatigue]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Gain " + ::MSU.Text.colorPositive("+10%") + " of your [Initiative|Concept.Initiative] as additional [Melee Defense|Concept.MeleeDefense] and [Ranged Defense|Concept.RangeDefense] against opponents who act after you in a [round|Concept.Round]")
        mode = "pattern"
        en = "Gain <v:val_tag> of your [Initiative|Concept.Initiative] as additional [Melee Defense|Concept.MeleeDefense] and [Ranged Defense|Concept.RangeDefense] against opponents who act after you in a [round|Concept.Round]"
        ru = "Персонаж получает <v> от своей [инициативы|Concept.Initiative] в качестве дополнительной защиты в [ближнем|Concept.MeleeDefense] и [дальнем|Concept.RangeDefense] бою против целей, действующих после него в текущем [ходе боя|Concept.Round]."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorPositive("+1") + " [Reach|Concept.Reach]")
        mode = "pattern"
        en = "<v:val_tag> [Reach|Concept.Reach]"
        ru = "<v> к [досягаемости|Concept.Reach]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Hits that deal at least " + ::MSU.Text.colorDamage(::Const.Combat.MinDamageToApplyBleeding) + " damage to [Hitpoints|Concept.Hitpoints] apply the [$ $|Skill+dazed_effect] effect")
        mode = "pattern"
        en = "Hits that deal at least <v:val_tag> damage to [Hitpoints|Concept.Hitpoints] apply the [$ $|Skill+dazed_effect] effect"
        ru = "Удары, наносящие как минимум <v> урона по [ОЗ|Concept.Hitpoints], накладывают эффект [Выбит дух|Skill+dazed_effect]"
    }
    {
        // return format("%s (%s)", this.m.Name, "Southern Sword");
        mode = "pattern"
        en = "<n:str> (Southern Sword)"
        ru = "<n:t?> (Южный меч)"
    }
    {
        // return format("%s (%s)", this.m.Name, "Fencing Sword");
        mode = "pattern"
        en = "<n:str> (Fencing Sword)"
        ru = "<n:t?> (Фехтовальный меч)"
    }
    // en = "<this.m.Name> (<::Const.Items.getWeaponTypeName(this.m.CurrWeaponType)>)"
    {
        en = "Will expire when [engaged in melee|Concept.ZoneOfControl] with multiple opponents"
        ru = "Пропадёт, если персонаж [связан ближним боем|Concept.ZoneOfControl] с несколькими противниками"
    }
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(actor) + " struck a blow that leaves " + ::Const.UI.getColorizedEntityName(_targetEntity) + " dazed");
        mode = "pattern"
        en = "<who:str_tag> struck a blow that leaves <who2:str_tag> dazed"
        ru = "<who> наносит удар, в результате которого из противника <who2> выбит дух"
    }
    // FILE: mod_reforged/hooks/skills/special/night_effect.nut
    {
        // entry.text = "Has " + ::MSU.Text.colorizeValue(this.m.HitChancePerTile, {AddSign = true, AddPercent = true}) + " chance to hit per tile of distance"
        mode = "pattern"
        en = "Has <v:val_tag> chance to hit per tile of distance"
        ru = "<v> к шансу на попадание за каждую клетку до цели"
    }
    // FILE: mod_reforged/hooks/skills/traits/bleeder_trait.nut
    {
        en = "This character is prone to bleeding and will do so more than most others."
        ru = "У этого персонажа плохо свёртывается кровь, поэтому он сильнее страдает от кровотечения, чем другие."
    }
    {
        // entry.text = ::Reforged.Mod.Tooltips.parseString("The effects of [$ $|Skill+bleeding_effect] are " + ::MSU.Text.colorNegative("doubled"));
        mode = "pattern"
        en = "The effects of [$ $|Skill+bleeding_effect] are <o:tag>doubled<c:tag>"
        ru = "Эффект [Кровотечение|Skill+bleeding_effect] увеличен <o>вдвое<c>"
    }
    // FILE: mod_reforged/hooks/skills/traits/brute_trait.nut
    // FILE: mod_reforged/hooks/skills/traits/disloyal_trait.nut
    {
        // text = ::MSU.Text.colorNegative("100%") + " more chance to desert on low mood"
        mode = "pattern"
        en = "<v:val_tag> more chance to desert on low mood"
        ru = "+<v> к шансу дезертировать при плохом настроении"
    }
    // FILE: mod_reforged/hooks/skills/traits/gluttonous_trait.nut
    {
        // text = "Consumes " + ::MSU.Text.colorNegative("+1") + " food daily"
        mode = "pattern"
        en = "Consumes <v:val_tag> food daily"
        ru = "Потребляет <v> еды в день"
    }
    {
        // text = "Lose " + ::MSU.Text.colorNegative("100%") + " more mood due to going hungry"
        mode = "pattern"
        en = "Lose <v:val_tag> more mood due to going hungry"
        ru = "На <v> быстрее теряет настроение из-за голодания"
    }
    // FILE: mod_reforged/hooks/skills/traits/greedy_trait.nut
    {
        // text = ::MSU.Text.colorNegative("15%") + " more daily wage"
        mode = "pattern"
        en = "<v:val_tag> more daily wage"
        ru = "+<v> к дневному жалованию"
    }
    // FILE: mod_reforged/hooks/skills/traits/impatient_trait.nut
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorizeValue(this.m.InitiativeForTurnOrderAdditional, {AddSign = true}) + " [Initiative|Concept.Initiative] for [turn|Concept.Turn] order")
        mode = "pattern"
        en = "<v:val_tag> [Initiative|Concept.Initiative] for [turn|Concept.Turn] order"
        ru = "<v> к [инициативе|Concept.Initiative] при расчете порядка [ходов|Concept.Turn]"
    }
    // FILE: mod_reforged/hooks/skills/traits/loyal_trait.nut
    {
        // text = ::MSU.Text.colorPositive("50%") + " less chance to desert on low mood"
        mode = "pattern"
        en = "<v:val_tag> less chance to desert on low mood"
        ru = "-<v> к шансу дезертировать при плохом настроении"
    }
    // FILE: mod_reforged/hooks/skills/traits/spartan_trait.nut
    {
        // text = "Lose " + ::MSU.Text.colorPositive("50%") + " less mood due to going hungry"
        mode = "pattern"
        en = "Lose <v:val_tag> less mood due to going hungry"
        ru = "На <v> медленнее теряет настроение из-за голодания"
    }
    // FILE: mod_reforged/hooks/skills/traits/tiny_trait.nut
    {
        // entry.text = ::MSU.Text.colorNegative("10%") + " less melee damage";
        mode = "pattern"
        en = "<v:val_tag> less melee damage"
        ru = "-<v> к наносимому урону в ближнем бою"
    }
    // FILE: mod_reforged/hooks/states/tactical_state.nut
    {
        en = "Paused"
        ru = "Пауза"
    }
    {
        // data.Subheader = "(Press " + ::Reforged.Mod.Keybinds.getKeybind("Tactical_PauseAI").getKeyCombinationsCapitalized() + " to unpause)";
        mode = "pattern"
        en = "(Press <k:str> to unpause)"
        ru = "(Нажмите <k>, чтобы продолжить)"
    }
    // FILE: mod_reforged/hooks/states/world_state.nut
    {
        en = "Cancel"
        ru = "Отмена"
    }
    {  // noqa: unmatched
        // local text = numOther + " other enemy type" + (numOther == 1 ? "" : "s");
        plural = "n"
        en = "<n:int> other enemy type<_:str>"
        n1 = "Ещё <n> вид врагов"
        n2 = "Ещё <n> вида врагов"
        n5 = "Ещё <n> видов врагов"
    }
    // en = "<numOther> other enemy type"
    // en = "<numOther> other enemy types"
    {  // noqa: unmatched
        // lastRow.Name += " and " + text;
        plural = "n"
        en = "<a:str> and <n:int> other enemy type<_:str>"
        n1 = "<a:t?> и ещё <n> вид врагов"
        n2 = "<a:t?> и ещё <n> вида врагов"
        n5 = "<a:t?> и ещё <n> видов врагов"
    }
    // en = " and <text>"
    // FILE: mod_reforged/hooks/ui/screens/tactical/modules/turn_sequence_bar/turn_sequence_bar.nut
    {
        en = "Wait Round"
        ru = "Всем ожидать"
    }
    {
        en = "Have all your characters use 'Wait' on this round?"
        ru = "Использовать 'Ожидание' всеми братьями в этом ходе боя?"
    }
    // FILE: mod_reforged/hooks/ui/screens/tooltip/tooltip_events.nut
    {
        en = "Experience"
        ru = "Опыт"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Characters gain experience in battle and if a character has accumulated sufficient experience, he\'ll [level up|Concept.Level].\n\nExperience is gained upon an enemy\'s death, no matter what caused the death, as long as your company dealt some damage to that enemy, and is proportional to the fraction of the total damage dealt to that enemy by your company. Of this experience, " + (::Const.XP.XPForKillerPct * 100) + "% is shared proportionally between the brothers who did damage. The other " + (100 - ::Const.XP.XPForKillerPct * 100) + "% is shared equally among all members of the company.")
        mode = "pattern"
        en = "Characters gain experience in battle and if a character has accumulated sufficient experience, he'll [level up|Concept.Level].\n\nExperience is gained upon an enemy's death, no matter what caused the death, as long as your company dealt some damage to that enemy, and is proportional to the fraction of the total damage dealt to that enemy by your company. Of this experience, <a:int>% is shared proportionally between the brothers who did damage. The other <b:int>% is shared equally among all members of the company."
        ru = "Персонажи получают опыт в бою. После накопления достаточного количества опыта, персонаж [повышает уровень|Concept.Level].\n\nОпыт зарабатывается при убийстве врагов, независимо от причины их смерти, если ваш отряд нанёс этому врагу хоть какой-либо урон. Опыт пропорционален доле общего урона, нанесённого врагу вашими людьми. Из этого опыта <a>% пропорционально распределяется между братьями, нанесшими урон. Остальные <b>% распределяются поровну между всеми членами отряда."
    }
    {
        // local veteranPerksText = ::Reforged.Config.VeteranPerksLevelStep == 0 ? "no longer gain perk points" : format("gain perk points every %s", ::Reforged.Config.VeteranPerksLevelStep == 1 ? "level" : ::Reforged.Config.VeteranPerksLevelStep + " levels");
        en = "no longer gain perk points"
        ru = "больше не получают очки навыков"
    }
    {
        // local veteranPerksText = ::Reforged.Config.VeteranPerksLevelStep == 0 ? "no longer gain perk points" : format("gain perk points every %s", ::Reforged.Config.VeteranPerksLevelStep == 1 ? "level" : ::Reforged.Config.VeteranPerksLevelStep + " levels");
        en = "gain perk points every level"
        ru = "получают очки навыков каждые уровень"
    }
    {  // noqa: unmatched
        // local veteranPerksText = ::Reforged.Config.VeteranPerksLevelStep == 0 ? "no longer gain perk points" : format("gain perk points every %s", ::Reforged.Config.VeteranPerksLevelStep == 1 ? "level" : ::Reforged.Config.VeteranPerksLevelStep + " levels");
        plural = "k"
        en = "A character's level measures [experience|Concept.Experience] in battle. Characters rise in levels as they gain experience and are able to increase their [attributes|Concept.CharacterAttribute] and gain [perks|Concept.Perk] that make them better at the mercenary profession.\n\nBeyond the <n:int>th level, characters are veterans and gain perk points every <k:int> levels. They can still improve their attributes but the attribute gain per level is small."
        n1 = "Уровень персонажа отображает полученный и накопленный в боях [опыт|Concept.Experience]. Новые уровни позволяют увеличивать [характеристики|Concept.CharacterAttribute] персонажа и получать [навыки|Concept.Perk], благодаря которым персонаж может стать лучше как наёмник.\n\nПосле <n>-го уровня персонажи становятся ветеранами и получают очко навыков каждые <k> уровень. Они по-прежнему могут улучшать свои характеристики, но прирост будет намного меньше."
        n2 = "Уровень персонажа отображает полученный и накопленный в боях [опыт|Concept.Experience]. Новые уровни позволяют увеличивать [характеристики|Concept.CharacterAttribute] персонажа и получать [навыки|Concept.Perk], благодаря которым персонаж может стать лучше как наёмник.\n\nПосле <n>-го уровня персонажи становятся ветеранами и получают очко навыков каждые <k> уровня. Они по-прежнему могут улучшать свои характеристики, но прирост будет намного меньше."
        n5 = "Уровень персонажа отображает полученный и накопленный в боях [опыт|Concept.Experience]. Новые уровни позволяют увеличивать [характеристики|Concept.CharacterAttribute] персонажа и получать [навыки|Concept.Perk], благодаря которым персонаж может стать лучше как наёмник.\n\nПосле <n>-го уровня персонажи становятся ветеранами и получают очко навыков каждые <k> уровней. Они по-прежнему могут улучшать свои характеристики, но прирост будет намного меньше."
    }
    // en = "gain perk points every <::Reforged.Config.VeteranPerksLevelStep> levels"
    {
        en = "Level"
        ru = "Уровень"
    }
    {  // noqa: unmatched
        // text = ::Reforged.Mod.Tooltips.parseString("A character\'s level measures [experience|Concept.Experience] in battle. Characters rise in levels as they gain experience and are able to increase their [attributes|Concept.CharacterAttribute] and gain [perks|Concept.Perk] that make them better at the mercenary profession.\n\nBeyond the " + ::Const.XP.MaxLevelWithPerkpoints + "th level, characters are veterans and " + veteranPerksText + ". They can still improve their attributes but the attribute gain per level is small.")
        mode = "pattern"
        en = "A character's level measures [experience|Concept.Experience] in battle. Characters rise in levels as they gain experience and are able to increase their [attributes|Concept.CharacterAttribute] and gain [perks|Concept.Perk] that make them better at the mercenary profession.\n\nBeyond the <n:int>th level, characters are veterans and gain perk points every level. They can still improve their attributes but the attribute gain per level is small."
        ru = "Уровень персонажа отображает полученный и накопленный в боях [опыт|Concept.Experience]. Новые уровни позволяют увеличивать [характеристики|Concept.CharacterAttribute] персонажа и получать [навыки|Concept.Perk], благодаря которым персонаж может стать лучше как наёмник.\n\nПосле <n>-го уровня персонажи становятся ветеранами и получают очко навыков каждый уровень. Они по-прежнему могут улучшать свои характеристики, но прирост будет намного меньше."
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "A character's level measures [experience|Concept.Experience] in battle. Characters rise in levels as they gain experience and are able to increase their [attributes|Concept.CharacterAttribute] and gain [perks|Concept.Perk] that make them better at the mercenary profession.\n\nBeyond the <n:int>th level, characters are veterans and no longer gain perk points. They can still improve their attributes but the attribute gain per level is small."
        ru = "Уровень персонажа отображает полученный и накопленный в боях [опыт|Concept.Experience]. Новые уровни позволяют увеличивать [характеристики|Concept.CharacterAttribute] персонажа и получать [навыки|Concept.Perk], благодаря которым персонаж может стать лучше как наёмник.\n\nПосле <n>-го уровня персонажи становятся ветеранами и больше не получают очков навыков. Они по-прежнему могут улучшать свои характеристики, но прирост будет намного меньше."
    }
    // en = "A character's level measures [experience|Concept.Experience] in battle. Characters rise in levels as they gain experience and are able to increase their [attributes|Concept.CharacterAttribute] and gain [perks|Concept.Perk] that make them better at the mercenary profession.\n\nBeyond the <::Const.XP.MaxLevelWithPerkpoints>th level, characters are veterans and <veteranPerksText>. They can still improve their attributes but the attribute gain per level is small."
    {
        en = "See also: Morale."
        ru = "См. также: Боевой дух."
    }
    {
        en = "See also: [Morale|Concept.Morale]."
        ru = "См. также: [Боевой дух.|Concept.Morale]"
    }
    {
        // entry.text += ::Reforged.Mod.Tooltips.parseString("\n\nEach point of [current|Concept.CurrentAttribute] defense above " + ::Const.Tactical.Settings.AttributeDefenseSoftCap + " counts as half a point.");
        mode = "pattern"
        en = "\n\nEach point of [current|Concept.CurrentAttribute] defense above <n:int> counts as half a point."
        ru = "\n\nКаждый пункт [текущей|Concept.CurrentAttribute] защиты выше <n> считается за половину."
    }
    {
        // text = "Press " + keys + " to toggle comparison with equipped item"
        mode = "pattern"
        en = "Press <k:str> to toggle comparison with equipped item"
        ru = "Нажмите <k>, чтобы включить или выключить сравнение с надетым предметом"
    }
    {  // noqa: no-word (takes links to skills alone)
        // text = format("%s with %s", ::MSU.Text.colorPositive(entry.ToHit + "%"), ::Reforged.NestedTooltips.getNestedSkillName(entry.ToHitSkill.get(), subjectExtraData));
        mode = "pattern"
        en = "<v:val_tag> with [<s:str>|Skill+<id:str>]"
        ru = "<v> умением [<s>|Skill+<id>]"
    }
    {  // noqa: unmatched
        // text += format("%s with %s%s", ::MSU.Text.colorNegative(entry.ToBeHit + "%"), ::Reforged.NestedTooltips.getNestedSkillName(entry.ToBeHitSkill.get(), "entityId:" + enemy.getID()), overlay.getNextTurnSuffix(enemy));
        mode = "pattern"
        en = "<v:val_tag> with [<s:str>|Skill+<id:str>] (next turn)"
        ru = "<v> умением [<s>|Skill+<id>] (в следующий ход)"
    }
    {  // noqa: unmatched, no-word (takes links to skills alone)
        mode = "pattern"
        en = "<v:val_tag> with [<s:str>|Skill+<id:str>], <v2:val_tag> with [<s2:str>|Skill+<id2:str>]"
        ru = "<v> умением [<s>|Skill+<id>], <v2> умением [<s2>|Skill+<id2>]"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "<v:val_tag> with [<s:str>|Skill+<id:str>], <v2:val_tag> with [<s2:str>|Skill+<id2:str>] (next turn)"
        ru = "<v> умением [<s>|Skill+<id>], <v2> умением [<s2>|Skill+<id2>] (в следующий ход)"
    }
    // en = "<::MSU.Text.colorNegative(entry.ToBeHit + %)> with <::Reforged.NestedTooltips.getNestedSkillName(entry.ToBeHitSkill.get(), entityId: + enemy.getID())><overlay.getNextTurnSuffix(enemy)>"
    {
        // text = format("Chances %s and %s:", ::MSU.Text.colorPositive("to hit"), ::MSU.Text.colorNegative("to be hit"))
        mode = "pattern"
        en = "Chances <o:tag>to hit<c:tag> and <o2:tag>to be hit<c2:tag>:"
        ru = "Шанс <o>на попадание<c> и <o2>на получение удара<c2>:"
    }
    {
        // text = "Opponents with a hit chance of " + ::MSU.Text.colorNegative(collapseThreshold + "%") + " or less"
        mode = "pattern"
        en = "Opponents with a hit chance of <v:val_tag> or less"
        ru = "Противники с шансом попасть <v> или меньше"
    }
    {  // noqa: unmatched
        // text = ::MSU.Text.colorNegative(_attack.Hitchance + "%") + " chance to hit with " + ::Reforged.Mod.Tooltips.parseString(::Reforged.NestedTooltips.getNestedSkillName(_attack.Skill.get(), "entityId:" + _actor.getID()))
        mode = "pattern"
        en = "<v:val_tag> chance to hit with <o:tag><n:str><c:tag>"
        ru = "<v> шанс попасть умением <o><n><c>"
    }
    // en = "<::MSU.Text.colorNegative(_attack.Hitchance + %)> chance to hit with <::Reforged.Mod.Tooltips.parseString(::Reforged.NestedTooltips.getNestedSkillName(_attack.Skill.get(), entityId: + _actor.getID()))>"
    {
        en = "Will be [attacked on movement|Concept.ZoneOfControl] by:"
        ru = "Будет [атакован при перемещении|Concept.ZoneOfControl] следующими врагами:"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Evading these attacks builds " + ::MSU.Text.colorizeValue(_snapshot.ZOCFatigue, {InvertColor = true}) + " [Fatigue|Concept.Fatigue]")
        mode = "pattern"
        en = "Evading these attacks builds <v:val_tag> [Fatigue|Concept.Fatigue]"
        ru = "Уклонение от этих атак затрачивает <v> [выносливость|Concept.Fatigue]"
    }
    {
        // text = ::MSU.Text.colorNegative("Will be attacked on arrival by:"),
        mode = "pattern"
        en = "<o:tag>Will be attacked on arrival by:<c:tag>"
        ru = "<o>Будет атакован по прибытии:<c>"
    }
    {
        // text = "Fatigue Recovery: " + ::MSU.Text.colorizeValue(c.getFatigueRecoveryRate(), {AddSign = true})
        mode = "pattern"
        en = "Fatigue Recovery: <v:val_tag>"
        ru = "Восстановление выносливости: <v>"
    }
    {
        // text = "Item Weight: " + ::MSU.Text.colorNegative(::Math.abs(-1 * entity.getItems().getStaminaModifier()))
        mode = "pattern"
        en = "Item Weight: <v:val_tag>"
        ru = "Вес предмета: <v>"
    }
    {  // noqa: unmatched
        // text = ::Reforged.Mod.Tooltips.parseString("[Ignore when attacking|Concept.ReachIgnoreOffensive]: ") + ::MSU.Text.colorizeValue(entity.getCurrentProperties().OffensiveReachIgnore)
        mode = "pattern"
        en = "<o:tag>Ignore when attacking<c:tag>: <v:val_tag>"
        ru = "<o>Игнорируется при атаке<c>: <v>"
    }
    {  // noqa: unmatched (a zero has no color)
        mode = "pattern"
        en = "<o:tag>Ignore when attacking<c:tag>: 0"
        ru = "<o>Игнорируется при атаке<c>: 0"
    }
    // en = "<::Reforged.Mod.Tooltips.parseString([Ignore when attacking|Concept.ReachIgnoreOffensive]: ) + ::MSU.Text.colorizeValue(entity.getCurrentProperties().OffensiveReachIgnore)>"
    {  // noqa: unmatched
        // text = ::Reforged.Mod.Tooltips.parseString("[Ignore when defending|Concept.ReachIgnoreDefensive]: ") + ::MSU.Text.colorizeValue(entity.getCurrentProperties().DefensiveReachIgnore)
        mode = "pattern"
        en = "<o:tag>Ignore when defending<c:tag>: <v:val_tag>"
        ru = "<o>Игнорируется при защите<c>: <v>"
    }
    {  // noqa: unmatched (a zero has no color)
        mode = "pattern"
        en = "<o:tag>Ignore when defending<c:tag>: 0"
        ru = "<o>Игнорируется при защите<c>: 0"
    }
    // en = "<::Reforged.Mod.Tooltips.parseString([Ignore when defending|Concept.ReachIgnoreDefensive]: ) + ::MSU.Text.colorizeValue(entity.getCurrentProperties().DefensiveReachIgnore)>"
    {
        // text = "Base: " + ::MSU.Text.colorizeValue(baseValue, {AddSign = baseValue < 0})
        mode = "pattern"
        en = "Base: <v:val_tag>"
        ru = "Базовое значение: <v>"
    }
    {  // noqa: unmatched (a zero has no color)
        en = "Base: 0"
        ru = "Базовое значение: 0"
    }
    {
        // text = "Modifier: " + ::MSU.Text.colorizeValue(currentValue - baseValue, {AddSign = true})
        mode = "pattern"
        en = "Modifier: <v:val_tag>"
        ru = "Модификатор: <v>"
    }
    {  // noqa: unmatched (a zero has no color)
        en = "Modifier: 0"
        ru = "Модификатор: 0"
    }
    // FILE: mod_reforged/inherit_helper.nut
    // en = "throw"
    {
        en = "Throw"
        ru = "Бросок"
    }
    {
        en = "Sling"
        ru = "Бросок пращой"
        fins = "пращой"
    }
    {
        // text = "Has a range of " + ::MSU.Text.colorPositive(this.getMaxRange()) + " tiles on even ground, more if slinging downhill"
        plural = "v"
        en = "Has a range of <v:val_tag> tiles on even ground, more if slinging downhill"
        n1 = "Дальность: <v> клетка на ровной местности, больше при броске с возвышенности"
        n2 = "Дальность: <v> клетки на ровной местности, больше при броске с возвышенности"
        n5 = "Дальность: <v> клеток на ровной местности, больше при броске с возвышенности"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorNegative("Can not be used because this character is [engaged in melee|Concept.ZoneOfControl]"))
        mode = "pattern"
        en = "<o:tag>Can not be used because this character is [engaged in melee|Concept.ZoneOfControl]<c:tag>"
        ru = "<o>Нельзя использовать, так как персонаж [вовлечён в ближний бой|Concept.ZoneOfControl]<c>"
    }
    // FILE: mod_reforged/mod_conflicts.nut
    {
        en = "15 or 27 roster limit for all scenarios is incompatible with Reforged. It overwrites various vanilla files and has not been updated in many years. Use Origin Customizer by NgGH707 instead from https://www.nexusmods.com/battlebrothers/mods/445"
        ru = "Мод '15 or 27 roster limit for all scenarios' несовместим с 'Reforged'. Этот мод перезаписывает различные файлы оригинальной игры и не обновлялся много лет. Вместо него используйте мод 'Origin Customizer' от NgGH707 с сайта https://www.nexusmods.com/battlebrothers/mods/445"
    }
    {
        en = "Better Combat Log is incompatible with Reforged as it overwrites functions in the actor class that break Reforged behavior. For a compatible mod that shows morale checks in the combat log use MoraleCheck Log by UnauthorizedShell from https://www.nexusmods.com/battlebrothers/mods/663"
        ru = "Мод 'Better Combat Log' несовместим с 'Reforged', так как он перезаписывает функции в классе персонажей, нарушая работу 'Reforged'. Для отображения проверок боевого духа в журнале боя, используйте 'MoraleCheck Log' от UnauthorizedShell: https://www.nexusmods.com/battlebrothers/mods/663"
    }
    {
        en = "Detailed Status Effects is incompatible with Reforged. Reforged has its own tactical tooltip which shows the detailed information via nested tooltips."
        ru = "'Detailed Status Effects' не совместим с 'Reforged'. имеет собственную тактическую подсказку, которая показывает подробную информацию с помощью вложенных всплывающих подсказок."
    }
    {
        en = "mod_numbers is incompatible with Reforged. Causes enemies to have wrong names. Use More Indirect Numeral Adjectives by UnauthorizedShell instead."
        ru = "'mod_numbers' не совместим с 'Reforged'. Враги получают неправильные имена. Вместо этого используйте 'More Indirect Numeral Adjectives' от UnauthorizedShell."
    }
    {
        en = "Show Enemy Stats is not compatible with Reforged. A similar feature is already included in Reforged."
        ru = "'Show Enemy Stats' не совместим с 'Reforged'. Аналогичные функции уже включены в 'Reforged'."
    }
    {
        en = "Smart Recruiter is not compatible with Reforged. Use Clever Recruiter by Enduriel instead."
        ru = "'Smart Recruiter' не совместим с 'Reforged'. Вместо него используйте 'Clever Recruiter' от Enduriel."
    }
    {
        en = "Uncapped Levels and Perk Points is incompatible with Reforged. In Reforged the maximum player level is uncapped."
        ru = "'Uncapped Levels' и Perk Points не совместимы с 'Reforged'. В 'Reforged' максимальный уровень не ограничен."
    }
    {
        en = "tnf_tryout is incompatible with Reforged. Use Clever Recruiter by Enduriel instead."
        ru = "tnf_tryout не совместим с 'Reforged'. Вместо него используйте 'Clever Recruiter' от Enduriel."
    }
    {
        en = "You have extra Reforged core files in your data folder. Delete the extra ones and keep the latest version only."
        ru = "В папке Data есть дополнительные файлы Reforged core. Удалите лишние файлы и сохраните только последнюю версию."
    }
    {
        en = "You have extra Reforged assets files in your data folder. Delete the extra ones and keep the latest version only."
        ru = "В папке Data есть дополнительные файлы Reforged assets. Удалите лишние файлы и сохраните только последнюю версию."
    }
    // FILE: mod_reforged/msu_systems/mod_settings.nut
    // Choices of the settings are translated in labels.js
    {
        en = "General"
        ru = "Общие"
    }
    {
        en = "Misc"
        ru = "Разное"
    }
    {
        en = "One Ingredient Available"
        ru = "Есть хотя бы один ингредиент"
    }
    {
        en = "Always"
        ru = "Всегда"
    }
    {
        en = "All Ingredients Available"
        ru = "Есть все ингредиенты"
    }
    {
        en = "Vanilla"
        ru = "Как в оригинале"
    }
    {
        en = "Blueprints Visible When"
        ru = "Отображать рецепты, когда:"
    }
    {
        en = "Crafting Recipes in the Taxidermist will be displayed when this condition is met.\nNote that individual Blueprints (like Snake Oil) may still have custom rules preventing them from being shown.\n\n'Vanilla' means that the visibility behavior is unchanged from how it works in the base game."
        ru = "Рецепты ремесел у таксидермиста будут отображаться при выполнении выбранного условия.\nОбратите внимание, что отдельные рецепты (например, Змеиное масло) могут иметь особые правила, запрещающие их отображение.\n\n'Vanilla' означает, что поведение видимости не изменится по сравнению с тем, как оно работает в базовой игре."
    }
    {
        en = "Confirm Skill Use"
        ru = "Подтвердить использование умений"
    }
    {
        en = "If enabled, skills that are normally used immediately (e.g. Shieldwall, Rally) will instead require you to target your character. This allows you to preview Action Point and Fatigue costs and the predicted affordability of other skills. Hold the 'Confirm Skill Use' key (default Ctrl) to bypass this and use the skill immediately.\n\nIf disabled, these skills are used immediately as in vanilla, but the keybind can be used to preview them and require confirmation."
        ru = "Если включено, то умения, которые обычно используются мгновенно (например, 'Стена щитов', 'Воодушевление'), потребуют наведения мыши на персонажа. Это позволяет заранее увидеть затраты ОД и выносливости, а также предполагаемую возможность использования других умений. Удерживайте клавишу 'Подтвердить использования умения' (по умолчанию Ctrl), чтобы пропустить это и использовать умение немедленно.\n\nЕсли отключено, то эти умения используются мгновенно, как в оригинале, но с помощью горячих клавиш их можно предварительно просмотреть и запросить подтверждение."
    }
    {
        en = "Contracts"
        ru = "Контракты"
    }
    {
        en = "Disabled"
        ru = "Отключено"
    }
    {
        en = "Overview"
        ru = "Обзор"
    }
    {
        en = "Skip Contracts To"
        ru = "Пропустить описание контрактов"
    }
    {
        en = "Allows you to save some time by skipping to a certain screen when opening a contract in settlements.\n\nDisabled: Same behavior as vanilla, you have to click through all of the contract's screens.\n\nNegotiation: Skip the introduction screens and go straight to the negotiation.\n\nOverview: Skip to the final screen in the contract where you can accept or reject it. With this option, you will no longer be able to manually negotiate contracts."
        ru = "Позволяет вам сэкономить время, перейдя сразу к нужной стадии при открытии контрактов в поселениях.\n\nОтключено: Логика исходной игры, вам необходимо просмотреть полное описание контракта, включая вступление.\n\nПереговоры: Пропустить вступление и перейти непосредственно к переговорам.\n\nИтоги: Перейти к итоговому экрану контракта, в котором вы принимаете или отказываетесь от него. При включении данного варианта вы не сможете вести переговоры о цене контракта."
    }
    {
        en = "Auto-Negotiate Attempts"
        ru = "Автоматические переговоры"
    }
    {
        en = "Tooltips"
        ru = "Подсказки"
    }
    {
        en = "Character Screen"
        ru = "Экран персонажа"
    }
    {
        en = "Show Attribute Projection"
        ru = "Показать прогноз характеристик"
    }
    {
        en = "If enabled, the character background tooltip will display projected attribute values, estimating how much each attribute could grow if all level-ups are invested into that attribute."
        ru = "Если включено, то на экране предыстории персонажа будут отображаться прогнозируемые значения характеристик. Вы сможете оценить предел роста каждой характеристики, если при каждом повышении уровня вкладывать очки только в неё."
    }
    {
        en = "Show Base Attribute Ranges (Hiring)"
        ru = "Показать диапазоны базовых характеристик (найм)"
    }
    {
        en = "If enabled, the maximum and minimum Base Attribute Ranges for every background is displayed during Hiring, when hovering over the background icon."
        ru = "Если включено, то наведение курсора на значок предыстории во время найма отобразит максимальный и минимальный диапазон базовых характеристик для данной предыстории."
    }
    {
        en = "Only New Recruits"
        ru = "Только новобранцы"
    }
    {
        en = "Never"
        ru = "Никогда"
    }
    {
        en = "Show Base Attribute Ranges (Regular)"
        ru = "Показать диапазоны базовых характеристик (обычные)"
    }
    {
        en = "When this condition is met, the minimum and maximum Base Attribute Ranges for backgrounds are displayed, when looking at their tooltips. 'Only New Recruits' stops displaying the info, once you have spent one level-up."
        ru = "При выполнении выбранного условия наведение курсора на значок предыстории отобразит минимальный и максимальный диапазоны базовых характеристик. При включении 'Only New Recruits' эта информация перестаёт отображаться после первого повышения уровня."
    }
    {
        en = "On Keypress"
        ru = "По нажатию клавиши"
    }
    {
        en = "Compare With Equipped Item"
        ru = "Сравнивать с надетым"
    }
    {
        en = "In the character screen, shows the tooltip of the item that the selected character has equipped in the same slot next to the tooltip of a stash or ground item.\n\nOn Keypress: when you press the 'Compare Item Tooltips' key while the item tooltip is open."
        ru = "На экране персонажа показывает рядом с подсказкой предмета из обоза или с земли подсказку предмета, надетого у выбранного персонажа в ту же ячейку.\n\nПо нажатию клавиши: если нажать клавишу 'Сравнить предметы', пока открыта подсказка предмета."
    }
    {
        en = "Characters in Combat"
        ru = "Тактические подсказки"
    }
    {
        en = "All"
        ru = "Все"
    }
    {
        en = "AI Only"
        ru = "Только ИИ"
    }
    {
        en = "Player Only"
        ru = "Только игрок"
    }
    {
        en = "None"
        ru = "Ничьи"
    }
    {
        en = "Show Values"
        ru = "Показывать значения"
    }
    {
        en = "Show Hitpoints, Armor etc. as values instead of immersive words."
        ru = "Показывать ОЗ, броню и т.д. как значения, а не как слова."
    }
    {
        en = "Show Attributes"
        ru = "Показывать характеристики"
    }
    {
        en = "Show attributes such as Melee Skill, Melee Defense etc. for entities in the Tactical Tooltip."
        ru = "Показывать характеристики, такие как навык ближнего боя, защита в ближнем бою и т.д. в тактической подсказке."
    }
    {
        en = "Show Effects"
        ru = "Показывать эффекты"
    }
    {
        en = "Show status effects for entities in the Tactical Tooltip."
        ru = "Показывать эффекты состояния персонажей в тактической подсказке."
    }
    {
        en = "Show Perks"
        ru = "Показывать навыки"
    }
    {
        en = "Show perks for entities in the Tactical Tooltip."
        ru = "Показывать навыки персонажей в тактической подсказке."
    }
    {
        en = "Show Equipped Items"
        ru = "Показывать текущее снаряжение"
    }
    {
        en = "Show equipped items for entities in the Tactical Tooltip."
        ru = "Показывать текущее снаряжение персонажей в тактической подсказке."
    }
    {
        en = "Show Bag Items"
        ru = "Показывать предметы в сумках"
    }
    {
        en = "Show items in bag for entities in the Tactical Tooltip."
        ru = "Показывать предметы в ячейках сумок персонажей в тактической подсказке."
    }
    {
        en = "Show Active Skills"
        ru = "Показывать активные умения"
    }
    {
        en = "Show all the usable active skills for entities in the Tactical Tooltip."
        ru = "Показывать все используемые активные умения персонажей в тактической подсказке."
    }
    {
        en = "Collapse Effects When"
        ru = "Свернуть эффекты более"
    }
    {
        en = "While the number of effects is below this value all effects display their icon and use a separate line. Otherwise they combine into a single block of text in order to save space."
        ru = "Пока количество эффектов меньше этого значения, все иконки эффектов отображаются и занимают отдельную строку. В противном случае они объединяются в один блок текста для экономии места."
    }
    {
        en = "Collapse Perks When"
        ru = "Свернуть навыки более"
    }
    {
        en = "While the number of perks is below this value all perks display their icon and use a separate line. Otherwise they combine into a single block of text in order to save space."
        ru = "Пока количество навыков меньше этого значения, все иконки навыков отображаются и занимают отдельную строку. В противном случае они объединяются в один блок текста для экономии места."
    }
    {
        en = "Collapse Actives When"
        ru = "Свернуть активные умения более"
    }
    {
        en = "While the number of active skills is below this value they display their icon and use a separate line. Otherwise they combine into a single block of text in order to save space."
        ru = "Когда количество активных умений меньше этого значения, все иконки активных умений отображаются и занимают отдельную строку. В противном случае они объединяются в один блок текста для экономии места."
    }
    {
        en = "Collapse as Text"
        ru = "Свернуть как текст"
    }
    {
        en = "If enabled, then skills collapse using their names as text, otherwise they collapse using their icons."
        ru = "При включении умения сворачиваются до своих названий, при выключении - до своих иконок."
    }
    {
        en = "Show Status Perk And Effect"
        ru = "Показывать статусные навыки и эффекты"
    }
    {
        en = "Some Perks are also Status Effects. Usually their Effect is hidden until some condition is fulfilled. When this setting is enabled, these perks show up in the Perks category even when they show up under Effects (e.g. when their effect is active). When disabled, when they appear under Effects, they will be hidden from the Perks category. This can help save space on the tooltip."
        ru = "Некоторые навыки одновременно являются статусными эффектами. Обычно их эффекты скрыты до выполнения необходимого условия. При включении, такие навыки будут отображаться в категории навыков даже при отображении их эффектов (т.е., если их эффекты активировались). При отключении, если эффект сработал, то одновременно он будет скрыт из категории навыков, что позволит сократить размер всплывающей подсказки."
    }
    {
        en = "Show Header for empty categories"
        ru = "Показывать заголовки пустых категорий"
    }
    {
        en = "Predicted Hit Chances"
        ru = "Прогноз шансов попадания"
    }
    {
        en = "Hit Chance Display"
        ru = "Где показывать шансы попадания"
    }
    {
        en = "How predicted chances to hit and to be hit are shown in combat: while your character whose turn it is previews a movement (from the tile you clicked) or has an attack selected (that attack, from his current tile), and while you hover one of your characters (from his current tile).\n\nOverlay: small labels next to opponents.\nTooltip: a list in the tooltip of the tile during movement preview.\n\nThe topbar button and the 'Cycle Hit Chance Display' key (default V) cycle through these options."
        ru = "Как показывать прогноз шансов попасть и получить удар в бою: когда персонаж, чей сейчас ход, рассматривает перемещение (с выбранной клетки) или у него выбрана атака (этой атакой со своей клетки), а также при наведении на любого вашего персонажа (с его клетки).\n\nНа поле: небольшие метки рядом с противниками.\nВ подсказке: список в подсказке клетки при предпросмотре перемещения.\n\nВарианты переключаются кнопкой на верхней панели и клавишей 'Переключить показ шансов' (по умолчанию V)."
    }
    {
        en = "Shown Hit Chances"
        ru = "Чьи шансы показывать"
    }
    {
        en = "Which predicted hit chances are shown in the overlay and the tooltip. Player Only: chances of your character to hit opponents. AI Only: chances of opponents to hit your character."
        ru = "Какие шансы показывать на поле и в подсказке. Только игрок: шансы вашего персонажа попасть по противникам. Только ИИ: шансы противников попасть по вашему персонажу."
    }
    {
        en = "Follow Display Settings"
        ru = "По общим настройкам показа"
    }
    {
        en = "Attacks on Movement"
        ru = "Атаки при перемещении"
    }
    {
        en = "Attacks of opponents when your character leaves their zone of control or arrives next to them (e.g. Spearwall) during movement preview.\n\nAlways: listed in the tooltip of the tile, whatever the 'Hit Chance Display' and 'Shown Hit Chances' settings, and marked by a warning icon on overlay labels.\n\nFollow Display Settings: shown only like the chances of opponents to hit your character."
        ru = "Атаки противников, когда ваш персонаж покидает их зону контроля или подходит к ним (например, к 'Стене копий'), при предпросмотре перемещения.\n\nВсегда: перечислены в подсказке клетки, что бы ни было выбрано в 'Где показывать шансы попадания' и 'Чьи шансы показывать', и отмечены значком предупреждения на метках.\n\nПо общим настройкам показа: показываются так же, как и шансы противников попасть по вашему персонажу."
    }
    {
        en = "Primary Attack"
        ru = "Основная атака"
    }
    {
        en = "Best Hit Chance"
        ru = "С лучшим шансом"
    }
    {
        en = "Opponent Attack"
        ru = "Атака противника"
    }
    {
        en = "Which attack of an opponent its predicted chance to hit your character is shown for, in the overlay and the tooltip.\n\nPrimary Attack: its first attack in skill bar order that can reach your character, usually the attack of its main weapon.\n\nBest Hit Chance: whichever of its attacks has the highest chance to hit."
        ru = "Для какой атаки противника показывать шанс попасть по вашему персонажу на поле и в подсказке.\n\nОсновная атака: первая на панели умений из тех, что достают до вашего персонажа, обычно это атака основным оружием.\n\nС лучшим шансом: та из атак, у которой шанс попасть самый высокий."
    }
    {
        en = "Tooltip Collapse Threshold"
        ru = "Порог сворачивания в подсказке"
    }
    {
        en = "Hit-Chance Overlay Labels"
        ru = "Метки шансов на поле"
    }
    {
        en = "Hoverable"
        ru = "Отзываются на мышь"
    }
    {
        en = "Click-through"
        ru = "Пропускают щелчки"
    }
    {
        en = "Overlay Label Interaction"
        ru = "Поведение меток"
    }
    {
        en = "Hoverable: hovering an overlay label shows details in a tooltip. While the mouse is over a label, the tile below it can't be hovered, e.g. for movement preview. Hold the 'Hit Chance Overlay Interaction' key (default X) to make the labels click-through.\n\nClick-through: the labels never block the map. Hold the key to make them hoverable."
        ru = "Отзываются на мышь: при наведении на метку видны подробности. Пока указатель над меткой, на клетку под ней навести нельзя, например для предпросмотра перемещения. Удерживайте клавишу 'Поведение меток шансов' (по умолчанию X), чтобы метки пропускали щелчки.\n\nПропускают щелчки: метки никогда не загораживают карту. Удерживайте клавишу, чтобы они отзывались на мышь."
    }
    {
        en = "Skill Icons"
        ru = "Значки умений"
    }
    {
        en = "Compact"
        ru = "Компактный"
    }
    {
        en = "Parchment"
        ru = "Пергамент"
    }
    {
        en = "Overlay Label Style"
        ru = "Вид меток"
    }
    {
        en = "Compact: a sword pointing at the opponent for your character's chance to hit it and a sword pointing back for its chance to hit your character, without a background.\n\nSkill Icons: the icons of the attacking skills instead of the swords, without a background.\n\nParchment: a parchment label with the icons of the attacking skills.\n\nA warning icon marks opponents that attack your character when he moves (zone of control) or arrives (e.g. Spearwall). The label's tooltip shows the details."
        ru = "Компактный: меч, направленный на противника, – шанс вашего персонажа попасть по нему, меч в обратную сторону – шанс противника попасть по вашему персонажу, без фона.\n\nЗначки умений: вместо мечей значки атакующих умений, без фона.\n\nПергамент: метка на пергаменте со значками атакующих умений.\n\nЗначок предупреждения отмечает противников, которые атакуют вашего персонажа при уходе (зона контроля) или приходе (например, 'Стена копий'). Подробности – в подсказке метки."
    }
    {
        en = "Beside"
        ru = "Сбоку"
    }
    {
        en = "Above"
        ru = "Сверху"
    }
    {
        en = "Overlay Label Placement"
        ru = "Расположение меток"
    }
    {
        en = "Beside: a vertical label at the outer corner of the unit's hex, at torso height.\n\nAbove: a horizontal label above the unit's head and its health bars. It can cover the unit on the tile above."
        ru = "Сбоку: вертикальная метка у внешнего угла клетки бойца, на высоте груди.\n\nСверху: горизонтальная метка над головой бойца и его полосками ОЗ. Она может закрывать бойца на клетке выше."
    }
    {
        en = "Overlay Label Size"
        ru = "Размер меток"
    }
    {
        en = "Size multiplier of the overlay labels. They also shrink when you zoom out."
        ru = "Во сколько раз увеличить метки. При отдалении камеры они тоже уменьшаются."
    }
    {
        en = "Parchment Opacity"
        ru = "Непрозрачность пергамента"
    }
    {
        en = "Opacity of the parchment background of overlay labels in the Parchment style."
        ru = "Непрозрачность фона меток в виде 'Пергамент'."
    }
    {
        en = "Overlay Content Opacity"
        ru = "Непрозрачность содержимого меток"
    }
    {
        en = "Opacity of the icons and values of overlay labels in all styles."
        ru = "Непрозрачность значков и чисел на метках любого вида."
    }
    {
        en = "Overlay Fade Time (ms)"
        ru = "Время появления меток (мс)"
    }
    {
        en = "How long overlay labels take to fade in and out. 0 shows and hides them instantly."
        ru = "За сколько метки появляются и исчезают. При 0 – мгновенно."
    }
    {
        en = "Debug & Dev"
        ru = "Отладка"
    }
    {
        en = "Enable for debug logging of onAnySkillExecutedFully module"
        ru = "Включить ведение журнала для модуля onAnySkillExecutedFully"
    }
    // en = "AIAgentFixes"
    {
        en = "Enable for debug logging of AIAgentFixes module"
        ru = "Включение отладочного протоколирования модуля AIAgentFixes"
    }
    {
        en = "Dev Options"
        ru = "Для разработчиков"
    }
    {
        en = "Spawns Info"
        ru = "Информация о появляющихся отрядах"
    }
    {
        en = "Enable display of various information about spawns on the world map such as party cost/strength, spawn day etc."
        ru = "Включить отображение различной информации о появляющихся отрядах на карте мира, такой как стоимость/сила отряда, день появления и т.д."
    }
    // en = "h"
    {
        en = "Wait Turn with all Characters"
        ru = "Ожидание всеми персонажами"
    }
    // en = "ctrl+space"
    {
        en = "Pause Tactical Combat"
        ru = "Боевая пауза"
    }
    {
        en = "Used to toggle the confirmation requirement for skills that are normally used immediately (e.g. Shieldwall, Rally). It allows you to either preview the Action Point and Fatigue costs or bypass confirmation, depending on your 'Confirm Skill Use' setting."
        ru = "Используется для переключения требования подтверждения для умений, которые обычно используются мгновенно (например, 'Стена щитов', 'Воодушевление'). Позволяет либо предварительно просмотреть затраты ОД и выносливости, либо пропустить подтверждение, в зависимости от настройки 'Подтвердить использования умения'."
    }
    // en = "v"
    {
        en = "Cycle Hit Chance Display"
        ru = "Переключить показ шансов"
    }
    {
        en = "Cycles the 'Hit Chance Display' setting: Overlay, Overlay + Tooltip, Tooltip, Off."
        ru = "Переключает настройку 'Где показывать шансы попадания': На поле, На поле и в подсказке, В подсказке, Выключено."
    }
    // en = "x"
    {
        en = "Hit Chance Overlay Interaction"
        ru = "Поведение меток шансов"
    }
    {
        en = "Hold to invert the 'Overlay Label Interaction' setting: hoverable labels become click-through and vice versa."
        ru = "Удерживайте, чтобы настройка 'Поведение меток' действовала наоборот: отзывающиеся на мышь метки пропускают щелчки, и наоборот."
    }
    // en = "ctrl+tab"
    {
        en = "Toggle Reforged Dev Mode"
        ru = "Включить режим разработчика Reforged"
    }
    {
        en = "Used to toggle Dev mode for Reforged. This enables/disables the various Dev mode settings all at once."
        ru = "Использовать для включения режима разработчика мода 'Reforged'. Позволяет централизованно включать и отключать различные настройки режима разработчика."
    }
    // en = "shift"
    {
        en = "Compare Item Tooltips"
        ru = "Сравнить предметы"
    }
    {
        en = "While the tooltip of a stash or ground item is open in the character screen, shows or hides the tooltip of the item equipped in the same slot next to it. Needs the setting 'Compare With Equipped Item' to be 'On Keypress'."
        ru = "Пока на экране персонажа открыта подсказка предмета из обоза или с земли, показывает или прячет рядом подсказку предмета, надетого в ту же ячейку. Работает, если в настройке 'Сравнивать с надетым' выбрано 'По нажатию клавиши'."
    }
    // FILE: mod_reforged/msu_systems/nested_tooltips.nut
    // en = "<::Reforged.Mod.Tooltips.parseString([::Reforged.Mod.Tooltips.removeAllFromString(__original())|EventActor+this.getID()])>"
    // en = "<::Reforged.Mod.Tooltips.parseString([::Reforged.Mod.Tooltips.removeAllFromString(__original())|Obj+::Reforged.Mod.Tooltips.parseObject(this),contentType:ui-item])>"
    // en = "<::Reforged.Mod.Tooltips.parseString([::Reforged.Mod.Tooltips.removeAllFromString(__original())|Skill+this.ClassName])>"
    // en = "<::Reforged.Mod.Tooltips.parseString([::Reforged.Mod.Tooltips.removeAllFromString(__original())|Skill+this.ClassName,entityId: + this.getContainer().getActor().getID()])>"
    // en = "<::Reforged.Mod.Tooltips.parseString([Img/gfx/::Reforged.Mod.Tooltips.removeAllFromString(__original())|Skill+this.ClassName])>"
    // en = "<::Reforged.Mod.Tooltips.parseString([Img/gfx/::Reforged.Mod.Tooltips.removeAllFromString(__original())|Skill+this.ClassName,entityId: + this.getContainer().getActor().getID()])>"
    // en = "<::Reforged.Mod.Tooltips.parseString([::Reforged.Mod.Tooltips.removeAllFromString(__original())|Faction+this.getID()])>"
    // en = "<::Reforged.Mod.Tooltips.parseString([::Reforged.Mod.Tooltips.removeAllFromString(__original())|WorldEntity+this.getID()])>"
    // en = "[<perkDef.Name>|Perk+<_obj.ClassName>]"
    // en = "[<perkDef.Name>|Perk+<_obj.ClassName>,<_extraData>]"
    // en = "[<_obj.m.Name>|Perk+<_obj.ClassName>]"
    // en = "[<_obj.m.Name>|Perk+<_obj.ClassName>,<_extraData>]"
    // en = "[<_obj.getName()>|Skill+<_obj.ClassName>]"
    // en = "[<_obj.getName()>|Skill+<_obj.ClassName>,<_extraData>]"
    // en = "[<_obj.m.Name>|Skill+<_obj.ClassName>]"
    // en = "[<_obj.m.Name>|Skill+<_obj.ClassName>,<_extraData>]"
    // en = "[<_obj.getName()>|Item+<_obj.ClassName>]"
    // en = "[<_obj.getName()>|Item+<_obj.ClassName>,<_extraData>]"
    // en = "[<_obj.getName()>|Entity+<_obj.getID()>]"
    // en = "[<_obj.getName()>|Entity+<_obj.getID()>,<_extraData>]"
    // en = "[<_obj.getName()>|WorldEntity+<_obj.getID()>]"
    // en = "[<_obj.getName()>|WorldEntity+<_obj.getID()>,<_extraData>]"
    // en = "[<_obj.getName()>|Faction+<_obj.getID()>]"
    // en = "[<_obj.getName()>|Faction+<_obj.getID()>,<_extraData>]"
    // en = "[<_obj.getName()>|Obj+<::Reforged.Mod.Tooltips.parseObject(_obj)>]"
    // en = "[<_obj.getName()>|Obj+<::Reforged.Mod.Tooltips.parseObject(_obj)>,<_extraData>]"
    {
        en = "A disabled character is unable to act and will skip their [turn|Concept.Turn].\n\nExamples of [effects|Concept.StatusEffect] which can cause a character to become disabled include [$ $|Skill+stunned_effect] and [$ $|Skill+sleeping_effect]."
        ru = "Отключенный персонаж не может действовать и пропускает свой [ход|Concept.Turn].\n\nК отключению персонажа могут привести следующие [эффекты|Concept.StatusEffect]: [оглушение|Skill+stunned_effect] и [сон|Skill+sleeping_effect]."
    }
    {
        en = "Rooted"
        ru = "Обездвижен"
    }
    {
        en = "A rooted character is stuck in place - unable to move or be moved from their position.\n\nExamples of [effects|Concept.StatusEffect] which can cause a character to become rooted include [$ $|Skill+net_effect] and [$ $|Skill+web_effect]."
        ru = "Персонаж, который не может двигаться и которого нельзя сдвинуть.\n\nПример [эффектов|Concept.StatusEffect], которые могут обездвижить персонажа: [пойман в сеть|Skill+net_effect] и [опутан паутиной|Skill+web_effect]"
    }
    {
        en = "Wait"
        ru = "Ожидание"
    }
    {
        // Wait = ::MSU.Class.BasicTooltip("Wait", ::Reforged.Mod.Tooltips.parseString(format("If you are not the last character in the [turn order|Concept.Turn] in a [round|Concept.Round], you may use the Wait action. This moves you to the end of the current [turn order|Concept.Turn], allowing you to act again before the end of the [round|Concept.Round].\n\nYou can only use Wait once per [turn|Concept.Turn].%s", ::Const.CharacterProperties.InitiativeAfterWaitMult == 1.0 ? "" : "\n\nUsing Wait causes your [turn order|Concept.Turn] in the next [round|Concept.Round] to be calculated with " + ::MSU.Text.colorizeMult(::Const.CharacterProperties.InitiativeAfterWaitMult) + " " + (::Const.CharacterProperties.InitiativeAfterWaitMult > 1.0 ? "more" : "less") + " [Initiative|Concept.Initiative]."))),
        en = "If you are not the last character in the [turn order|Concept.Turn] in a [round|Concept.Round], you may use the Wait action. This moves you to the end of the current [turn order|Concept.Turn], allowing you to act again before the end of the [round|Concept.Round].\n\nYou can only use Wait once per [turn|Concept.Turn]."
        ru = "Если персонаж не является последним в [очерёдности действий|Concept.Turn] в [ходе боя|Concept.Round], то он может использовать [ожидание|Concept.Wait]. Это перемещает персонажа в конец текущей [очерёдности действий|Concept.Turn], позволяя ему действовать ещё раз до конца [хода боя|Concept.Round].\n\n[Ожидание|Concept.Wait] можно использовать только один раз за [ход|Concept.Turn]"
    }
    {
        // Wait = ::MSU.Class.BasicTooltip("Wait", ::Reforged.Mod.Tooltips.parseString(format("If you are not the last character in the [turn order|Concept.Turn] in a [round|Concept.Round], you may use the Wait action. This moves you to the end of the current [turn order|Concept.Turn], allowing you to act again before the end of the [round|Concept.Round].\n\nYou can only use Wait once per [turn|Concept.Turn].%s", ::Const.CharacterProperties.InitiativeAfterWaitMult == 1.0 ? "" : "\n\nUsing Wait causes your [turn order|Concept.Turn] in the next [round|Concept.Round] to be calculated with " + ::MSU.Text.colorizeMult(::Const.CharacterProperties.InitiativeAfterWaitMult) + " " + (::Const.CharacterProperties.InitiativeAfterWaitMult > 1.0 ? "more" : "less") + " [Initiative|Concept.Initiative]."))),
        mode = "pattern"
        en = "If you are not the last character in the [turn order|Concept.Turn] in a [round|Concept.Round], you may use the Wait action. This moves you to the end of the current [turn order|Concept.Turn], allowing you to act again before the end of the [round|Concept.Round].\n\nYou can only use Wait once per [turn|Concept.Turn].\n\nUsing Wait causes your [turn order|Concept.Turn] in the next [round|Concept.Round] to be calculated with <v:val_tag> more [Initiative|Concept.Initiative]."
        ru = "Если персонаж не является последним в [очерёдности действий|Concept.Turn] в [ходе боя|Concept.Round], то он может использовать [ожидание|Concept.Wait]. Это перемещает персонажа в конец текущей [очерёдности действий|Concept.Turn], позволяя ему действовать ещё раз до конца [хода боя|Concept.Round].\n\n[Ожидание|Concept.Wait] можно использовать только один раз за [ход|Concept.Turn]\n\nИспользование [ожидания|Concept.Wait] заставляет [очерёдность действий|Concept.Turn] персонажа в следующем [ходе боя|Concept.Round] рассчитываться с <v> большей [инициативой|Concept.Initiative]."
    }
    {
        // Wait = ::MSU.Class.BasicTooltip("Wait", ::Reforged.Mod.Tooltips.parseString(format("If you are not the last character in the [turn order|Concept.Turn] in a [round|Concept.Round], you may use the Wait action. This moves you to the end of the current [turn order|Concept.Turn], allowing you to act again before the end of the [round|Concept.Round].\n\nYou can only use Wait once per [turn|Concept.Turn].%s", ::Const.CharacterProperties.InitiativeAfterWaitMult == 1.0 ? "" : "\n\nUsing Wait causes your [turn order|Concept.Turn] in the next [round|Concept.Round] to be calculated with " + ::MSU.Text.colorizeMult(::Const.CharacterProperties.InitiativeAfterWaitMult) + " " + (::Const.CharacterProperties.InitiativeAfterWaitMult > 1.0 ? "more" : "less") + " [Initiative|Concept.Initiative]."))),
        mode = "pattern"
        en = "If you are not the last character in the [turn order|Concept.Turn] in a [round|Concept.Round], you may use the Wait action. This moves you to the end of the current [turn order|Concept.Turn], allowing you to act again before the end of the [round|Concept.Round].\n\nYou can only use Wait once per [turn|Concept.Turn].\n\nUsing Wait causes your [turn order|Concept.Turn] in the next [round|Concept.Round] to be calculated with <v:val_tag> less [Initiative|Concept.Initiative]."
        ru = "Если персонаж не является последним в [очерёдности действий|Concept.Turn] в [ходе боя|Concept.Round], то он может использовать [ожидание|Concept.Wait]. Это перемещает персонажа в конец текущей [очерёдности действий|Concept.Turn], позволяя ему действовать ещё раз до конца [хода боя|Concept.Round].\n\n[Ожидание|Concept.Wait] можно использовать только один раз за [ход|Concept.Turn]\n\nИспользование [ожидания|Concept.Wait] заставляет [очерёдность действий|Concept.Turn] персонажа в следующем [ходе боя|Concept.Round] рассчитываться с <v> меньшей [инициативой|Concept.Initiative]."
    }
    {
        en = "Perk"
        ru = "Навыки"
    }
    {
        en = "As characters gain levels, they unlock perk points which can be spent to unlock powerful perks. Perks grant a character permanent bonuses or unlock new skills for use. The character's current [perk tier|Concept.PerkTier] increases by 1 each time a perk point is spent."
        ru = "С ростом уровня персонаж получает очки, которые можно потратить на изучение полезных навыков. Навыки дают персонажу постоянные бонусы или открывают для использования новые умения. Текущий [уровень навыка|Concept.PerkTier] персонажа увеличивается на 1 за каждое затраченное очко навыка."
    }
    {
        en = "Status Effect"
        ru = "Эффект состояния"
    }
    {
        en = "Status effects are positive or negative effects on a character, which are mostly temporary. A status effect can have various effects ranging from increasing/decreasing [attributes|Concept.CharacterAttribute] to unlocking new abilities."
        ru = "Персонаж может иметь положительные или отрицательные эффекты. Эффекты различаются по продолжительности и могут иметь различные последствия, начиная от увеличения/уменьшения [характеристик|Concept.CharacterAttribute] и заканчивая открытием новых способностей."
    }
    {
        en = "Injury"
        ru = "Травма"
    }
    {
        en = "If sufficient damage is dealt to [Hitpoints|Concept.Hitpoints] during combat, characters can sustain an injury. Injuries are [status effects|Concept.StatusEffect] that confer various maluses.\n\nInjuries sustained during combat are [temporary|Concept.InjuryTemporary], and will heal over time. Such injuries can be treated at a Temple for faster healing.\n\nIf a character is killed during combat, they have a chance to be struck down instead of being killed and survive the battle with a [permanent injury|Concept.InjuryPermanent]"
        ru = "Персонаж может получить травму, если во время боя получит достаточный урон по [ОЗ|Concept.Hitpoints]. Травмы могут иметь различные [эффекты|Concept.StatusEffect], накладывающие штрафы на персонажа.\n\nТравмы, полученные во время боя, являются [временными|Concept.InjuryTemporary] и заживают либо за несколько ходов, либо за несколько дней. Если же во время боя персонажа сразили, у него есть шанс выжить, но с [постоянной травмой|Concept.InjuryPermanent]"
    }
    {
        en = "Temporary Injury"
        ru = "Временные травмы"
    }
    {
        en = "Temporary injuries are received during combat when the damage to [Hitpoints|Concept.Hitpoints] received by a character exceeds the injury threshold. These injuries heal over time, but can be treated at a Temple for faster healing."
        ru = " Персонаж получает временные травмы, если урон по его [ОЗ|Concept.Hitpoints] превышает порог травмы. Эти травмы заживают со временем, но для скорейшего выздоровления их можно лечить в храме."
    }
    {
        en = "Permanent Injury"
        ru = "Постоянные травмы"
    }
    {
        en = "Permanent injuries are received when a character is 'struck down' during combat instead of being killed. These injuries, and the maluses they incur, are forever."
        ru = " Постоянные травмы получают, если персонаж пал в бою, он остался жив. Эти ранения и связанные с ними штрафы остаются навсегда."
    }
    {
        en = "Injury Threshold"
        ru = "Порог травмы"
    }
    {
        // InjuryThreshold = ::MSU.Class.BasicTooltip("Injury Threshold", ::Reforged.Mod.Tooltips.parseString("If the damage received to [Hitpoints|Concept.Hitpoints] is at least " + ::MSU.Text.colorNegative(::Const.Combat.InjuryMinDamage) + " and is greater than a certain percentage of the maximum [Hitpoints|Concept.Hitpoints], the character receives an [injury|Concept.InjuryTemporary]. This percentage can be modified by certain [perks|Concept.Perk] or traits of both the attacker and the target.\n\nCertain [injuries|Concept.InjuryTemporary] require this percentage to be at least a certain value before they can be inflicted, with heavier [injuries|Concept.InjuryTemporary] requiring a higher percentage.\n\nFor example the threshold for [$ $|Skill+cut_arm_injury] is " + ::MSU.Text.colorNegative(getThresholdForInjury("injury/cut_arm_injury") + "%") + " and that of [$ $|Skill+split_hand_injury] is " + ::MSU.Text.colorNegative(getThresholdForInjury("injury/split_hand_injury") + "%") + ".")),
        mode = "pattern"
        en = "If the damage received to [Hitpoints|Concept.Hitpoints] is at least <v:val_tag> and is greater than a certain percentage of the maximum [Hitpoints|Concept.Hitpoints], the character receives an [injury|Concept.InjuryTemporary]. This percentage can be modified by certain [perks|Concept.Perk] or traits of both the attacker and the target.\n\nCertain [injuries|Concept.InjuryTemporary] require this percentage to be at least a certain value before they can be inflicted, with heavier [injuries|Concept.InjuryTemporary] requiring a higher percentage.\n\nFor example the threshold for [$ $|Skill+cut_arm_injury] is <v2:val_tag> and that of [$ $|Skill+split_hand_injury] is <v3:val_tag>."
        ru = "Если урон, полученный по [ОЗ|Concept.Hitpoints], составляет не менее <v> и превышает определённый процент от текущего [ОЗ|Concept.Hitpoints], персонаж получает [травму|Concept.InjuryTemporary]. Этот процент может быть изменён определёнными [навыками|Concept.Perk] или чертами как атакующего, так и цели.\n\nНекоторые [травмы|Concept.InjuryTemporary] для нанесения требуют превышения полученным уроном определённого процента ОЗ, чем тяжелее [травма|Concept.InjuryTemporary], тем больший процент требуется.\n\nНапример, порог для [пореза руки|Skill+cut_arm_injury] составляет <v2> от ОЗ, а для [разрубленной руки|Skill+split_hand_injury] - <v3>."
    }
    {
        en = "Offensive Reach Ignore"
        ru = "Игнорирование досягаемости при наступлении"
    }
    {
        en = "This represents the amount of [Reach Disadvantage|Concept.ReachDisadvantage] that a character can ignore when attacking a target with higher [Reach|Concept.Reach]."
        ru = "Показывает размер [недостатка досягаемости|Concept.ReachDisadvantage], которое персонаж может игнорировать, атакуя цель с более высокой [досягаемостью|Concept.Reach]"
    }
    {
        en = "Defensive Reach Ignore"
        ru = "Игнорирование досягаемости при защите"
    }
    {
        en = "This represents the amount of [Reach Disadvantage|Concept.ReachDisadvantage] that a character can ignore when defending against an attacker who has higher [Reach|Concept.Reach]."
        ru = "Показывает размер [недостатка досягаемости|Concept.ReachDisadvantage], которое персонаж может игнорировать, защищаясь от нападающего, имеющего более высокую [досягаемость|Concept.Reach]."
    }
    {
        en = "Reach Advantage"
        ru = "Преимущество досягаемости"
    }
    {
        en = "A character is considered to have Reach Advantage when their [Reach|Concept.Reach] is greater than that of the other character during an attack. The Reach Advantage in this case refers to the difference in the two characters' [Reach|Concept.Reach] values.\n\nIf a character has a shield equipped, the shield can help negate the Reach Advantage of an attacker, and with the [$ $|Perk+perk_duelist] perk, can also help negate that of a target."
        ru = "У персонажа будет преимущество в досягаемости, если при разнице значений [досягаемости|Concept.Reach] между ним и целью, у персонажа досягаемость выше.\n\nЩит у персонажа может помочь при защите и свести на нет преимущество в досягаемости у атакующего. А с навыком [Дуэлянт|Perk+perk_duelist] персонаж может сам атаковать, лишая цель преимущества в досягаемости."
    }
    {
        en = "Reach Disadvantage"
        ru = "Недостаток досягаемости"
    }
    {
        en = "A character is considered to have Reach Disadvantage when their [Reach|Concept.Reach] is lower than that of the other character during an attack. The Reach Disadvantage in this case refers to the difference in the two characters' [Reach|Concept.Reach] values."
        ru = "У персонажа будет недостаток досягаемости, если при разнице значений [досягаемости|Concept.Reach] между ним и целью, у персонажа досягаемость ниже."
    }
    {
        en = "Perk Tier"
        ru = "Уровни навыков"
    }
    {
        en = "[Perks|Concept.Perk] are distributed in a character's perk tree across 7 rows which are known as tiers. A character must have spent at least as many perk points as the tier-1 to be able to access the perks on that tier."
        ru = "[Навыки|Concept.Perk] распределены в дереве навыков персонажа по 7 рядам, которые называются уровнями. Для получения доступа к навыкам соответствующего уровня персонаж должен потратить на 1 очко меньше соответствующего номера ряда (считая сверху вниз)."
    }
    {
        en = "Stacking Multiplicatively"
        ru = "Мультипликативное сложение"
    }
    {
        en = "Values can stack multiplicatively or [additively|Concept.StackAdditively]. Multiplicative stacking means that the values are multiplied.\n\nFor example, imagine a value of 100. Two skills that both increase this by 40% and stack multiplicatively increase the value by a total of 1.4 x 1.4 = 1.96 times, so it becomes 100 x 1.96 = 196. Two skills that reduce it by 40% and stack multiplicatively reduce it by (1.0 - 0.4) x (1.0 - 0.4) = 0.36 times, so it becomes 100 x 0.36 = 36.\n\nGenerally, [additive stacking|Concept.StackAdditively] is stronger when reducing a value or when the value is small and multiplicative stacking is stronger when increasing a value or when the value is large."
        ru = " Значения могут складываться мультипликативно или [аддитивно|Concept.StackAdditively]. Мультипликативное сложение означает, что значение умножается на коэффициент.\n\nНапример, представьте значение 100. Два умения, которые увеличивают его на 40% и складываются мультипликативно, увеличивают значение в 1,4 x 1,4 = 1,96 раза, так что оно становится 100 x 1,96 = 196. Два умения, которые уменьшают значение на 40% и складываются мультипликативно, уменьшают его в (1,0 - 0,4) x (1,0 - 0,4) = 0,36 раза, так что значение становится 100 x 0,36 = 36.\n\nВ целом, [аддитивное сложение|Concept.StackAdditively] сильнее при уменьшении значения или малой его величине, а мультипликативное сложение сильнее при увеличении значения или когда значение велико."
    }
    {
        en = "Stacking Additively"
        ru = "Аддитивное сложение"
    }
    {
        en = "Values can stack [multiplicatively|Concept.StackMultiplicatively] or additively. Additive stacking means that the values are added.\n\nFor example, imagine a value of 100. Two skills that both increase this by 40% and stack additively increase the value by a total of 1.0 + 0.4 + 0.4 = 1.8 times, so it becomes 100 x 1.8 = 180. Two skills that reduce it by 40% and stack additively reduce it by 1.0 - 0.4 - 0.4 = 0.2 times, so it becomes 100 x 0.2 = 20.\n\nGenerally, additive stacking is stronger when reducing a value or when the value is small and [multiplicative stacking|Concept.StackMultiplicatively] is stronger when increasing a value or when the value is large."
        ru = " Значения могут складываться [мультипликативно|Concept.StackMultiplicatively] или аддитивно. Аддитивное суммирование означает, что значения складываются.\n\nНапример, представьте себе значение 100. Два умения, которые увеличивают его на 40% и складываются аддитивно, увеличивают значение в 1,0 + 0,4 + 0,4 = 1,8 раза, так что оно становится 100 x 1,8 = 180. Два умения, которые уменьшают значение на 40% и складываются аддитивно, уменьшают его в 1,0 - 0,4 - 0,4 = 0,2 раза, так что значение становится 100 x 0,2 = 20.\n\nВ целом, аддитивное сложение сильнее при уменьшении значения или малой его величине, а [мультипликативное сложение|Concept.StackMultiplicatively] сильнее при увеличении значения или когда значение велико."
    }
    {
        en = "Character Attribute"
        ru = "Характеристики персонажа"
    }
    {
        en = "Characters in Battle Brothers have various attributes that describe the character's skill and/or aptitude in certain areas. Attributes include: [Hitpoints|Concept.Hitpoints], [Fatigue|Concept.Fatigue], [Resolve|Concept.Bravery], [Initiative|Concept.Initiative] [Melee Skill|Concept.MeleeSkill], [Melee Defense|Concept.MeleeDefense], [Ranged Skill|Concept.RangeSkill] and [Ranged Defense|Concept.RangeDefense].\n\nAs characters gain [experience|Concept.Experience] and [level up|Concept.Level] they can increase their attributes and unlock [perks|Concept.Perk]."
        ru = "Персонажи в игре 'Battle Brothers' обладают различными характеристики, отражающими их умения и способности в определённых областях. Характеристики включают: [ОЗ|Concept.Hitpoints], [выносливость|Concept.Fatigue], [решимость|Concept.Bravery], [инициативу|Concept.Initiative], [навык ближнего боя|Concept.MeleeSkill], [защиту в ближнем бою|Concept.MeleeDefense], [навык дальнего боя|Concept.RangeSkill] и [защиту в дальнем бою|Concept.RangeDefense].\n\nПо мере того, как персонажи получают [опыт|Concept.Experience] и [уровни|Concept.Level], они могут увеличивать свои характеристики и открывать [навыки|Concept.Perk]."
    }
    {
        en = "Base Attribute"
        ru = "Базовые характеристики"
    }
    {
        en = "A character's [attributes|Concept.CharacterAttribute] can be modified by various means e.g. perks, traits, status effects, equipment etc. The Base value of the attribute is the one that is before any such modifications. See also: [Current Attribute|Concept.CurrentAttribute]."
        ru = "Начальные [характеристики|Concept.CharacterAttribute] персонажа могут быть изменены различными способами: навыками, чертами, эффектами состояния, снаряжением и т.д. Базовое значение характеристики - то, что было до всех этих модификаций."
    }
    {
        en = "Current Attribute"
        ru = "Текущие характеристики"
    }
    {
        en = "A character's [attributes|Concept.CharacterAttribute] can be modified by various means e.g. perks, traits, status effects, equipment etc. The Current value of the attribute is the one that is after any such modifications. See also: [Base Attribute|Concept.BaseAttribute]."
        ru = "[Характеристики|Concept.CharacterAttribute] персонажа могут быть изменены различными способами - с помощью навыков, особенностей, различных эффектов, снаряжения и т.д. Текущее значение характеристики - это значение после всех подобных изменений. См. также: [Базовые характеристики|Concept.BaseAttribute]."
    }
    {
        en = "Surrounding"
        ru = "Окружение"
    }
    {
        en = "When a character is in the zone of control of multiple hostile characters, he is considered surrounded. Characters attacking a surrounded target in melee gain additional chance to hit. Several perks such as [$ $|Perk+perk_underdog], [$ $|Perk+perk_backstabber] and [$ $|Perk+perk_rf_long_reach] interact with the surrounding mechanic, reducing or increasing its effectiveness."
        ru = "Когда персонаж находится в зоне контроля нескольких враждебных персонажей, он считается окружённым. Персонажи, атакующие окружённую цель в ближнем бою, получают дополнительный шанс попасть. Некоторые навыки, такие как [Горемыка|Perk+perk_underdog], [Командная работа|Perk+perk_backstabber] и [Длинное древко|Perk+perk_rf_long_reach], взаимодействуют с механикой окружения, уменьшая или увеличивая её эффективность."
    }
    {
        en = "Fatigue Recovery"
        ru = "Восстановление выносливости"
    }
    {
        en = "At the start of every turn the [Fatigue|Concept.Fatigue] of a character is reduced by a certain amount. This is known as Fatigue Recovery.\n\nBy default the Fatigue Recovery of player characters is 15, whereas enemies, depending on the enemy type, may have a much higher Fatigue Recovery.\n\nFatigue Recovery may be affected by [perks|Concept.Perk], [traits|Concept.Trait], [status effects|Concept.StatusEffect] and [injuries|Concept.Injury]."
        ru = "В начале каждого хода [Усталость|Concept.Fatigue] персонажа уменьшается на определённую величину. Это называется восстановлением выносливости.\n\nПо умолчанию восстановление выносливости персонажей игрока равно 15, в то время как враги, в зависимости от их вида, могут иметь гораздо большее восстановление.\n\nНа восстановление выносливости могут влиять [навыки|Concept.Perk], [черты|Concept.Trait], [эффекты состояния|Concept.StatusEffect] и [травмы|Concept.Injury]."
    }
    {
        en = "Area of Effect"
        ru = "Атаки по области"
    }
    {
        en = "Area of Effect (AOE) skills target multiple tiles with their effects instead of only a single tile."
        ru = "Атаки по области (с зоной действия) нацеливают свои эффекты на несколько клеток, а не на одну."
    }
    {
        en = "Fatality"
        ru = "Смертельные удары"
    }
    {
        en = "Fatalities are special forms of death which depict a certain gruesomeness beyond the ordinary. Fatalities include:\n- Decapitation - removing the target's head.\n- Disembowelment - opening up the target's belly to spill the guts.\n- Smashing - smashing the target's head into bits."
        ru = "Смертельные удары - это особые формы убийства, выходящие за рамки обычного и сопровождающиеся особой анимацией. К смертельным ударам относятся:\n• Обезглавливание - лишение головы.\n• Вспарывание - вскрытие живота противника, при котором его кишки вываливаются наружу.\n• Разбивание - разбивание головы цели на кусочки."
    }
    {
        en = "Turn"
        ru = "Ход"
    }
    {
        en = "Combat in battle brothers is turn-based. Each combat consists of a series of [rounds|Concept.Round]. During a round, characters act in turns. A character's position in the turn order is determined by the character's [Initiative|Concept.Initiative] relative to other characters.\n\n[Effects|Concept.StatusEffect] that last a certain number of turns last until the character has started or ended their turn that many times, depending on whether the [effect|Concept.StatusEffect] expires at the start or end of the turn respectively."
        ru = "Сражение в боевых братьях пошаговое. Каждый бой состоит из серии [ходов боя|Concept.Round]. Во время хода боя персонажи действуют по очереди. Позиция персонажа в очерёдности действий определяется его [инициативой|Concept.Initiative] относительно других персонажей.\n\n[Эффекты|Concept.StatusEffect], длящиеся определённое количество [ходов|Concept.Turn], действуют до тех пор, пока персонаж не начнёт или не закончит свой [ход|Concept.Turn] столько же раз, в зависимости от того, истекает ли [эффект|Concept.StatusEffect] в начале или в конце [хода|Concept.Turn] соответственно."
    }
    {
        en = "Round"
        ru = "Ход боя"
    }
    {
        en = "Combat in battle brothers is turn-based. Each combat consists of a series of rounds. During a round, characters act in [turns|Concept.Turn]. A round ends when all characters have ended their [turns|Concept.Turn]."
        ru = "Сражения в игре 'Боевые братья' пошаговые. Каждый бой состоит из серии ходов. Во время хода боя персонажи действуют в порядке [ходов|Concept.Turn]. Ход боя заканчивается, когда все персонажи завершили свои личные [ходы|Concept.Turn]"
    }
    {
        en = "Zone of Control"
        ru = "Зона контроля"
    }
    {
        en = "Most melee characters exert Zone of Control on their surrounding tiles. Trying to move out of enemy Zone of Control will trigger one free attack from each controlling enemy until the first attack hit or every attack missed. A hit will cancel the movement."
        ru = "Большинство персонажей с оружием ближнего боя устанавливают зону контроля на окружающие их клетки. Попытка выйти из зоны контроля противника вызовет его бесплатную атаку от каждого врага с зоной контроля - пока первая из них не попадёт в цель или каждая свободная атака не промахнётся. Попадание свободной атакой отменяет перемещение."
    }
    {
        en = "Bag Slots"
        ru = "Ячейки сумок"
    }
    {
        // BagSlots = ::MSU.Class.BasicTooltip("Bag Slots", ::Reforged.Mod.Tooltips.parseString("Bag slots can be used to store additional weapons or utility items for use during combat. Every character has " + ::new("scripts/items/item_container").getUnlockedBagSlots() + " bag slots by default and can have a maximum of " + ::Const.ItemSlotSpaces[::Const.ItemSlot.Bag] + ".")),
        plural = "n"
        en = "Bag slots can be used to store additional weapons or utility items for use during combat. Every character has <n:int> bag slots by default and can have a maximum of <n2:int>."
        n1 = "Ячейки сумки позволяют взять в бой запасное оружие или полезные предметы. Обычно у персонажа <n> ячейка сумки, а может быть до <n2>."
        n2 = "Ячейки сумки позволяют взять в бой запасное оружие или полезные предметы. Обычно у персонажа <n> ячейки сумки, а может быть до <n2>."
        n5 = "Ячейки сумки позволяют взять в бой запасное оружие или полезные предметы. Обычно у персонажа <n> ячеек сумки, а может быть до <n2>."
    }
    {
        en = "Hybrid Weapon"
        ru = "Гибридное оружие"
    }
    {
        en = "Hybrid Weapons are weapons with two or more weapon types. Non-Hybrid Weapons have only one weapon type."
        ru = "Гибридное оружие сочетает в себе детали и признаки нескольких разных видов оружия. Негибридное оружие, это классическое оружие, принадлежащее только к одному виду."
    }
    {
        en = "Trait"
        ru = "Черты"
    }
    {
        en = "Characters can have several traits that are semi-permanent and represent aspects of their personality. Traits are different from [perks|Concept.Perk] and cannot be learned through [experience|Concept.Experience] or [level-ups|Concept.Level]. Traits can give various bonuses or maluses for example: [$ $|Skill+huge_trait] and [$ $|Skill+tiny_trait]."
        ru = "Персонажи могут иметь несколько черт отражающих различные стороны их личности. Они отличаются от [навыков|Concept.Perk] и не могут быть приобретены с помощью [опыта|Concept.Experience] или [повышения уровня|Concept.Level], однако, некоторые из них могут быть приобретены или утрачены в ходе некоторых событий. Черты могут давать различные бонусы или штрафы, например: [$ $|Skill+huge_trait] и [$ $|Skill+tiny_trait]."
    }
    // FILE: mod_reforged/msu_systems/tooltips.nut
    {
        en = "How predicted chances to hit and to be hit are shown in combat."
        ru = "Как показывать в бою прогноз шансов попасть и получить удар."
    }
    {
        // ret.push({ id = id++, type = "hint", icon = "ui/icons/mouse_left_button.png", text = "Click or press " + ::Reforged.Mod.Keybinds.getKeybind("Tactical_CycleHitchanceDisplay").getKeyCombinationsCapitalized() + " to cycle" });
        mode = "pattern"
        en = "Click or press <k:str> to cycle"
        ru = "Щёлкните или нажмите <k>, чтобы переключить"
    }
    {
        en = "Switch to Perk Groups"
        ru = "Переключиться на группы навыков"
    }
    {
        en = "Switch to Perk Tree"
        ru = "Переключиться на дерево навыков"
    }
    {
        en = "Switch to Description"
        ru = "Перейти к описанию"
    }
    {
        en = "Click to switch"
        ru = "Нажмите для переключения"
    }
    {
        en = "Click to focus"
        ru = "Нажмите для сосредоточения"
    }
    {
        en = "Click to focus on the objectives for this contract"
        ru = "Нажмите, чтобы сосредоточиться на целях этого контракта"
    }
    {
        en = "You can only have one contract active at a time"
        ru = "Вы не можете принять больше одного контракта"
    }
    {
        en = "Dismiss contract"
        ru = "Расторгнуть контракт"
    }
    {  // noqa: unmatched
        // text = format("Wait Round (%s)", ::MSU.System.Keybinds.KeybindsByMod["mod_reforged"]["Tactical_WaitRound"].getKeyCombinations())
        mode = "pattern"
        en = "Wait Round (<k:str>)"
        ru = "Ожидание раунда (<k>)"
    }
    // en = "Wait Round (<::MSU.System.Keybinds.KeybindsByMod[>mod_reforged<][>Tactical_WaitRound<].getKeyCombinations()>)"
    {
        en = "Have all your characters use [Wait|Concept.Wait] on their [turn|Concept.Turn]."
        ru = "Все персонажи используют [ожидание|Concept.Wait] в свой [ход|Concept.Turn]"
    }
    // FILE: mod_reforged/scouting_overlay.nut
    // en = "garrison"
    // en = "faction"
    // en = "|<b.id>:<b.stage>:<b.progress>:<1>:<1>"
    // FILE: mod_reforged/ui/reforged_js_connection.nut
    // en = "ReforgedJSConnection"
    // en = "entity"
    // FILE: scripts/!mods_preload/mod_reforged_assets/mod_reforged_assets_registration.nut
    // en = "Reforged Mod Assets"
    // FILE: scripts/!mods_preload/mod_reforged.nut
    // en = "Reforged Mod"
    // en = "AI"
    {
        // if (_setting.set(true)) _setting.lock(format("Required by %s (%s)", ::Reforged.Name, ::Reforged.ID));
        mode = "pattern"
        en = "Required by <n:str> (<id:str>)"
        ru = "Требуется для <n> (<id>)"
    }
    {
        // else ::MSU.QueueErrors.add(format("%s (%s) requires the MSU setting \'%s\' to be \'%s\'", ::Reforged.Name, ::Reforged.ID, _setting.getID(), _value + ""));
        mode = "pattern"
        en = "<n:str> (<id:str>) requires the MSU setting '<s:str>' to be '<v:str>'"
        ru = "<n> (<id>) требует, чтобы настройка MSU '<s>' была '<v>'"
    }
    // FILE: scripts/ai/tactical/behaviors/ai_rf_cover_ally.nut
    // en = "* <_entity.getName()>: Using <this.m.Skill.getName()> to help <this.m.TargetAlly.getName()>"
    // en = " to go against <this.m.TargetEnemy.getName()>!"
    // en = " get out of trouble!"
    // FILE: scripts/ai/tactical/behaviors/ai_rf_passing_step.nut
    // en = "<skill.getName()> against <target.getName()> in <tile.getDistanceTo(myTile)> steps"
    // en = "Path <i>: "
    // en = "BasePath : <paths.find(path.BasePath)> | "
    // en = "myTile, "
    // FILE: scripts/crafting/blueprints/rf_grave_chill_bomb_blueprint.nut
    // en = "<this.blueprint.getName()> (x2)"
    // FILE: scripts/entity/tactical/enemies/rf_bandit_baron.nut
    // en = "randomtown"
    // FILE: scripts/entity/tactical/enemies/rf_draugr.nut
    // en = "Corpse"
    // FILE: scripts/entity/tactical/enemies/rf_zombie_hero.nut
    {
        // this.m.Name = "Headless " + ::Const.Strings.EntityName[this.m.Type];
        mode = "pattern"
        en = "Headless <n:str>"
        ru = "Безголовый <n:t?>"
    }
    // FILE: scripts/entity/tactical/enemies/rf_zombie_orc.nut
    // en = "A <this.getName()>"
    // FILE: scripts/entity/tactical/humans/rf_heralds_bodyguard.nut
    {
        en = "Guard's Repel"
        ru = "Защитный барьер"
    }
    {  // noqa: unmatched
        // text = ::MSU.Text.colorNegative("This skill is only available to " + entityNamePlural + " using a " + weapon.getName())
        mode = "pattern"
        en = "<o:tag>This skill is only available to <who:str> using a <w:str><c:tag>"
        ru = "<o>Это умение доступно, только если <who:t?> использует <w:t?><c>"
    }
    // en = "<::MSU.Text.colorNegative(This skill is only available to  + entityNamePlural +  using a  + weapon.getName())>"
    // FILE: scripts/entity/tactical/objects/rf_barrows.nut
    {
        en = "Barrow"
        ru = "Курган"
    }
    {
        en = "Presumably the last resting place of someone who died long ago."
        ru = "Предположительно, последнее пристанище того, кто умер давным-давно."
    }
    {
        en = "Empty"
        ru = "Пусто"
    }
    {
        en = "Contains a corpse"
        ru = "Содержит труп"
    }
    // FILE: scripts/entity/tactical/objects/rf_barrows_horns.nut
    {
        en = "Large horns and bones"
        ru = "Крупные рога и кости"
    }
    {
        en = "The remains of large animals."
        ru = "Останки крупных животных."
    }
    // FILE: scripts/entity/tactical/objects/rf_barrows_large.nut
    {
        en = "Runestone"
        ru = "Рунический камень"
    }
    {
        en = "A large stone with runes carved into it."
        ru = "Большой камень с вырезанными на нём рунами."
    }
    // FILE: scripts/entity/world/locations/rf_bandit_fort_location.nut
    {
        en = "A stone fortress where elite bandits train, plan their raids and revel in luxury from their plundered treasures."
        ru = "Каменная крепость, в которой отъявленные разбойники тренируются, организуют свои набеги и наслаждаются роскошью награбленных сокровищ."
    }
    // FILE: scripts/events/events/location/rf_draugr_location_enter_event.nut
    {
        en = "As you approach..."
        ru = "По мере приближения..."
    }
    // en = "A"
    {
        en = "Prepare the attack."
        ru = "Приготовиться к нападению."
    }
    {
        en = "Fall back for now."
        ru = "Пока что отступим."
    }
    {
        en = "The land rises into low, rounded mounds of stone and frozen earth, each marked by crude standing slabs worn smooth by wind and time. The air here is unnaturally still, the cold sharper than it should be, and your men grow quiet without being told. Whatever was buried in these barrows was meant to stay undisturbed.\n\nThen you hear it. A chant, slow and measured, carried across the stones like a funeral dirge without end. At the center of the mounds stands a lone figure, unmoving, his voice grinding on as if he has never known fatigue. As the chant continues, the earth itself begins to answer, barrow after barrow cracking open as pale shapes claw their way free.\n\nWeapons are drawn as the dead rise, some little more than frozen thralls, others clad in ancient mail that still bears the marks of careful burial. Their voices rasp as they move, not quite speech, not quite breath, and the sound sets teeth on edge. The chanting does not falter, nor does the chanter acknowledge your presence.\n\n%randombrother% mutters that these graves were stocked with offerings. Coin, arms, perhaps relics meant to honor the dead, and that such places are rarely poor. You know he's right, but as the chant presses down on your thoughts and the dead gather in number, it's clear that any riches here will be paid for in blood."
        ru = "Среди замёрзшей равнины вздымаются невысокие округлые курганы из грубых каменных плит, сглаженные ветром и временем. Воздух здесь неестественно неподвижен, холод пронзительнее, чем должен быть, а ваши люди замолкают без приказа. То, что было похоронено в этих курганах, должно было остаться нетронутым.\n\nЗатем вы слышите пение. Медленное и размеренное, оно разносится над камнями, словно бесконечная погребальная песнь. В центре курганов застыла одинокая фигура, её голос звучит, словно он никогда не знал усталости. Пение продолжается, и сама земля начинает отвечать ему, один за другим входы курганов раскалываются, и бледная нежить выбирается наружу.\n\nОружие обнажено, мертвецы поднимаются, некоторые - всего лишь замёрзшие рабы, но другие закованы в древние кольчуги, всё ещё целые из-за тщательного погребения. Их голоса хрипят при движении - это не речь и не дыхание, но ваша кровь стынет в жилах. Пение всё продолжается, и пока никто не замечает вашего присутствия.\n\n%randombrother% бормочет, что в этих гробницах должны храниться богатые подношения. Золото, оружие, быть может реликвии, дабы почтить мертвых, - такие места редко бывают бедными. Вы знаете, что он прав, но пение давит на ваши мысли, а мертвецы всё прибывают в числе, потому любые богатства будут оплачены кровью."
    }
    {
        en = "The barrows come into view like old scars upon the land, their stones stacked with care that speaks of reverence rather than haste. Frost clings to everything, and even the wind seems reluctant to pass through the place. Your men slow their pace, glancing from mound to mound, as though expecting something to rise at any moment.\n\nA voice answers their unease. It comes from among the stones, low and droning, repeating words worn thin by centuries of use. A solitary figure stands watch over the graves, his form stiff and rimed with ice, chanting without pause or inflection. With each verse, the ground trembles, and hands break through the soil, followed by helms, mail, and dead eyes that fix upon the living.\n\nThe risen Barrowkin move with purpose, drawn together by the chant, their presence pressing down on the spirit. No man feels the urge to shout or boast here. Only the need to brace, to endure. The chanter's voice binds them, steady and unyielding, as if this was always how the barrows were meant to answer intruders.\n\n%randombrother% whispers that these mounds must hold more than bones, that no people would guard empty graves for this long. You weigh the promise of buried wealth against the certainty that once blades are drawn, the chant will only grow louder, and the dead more numerous."
        ru = "Курганы предстают перед глазами, как старые шрамы на земле, их камни сложены с заботой, говорящей скорее о благоговении, чем о спешке. Иней цепляется за всё, и даже ветер, кажется, не решается веять над могилами. Ваши люди замедляют шаг, разглядывая то один курган, то другой, словно ожидая, что вот-вот что-то случится.\n\nРаздавшийся голос подтверждает их тревоги. Он доносится из-за камней, низкий и монотонный, повторяя слова, источённые веками использования. Одинокая фигура стоит на страже могил, застывшая и покрытая инеем, поющая непрестанно и монотонно. С каждым стихом земля дрожит, руки прорывают почву, за ними следуют шлемы, кольчуги и мёртвые глаза, устремленные на живых.\n\nПоднявшиеся курганники движутся на вас, притянутые пением, их присутствие подавляет храбрость. Ни один человек здесь не почувствует желания кричать или хвастаться. Есть лишь необходимость крепиться и выстоять. Голос певца связывает их, ровный и непреклонный, словно сами курганы отвечают вашему вторжению.\n\n%randombrother% шепчет, что эти курганы должны хранить нечто большее, чем кости, что никто не стал бы так долго охранять пустые могилы. Вы взвешиваете обещание погребённого богатства против уверенности в том, что, как только мечи будут обнажены, пение станет только громче, а мёртвых - больше."
    }
    {
        en = "The crypt rises from the frost like a clenched fist of stone, its entrance marked by carvings of warriors long since stripped of name and meaning. Snow lies undisturbed before it, but the stillness feels forced, held in place by something watching from within. Your breath fogs as the cold deepens, seeping through mail and fur alike.\n\nA chant echoes from the dark beyond the doorway, its rhythm measured and patient, as if time itself bends around it. The voice carries through soil and stone as the earth answers. Barrowkin rise, clad in armor that speaks of deliberate honor rather than mass burial.\n\nSomewhere behind those walls, you sense a heavier tread waiting. This crypt was raised to hold a hero, a figure venerated enough to be sealed away with weapons and relics meant to follow them into whatever came after. The dead outside do not wander. They hold ground, as though guarding the moment yet to come.\n\n%randombrother% says this place reeks of old glory and old mistakes, and that crypts like these are never empty-handed. You know he's thinking of famed steel and grave-goods untouched by living hands, but first you'll have to silence the chant that keeps raising the dead."
        ru = "Крипта поднимается из замерзшей земли, словно сжатый каменный кулак, её вход отмечен титулами воинов, давно лишённых имени и смысла. Снег лежит нетронутым перед ней, но неподвижность кажется вынужденной, созданной чем-то, наблюдающим изнутри. Ваше дыхание сдавливает, когда холод усиливается, проникая сквозь кольчугу и меха.\n\nПение эхом разносится из темноты за дверным проёмом, его ритм размеренный и терпеливый, словно само время изгибается вокруг него. Голос проникает сквозь почву и камень, когда земля отвечает. Курганники поднимаются, одетые в доспехи, которые говорят о намеренной чести, а не о массовом захоронении.\n\nГде-то за этими стенами вы чувствуете более тяжёлую поступь, ожидающую своего часа. Эта крипта была воздвигнута, чтобы вместить героя, фигуру, почитаемую настолько, что её запечатали с оружием и реликвиями, которые должны были последовать за ними в иной мир. Мёртвые снаружи не просто бродят. Они держат позицию, словно охраняя момент, который ещё не наступил.\n\n%randombrother% говорит, что это место пропитано старой славой и старыми ошибками, и что такие крипты никогда не пустуют. Вы знаете, он думает о прославленной стали и погребальных дарах, не тронутых живыми руками, но сначала вам придется заставить замолчать пение, которое продолжает поднимать мёртвых."
    }
    {
        en = "The fane is carved into the mountain itself, its stone face worked into pillars and lintels that once marked a hall of gathering. Wind howls through the entrance, carrying with it a chill that feels older than the snow beneath your boots. This place was not built to hide the dead, but to house them in state.\n\nWithin, a chant echoes from vaulted stone, deep and resonant, as though the mountain answers it in kind. A lone chanter stands at the threshold, his voice rising and falling in a cadence that feels ceremonial rather than watchful. At his call, the dead emerge, stepping forth from shadowed halls and sealed chambers.\n\nThese Barrowkin bear the marks of rank and lineage. Their armor is decorated, their weapons wrought with care, and they move with the certainty of those who were once followed into battle. The chant binds them together while pressing down on your men like the weight of an unseen crowd, smothering any spark of bravado before it can take hold.\n\n%randombrother% speaks low, naming this place a hall of ancestors, the kind raised for kings, champions, and those buried with their kin and their warbands alike. There will be riches here beyond counting, he says, but they were never meant for the living. To take them, you will have to break the rite that keeps the dead enthroned and face whatever champions wait deep within."
        ru = "Святилище вырезано прямо в горе, её каменный лик оформлен в виде столбов и притолок, когда-то обрамлявших зал собраний. Ветер завывает у входа, неся с собой холод, который кажется старше снега под вашими сапогами. Это место было построено не для того, чтобы скрывать мёртвых, а чтобы размещать их в состоянии боеготовности.\n\nИзнутри, сквозь каменные своды разносится пение, глубокое и звучное, словно гора вторит ему в ответ. Одинокий певец стоит на пороге, его голос поднимается и падает в ритме, который кажется церемониальным, а не караульным. По его зову появляются мёртвые, выступая из затененных залов и запечатанных камер.\n\nКурганники несут на себе следы ранга и происхождения. Их доспехи украшены, их оружие изготовлено умелой рукой, и они двигаются с уверенностью тех, за кем когда-то следовали в бой. Пение связывает их вместе, одновременно давя на ваших людей, как вес невидимой толпы, заглушая любую искру бравады, прежде чем она успеет возникнуть.\n\n%randombrother% говорит тихо, называя это место залом предков, тем, что воздвигали для королей, чемпионов и тех, кого хоронили с их родней и дружинами. Там будут несметные богатства, говорит он, но они никогда не предназначались для живых. Чтобы забрать их, вам придется нарушить обряд, который удерживает мёртвых на троне, и встретиться с теми чемпионами, что ждут в глубине."
    }
    {
        en = "The mountain's face has been shaped into something that resembles a hall rather than a tomb, its entrance wide and deliberate. Stone pillars rise like frozen sentinels, their carvings dulled by centuries of wind and ice. This is no ordinary burial hall, it is a place built to endure the grinding of time.\n\nA chant fills the fane, echoing from deep within, layered and heavy, as though repeated by voices long since stilled. The chanter stands unmoving, his vigil uninterrupted by your approach, and with every measured verse more of the dead take their places. They do not rise in disorder; they assemble.\n\nYou feel eyes upon you from the dark beyond the pillars. Somewhere in the depths lie those for whom this hall was raised. Kings, heroes of ages past, buried with their families, their guards, and the relics of their rule. The dead outside hold their ground, as if awaiting the moment their betters are called to rise.\n\n%randombrother% mutters that fanes like this are spoken of in old tales, where clans gathered to honor their rulers even after death. If the stories hold true, then famed arms and ancient wealth lie within, but so do the dead who were trusted to wield them forever."
        ru = "Лик горы был преобразован во нечто, напоминающее скорее зал, а не гробницу, его вход широк и продуман. Каменные колонны возвышаются, как замерзшие стражи, их резьба потускнела от веков ветра и льда. Это не обычный погребальный зал, это место, построенное, чтобы выдержать течение времени.\n\nПение наполняет святилище, эхом разносясь из глубины, слоистое и тяжёлое, словно повторяемое давно умолкшими голосами. Певец стоит неподвижно, его бдение не прерывается вашим приближением, и с каждым размеренным стихом появляется всё больше мёртвых. Они поднимаются не в беспорядке; они занимают места в строю.\n\nВы чувствуете взгляды из темноты за колоннами. Где-то в глубине лежат те, ради кого был воздвигнут этот зал. Короли, герои давно минувших эпох, похороненные со своими семьями, своими стражами и реликвиями своего правления. Мёртвые снаружи держат позицию, словно ожидая момента, когда их повелителей призовут подняться.\n\n%randombrother% бормочет, что о таких святилищах говорят в старых сказаниях, где кланы собирались, чтобы чтить своих правителей даже после смерти. Если истории хоть сколько-нибудь правдивы, то внутри находятся прославленное оружие и древние сокровища, но также и мёртвые, которым было доверено владеть ими вечно."
    }
    // FILE: scripts/events/events/rf_oathtakers_take_oaths_in_regular_origins_event.nut
    {
        en = "The Turning of the Oaths"
        ru = "Отказ от обетов"
    }
    {
        en = "[img]gfx/ui/events/event_183.png[/img]{You catch sight of %bro1% before dawn, moving at the far edge of the camp where the firelight dies and the mist hangs low. A lone figure, armored and still, standing as though waiting for a judgment only he can hear.\n\nHe kneels in the dirt with slow, deliberate care. There is no prayer. No whisper. Just the rasp of his gauntlet brushing the ground as he sets down a small token. An iron charm worn thin by constant handling. You've seen him touch it after skirmishes, as if checking whether it still held whatever weight he assigned it. Now he leaves it behind without hesitation, as though it has finally served its purpose.\n\nAfter a while he draws another object from a pouch at his belt. You cannot quite make it out in the dim light. A carved sliver of wood, perhaps, or a scrap of cloth knotted with twine. He ties it to his harness with a movement that is neither reverent nor careless. More like a soldier tightening a strap before battle, accepting whatever burden comes with it.\n\nWhen he finally stands, his face gives nothing away. But there is a subtle shift in his bearing, the kind that only reveals itself after you've marched many days beside a man. A new tension. A new quiet. A new resolve. The Oathtaker has shed his old vow and taken a new one. Whatever he decided in the cold dark will shape the battles ahead, for him and for you.}"
        ru = "[img]gfx/ui/events/event_183.png[/img]{Вы замечаете его ещё до рассвета. %bro1% появился у границы лагеря, где гаснет свет костра, поглощаемый стелющимся туманом. Одинокий силуэт в доспехах застыл недвижимо, словно ожидая суда, слышимого только ему.\n\n%bro1% опускается на колени в грязь с медленной, осознанной осторожностью. Молитв нет. Никаких шёпотов. Лишь скрип перчатки, касающейся земли, на которую он опускает небольшой знак. Железный амулет, изношенный от постоянного использования. Вы видели, как он прикасался к нему после стычек, проверяя, сохранился ли знак, несмотря на груз, тяготящий его. Теперь %bro1% оставляет его без колебаний, как будто амулет наконец выполнил своё предназначение.\n\nЧерез некоторое время он достаёт из сумки на поясе ещё один предмет. В тусклом свете не разобрать, что это: резной кусок дерева или перевязанная ткань. %bro1% привязывает его к броне, не благоговейно и не небрежно - как делает воин, затягивающий ремень перед битвой, принимая на себя всю её тяжесть.\n\nКогда брат встаёт, его лицо спокойно. Но в нём всё же есть едва заметное различие, которое вы можете уловить, лишь поскольку провели множество дней рядом с ним. Новое напряжение. Новая тишина. Новая решимость. Принёсший обет отказался от старой клятвы и принял новую. Его решение в холодной тьме определит предстоящие битвы - для него и для вас.}"
    }
    {
        en = "I will never understand him."
        ru = "Я никогда не пойму его."
    }
    {
        en = "[img]gfx/ui/events/event_183.png[/img]{You wake in the small hours to the low murmur of movement. Armor shifting, boots scuffing earth, the muted clatter of men who try not to wake the camp. The Oathtakers are awake... always earlier than any sane sellsword has reason to be.\n\nThey gather at the edge of the camp, forming a tight circle like men preparing for a punishment rather than a rite. Heads bowed. You've seen them do this before, and you've yet to decide whether it resembles a confession or a soldier's cold appraisal of his own kit. Perhaps with the Oathtakers there is no difference.\n\nAfter some time %bro1% draws out a token, an iron charm rubbed raw by sweat and time, and drops it to the dirt. %bro2% sets down a strip of cloth, crusted with the dried edge of blood, who knows whether his or another's. These are the remnants of whatever oaths they carried before. Burdens taken, tasks finished, vows broken or completed. Nothing about the way they abandon their relics tells you which.\n\nYou watch as %bro1% retrieves a different token from his person. Others carve new notches into their shields or tie lengths of cord around their wrists. %bro2% drives a nail through a piece of leather and fixes it to his harness, as though fastening a verdict to his own chest. Whatever meaning these gestures hold, it is not meant for you. You only understand that new promises have been taken.\n\nWhen the circle breaks, the men return to their places with a steadiness that borders on grim resolve. Their faces have the hollow calm of men who expect to bleed, and intend to do so with purpose. Whatever their symbols represent, they bear them with the certainty of men who believe the world itself bends around their choices.\n\nYou feel the weight of their ritual settling over the camp like the fog that crawls up from the low fields, quiet at first, then undeniable. The Oathtakers have shed old vows and taken new ones. Whatever they decided in the cold dark will shape the battles ahead, for them and for you.}"
        ru = "[img]gfx/ui/events/event_183.png[/img]{Вы просыпаетесь после полуночи от тихого шума. Доспехи скрипят, сапоги шаркают по земле, люди говорят шёпотом, пытаясь не разбудить весь лагерь. Принёсшие обет проснулись раньше, чем следовало бы любым наёмникам.\n\nОни собираются на краю лагеря, создавая плотный круг. Головы опущены. Вы уже видели подобное раньше, но всё еще гадаете, похоже ли это на исповедь или всё же на проверку воинами своего снаряжения. Возможно, для принёсших обет разницы и не существует.\n\nСпустя некоторое время %bro1% достаёт знак - железный амулет, до блеска вытертый потом и временем. Он бросает его в грязь. %bro2% кладёт на землю полоску ткани, покрытую засохшей кровью. Неизвестно, чья это кровь - своя или чужая. Это символы тех обетов, которые они давали раньше. Бремя взято, задачи выполнены, клятвы нарушены или исполнены до конца. Их расставание с реликвиями ничего не говорит о том, что действительно произошло.\n\nВы видите, как %bro1% надевает другой амулет. Иные ставят новые метки на своих щитах или повязывают ленты на запястья. %bro2% прокалывает гвоздем кусок кожи и прикрепляет его к своей броне, будто закрепляя приговор судьи на своей груди. Эти жесты не предназначены для вас, но вы понимаете, что даны новые обещания.\n\nКогда круг размыкается, братья возвращаются на свои места с мрачной решимостью. Их лица спокойны - спокойны ожиданием скорого кровопролития и готовностью к нему. Они несут свои символы с уверенностью, веря, что от их выбора зависит судьба мира.\n\nТяжесть их ритуала окутывает лагерь, словно туман с полей, призрачный, но неостановимый. Принёсшие обет отказались от прежних клятв и приняли новые. Их решение в холодной темноте определит ход будущих сражений, как для них, так и для вас.}"
    }
    {
        en = "I will never understand them."
        ru = "Я никогда не пойму их."
    }
    {
        // text = format("%s%s%s",
        //   bro.getName(),
        //   currentOath != null ? " completes " + currentOath.getName() + " and" : "",
        //   " takes " + newOath.getName())
        mode = "pattern"
        en = "<who:str> completes <a:str> and takes <b:str>"
        ru = "<who> исполняет <a:t?> и приносит <b:t?>"
    }
    {
        // text = format("%s%s%s",
        //   bro.getName(),
        //   currentOath != null ? " completes " + currentOath.getName() + " and" : "",
        //   " takes " + newOath.getName())
        mode = "pattern"
        en = "<who:str> takes <a:str>"
        ru = "<who> приносит <a:t?>"
    }
    // en = "bro1"
    // en = "bro2"
    // FILE: scripts/events/events/scenario/rf_old_swordmaster_scenario_intro_event.nut
    {
        en = "[img]gfx/ui/events/event_17.png[/img]The candle's flame wavered in the draft, casting long shadows against the rough-hewn walls of your cabin. This place, nestled on the edge of the wild forest, has been your sanctuary for decades. Here, you honed your craft, shaping your body into a weapon and your mind into a whetstone. The sword has been your sole companion. A silent partner in battles fought and victories claimed. Yet now, as the twilight of your life closes in, you find yourself not thinking of wars or triumphs, but of silence... the silence that will follow you when you are gone.\n\nIt's a peculiar thing, the passage of time. The strength in your arms, once unyielding, now falters. Your once-steady hands quiver, though the spirit within them still burns. And with every creak of these old bones, you feel the weight of a lifetime of knowledge that will vanish like morning mist if left unshared. The art of the sword is not merely a dance of steel; it is a philosophy, a discipline, a way of seeing the world. It is the rhythm of breath in chaos, the calm at the heart of the storm. It has shaped you, but what worth is it if it shapes no one else?\n\nThere must be someone out there. A seeker, a wanderer, perhaps even a fool. Someone worthy of this craft. You think back to the wonder and excitement you felt when you first took up the sword, the thrill of discovery in every lesson, and the awe of realizing how much there was to learn. That same spark must exist in someone now, someone who can take what you've spent a lifetime mastering and carry it forward, refining it, living it, teaching it.\n\nAnd so, you resolve to teach. Not to preserve your name, for names are fleeting, but to give this knowledge a life beyond your own. The way of the sword is not yours to keep; it is a river, flowing from one hand to the next. You will seek those who are willing to learn. The silence you shall leave behind will not be empty, but filled with the echoes of steel meeting steel, of wisdom passed from master to student.\n\nThe candle burns low, yet its light is enough to guide you. And as you rise, your sword resting against the wall like an old friend, you feel a strange sense of hope. Your life is no longer just your own; it is a bridge to those who will come after. Let them come. You will teach them all you know."
        ru = "[img]gfx/ui/events/event_17.png[/img]Пламя свечи мерцает на сквозняке, отбрасывая длинные тени на грубо сколоченные стены вашей хибары. Это место на краю дикого леса служило вашим убежищем на протяжении десятилетий. Здесь вы оттачивали своё мастерство, превращая тело в оружие, а разум - в точильный камень. Меч был вашим единственным спутником - молчаливым партнёром в битвах и победах. Но сейчас, на закате жизни, вы думаете не о войнах и не о победах, а о тишине - тишине, что последует, когда вас не станет.\n\nСвоеобразная штука - течение времени. Ваша сила, некогда непоколебимая, ныне ослабевает. Ваши некогда твёрдые руки дрожат, хотя дух в них всё ещё горит. И с каждым скрипом этих старых костей вы чувствуете груз знаний, накопленных за всю жизнь, - знаний, что исчезнут, как утренний туман, если ими не поделиться. Искусство меча - это не просто танец стали; это философия, дисциплина, способ познания мира. Это ритм дыхания в хаосе, спокойствие в сердце бури. Оно создало вас, но что толку, если оно не создаст никого другого?\n\nДолжен же быть кто-то на свете - искатель, странник, пусть даже глупец, - достойный этого ремесла. Вспомните, какое удивление и волнение вы испытывали, когда впервые взяли в руки меч, как трепетно открывали для себя каждый урок и как благоговели, осознавая, сколь многому ещё предстоит научиться. Та же искра должна быть в ком-то ином, в ком-то способном принять то, что вы осваивали всю жизнь, и нести это вперёд, совершенствуя, живя и обучая.\n\nИ вот вы решаете стать учителем. Не для того, чтобы сохранить своё имя, ведь имена быстротечны, а для того, чтобы дать накопленным знаниям жизнь - за пределами вашей собственной. Путь меча не принадлежит лишь вам, он - река, перетекающая из рук в руки. Вы будете искать тех, кто готов учиться. Тишина, что вы оставите после себя, будет не пустотой, а мудростью, наполненной эхом встреч стали со сталью, мудростью, передаваемой от учителя к ученику.\n\nСвеча горит слабо, но её света достаточно, чтобы направлять вас. И когда вы поднимаетесь к мечу, что опирается о стену, словно старый друг, вы чувствуете странное чувство надежды. Ваша жизнь более не принадлежит вам, она - мост к тем, кто придёт после вас. Так позвольте им прийти. Вы научите их всему, что знаете сами."
    }
    {
        en = "It is time..."
        ru = "Время пришло..."
    }
    // en = "B"
    {
        en = "Ok"
        ru = "Всё понятно."
    }
    {
        en = "Origin Description"
        ru = "Описание происхождения"
    }
    {
        en = "The Last Lesson"
        ru = "Последний урок"
    }
    // en = "home"
    // FILE: scripts/events/events/scenario/rf_old_swordmaster_scenario_no_recruits_force_end_event.nut
    {
        en = "[img]gfx/ui/events/event_17.png[/img]Age seems to follow you like a constant spectre, watching and waiting with every step. You set out upon this journey %OOC%because%OOC_OFF% of such feelings, not wanting to waste the knowledge handed down to you by your own instructors. At night, though, you have found yourself without any novices to shape into warriors of the future. Scions of your new 'school' to carry on and gain renown for their masterful bladesmanship. What is this all for, if not to teach others..?\n\nRealizing your failures, you set aside your blade once more, turning about and heading back to your meager estate. Perhaps this was all a waste of time, a lesson in loneliness and foolhardy wanderlust. If only you had some students to guide, to carry on your legacy… alas, that has now passed you by. You will die a weak old man, and will take your knowledge to your grave."
        ru = "[img]gfx/ui/events/event_17.png[/img]Возраст, кажется, постоянно следует за вами, словно призрак, наблюдая и считая каждый шаг. Вы отправились в это путешествие %OOC%в попытке избежать%OOC_OFF% подобных ощущений, не желая утратить знания, переданные вам вашими собственными наставниками. Однако, этой ночью вы оказались без единого ученика, которых можно было бы превратить в воинов со временем. Ведь именно потомки вашей новой 'школы' должны были продолжить дело и прославиться своим мастерством владения клинком. Для чего всё это, если не для того, чтобы учить других?..\n\nОсознав свою неудачу, вы отложили клинок и направились обратно в своё скудное поместье. Возможно, всё это было пустой тратой времени, уроком одиночества и безрассудной жажды странствий. Если бы только у вас было несколько учеников, которых можно было бы направить по пути вашего наследия... увы, теперь вы лишились этого шанса. Вы умрёте немощным стариком, забрав свои знания в могилу."
    }
    {
        en = "Why did I even start... (End Campaign)"
        ru = "Зачем я вообще за это взялся... (Закончить кампанию)"
    }
    {
        // text = _event.m.Swordmaster.getName() + " gives up on his dream to pass along his knowledge"
        mode = "pattern"
        en = "<who:str> gives up on his dream to pass along his knowledge"
        ru = "<who> отказывается от мечты передать свои знания"
    }
    {
        en = "Failure"
        ru = "Это провал"
    }
    // FILE: scripts/events/events/scenario/rf_old_swordmaster_scenario_old_age_event_1.nut
    {
        en = "[img]gfx/ui/events/event_17.png[/img]{%SPEECH_START%Strike! Defend! Counter-thrust! Expose your enemy so you may strike them down!%SPEECH_OFF%You bark commands towards your wards, their lively drills repeating until they perfectly master the combination. Your chest swells with pride as you see one of your wards, %randombrother%, perfectly executing a diagonal slash, before pulling back into his guard and knocking away the counter blow - pushing the attack upwards and sliding his blade across to press it right into his partner's chest. He repeats the motion several times, with several different partners, until he meets your gaze.%SPEECH_ON%Master! Perhaps you would allow me to test the combination upon you? I believe I have mastered it!%SPEECH_OFF%With a chuckle, you nod and step forward. Taking a federschwert from another student and bracing yourself into a proper position. Raising both arms above your head, you set yourself into a high guard. Bending your creaky knees and awaiting the attack patiently. After a brief wait, he strikes. Leading with his wooden blade, he attempts to drive his weapon into your chest with a lunge. In response, you quickly bring down your guard and smack the weapon aside, pushing forward and attempting a thrust of your own. %randombrother% manages to raise up his weapon and bat your feder into the air, leaving you vulnerable for a brief moment - much to your surprise as your back knee starts to buckle under your own weight!\n\nJust before the counter-strike lands, you manage to step off-line and knock the blow away with a quick, half crescent cut. Striking both the blade and your ward's exposed weapon hand with the blunt metal. Crossing your wrists over and following through quite cleanly. Immediately your lively ward steps back and laughs, slapping the strike area and proclaiming %SPEECH_START%Hit!%SPEECH_OFF%Breath labors to get into your lungs after this display. A hint of fatigue creeping into your arms despite such a simple motion. One you have practiced many times before without breaking a sweat. Attempting to disguise this fatigue, you gesture %randombrother% closer and sit upon a tree stump, instructing him on how to better defend against longsword swings.}"
        ru = "[img]gfx/ui/events/event_17.png[/img]{%SPEECH_START%Выпад! Защита! Ответный удар! Обнажи врага, чтобы поразить его!%SPEECH_OFF%Вы резко выкрикиваете команды своим подопечным, их оживленные тренировки повторяются, пока они не освоят комбинацию в совершенстве. Ваша грудь вздымается от гордости, когда вы видите, как один из ваших подопечных, %randombrother%, идеально выполняет диагональный косой удар, а затем отступает в защиту и отражает встречный выпад - отбив атаку вверх и скользнув лезвием поперек, чтобы вдавить его прямо в грудь своего партнёра. Он повторяет это движение несколько раз, с разными партнёрами, пока не заметил ваш пристальный взгляд.%SPEECH_ON%Учитель! Может быть, вы позволите мне испытать эту комбинацию на вас? Мне кажется, я довёл её до совершенства!%SPEECH_OFF% Усмехнувшись, вы киваете и делаете шаг вперед. Вы берёте у другого ученика тренировочный меч и принимаете нужную стойку. Подняв обе руки над головой, вы принимаете в высокую защиту. Согнув скрипучие колени, вы терпеливо ждёте атаку. После небольшой паузы ученик наносит удар. Опираясь на деревянный клинок, он пытается вогнать оружие в вашу грудь, делая выпад. В ответ вы мгновенно выходите из защиты и отбиваете оружие в сторону, продвигаясь вперёд и пытаясь сделать выпад. %randombrother% успевает поднять оружие и отвести ваш удар в воздух, на мгновение оставив вас беззащитным. К вашему удивлению, в этот момент, ваше колено начинает подгибаться под вашим собственным весом!\n\nЗа секунду до контрудара вы успеваете отступить и отбить выпад быстрым взмахом в виде полумесяца. Вы наносите удар как по клинку, так и по открытой руке вашего подопечного. Скрестив запястья, вы чётко выполняете движение. Ваш бойкий подопечный отступает назад и смеётся, потирая место удара и провозглашая %SPEECH_START%Ранен!%SPEECH_OFF%Дыхание с трудом проникает в лёгкие после этой демонстрации. В руки закрадывается усталость, несмотря на то, что такое простое движение вы практиковали много раз до этого, даже не вспотев. Пытаясь скрыть эту усталость, вы жестом подзываете ученика поближе и усаживаетесь на пень, наставляя его, как лучше защищаться от ударов длинным мечом.}"
    }
    {
        en = "I've still got it!"
        ru = "Всё ещё хорош!"
    }
    {
        // text = _event.m.Swordmaster.getName() + " grows older"
        mode = "pattern"
        en = "<who:str> grows older"
        ru = "<who> стареет"
    }
    {
        // text = _event.m.Swordmaster.getName() + " loses the Juggernaut perk"
        mode = "pattern"
        en = "<who:str> loses the Juggernaut perk"
        ru = "<who> теряет навык 'Неумолимая сила'"
    }
    {
        // text = _event.m.Swordmaster.getName() + " will get weaker and lose Fatigue, Hitpoints and Initiative over time"
        mode = "pattern"
        en = "<who:str> will get weaker and lose Fatigue, Hitpoints and Initiative over time"
        ru = "<who> будет слабеть и со временем терять выносливость, ОЗ и инициативу"
    }
    {
        en = "A Simple Motion"
        ru = "Простое движение"
    }
    // FILE: scripts/events/events/scenario/rf_old_swordmaster_scenario_old_age_event_2.nut
    {
        en = "[img]gfx/ui/events/event_17.png[/img]{You wake up once more inside your humble tent to the bustle of your students preparing for the day. The scent of a freshly made stew of wild roots, game meat, and other dubiously sourced foodstuffs wafts across your numb nose. At first this seems like any other normal day, but that quickly changes as you rise from your bedroll. Laboring to rise to your feet, bright lights flash across your vision and dizziness takes hold of you as you wobble back and forth upon your normally deft and quick feet. This feeling fades as fast as it came, however, and you step out into the bright morning sunlight…\n\nSeveral of your students are already committed to the day. Stretching, lifting, running, and even training. Endless energy and stamina fill their bodies as they laugh and jest with one another. A sense of close comradery amongst them, together under your tutelage and leadership. %randombrother% looks at you and beams a smile forth, gesturing you closer to an iron pot precariously hung over a campfire.%SPEECH_ON%Master! Good morning to you! Come, sit with us!%SPEECH_OFF%With a small smile, you make your way over, as spry as ever, and sit down. Immersing yourself into the commotion and conversations of your students.%SPEECH_ON%It is good to see you up, some of us wondered if you would arise at all!%SPEECH_OFF%%randombrother2% jeers, nudging you playfully. You click your tongue, pausing midway through taking a bowl of food for yourself, and turn your head, cocking your brow.%SPEECH_ON%What do you mean?%SPEECH_OFF%He pauses and shrugs, choosing his words carefully.%SPEECH_ON%Well… You usually are up before us, is all. We worried you had perhaps fallen into a deep slumber.%SPEECH_OFF%He states hesitantly, squirming on the log he is sitting on.\n\nWith a scoff you shake your head.%SPEECH_ON%I'm not that damn old, watch your tongue. I am just as spry and lively as the rest of you lot. And don't you forget it!%SPEECH_OFF%You shake your fist and take a scoop of stew, dumping the slop into your wooden bowl and begin to eat silently. Deep down, you find yourself contemplating on the grim truth behind your student's lighthearted jest.}"
        ru = "[img]gfx/ui/events/event_17.png[/img]{Вы снова просыпаетесь в своей скромной палатке под суету учеников, готовящихся к новому дню. До вашего онемевшего носа доносится аромат свежеприготовленного рагу из диких кореньев, мяса дичи и других сомнительных продуктов. Поначалу кажется, что это обычный день, но всё быстро меняется, когда вы поднимаетесь с постели. С трудом поднявшись на ноги, вы видите яркие вспышки света, и головокружение овладевает вами, когда вы шатаетесь взад-вперед на своих обычно ловких и быстрых ногах. Однако это ощущение исчезает так же быстро, как и появилось, и вы выходите на яркий утренний солнечный свет...\n\nНесколько ваших учеников уже посвятили себя этому дню. Растяжка, отжимания, бег и иные тренировки. Бесконечная энергия и выносливость наполняют их тела, они смеются и шутят друг над другом. Ощущается чувство тесного товарищества среди них, единение под вашей опекой и руководством. %randombrother% смотрит на вас и улыбается, жестом подзывая вас поближе к железному котелку, шатко подвешенному над костром.%SPEECH_ON%Учитель! Доброе утро вам! Проходите, садитесь с нами!%SPEECH_OFF%С небольшой улыбкой, вы, пытаясь казаться бодрым, проходите к котелку и садитесь, погружаясь в суету и разговоры учеников.%SPEECH_ON%Рады видеть вас на ногах, некоторые из нас переживали, встанете ли вы вообще!%SPEECH_OFF%%randombrother2% подтрунивает, игриво подталкивая вас. Вы щелкаете языком, делая паузу на середине пути к миске с едой, и поворачиваете голову, нахмурив брови.%SPEECH_ON%Что ты имеешь в виду?%SPEECH_OFF%Он делает паузу и пожимает плечами, тщательно подбирая слова.%SPEECH_ON%Ну... Вы обычно встаете раньше нас, вот и всё. Мы беспокоились, что вы, возможно, слишком крепко спите.%SPEECH_OFF%Нерешительно говорит он, ёрзая на бревне, на котором сидит.\n\nС насмешкой вы качаете головой.%SPEECH_ON%Я не так уж стар, чёрт возьми, следи за своим языком. Я настолько же бодр и весел, как и все вы. И не забывайте об этом!%SPEECH_OFF%Вы грозно трясёте кулаком, затем берёте черпак тушёного мяса, выливаете его в свою деревянную миску и начинаете молча есть. В глубине души вы размышляете о мрачной правде, скрытой за легкомысленной шуткой вашего ученика.}"
    }
    {
        en = "Time takes its toll..."
        ru = "Время берёт своё..."
    }
    {
        // text = _event.m.Swordmaster.getName() + " loses the Reaper perk"
        mode = "pattern"
        en = "<who:str> loses the Reaper perk"
        ru = "<who> теряет навык 'Жнец'"
    }
    {
        // text = _event.m.Swordmaster.getName() + " will continue to get weaker and lose Fatigue, Hitpoints and Initiative over time"
        mode = "pattern"
        en = "<who:str> will continue to get weaker and lose Fatigue, Hitpoints and Initiative over time"
        ru = "<who> продолжит слабеть и со временем терять выносливость, ОЗ и инициативу"
    }
    {
        en = "A Lighthearted Jest"
        ru = "Легкомысленная шутка"
    }
    // FILE: scripts/events/events/scenario/rf_old_swordmaster_scenario_old_age_event_3.nut
    {
        en = "[img]gfx/ui/events/event_17.png[/img]You sit upon a nearby boulder as your students partake in their daily tasks and rigorous training. Practicing the same motions, steps, and attacks over and over again. Metal upon metal of clashing blades sing through the air, such a wonderful melody causing a smile to form on your cracked lips. Such displays of skill, speed, and endurance! Such that could come close to matching your own…\n\nBut, not close enough! They have so much yet to learn! Pushing off of the rock, you approach %randombrother% and %randombrother2% in the midst of their spar. Watching their weapons twirl about and strike against one another in a display of defensive footwork, parrying, and precise strikes. As you draw closer, however, you notice a handful of mistakes. Poor footing, a limp wrist, and too much ground being given away with no recourse. With a raised hand you stop the spar, looking to %randombrother% and gesturing to take his weapon. %SPEECH_START%Come, give me that…%SPEECH_OFF%With a simple grasp you take the weapon, and his place.%SPEECH_ON%You give up too much ground without recourse. If you are too defensive, your enemy will simply pick you apart. Leaving you exposed and exhausted. Unless you have lungs of iron and a heart of steel, your opponent %OOC%will%OOC_OFF% outlast you. Watch, I shall defend and strike back at the same time!%SPEECH_OFF%You adjust your grip accordingly and lead with your right foot. Blade ready as you stare down your 'opponent'.%SPEECH_ON%Engarde!%SPEECH_OFF%You strike first with a quick lunging thrust, aiming to close the distance and get within reach. Your eyes tighten as the sudden pressure building on your back knee takes you by surprise, and a shock of pain rises up to your chest. The loss of momentum makes your attack easy to react to, and %randombrother2% knocks your blade into the air, taking a cautious step to the side. He brings up his weapon, raising it over his head, lifting his offhand close to his chest, attempting to strike down into yours. Such a blow would be easy to deflect... and so you try. However, your arms suddenly feel sluggish, and just as you try to block-\n\nHe strikes you.\n\nYour reflexes were too slow, and his wooden blade slides right under your guard and into your ribs. Pain wracks your body as a %OOC%CRACK!%OOC_OFF% emanates from your chest causing your breath to escape from your lungs as you stumble back. In an attempt to recover yourself, you brace your legs but find your knee quickly buckling once more. An old battle wound finally catching up with you, leaving the joint frail and unable to support your body. Finally, you collapse to the ground, writhing in pain as you flop about like a hooked fish.\n\nMinutes pass like hours before the pain subsides. Eventually, wind comes wheezing back into your lungs. And with the help of a few students, you rise back to your feet, groaning in pain. Giving a quick nod to %randombrother2%, you turn and stumble your way back to your tent with your arm around %randombrother%'s shoulders."
        ru = "[img]gfx/ui/events/event_17.png[/img]Вы сидите, облокотившись на валун, пока ваши ученики заняты своими ежедневными хлопотами и тщательными тренировками. Они раз за разом практикуют различные движения, стойки и выпады, снова и снова. Звон металла от сталкивающихся клинков ощущается как прекрасная мелодия, которая наполняет ваши сухие губы улыбкой. Невероятное проявление мастерства, скорости и выносливости. Некоторые из них даже способны приблизиться к вашему мастерству...\n\nНо не слишком близко! Им ещё многому предстоит научиться! Оттолкнувшись от валуна, вы подходите к деревянной стойке, у которой тренируются %randombrother% и %randombrother2%. Вы наблюдаете, как их оружие кружится и бьется друг о друга, защитную работу ног, парирование и точные удары. Присмотревшись, вы с лёгкостью замечаете немало ошибок. Неуверенные движения ногами, вялый хват меча, а также слишком много земли отлетающей от ног, а значит слишком много сил потрачено впустую. Подняв руку, вы останавливаете тренировку, посмотрев на одного из учеников, вы жестом указываете ему отдать вам оружие, %randombrother% выполняет вашу просьбу. %SPEECH_START%Подойди, дай-ка мне оружие...%SPEECH_OFF%Простым хватом вы берёте оружие и занимаете его место.%SPEECH_ON%Слишком много движений впустую. Если ты находишься в глухой защите, то противник просто разберёт тебя на части, истощив и заставив тебя открыться. И если у тебя нет железных лёгких и стального сердца, то %OOC%вероятно%OOC_OFF%, он переживёт тебя. Смотри, нужно защищаться и атаковать одновременно!%SPEECH_OFF%Отрегулировав свой хват, вы выставляете вперёд правую ногу. Пока вы осматриваете сверху вниз своего 'противника', клинок меча уже готов к бою.%SPEECH_ON%Защищайся!%SPEECH_OFF%Вы атакуете первым, стремясь быстрым выпадом сократить дистанцию и оказаться в пределах досягаемости. Ваши глаза сужаются, когда внезапная боль в колене застает вас врасплох и волна боли проносится по вашему телу. Заминка делает вашу атаку легкоблокируемой, и %randombrother2% выбивает ваш меч вверх, делая осторожный шаг в сторону. Он поднимает свой меч, возносит его над своей головой, прижимая левую руку ближе к своей груди и готовясь нанести удар в вашу. От такого удара легко уклониться... именно это вы и пытаетесь сделать. Однако, ваши руки кажутся такими вялыми, что вы пытаетесь хотя бы заблокировать удар...\n\nОн попадает по вам.\n\nВаша реакция была слишком медленной, и потому его клинок проскальзывает сквозь вашу защиту и попадает по рёбрам. Боль накрыла ваше тело словно %OOC%ВЗРЫВ%OOC_OFF%, исходящий из вашей груди, и не дающий вам наполнить свои лёгкие, пока вы спотыкаясь отходите назад. Пытаясь восстановиться, вы вытягиваете ноги, но замечаете, что ваше колено вновь прогибается. Старые боевые раны всё-таки дают о себе знать, сделав ваши суставы хрупкими и не давая им возможности помочь телу. Наконец, вы падаете на землю, корчась от боли, словно пойманная на крючок рыба, что лежит на земле.\n\nМинуты тянутся часами, пока ваша боль стихает. В конце концов, ветер с хрипом вновь наполняет ваши лёгкие. И, с помощью нескольких учеников, вы встаёте на ноги, постанывая от боли. Кивнув вашему ученику, вы поворачиваетесь и, спотыкаясь, идёте в свою палатку, %randombrother% помогает вам, положив вашу руку на свои плечи."
    }
    {
        en = "How much longer do I have?"
        ru = "Сколько мне ещё осталось?"
    }
    {
        // text = _event.m.Swordmaster.getName() + " loses the Precise perk"
        mode = "pattern"
        en = "<who:str> loses the Precise perk"
        ru = "<who> теряет навык 'Точность'"
    }
    {
        // text = _event.m.Swordmaster.getName() + " loses the Blade Dancer perk"
        mode = "pattern"
        en = "<who:str> loses the Blade Dancer perk"
        ru = "<who> теряет навык 'Танцующий с клинком'"
    }
    {
        // text = _event.m.Swordmaster.getName() + " suffers " + injury.getNameOnly()
        mode = "pattern"
        en = "<who:str> suffers <a:str>"
        ru = "<who> получает травму: <a:t?>"
    }
    {
        // text = _event.m.Swordmaster.getName() + " suffers Light Wounds"
        mode = "pattern"
        en = "<who:str> suffers Light Wounds"
        ru = "<who> получает лёгкие ранения"
    }
    {
        en = "Like a Fish"
        ru = "Как рыбка"
    }
    // FILE: scripts/events/events/scenario/rf_old_swordmaster_scenario_old_age_event_4.nut
    {
        en = "[img]gfx/ui/events/event_17.png[/img]You slip away from the company in the early hours of dawn, while your students sleep, craving some time alone today. As you sit underneath the rising sun, lost in thought, many questions pass through your mind. Your prime has long passed you, yet here you remain. A sword in hand and sweat upon your brow as breath fills your lungs. Fighting in the midst of battle, slaying beast, man, and greenskin alike… Although, this has come at a cost. Old battle scars that were once a simple annoyance, now pulse harshly and send shocks of pain with every step you make. Every swing causing a soreness that haunts you to bed...\n\nSo many of your former comrades have already fallen, or retired peacefully. Last you heard, your sergeant from the wars, %randomname%, became knighted and was given quite a generous estate in the hinterlands of %randomtown%. His son is now taking care of the affairs in his old and infirm age. However, as you read through the letters of attempted correspondence, you find few responses. Most are of their next of kin, explaining that your old allies passed away due to disease, war, or murder. While others went completely missing, presumed dead of course.\n\nSparring partners cut down by mobs of brigands, your old instructor dying of plague, and even the young infatuation you woo'd so many years ago finding love and passing on. Surrounded by their many children and loving spouse. Age has appeared to hit many of them… including you. You're not the only one who has noticed this. A few of your students, %randombrother% and %randombrother2% in particular, eye you with worry as your body becomes more fragile. You walk less with a graceful, fencer's step and more of a withered limp. Your hand shakes slightly while using a utensil, finding it harder and harder to eat.\n\nAlthough your skill with the sword still surprises your students, your body becomes more and more incapable of sustaining itself with every passing day. At the end of each spar, you find it harder to bring breath back into your lungs, and find it near impossible to stand upright.\n\nAs you watch the sun set, you realize that you have spent your entire day contemplating about your life, and the life of all those whose paths crossed yours. The blood red hue of the sky, the sinking sun and the mourning sounds of stranded birds finding their way back home... You heave a cold sigh, as you start to walk back towards the camp. Back towards that sweet sound of metal clanging upon metal."
        ru = "[img]gfx/ui/events/event_17.png[/img]Вы решили ускользнуть от ваших товарищей как только забрезжил рассвет, пока ваши ученики всё ещё спят, давая вам возможность провести время в одиночестве. В то время как вы сидите под потихоньку поднимающимся солнцем, потерянный в мыслях, множество вопросов мелькают в вашей голове. Расцвет ваших сил давно прошёл, и что же от вас осталось? Меч в ваших руках, пот на лбу и усилия, с которыми вы пытаетесь набить лёгкие воздухом. Сражения в самом центре битвы, убийства чудовищ, людей, зеленокожих, всех без разбора... Эти и многие другие подвиги одарили вас славой, но при этом обошлись вам слишком дорого. Шрамы от старых побоищ раньше лишь напоминали о своём существовании, сейчас же они накатывают пульсирующими волнами по всему телу и отдаются эхом боли при каждом вашем шаге. Каждый взмах приносит боль, дающую знать о себе даже ночью в кровати...\n\nТак много ваших боевых товарищей уже пало или ушло мирно в отставку. Последний, о ком вы слышали, ваш отрядный сержант, %randomname%, был пожалован в рыцари и получил большой надел во внутренних землях, принадлежащих поселению %randomtown%. Его сын теперь следит за делами пожилого и беспомощного отца. Однако, когда вы вчитываетесь в письма отправленные вам, чтобы узнать, что случилось, вы получаете мало ответов. Большая часть писем приходит от ближайших родственников ваших старых друзей, ведающих, что они умерли из-за болезни, войны или подлого убийства. В это же время другие, внезапно, объявлены пропавшими без вести и, разумеется, причислены к умершим.\n\nВаши партнёры по тренировкам были зарезаны толпой бандитов, ваш старый наставник умер от чумы, даже отрада вашего сердца много лет назад нашла свою любовь и погрузилась в семейный быт, окружённая своим многочисленным потомством и любящим супругом. Возраст не пощадил многих из них... включая вас. И не вы один замечаете это. Некоторые ваши ученики, особенно %randombrother% и %randombrother2%, смотрят на вас с большой тревогой, пока ваше тело становится всё более хрупким. Вы всё реже передвигаетесь грациозной походкой опытного фехтовальщика, и всё чаще сухой хромотой. Ваша рука слегка начинает дрожать, когда вы пытаетесь есть ложкой, усложняя приём пищи.\n\nДаже несмотря на то, что ваш навык владения мечом продолжает поражать ваших учеников, ваше тело становится всё более и более неспособным поддерживать себя с каждым днём. После каждой разминки, вы замечаете, что всё больше уходит времени, чтобы восстановить дыхание, и практически невозможно держать осанку ровно.\n\nНаблюдая за закатом, вы осознаёте, что потратили весь день, вспоминая свою жизнь и жизни тех, чьи пути пересекались с вашим. Небо кроваво-красного цвета, заходящее солнце и утренний щебет морских птиц, возвращающихся домой в свои гнёзда... На улице уже похолодало, когда вы возвращаетесь в лагерь. Назад к сладкому звону металла об металл."
    }
    {
        en = "What rises must one day set..."
        ru = "То, что рождается, должно однажды умереть..."
    }
    {
        en = "Twilight"
        ru = "Затмение"
    }
    // FILE: scripts/events/events/scenario/rf_old_swordmaster_scenario_student_local_duel_event.nut
    {
        en = "[img]gfx/ui/events/event_50.png[/img]{Your student, %champion%, has seemed quite agitated as of late. His swings in training carry force far beyond a 'friendly' spar. Already he has shattered two wooden training blades, sending splinters flying and nearly injuring another student! Finally, you witness %champion% and %partner% in quite the furious spar. Feders clashing together and sending sparks flying! %champion% continues to batter %partner%'s defense, while his 'foe' can barely hold on. Just as %partner% drops his guard, %champion% rears up an overhead strike, aiming to smash down upon his skull!\n\nYou react just in time, thrusting your own blade forward and blocking the deadly swing! Immediately you grab his shoulder and pull him aside, demanding an explanation for his choleric wroth. %SPEECH_ON%I have heard of a swordmaster in %townname%, master. One of the best in the retinue of the local lord. I believe I am ready, I can best him and take his mantle! With your esteemed teachings and my skills, I can attain glory!%SPEECH_OFF%Passion oozes from his every word, and seeing your hesitation and grimace, he continues immediately.%SPEECH_ON%I have mastered the combinations, I- I have slain many in your name, master! Not a single student within your service can best me! How can some- some old wretch--%SPEECH_OFF%he pauses, staring at you and dipping his head. You raise your eyebrow.%SPEECH_ON%I mean no offense, master, but… I can take him. I promise you.%SPEECH_OFF%He is bursting full of energy and confidence in his skills… But as you know, you have had to face your own challengers - and there is only one way for these duels to end: in death. Such are the traditions... One misstep, one poor judgement, and your own student will be struck down in an instant. Is he truly ready for such a challenge?%SPEECH_ON%I am still hesitant…%SPEECH_OFF%You reply. A grimace still present on your withered and wrinkly face.%SPEECH_ON%Please. Give me this one chance. I do not wish to let your training go to waste! This is a chance for glory! Glory for all of us!%SPEECH_OFF%}"
        ru = "[img]gfx/ui/events/event_50.png[/img]{Ваш ученик, %champion%, кажется вам довольно взволнованным в последнее время. Его выпады во время тренировочных боёв по силе выходят далеко за рамки 'дружеского' спарринга. Он даже умудрился сломать два тренировочных меча, что разлетелись на куски, едва не ранив другого ученика! В конце концов, свидетельством вашей правоты стал бой, где столкнулись %champion% и %partner%, и где он показал свою натуру во время яростной стычки в спарринге. При каждом ударе древком о древко от меча отлетали щепки во все стороны. %champion% продолжал давить на партнёра, проверяя его защиту, в то время как %partner% едва успевал обороняться. В ту же секунду, как %partner% опустил свой меч из защитной стойки и стал отходить, по сути завершив бой, %champion% напал со спины, вознеся свой меч над затылком, собираясь нанести всю силу удара прямо в череп партнёра!\n\nВы успели среагировать, выставив свой меч на пути удара, и спасли ученика от смертоносного выпада! Незамедлительно вы хватаете безумца за плечо и отводите в сторону, требуя объяснений его истерического гнева.%SPEECH_ON%Я слышал о мастере меча в городе %townname%, учитель. Он один из лучших воинов в свите местного лорда. И считаю, что я готов, я сражу его и заполучу его мантию! Благодаря вашим невероятным тренировкам и с моими навыками я смогу достичь славы!%SPEECH_OFF%Каждое его слово пылает страстью, и, увидев сомнение на вашем лице, он продолжает говорить.%SPEECH_ON%Я отточил комбинации, я... я одолел многих в вашу честь, учитель! Ни один ваш ученик, даже в теории не сможет меня превзойти! Как может какой-то жалкий старикашка...%SPEECH_OFF%Он останавливается, смотря на вас и погружаясь в раздумья. Вы приподнимаете бровь%SPEECH_ON%Я не хотел вас обидеть, учитель, я имею в виду... я могу сразить его. Я клянусь!%SPEECH_OFF%Он произнёс это будучи полным энергии и с уверенностью в своих навыках... Но ваш опыт подсказывает иное, вы прекрасно помните свои испытания судьбы - и есть лишь один вариант, как может завершиться дуэль: это смерть. Так велят традиции... Одна ошибка, одна неосторожность, и ваш ученик будет повержен в одно мгновение. Готов ли он к такому испытанию? Вы отвечаете.%SPEECH_ON%Я всё ещё сомневаюсь...%SPEECH_OFF%Эта скептическая гримаса всё ещё видна на вашем лице.%SPEECH_ON%Прошу. Дайте мне этот единственный шанс. Я не допущу, чтобы обучение у вас прошло понапрасну! Это шанс на славу! Славу для всех нас!%SPEECH_OFF%}"
    }
    {
        en = "Prodigal Ward"
        ru = "Нетерпеливый подопечный"
    }
    {
        en = "Go with my blessing, %champion%!"
        ru = "Ступай с моим благословением, %champion%!"
    }
    // en = "N"
    {
        en = "You're not ready for this yet!"
        ru = "Ты ещё не готов к этому!"
    }
    {
        en = "[img]gfx/ui/events/event_82.png[/img]{Disappointment spreads across %champion%'s face almost immediately. A solemn and somber expression as he stews upon your words for a few moments. Running his tongue over his teeth and dropping his head down.%SPEECH_ON%I… I understand, master. If you-%SPEECH_OFF%he pauses to sniffle.%SPEECH_ON%If you do not think I am ready. I cannot change your mind… I shall return to my duties, th… thank you.%SPEECH_OFF%He turns and begins to walk back to his daily tasks, shoulders dropped low and a deep frown upon his face. As unfortunate as it is, such a harsh truth strikes deep within the chest. Such a feeling is not foreign to you, of course, having had your share of let downs in your life, but, at least it is a fine lesson for all of your students. Not all battles can be won at once. Some skills must take time to mature. And in your wisdom, you don't think %champion% has matured -just- quite yet.\n\nA few unsure looks are shared between your students, but not one dares to question your decision.}"
        ru = "[img]gfx/ui/events/event_82.png[/img]{Разочарование практически мгновенно проявилось на его лице. Вы увидели выражение торжественности и мрачности, как только %champion% услышал ваши слова. Он провёл языком по зубам и опустил голову.%SPEECH_ON%Я... Я всё понимаю, учитель. Если вы...%SPEECH_OFF%Он делает паузу, чтобы всхлипнуть.%SPEECH_ON%Если вы считаете, что я не готов, то я не смогу поменять ваше мнение... Мне следует вернуться к своим обязанностям, спа... Спасибо вам.%SPEECH_OFF%Он обернулся и побрёл заниматься своими ежедневными обязанностями, его плечи были опущены, а на лице был лишь глубокий хмурый взгляд. Эти ощущения приносили большую боль, ведь такая суровая правда поражает глубоко в сердце. Такие чувства вам не чужды, разумеется, ведь у вас хватало разочарований в жизни, но как бы там ни было, это был хороший урок для всех ваших учеников. Не все битвы можно выиграть сразу. Некоторым навыкам нужно время, чтобы достичь своей зрелости. И на основе вашей мудрости и опыта, вы не считаете, что %champion% созрел, его время ещё не пришло.\n\nВаши ученики перебросились нерешительными взглядами между собой, но никто не посмел оспаривать ваше решение.}"
    }
    {
        en = "Disappointment"
        ru = "Разочарование"
    }
    {
        en = "Prevented from taking part in a great duel"
        ru = "Не смог принять участие в великой дуэли"
    }
    {
        en = "Patience bears sweet fruit... your time will come, %champion%!"
        ru = "Терпение приносит сладкие плоды... твоё время придёт, %champion%!"
    }
    {
        en = "Spurned Onwards"
        ru = "Отвергнутые перспективы"
    }
    {
        en = "Good luck!"
        ru = "Удачи!"
    }
    {
        en = "[img]gfx/ui/events/event_35.png[/img]{%champion%'s eyes sparkle with delight at your proclamation! He bows his head deeply and places a hand upon his chest. He speaks in a confident voice. %SPEECH_ON%I will not disappoint you, master. I shall return with my comrades, or atop their shoulders. This, I promise you. Bards will tell tales of us, as I swing my blade and slay this so-called 'swordmaster'!%SPEECH_OFF%He turns his head up and looks at %randombro% and %randombro2%.%SPEECH_ON%You! Come, come with me! We must go to %townname%! At once!%SPEECH_OFF%Hesitantly, the two prepare to go with %champion%, unease on their faces and a glance of concern towards you. Unexpectedly though, %partner% approaches %champion% and claps his arm around his shoulder, a smile on his face as the clasp turns into a hug.%SPEECH_ON%I believe in you, my friend. Bring back glory for all of us! I will be the first to pour your wine and listen to your tale of victory!%SPEECH_OFF%%champion% embraces %partner% and nods. Pulling away and beaming a smile towards him.%SPEECH_ON%I shall! Do not worry my friend. Very soon, we shall bask in this glory together!%SPEECH_OFF%}"
        ru = "[img]gfx/ui/events/event_35.png[/img]{Его глаза наполнились восторгом от ваших слов. %champion% низко склоняет голову и кладёт руку на свою грудь. Он говорит с уверенностью в голосе.%SPEECH_ON%Я вас не подведу, учитель! Я вернусь со своими товарищами на своих ногах или на их плечах. Я обещаю вам. Менестрели будут воспевать нас, когда я взмахну клинком и сражу этого, так называемого, 'мастера меча'!%SPEECH_OFF%Он поднимает голову и смотрит на двух братьев.%SPEECH_ON%%randombro%, %randombro2%. Пойдёмте, пойдёмте со мной! Мы должны добраться до города %townname%! Как можно скорее!%SPEECH_OFF%С нерешительностью, двое названных подготавливаются, чтобы пойти с чемпионом, с тревогой на их лицах и беспокойством во взгляде, направленным в вашу сторону. Неожиданно %partner% подходит к герою и кладёт свою руку ему на плечо, на его лице сияет улыбка, рукопожатие переходит в дружеские объятия.%SPEECH_ON%Я верю в тебя, мой друг. Принеси с собой славу для всех нас! Я буду первым, кто нальёт тебе вина и выслушает рассказ о твоей победе!%SPEECH_OFF%%champion% и %partner% снова обнимаются и чемпион кивает, отходя от друга и одаряя его улыбкой в ответ.%SPEECH_ON%Так и будет! Не переживай, мой друг. Очень скоро мы вместе будем греться в лучах славы!%SPEECH_OFF%}"
    }
    {
        en = "The duel!"
        ru = "Дуэль!"
    }
    {
        en = "Prepare to die!"
        ru = "Приготовься умереть!"
    }
    {
        // this.Options[0].Text = "Make me proud, " + _event.m.Champion.getName() + "!";
        mode = "pattern"
        en = "Make me proud, <who:str>!"
        ru = "Пусть я буду гордиться тобой, <who>!"
    }
    {
        en = "Victory"
        ru = "Победа"
    }
    {
        en = "[img]gfx/ui/events/event_26.png[/img]{Many hours pass since %champion% has departed, much to the dismay of both yourself and your fellow students. Three spots remain free at the campfire, along with cold bowls of stew and stale chunks of bread. An uneasy silence looms over the usually happy and energetic camp. Not a single student has settled in early for bed, nor has he taken the pot off to be stored for later, awaiting the return of his dear friends.\n\nOne of them already contemplating digging a grave for %champion%, resigned to the fate before news of the fight even returned. Another has sat next to the road, asking passing travelers for any news from %townname%. Finally, just as the sun almost dips below the horizon… three silhouettes emerge on the nearby hilltop.%SPEECH_ON%They return! They return! %champion% is victorious!%SPEECH_OFF%Quiet whispers and discussion turn into cheers as the trio approaches, a battle weary and proud %champion% leading them! His blade bloodied and hair matted with sweat, blood, and mud, but his face positively glowing from the glory of their victory. %champion% makes an immediate beeline for you, kneeling down and holding up a quite ornate and well balanced blade.%SPEECH_ON%The blade of the vanquished, master, I claimed it for you. I have slain my enemy, and have earned glory and renown in your name! Please… take it.%SPEECH_OFF%With a proud smile you take the blade and hold it in the air. Your students around you breaking into an overjoyed cheer!\n\n%champion% is lifted into the air and hoisted about, paraded about the camp and praised for such a fantastic and glorious return.\n\nThe young %champion% has truly shown that he is skilled and worthy enough to be called… a Swordmaster, elevating himself to a level -almost- equal to yours.}"
        ru = "[img]gfx/ui/events/event_26.png[/img]{Много времени прошло с того момента, как %champion% покинул вас, достаточно, чтобы вызвать тревогу у вас и у ваших учеников. Три места остаются свободными возле костра, вместе с холодными тарелками рагу и залежалыми обломками хлеба. Непривычная тишина накатывает на обычно наполненный весельем и энергией лагерь. Ни один из учеников не стал ложиться спать, они не сняли котелок, чтобы держать еду наготове, ожидая возвращения их дорогих друзей.\n\nНекоторые из них уже планировали выкапывать могилу для своего героя, смирившись с судьбой ещё до возвращения учеников с новостями о бое. Другие уселись у края дороги, спрашивая проходящих путешественников о любых новостях из города %townname%. Наконец, когда солнце практически полностью зашло за горизонт... три силуэта появились на вершине ближайшего пригорка.%SPEECH_ON%Они возвращаются! Они возвращаются! %champion% победил!%SPEECH_OFF%Тихие перешёптывания и обсуждения перешли в аплодисменты, как только трио подошло к ним, уставший от битвы и гордящийся собой %champion% вёл их за собой. Его клинок был покрыт кровью, а волосы были спутаны от пота, крови и грязи, но его лицо сияет от славы достигнутой победы. %champion% немедленно поспешил к вам, став на колени, он держит перед вами богато украшенный и хорошо сбалансированный клинок.%SPEECH_ON%Меч побеждённого, учитель, я принёс его вам. Я убил моего врага и заработал славу и известность от вашего имени! Прошу... возьмите его.%SPEECH_OFF%С гордостью и улыбкой вы берёте этот клинок и поднимаете его над собой. Ваши ученики собрались вокруг и ликуют, они вне себя от радости!\n\n%champion% был поднят в воздух, его носили кругами, маршируя вокруг лагеря и восхваляли за такое невероятное и славное возвращение.\n\nЮный %champion% доказал, что он имеет достаточный уровень навыков владения мечом, чтобы зваться... мастером меча, поднявшись до уровня, практически равного вашему.}"
    }
    {
        en = "I am proud of you, %champion%!"
        ru = "Я горжусь тобой, %champion%!"
    }
    {
        en = "After the battle..."
        ru = "После битвы..."
    }
    {
        en = "Won a great duel"
        ru = "Одержал победу в великой дуэли"
    }
    {
        en = "The company's champion won an impressive duel"
        ru = "Чемпион отряда одержал победу во впечатляющем поединке"
    }
    {
        en = "Defeat"
        ru = "Поражение"
    }
    {
        en = "[img]gfx/ui/events/event_124.png[/img]{Time ticks slowly as you, along with many of your anxious students, await %champion%'s return. A few of the students pace about, fidgeting and staring out towards the horizon, expecting to see a triumphant trio at any moment. Such a dereliction of duty brings you to slight unease, but you know it's most likely warranted given the circumstance. Even you stare out towards the horizon at times, looking for any sign of the return of your students, praying to the gods for good news and a victorious ward.\n\nA grave has already been dug behind %champion%'s tent, a grim reminder of what failure entails. You even caught a student digging through their personal belongings, and upon questioning declared that if he was dead he no longer needed them.\n\nAs the sun begins to set… two figures hefting a third atop a shield crest the hilltop. A wail of despair rises from %partner% as he spots them. Confusion engulfs the camp until the reality of the situation settles in… you can hardly believe it yourself.\n\nAs they walk into the camp, %champion% seems oddly at peace. A quick death, a single decisive blow that ended the fight. A fortunate way to die, at least. Not too much suffering in a single blade stroke. Something you are quite familiar with dispensing.\n\nHe's lowered into the grave quite unceremoniously, albeit with love and respect, and %randombro% approaches with a small prayer book, eyes glistening with tears. A few calming words are read out, his final rites given by one of his own friends… before he is buried. A wooden totem is driven into the ground with his name crudely carved into it. A much less noble resting place than someone so brave deserved.}"
        ru = "[img]gfx/ui/events/event_124.png[/img]{Время идёт медленно в ожидании, пока вернётся %champion%. Вы и многие из ваших встревоженных учеников с надеждой ждёте его возвращения. Несколько учеников расхаживают, ёрзая и глядя вдаль, ожидая в любой момент увидеть торжествующее трио. Такое нарушение порядка вызывает у вас лёгкое беспокойство, но вы осознаёте, что это, скорее всего, оправдано в данных обстоятельствах. Даже вы время от времени смотрите на горизонт, выискивая любые признаки возвращения ваших учеников, моля богов о хороших новостях и победном исходе.\n\nЗа палаткой уже вырыта могила, - мрачное напоминание о том, что влечёт за собой неудача. Вы даже поймали ученика, копающегося в личных вещах поединщика, и на ваш вопрос он заявил, что если %champion% мёртв, то всё это ему уже не понадобится.\n\nКогда солнце начинает садиться... две фигуры поднимаются на вершину холма, держа на щите третью. Заметив их, %partner% издаёт вопль отчаяния. Замешательство охватывает лагерь, пока все полностью не осознают реальность ситуации... да вы и сами с трудом можете в это поверить.\n\nКогда они входят в лагерь, %champion% кажется странно умиротворенным. Быстрая смерть, один решающий удар, положивший конец схватке. По крайней мере, лёгкая смерть. Не слишком много страданий от одного взмаха лезвия. Это то, с чем вы хорошо знакомы.\n\nЕго опускают в могилу довольно бесцеремонно, хотя и с любовью и уважением, а %randombro% подходит с маленьким молитвенником, глаза его блестят от слез. Он зачитывает несколько успокаивающих слов и проводит последние обряды... перед тем, как похоронить его. В землю вбивают деревянный тотем с грубо вырезанным на нём именем. Гораздо менее благородное место упокоения, чем заслуживал такой храбрец.}"
    }
    {
        // Text = "I need you to avenge us, " + candidate.getName() + ".",
        mode = "pattern"
        en = "I need you to avenge us, <who:str>."
        ru = "Мне нужно, чтобы ты отомстил за нас, <who>."
    }
    {
        en = "Farewell %champion%! You died too young!"
        ru = "Прощай, %champion%! Ты умер слишком молодым!"
    }
    // en = "champion"
    // en = "partner"
    // en = "randombro"
    // en = "randombro2"
    // en = "enemyname"
    // en = "townname"
    {
        // newBackground.m.RawDescription = oldDesc + " Under your tutelage, %name% has grown into a true master of the sword, having proven his mettle by defeating the famous swordmaster, " + this.m.Flags.get("EnemyChampionName") + ", in single combat!";
        mode = "pattern"
        en = "<old:str> Under your tutelage, %name% has grown into a true master of the sword, having proven his mettle by defeating the famous swordmaster, <foe:str>, in single combat!"
        ru = "<old:t?> Под вашим руководством %name% стал настоящим мастером меча и доказал это, победив в поединке прославленного мастера по имени <foe>!"
    }
    {
        // text = this.m.Champion.getName() + " is now a " + this.m.Champion.getBackground().getNameOnly() + "."
        mode = "pattern"
        en = "<who:str> is now a <b:str>."
        ru = "<who> теперь <b:t?>."
    }
    {
        // text = this.m.Champion.getName() + " gains all Sword group perks. Any perk points spent on Sword perks are refunded."
        mode = "pattern"
        en = "<who:str> gains all Sword group perks. Any perk points spent on Sword perks are refunded."
        ru = "<who> получает все навыки группы 'Мечи'. Потраченные на них очки навыков возвращены."
    }
    {
        en = "The company gained renown"
        ru = "Известность отряда растёт"
    }
    {
        // text = this.m.Champion.getName() + " gains " + ::Const.UI.getColorized(attributes.MeleeSkill, ::Const.UI.Color.PositiveEventValue) + " Melee Skill"
        mode = "pattern"
        en = "<who:str> gains <v:val_tag> Melee Skill"
        ru = "<who> получает <v> к навыку ближнего боя"
    }
    {
        // text = this.m.Champion.getName() + " gains " + ::Const.UI.getColorized(attributes.MeleeDefense, ::Const.UI.Color.PositiveEventValue) + " Melee Defense"
        mode = "pattern"
        en = "<who:str> gains <v:val_tag> Melee Defense"
        ru = "<who> получает <v> к защите в ближнем бою"
    }
    {
        // text = this.m.Champion.getName() + " gains " + ::Const.UI.getColorized(attributes.Stamina, ::Const.UI.Color.PositiveEventValue) + " Fatigue"
        mode = "pattern"
        en = "<who:str> gains <v:val_tag> Fatigue"
        ru = "<who> получает <v> к выносливости"
    }
    {
        // text = this.m.Champion.getName() + " gains " + ::Const.UI.getColorized(attributes.Bravery, ::Const.UI.Color.PositiveEventValue) + " Resolve"
        mode = "pattern"
        en = "<who:str> gains <v:val_tag> Resolve"
        ru = "<who> получает <v> к решимости"
    }
    {
        // text = this.m.Champion.getName() + " gains " + ::Const.UI.getColorized(attributes.Initiative, ::Const.UI.Color.PositiveEventValue) + " Initiative"
        mode = "pattern"
        en = "<who:str> gains <v:val_tag> Initiative"
        ru = "<who> получает <v> к инициативе"
    }
    // FILE: scripts/events/events/scenario/rf_random_solo_scenario_intro_event.nut
    {
        en = "A New Dawn, A New Path"
        ru = "Новый рассвет, новый путь"
    }
    {
        en = "[img]gfx/ui/events/rf_random_solo_intro.png[/img]The sun rises over the horizon, its light spilling across the muddy road beneath your boots. You've been walking for hours, maybe days, your mind heavy with thoughts of the life you've left behind. Whether you were a farmer, a soldier, a craftsman, or something else entirely, that life is gone now. The fields, the barracks, the workshop, they're all behind you. Ahead lies something uncertain, but it's yours to claim.\n\nYou pause, glancing down at the weapon at your side. It's not much but it's enough. You've heard the stories: mercenaries rising from nothing, carving out fortunes with steel and grit. You don't know if you believe them, but you're willing to find out. The world is harsh, and survival isn't guaranteed, but at least here, on this road, you have a chance to make your own way.\n\nThe sound of a passing cart breaks your thoughts. The driver eyes you warily before moving on. You don't blame him. You're just another stranger on the road, another soul trying to survive in a land torn by war and greed. But you know you're more than that. You have to be.\n\nYou think about what lies ahead. Coin, yes, but also something deeper. A purpose. A chance to build something that's yours. A company of your own, bound not by blood but by loyalty and shared struggle. It won't be easy, but nothing worth doing ever is.\n\nThe wind carries the faint scent of smoke and the distant clang of steel. Somewhere out there, battles are being fought, and fortunes are being made. You tighten your grip on your weapon and take a step forward. This is your path now. No turning back.\n\nThe road stretches ahead, endless and full of promise. You don't know where it will lead, but you know one thing: this is where your story begins. The past is behind you. The future is yours to seize."
        ru = "[img]gfx/ui/events/rf_random_solo_intro.png[/img]Солнце восходит над горизонтом, его лучи проливаются по грязной дороге под вашими сапогами. Вы идёте уже несколько часов, а может, и дней, и в голове у вас тяжёлые мысли о жизни, которую вы оставили позади. Были ли вы крестьянином, солдатом, ремесленником или кем-то ещё, но теперь эта жизнь ушла. Поля, казармы, мастерская - всё это осталось позади. Впереди - нечто неопределённое, но оно принадлежит вам.\n\nВы делаете паузу, глядя на оружие, что у вас на поясе. Это не так много, но этого достаточно. Вы слышали истории о том, как наёмники поднимаются из ничего, выбивая себе состояния сталью и твёрдостью. Вы не знаете, можно ли им верить, но хотите это узнать. Мир жесток, выживание не гарантировано, но, по крайней мере, здесь, на этой дороге, у вас есть шанс проложить свой собственный путь.\n\nЗвук проезжающей повозки прерывает ваши мысли. Извозчик настороженно смотрит на вас, прежде чем двинуться дальше. Вы не вините его. Вы просто ещё один незнакомец на дороге, ещё одна душа, пытающаяся выжить на землях, раздираемых войной и жадностью. Но вы знаете, что вы - нечто большее. Так должно быть.\n\nВы задумываетесь о том, что ждёт впереди. Да, золото, но не только. Цель. Возможность создать нечто своё. Отряд, скреплённый не кровью, а верностью и общей борьбой. Будет нелегко, но всё стоящее даётся трудом.\n\nВетер доносит лёгкий запах дыма и отдалённый звон стали. Где-то там идут бои, и куются судьбы. Вы крепко сжимаете оружие и делаете шаг вперёд. Теперь это ваш путь. Пути назад нет.\n\nДорога тянется вперёд, бесконечная и полная возможностей. Вы не знаете, куда она приведёт, но ясно одно: здесь начинается ваша история. Прошлое осталось позади. Будущее - в ваших руках."
    }
    {
        en = "I embrace the life of a mercenary."
        ru = "Я принимаю жизнь наёмника."
    }
    // FILE: scripts/events/events/scenario/rf_random_trio_scenario_intro_event.nut
    {
        en = "A Company of Three"
        ru = "Отряд из трёх"
    }
    {
        en = "[img]gfx/ui/events/event_80.png[/img]The wind howls through the ruins of a nameless roadside inn, the embers of last night's fire still glowing faintly in the pit. The three of you sit in the morning chill, nursing sore bodies and weary minds. It wasn't long ago that you were strangers. Brought together by fate, circumstance, and perhaps a bit of bad luck.\n\nA few days prior, the roads had been safe enough, or so you thought. But whether it was bandits, beasts, or something worse, disaster struck. Maybe your caravan was ambushed, your lord betrayed, your farm burned, or your previous company torn apart. One way or another, you found yourselves alone in the world, desperate, and armed with little more than your wits and whatever steel you could scavenge.\n\nIt was necessity, not trust, that saw you standing back-to-back in the thick of it. But when the dust settled, you were still standing, and there was something to that.\n\nThe silence is broken as %bro1% lets out a long breath.%SPEECH_ON%Road's not gonna get any shorter staring at the fire.%SPEECH_OFF%He tightens the last strap on his armor. %bro2%, sharpening a blade, smirks.%SPEECH_ON%Not much of a road to begin with. Just a lot of dirt and a promise that the next town might be better than the last.%SPEECH_OFF%%bro3%, older or perhaps just wearier, gestures at the remains of the inn.%SPEECH_ON%Well, this place is proof that promises don't mean much. But coin does. We know how to fight, and there's always someone willing to pay.%SPEECH_OFF%It is a simple truth. No homes to return to, no masters left to serve. Just the three of you, a handful of weapons, and the open road. If there is a future, it must be carved with steel and bought with blood. A decision must be made.%SPEECH_ON%Then it's settled. We fight for coin, we fight for each other, and we make something of this mess.%SPEECH_OFF%There is no fanfare, no grand proclamation. Just three souls bound by fate, stepping onto the path of war. Whatever you were before no longer matters. From this day forward, you are mercenaries. Brothers in battle. And the world will come to know your name."
        ru = "[img]gfx/ui/events/event_80.png[/img]Ветер завывает в развалинах безымянного придорожного трактира, в яме которого ещё тускло светятся угли вчерашнего костра. Вы втроём сидите в утреннем холоде, прислушиваясь к ноющим ранам и усталым мыслям. Ещё недавно вы были чужими друг другу - но судьба, случай, а может, и невезение свели вас вместе.\n\nВсего несколько дней назад дорога казалась безопасной, точнее, вы так думали. Но будь то разбойники, звери или нечто похуже - беда настигла всех вас. Возможно, ваш караван попал в засаду, ваш лорд предал вас, ферму спалили или прежний отряд разбежался. Так или иначе, вы остались одни в этом мире - с оружием, что удалось подобрать, да с голой решимостью.\n\nВы стояли спиной к спине не из доверия, а от безысходности. Но когда схватка закончилась, вы уцелели - это был знак.\n\nТишину нарушает %bro1%, тяжело вздыхая.%SPEECH_ON%Дорога не станет короче, если смотреть на огонь.%SPEECH_OFF%Он затягивает последний ремень доспеха. %bro2%, точа клинок, усмехается.%SPEECH_ON%Какая там дорога? Грязь да надежда, что следующий город будет лучше прежнего.%SPEECH_OFF%%bro3%, старший, а стало быть и самый уставший, указывает на развалины.%SPEECH_ON%Что ж, это место - доказательство, того что обещания ничего не значат. А вот золото значит. Мы умеем драться, а платить всегда найдутся желающие.%SPEECH_OFF%Так оно и есть. Нет домов, нет господ - только вы трое, оружие и бесконечная дорога. Если у вас и есть будущее, то выковано оно будет сталью и куплено кровью.%SPEECH_ON%Значит, решено. Будем воевать за золото, друг за друга - и выжмем из этой каши хоть что-то путное.%SPEECH_OFF%Никаких клятв, никаких торжественных речей. Трое, связанных судьбой, вступают на тропу войны. Что вы были раньше - не важно. Отныне вы наёмники. Боевые братья. И мир ещё услышит ваше имя."
    }
    {
        en = "For coin and glory!"
        ru = "За золото и славу!"
    }
    // en = "bro<i + 1>"
    // FILE: scripts/items/accessory/rf_dodge_potion_item.nut
    {
        en = "Phantom Draught"
        ru = "Призрачное зелье"
    }
    {
        en = "This concoction of the essence of an other-worldly spirit makes quick movements feel lighter, giving you exceptional reflexes and making it harder for your enemies to hit you. Lasts for the next battle."
        ru = "Это снадобье из эссенции потустороннего духа облегчает быстрые движения, даруя персонажу исключительные рефлексы и затрудняя попадание по нему врагам. Действует в течение следующего боя."
    }
    {
        en = "Right-click or drag onto the currently selected character in order to drink. This item will be consumed in the process."
        ru = "Нажмите ПКМ или перетащите на выбранного персонажа, чтобы выпить. Исчезает после использования."
    }
    {
        en = "Overindulgence may lead to sickness"
        ru = "Передозировка может вызвать болезнь"
    }
    // FILE: scripts/items/accessory/rf_warmth_potion_item.nut
    {
        en = "Fireblood Tonic"
        ru = "Тоник из огненной крови"
    }
    {
        en = "A fiery concoction that scrubs the throat when swallowed but grants vigor unlike anything you've ever ingested. Lasts for the next battle."
        ru = "Огненное зелье, которое царапает горло при глотании, но дарует жизненную силу, непохожую ни на что из того, что вы когда-либо пробовали. Действует в течение следующего боя."
    }
    {
        en = "Right-click or drag onto the currently selected character in order to drink. This item will be consumed in the process"
        ru = "Нажмите ПКМ или перетащите на выбранного персонажа, чтобы выпить. Исчезает после использования."
    }
    // FILE: scripts/items/armor/rf_breastplate.nut
    {
        en = "Breastplate"
        ru = "Кираса"
    }
    {
        en = "A quality breastplate and fauld over a simple gambeson offering strong protection."
        ru = "Умело выкованная кираса с латной юбкой в совокупности с обычным гамбезоном обеспечивают надежную защиту."
    }
    // FILE: scripts/items/armor/rf_breastplate_armor.nut
    {
        en = "Breastplate Armor"
        ru = "Нагрудный доспех"
    }
    {
        en = "A quality breastplate and fauld over mail and aketon offers excellent protection and coverage, if you have the crowns to afford it."
        ru = "Умело выкованная кираса с латной юбкой, в совокупности с кольчугой и стёганкой обеспечивают надежную защиту всего тела - если у вас хватит золота."
    }
    // FILE: scripts/items/armor/rf_breastplate_harness.nut
    {
        en = "Breastplate Harness"
        ru = "Латный доспех"
    }
    {
        en = "An exquisite breastplate with fauld, spaulders, rerebraces, vambraces and ailette. Offers phenomenal protection for the wealthiest of warriors."
        ru = "Изысканная кираса с латной юбкой, наплечниками, полной защитой рук и дополнительными наплечными щитками. Обеспечивает непревзойдённую защиту для самых богатых воинов."
    }
    // FILE: scripts/items/armor/rf_brigandine_armor.nut
    {
        en = "Brigandine Armor"
        ru = "Бригандина с кольчугой"
    }
    {
        en = "A cloth shirt with embedded, riveted and overlapping plates worn over a long mail shirt. It provides great protection with only moderate mobility loss."
        ru = "Суконная основа с вшитыми и заклёпанными перекрывающимися стальными пластинами, надетая поверх длинной кольчуги. Обеспечивает отличную защиту при небольшой потере подвижности."
    }
    // FILE: scripts/items/armor/rf_brigandine_harness.nut
    {
        en = "Brigandine Harness"
        ru = "Бригандинный доспех"
    }
    {
        en = "A brigandine shirt over mail with spaulders and splinted vambraces providing excellent protection with only moderate mobility loss."
        ru = "Бригандина, надетая поверх кольчуги, усиленная наплечниками и пластинчатыми наручами, обеспечивает отличную защиту при умеренной потере подвижности."
    }
    // FILE: scripts/items/armor/rf_brigandine_shirt.nut
    {
        en = "Brigandine Shirt"
        ru = "Бригандина"
    }
    {
        en = "A cloth shirt with embedded, riveted and overlapping plates worn over linen and aketon. It provides good protection with minimal mobility loss."
        ru = "Суконная основа с вшитыми и заклёпанными перекрывающимися стальными пластинами, надеваемая поверх льняной рубахи и стёганки. Обеспечивает хорошую защиту при минимальной потере подвижности."
    }
    // FILE: scripts/items/armor/rf_draugr/rf_draugr_crude_metal_armor.nut
    {
        en = "Barrowkin Crude Metal Armor"
        ru = "Грубый металлический доспех курганника"
    }
    // FILE: scripts/items/armor/rf_draugr/rf_draugr_decorated_metal_armor.nut
    {
        en = "Barrowkin Decorated Metal Armor"
        ru = "Украшенный металлический доспех курганника"
    }
    // FILE: scripts/items/armor/rf_draugr/rf_draugr_fur_mantle.nut
    {
        en = "Barrowkin Fur Mantle"
        ru = "Меховая накидка курганника"
    }
    // FILE: scripts/items/armor/rf_draugr/rf_draugr_hide_and_bones_shirt.nut
    {
        en = "Barrowkin Hide and Bones Shirt"
        ru = "Рубаха курганника из шкуры и костей"
    }
    // FILE: scripts/items/armor/rf_draugr/rf_draugr_horns_and_plate_armor.nut
    {
        en = "Barrowkin Horns and Plate Armor"
        ru = "Рогатый пластинчатый доспех курганника"
    }
    // FILE: scripts/items/armor/rf_draugr/rf_draugr_leather_and_bones_harness.nut
    {
        en = "Barrowkin Leather and Bones Harness"
        ru = "Кираса курганника из кожи и костей"
    }
    {
        en = "Animal bones add some protection to this otherwise primitive leather armor."
        ru = "Кости животных добавляют некоторую защиту этой примитивной кожаной броне."
    }
    // FILE: scripts/items/armor/rf_draugr/rf_draugr_leather_wraps.nut
    {
        en = "Barrowkin Leather Wraps"
        ru = "Кожаная накидка курганника"
    }
    // FILE: scripts/items/armor/rf_draugr/rf_draugr_metal_armor.nut
    {
        en = "Barrowkin Metal Armor"
        ru = "Металлический доспех курганника"
    }
    // FILE: scripts/items/armor/rf_draugr/rf_draugr_pauldron_armor.nut
    {
        en = "Barrowkin Pauldron"
        ru = "Наплечник курганника"
    }
    // FILE: scripts/items/armor/rf_draugr/rf_draugr_pauldron_fur_armor.nut
    {
        en = "Barrowkin Pauldron with Fur"
        ru = "Наплечник курганника с мехом"
    }
    // FILE: scripts/items/armor/rf_draugr/rf_draugr_runic_metal_armor.nut
    {
        en = "Barrowkin Runic Metal Armor"
        ru = "Рунный металлический доспех курганника"
    }
    {
        en = "Thick, crude and rune-inscribed overlapping metal plates add some reasonable but weighty protection to this leather harness."
        ru = "Толстые, грубые и перекрывающие друг друга металлические пластины поверх кожаной основы, сплошь покрытые рунами, дают хорошую, но очень тяжёлую защиту."
    }
    // FILE: scripts/items/armor/rf_draugr/rf_draugr_skull_and_bones_armor.nut
    {
        en = "Barrowkin Skull and Bones Armor"
        ru = "Доспех курганника из костей и черепов"
    }
    // FILE: scripts/items/armor/rf_draugr/rf_draugr_skull_and_plate_armor.nut
    {
        en = "Barrowkin Skull and Plate Armor"
        ru = "Пластинчатый доспех курганника, украшенный черепами"
    }
    // FILE: scripts/items/armor/rf_draugr/rf_draugr_skull_mantle.nut
    {
        en = "Barrowkin Skull Mantle"
        ru = "Накидка курганника, украшенная черепами"
    }
    // FILE: scripts/items/armor/rf_draugr/rf_draugr_skull_wraps.nut
    {
        en = "Barrowkin Skull Wraps"
        ru = "Обмотки курганника, украшенные черепами"
    }
    // FILE: scripts/items/armor/rf_draugr/rf_draugr_white_bear_fur_mantle.nut
    {
        en = "Barrowkin White Bear Fur Mantle"
        ru = "Плащ курганника из шкуры белого медведя"
    }
    // FILE: scripts/items/armor/rf_draugr/rf_draugr_wolf_fur_mantle.nut
    {
        en = "Barrowkin Wolf Fur Mantle"
        ru = "Плащ курганника из шкуры волка"
    }
    // FILE: scripts/items/armor/rf_foreign_plate_harness.nut
    {
        en = "Foreign Plate Harness"
        ru = "Чужеземный латный доспех"
    }
    {
        en = "An exceptional plate harness from a foreign land, offering better mobility than local designs. Some of the most expensive armor crowns can buy."
        ru = "Прекрасный латный доспех из далёких земель, обеспечивающий лучшую подвижность по сравнению с местными работами. Один из самых дорогих доспехов, который можно купить за золото."
    }
    // FILE: scripts/items/armor/rf_heavy_plate_harness.nut
    {
        en = "Heavy Plate Harness"
        ru = "Тяжёлый латный доспех"
    }
    {
        en = "This heavy plate harness offers near-unbeatable protection with some loss of mobility. Some of the most expensive armor crowns can buy."
        ru = "Этот толстый латный доспех обеспечивает практически непревзойдённую защиту при некоторой потере подвижности. Один из самых дорогих доспехов, который можно купить за золото."
    }
    // FILE: scripts/items/armor/rf_kastenbrust_plate_harness.nut
    {
        en = "Kastenbrust Plate Harness"
        ru = "Коробчатый латный доспех"
    }
    {
        en = "A full set of plate armor with a box shaped cuirass over a mail hauberk. Some of the most expensive armor crowns can buy."
        ru = "Полный латный коробчатый доспех, надеваемый поверх кольчуги. Один из самых дорогих доспехов, который можно купить за золото."
    }
    // FILE: scripts/items/armor/rf_reinforced_footman_armor.nut
    {
        en = "Reinforced Footman Armor"
        ru = "Усиленный пехотный доспех"
    }
    {
        en = "This heavy armor of mail and gambeson has been reinforced with scale plates and a plate spaulder."
        ru = "Этот доспех из кольчуги и гамбезона усилен пластинами чешуйчатым нагрудником и пластинчатыми наплечниками."
    }
    // FILE: scripts/items/armor/rf_vampire_lord_armor.nut
    {
        en = "Necrosavant Lord Chestpiece"
        ru = "Ожерелье некросаванта-владыки"
    }
    {
        en = "An adorned chestpiece worn by Necrosavant Lords. Provides some protection."
        ru = "Богатое ожерелье некросаванта-владыки, обеспечивающее небольшую защиту."
    }
    // FILE: scripts/items/armor_upgrades/rf_heraldic_cape_upgrade.nut
    {
        en = "Heraldic Cape"
        ru = "Накидка с гербом"
    }
    {
        en = "A flowing cape worn by esteemed noble guards to signify their status."
        ru = "Струящаяся накидка с гербом, носимая знатными гвардейцами, желающими подчеркнуть свой статус."
    }
    {
        en = "A distinctive cape has been added to this armor, increasing its attractiveness and boosting the wearer's resolve."
        ru = "Эти доспехи украшены гербовой накидкой, повышающей их заметность и усиливающей решимость владельца."
    }
    // FILE: scripts/items/consumable/rf_magic_mirror.nut
    {
        en = "Magic Mirror"
        ru = "Волшебное зеркало"
    }
    {
        en = "A finely made standing mirror with a simple oak frame and iron fittings, showing little wear despite its age. The glass is unusually clear and seems to hold a depth that is difficult to explain."
        ru = "Искусно сделанное напольное зеркало в простой дубовой раме с железной оковкой, почти не тронутое временем. Стекло необычайно чистое, и в нём словно есть глубина, которую трудно объяснить."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(format("Creates a copy of the item to its left%s", targetItem == null ? "" : " (" + ::Reforged.NestedTooltips.getNestedItemName(targetItem) + ")")),
        en = "Creates a copy of the item to its left"
        ru = "Создаёт копию предмета слева"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(format("Creates a copy of the item to its left%s", targetItem == null ? "" : " (" + ::Reforged.NestedTooltips.getNestedItemName(targetItem) + ")")),
        mode = "pattern"
        en = "Creates a copy of the item to its left (<item:tag>)"
        ru = "Создаёт копию предмета слева (<item>)"
    }
    {
        en = "This item will be consumed in the process"
        ru = "При использовании предмет исчезает"
    }
    // FILE: scripts/items/helmets/rf_closed_bascinet.nut
    {
        en = "Closed Bascinet with Mail"
        ru = "Закрытый бацинет с бармицей"
    }
    {
        en = "A well-made closed bascinet offering excellent protection."
        ru = "Умело выкованный бацинет, обеспечивающий отличную защиту."
    }
    // FILE: scripts/items/helmets/rf_conical_billed_helmet.nut
    {
        en = "Conical Billed Helmet"
        ru = "Конический шлем"
    }
    {
        en = "A helmet of foreign styling, the billed visor covers more of the face with less overall metal."
        ru = "Чужеземного вида шлем, его личина закрывает большую часть головы при меньшем весе металла."
    }
    // FILE: scripts/items/helmets/rf_draugr/rf_draugr_antler_headband.nut
    {
        en = "Barrowkin Antler Headband"
        ru = "Рогатая повязка курганника"
    }
    {
        en = "A rough leather headband decorated with antler points"
        ru = "Грубая кожаная повязка, украшенная рогами."
    }
    // FILE: scripts/items/helmets/rf_draugr/rf_draugr_antler_helmet.nut
    {
        en = "Barrowkin Antler Helmet"
        ru = "Рогатый шлем курганника"
    }
    {
        en = "This well-crafted ancient helmet sports a pair of large antlers that would cut a frightening figure on a dark and stormy night."
        ru = "Этот искусно сделанный древний шлем украшен парой больших рогов, которые способны привлечь внимание даже в ночную бурю."
    }
    // FILE: scripts/items/helmets/rf_draugr/rf_draugr_claw_headband.nut
    {
        en = "Barrowkin Claw Headband"
        ru = "Когтистая повязка курганника"
    }
    {
        en = "A rough leather headband decorated with bestial claws."
        ru = "Грубая кожаная повязка, украшенная звериными когтями."
    }
    // FILE: scripts/items/helmets/rf_draugr/rf_draugr_decorated_nasal_helmet.nut
    {
        en = "Barrowkin Decorated Nasal Helmet"
        ru = "Украшенный шлем курганника с наносником"
    }
    {
        en = "This venerable helmet is of exquisite craftsmanship and is topped with an ornamental boar figure."
        ru = "Этот древний шлем искусно выкован и украшен фигуркой кабана."
    }
    // FILE: scripts/items/helmets/rf_draugr/rf_draugr_dentated_headband.nut
    {
        en = "Barrowkin Dentated Headband"
        ru = "Зубастая повязка курганника"
    }
    // FILE: scripts/items/helmets/rf_draugr/rf_draugr_headband.nut
    {
        en = "Barrowkin Headband"
        ru = "Повязка курганника"
    }
    // FILE: scripts/items/helmets/rf_draugr/rf_draugr_headwrap.nut
    {
        en = "Barrowkin Headwrap"
        ru = "Головная повязка курганника"
    }
    // FILE: scripts/items/helmets/rf_draugr/rf_draugr_heavy_horned_helmet.nut
    {
        en = "Barrowkin Heavy Horned Helmet"
        ru = "Тяжёлый рогатый шлем курганника"
    }
    // FILE: scripts/items/helmets/rf_draugr/rf_draugr_horned_helmet.nut
    {
        en = "Barrowkin Horned Helmet"
        ru = "Рогатый шлем курганника"
    }
    // FILE: scripts/items/helmets/rf_draugr/rf_draugr_light_horned_helmet.nut
    {
        en = "Barrowkin Light Horned Helmet"
        ru = "Лёгкий рогатый шлем курганника"
    }
    {
        en = "A metal helmet with decorative horns blending reasonable ironwork with barbarous ornamentaion."
        ru = "Металлический шлем с декоративными рогами, сочетающий в себе приличную работу по железу с варварскими украшениями."
    }
    // FILE: scripts/items/helmets/rf_draugr/rf_draugr_ritual_headpiece.nut
    {
        en = "Barrowkin Ritual Headpiece"
        ru = "Ритуальный головной убор курганника"
    }
    // FILE: scripts/items/helmets/rf_draugr/rf_draugr_skull_headdress.nut
    {
        en = "Barrowkin Skull Headdress"
        ru = "Черепной шлем курганника"
    }
    {
        en = "A ram's skull built into a headdress, likely used by some spiritual leader."
        ru = "Череп барана, встроенный в головной убор, вероятно, использовавшийся каким-то духовным лидером."
    }
    // FILE: scripts/items/helmets/rf_draugr/rf_draugr_white_bear_headpiece.nut
    {
        en = "Barrowkin White Bear Headpiece"
        ru = "Медвежья шапка курганника"
    }
    // FILE: scripts/items/helmets/rf_draugr/rf_draugr_wolf_headpiece.nut
    {
        en = "Barrowkin Wolf Headpiece"
        ru = "Волчья шапка курганника"
    }
    // FILE: scripts/items/helmets/rf_great_helm.nut
    {
        en = "Great Helm"
        ru = "Топфхельм"
    }
    {
        en = "A heavy, fully enclosed helm that extremely hinders vision but makes up for it with unparalleled protection."
        ru = "Тяжелый, полностью закрытый шлем, который сильно затрудняет обзор, но компенсирует это непревзойденной защитой."
    }
    // FILE: scripts/items/helmets/rf_greatsword_helm.nut
    {
        en = "Duelist's  Helmet"
        ru = "Шлем дуэлянта"
    }
    // en = "helmet"
    // FILE: scripts/items/helmets/rf_half_closed_sallet.nut
    {
        en = "Half Closed Sallet"
        ru = "Салад"
    }
    {
        en = "A finely crafted half-closed sallet. Provides excellent defense with some vision loss."
        ru = "Умело выкованный салад, обеспечивающий отличную защиту при некоторой потере обзора."
    }
    // FILE: scripts/items/helmets/rf_half_closed_sallet_with_bevor.nut
    {
        en = "Half Closed Sallet with Bevor"
        ru = "Салад с бувигером"
    }
    {
        en = "A finely crafted half-closed sallet helmet paired with an equally finely crafted bevor. An expensive piece only seen on the most wealthy."
        ru = "Умело выкованный салад в паре с не менее прекрасным бувигером. Дорогой шлем, обладать которым могут лишь богачи."
    }
    // FILE: scripts/items/helmets/rf_half_closed_sallet_with_mail.nut
    {
        en = "Half Closed Sallet with Mail"
        ru = "Салад с кольчужным койфом"
    }
    {
        en = "A finely crafted half-closed sallet over a mail coif. Provides excellent protection."
        ru = "Умело выкованный салад, одеваемый поверх кольчужного койфа, обеспечивающий отличную защиту."
    }
    // FILE: scripts/items/helmets/rf_hounskull_bascinet_with_mail.nut
    {
        en = "Hounskull Bascinet with Mail"
        ru = "Хундскугель с кольчужным койфом"
    }
    {
        en = "This bascinet with hounskull visor provides phenomenal defense and coverage. Some of the best protection crowns can buy."
        ru = "Этот бацинет с конусовидным забралом закрывает всю голову и обеспечивает прекрасную защиту. Один из лучших шлемов, что можно купить за золото."
    }
    // FILE: scripts/items/helmets/rf_padded_conical_billed_helmet.nut
    {
        en = "Padded Conical Billed Helmet"
        ru = "Конический шлем со стёганым подшлемником"
    }
    {
        en = "A helmet of foreign styling over aketon padding, the billed visor covers more of the face with less overall metal."
        ru = "Шлем со стёганым подшлемником, привезённый из неведомой страны, его личина закрывает большую часть головы при меньшем весе металла."
    }
    // FILE: scripts/items/helmets/rf_padded_sallet_helmet.nut
    {
        en = "Padded Sallet Helmet"
        ru = "Салад со стёганым подшлемником"
    }
    {
        en = "A well-made sallet helmet over aketon padding. Offers great protection without much weight."
        ru = "Умело выкованный салад со стёганым подшлемником обеспечивает отличную защиту при небольшом весе."
    }
    // FILE: scripts/items/helmets/rf_padded_scale_helmet.nut
    {
        en = "Padded Scale Helmet"
        ru = "Чешуйчатый шлем со стёганым подшлемником"
    }
    {
        en = "A helmet made of overlapping iron scales over an aketon cap. Provides mediocre protection when compared to the weight."
        ru = "Шлем из перекрывающих друг друга чешуек поверх стёганого подшлемника. Обеспечивает посредственную защиту в пересчете на вес."
    }
    // FILE: scripts/items/helmets/rf_padded_skull_cap.nut
    {
        en = "Padded Skull Cap"
        ru = "Мисюрка со стёганым подшлемником"
    }
    {
        en = "A skull cap over aketon padding that provides strong protection, albeit with lackluster coverage."
        ru = "Мисюрка со стёганым подшлемником, обеспечивающая надежную защиту, но лишь части головы."
    }
    // FILE: scripts/items/helmets/rf_padded_skull_cap_with_rondels.nut
    {
        en = "Padded Skull Cap with Rondels"
        ru = "Мисюрка с ронделями и стёганым подшлемником"
    }
    {
        en = "A skull cap with rondels overlaying a padded aketon cap."
        ru = "Мисюрка с ронделями поверх мягкого стёганого подшлемника."
    }
    // FILE: scripts/items/helmets/rf_sallet_helmet.nut
    {
        en = "Sallet Helmet"
        ru = "Бацинет"
    }
    {
        en = "A simple, well-made sallet helmet offering good protection."
        ru = "Простой, но умело выкованный салад, обеспечивающий хорошую защиту."
    }
    // FILE: scripts/items/helmets/rf_sallet_helmet_with_bevor.nut
    {
        en = "Sallet Helmet with Bevor"
        ru = "Салад с бувигером"
    }
    {
        en = "A well-made sallet helmet paired with a finely crafted bevor. An expensive piece offering excellent protection."
        ru = "Умело выкованный салад в паре с не менее прекрасным бувигером. Дорогой шлем, обладать которым могут лишь богачи."
    }
    // FILE: scripts/items/helmets/rf_sallet_helmet_with_mail.nut
    {
        en = "Sallet Helmet with Mail"
        ru = "Салад с кольчужным койфом"
    }
    {
        en = "A well-made sallet helmet over a mail coif. Provides great overall protection for any soldier."
        ru = "Умело выкованный салад, одеваемый поверх кольчужного койфа, обеспечивающий отличную защиту."
    }
    // FILE: scripts/items/helmets/rf_scale_helmet.nut
    {
        en = "Scale Helmet"
        ru = "Чешуйчатый шлем"
    }
    {
        en = "A helmet made of overlapping iron scales. Provides mediocre protection when compared to the weight."
        ru = "Шлем из перекрывающих друг друга чешуек, обеспечивающий посредственную защиту в пересчете на вес."
    }
    // FILE: scripts/items/helmets/rf_skull_cap.nut
    {
        en = "Skull Cap"
        ru = "Цервельер"
    }
    {
        en = "A simple helmet made out of a single piece of iron that provides strong protection, albeit with lackluster coverage."
        ru = "Простой шлем, сделанный из цельного куска железа, обеспечивает надежную защиту, но лишь части головы."
    }
    // FILE: scripts/items/helmets/rf_skull_cap_with_mail.nut
    {
        en = "Skull Cap with Mail"
        ru = "Мисюрка с кольчужным койфом"
    }
    {
        en = "A skull cap over mail providing strong overall protection."
        ru = "Мисюрка с кольчужным койфом дарует хорошую защиту."
    }
    // FILE: scripts/items/helmets/rf_skull_cap_with_rondels.nut
    {
        en = "Skull Cap with Rondels"
        ru = "Мисюрка с ронделями"
    }
    {
        en = "A skull cap with rondels to protect the sides of the head."
        ru = "Мисюрка с ронделями для защиты висков."
    }
    // FILE: scripts/items/helmets/rf_snubnose_bascinet_with_mail.nut
    {
        en = "Snubnose Bascinet with Mail"
        ru = "Бацинет с бармицей"
    }
    {
        en = "This bascinet with snubnose visor provides phenomenal defense and coverage. Some of the best protection crowns can buy."
        ru = "Этот бацинет с выгнутым забралом обеспечивает прекрасную защиту и покрытие. Один из лучших шлемов, который возможно купить."
    }
    // FILE: scripts/items/helmets/rf_vampire_lord_helmet.nut
    {
        en = "Necrosavant Lord Crown"
        ru = "Венец некросаванта-владыки"
    }
    {
        en = "An ornamental crown worn by Necrosavant Lords."
        ru = "Украшенный венец, носимый некросавантами-владыками."
    }
    // FILE: scripts/items/helmets/rf_visored_bascinet.nut
    {
        en = "Visored Bascinet"
        ru = "Бацинет с узким забралом"
    }
    {
        en = "A large bascinet with a hinged visor allowing for better breathing and vision outside of battle."
        ru = "Большой бацинет с откидывающимся забралом, позволяющий лучше дышать и видеть вне боя."
    }
    // FILE: scripts/items/loot/rf_geist_tear_item.nut
    {
        en = "Geist Tear"
        ru = "Слеза призрака"
    }
    {
        en = "When a geist leaves this plane, sometimes a gem is left behind. Wise men believe it is the ethereal essence of the spirit made manifest."
        ru = "Призрак, покидая сей мир, иногда оставляет за собой драгоценный камень. Мудрецы говорят, что это сама сущность духа, воплощённая в явь."
    }
    // FILE: scripts/items/loot/rf_hollenhund_bones_item.nut
    {
        en = "Hollenhund Bones"
        ru = "Кости адской гончей"
    }
    {
        en = "You don't know how these bones become solid because the creature they came from definitely wasn't. They must contain some power from the realm of spirits."
        ru = "Вы не знаете, как эти кости стали твёрдыми, потому что существо, от которого они произошли, определённо не было таковым. Они, должно быть, содержат в себе силу из мира духов."
    }
    // FILE: scripts/items/misc/anatomist/rf_anatomist_potion_item.nut
    {
        en = "Mutates the body, causing sickness"
        ru = "Изменяет тело, вызывая недомогание"
    }
    // FILE: scripts/items/misc/anatomist/rf_banshee_potion_item.nut
    {
        en = "Potion of Serenity"
        ru = "Зелье безмятежности"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "A thin, shimmering distillate refined from the spectral residue of  <who:str>. The fluid is deceptively light, almost weightless in the hand, and carries a sharp stinging scent. Clinical trials indicate that the brew stabilizes the subject's humors, aligning their temperament toward a constant state of positivity. This ensures the drinker is not only more resilient against terror or grief, but also more likely to ascend into a state of inspired confidence. Subjects report a persistent, phantom ringing in their ears for a few days after ingestion that subsides with time but never really goes away."
        ru = "Тонкий, мерцающий дистиллят, очищенный из спектрального остатка, который оставляет <who:t?>. Жидкость обманчиво легка, почти невесома в руке, и обладает резким жгучим запахом. Испытания показывают, что этот отвар гармонизирует гуморы испытуемого, придавая его характеру постоянное позитивное состояние. Это не только делает выпившего более устойчивым к ужасу или горю, но и повышает вероятность перехода в состояние вдохновенной уверенности. Испытуемые сообщают о постоянном призрачном звоне в ушах в течение нескольких дней после приёма, который со временем стихает, но никогда полностью не исчезает."
    }
    {
        // this.m.Description = "A thin, shimmering distillate refined from the spectral residue of " + entityName + ". The fluid is deceptively light, almost weightless in the hand, and carries a sharp stinging scent. Clinical trials indicate that the brew stabilizes the subject\'s humors, aligning their temperament toward a constant state of positivity. This ensures the drinker is not only more resilient against terror or grief, but also more likely to ascend into a state of inspired confidence. Subjects report a persistent, phantom ringing in their ears for a few days after ingestion that subsides with time but never really goes away.";
        mode = "pattern"
        en = "A thin, shimmering distillate refined from the spectral residue of <who:str>. The fluid is deceptively light, almost weightless in the hand, and carries a sharp stinging scent. Clinical trials indicate that the brew stabilizes the subject's humors, aligning their temperament toward a constant state of positivity. This ensures the drinker is not only more resilient against terror or grief, but also more likely to ascend into a state of inspired confidence. Subjects report a persistent, phantom ringing in their ears for a few days after ingestion that subsides with time but never really goes away."
        ru = "Тонкий, мерцающий дистиллят, очищенный из спектрального остатка, который оставляет <who:t?>. Жидкость обманчиво легка, почти невесома в руке, и обладает резким жгучим запахом. Испытания показывают, что этот отвар гармонизирует гуморы испытуемого, придавая его характеру постоянное позитивное состояние. Это не только делает выпившего более устойчивым к ужасу или горю, но и повышает вероятность перехода в состояние вдохновенной уверенности. Испытуемые сообщают о постоянном призрачном звоне в ушах в течение нескольких дней после приёма, который со временем стихает, но никогда полностью не исчезает."
    }
    // FILE: scripts/items/shields/rf_draugr/rf_draugr_round_shield.nut
    {
        en = "Barrowkin Round Shield"
        ru = "Круглый щит курганника"
    }
    {
        en = "An old round wooden shield, larger than most round shields."
        ru = "Старый круглый деревянный щит, крупнее обычных щитов."
    }
    // FILE: scripts/items/tools/rf_grave_chill_bomb_item.nut
    {
        en = "Gravedust Pot"
        ru = "Горшок могильной пыли"
    }
    {
        en = "A fragile pot filled with fine dust prepared by grinding the remnants of nightmarish creatures. The dust seems to have strong psychotic effects, with even a quick whiff triggering intense feelings of gloom and despair. Can be thrown at short ranges."
        ru = "Хрупкий горшок, наполненный мелкой пылью, приготовленной из измельчённых останков кошмарных чудищ. Похоже, пыль оказывает сильное психотическое действие, даже краткий вдох вызывает интенсивное чувство уныния и отчаяния. Может быть брошен на короткие дистанции."
    }
    {
        en = "Worn in Offhand"
        ru = "Берётся в левую руку"
    }
    {
        en = "Is destroyed on use"
        ru = "Уничтожается при использовании"
    }
    // FILE: scripts/items/weapons/greenskins/rf_orc_mace_2h.nut
    {
        en = "Skull Crusher"
        ru = "Дробитель черепов"
    }
    {
        en = "A huge length of wood with a lot of metal scrap crudely nailed to its head. Too heavy to be used effectively by the average human."
        ru = "Огромный кусок дерева с кучей металлического лома, грубо прибитого к его головке. Слишком тяжёлый, чтобы его мог эффективно использовать обычный человек."
    }
    // FILE: scripts/items/weapons/named/named_rf_battle_axe.nut
    {
        en = "A master smith has ensured that this axe sings as it swings, with pristine finishing to match."
        ru = "Умелый кузнец позаботился о том, чтобы этот топор пел при ударах, а его отделка была безупречной."
    }
    // FILE: scripts/items/weapons/named/named_rf_draugr_bardiche.nut
    {
        en = "This venerable axe features a large ornamented blade that is built for war and strikes with the weight of a weapon made to end fights quickly. Not unlike a modern bardiche in form and function."
        ru = "Этот древний топор с большим, украшенным гравировкой лезвием, создан для войны и наносит могучие удары, способные быстро убить противника. По виду и применению напоминает современный бердыш."
    }
    // FILE: scripts/items/weapons/named/named_rf_draugr_greatsword.nut
    {
        en = "A long-bladed sword lined with runes from an ancient civilization that despite its age maintains a keen edge. Has a bone handle construction seemingly as much for ornamentation as function."
        ru = "Двуручный меч, покрытый древними рунами, несмотря на свой возраст, сохраняет острую кромку. Его костяная рукоять предназначена не столько для боевого применения, сколько для красоты."
    }
    // FILE: scripts/items/weapons/named/named_rf_halberd.nut
    {
        en = "This masterfully wrought halberd features a blade that is built for war and strikes with the weight of a weapon made to end fights quickly."
        ru = "Лезвие этой искусно выкованной алебарды создано для сражений, его мощь позволяет завершить бой одним ударом."
    }
    // FILE: scripts/items/weapons/named/named_rf_kriegsmesser.nut
    {
        en = "An exceptionally crafted great cleaver, well-balanced and deadly. Capable of delivering deep cuts, while moving nimbly like a sword."
        ru = "Исключительно умело выкованный двуручный тесак, сбалансированный и смертоносный. Он способен наносить глубокие резаные раны, двигаясь с проворством обычного меча."
    }
    // FILE: scripts/items/weapons/named/named_rf_longsword.nut
    {
        en = "This exquisite piece of craftsmanship has unrivaled quality. The blade sings as it swings through the air."
        ru = "Этот изысканный клинок отличается непревзойдённым качеством. Лезвие поёт, рассекая воздух."
    }
    // FILE: scripts/items/weapons/named/named_rf_poleaxe.nut
    {
        en = "This fine poleaxe is built for piercing mail and caving in helmets. It is the work of a mastersmith who knew the demands of battle."
        ru = "Этот изящный полэкс создан для пробивания доспехов и шлемов. Он изготовлен мастером, знающим толк в сражениях."
    }
    // FILE: scripts/items/weapons/named/named_rf_poleflail.nut
    {
        en = "Impossible to confuse for the agricultural tool it is based upon, the beautiful craftmanship of a master weaponsmith is clear to see."
        ru = "Невозможно спутать с сельскохозяйственным орудием, на основе которого он изготовлен, а прекрасная работа мастера-оружейника очевидна."
    }
    // FILE: scripts/items/weapons/named/named_rf_swordstaff.nut
    {
        en = "A well-crafted Swordstaff, as beautiful as it is deadly. This masterpiece would make a welcome addition to any mercenary company."
        ru = "Умело выкованная глефа, столь же прекрасная, сколь и смертоносная. Этот шедевр станет желанным дополнением к любому отряду наемников."
    }
    // FILE: scripts/items/weapons/named/named_rf_voulge.nut
    {
        en = "This masterfully wrought voulge features a blade that is built for war and strikes with the weight of a weapon made to end fights quickly."
        ru = "Клинок этого мастерски выкованного вульжа создан для великих битв, его тяжёлые удары быстро завершат любой поединок."
    }
    // FILE: scripts/items/weapons/rf_battle_axe.nut
    {
        en = "Battle Axe"
        ru = "Боевой топор"
    }
    {
        en = "A two-handed axe designed for versatile strikes."
        ru = "Двуручный топор, предназначенный для нанесения универсальных ударов."
    }
    // FILE: scripts/items/weapons/rf_draugr/rf_draugr_axe.nut
    {
        en = "Barrowkin Axe"
        ru = "Топор курганника"
    }
    {
        en = "A heavy and worn axe from an ancient civilization decorated with the claws of some beast."
        ru = "Тяжёлый и выщербленный древний топор, украшенный когтями какого-то зверя."
    }
    // FILE: scripts/items/weapons/rf_draugr/rf_draugr_battle_axe.nut
    {
        en = "Barrowkin Battle Axe"
        ru = "Боевой топор курганника"
    }
    {
        en = "This ornamented axe has a small head and long haft for quick and damaging blows. The metalwork is otherwise crude."
        ru = "Этот украшенный резьбой топор имеет небольшую головку и длинное топорище для быстрых и сильных ударов. Сам металл выкован довольно небрежно."
    }
    // FILE: scripts/items/weapons/rf_draugr/rf_draugr_cleaver.nut
    {
        en = "Barrowkin Cleaver"
        ru = "Тесак курганника"
    }
    {
        en = "Ornamentation on this otherwise crude blade suggests a culture with reverence for that sort of thing."
        ru = "Этот грубый клинок украшен искусной гравировкой, похоже, в древности подобное очень любили."
    }
    // FILE: scripts/items/weapons/rf_draugr/rf_draugr_greataxe.nut
    {
        en = "Barrowkin Greataxe"
        ru = "Двуручный топор курганника"
    }
    {
        en = " An ancient axe made with crude metal and a massive head to devastate with every strike."
        ru = "Древний топор грубой ковки с тяжёлым лезвием, способный сокрушить врага одним ударом."
    }
    // FILE: scripts/items/weapons/rf_draugr/rf_draugr_shaman_staff.nut
    {
        en = "Barrow Seer's Staff"
        ru = "Посох курганного провидца"
    }
    {
        en = "This highly ornamented, ram-skulled staff suggests a culture with strong ritualistic beliefs."
        ru = "Этот богато украшенный посох с бараньим черепом происходит из культуры с сильными языческими верованиями."
    }
    // FILE: scripts/items/weapons/rf_draugr/rf_draugr_sword.nut
    {
        en = "Ancestral Sword"
        ru = "Родовой меч"
    }
    {
        en = "An ancient and somewhat primitive one-handed sword decorated with animal teeth."
        ru = "Древний и несколько примитивный одноручный меч, украшенный зубами животных."
    }
    // FILE: scripts/items/weapons/rf_draugr/rf_draugr_voulge.nut
    {
        en = "Barrowkin Long Blade"
        ru = "Длинный клинок курганника"
    }
    {
        en = "A heavy chopping blade on the end of a long pole meant for hacking at a distance."
        ru = "Тяжелый рубящий клинок на конце длинного древка, предназначенный для рубки на расстоянии."
    }
    // FILE: scripts/items/weapons/rf_great_khopesh.nut
    {
        en = "Great Khopesh"
        ru = "Большой хопеш"
    }
    {
        en = "A long two-handed blade that can deal deep cuts and devastating blows."
        ru = "Длинный двуручный клинок, способный наносить глубокие резаные раны и сокрушительные удары."
    }
    // FILE: scripts/items/weapons/rf_greatsword.nut
    {
        en = "A long two-handed blade as good for crushing as for cutting."
        ru = "Большой двуручный меч. Хорошо подходит, чтобы рубить и крушить врагов."
    }
    // FILE: scripts/items/weapons/rf_halberd.nut
    {
        en = "Halberd"
        ru = "Хальберд"
    }
    {
        en = "A long polearm with pike-like point and a blade for striking over some distance and a hammer to destroy armor."
        ru = "Длинное древко, пикообразное остриё, лезвие для нанесения ударов издалека и молот для пробития доспехов."
    }
    // FILE: scripts/items/weapons/rf_kriegsmesser.nut
    {
        en = "A great combat cleaver capable of delivering deep cuts, while moving nimbly like a sword."
        ru = "Отличный двуручный тесак, способный наносить глубокие резаные раны, двигаясь с проворством обычного меча."
    }
    // FILE: scripts/items/weapons/rf_poleaxe.nut
    {
        en = "Poleaxe"
        ru = "Полэкс"
    }
    {
        en = "A versatile and formidable weapon with a long shaft, an axe head and a spear point making it an ideal choice for both close and long range melee combat."
        ru = "Универсальное и грозное оружие с длинным древком, головкой топора и острием копья, идеально подходящее как для ближнего, так и для дальнего ближнего боя."
    }
    {
        en = "Axe, Two-Handed"
        ru = "Топор, двуручное"
    }
    // FILE: scripts/items/weapons/rf_poleflail.nut
    {
        en = "Poleflail"
        ru = "Молотило"
    }
    {
        en = "A farmer's implement adapted for war, this weapon allows quick attacks from a safe distance."
        ru = "Фермерское орудие, приспособленное для войны, позволяет быстро атаковать с безопасного расстояния."
    }
    // FILE: scripts/items/weapons/rf_reinforced_wooden_poleflail.nut
    {
        en = "Reinforced Wooden Poleflail"
        ru = "Усиленное деревянное молотило"
    }
    {
        en = "A long-handled farmer's implement reinforced to be sturdier in battle."
        ru = "Крестьянское орудие на длинном древке, окованном для получения преимущества в бою."
    }
    // FILE: scripts/items/weapons/rf_swordstaff.nut
    {
        en = "Swordstaff"
        ru = "Меч на палке"
    }
    {
        en = "A straight bladed pole weapon, the swordstaff allows for versatile fighting up close and personal or while maintaining distance."
        ru = "Длинное древко с лезвием меча на конце позволяет вести бой как вблизи, так и на расстоянии."
    }
    // FILE: scripts/items/weapons/rf_two_handed_falchion.nut
    {
        en = "Two-Handed Falchion"
        ru = "Двуручный фальшион"
    }
    {
        en = "A larger variant of the falchion that can deliver deep and deadly cuts."
        ru = "Более крупный вариант фальшиона, оставляющий глубокие и смертельные раны."
    }
    // FILE: scripts/items/weapons/rf_voulge.nut
    {
        en = "A long shaft with a large blade attached at the end for delivering deep wounds from a distance."
        ru = "Длинное древко с большим лезвием на конце для нанесения глубоких ран на расстоянии."
    }
    // FILE: scripts/mods/mod_reforged/perk_group_collections/pgc_rf_armor.nut
    {
        en = "Armor"
        ru = "Броня"
    }
    // FILE: scripts/mods/mod_reforged/perk_group_collections/pgc_rf_exclusive_1.nut
    {
        en = "Exclusive"
        ru = "Исключительные"
    }
    // FILE: scripts/mods/mod_reforged/perk_group_collections/pgc_rf_fighting_style.nut
    {
        en = "Fighting Style"
        ru = "Боевой стиль"
    }
    // FILE: scripts/mods/mod_reforged/perk_group_collections/pgc_rf_shared_1.nut
    {
        en = "Shared"
        ru = "Для всех"
    }
    // FILE: scripts/mods/mod_reforged/perk_group_collections/pgc_rf_weapon.nut
    {
        en = "Weapon"
        ru = "Оружие"
    }
    // FILE: scripts/mods/mod_reforged/perk_groups/pg_rf_agile.nut
    {
        en = "Agile"
        ru = "Проворный"
    }
    // FILE: scripts/mods/mod_reforged/perk_groups/pg_rf_fast.nut
    {
        en = "Fast"
        ru = "Быстрый"
    }
    // FILE: scripts/mods/mod_reforged/perk_groups/pg_rf_heavy_armor.nut
    {
        en = "Heavy Armor"
        ru = "Тяжёлая броня"
    }
    // FILE: scripts/mods/mod_reforged/perk_groups/pg_rf_knave.nut
    {
        en = "Knave"
        ru = "Подлец"
    }
    // FILE: scripts/mods/mod_reforged/perk_groups/pg_rf_laborer.nut
    {
        en = "Laborer"
        ru = "Рабочий"
    }
    // FILE: scripts/mods/mod_reforged/perk_groups/pg_rf_light_armor.nut
    {
        en = "Light Armor"
        ru = "Лёгкая броня"
    }
    // FILE: scripts/mods/mod_reforged/perk_groups/pg_rf_medium_armor.nut
    {
        en = "Medium Armor"
        ru = "Средняя броня"
    }
    // FILE: scripts/mods/mod_reforged/perk_groups/pg_rf_pauper.nut
    {
        en = "Pauper"
        ru = "Нищий"
    }
    // FILE: scripts/mods/mod_reforged/perk_groups/pg_rf_power.nut
    {
        en = "Powerful Strikes"
        ru = "Мощные удары"
    }
    // FILE: scripts/mods/mod_reforged/perk_groups/pg_rf_raider.nut
    {
        en = "Raider"
        ru = "Налётчик"
    }
    // FILE: scripts/mods/mod_reforged/perk_groups/pg_rf_ranged.nut
    {
        en = "Ranged Combat"
        ru = "Дальний бой"
    }
    // FILE: scripts/mods/mod_reforged/perk_groups/pg_rf_soldier.nut
    {
        en = "Soldier"
        ru = "Воин"
    }
    // FILE: scripts/mods/mod_reforged/perk_groups/pg_rf_swift.nut
    {
        en = "Swift Strikes"
        ru = "Быстрые удары"
    }
    // FILE: scripts/mods/mod_reforged/perk_groups/pg_rf_tactician.nut
    {
        en = "Tactician"
        ru = "Тактик"
    }
    // FILE: scripts/mods/mod_reforged/perk_groups/pg_rf_throwing.nut
    {
        en = "Throwing"
        ru = "Метательное оружие"
        fins = "метательным оружием"
    }
    // FILE: scripts/mods/mod_reforged/perk_groups/pg_rf_tough.nut
    {
        en = "Tough"
        ru = "Крепыш"
    }
    // FILE: scripts/mods/mod_reforged/perk_groups/pg_rf_trained.nut
    {
        en = "Trained"
        ru = "Тренированный"
    }
    // FILE: scripts/mods/mod_reforged/perk_groups/pg_rf_trapper.nut
    {
        en = "Trapper"
        ru = "Ловец"
    }
    // FILE: scripts/mods/mod_reforged/perk_groups/pg_rf_vicious.nut
    {
        en = "Vicious"
        ru = "Порочный"
    }
    // FILE: scripts/mods/mod_reforged/perk_groups/pg_rf_vigorous.nut
    {
        en = "Vigorous"
        ru = "Энергичный"
    }
    // FILE: scripts/mods/mod_reforged/perk_groups/pg_rf_wildling.nut
    {
        en = "Wildling"
        ru = "Одичавший"
    }
    // FILE: scripts/mods/mod_reforged/perk_groups/special/pg_special_rf_back_to_basics.nut
    {
        en = "Special Perks"
        ru = "Особый навык"
    }
    // FILE: scripts/mods/mod_reforged/perk_groups/special/pg_special_rf_leadership.nut
    {
        en = "Leadership"
        ru = "Лидерство"
    }
    // FILE: scripts/scenarios/world/rf_old_swordmaster_scenario.nut
    {
        en = "Reforged - Old Swordmaster"
        ru = "Reforged - Старый мастер меча"
    }
    {
        // this.m.Description = "[p=c][img]gfx/ui/events/event_17.png[/img][/p][p]You are a legendary swordmaster, eager to pass on your skills to others! " + ::MSU.Text.colorNegative("Read the text in the intro event for details on how this origin works!") +"\n\n[color=#bcad8c]Teacher:[/color] Upon leveling up, every recruit has a chance to gain a free Sword perk.\n[color=#bcad8c]Swords Only:[/color] Your company can only use swords but gain special bonuses when using them. Ranged Weapons and Banner are allowed.\n[color=#bcad8c]Handpicked:[/color] Limited to " + this.m.BrothersMax + " total characters and maximum " + this.m.BrothersMaxInCombat + " in battle.\n[color=#bcad8c]Young Blood:[/color] Highly proficient melee backgrounds are not available for hire.\n[color=#bcad8c]Hard Road:[/color] Difficulty surges early and work offered is harder than usual.\n[color=#bcad8c]Avatar:[/color] If your swordmaster dies, the campaign ends.[/p]";
        mode = "pattern"
        en = "[p=c][img]gfx/ui/events/event_17.png[/img][/p][p]You are a legendary swordmaster, eager to pass on your skills to others! <o:tag>Read the text in the intro event for details on how this origin works!<c:tag>\n\n[color=#bcad8c]Teacher:[/color] Upon leveling up, every recruit has a chance to gain a free Sword perk.\n[color=#bcad8c]Swords Only:[/color] Your company can only use swords but gain special bonuses when using them. Ranged Weapons and Banner are allowed.\n[color=#bcad8c]Handpicked:[/color] Limited to <m:int> total characters and maximum <k:int> in battle.\n[color=#bcad8c]Young Blood:[/color] Highly proficient melee backgrounds are not available for hire.\n[color=#bcad8c]Hard Road:[/color] Difficulty surges early and work offered is harder than usual.\n[color=#bcad8c]Avatar:[/color] If your swordmaster dies, the campaign ends.[/p]"
        ru = "[p=c][img]gfx/ui/events/event_17.png[/img][/p][p]Вы - легендарный мастер меча, жаждущий передать свои навыки другим! <o>Прочитайте текст во вступительном событии, чтобы узнать, как работает это происхождение!<c>\n\n[color=#bcad8c]Учитель:[/color] При повышении уровня каждый новобранец имеет шанс получить бесплатно навык из группы 'Мечи'.\n[color=#bcad8c]Только мечи:[/color] Ваш отряд может использовать только мечи, но получает специальные бонусы при их использовании. Дальнобойное оружие и знамя разрешены.\n[color=#bcad8c]Отборные:[/color] Размер отряда ограничен до <m> персонажей и максимум <k> в бою.\n[color=#bcad8c]Юная кровь:[/color] Высокопрофессиональные предыстории ближнего боя не доступны для найма.\n[color=#bcad8c]Трудный путь:[/color] Трудности возникают рано, и предлагаемая работа оказывается сложнее, чем обычно.\n[color=#bcad8c]Персонаж:[/color] Если ваш мастер меча погибнет, то кампания закончится.[/p]"
    }
    // FILE: scripts/scenarios/world/rf_random_solo.nut
    {
        en = "Reforged - Random Solo"
        ru = "Reforged - Случайный одиночка"
    }
    {
        en = "[p=c][img]gfx/ui/events/rf_random_solo_intro.png[/img][/p][p]A random start into the world.\n\n[color=#bcad8c]Random Start:[/color] Start with a single random character.\n[color=#bcad8c]Avatar:[/color] If your starting character dies, the campaign ends.\n[color=#bcad8c]Talented:[/color] Your starting character is level 4 and always has 3 stars in his talents.[/p]"
        ru = "[p=c][img]gfx/ui/events/rf_random_solo_intro.png[/img][/p][p]Случайный старт в мир.\n\n[color=#bcad8c]Случайный старт:[/color] Начните с одним случайным персонажем.\n[color=#bcad8c]Персонаж:[/color] Если ваш стартовый персонаж погибнет, то кампания закончится.\n[color=#bcad8c]Талантливый:[/color] Ваш стартовый персонаж имеет 4-й уровень и всегда с 3-мя звездами в талантах.[/p]"
    }
    {
        en = "Founded a mercenary company"
        ru = "Основал отряд наёмников"
    }
    // FILE: scripts/scenarios/world/rf_random_trio.nut
    {
        en = "Reforged - Random Trio"
        ru = "Reforged - Случайное трио"
    }
    {
        en = "[p=c][img]gfx/ui/events/event_80.png[/img][/p][p]A random start into the world, without any particular advantages or disadvantages.\n\n[color=#bcad8c]Random Start:[/color] Start with a roster of 3 random brothers.\n[color=#bcad8c]Talented:[/color] Your starting characters are level 2 and always have 2 stars in their talents.[/p]"
        ru = "[p=c][img]gfx/ui/events/event_80.png[/img][/p][p]Случайный старт в мире без каких-либо особых преимуществ или недостатков.\n\n[color=#bcad8c]Случайный старт:[/color] Начните с отрядом из 3-х случайных братьев.\n[color=#bcad8c]Талантливые:[/color] Ваши начальные персонажи имеют 2-й уровень и всегда обладают 2-мя звёздами в талантах.[/p]"
    }
    {
        en = "Joined a mercenary company"
        ru = "Вступил в отряд наёмников"
    }
    // FILE: scripts/skills/actives/rf_adjust_dented_armor_ally_skill.nut
    {
        en = "Adjust Ally's Dented Armor"
        ru = "Ремонт помятой брони союзника"
    }
    {
        en = "Adjust an ally's dented armor."
        ru = "Отремонтировать помятую броню союзника."
    }
    {
        en = "Removes the [$ $|Skill+rf_dented_armor_effect] effect"
        ru = "Снимает эффект [Помятая броня|Skill+rf_dented_armor_effect]"
    }
    // FILE: scripts/skills/actives/rf_adjust_dented_armor_skill.nut
    {
        en = "Adjust Dented Armor"
        ru = "Поправить помятую броню"
    }
    {
        en = "Adjust your dented armor. While this is an exhausting and time consuming task, it may be worthwhile to regain your mobility."
        ru = "Отремонтировать помятые доспехи. Это утомительная и трудоёмкая задача, но так можно вернуть себе подвижность."
    }
    // FILE: scripts/skills/actives/rf_ancestral_summons_skill.nut
    {
        en = "Ancestral Summons"
        ru = "Зов предков"
    }
    {
        en = "Call upon a buried Barrowkin to rise and join you in battle."
        ru = "Призвать похороненного курганника, чтобы он поднялся и присоединился к отряду в битве."
    }
    {
        en = "Can target any barrows on the map"
        ru = "Можно нацеливать на любой курган на карте"
    }
    {
        en = "Cannot be used on the same barrow twice"
        ru = "Нельзя использовать на одном кургане дважды"
    }
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_user) + " uses " + this.getName());
        mode = "pattern"
        en = "<who:str_tag> uses <n:str>"
        ru = "<who> использует умение '<n:t?>'"
    }
    // FILE: scripts/skills/actives/rf_arrow_to_the_knee_skill.nut
    {
        en = "Arrow to the Knee"
        ru = "Стрела в колене"
    }
    {
        en = "Will apply [$ $|Skill+rf_arrow_to_the_knee_debuff_effect] effect to the target on a hit"
        ru = "Накладывает на цель эффект [Стрела в колене|Skill+rf_arrow_to_the_knee_debuff_effect] при попадании"
    }
    // FILE: scripts/skills/actives/rf_bearded_blade_skill.nut
    {
        en = "Bearded Blade"
        ru = "Бородовидное лезвие"
    }
    {
        en = "Prepare to use the bearded blade of your axe to disarm your opponent."
        ru = "Использовать бородовидное лезвие топора, чтобы обезоружить противника."
    }
    {
        en = "Gain the [$ $|Skill+rf_bearded_blade_effect] effect that allows you to [disarm|Skill+disarmed_effect] your opponents"
        ru = "Персонаж получает эффект [Бородовидное лезвие|Skill+rf_bearded_blade_effect], которое позволяет [обезоружить|Skill+disarmed_effect] противника"
    }
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_user) + " uses Bearded Blade");
        mode = "pattern"
        en = "<who:str_tag> uses Bearded Blade"
        ru = "<who> использует умение 'Бородовидное лезвие'"
    }
    // FILE: scripts/skills/actives/rf_beckon_skill.nut
    {
        en = "Beckon"
        ru = "Зов"
    }
    {
        en = "Beckon your victim, forcing him to give up all thought and come towards you. The higher a character's [Resolve|Concept.Bravery], the higher the chance to resist being beckoned."
        ru = "Поманите жертву, чтобы она забыла обо всём и пошла к вам. Чем выше [решимость|Concept.Bravery] персонажа, тем выше шанс не поддаться зову."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Will trigger " + ::MSU.Text.colorNegative("1") + " [morale checks|Concept.Morale] on the target and if successful, the target gains the [$ $|Skill+rf_beckoned_effect] effect")
        plural = "n"
        en = "Will trigger <n:int_tag> [morale checks|Concept.Morale] on the target and if successful, the target gains the [$ $|Skill+rf_beckoned_effect] effect"
        n1 = "Устраивает цели <n> [проверку боевого духа|Concept.Morale], и если она удалась, накладывает на неё эффект [$ $|Skill+rf_beckoned_effect]"
        n2 = "Устраивает цели <n> [проверки боевого духа|Concept.Morale], и если они удались, накладывает на неё эффект [$ $|Skill+rf_beckoned_effect]"
        n5 = "Устраивает цели <n> [проверок боевого духа|Concept.Morale], и если они удались, накладывает на неё эффект [$ $|Skill+rf_beckoned_effect]"
    }
    {
        en = "Cannot be used against adjacent targets"
        ru = "Нельзя использовать на целях на соседних клетках"
    }
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(target) + " resists being beckoned thanks to his resolve");
        mode = "pattern"
        en = "<who:str_tag> resists being beckoned thanks to his resolve"
        ru = "<who> не поддаётся зову благодаря решимости"
    }
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(target) + " resists being beckoned thanks to his unnatural physiology");
        mode = "pattern"
        en = "<who:str_tag> resists being beckoned thanks to his unnatural physiology"
        ru = "<who> не поддаётся зову благодаря своей неестественной природе"
    }
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(target) + " is beckoned");
        mode = "pattern"
        en = "<who:str_tag> is beckoned"
        ru = "<who> поддаётся зову"
    }
    // FILE: scripts/skills/actives/rf_bestial_vigor_skill.nut
    {
        en = "Unleash your beastly vigor to shake off the effects of Fatigue and push your body beyond limits!"
        ru = "Персонаж даёт волю звериной энергии, которая избавляет от усталости и помогает выйти телу за пределы возможного!"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Current [Fatigue|Concept.Fatigue] is reduced by " + ::MSU.Text.colorizePct(this.m.FatigueRecoveredFraction))
        mode = "pattern"
        en = "Current [Fatigue|Concept.Fatigue] is reduced by <v:val_tag>"
        ru = "Текущая [усталость|Concept.Fatigue] уменьшается на <v>"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Gain " + ::MSU.Text.colorizeValue(this.m.ActionPointsGained, {AddSign = true}) + " [Action Points|Concept.ActionPoints] for this [turn|Concept.Turn]")
        mode = "pattern"
        en = "Gain <v:val_tag> [Action Points|Concept.ActionPoints] for this [turn|Concept.Turn]"
        ru = "Получает <v> [ОД|Concept.ActionPoints] на этот [ход|Concept.Turn]"
    }
    {
        // text = "Is only usable " + ::MSU.Text.colorNegative("once") + " per battle"
        mode = "pattern"
        en = "Is only usable <o:tag>once<c:tag> per battle"
        ru = "Используется только <o>раз<c> за бой"
    }
    // FILE: scripts/skills/actives/rf_between_the_eyes_skill.nut
    {
        en = "Attempt to land your next attack right between your target's eyes."
        ru = "Попытаться попасть прямо промеж глаз цели."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Gain the " + ::Reforged.NestedTooltips.getNestedSkillName(effect) + " effect")
        mode = "pattern"
        en = "Gain the <e:tag> effect"
        ru = "Даёт эффект <e>"
    }
    // FILE: scripts/skills/actives/rf_blitzkrieg_skill.nut
    {
        en = "Order your men to attack as fast as possible!"
        ru = "Приказать соратникам атаковать как можно скорее!"
    }
    {
        en = "Does not affect allies who are [fleeing|Concept.Morale], [$ $|Skill+stunned_effect], or [$ $|Skill+sleeping_effect]"
        ru = "Не действует на союзников, которые [бегут|Concept.Morale], [оглушены|Skill+stunned_effect] или [спят|Skill+sleeping_effect]"
    }
    {
        en = "Cannot be used more than once per day (company-wide)"
        ru = "Нельзя использовать более одного раза в день (учитывается время кампании)"
    }
    {
        // text = ::MSU.Text.colorNegative("Has already been used by the company this day")
        mode = "pattern"
        en = "<o:tag>Has already been used by the company this day<c:tag>"
        ru = "<o>Уже использовался отрядом в этот день<c>"
    }
    // FILE: scripts/skills/actives/rf_cheap_trick_skill.nut
    {
        en = "Deceive your enemies and strike with precision, sacrificing power for accuracy with your next attack this [turn|Concept.Turn]."
        ru = "Обмануть врага, чтобы нанести точный удар при следующей атаке в этот [ход|Concept.Turn]. Жертвует силой ради точности."
    }
    {
        // text = "Gain " + ::MSU.Text.colorizeValue(this.m.HitChanceModifier, {AddSign = true, AddPercent = true}) + " chance to hit with your next attack"
        mode = "pattern"
        en = "Gain <v:val_tag> chance to hit with your next attack"
        ru = "Получает <v> к шансу попадания следующим ударом"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Deal " + ::MSU.Text.colorizeMult(this.m.DamageRegularMult ) + " less damage with your next attack")
        mode = "pattern"
        en = "Deal <v:val_tag> less damage with your next attack"
        ru = "Наносит на <v> меньше урона следующей атакой"
    }
    {
        // text = ::MSU.Text.colorNegative(::Reforged.Mod.Tooltips.parseString("Can only be used once per [turn|Concept.Turn]"))
        en = "Can only be used once per [turn|Concept.Turn]"
        ru = "Используется только один раз за [ход|Concept.Turn]"
    }
    // en = "<::MSU.Text.colorNegative(::Reforged.Mod.Tooltips.parseString(Can only be used once per [turn|Concept.Turn]))>"
    // FILE: scripts/skills/actives/rf_cleaving_split_skill.nut
    {
        en = "Cleaving Split"
        ru = "Рассекающий выпад"
    }
    {
        en = "A wide-swinging overhead attack performed for maximum reach rather than force that can hit two tiles in a straight line."
        ru = "Размашистый удар, позволяющий атаковать сразу две цели, стоящие друг за другом."
    }
    {
        en = "Cleaved in two"
        ru = "Разрублен надвое"
    }
    {
        en = "Can hit up to 2 targets"
        ru = "Может поразить до двух целей"
    }
    // FILE: scripts/skills/actives/rf_cleaving_swing_skill.nut
    {
        en = "Cleaving Swing"
        ru = "Рассекающий взмах"
    }
    {
        en = "Swinging the weapon in a wide arc that hits three adjacent tiles in counter-clockwise order. Be careful around your own men unless you want to relieve your payroll!"
        ru = "Удар с размахом по широкой дуге, поражающий три соседних клетки по часовой стрелке. Будьте осторожны в окружении союзников, если только не хотите сэкономить на дневных жалованиях!"
    }
    {
        en = "Can hit up to 3 targets"
        ru = "Может поразить до трёх целей"
    }
    // FILE: scripts/skills/actives/rf_command_skill.nut
    {
        en = "Command an ally to act now!\nCannot be used on fleeing or stunned allies."
        ru = "Приказать союзнику действовать немедленно!\nНельзя использовать на убегающих или оглушённых союзниках."
    }
    {
        en = "Move the target to the next position in the [turn|Concept.Turn] sequence"
        ru = "[Ход|Concept.Turn] цели наступит сразу после хода персонажа, отдавшего приказ"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("The target recovers " + ::MSU.Text.colorPositive(this.m.ActionPointsRecovered) + " [Action Point(s)|Concept.ActionPoints]")
        mode = "pattern"
        en = "The target recovers <v:val_tag> [Action Point(s)|Concept.ActionPoints]"
        ru = "Цель восстанавливает <v> [ОД|Concept.ActionPoints]"
    }
    {
        // local logText = ::Const.UI.getColorizedEntityName(_user) + " uses Command";
        mode = "pattern"
        en = "<who:str_tag> uses Command"
        ru = "<who> использует умение 'Приказ'"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "<who:str_tag> uses Command on <ally:str_tag>"
        ru = "<who> использует умение 'Приказ' на союзнике <ally>"
    }
    // en = " on <::Const.UI.getColorizedEntityName(target)>"
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(target) + " recovers " + ::MSU.Text.colorPositive(recoveredActionPoints) + " Action Point(s)");
        mode = "pattern"
        en = "<who:str_tag> recovers <v:val_tag> Action Point(s)"
        ru = "<who> восстанавливает <v> ОД"
    }
    // FILE: scripts/skills/actives/rf_cover_ally_skill.nut
    {
        en = "Cover Ally"
        ru = "Прикрыть союзника"
    }
    {
        en = "Cover an adjacent ally, allowing them to move one tile ignoring [Zone of Control|Concept.ZoneOfControl] on their turn. Your Melee Skill, Melee Defense, Ranged Skill, and Ranged Defense will be reduced while providing cover, and if you get stunned or rooted or are no longer adjacent to the target, the cover will be lost."
        ru = "Прикрыть рядом стоящего союзника, позволяя ему во время своего [хода|Concept.Turn] переместиться на одну клетку, игнорируя [зону контроля|Concept.ZoneOfControl] противников. Навыки [ближнего|Concept.MeleeSkill] и [дальнего|Concept.RangeSkill] боя, защита в [ближнем|Concept.MeleeDefense] и [дальнем |Concept.RangeDefense] бою прикрывающего союзника персонажа будут снижены до [хода|Concept.Turn] союзника, а если персонаж будет [оглушён|Skill+stunned_effect], [обездвижен|Skill+rooted_effect] или перестанет находиться рядом с целью, то прикрытие будет потеряно."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("The target gains the [$ $|Skill+rf_move_under_cover_skill] skill which allows moving " + ::MSU.Text.colorPositive(1) + " tile ignoring [Zone of Control|Concept.ZoneOfControl]")
        plural = "v"
        en = "The target gains the [$ $|Skill+rf_move_under_cover_skill] skill which allows moving <v:val_tag> tile ignoring [Zone of Control|Concept.ZoneOfControl]"
        n1 = "Цель получает умение [Движение под прикрытием|Skill+rf_move_under_cover_skill], которое позволяет переместиться на <v> клетку, игнорируя [зоны контроля|Concept.ZoneOfControl]"
        n2 = "Цель получает умение [Движение под прикрытием|Skill+rf_move_under_cover_skill], которое позволяет переместиться на <v> клетки, игнорируя [зоны контроля|Concept.ZoneOfControl]"
        n5 = "Цель получает умение [Движение под прикрытием|Skill+rf_move_under_cover_skill], которое позволяет переместиться на <v> клеток, игнорируя [зоны контроля|Concept.ZoneOfControl]"
    }
    {
        en = "Will put the target first in the next [round's|Concept.Round] [turn|Concept.Turn] while under your cover"
        ru = "Ставит выбранного союзника первым в следующем [ходе боя|Concept.Round], пока он находится под прикрытием персонажа"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorNegative("Cannot be used while [Rooted|Concept.Rooted]"))
        mode = "pattern"
        en = "<o:tag>Cannot be used while [Rooted|Concept.Rooted]<c:tag>"
        ru = "<o>Нельзя использовать при [обездвиживании|Concept.Rooted]<c>"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorNegative("Cannot be used when already [$ $|Skill+rf_covering_ally_effect] to an ally"))
        mode = "pattern"
        en = "<o:tag>Cannot be used when already [$ $|Skill+rf_covering_ally_effect] to an ally<c:tag>"
        ru = "<o>Нельзя использовать, если персонаж уже [прикрывает|Skill+rf_covering_ally_effect] союзника<c>"
    }
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_user) + " provides cover to " + ::Const.UI.getColorizedEntityName(target));
        mode = "pattern"
        en = "<who:str_tag> provides cover to <who2:str_tag>"
        ru = "<who> обеспечил прикрытие союзнику <who2>"
    }
    // FILE: scripts/skills/actives/rf_deep_impact_skill.nut
    {
        en = "Hit them where it hurts the most."
        ru = "Бей в самое уязвимое место."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Costs " + ::MSU.Text.colorizeValue(this.m.TwoHandedAPCostAdd, {AddSign = true, InvertColor = true}) + " [Action Points|Concept.ActionPoints] with two-handed hammers")
        mode = "pattern"
        en = "Costs <v:val_tag> [Action Points|Concept.ActionPoints] with two-handed hammers"
        ru = "Затрачивает <v> [ОД|Concept.ActionPoints] с двуручными молотами"
    }
    {
        en = "Upon dealing damage to [Hitpoints|Concept.Hitpoints] inflicts the target with the [Deep Impact|Skill+rf_deep_impact_effect] effect"
        ru = "При нанесении урона по [ОЗ|Concept.Hitpoints] накладывает на цель эффект [Тяжёлое сотрясение|Skill+rf_deep_impact_effect]"
    }
    // en = "ID"
    // en = "Name"
    // en = "Description"
    // en = "AIBehaviorID"
    // FILE: scripts/skills/actives/rf_dynamic_duo_select_partner_skill.nut
    {
        en = "Select Partner"
        ru = "Выбрать напарника"
    }
    {
        en = "Select a partner for your [$ $|Perk+perk_rf_dynamic_duo] perk."
        ru = "Выбрать напарника для навыка [Неразлучная пара|Perk+perk_rf_dynamic_duo]."
    }
    {
        en = "The selected character will remain your partner until one of you dies or leaves the company"
        ru = "Выбранный персонаж будет оставаться с напарником до тех пор, пока один из них не умрёт или не покинет отряд"
    }
    {
        en = "Cannot select someone who is already part of a dynamic duo"
        ru = "Нельзя выбрать персонажа, который уже является частью другой неразлучной пары"
    }
    // FILE: scripts/skills/actives/rf_dynamic_duo_shuffle_skill.nut
    {
        en = "Shuffle"
        ru = "Замена"
    }
    {
        en = "Once per turn, switch places with your partner, provided neither you nor your partner is [$ $|Skill+stunned_effect] or rooted."
        ru = "Один раз за ход персонаж может поменяться местами с напарником, если оба не [оглушены|Skill+stunned_effect] и не [обездвижены|Skill+rooted_effect]."
    }
    {
        // local ret = "Costs " + (this.m.ActionPointCost == 0 ? "+0" : ::MSU.Text.colorizeValue(this.m.ActionPointCost, {AddSign = true, InvertColor = true})) + " [Action Point(s)|Concept.ActionPoints] and builds ";
        en = "Costs +0 [Action Point(s)|Concept.ActionPoints] and builds "
        ru = "Потребляет +0 [ОД|Concept.ActionPoints] и "
    }
    {
        // local ret = "Costs " + (this.m.ActionPointCost == 0 ? "+0" : ::MSU.Text.colorizeValue(this.m.ActionPointCost, {AddSign = true, InvertColor = true})) + " [Action Point(s)|Concept.ActionPoints] and builds ";
        mode = "pattern"
        en = "Costs <v:val_tag> [Action Point(s)|Concept.ActionPoints] and builds "
        ru = "Потребляет <v> [ОД|Concept.ActionPoints] и "
    }
    {
        // ret += (this.m.FatigueCost == 0 ? "+0" : ::MSU.Text.colorizeValue(this.m.FatigueCost, {AddSign = true, InvertColor = true})) + " [Fatigue|Concept.Fatigue] compared to the movement costs of the starting tile";
        en = "+0 [Fatigue|Concept.Fatigue] compared to the movement costs of the starting tile"
        ru = "+0 [выносливости|Concept.Fatigue] дополнительно к обычным затратам на передвижение в целевую клетку"
    }
    {
        // ret += (this.m.FatigueCost == 0 ? "+0" : ::MSU.Text.colorizeValue(this.m.FatigueCost, {AddSign = true, InvertColor = true})) + " [Fatigue|Concept.Fatigue] compared to the movement costs of the starting tile";
        mode = "pattern"
        en = "<v:val_tag> [Fatigue|Concept.Fatigue] compared to the movement costs of the starting tile"
        ru = "<v> [выносливости|Concept.Fatigue] дополнительно к обычным затратам на передвижение в целевую клетку"
    }
    {
        // text = ::MSU.Text.colorNegative("Requires a partner")
        mode = "pattern"
        en = "<o:tag>Requires a partner<c:tag>"
        ru = "<o>Требуется напарник<c>"
    }
    {
        // text = "Partner: " + partner.getName()
        mode = "pattern"
        en = "Partner: <n:str>"
        ru = "Напарник: <n>"
    }
    {
        en = "Swap places with your partner and put them next in the [turn|Concept.Turn] order"
        ru = "Поменяйтесь местами с напарником, поставив его рядом в очередности [хода|Concept.Turn]"
    }
    {
        // text = ::MSU.Text.colorNegative("Requires your partner to be present on the battlefield")
        mode = "pattern"
        en = "<o:tag>Requires your partner to be present on the battlefield<c:tag>"
        ru = "<o>Напарник должен быть на поле боя<c>"
    }
    {
        // text = ::MSU.Text.colorNegative("Requires your partner to be next to you")
        mode = "pattern"
        en = "<o:tag>Requires your partner to be next to you<c:tag>"
        ru = "<o>Напарник должен быть на соседней клетке<c>"
    }
    {
        // text = ::MSU.Text.colorNegative("Cannot be used while rooted")
        mode = "pattern"
        en = "<o:tag>Cannot be used while rooted<c:tag>"
        ru = "<o>Нельзя использовать, пока персонаж обездвижен<c>"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorNegative("Cannot be used more than once per [turn|Concept.Turn]"))
        mode = "pattern"
        en = "<o:tag>Cannot be used more than once per [turn|Concept.Turn]<c:tag>"
        ru = "<o>Нельзя использовать больше одного раза за [ход|Concept.Turn]<c>"
    }
    // FILE: scripts/skills/actives/rf_en_garde_toggle_skill.nut
    {
        en = "Toggle En Garde"
        ru = "Переключить 'На страже'"
    }
    {
        en = "Toggle your [$ $|Perk+perk_rf_en_garde] perk to be enabled or disabled."
        ru = "Включить или выключить навык [На страже|Perk+perk_rf_en_garde]."
    }
    {
        // text = "Currently " + (this.m.IsOn ? ::MSU.Text.colorPositive("enabled") : ::MSU.Text.colorNegative("disabled"))
        mode = "pattern"
        en = "Currently <o:tag>enabled<c:tag>"
        ru = "В настоящее время <o>включен<c>"
    }
    {
        // text = "Currently " + (this.m.IsOn ? ::MSU.Text.colorPositive("enabled") : ::MSU.Text.colorNegative("disabled"))
        mode = "pattern"
        en = "Currently <o:tag>disabled<c:tag>"
        ru = "В настоящее время <o>отключён<c>"
    }
    // FILE: scripts/skills/actives/rf_encourage_skill.nut
    {
        en = "Encourage"
        ru = "Ободрение"
    }
    {
        en = "Encourage an ally to raise their current [Morale|Concept.Morale]. Cannot be used on [fleeing|Concept.Morale] or [$ $|Skill+stunned_effect] allies."
        ru = "Ободрить союзника, повышая его текущий [боевой дух|Concept.Morale]. Нельзя использовать на [бегущих|Concept.Morale] или [оглушенных|Skill+stunned_effect] союзниках."
    }
    {  // noqa: unmatched
        // text = ::Reforged.Mod.Tooltips.parseString(format("Trigger a positive [Morale Check|Concept.Morale] for the target with a bonus of %s%s of your [Resolve|Concept.Bravery]", ::MSU.Text.colorizePct(this.m.EncourageBonusFraction), actualResolveBonus))
        mode = "pattern"
        en = "Trigger a positive [Morale Check|Concept.Morale] for the target with a bonus of <v:val_tag> of your [Resolve|Concept.Bravery]"
        ru = "Устраивает цели положительную [проверку боевого духа|Concept.Morale] с бонусом в <v> от [решимости|Concept.Bravery] персонажа"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "Trigger a positive [Morale Check|Concept.Morale] for the target with a bonus of <v:val_tag> (<b:val_tag>) of your [Resolve|Concept.Bravery]"
        ru = "Устраивает цели положительную [проверку боевого духа|Concept.Morale] с бонусом в <v> (<b>) от [решимости|Concept.Bravery] персонажа"
    }
    // en = "Trigger a positive [Morale Check|Concept.Morale] for the target with a bonus of <::MSU.Text.colorizePct(this.m.EncourageBonusFraction)><actualResolveBonus> of your [Resolve|Concept.Bravery]"
    {
        en = "Can only be used on characters who are of your faction and whose [morale|Concept.Morale] is lower than yours per tile of distance they are away"
        ru = "Может быть использовано только на союзниках, чей уровень [боевого духа|Concept.Morale] ниже уровня этого персонажа на каждую клетку расстояния до него"
    }
    // FILE: scripts/skills/actives/rf_ethereal_bite_skill.nut
    {
        en = "Ethereal Bite"
        ru = "Эфирный укус"
    }
    {
        en = "Gnaw at your victims' flesh, ignoring any physical obstruction."
        ru = "Прогрызть плоть жертвы, игнорируя любые физические препятствия."
    }
    {
        en = "Mangled"
        ru = "Истерзан"
    }
    {
        en = "Targets hit are inflicted with [$ $|Skill+rf_grave_chill_effect]"
        ru = "Поражённые цели получают эффект [$ $|Skill+rf_grave_chill_effect]"
    }
    // FILE: scripts/skills/actives/rf_flaming_arrows_skill.nut
    {
        en = "Flaming Arrow"
        ru = "Пламенная стрела"
    }
    {
        en = "An arrow with a flammable load which does additional fire damage and lights the target tile on fire, but is unwieldy to shoot."
        ru = "Стрела с горючим зарядом, наносящая дополнительный урон огнём и поджигающая целевую плитку, но громоздкая в процессе стрельбы."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("If a target is hit, will light the tile on fire for " + ::MSU.Text.colorNegative(2) + " [rounds|Concept.Round]")
        plural = "v"
        en = "If a target is hit, will light the tile on fire for <v:val_tag> [rounds|Concept.Round]"
        n1 = "Поджигает клетку цели при попадании на <v> [ход боя|Concept.Round]"
        n2 = "Поджигает клетку цели при попадании на <v> [хода боя|Concept.Round]"
        n5 = "Поджигает клетку цели при попадании на <v> [ходов боя|Concept.Round]"
    }
    // FILE: scripts/skills/actives/rf_follow_up_skill.nut
    {
        // text = "The damage dealt is reduced by " + ::MSU.Text.colorNegative("30%") + " and by an additional " + ::MSU.Text.colorNegative("10%") + " for every next attack up to a maximum of " + ::MSU.Text.colorNegative("90%")
        mode = "pattern"
        en = "The damage dealt is reduced by <v:val_tag> and by an additional <v2:val_tag> for every next attack up to a maximum of <v3:val_tag>"
        ru = "Наносимый урон снижается на <v> и дополнительно на <v2> за каждую следующую атаку до максимума в <v3>"
    }
    {
        // text = ::MSU.Text.colorNegative("Only usable with Two-Handed Melee weapons")
        mode = "pattern"
        en = "<o:tag>Only usable with Two-Handed Melee weapons<c:tag>"
        ru = "<o>Можно использовать только с двуручным оружием ближнего боя<c>"
    }
    // FILE: scripts/skills/actives/rf_gain_ground_skill.nut
    {
        en = "Gain Ground"
        ru = "Укрепить позицию"
    }
    {
        en = "Keep going! Immediately after killing an adjacent target you may move into their tile ignoring [Zone of Control|Concept.ZoneOfControl]."
        ru = "Не останавливайся! Сразу после убийства рядом стоящего противника персонаж может переместиться на его клетку, игнорируя [зоны контроля|Concept.ZoneOfControl]."
    }
    {
        // local ret = "Costs " + (this.m.ActionPointCost == 0 ? "+0" : ::MSU.Text.colorizeValue(this.m.ActionPointCost, {AddSign = true, InvertColor = true})) + " [Action Points|Concept.ActionPoints] and builds ";
        en = "Costs +0 [Action Points|Concept.ActionPoints] and builds "
        ru = "Потребляет +0 [ОД|Concept.ActionPoints] и "
    }
    {
        // local ret = "Costs " + (this.m.ActionPointCost == 0 ? "+0" : ::MSU.Text.colorizeValue(this.m.ActionPointCost, {AddSign = true, InvertColor = true})) + " [Action Points|Concept.ActionPoints] and builds ";
        mode = "pattern"
        en = "Costs <v:val_tag> [Action Points|Concept.ActionPoints] and builds "
        ru = "Потребляет <v> [ОД|Concept.ActionPoints] и "
    }
    {
        // text = ::MSU.Text.colorNegative("Can only be used immediately after killing an adjacent target")
        mode = "pattern"
        en = "<o:tag>Can only be used immediately after killing an adjacent target<c:tag>"
        ru = "<o>Можно использовать только сразу после убийства врага на соседней клетке<c>"
    }
    // FILE: scripts/skills/actives/rf_gouge_skill.nut
    {
        en = "Gouge"
        ru = "Изувечить"
    }
    {
        en = "A well-placed gouging attack that is likely to inflict debilitating [injuries|Concept.InjuryTemporary]."
        ru = "Точный удар, наносящий изнурительные [травмы|Concept.InjuryTemporary]."
    }
    {
        en = "Cut down"
        ru = "Сократить"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Inflicts " + ::MSU.Text.colorPositive(this.m.BleedStacks) + " stacks of [$ $|Skill+bleeding_effect] when dealing at least " + ::MSU.Text.colorNegative(::Const.Combat.MinDamageToApplyBleeding) + " damage to [Hitpoints|Concept.Hitpoints]")
        plural = "v"
        en = "Inflicts <v:val_tag> stacks of [$ $|Skill+bleeding_effect] when dealing at least <v2:val_tag> damage to [Hitpoints|Concept.Hitpoints]"
        n1 = "При нанесении не менее <v2> урона по [ОЗ|Concept.Hitpoints] цель получает <v> уровень эффекта [Кровотечение|Skill+bleeding_effect]"
        n2 = "При нанесении не менее <v2> урона по [ОЗ|Concept.Hitpoints] цель получает <v> уровня эффекта [Кровотечение|Skill+bleeding_effect]"
        n5 = "При нанесении не менее <v2> урона по [ОЗ|Concept.Hitpoints] цель получает <v> уровней эффекта [Кровотечение|Skill+bleeding_effect]"
    }
    {
        // text = "Has " + ::MSU.Text.colorNegative("-15%") + " chance to hit targets directly adjacent because the weapon is too unwieldy"
        mode = "pattern"
        en = "Has <v:val_tag> chance to hit targets directly adjacent because the weapon is too unwieldy"
        ru = "<v> к шансу попасть по целям рядом с персонажем из-за громоздкости оружия"
    }
    // FILE: scripts/skills/actives/rf_great_cleave_skill.nut
    {
        en = "Great Cleave"
        ru = "Великий раскол"
    }
    // FILE: scripts/skills/actives/rf_halberd_impale_skill.nut
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Has " + ::MSU.Text.colorizePct(this.m.DamageArmorMultAdd, {AddSign = true}) + " [armor effectiveness|Concept.CrushingDamage]")
        mode = "pattern"
        en = "Has <v:val_tag> [armor effectiveness|Concept.CrushingDamage]"
        ru = "<v> к [пробиванию брони|Concept.CrushingDamage]"
    }
    // FILE: scripts/skills/actives/rf_halberd_sunder_skill.nut
    {
        en = "Sunder"
        ru = "Раскол"
    }
    // FILE: scripts/skills/actives/rf_heavy_cleave_skill.nut
    {
        en = "Heavy Cleave"
        ru = "Тяжёлый раскол"
    }
    {
        en = "A large overhead cleaving attack that can inflict [$ $|Skill+bleeding_effect] wounds if there is no armor absorbing the blow and if the target is able to bleed at all."
        ru = "Высокий размашистый удар, наносящий [кровоточащие|Skill+bleeding_effect] раны небронированным противникам... если в их жилах течёт кровь."
    }
    {
        en = "Inflicts 2 stacks of [$ $|Skill+bleeding_effect]"
        ru = "Наносит 2 уровня эффекта [$ $|Skill+bleeding_effect]"
    }
    // FILE: scripts/skills/actives/rf_hew_skill.nut
    {
        en = "Hew"
        ru = "Подсечка"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(format("Has %s [Reach|Concept.Reach]", ::MSU.Text.colorizeValue(this.m.ReachAdd, {AddSign = true})))
        mode = "pattern"
        en = "Has <v:val_tag> [Reach|Concept.Reach]"
        ru = "[Досягаемость|Concept.Reach]: <v>"
    }
    // FILE: scripts/skills/actives/rf_hold_steady_skill.nut
    {
        en = "Order your men to hold their ground!"
        ru = "Держать строй!"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("You and your allies within " + ::MSU.Text.colorPositive(this.m.AllyDistanceMax) + " tiles gain the [$ $|Skill+rf_hold_steady_effect] effect for 2 [rounds|Concept.Round]")
        plural = "v"
        en = "You and your allies within <v:val_tag> tiles gain the [$ $|Skill+rf_hold_steady_effect] effect for 2 [rounds|Concept.Round]"
        n1 = "Персонаж и союзники в радиусе <v> клетки получают эффект [Держаться|Skill+rf_hold_steady_effect] на 2 [хода боя|Concept.Round]"
        n2 = "Персонаж и союзники в радиусе <v> клеток получают эффект [Держаться|Skill+rf_hold_steady_effect] на 2 [хода боя|Concept.Round]"
        n5 = "Персонаж и союзники в радиусе <v> клеток получают эффект [Держаться|Skill+rf_hold_steady_effect] на 2 [хода боя|Concept.Round]"
    }
    {
        en = "Will not affect allies who are [fleeing|Concept.Morale], [$ $|Skill+stunned_effect], or [$ $|Skill+sleeping_effect]"
        ru = "Не действует на союзников, которые [бегут|Concept.Morale], [оглушены|Skill+stunned_effect] или [спят|Skill+sleeping_effect]"
    }
    {
        en = "Cannot be used more than once per battle (company-wide)"
        ru = "Нельзя использовать более одного раза за бой (учитывается для всего отряда)"
    }
    {
        // text = ::MSU.Text.colorNegative("Has already been used by the company in this battle")
        mode = "pattern"
        en = "<o:tag>Has already been used by the company in this battle<c:tag>"
        ru = "<o>Уже использовался отрядом в этом сражении<c>"
    }
    // FILE: scripts/skills/actives/rf_hook_shield_skill.nut
    {
        en = "Hook Shield"
        ru = "Отдёрнуть щит"
    }
    {
        en = "An attack specifically aimed at hooking an opponent's shield. Can only be used against targets that carry a shield. If successful, will reduce the efficacy of the target's shield."
        ru = "Особая атака, сбивающая щит противника и снижающая эффективность его защиты. Может быть использована только против целей со щитом."
    }
    {
        en = "Removes [$ $|Skill+shieldwall_effect] from the target. Otherwise applies the [$ $|Skill+rf_hooked_shield_effect] effect"
        ru = "Снимает с цели [Стену щитов|Skill+shieldwall_effect]. В противном случае применяет эффект [Отдёрнут щит|Skill+rf_hooked_shield_effect]"
    }
    {
        en = "Ignores the bonus to [Melee Defense|Concept.MeleeDefense] granted by shields and [$ $|Skill+shieldwall_effect]"
        ru = "Игнорирует бонус к [защите в ближнем бою|Concept.MeleeDefense], предоставляемый щитами и [Стеной щитов|Skill+shieldwall_effect]"
    }
    {
        en = "Cannot be used against a target using [$ $|Skill+shieldwall_effect] adjacent to an ally using [$ $|Skill+shieldwall_effect]"
        ru = "Нельзя использовать против цели, использующей [Стену щитов|Skill+shieldwall_effect], и при этом находящейся рядом с союзником, использующим [Стену щитов|Skill+shieldwall_effect]"
    }
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_user) + " hooks " + ::Const.UI.getColorizedEntityName(targetEntity) + "\'s shield removing their " + shieldWall.m.Name);
        mode = "pattern"
        en = "<who:str_tag> hooks <foe:str_tag>'s shield removing their <n:str>"
        ru = "<who> цепляет щит противника <foe>, снимая эффект '<n:t?>'"
    }
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_user) + " hooks " + ::Const.UI.getColorizedEntityName(targetEntity) + "\'s shield");
        mode = "pattern"
        en = "<who:str_tag> hooks <foe:str_tag>'s shield"
        ru = "<who> цепляет щит противника <foe>"
    }
    {
        en = "Refund Action Points on hit"
        ru = "Возвращает очки действия при попадании"
    }
    // FILE: scripts/skills/actives/rf_line_breaker_onslaught_skill.nut
    {
        en = "Line Breaker (Onslaught)"
        ru = "Прорвать строй (Натиск)"
    }
    // FILE: scripts/skills/actives/rf_line_breaker_skill.nut
    {
        en = "Push through the ranks of your enemies by knocking back a target and taking its place, all in one action."
        ru = "Пробить строй врага, отбросив цель и заняв её место - всё это за одно действие."
    }
    // FILE: scripts/skills/actives/rf_move_under_cover_skill.nut
    {
        en = "Move Under Cover"
        ru = "Движение под прикрытием"
    }
    {
        en = "Use the cover provided by a shield-bearing ally to move 1 tile ignoring [Zone of Control|Concept.ZoneOfControl] and without triggering free attacks."
        ru = "Использовать прикрытие, предоставляемое союзником-щитоносцем, чтобы переместиться на 1 клетку, игнорируя [зоны контроля|Concept.ZoneOfControl] и свободные атаки врага."
    }
    // FILE: scripts/skills/actives/rf_net_pull_skill.nut
    {
        en = "Net Pull"
        ru = "Натяжение сети"
    }
    {
        en = "Use your net to pull a target close and ensnare them."
        ru = "Использовать сеть, чтобы подтянуть цель поближе и поймать её в ловушку."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Has a " + ::MSU.Text.colorPositive("100%") + " chance to [trap in net|Skill+net_effect] and [stagger|Skill+staggered_effect] on a hit")
        mode = "pattern"
        en = "Has a <v:val_tag> chance to [trap in net|Skill+net_effect] and [stagger|Skill+staggered_effect] on a hit"
        ru = "Имеет шанс <v> [поймать в сеть|Skill+net_effect] и [ошеломить|Skill+staggered_effect] при попадании"
    }
    {
        en = "The target will lose the [$ $|Skill+shieldwall_effect], [$ $|Skill+spearwall_effect] and [$ $|Skill+riposte_effect] effects"
        ru = "Цель теряет эффекты [Стена щитов|Skill+shieldwall_effect], [Стена копий|Skill+spearwall_effect] и [Контратака|Skill+riposte_effect]"
    }
    {
        en = "Will expend the currently held net"
        ru = "Расходует имеющуюся в данный момент сеть"
    }
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_user) + " pulls and nets " + ::Const.UI.getColorizedEntityName(_targetTile.getEntity()));
        mode = "pattern"
        en = "<who:str_tag> pulls and nets <who2:str_tag>"
        ru = "<who> набрасывает сеть на <who2> и подтягивает к себе"
    }
    // FILE: scripts/skills/actives/rf_obsidian_gash_skill.nut
    {
        en = "A skillful combination of slash and pierce that cripples your target."
        ru = "Умелое сочетание пореза и укола, калечащее цель."
    }
    {
        en = "Sacrificed"
        ru = "Принесён в жертву"
    }
    // FILE: scripts/skills/actives/rf_obsidian_stab_skill.nut
    {
        en = "A foul stab with malice that causes your target to wither away."
        ru = "Подлый удар, полный злобы, от которого цель начинает увядать."
    }
    // FILE: scripts/skills/actives/rf_onslaught_skill.nut
    {
        en = "Order your men to push through the enemy lines!"
        ru = "Приказать своим людям прорваться сквозь ряды врага!"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("You and your allies within " + ::MSU.Text.colorPositive(this.m.AllyDistanceMax) + " tiles gain the [$ $|Skill+rf_onslaught_effect] effect for 2 [rounds|Concept.Round]")
        plural = "v"
        en = "You and your allies within <v:val_tag> tiles gain the [$ $|Skill+rf_onslaught_effect] effect for 2 [rounds|Concept.Round]"
        n1 = "Персонаж и союзники в радиусе <v> клетки получают эффект [Натиск|Skill+rf_onslaught_effect] на 2 [хода боя|Concept.Round]"
        n2 = "Персонаж и союзники в радиусе <v> клеток получают эффект [Натиск|Skill+rf_onslaught_effect] на 2 [хода боя|Concept.Round]"
        n5 = "Персонаж и союзники в радиусе <v> клеток получают эффект [Натиск|Skill+rf_onslaught_effect] на 2 [хода боя|Concept.Round]"
    }
    // FILE: scripts/skills/actives/rf_passing_step_skill.nut
    {
        en = "Move around your opponents combining skillful footwork with the flow of your weapon's swings."
        ru = "Персонаж двигается вокруг противников, сочетая искусную работу ног с потоком взмахов оружия."
    }
    {
        en = "Move to an adjacent tile ignoring [Zone of Control|Concept.ZoneOfControl]"
        ru = "Перемещается на соседнюю клетку, игнорируя [зону контроля|Concept.ZoneOfControl]"
    }
    {
        // local damageTypeString = this.m.RequiredDamageType == null ? " an attack" : " a " + ::Const.Damage.getDamageTypeName(this.m.RequiredDamageType).tolower() + " attack";
        en = " an attack"
        ru = " атака"
    }
    {  // noqa: unmatched
        // local damageTypeString = this.m.RequiredDamageType == null ? " an attack" : " a " + ::Const.Damage.getDamageTypeName(this.m.RequiredDamageType).tolower() + " attack";
        mode = "pattern"
        en = "<o:tag>Requires a <d:str> attack<c:tag>"
        ru = "<o>Требуется <d:fadj> атака<c>"
    }
    // en = " a <::Const.Damage.getDamageTypeName(this.m.RequiredDamageType).tolower()> attack"
    {  // noqa: unmatched
        // local weaponTypeString = this.m.RequiredWeaponType == null ? "" : format(" from a %s%s", this.m.RequireOffhandFree ? "double-gripped or two-handed" : "", " " + ::Const.Items.getWeaponTypeName(this.m.RequiredWeaponType).tolower());
        mode = "pattern"
        en = "<o:tag>Requires a <d:str> attack from a double-gripped or two-handed <w:str><c:tag>"
        ru = "<o>Требуется <d:fadj> атака <w:fins> в двойном хвате или двуручным<c>"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "<o:tag>Requires an attack from a double-gripped or two-handed <w:str><c:tag>"
        ru = "<o>Требуется атака <w:fins> в двойном хвате или двуручным<c>"
    }
    // en = " from a double-gripped or two-handed <::Const.Items.getWeaponTypeName(this.m.RequiredWeaponType).tolower()>"
    {  // noqa: unmatched
        // local weaponTypeString = this.m.RequiredWeaponType == null ? "" : format(" from a %s%s", this.m.RequireOffhandFree ? "double-gripped or two-handed" : "", " " + ::Const.Items.getWeaponTypeName(this.m.RequiredWeaponType).tolower());
        mode = "pattern"
        en = "<o:tag>Requires a <d:str> attack from a  <w:str><c:tag>"
        ru = "<o>Требуется <d:fadj> атака <w:fins><c>"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "<o:tag>Requires an attack from a  <w:str><c:tag>"
        ru = "<o>Требуется атака <w:fins><c>"
    }
    // en = " from a  <::Const.Items.getWeaponTypeName(this.m.RequiredWeaponType).tolower()>"
    // en = "<::MSU.Text.colorNegative(RequiresdamageTypeStringweaponTypeString)>"
    {
        // text = ::MSU.Text.colorNegative("Can only be used on an empty tile adjacent to an enemy")
        mode = "pattern"
        en = "<o:tag>Can only be used on an empty tile adjacent to an enemy<c:tag>"
        ru = "<o>Можно использовать только на свободную клетку рядом с врагом<c>"
    }
    {
        // text = ::MSU.Text.colorNegative("Can only be used immediately after a successful attack")
        mode = "pattern"
        en = "<o:tag>Can only be used immediately after a successful attack<c:tag>"
        ru = "<o>Можно использовать только сразу после успешной атаки<c>"
    }
    // FILE: scripts/skills/actives/rf_perforate_sword_thrust_skill.nut
    {
        en = "Perforate Thrust"
        ru = "Пронзающий выпад"
    }
    {
        en = "Turned into a pincushion"
        ru = "Превращён в подушечку для булавок"
    }
    // FILE: scripts/skills/actives/rf_pocket_sand_skill.nut
    {
        en = "Throw Pocket Sand"
        ru = "Бросить песок из сумки"
    }
    {
        // text = "Remaining uses: " + ::MSU.Text.colorNegative("0")
        mode = "pattern"
        en = "Remaining uses: <v:val_tag>"
        ru = "Осталось использований: <v>"
    }
    {
        en = "You have one use for each empty [bag slot|Concept.BagSlots] that you start the battle with"
        ru = "Персонаж получает один бросок за каждую пустую [ячейку сумки|Concept.BagSlots] на начало боя"
    }
    // FILE: scripts/skills/actives/rf_pummel_skill.nut
    {
        en = "Pummel"
        ru = "Избиение"
    }
    {
        en = "Use a heavy attack to knock back your target and take their place, all in one action."
        ru = "Использовать мощную атаку, чтобы отбросить свою цель назад и занять её место, и всё это за одно действие."
    }
    {
        en = "Crushed"
        ru = "Сокрушён"
    }
    {
        en = "[Staggers|Skill+staggered_effect] the target on a hit"
        ru = "Накладывает на цель эффект [$ $|Skill+staggered_effect] при попадании"
    }
    // FILE: scripts/skills/actives/rf_sanguine_curse_skill.nut
    {
        en = "Sanguine Curse"
        ru = "Проклятие крови"
    }
    {
        en = "Apply a curse that drains the target of their [Hitpoints|Concept.Hitpoints] and [Stamina|Concept.Fatigue]."
        ru = "Накладывает проклятие, которое лишает цель очков [ОЗ|Concept.Hitpoints] и [выносливости|Concept.Fatigue]"
    }
    {
        en = "The target is inflicted with [$ $|Skill+rf_sanguine_curse_effect]"
        ru = "На цель накладывается [проклятие крови|Skill+rf_sanguine_curse_effect]"
    }
    {
        en = "Only a single [$ $|Skill+rf_sanguine_curse_effect] can be active at any time"
        ru = "Одновременно может быть активным только одно [проклятие крови|Skill+rf_sanguine_curse_effect]"
    }
    // FILE: scripts/skills/actives/rf_schrat_small_root_skill.nut
    {
        en = "Root"
        ru = "Корни"
    }
    {
        en = "Envelop an enemy with your body and limbs to pin them in place."
        ru = "Обхватить противника всем своим телом, руками и ногам, чтобы заставить его остаться на месте."
    }
    {
        en = "Will apply the [$ $|Skill+rooted_effect] effect on the target"
        ru = "Накладывает на цель эффект [Обездвижен|Skill+rooted_effect]"
    }
    {
        en = "You will die upon using this skill"
        ru = "Персонаж умрёт, использовав это умение"
    }
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_user) + " has rooted " + ::Const.UI.getColorizedEntityName(targetEntity));
        mode = "pattern"
        en = "<who:str_tag> has rooted <who2:str_tag>"
        ru = "<who> обездвижил противника <who2>"
    }
    // FILE: scripts/skills/actives/rf_shield_bash_skill.nut
    {
        en = "Shield Bash"
        ru = "Отбрасывание"
    }
    {
        en = "Bash your shield into your opponent to push them off balance and disorient them."
        ru = "Ударить щитом противника, чтобы вывести его из равновесия и ошеломить."
    }
    {
        en = "Will [daze|Skill+dazed_effect] the target on a hit"
        ru = "При попадании [Выбивает дух|Skill+dazed_effect] из цели"
    }
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_user) + " has dazed " + ::Const.UI.getColorizedEntityName(targetEntity));
        mode = "pattern"
        en = "<who:str_tag> has dazed <who2:str_tag>"
        ru = "<who> выбил дух из противника <who2>"
    }
    // FILE: scripts/skills/actives/rf_sling_item_dummy_skill.nut
    {
        en = "Sling Item"
        ru = "Метнуть предмет"
    }
    {
        en = "Propel utility items from your bag, e.g. bombs, pots and flasks, using your sling."
        ru = "С помощью пращи метнуть полезный предмет из сумок, например, бомбу или зелье."
    }
    {
        en = "Has a range equal to the range of your equipped sling"
        ru = "Дальность действия равна дальности выстрела из пращи"
    }
    // FILE: scripts/skills/actives/rf_sprint_skill.nut
    {
        en = "Sprint"
        ru = "Бег"
    }
    {
        en = "Get to your destination as fast as possible!"
        ru = "Доберитесь до нужного места как можно быстрее!"
    }
    {
        en = "Gain the [$ $|Skill+rf_sprint_effect] effect"
        ru = "Персонаж получает эффект [Бег|Skill+rf_sprint_effect]"
    }
    // FILE: scripts/skills/actives/rf_sword_thrust_skill.nut
    {
        en = "Sword Thrust"
        ru = "Прорыв с мечом"
    }
    {
        en = "A well placed thrust attack targeted at the gaps in the target's armor. Hard to hit, but can bypass the target's armor advantage."
        ru = "Хорошо поставленная атака, направленная на бреши в броне противника. Попасть может быть непросто, но уязвимости есть даже в самой тяжёлой броне."
    }
    {
        en = "Impaled"
        ru = "Пронзён"
    }
    // FILE: scripts/skills/actives/rf_swordmaster_active_abstract.nut
    {
        // text = ::MSU.Text.colorNegative("Requires a sword")
        mode = "pattern"
        en = "<o:tag>Requires a sword<c:tag>"
        ru = "<o>Требуется меч<c>"
    }
    // FILE: scripts/skills/actives/rf_swordmaster_charge_skill.nut
    {
        en = "Juggernaut Charge"
        ru = "Неумолимый выпад"
    }
    {
        en = "Unleash the juggernaut! Rush towards your opponents - closing the gap quickly - and perform a devastating attack."
        ru = "Дай волю своему внутреннему чудовищу! Мчитесь на своего противника, быстро сокращая расстояние, и нанесите сокрушительный удар."
    }
    {
        en = "Immediately gain the [$ $|Skill+indomitable_effect] effect"
        ru = "Персонаж немедленно получает эффект [Непоколебимый|Skill+indomitable_effect]"
    }
    {
        // text = "Will move to the targeted tile and attack a random adjacent enemy dealing " + ::MSU.Text.colorPositive((this.m.DamageMultBonus * 100) + "%") + " more damage"
        mode = "pattern"
        en = "Will move to the targeted tile and attack a random adjacent enemy dealing <v:val_tag> more damage"
        ru = "Перемещается на назначенную клетку и атакует рядом с ней случайного врага, нанося ему на <v> больше урона"
    }
    {
        en = "Will [stagger|Skill+staggered_effect] all enemies adjacent to the target tile"
        ru = "[Ошеломляет|Skill+staggered_effect] всех врагов, находящихся рядом с назначенной клеткой"
    }
    {
        // text = ::MSU.Text.colorNegative("Requires a two-handed non-fencing sword")
        mode = "pattern"
        en = "<o:tag>Requires a two-handed non-fencing sword<c:tag>"
        ru = "<o>Требуется двуручный нефехтовальный меч<c>"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorNegative("Not usable when [engaged|Concept.ZoneOfControl] in melee"))
        mode = "pattern"
        en = "<o:tag>Not usable when [engaged|Concept.ZoneOfControl] in melee<c:tag>"
        ru = "<o>Нельзя использовать, если персонаж [вовлечён|Concept.ZoneOfControl] в ближний бой<c>"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorNegative("Cannot be used when rooted"))
        mode = "pattern"
        en = "<o:tag>Cannot be used when rooted<c:tag>"
        ru = "<o>Нельзя использовать, пока персонаж [обездвижен|Skill+rooted_effect]<c>"
    }
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_entity) + " charges and is repelled");
        mode = "pattern"
        en = "<who:str_tag> charges and is repelled"
        ru = "<who> набрасывается, но получает отпор"
    }
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_entity) + " charges and attacks " + ::Const.UI.getColorizedEntityName(victim) + " while staggering adjacent targets");
        mode = "pattern"
        en = "<who:str_tag> charges and attacks <who2:str_tag> while staggering adjacent targets"
        ru = "<who> набрасывается и атакует противника <who2>, ошеломляя рядом стоящие цели"
    }
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_entity) + " charges");
        mode = "pattern"
        en = "<who:str_tag> charges"
        ru = "<who> набрасывается"
    }
    // FILE: scripts/skills/actives/rf_swordmaster_kick_skill.nut
    {
        en = "Kick"
        ru = "Пинок"
    }
    {
        en = "Kick an enemy, knocking them back and putting them off balance!"
        ru = "Пнуть врага, чтобы вывести его из равновесия и отбросить назад!"
    }
    {
        en = "Will [stagger|Skill+staggered_effect] the target"
        ru = "Накладывает на цель эффект [Ошеломлён|Skill+staggered_effect]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Perform a free " + ::Reforged.NestedTooltips.getNestedSkillName(aoo) + " on the target")
        mode = "pattern"
        en = "Perform a free <link:tag> on the target"
        ru = "Выполняет свободную атаку умением <link> по цели"
    }
    {
        en = "If the attack is successful, the target is pushed back a tile and loses the [$ $|Skill+shieldwall_effect], [$ $|Skill+spearwall_effect] and [$ $|Skill+riposte_effect] effects"
        ru = "После успешной атаки цель отбрасывается на одну клетку назад и теряет эффекты [Стена щитов|Skill+shieldwall_effect], [Стена копий|Skill+spearwall_effect] и [Контратака|Skill+riposte_effect]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorNegative("Requires an attack that exerts [zone of control|Concept.ZoneOfControl]"))
        mode = "pattern"
        en = "<o:tag>Requires an attack that exerts [zone of control|Concept.ZoneOfControl]<c:tag>"
        ru = "<o>Требуется атака, создающая [зону контроля|Concept.ZoneOfControl]<c>"
    }
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_user) + " has kicked and staggered " + ::Const.UI.getColorizedEntityName(target));
        mode = "pattern"
        en = "<who:str_tag> has kicked and staggered <who2:str_tag>"
        ru = "<who> пинает и ошеломляет противника <who2>"
    }
    // FILE: scripts/skills/actives/rf_swordmaster_push_through_skill.nut
    {
        en = "Push Through"
        ru = "Прорвать ряды"
    }
    {
        en = "Use your muscle and grappling skills to knock back a target and take their place, all in one action."
        ru = "Использовать силу мышц и навыки борьбы, чтобы одним действием отбросить цель и занять её место."
    }
    {
        en = "If the attack is successful, automatically use [$ $|Skill+line_breaker] for free on the target"
        ru = "Если атака персонажа успешна, он сразу же бесплатно применит умение [Прорвать строй|Skill+line_breaker] на цель"
    }
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_user) + " has pushed through and staggered " + ::Const.UI.getColorizedEntityName(target));
        mode = "pattern"
        en = "<who:str_tag> has pushed through and staggered <who2:str_tag>"
        ru = "<who> отбрасывает и ошеломляет противника <who2>"
    }
    // FILE: scripts/skills/actives/rf_swordmaster_stance_abstract_skill.nut
    {
        // text = "Currently Active: " + (this.m.IsOn ? ::MSU.Text.colorPositive("Yes") : ::MSU.Text.colorNegative("No"))
        mode = "pattern"
        en = "Currently Active: <o:tag>Yes<c:tag>"
        ru = "В настоящее время <o>включена<c>"
    }
    {
        // text = "Currently Active: " + (this.m.IsOn ? ::MSU.Text.colorPositive("Yes") : ::MSU.Text.colorNegative("No"))
        mode = "pattern"
        en = "Currently Active: <o:tag>No<c:tag>"
        ru = "В настоящее время <o>отключена<c>"
    }
    // FILE: scripts/skills/actives/rf_swordmaster_stance_half_swording_skill.nut
    {
        en = "Stance: Half Swording"
        ru = "Стойка: полухват меча"
    }
    {
        en = "Switch to a half-sword grip to allow for precise piercing attacks through your target's armor."
        ru = "Взять меч второй рукой за середину клинка для нанесения точных, колющих, пробивающих доспех ударов."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorNegative("Removes") + " all attack skills from the currently equipped sword and adds the [$ $|Skill+stab] and [$ $|Skill+puncture] skills. The Stab skill deals " + ::MSU.Text.colorNegative("50%") + " reduced damage")
        mode = "pattern"
        en = "<o:tag>Removes<c:tag> all attack skills from the currently equipped sword and adds the [$ $|Skill+stab] and [$ $|Skill+puncture] skills. The Stab skill deals <v:val_tag> reduced damage"
        ru = "<o>Удаляет<c> все атакующие умения снаряжённого меча, добавляя взамен умения [Укол|Skill+stab] и [Прокол|Skill+puncture]. Умение 'Укол' наносит на <v> меньше урона"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Lose " + ::MSU.Text.colorNegative("half") + " of your weapon\'s [Reach|Concept.Reach]")
        mode = "pattern"
        en = "Lose <o:tag>half<c:tag> of your weapon's [Reach|Concept.Reach]"
        ru = "Теряет <o>половину<c> [досягаемости|Concept.Reach] оружия"
    }
    {
        // text = ::MSU.Text.colorNegative("Requires a two-handed sword or a one-handed sword with the offhand free")
        mode = "pattern"
        en = "<o:tag>Requires a two-handed sword or a one-handed sword with the offhand free<c:tag>"
        ru = "<o>Требуется двуручный меч или двуручный хват одноручного меча<c>"
    }
    // FILE: scripts/skills/actives/rf_swordmaster_stance_meisterhau_skill.nut
    {
        en = "Stance: Meisterhau"
        ru = "Стойка: мастерский удар"
    }
    {
        en = "Readying yourself for the master strikes known as the Meisterhäu allows you to strike and defend at the same time."
        ru = "Подготовка к мастерским ударам, известным как 'Майстерхау'. Персонаж сможет одновременно наносить удары и защищаться."
    }
    {
        en = "Triggering [$ $|Skill+perk_rf_en_garde] no longer requires any remaining [Fatigue|Concept.Fatigue]"
        ru = "Срабатывание навыка [На страже|Skill+perk_rf_en_garde] теперь не затрачивает [выносливости|Concept.Fatigue]"
    }
    {
        en = "Gain the [$ $|Skill+rf_swordmaster_kick_skill], [$ $|Skill+rf_swordmaster_tackle_skill] and [$ $|Skill+rf_swordmaster_push_through_skill] skills"
        ru = "Становятся доступны умения [Пинок|Skill+rf_swordmaster_kick_skill], [Перехват|Skill+rf_swordmaster_tackle_skill] и [Прорвать ряды|Skill+rf_swordmaster_push_through_skill]"
    }
    // FILE: scripts/skills/actives/rf_swordmaster_stance_reverse_grip_skill.nut
    {
        en = "Stance: Reverse Grip"
        ru = "Стойка: обратный хват"
    }
    {
        en = "Grab your sword in a reverse grip to use it like a mace."
        ru = "Взять меч обратным хватом, чтобы использовать его как булаву."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorNegative("Removes") + " all skills from the currently equipped sword and " + ::MSU.Text.colorPositive("adds") + " the [$ $|Skill+bash] and [$ $|Skill+knock_out] or the [$ $|Skill+cudgel_skill] and [$ $|Skill+strike_down_skill] skills for one-handed and two-handed swords respectively")
        mode = "pattern"
        en = "<o:tag>Removes<c:tag> all skills from the currently equipped sword and <o2:tag>adds<c2:tag> the [$ $|Skill+bash] and [$ $|Skill+knock_out] or the [$ $|Skill+cudgel_skill] and [$ $|Skill+strike_down_skill] skills for one-handed and two-handed swords respectively"
        ru = "<o>Убирает<c> все умения меча в руках и <o2>добавляет<c2> умения [$ $|Skill+bash] и [$ $|Skill+knock_out] для одноручного меча или [$ $|Skill+cudgel_skill] и [$ $|Skill+strike_down_skill] для двуручного"
    }
    {
        // local skillsString = weapon.isItemType(::Const.Items.ItemType.TwoHanded) ? "[$ $|Skill+cudgel_skill] and [$ $|Skill+strike_down_skill]" : "[$ $|Skill+bash] and [$ $|Skill+knock_out]";
        en = "[$ $|Skill+cudgel_skill] and [$ $|Skill+strike_down_skill]"
        ru = "[Месиво|Skill+cudgel_skill] и [Оглушение|Skill+strike_down_skill]"
    }
    {
        // local skillsString = weapon.isItemType(::Const.Items.ItemType.TwoHanded) ? "[$ $|Skill+cudgel_skill] and [$ $|Skill+strike_down_skill]" : "[$ $|Skill+bash] and [$ $|Skill+knock_out]";
        en = "[$ $|Skill+bash] and [$ $|Skill+knock_out]"
        ru = "[Удар|Skill+bash] и [Оглушение|Skill+knock_out]"
    }
    {  // noqa: unmatched
        // text = ::MSU.Text.colorNegative("Removes") + " all skills from the currently equipped sword and adds the " + ::Reforged.Mod.Tooltips.parseString(skillsString) + " skills"
        mode = "pattern"
        // The links are translated by now, along with "and" between them
        en = "<o:tag>Removes<c:tag> all skills from the currently equipped sword and adds the <a1:tag><a:str><a2:tag> и <b1:tag><b:str><b2:tag> skills"
        ru = "<o>Убирает<c> все умения меча в руках и добавляет умения <a1><a><a2> и <b1><b><b2>"
    }
    // en = "<::MSU.Text.colorNegative(Removes)> all skills from the currently equipped sword and adds the <::Reforged.Mod.Tooltips.parseString(skillsString)> skills"
    {
        en = "Gain the [$ $|Perk+perk_rf_concussive_strikes] perk"
        ru = "Персонаж получает навык [Сотрясающие удары|Perk+perk_rf_concussive_strikes]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Lose " + ::MSU.Text.colorNegative("one-third") + " of your weapon\'s [Reach|Concept.Reach]")
        mode = "pattern"
        en = "Lose <o:tag>one-third<c:tag> of your weapon's [Reach|Concept.Reach]"
        ru = "Персонаж потеряет <o>одну треть<c> [досягаемости|Concept.Reach] оружия"
    }
    // FILE: scripts/skills/actives/rf_swordmaster_tackle_skill.nut
    {
        en = "Tackle"
        ru = "Перехват"
    }
    {
        en = "Tackle an enemy with sheer force and skill, switching places with them."
        ru = "Схватить врага и, с помощью чистой силы и мастерства, поменяться с ним местами."
    }
    {
        en = "If the attack is successful, [$ $|Skill+stunned_effect] and exchange positions with the target"
        ru = "Если атака успешна, то [оглушает|Skill+stunned_effect] цель и меняется с ней местами"
    }
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_user) + " has tackled and stunned " + ::Const.UI.getColorizedEntityName(target));
        mode = "pattern"
        en = "<who:str_tag> has tackled and stunned <who2:str_tag>"
        ru = "<who> хватает и оглушает противника <who2>"
    }
    // FILE: scripts/skills/actives/rf_take_aim_skill.nut
    {
        en = "Take Aim"
        ru = "Под прицелом"
    }
    {
        en = "Put additional effort into getting a better aim to hit targets behind cover with a Crossbow or to reach farther targets with a Handgonne."
        ru = "Сконцентрироваться, чтобы лучше подготовиться для стрельбы. Арбалет станет бить точнее, а ручница дальше."
    }
    {
        en = "Gain the [$ $|Skill+rf_take_aim_effect] effect"
        ru = "Персонаж получает эффект [Под прицелом|Skill+rf_take_aim_effect]"
    }
    {
        // text = ::MSU.Text.colorNegative("Requires a loaded weapon")
        mode = "pattern"
        en = "<o:tag>Requires a loaded weapon<c:tag>"
        ru = "<o>Требуется заряженное оружие<c>"
    }
    // FILE: scripts/skills/actives/rf_throw_grave_chill_bomb_skill.nut
    {
        en = "Throw Gravedust Pot"
        ru = "Бросить горшок могильной пыли"
    }
    {
        en = "Throw a fragile pot filled with nefarious dust towards a target, where it will shatter and release its contents. The dust will affect any target who inhales it - friend and foe alike."
        ru = "Бросить хрупкий горшок с пагубной пылью в цель, где он разобьется и выпустит своё содержимое. Пыль поразит любого, кто её вдохнет - действует и на союзников, и на врагов."
    }
    {
        en = "Inflicts the target with [$ $|Skill+rf_grave_chill_effect]"
        ru = "Накладывает на цель эффект [$ $|Skill+rf_grave_chill_effect]"
    }
    {
        // text = "Has a " + ::MSU.Text.colorDamage("33%") + " chance to hit bystanders at the same or lower height level as well"
        mode = "pattern"
        en = "Has a <v:val_tag> chance to hit bystanders at the same or lower height level as well"
        ru = "Шанс <v> поразить цели, стоящие рядом с атакованной на том же уровне или ниже."
    }
    {
        en = "Does not affect targets who are undead or immune to poison"
        ru = "Не действует на нежить и на существ, имеющих невосприимчивость к яду"
    }
    // FILE: scripts/skills/actives/rf_vampire_bite_skill.nut
    {
        en = "Bite"
        ru = "Укус"
    }
    {
        en = "Use your fangs to bite into and feed on your target."
        ru = "Использовать клыки, дабы вгрызаться и пожирать свою жертву."
    }
    {
        en = "Bitten"
        ru = "Истерзан"
    }
    {
        // text = "Has " + ::MSU.Text.colorizeValue(this.m.ChanceToHitHeadAdd, {AddSign = true, AddPercent = true}) + " chance to hit the head"
        mode = "pattern"
        en = "Has <v:val_tag> chance to hit the head"
        ru = "<v> шанс на попадание в голову"
    }
    // FILE: scripts/skills/actives/rf_wail_skill.nut
    {
        en = "Wail"
        ru = "Вопль"
    }
    {
        en = "Unleash your inner turmoil as an agonizing wail."
        ru = "Высвободить внутреннее смятение в виде мучительного вопля."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(format("Trigger a negative [morale check|Concept.Morale] for all enemies within %i tiles, with a stacking penalty of %s [Resolve|Concept.Bravery] for each tile the target is closer to you", this.getMaxRange(), ::MSU.Text.colorizeValue(this.m.MoraleCheckDifficultyPerTile, {AddSign = true})))
        plural = "n"
        en = "Trigger a negative [morale check|Concept.Morale] for all enemies within <n:int> tiles, with a stacking penalty of <v:val_tag> [Resolve|Concept.Bravery] for each tile the target is closer to you"
        n1 = "Устраивает отрицательную [проверку боевого духа|Concept.Morale] всем врагам в радиусе <n> клетки с <v> к [решимости|Concept.Bravery] за каждую клетку, на которую цель ближе к персонажу"
        n2 = "Устраивает отрицательную [проверку боевого духа|Concept.Morale] всем врагам в радиусе <n> клеток с <v> к [решимости|Concept.Bravery] за каждую клетку, на которую цель ближе к персонажу"
        n5 = "Устраивает отрицательную [проверку боевого духа|Concept.Morale] всем врагам в радиусе <n> клеток с <v> к [решимости|Concept.Bravery] за каждую клетку, на которую цель ближе к персонажу"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(format("Targets who lose [morale|Concept.Morale] due to this are afflicted with [Grieving Malaise|Skill+rf_grieving_malaise_effect]"))
        en = "Targets who lose [morale|Concept.Morale] due to this are afflicted with [Grieving Malaise|Skill+rf_grieving_malaise_effect]"
        ru = "Цели, потерявшие [боевой дух|Concept.Morale] из-за этого, получают эффект [Скорбный недуг|Skill+rf_grieving_malaise_effect]"
    }
    // FILE: scripts/skills/backgrounds/rf_old_swordmaster_background.nut
    {
        en = "Old Swordmaster"
        ru = "Старый мастер меча"
    }
    // FILE: scripts/skills/backgrounds/rf_renowned_swordmaster_background.nut
    {
        en = "Renowned Swordmaster"
        ru = "Знаменитый мастер меча"
    }
    {
        en = "the Legend"
        ru = "Легенда"
    }
    {
        en = "the Master"
        ru = "Учитель"
    }
    // FILE: scripts/skills/effects/return_favor_effect.nut
    {
        en = "Return Favor"
        ru = "Ответный удар"
    }
    {
        en = "This character will return any missed melee attacks from adjacent attackers with a jolting bash."
        ru = "Этот персонаж отвечает сотрясающим ударом на все промахи противников по нему в ближнем бою."
    }
    {
        // text = ::MSU.Text.colorNegative("Requires being unarmed or armed with a melee weapon")
        mode = "pattern"
        en = "<o:tag>Requires being unarmed or armed with a melee weapon<c:tag>"
        ru = "<o>Персонаж должен быть с оружием ближнего боя или безоружен<c>"
    }
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(actor) + " has stunned " + ::Const.UI.getColorizedEntityName(_attacker) + " for one turn");
        mode = "pattern"
        en = "<who:str_tag> has stunned <who2:str_tag> for one turn"
        ru = "<who> оглушает противника <who2> на один ход"
    }
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(actor) + " has dazed " + ::Const.UI.getColorizedEntityName(_attacker) + " for one turn");
        mode = "pattern"
        en = "<who:str_tag> has dazed <who2:str_tag> for one turn"
        ru = "<who> выбил дух из противника <who2> на один ход"
    }
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(actor) + " has staggered " + ::Const.UI.getColorizedEntityName(_attacker) + " for one turn");
        mode = "pattern"
        en = "<who:str_tag> has staggered <who2:str_tag> for one turn"
        ru = "<who> ошеломил противника <who2> на один ход"
    }
    // FILE: scripts/skills/effects/rf_arrow_to_the_knee_debuff_effect.nut
    {
        en = "Took an Arrow to the Knee"
        ru = "Стрела в колене"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorNegative(this.m.MovementAPCostAdditional) + " additional [Action Points|Concept.ActionPoints] per tile moved")
        mode = "pattern"
        en = "<v:val_tag> additional [Action Points|Concept.ActionPoints] per tile moved"
        ru = "<v> дополнительных [ОД|Concept.ActionPoints] за каждую пройденную клетку"
    }
    // FILE: scripts/skills/effects/rf_banshee_potion_effect.nut
    {
        en = "Serene Mind"
        ru = "Безмятежный разум"
    }
    {
        en = "This character's humors are exceptionally stable allowing the mind to reflexively resist fear or grief while being highly attuned to positive emotions. Occasionally, they are observed tilting their head in a vacant trance captivated by a faint ringing in their skull."
        ru = "Гуморальная система этого персонажа исключительно стабильна, что позволяет разуму рефлекторно сопротивляться страху или горю, оставаясь при этом очень восприимчивым к положительным эмоциям. Иногда замечают, как он наклоняет голову в пустом трансе, очарованный слабым звоном в черепе."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorizeValue(this.m.RerollMoraleChance, {AddSign = true, AddPercent = true}) + " chance to reroll failed [morale checks|Concept.Morale]")
        mode = "pattern"
        en = "<v:val_tag> chance to reroll failed [morale checks|Concept.Morale]"
        ru = "<v> шанс перебросить проваленные [проверки боевого духа|Concept.Morale]"
    }
    {
        en = "Counters all effects that prevent reaching Confident [morale|Concept.Morale]"
        ru = "Отменяет все эффекты, препятствующие достижению [решительного|Concept.Morale] боевого духа"
    }
    {
        en = "Removes [$ $|Skill+dastard_trait] and [$ $|Skill+insecure_trait]"
        ru = "Удаляет черты [$ $|Skill+dastard_trait] и [$ $|Skill+insecure_trait]"
    }
    // FILE: scripts/skills/effects/rf_barrow_chant_debuff_effect.nut
    {
        en = "Affected by Barrow Chant"
        ru = "Под воздействием курганного пения"
    }
    {
        en = "This character's ears are ringing with a chant full of dread."
        ru = "В ушах этого персонажа звенит песнопение, вызывая ужас."
    }
    {
        en = "Cannot be [Confident|Concept.Morale]"
        ru = "Не может иметь решительный [боевой дух|Concept.Morale]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Deal " + ::MSU.Text.colorizeMultWithText(1.0 + this.m.DamageMultPerMoraleStateAdd) + " damage per [morale|Concept.Morale] state below Confident")
        mode = "pattern"
        en = "Deal <v:val_tag> <w:word> damage per [morale|Concept.Morale] state below Confident"
        ru = "Наносит на <v> <w:t?> урона за каждое состояние [боевого духа|Concept.Morale] ниже решительного"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Deal " + ::MSU.Text.colorizeMultWithText(damageMult) + " damage")
        mode = "pattern"
        en = "Deal <v:val_tag> <w:word> damage"
        ru = "Наносит на <v> <w:t?> урона"
    }
    // FILE: scripts/skills/effects/rf_barrow_chant_effect.nut
    {
        en = "Barrow Chant"
        ru = "Курганное пение"
    }
    {
        en = "A low dreadful chant that appeases the dead but drags at the spirit of the living, choking off any surge of confidence."
        ru = "Низкое, ужасное пение, которое ублажает мёртвых, но тяготит дух живых, терзая их уверенность."
    }
    {
        en = "Enemies on the battlefield cannot be [Confident|Concept.Morale]"
        ru = "Враги на поле боя не могут иметь [решительный|Concept.Morale] боевой дух"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Affected enemies deal " + ::MSU.Text.colorizeMultWithText(1.0 + debuff.m.DamageMultPerMoraleStateAdd) + " damage for each morale state below [Confident|Concept.Morale]")
        mode = "pattern"
        en = "Affected enemies deal <v:val_tag> <w:word> damage for each morale state below [Confident|Concept.Morale]"
        ru = "Услышавшие пение враги наносят на <v> <w:t?> урона за каждое состояние боевого духа ниже [решительного|Concept.Morale]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Upon your death each allied Barrowkin has an individual " + ::MSU.Text.colorizeValue(this.m.RestlessnessChance, {AddPercent = true}) + " chance to become [$ $|Skill+rf_draugr_restless_effect]")
        mode = "pattern"
        en = "Upon your death each allied Barrowkin has an individual <v:val_tag> chance to become [$ $|Skill+rf_draugr_restless_effect]"
        ru = "После смерти персонажа каждый союзный курганник имеет индивидуальный <v> шанс получить эффект [$ $|Skill+rf_draugr_restless_effect]"
    }
    // FILE: scripts/skills/effects/rf_bearded_blade_effect.nut
    {
        en = "This character is prepared to use the axe's bearded blade to disarm an opponent."
        ru = "Этот персонаж готов использовать бородовидное лезвие топора, чтобы обезоружить противника."
    }
    {
        en = "The next attack has a chance equal to the hit chance to [disarm|Skill+disarmed_effect] the opponent"
        ru = "Следующая атака имеет шанс [обезоружить|Skill+disarmed_effect] противника, равный шансу попадания"
    }
    {
        en = "Until your next [turn|Concept.Turn], every attack missed against you has a chance to [disarm|Skill+disarmed_effect] the attacker equal to the miss chance"
        ru = "До следующего [хода|Concept.Turn] персонажа, каждый промах по нему может [обезоружить|Skill+disarmed_effect] атакующего. Шанс этого равен шансу промахнуться по персонажу"
    }
    {
        en = "Will expire upon attacking or successfully [disarming|Skill+disarmed_effect] an opponent, or swapping your weapon"
        ru = "Действие эффекта заканчивается после успешного [обезоруживания|Skill+disarmed_effect] противника, а также если персонаж атакует или меняет оружие"
    }
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(this.getContainer().getActor()) + " has disarmed " + ::Const.UI.getColorizedEntityName(_entity) + " for " + effect.m.TurnsLeft + " turn(s)");
        plural = "n"
        en = "<who:str_tag> has disarmed <foe:str_tag> for <n:int> turn(s)"
        n1 = "<who> обезоруживает противника <foe> на <n> ход"
        n2 = "<who> обезоруживает противника <foe> на <n> хода"
        n5 = "<who> обезоруживает противника <foe> на <n> ходов"
    }
    // FILE: scripts/skills/effects/rf_beckoned_effect.nut
    {
        // return ::Reforged.Mod.Tooltips.parseString("This character has been beckoned. He no longer has any control over his actions and will slowly move towards his caller. Wears off in " + ::MSU.Text.colorNegative(this.m.TurnsLeft) + " turn(s) or until he reaches his caller.\n\nThe higher a character\'s [Resolve|Concept.Bravery], the higher the chance to resist being beckoned.");
        plural = "n"
        en = "This character has been beckoned. He no longer has any control over his actions and will slowly move towards his caller. Wears off in <n:int_tag> turn(s) or until he reaches his caller.\n\nThe higher a character's [Resolve|Concept.Bravery], the higher the chance to resist being beckoned."
        n1 = "Этот персонаж услышал зов. Он больше не управляет собой и медленно идёт к позвавшему. Пройдёт через <n> ход или когда он дойдёт до позвавшего.\n\nЧем выше [решимость|Concept.Bravery] персонажа, тем выше шанс не поддаться зову."
        n2 = "Этот персонаж услышал зов. Он больше не управляет собой и медленно идёт к позвавшему. Пройдёт через <n> хода или когда он дойдёт до позвавшего.\n\nЧем выше [решимость|Concept.Bravery] персонажа, тем выше шанс не поддаться зову."
        n5 = "Этот персонаж услышал зов. Он больше не управляет собой и медленно идёт к позвавшему. Пройдёт через <n> ходов или когда он дойдёт до позвавшего.\n\nЧем выше [решимость|Concept.Bravery] персонажа, тем выше шанс не поддаться зову."
    }
    {
        en = "This character is uncontrollable and moves towards his caller, on reaching his destination he will be charmed"
        ru = "Этот персонаж не управляет собой и движется к позвавшему, а дойдя до него, будет очарован"
    }
    {
        en = "Ignores [zone of control|Concept.ZoneOfControl] and moves through enemies"
        ru = "Не замечает [зон контроля|Concept.ZoneOfControl] и проходит сквозь врагов"
    }
    // en = "<actor.getName()> temporarily changed to faction <beckonedFactionID> from faction <this.m.OriginalFaction>"
    // FILE: scripts/skills/effects/rf_between_the_eyes_effect.nut
    {
        en = "This character is prepared to land his next attack right between the target's eyes."
        ru = "Этот персонаж готов нанести свой следующий удар прямо меж глаз цели."
    }
    // en = "chance equal to <::MSU.Text.colorizePct(this.m.MeleeSkillToHeadshotChancePct)> of [Melee Skill|Concept.MeleeSkill]"
    // en = "<::MSU.Text.colorizeValue(this.getHeadshotChanceAdd(), {AddSign=true, AddPercent=true})> chance"
    // en = "The next melee attack has a <chanceStr> to hit the head and deals <::MSU.Text.colorizeMultWithText(this.m.HeadshotDamageMult)> damage on a such a hit"
    {
        en = "Will expire upon [waiting|Concept.Wait] or ending your [turn|Concept.Turn]"
        ru = "Эффект пропадёт после использования [ожидания|Concept.Wait] или окончания [хода|Concept.Turn]"
    }
    // FILE: scripts/skills/effects/rf_bone_platings_effect.nut
    {
        en = "Bone Plating"
        ru = "Костяные пластины"
    }
    {
        en = "Completely absorbs the next hit to the body which doesn't ignore armor"
        ru = "Полностью поглощает следующий удар по телу, который не игнорирует броню."
    }
    {
        // ::Tactical.EventLog.logEx("All damage was absorbed (" + this.getName() + ")");
        mode = "pattern"
        en = "All damage was absorbed (<n:str>)"
        ru = "Весь урон поглощён (<n:t?>)"
    }
    // FILE: scripts/skills/effects/rf_centurion_command_effect.nut
    {
        en = "Centurion Command"
        ru = "Под командованием центуриона"
    }
    {
        en = "This character is in the presence of a Centurion."
        ru = "Этот персонаж находится в присутствии центуриона."
    }
    // FILE: scripts/skills/effects/rf_cheap_trick_effect.nut
    {
        en = "Perform a quick and deceptive move to catch opponents off-guard, allowing for a higher chance of landing a hit but at the cost of power."
        ru = "Быстрое обманное движение, позволяющее застать противника врасплох и нанести ему точный, но не слишком сильный удар."
    }
    {
        // text = ::MSU.Text.colorizeValue(this.m.HitChanceModifier, {AddSign = true, AddPercent = true}) + " chance to hit with your next attack"
        mode = "pattern"
        en = "<v:val_tag> chance to hit with your next attack"
        ru = "<v> к шансу на попадание следующей атакой"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("The attack deals " + ::MSU.Text.colorizeMult(this.m.DamageRegularMult ) + " less damage")
        mode = "pattern"
        en = "The attack deals <v:val_tag> less damage"
        ru = "Атака наносит на <v> меньше урона"
    }
    {
        en = "Will expire upon using [Wait|Concept.Wait] or ending the [turn|Concept.Turn]"
        ru = "Действие эффекта заканчивается после [ожидания|Concept.Wait] или завершения [хода|Concept.Turn]"
    }
    // FILE: scripts/skills/effects/rf_commanded_effect.nut
    {
        en = "Commanded by an ally"
        ru = "Под командованием союзника"
    }
    // FILE: scripts/skills/effects/rf_covered_by_ally_effect.nut
    {
        en = "Covered by Ally"
        ru = "Прикрыт союзником"
    }
    {
        en = "This character has received temporary cover from a shield-wielding ally, gaining protection from attacks of opportunity."
        ru = "Этот персонаж получил временное укрытие от союзника со щитом, получая защиту от возможных атак."
    }
    // FILE: scripts/skills/effects/rf_covering_ally_effect.nut
    {
        en = "Covering an Ally"
        ru = "Прикрыл союзника"
    }
    {
        en = "This character is using the shield to help an ally move ignoring [Zone of Control|Concept.ZoneOfControl]. This takes up significant effort, resulting in reduced combat effectiveness."
        ru = "Этот персонаж использует щит, чтобы помочь союзнику перемещаться игнорируя [зону контроля|Concept.ZoneOfControl]. Это отнимает значительные силы и снижает боевую эффективность."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorizeValue(this.m.SelfSkillMalus, {AddSign = true}) + " [Ranged Skill|Concept.RangeSkill]")
        mode = "pattern"
        en = "<v:val_tag> [Ranged Skill|Concept.RangeSkill]"
        ru = "<v> к [навыку дальнего боя|Concept.RangeSkill]"
    }
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(this.getContainer().getActor()) + " is no longer providing cover to " + ::Const.UI.getColorizedEntityName(this.m.Ally));
        mode = "pattern"
        en = "<who:str_tag> is no longer providing cover to <who2:str_tag>"
        ru = "<who> больше не обеспечивает прикрытие для союзника <who2>"
    }
    // FILE: scripts/skills/effects/rf_decanus_command_effect.nut
    {
        en = "Decanus Command"
        ru = "Под командованием декана"
    }
    {
        en = "This character is in the presence of a Decanus."
        ru = "Этот персонаж находится в присутствии декана."
    }
    {
        en = "Can use [$ $|Skill+shieldwall] for no [Action Points|Concept.ActionPoints]"
        ru = "Может использовать [Стену щитов|Skill+shieldwall] без затрат [ОД|Concept.ActionPoints]"
    }
    // FILE: scripts/skills/effects/rf_deep_impact_effect.nut
    {
        en = "This character has received a very heavy blow, significantly reducing combat effectiveness."
        ru = "Этот персонаж получил очень тяжёлый удар, значительно снижающий его боевую эффективность."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Damage dealt, [Melee Skill|Concept.MeleeSkill], [Melee Defense|Concept.MeleeDefense], [Ranged Skill|Concept.RangeSkill] and [Ranged Defense|Concept.RangeDefense] are reduced by a percentage equal to the ratio of the [Hitpoints|Concept.Hitpoints] damage received to current [Hitpoints,|Concept.Hitpoints] up to a maximum of " + ::MSU.Text.colorizeMult(this.m.MultMin))
        mode = "pattern"
        en = "Damage dealt, [Melee Skill|Concept.MeleeSkill], [Melee Defense|Concept.MeleeDefense], [Ranged Skill|Concept.RangeSkill] and [Ranged Defense|Concept.RangeDefense] are reduced by a percentage equal to the ratio of the [Hitpoints|Concept.Hitpoints] damage received to current [Hitpoints,|Concept.Hitpoints] up to a maximum of <v:val_tag>"
        ru = "Наносимый урон, [навык ближнего боя|Concept.MeleeSkill], [защита в ближнем бою|Concept.MeleeDefense], [навык дальнего боя|Concept.RangeSkill] и [защита в дальнем бою|Concept.RangeDefense] уменьшаются на процент, равный отношению полученного урона [ОЗ|Concept.Hitpoints] к текущим [ОЗ|Concept.Hitpoints], вплоть до максимума в <v>"
    }
    {
        // text = ::MSU.Text.colorizeMultWithText(this.m.DamageTotalMult) + " damage dealt"
        mode = "pattern"
        en = "<v:val_tag> <w:word> damage dealt"
        ru = "Наносит на <v> <w:t?> урона"
    }
    // FILE: scripts/skills/effects/rf_dented_armor_effect.nut
    {
        en = "Dented Armor"
        ru = "Помятая броня"
    }
    {
        en = "This character's armor has been dented severely, restricting mobility."
        ru = "Броня этого персонажа сильно помята, его подвижность ограничена."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorizeMult(this.m.MeleeSkillMult) + " less [Melee Skill|Concept.MeleeSkill]")
        mode = "pattern"
        en = "<v:val_tag> less [Melee Skill|Concept.MeleeSkill]"
        ru = "-<v> к [навыку ближнего боя|Concept.MeleeSkill]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorizeMult(this.m.RangedSkillMult) + " less [Ranged Skill|Concept.RangeSkill]")
        mode = "pattern"
        en = "<v:val_tag> less [Ranged Skill|Concept.RangeSkill]"
        ru = "-<v> к [навыку дальнего боя|Concept.RangeSkill]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorizeMult(this.m.DamageTotalMult) + " less damage dealt")
        mode = "pattern"
        en = "<v:val_tag> less damage dealt"
        ru = "-<v> к наносимому урону"
    }
    // FILE: scripts/skills/effects/rf_dismantled_effect.nut
    {
        en = "Dismantled Armor"
        ru = "Сломанная броня"
    }
    {
        en = "This character's armor is falling apart, causing increased damage to go through armor for the remainder of the combat."
        ru = "Броня этого персонажа разваливается, и до конца боя сквозь неё проходит больше урона."
    }
    // en = "<this.m.Name> (x<this.m.BodyHitCount + this.m.HeadHitCount>)"
    {
        // text = ::MSU.Text.colorNegative((this.m.HeadHitCount * this.m.DamageIncrease) + "%") + " more damage received through Head Armor"
        mode = "pattern"
        en = "<v:val_tag> more damage received through Head Armor"
        ru = "+<v> к получаемому урону сквозь шлем"
    }
    {
        // text = ::MSU.Text.colorNegative((this.m.BodyHitCount * this.m.DamageIncrease) + "%") + " more damage received through Body Armor"
        mode = "pattern"
        en = "<v:val_tag> more damage received through Body Armor"
        ru = "+<v> к получаемому урону сквозь доспех"
    }
    // FILE: scripts/skills/effects/rf_dodge_potion_effect.nut
    {
        en = "Thanks to a draught prepared with the essence of spirits, this character finds it easier to quickly move out of the way of incoming strikes."
        ru = "Благодаря зелью, приготовленному из эссенции духов, этому персонажу легче уклоняться от входящих ударов."
    }
    {
        en = "Will be gone after 1 more battle"
        ru = "Эффект будет действовать на протяжении одной битвы"
    }
    // FILE: scripts/skills/effects/rf_draugr_restless_effect.nut
    {
        en = "Restless"
        ru = "Неугомонность"
    }
    {
        en = "This Barrowkin has become restless, moving faster and striking with relentless fury."
        ru = "Этот курганник стал неугомонным, двигаясь быстрее и нанося удары с неистовой яростью."
    }
    {
        en = "Gain [$ $|Perk+perk_overwhelm]"
        ru = "Получает навык [$ $|Perk+perk_overwhelm]"
    }
    // FILE: scripts/skills/effects/rf_encumbrance_effect.nut
    {
        en = "Encumbrance"
        ru = "Отягощение"
    }
    {
        en = "This character's armor's weight is too much. Encumbrance has 4 levels and it increases when the total remaining Fatigue after gear is less than 50, 40, 30, 20. Only applies when the total penalty to Fatigue from head and body armor is at least -20."
        ru = "Броня этого персонажа слишком тяжела. У перегрузки 4 уровня, она растёт, когда выносливости с учётом снаряжения остаётся меньше 50, 40, 30 и 20. Действует, только если шлем и доспех вместе отнимают не меньше 20 выносливости."
    }
    {
        // text = "Current " + this.m.Name + " Level: " + ::MSU.Text.colorNegative(level)
        mode = "pattern"
        en = "Current <n:str> Level: <v:val_tag>"
        ru = "Текущий уровень эффекта '<n:t?>': <v>"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorNegative("+" + fatigueBuildUp) + " [Fatigue|Concept.Fatigue] at the start of every [turn|Concept.Turn]")
        mode = "pattern"
        en = "<v:val_tag> [Fatigue|Concept.Fatigue] at the start of every [turn|Concept.Turn]"
        ru = "<v> к [усталости|Concept.Fatigue] в начале каждого [хода|Concept.Turn]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorNegative("+" + travelCost) + " [Fatigue|Concept.Fatigue] built per tile traveled")
        mode = "pattern"
        en = "<v:val_tag> [Fatigue|Concept.Fatigue] built per tile traveled"
        ru = "<v> к затратам [выносливости|Concept.Fatigue] за каждую пройденную клетку"
    }
    // FILE: scripts/skills/effects/rf_ethereal_shroud_effect.nut
    {
        en = "Ethereal Shroud"
        ru = "Эфирный саван"
    }
    {
        en = "A shroud of ethereal mist surrounds this character."
        ru = "Эфирный туман окутывает этого персонажа."
    }
    {
        en = "Melee attackers who inflict [Hitpoint|Concept.Hitpoints] damage to you are afflicted with [$ $|Skill+rf_numbness_effect]"
        ru = "Атакующие в ближнем бою, наносящие персонажу урон по [ОЗ|Concept.Hitpoints], получают эффект [$ $|Skill+rf_numbness_effect]"
    }
    // FILE: scripts/skills/effects/rf_faction_banner_effect.nut
    {
        en = "For the realm!"
        ru = "За королевство!"
    }
    {
        en = "With their noble house's glorious battle standard nearby, this character feels compelled to push onward and spit danger in the face."
        ru = "Персонаж горд тем, что сражается под славным знаменем своего благородного дома. Он готов идти вперёд и отдать свою жизнь, если потребуется."
    }
    {
        en = "Receive no [morale check|Concept.Morale] from dying allies as long as a faction member carries your banner and your faction outnumbers your enemies"
        ru = "На [боевой дух|Concept.Morale] персонажа не будут влиять умирающие союзники, пока поднято знамя благородного дома, а его воины превосходят численностью своих врагов"
    }
    // FILE: scripts/skills/effects/rf_falcon_released_effect.nut
    {
        en = "Falcon Released"
        ru = "Сокол выпущен"
    }
    {
        en = "This character has gained a heightened understanding of the battlefield thanks to a friendly falcon."
        ru = "Этот персонаж получил повышенное понимание поля боя благодаря дружественному соколу."
    }
    // FILE: scripts/skills/effects/rf_follow_up_effect.nut
    {
        // text = "Currently " + ::MSU.Text.colorNegative(this.getCurrentMalus() + "%") + " less damage inflicted"
        mode = "pattern"
        en = "Currently <v:val_tag> less damage inflicted"
        ru = "Сейчас наносит на <v> меньше урона"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorNegative("Cannot follow up when [engaged|Concept.ZoneOfControl] in melee"))
        mode = "pattern"
        en = "<o:tag>Cannot follow up when [engaged|Concept.ZoneOfControl] in melee<c:tag>"
        ru = "<o>Нельзя помочь союзнику, если он [вовлечён|Concept.ZoneOfControl] в ближний бой<c>"
    }
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(user) + " is Following Up");
        mode = "pattern"
        en = "<who:str_tag> is Following Up"
        ru = "<who> на подхвате, следит за противником"
    }
    // en = "[<user.getName()>] is Following Up with skill [<attack.getName()>] on target [<_targetEntity.getName()>]"
    // FILE: scripts/skills/effects/rf_from_all_sides_effect.nut
    {
        en = "This character is receiving attacks which seem to be coming from all sides - very confusing!"
        ru = "Этот персонаж подвергается атакам, которые, кажется, сыпятся со всех сторон - он сбит с толку!"
    }
    // FILE: scripts/skills/effects/rf_frostbound_effect.nut
    {
        en = "Frostbound"
        ru = "Скован морозом"
    }
    {
        en = "A deathly cold emanates from this character, sapping the living warmth from those who draw breath nearby."
        ru = "Смертельный холод исходит от этого персонажа, высасывая живое тепло из тех, кто дышит рядом."
    }
    {
        en = "Frozen to death"
        ru = "Заморожен насмерть"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Characters ending their [turn|Concept.Turn] adjacent to you lose " + ::MSU.Text.colorizePct(this.m.HitpointsTransferPct, {InvertColor = true}) + " of their maximum [Hitpoints|Concept.Hitpoints] and you heal for double the amount")
        mode = "pattern"
        en = "Characters ending their [turn|Concept.Turn] adjacent to you lose <v:val_tag> of their maximum [Hitpoints|Concept.Hitpoints] and you heal for double the amount"
        ru = "Стоящие рядом персонажи, заканчивая свой [ход|Concept.Turn], теряют <v> от максимального значения [ОЗ|Concept.Hitpoints], а персонаж исцеляется на удвоенную сумму этого значения"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Characters starting their [turn|Concept.Turn] adjacent to you build " + ::MSU.Text.colorizeValue(this.m.FatigueAtTurnStart, {InvertColor = true}) + " [Fatigue|Concept.Fatigue]")
        mode = "pattern"
        en = "Characters starting their [turn|Concept.Turn] adjacent to you build <v:val_tag> [Fatigue|Concept.Fatigue]"
        ru = "Стоящие рядом персонажи, начиная свой [ход|Concept.Turn], теряют <v> [выносливости|Concept.Fatigue]"
    }
    {
        // ::Tactical.EventLog.logEx(::Const.UI.getColorizedEntityName(actor) + " heals for " + healthAdded + " points");
        mode = "pattern"
        en = "<who:str_tag> heals for <n:int> points"
        ru = "<who> восстанавливает <n> ОЗ"
    }
    // FILE: scripts/skills/effects/rf_grave_chill_effect.nut
    {
        en = "Grave Chill"
        ru = "Могильный холод"
    }
    {
        en = "This character feels a chill running up their spine, making it very hard to take any physical action."
        ru = "Этого персонажа терзает холод, приходится тратить много сил, дабы пошевелить окоченевшими конечностями."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorizeValue(moveAP, {AddSign = true, InvertColor = true}) + " [Action Points|Concept.ActionPoints] per tile moved")
        mode = "pattern"
        en = "<v:val_tag> [Action Points|Concept.ActionPoints] per tile moved"
        ru = "<v> к [ОД|Concept.ActionPoints] за каждую пройденную клетку"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("This effect reduces in intensity with each passing [turn|Concept.Turn]. [Turns|Concept.Turn] remaining: " + this.m.TurnsLeft)
        mode = "pattern"
        en = "This effect reduces in intensity with each passing [turn|Concept.Turn]. [Turns|Concept.Turn] remaining: <n:int>"
        ru = "Эффект слабеет с каждым [ходом|Concept.Turn]. Осталось [ходов|Concept.Turn]: <n>"
    }
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(actor) + " resists being chilled thanks to his unnatural physiology");
        mode = "pattern"
        en = "<who:str_tag> resists being chilled thanks to his unnatural physiology"
        ru = "<who> сопротивляется охлаждению благодаря своей неестественной физиологии"
    }
    // FILE: scripts/skills/effects/rf_grieving_malaise_effect.nut
    {
        en = "Grieving Malaise"
        ru = "Скорбный недуг"
    }
    {
        en = "This character has been afflicted with feelings of deep-rooted agonizing grief."
        ru = "Этот персонаж поражен чувством глубокой, укоренившейся, мучительной скорби."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Build " + ::MSU.Text.colorizeMultWithText(fatigueEffectMult, {InvertColor = true}) + " [Fatigue|Concept.Fatigue]")
        mode = "pattern"
        en = "Build <v:val_tag> <w:word> [Fatigue|Concept.Fatigue]"
        ru = "Получает на <v> <w:t?> [усталости|Concept.Fatigue]"
    }
    {
        en = "Has a chance to be removed at the start of every [turn|Concept.Turn] upon a successful [morale check|Concept.Morale]"
        ru = "Эффект может быть снят в начале каждого [хода|Concept.Turn] при успешной [проверке боевого духа|Concept.Morale]"
    }
    // FILE: scripts/skills/effects/rf_hold_steady_effect.nut
    {
        en = "Holding Steady"
        ru = "Держится"
    }
    {
        en = "This character is holding his ground against the enemy's onslaught."
        ru = "Этот персонаж удерживает позицию под натиском врага."
    }
    {
        en = "Immune to being [$ $|Skill+stunned_effect], Knocked Back or Grabbed"
        ru = "Невосприимчив к [оглушению|Skill+stunned_effect], [отбрасыванию|Skill+knock_back] и захвату"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Will expire in " + this.m.RoundsLeft + " [round(s)|Concept.Round]")
        plural = "n"
        en = "Will expire in <n:int> [round(s)|Concept.Round]"
        n1 = "Пропадёт через <n> [раунд|Concept.Round]"
        n2 = "Пропадёт через <n> [раунда|Concept.Round]"
        n5 = "Пропадёт через <n> [раундов|Concept.Round]"
    }
    // FILE: scripts/skills/effects/rf_hooked_shield_effect.nut
    {
        en = "Hooked Shield"
        ru = "Отдёрнут щит"
    }
    {
        en = "This character's shield has been hooked and pulled away, making it difficult to use the shield properly."
        ru = "Щит этого персонажа был зацеплен и оттянут, его защита снижена."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Reduces the [Melee Defense|Concept.MeleeDefense] and [Ranged Defense|Concept.RangeDefense] granted by shields by " + ::MSU.Text.colorNegative("75%"))
        mode = "pattern"
        en = "Reduces the [Melee Defense|Concept.MeleeDefense] and [Ranged Defense|Concept.RangeDefense] granted by shields by <v:val_tag>"
        ru = "Снижает защиту в [ближнем|Concept.MeleeDefense] и [дальнем|Concept.RangeDefense] бою от щита на <v>"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorizeValue(-::Math.floor(shield.getMeleeDefenseBonus() * 0.75), {AddSign = true}) + " [Melee Defense|Concept.MeleeDefense] from equipped shield")
        mode = "pattern"
        en = "<v:val_tag> [Melee Defense|Concept.MeleeDefense] from equipped shield"
        ru = "<v> к [защите в ближнем бою|Concept.MeleeDefense] от экипированного щита"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorizeValue(-::Math.floor(shield.getRangedDefenseBonus() * 0.75), {AddSign = true}) + " [Ranged Defense|Concept.RangeDefense] from equipped shield")
        mode = "pattern"
        en = "<v:val_tag> [Ranged Defense|Concept.RangeDefense] from equipped shield"
        ru = "<v> к [защите в дальнем бою|Concept.RangeDefense] от экипированного щита"
    }
    {
        en = "Removes [$ $|Skill+riposte_effect] and disables [$ $|Perk+perk_rf_rebuke]"
        ru = "Снимает эффекты [Контратака|Skill+riposte_effect] и отключает навык [Отпор|Perk+perk_rf_rebuke]"
    }
    {
        en = "Will expire upon using any skill or starting a new [turn|Concept.Turn]"
        ru = "Действие эффекта заканчивается после использования любого умения или в начале нового [хода|Concept.Turn]"
    }
    {  // noqa: unmatched
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorNegative(format("Disabled due to %s", ::Reforged.NestedTooltips.getNestedSkillName(this, "entityId:" + this.getContainer().getActor().getID()))))
        mode = "pattern"
        en = "<o:tag>Disabled due to <skill:tag><c:tag>"
        ru = "<o>Отключено эффектом <skill><c>"
    }
    // en = "<::MSU.Text.colorNegative(Disabled due to ::Reforged.NestedTooltips.getNestedSkillName(this, entityId: + this.getContainer().getActor().getID()))>"
    // FILE: scripts/skills/effects/rf_inspired_by_champion_effect.nut
    {
        en = "Inspired by nearby Champion"
        ru = "Вдохновлён стоящим рядом чемпионом"
    }
    {
        en = "This character feels braver in the presence of a glorious champion."
        ru = "Этот персонаж чувствует себя смелее в присутствии прославленного чемпиона."
    }
    // FILE: scripts/skills/effects/rf_legatus_command_effect.nut
    {
        en = "Legatus Command"
        ru = "Под командованием легата"
    }
    {
        en = "This character is in the presence of a Legatus."
        ru = "Этот персонаж находится в присутствии легата."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorizeMult(this.m.DamageMult) + " more [Damage|Concept.Hitpoints] dealt")
        mode = "pattern"
        en = "<v:val_tag> more [Damage|Concept.Hitpoints] dealt"
        ru = "+<v> к наносимому [урону|Concept.Hitpoints]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorizeMult(this.m.DamageReceivedMult) + " less [Damage|Concept.Hitpoints] received")
        mode = "pattern"
        en = "<v:val_tag> less [Damage|Concept.Hitpoints] received"
        ru = "-<v> к получаемому [урону|Concept.Hitpoints]"
    }
    // FILE: scripts/skills/effects/rf_mentors_presence_effect.nut
    {
        en = "Mentor's Presence"
        ru = "Присутствие наставника"
    }
    {
        en = "This character is in the presence of his mentor."
        ru = "Этот персонаж находится в присутствии своего наставника."
    }
    {
        en = "At the start of every [turn|Concept.Turn] become [Confident|Concept.Morale]"
        ru = "В начале каждого [хода|Concept.Turn] [боевой дух|Concept.Morale] становится решительным"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Will lose " + ::MSU.Text.colorizeValue(this.m.MoraleStateOnMentorDeathAdd) + " levels of [morale|Concept.Morale] upon the mentor\'s death")
        plural = "v"
        en = "Will lose <v:val_tag> levels of [morale|Concept.Morale] upon the mentor's death"
        n1 = "После смерти наставника теряет <v> уровень [боевого духа|Concept.Morale]"
        n2 = "После смерти наставника теряет <v> уровня [боевого духа|Concept.Morale]"
        n5 = "После смерти наставника теряет <v> уровней [боевого духа|Concept.Morale]"
    }
    {
        // actor.setName(mentor.getContainer().getActor().getName() + "\'s Squire");
        mode = "pattern"
        en = "<n:str>'s Squire"
        ru = "Оруженосец персонажа <n>"
    }
    // FILE: scripts/skills/effects/rf_numbness_effect.nut
    {
        en = "Numbness"
        ru = "Онемение"
    }
    {
        en = "This character feels numb in the limbs."
        ru = "Этот персонаж чувствует онемение в конечностях."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorizeMultWithText(this.m.DamageTotalMult) + " damage inflicted")
        mode = "pattern"
        en = "<v:val_tag> <w:word> damage inflicted"
        ru = "Наносит на <v> <w:t?> урона"
    }
    {  // noqa: unmatched
        // text = ::Reforged.Mod.Tooltips.parseString("Will expire in " + this.m.TurnsLeft + " [turns|Concept.Turn]")
        plural = "n"
        en = "Will expire in <n:int> [turns|Concept.Turn]"
        n1 = "Пропадёт через <n> [ход|Concept.Turn]"
        n2 = "Пропадёт через <n> [хода|Concept.Turn]"
        n5 = "Пропадёт через <n> [ходов|Concept.Turn]"
    }
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(actor) + " resists being numbed thanks to " + warmth.getName());
        mode = "pattern"
        en = "<who:str_tag> resists being numbed thanks to <e:str>"
        ru = "<who> не поддаётся онемению благодаря эффекту <e:t?>"
    }
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(actor) + " resists being numbed thanks to his unnatural physiology");
        mode = "pattern"
        en = "<who:str_tag> resists being numbed thanks to his unnatural physiology"
        ru = "<who> сопротивляется онемению благодаря своей неестественной физиологии"
    }
    // FILE: scripts/skills/effects/rf_old_swordmaster_scenario_avatar_effect.nut
    {
        en = "Swordmaster's Finesse"
        ru = "Искусность мастера меча"
    }
    {
        en = "This character is a renowned swordmaster - literally the stuff of legends. This effect becomes stronger with each level. However, as time passes by, old age may cause some attributes to suffer."
        ru = "Этот персонаж - прославленный мастер меча, о котором слагают легенды. Эффект усиливается с каждым уровнем. Однако со временем старость может привести к ухудшению некоторых характеристик."
    }
    {
        // text = ::MSU.Text.colorRed("Requires a Sword to be equipped")
        mode = "pattern"
        en = "<o:tag>Requires a Sword to be equipped<c:tag>"
        ru = "<o>Требуется экипировать меч<c>"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorizeValue(-skillMalus, {AddSign = true}) + " [Maximum Fatigue|Concept.Fatigue]")
        mode = "pattern"
        en = "<v:val_tag> [Maximum Fatigue|Concept.Fatigue]"
        ru = "<v> к [выносливости|Concept.Fatigue]"
    }
    // FILE: scripts/skills/effects/rf_old_swordmaster_scenario_exhausted_effect.nut
    {
        en = "Exhausted"
        ru = "Вымотан"
    }
    {
        en = "This character is exhausted after having participated in a battle."
        ru = "Этот персонаж вымотан после участия в битве."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorizeMultWithText(exhaustionMult) + " [Maximum Fatigue|Concept.Fatigue]")
        mode = "pattern"
        en = "<v:val_tag> <w:word> [Maximum Fatigue|Concept.Fatigue]"
        ru = "<w:fs><v> к [выносливости|Concept.Fatigue]"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "0% <w:word> [Maximum Fatigue|Concept.Fatigue]"
        ru = "<w:fs>0% к [выносливости|Concept.Fatigue]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(format("These effects only apply during battle. Will expire %s", daysRemaining == 0 ? "soon" : "in " + daysRemaining + " days"))
        en = "These effects only apply during battle. Will expire soon"
        ru = "Эти эффекты действуют только во время боя. Эффект пропадёт скоро"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(format("These effects only apply during battle. Will expire %s", daysRemaining == 0 ? "soon" : "in " + daysRemaining + " days"))
        plural = "n"
        en = "These effects only apply during battle. Will expire in <n:int> days"
        n1 = "Действует только во время боя. Пропадёт через <n> день"
        n2 = "Действует только во время боя. Пропадёт через <n> дня"
        n5 = "Действует только во время боя. Пропадёт через <n> дней"
    }
    // FILE: scripts/skills/effects/rf_old_swordmaster_scenario_recruit_effect.nut
    {
        en = "Swordmaster's Training"
        ru = "Обучение мастера меча"
    }
    {
        en = "This character is being trained by a highly accomplished swordmaster, and gains increased combat effectiveness when wielding a sword. This effect becomes stronger with each level."
        ru = "Этот персонаж проходит обучение у высококвалифицированного мастера меча и получает повышенную боевую эффективность при владении мечом. Эффект усиливается с каждым уровнем."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(format("Upon gaining a [level|Concept.Level], has a %s chance to learn a random [perk|Concept.Perk] from the Sword perk group. Will refund the [perk|Concept.Perk] points spent on already picked [perks|Concept.Perk].", ::MSU.Text.colorizeValue(this.getFreePerkChance(), {AddPercent = true})))
        mode = "pattern"
        en = "Upon gaining a [level|Concept.Level], has a <v:val_tag> chance to learn a random [perk|Concept.Perk] from the Sword perk group. Will refund the [perk|Concept.Perk] points spent on already picked [perks|Concept.Perk]."
        ru = "Получив [уровень|Concept.Level], персонаж с шансом <v> получает случайный [навык|Concept.Perk] из группы навыков 'Мечи'. Возвращает [очки навыков|Concept.Perk], потраченные на уже изученные [навыки|Concept.Perk]."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Free perks learned:\n" + freePerks)
        mode = "pattern"
        en = "Free perks learned:\n<l:str>"
        ru = "Бесплатно изученные навыки:\n<l>"
    }
    // FILE: scripts/skills/effects/rf_onslaught_effect.nut
    {
        en = "This character is ready to push forward through the enemy's ranks."
        ru = "Этот персонаж готов пробиться сквозь строй противника."
    }
    {
        en = "Gain one use of the [$ $|Skill+rf_line_breaker_onslaught_skill] skill"
        ru = "Персонаж сможет использовать умение [$ $|Skill+rf_line_breaker_onslaught_skill]"
    }
    // FILE: scripts/skills/effects/rf_rattled_effect.nut
    {
        en = "Rattled"
        ru = "Потерял равновесие"
    }
    {
        en = "This character has been rattled to the bones making it harder to fight effectively."
        ru = "Земля уходит из под ног этого персонажа, он не может сражаться так, как раньше."
    }
    // FILE: scripts/skills/effects/rf_retribution_effect.nut
    {
        en = "This character hits significantly harder after taking a hit from an enemy."
        ru = "После получения вражеского удара этот персонаж будет бить значительно сильнее."
    }
    {
        en = "Will expire upon performing an attack or ending the [turn|Concept.Turn]"
        ru = "Действие эффекта заканчивается после успешной атаки по врагу или после завершения [хода|Concept.Turn]"
    }
    // FILE: scripts/skills/effects/rf_sanguine_curse_effect.nut
    {
        en = "This character has received a curse that drains their blood and stamina over time."
        ru = "Этот персонаж получил проклятие, которое постепенно истощает его выносливость и здоровье."
    }
    {
        en = "Drained"
        ru = "Опустошён"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("At the end of the [turn|Concept.Turn], " + ::MSU.Text.colorNegative(this.m.Damage) + " [Hitpoints|Concept.Hitpoints] are transferred to " + (::MSU.isNull(this.m.Caster) ? " the caster" : this.m.Caster.getName()))
        mode = "pattern"
        en = "At the end of the [turn|Concept.Turn], <v:val_tag> [Hitpoints|Concept.Hitpoints] are transferred to  the caster"
        ru = "В конце [хода|Concept.Turn] <v> [ОЗ|Concept.Hitpoints] переходит наложившему проклятье"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("At the end of the [turn|Concept.Turn], " + ::MSU.Text.colorNegative(this.m.Damage) + " [Hitpoints|Concept.Hitpoints] are transferred to " + (::MSU.isNull(this.m.Caster) ? " the caster" : this.m.Caster.getName()))
        mode = "pattern"
        en = "At the end of the [turn|Concept.Turn], <v:int_tag> [Hitpoints|Concept.Hitpoints] are transferred to <who:str>"
        ru = "В конце [хода|Concept.Turn] <v> [ОЗ|Concept.Hitpoints] переходит персонажу <who>"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorizeMult(this.m.StaminaMult) + " less [Maximum Fatigue|Concept.Fatigue]")
        mode = "pattern"
        en = "<v:val_tag> less [Maximum Fatigue|Concept.Fatigue]"
        ru = "-<v> к [максимуму выносливости|Concept.Fatigue]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorNegative(this.m.FatigueRecoveryAdd) + " [Fatigue Recovery|Concept.FatigueRecovery]")
        mode = "pattern"
        en = "<v:val_tag> [Fatigue Recovery|Concept.FatigueRecovery]"
        ru = "<v> к [восстановлению выносливости|Concept.FatigueRecovery]"
    }
    // FILE: scripts/skills/effects/rf_sapling_harvest_effect.nut
    {
        en = "Sapling Harvest"
        ru = "Порождение саженца"
    }
    {
        // return ::Reforged.Mod.Tooltips.parseString("Whenever this character receives " + ::MSU.Text.colorPositive((this.m.DamageThreshold * 100.0) + "%") + " or more damage to [Hitpoints|Concept.Hitpoints] from a single hit, spawn a Sapling on an adjacent tile, if possible.");
        mode = "pattern"
        en = "Whenever this character receives <v:val_tag> or more damage to [Hitpoints|Concept.Hitpoints] from a single hit, spawn a Sapling on an adjacent tile, if possible."
        ru = "Если этот персонаж получает <v> или больше урона по [ОЗ|Concept.Hitpoints] от одного удара, то он порождает саженца на соседней клетке, если она свободна."
    }
    // FILE: scripts/skills/effects/rf_sprint_effect.nut
    {
        en = "Sprinting"
        ru = "Бегущий"
    }
    {
        en = "This character is running fast."
        ru = "Этот персонаж бежит сломя голову."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorPositive(-1) + " [Action Points|Concept.ActionPoints] spent per tile traveled")
        mode = "pattern"
        en = "<v:val_tag> [Action Points|Concept.ActionPoints] spent per tile traveled"
        ru = "<v> к затратам [ОД|Concept.ActionPoints] на каждую пройденную клетку"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorizeMultWithText(this.m.FatigueMult, {InvertColor = true}) + " [Fatigue|Concept.Fatigue] built per tile traveled")
        mode = "pattern"
        en = "<v:val_tag> <w:word> [Fatigue|Concept.Fatigue] built per tile traveled"
        ru = "<w:fs><v> к затратам [выносливости|Concept.Fatigue] за каждую пройденную клетку"
    }
    {
        en = "Will expire upon using any skill or [waiting|Concept.Wait] or ending the [turn|Concept.Turn]"
        ru = "Действие эффекта заканчивается после использования любого умения, а также после [ожидания|Concept.Wait] или завершения [хода|Concept.Turn]"
    }
    // FILE: scripts/skills/effects/rf_take_aim_effect.nut
    {
        en = "Taking Aim"
        ru = "Под прицелом"
    }
    {
        en = "This character is expending significant effort into taking a better aim."
        ru = "Этот персонаж прилагает значительные усилия, чтобы сконцентрироваться и лучше прицелиться."
    }
    {
        en = "For the next ranged attack:"
        ru = "Следующая атака из оружия дальнего боя:"
    }
    {
        en = "Crossbows ignore any hitchance penalty from obstacles, and the shot cannot go astray"
        ru = "Арбалеты игнорируют штраф к попаданию от любых препятствий, арбалетный болт не собьётся с пути и не поразит противника рядом с целью"
    }
    {
        // text = "Handgonnes have their Maximum Range increased by " + ::MSU.Text.colorPositive(1) + " and if used at shorter range, have their area of effect increased by " + ::MSU.Text.colorPositive(1) + " instead"
        mode = "pattern"
        en = "Handgonnes have their Maximum Range increased by <v:val_tag> and if used at shorter range, have their area of effect increased by <v2:val_tag> instead"
        ru = "Максимальная дальность огнестрельного оружия увеличена на <v>, а при стрельбе на меньшее расстояние вместо этого на <v2> увеличена область поражения"
    }
    {
        en = "Will expire upon ending your [turn|Concept.Turn]"
        ru = "Истекает по окончании [хода|Concept.Turn] персонажа"
    }
    // FILE: scripts/skills/effects/rf_trip_artist_effect.nut
    {
        en = "This character is a master of fighting while using nets in the offhand."
        ru = "Этот персонаж в совершенстве освоил бой с сетью в свободной руке."
    }
    {
        en = "The first melee attack every [turn|Concept.Turn] against an adjacent target will apply the [$ $|Skill+staggered_effect] effect on a hit"
        ru = "Каждый [ход|Concept.Turn] первая успешная атака в ближнем бою по рядом стоящей цели накладывает на неё эффект [Ошеломлён|Skill+staggered_effect]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("When wielding a weapon with a [Reach|Concept.Reach] of less than 4, " + ::MSU.Text.colorPositive("gain") + " the difference in [Reach|Concept.Reach] up to 4")
        mode = "pattern"
        en = "When wielding a weapon with a [Reach|Concept.Reach] of less than 4, <o:tag>gain<c:tag> the difference in [Reach|Concept.Reach] up to 4"
        ru = "Если [досягаемость|Concept.Reach] оружия персонажа меньше 4, она <o>увеличивается<c> до 4"
    }
    {
        en = "Requires an equipped net"
        ru = "Требуется снаряжённая сеть"
    }
    {
        // text = ::MSU.Text.colorNegative("Requires an equipped net")
        mode = "pattern"
        en = "<o:tag>Requires an equipped net<c:tag>"
        ru = "<o>Требуется снаряжённая сеть<c>"
    }
    {
        en = "The next melee attack against an adjacent target will apply the [$ $|Skill+staggered_effect] effect on a hit"
        ru = "Следующая атака ближнего боя по рядом стоящей цели накладывает на неё эффект [Ошеломлён|Skill+staggered_effect] при попадании"
    }
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(this.getContainer().getActor()) + " has staggered " + ::Const.UI.getColorizedEntityName(_targetEntity));
        mode = "pattern"
        en = "<who:str_tag> has staggered <who2:str_tag>"
        ru = "<who> ошеломил противника <who2>"
    }
    // FILE: scripts/skills/effects/rf_unnerving_presence_effect.nut
    {
        en = "Unnerving Presence"
        ru = "Нервирующее присутствие"
    }
    {
        en = "This character has an aura of intense dread around him that gnaws at the sanity of those who dare come close."
        ru = "Этого персонажа сопровождает облако незримого ужаса, подтачивающего рассудок любого, осмелившегося приблизится."
    }
    // en = " with <::MSU.Text.colorizeValue(this.m.Difficulty, {AddSign=true})> [Resolve|Concept.Bravery]"
    {  // noqa: unmatched
        // text = ::Reforged.Mod.Tooltips.parseString(format("Characters ending their [turn|Concept.Turn] adjacent to you receive a mental [morale check|Concept.Morale]%s", difficultyText))
        mode = "pattern"
        en = "Characters ending their [turn|Concept.Turn] adjacent to you receive a mental [morale check|Concept.Morale] with <v:val_tag> [Resolve|Concept.Bravery]"
        ru = "Закончившие [ход|Concept.Turn] рядом с персонажем проходят ментальную [проверку боевого духа|Concept.Morale] с <v> к [решимости|Concept.Bravery]"
    }
    {  // noqa: unmatched
        en = "Characters ending their [turn|Concept.Turn] adjacent to you receive a mental [morale check|Concept.Morale]"
        ru = "Закончившие [ход|Concept.Turn] рядом с персонажем проходят ментальную [проверку боевого духа|Concept.Morale]"
    }
    // en = "Characters ending their [turn|Concept.Turn] adjacent to you receive a mental [morale check|Concept.Morale]<difficultyText>"
    // FILE: scripts/skills/effects/rf_warmth_potion_effect.nut
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorizeValue(this.m.ActionPointsAdd, {AddSign = true}) + " [Action Points|Concept.ActionPoints]")
        mode = "pattern"
        en = "<v:val_tag> [Action Points|Concept.ActionPoints]"
        ru = "<v> к [ОД|Concept.ActionPoints]"
    }
    {
        en = "Immune to natural and unnatural cold effects like [$ $|Skill+chilled_effect] and [$ $|Skill+rf_numbness_effect]"
        ru = "Невосприимчивость к естественным и неестественным эффектам холода, таким как [$ $|Skill+chilled_effect] и [$ $|Skill+rf_numbness_effect]"
    }
    // FILE: scripts/skills/effects/rf_whimpering_veil_effect.nut
    {
        en = "Whimpering Veil"
        ru = "Пелена уныния"
    }
    {
        en = "Mourn with me."
        ru = "Скорбите вместе со мной."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("To inflict damage, melee attackers must pass [morale checks|Concept.Morale] equal to the number of [morale|Concept.Morale] states they are below " + ::Const.MoraleStateName[this.m.MoraleStateRequired])
        mode = "pattern"
        en = "To inflict damage, melee attackers must pass [morale checks|Concept.Morale] equal to the number of [morale|Concept.Morale] states they are below <m:str>"
        ru = "Чтобы нанести урон, атакующие в ближнем бою должны пройти столько [проверок боевого духа|Concept.Morale], на сколько состояний их [боевой дух|Concept.Morale] ниже '<m:t?>'"
    }
    {
        en = "Melee attackers suffering from [Grieving Malaise|Skill+rf_grieving_malaise_effect] must pass an additional [morale check|Concept.Morale]"
        ru = "Атакующие в ближнем бою, страдающие от эффекта [Скорбный недуг|Skill+rf_grieving_malaise_effect], должны пройти дополнительную [проверку боевого духа|Concept.Morale]"
    }
    {
        // ::Tactical.EventLog.logEx(::Const.UI.getColorizedEntityName(_attacker) + " fails to pierce " + ::Const.UI.getColorizedEntityName(actor) + "\'s " + this.getName());
        mode = "pattern"
        en = "<who:str_tag> fails to pierce <foe:str_tag>'s <n:str>"
        ru = "<who> не может преодолеть эффект '<n:t?>' противника <foe>"
    }
    // en = "<::Reforged.NestedTooltips.getNestedSkillName(this)> x<numMoraleChecks>"
    // FILE: scripts/skills/effects/rf_worn_down_effect.nut
    {
        en = "Worn Down"
        ru = "Измотан"
    }
    {
        en = "This character is feeling worn down after receiving rather tiring attacks."
        ru = "Этот персонаж измотан после утомительных атак."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorizeMult(this.m.FatigueCostMult, {InvertColor = true}) + " more [Fatigue|Concept.Fatigue] built")
        mode = "pattern"
        en = "<v:val_tag> more [Fatigue|Concept.Fatigue] built"
        ru = "+<v> к затратам [выносливости|Concept.Fatigue]"
    }
    // FILE: scripts/skills/injury/rf_black_eye_injury.nut
    {
        en = "Black Eye"
        ru = "Чёрный глаз"
    }
    {
        en = "A powerful blow to the eye socket left the area bruised, swollen, and discolored."
        ru = "После сильного удара по глазнице остались синяк и припухлость."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorNegative(this.m.VisionModifier) + " [Vision|Concept.SightDistance]")
        mode = "pattern"
        en = "<v:val_tag> [Vision|Concept.SightDistance]"
        ru = "<v> к [обзору|Concept.SightDistance]"
    }
    // FILE: scripts/skills/injury/rf_dislocated_jaw_injury.nut
    {
        en = "Dislocated Jaw"
        ru = "Вывих челюсти"
    }
    {
        en = "A forceful impact to the jaw caused it to become dislocated, making it painful to breathe or communicate."
        ru = "Сильный удар по челюсти привёл к вывиху, из-за чего больно говорить и даже дышать."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorizeMult(this.m.BraveryMult) + " less [Resolve|Concept.Bravery] during skill use except attacks")
        mode = "pattern"
        en = "<v:val_tag> less [Resolve|Concept.Bravery] during skill use except attacks"
        ru = "-<v> к [решимости|Concept.Bravery] при использовании умений, кроме атак"
    }
    // FILE: scripts/skills/injury/rf_heat_stroke_injury.nut
    {
        en = "Heat Stroke"
        ru = "Тепловой удар"
    }
    {
        en = "Being exposed to intense heat caused this character's body temperature to soar to dangerous levels."
        ru = "От сильной жары температура тела этого персонажа поднялась до опасного уровня."
    }
    // FILE: scripts/skills/perks/perk_rf_angler.nut
    {
        // text = ::Reforged.Mod.Tooltips.parseString("When used at a distance of " + this.m.MaxDistanceForAPCostMult + " or fewer tiles the target must spend " + ::MSU.Text.colorizeMultWithText(this.m.BreakFreeAPCostMult) + " [Action Points|Concept.ActionPoints] to [$ $|Skill+break_free_skill]")
        plural = "n"
        en = "When used at a distance of <n:int> or fewer tiles the target must spend <v:val_tag> <w:word> [Action Points|Concept.ActionPoints] to [$ $|Skill+break_free_skill]"
        n1 = "При использовании на расстоянии не больше <n> клетки цель тратит на <v> <w:t?> [ОД|Concept.ActionPoints] на [$ $|Skill+break_free_skill]"
        n2 = "При использовании на расстоянии не больше <n> клеток цель тратит на <v> <w:t?> [ОД|Concept.ActionPoints] на [$ $|Skill+break_free_skill]"
        n5 = "При использовании на расстоянии не больше <n> клеток цель тратит на <v> <w:t?> [ОД|Concept.ActionPoints] на [$ $|Skill+break_free_skill]"
    }
    // FILE: scripts/skills/perks/perk_rf_battle_fervor.nut
    {
        en = "This character will stop at nothing short of absolute victory."
        ru = "Этот персонаж не остановится ни перед чем, кроме абсолютной победы."
    }
    {
        en = "Will expire upon losing [Confident|Concept.Morale] morale"
        ru = "Эффект пропадёт после потери [Уверенного|Concept.Morale] боевого духа"
    }
    {
        en = "Unless this character attacks, one stack will be lost upon ending this [turn|Concept.Turn]"
        ru = "Если этот персонаж не атакует, то один уровень эффекта будет потерян при завершении этого [хода|Concept.Turn]"
    }
    // FILE: scripts/skills/perks/perk_rf_bloodlust.nut
    {
        en = "This character gains increased vigor when inflicting fatalities."
        ru = "Этот персонаж становится бодрее, нанося смертельные удары."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorizeMult(mult) + " more [Fatigue recovered|Concept.FatigueRecovery] next [turn|Concept.Turn]")
        mode = "pattern"
        en = "<v:val_tag> more [Fatigue recovered|Concept.FatigueRecovery] next [turn|Concept.Turn]"
        ru = "+<v> к [восстановлению выносливости|Concept.FatigueRecovery] в следующий [ход|Concept.Turn]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("These effects are reduced by " + ::MSU.Text.colorNegative("-" + (this.m.MultPerStack * 100) + "%") + " every [turn|Concept.Turn] until another fatality")
        mode = "pattern"
        en = "These effects are reduced by <v:val_tag> every [turn|Concept.Turn] until another fatality"
        ru = "Эти эффекты уменьшаются на <v> каждый [ход|Concept.Turn], пока персонаж не нанесёт новый [смертельный удар|Concept.Fatality]"
    }
    // FILE: scripts/skills/perks/perk_rf_bulwark.nut
    {
        en = "This character feels braver while wearing more durable armor!"
        ru = "Этот персонаж чувствует себя храбрее, когда на нём прочная броня!"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorPositive("+" + bonus) + " [Resolve|Concept.Bravery] at [morale checks|Concept.Morale]")
        mode = "pattern"
        en = "<v:val_tag> [Resolve|Concept.Bravery] at [morale checks|Concept.Morale]"
        ru = "<v> к [решимости|Concept.Bravery] при проверках [боевого духа|Concept.Morale]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Additional " + ::MSU.Text.colorPositive("+" + bonus) + " [Resolve|Concept.Bravery] at negative [morale checks|Concept.Morale]")
        mode = "pattern"
        en = "Additional <v:val_tag> [Resolve|Concept.Bravery] at negative [morale checks|Concept.Morale]"
        ru = "Получает <v> к [решимости|Concept.Bravery] при неудачных [проверках боевого духа|Concept.Morale]"
    }
    {
        en = "Does nothing against mental attacks"
        ru = "Не работает против ментальных атак"
    }
    // FILE: scripts/skills/perks/perk_rf_combo.nut
    {
        en = "The good old one-two!"
        ru = "Старый добрый 'раз-два'!"
    }
    {  // noqa: unmatched
        // local minimumString = this.m.ActionPointCostMin == 0 ? "" : " to a minimum of " + this.m.ActionPointCostMin;
        mode = "pattern"
        en = "Skills cost <v:val_tag> [Action Point(s)|Concept.ActionPoints] to a minimum of <m:int>"
        ru = "Умения затрачивают <v> [ОД|Concept.ActionPoints], но не меньше <m>"
    }
    // en = " to a minimum of <this.m.ActionPointCostMin>"
    {  // noqa: unmatched
        // text = ::Reforged.Mod.Tooltips.parseString(format("Skills cost %s [Action Point(s)|Concept.ActionPoints]%s", ::MSU.Text.colorizeValue(this.m.ActionPointCostModifier, {InvertColor = true, AddSign = true}), minimumString))
        mode = "pattern"
        en = "Skills cost <v:val_tag> [Action Point(s)|Concept.ActionPoints]"
        ru = "Умения затрачивают <v> [ОД|Concept.ActionPoints]"
    }
    // en = "Skills cost <::MSU.Text.colorizeValue(this.m.ActionPointCostModifier, {InvertColor=true, AddSign=true})> [Action Point(s)|Concept.ActionPoints]<minimumString>"
    {
        en = "Will expire upon using a skill that costs [Action Points|Concept.ActionPoints], [waiting|Concept.Wait] or ending your [turn|Concept.Turn]"
        ru = "Пропадёт при использовании умения, затрачивающего [ОД|Concept.ActionPoints], при выборе [ожидания|Concept.Wait] или в конце [хода|Concept.Turn]"
    }
    // FILE: scripts/skills/perks/perk_rf_concussive_strikes.nut
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(actor) + " struck a blow that leaves " + ::Const.UI.getColorizedEntityName(_targetEntity) + " dazed for " + effect.m.TurnsLeft + " turns");
        plural = "n"
        en = "<who:str_tag> struck a blow that leaves <foe:str_tag> dazed for <n:int> turns"
        n1 = "<who> наносит удар, от которого <foe> теряет ясность ума на <n> ход"
        n2 = "<who> наносит удар, от которого <foe> теряет ясность ума на <n> хода"
        n5 = "<who> наносит удар, от которого <foe> теряет ясность ума на <n> ходов"
    }
    // FILE: scripts/skills/perks/perk_rf_death_dealer.nut
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Has " + ::MSU.Text.colorizeValue(10, {AddSign = true, AddPercent = true}) + " chance to hit due to " + ::Reforged.NestedTooltips.getNestedPerkName(this))
        mode = "pattern"
        en = "Has <v:val_tag> chance to hit due to <link:tag>"
        ru = "<v> к шансу на попадание благодаря навыку <link>"
    }
    // FILE: scripts/skills/perks/perk_rf_decisive.nut
    {
        en = "This character is capable of making quick and confident decisions without any hesitation."
        ru = "Этот персонаж способен уверенно и без колебаний принимать быстрые решения."
    }
    {
        // text = "Deal " + ::MSU.Text.colorizeMult(damageMult) + " more damage"
        mode = "pattern"
        en = "Deal <v:val_tag> more damage"
        ru = "Наносит на <v> больше урона"
    }
    {
        en = "All stacks are lost when using [Wait|Concept.Wait]"
        ru = "Уровни эффекта сбрасываются после использования [ожидания|Concept.Wait]"
    }
    // FILE: scripts/skills/perks/perk_rf_deep_cuts.nut
    {
        en = "This character is prepared to deal a particularly deep cut on the next attack against the same target."
        ru = "При повторной атаке по цели этот персонаж готов нанести особенно глубокий порез."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("The next " + ::MSU.Text.colorDamage("cutting") + " attack(s) this turn against " + ::MSU.Text.colorNegative(e.getName()) + " have a " + ::MSU.Text.colorizeMultWithText(this.m.ThresholdToInflictInjuryMult, {Text = ["higher", "lower"]}) + " [threshold|Concept.InjuryThreshold] to inflict [injuries|Concept.InjuryTemporary]")
        mode = "pattern"
        en = "The next <o:tag>cutting<c:tag> attack(s) this turn against <foe:str_tag> have a <v:val_tag> <w:word> [threshold|Concept.InjuryThreshold] to inflict [injuries|Concept.InjuryTemporary]"
        ru = "У следующих <o>режущих<c> атак в этот ход по противнику <foe> [порог|Concept.InjuryThreshold] для нанесения [травм|Concept.InjuryTemporary] на <v> <w:t?>"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("These attacks also inflict [$ $|Skill+bleeding_effect] when dealing at least " + ::MSU.Text.colorDamage(::Const.Combat.MinDamageToApplyBleeding) + " damage to [Hitpoints|Concept.Hitpoints]")
        mode = "pattern"
        en = "These attacks also inflict [$ $|Skill+bleeding_effect] when dealing at least <v:val_tag> damage to [Hitpoints|Concept.Hitpoints]"
        ru = "Эти атаки также накладывают эффект [Кровотечение|Skill+bleeding_effect], когда наносят <v> и более урона по [ОЗ|Concept.Hitpoints]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorNegative("Will expire upon attacking another target, moving, swapping an item, [waiting|Concept.Wait] or ending a [turn|Concept.Turn], or using any skill except a cutting attack"))
        mode = "pattern"
        en = "<o:tag>Will expire upon attacking another target, moving, swapping an item, [waiting|Concept.Wait] or ending a [turn|Concept.Turn], or using any skill except a cutting attack<c:tag>"
        ru = "<o>Действие эффекта заканчивается при использовании любых умений, кроме режущей атаки, при атаке другой цели, при перемещении, смене любого предмета, после [ожидания|Concept.Wait] или завершения [хода|Concept.Turn]<c>"
    }
    // FILE: scripts/skills/perks/perk_rf_double_strike.nut
    {
        en = "Having just landed a hit, this character is ready to perform a powerful followup strike! The next attack will inflict more damage. If the attack misses, the effect is wasted."
        ru = "Этот персонаж только что ударил врага, и он готов ударить ещё сильнее! Следующая атака нанесёт больше урона. После промаха эффект исчезнет."
    }
    {
        // text = "Single target attacks deal " + ::MSU.Text.colorizeValue(this.m.DamageBonus, {AddSign = true, AddPercent = true}) + " more damage"
        mode = "pattern"
        en = "Single target attacks deal <v:val_tag> more damage"
        ru = "Атаки одиночной цели наносят на <v> больше урона"
    }
    {
        en = "Will be lost upon moving, swapping an item, using any skill except a single-target attack, missing an attack, or [waiting|Concept.Wait] or ending the [turn|Concept.Turn]"
        ru = "Действие эффекта заканчивается при использовании любых умений, кроме атаки по одной цели, промахе, при перемещении, смене любого предмета, после [ожидания|Concept.Wait] или завершения [хода|Concept.Turn]"
    }
    // FILE: scripts/skills/perks/perk_rf_dynamic_duo_abstract.nut
    {
        en = "Instead of fighting in a larger formation, this character has trained to fight as a duo and gains bonuses while there is only one nearby ally."
        ru = "Вместо того чтобы сражаться в строю, этот персонаж тренировался сражаться вдвоём с напарником. Он получает бонусы, пока рядом находится союзник."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorizeValue(this.m.MeleeSkillModifier, {AddSign = true}) + " [Melee Skill|Concept.MeleeSkill] this [turn|Concept.Turn] against:"),
        mode = "pattern"
        en = "<v:val_tag> [Melee Skill|Concept.MeleeSkill] this [turn|Concept.Turn] against:"
        ru = "<v> к [навыку ближнего боя|Concept.MeleeSkill] в этом [ходу|Concept.Turn] против:"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorizeValue(this.m.MeleeDefenseModifier, {AddSign = true}) + " [Melee Defense|Concept.MeleeDefense] this [turn|Concept.Turn] against:"),
        mode = "pattern"
        en = "<v:val_tag> [Melee Defense|Concept.MeleeDefense] this [turn|Concept.Turn] against:"
        ru = "<v> к [защите в ближнем бою|Concept.MeleeDefense] в этом [ходу|Concept.Turn] против:"
    }
    // FILE: scripts/skills/perks/perk_rf_entrenched.nut
    {
        en = "This character's confidence in combat is increased due to support from adjacent allies."
        ru = "В бою уверенность этого персонажа повышается благодаря поддержке рядом стоящих союзников."
    }
    // FILE: scripts/skills/perks/perk_rf_exploit_opening.nut
    {
        en = "This character is ready to exploit an opening in an attacker's stance who has missed an attack against this character."
        ru = "Этот персонаж готов использовать уязвимости в стойке врагов, что промахнулись по нему."
    }
    {
        en = "Will expire upon your next attack or [waiting|Concept.Wait] or ending your [turn|Concept.Turn]"
        ru = "Эффект пропадёт при следующей атаке персонажа, использовании [ожидания|Concept.Wait] или окончания [хода|Concept.Turn]"
    }
    // FILE: scripts/skills/perks/perk_rf_family_pride.nut
    {
        en = "This character hails from a family who have no prejudice against pride."
        ru = "Этот персонаж происходит из семьи, в которой нет предубеждений против гордости."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorizeMult(this.m.BraveryMult) + " more [Resolve|Concept.Bravery] against negative [morale checks|Concept.Morale]")
        mode = "pattern"
        en = "<v:val_tag> more [Resolve|Concept.Bravery] against negative [morale checks|Concept.Morale]"
        ru = "+<v> к [решимости|Concept.Bravery] при отрицательных [проверках боевого духа|Concept.Morale]"
    }
    // FILE: scripts/skills/perks/perk_rf_feral_rage.nut
    {
        en = "The smell of blood and death sends you into an uncontrollable rage. Every taste of blood your weapon takes, every kill you make, and every hit you receive emboldens you and increases your lethality. Once in a rage, you must continuously feed it to keep it going."
        ru = "Запах крови и трупного смрада вызывает в персонаже неконтролируемую ярость. Каждое орошение кровью оружия, каждое совершённое убийство и каждый получаемый удар, придают персонажу отваги и только распыляют его смертоносность. Чтобы ярость не рассеялась, её нужно подпитывать."
    }
    // en = "<this.m.Name> (x<this.m.RageStacks>)"
    {
        // text = ::MSU.Text.colorizeMult(1.0 + this.m.RageStacks * this.m.PerStackDamageMult) + " more melee damage"
        mode = "pattern"
        en = "<v:val_tag> more melee damage"
        ru = "+<v> к наносимому урону в ближнем бою"
    }
    {
        // text = ::MSU.Text.colorizeMult(::Math.maxf(this.m.MaxDamageReductionMult, 1.0 - this.m.RageStacks * this.m.PerStackDamageReductionMult), {InvertColor = true}) + " less damage received"
        mode = "pattern"
        en = "<v:val_tag> less damage received"
        ru = "-<v> к получаемому урону"
    }
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(actor) + " gains rage!");
        mode = "pattern"
        en = "<who:str_tag> gains rage!"
        ru = "<who> пришёл в ярость!"
    }
    // FILE: scripts/skills/perks/perk_rf_flail_spinner.nut
    // en = "[<_user.getName()>] is using skill [<_skill.getName()>] on target [<_targetEntity.getName()> (<_targetEntity.getID()>)] due to <this.m.Name>"
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_user) + " is Spinning the Flail");
        mode = "pattern"
        en = "<who:str_tag> is Spinning the Flail"
        ru = "<who> вращает кистень"
    }
    // FILE: scripts/skills/perks/perk_rf_fresh_and_furious.nut
    {
        en = "This character is exceptionally fast when not fatigued."
        ru = "Этот персонаж исключительно быстр - пока не выдохся."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorNegative("Disabled until this character uses [$ $|Skill+recover_skill]"))
        mode = "pattern"
        en = "<o:tag>Disabled until this character uses [$ $|Skill+recover_skill]<c:tag>"
        ru = "<o>[Отключён|Concept.Disabled] до использования персонажем умения [Передышка|Skill+recover_skill]<c>"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("The next skill use will refund " + ::MSU.Text.colorizePct(this.m.ActionPointsRecoveredPct) + " of its [Action Point|Concept.ActionPoints] cost")
        mode = "pattern"
        en = "The next skill use will refund <v:val_tag> of its [Action Point|Concept.ActionPoints] cost"
        ru = "Следующее использованное умение вернёт <v> затраченных [ОД|Concept.ActionPoints]"
    }
    {
        en = "Does not expire when using skills that cost no [Action Points|Concept.ActionPoints] but will expire upon [waiting|Concept.Wait]"
        ru = "Не прекращает действие при использовании умений без затрат [ОД|Concept.ActionPoints], но отменяется при [ожидании|Concept.Wait]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Becomes disabled when starting a turn with " + ::MSU.Text.colorizePct(this.m.FatigueThreshold, {InvertColor = true}) + " or more [Fatigue|Concept.Fatigue] built")
        mode = "pattern"
        en = "Becomes disabled when starting a turn with <v:val_tag> or more [Fatigue|Concept.Fatigue] built"
        ru = "Отключается, если персонаж начинает ход с <v> или более [усталости|Concept.Fatigue]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(format("Becomes disabled when starting a turn with %s (%s) or more [Fatigue|Concept.Fatigue] built", ::MSU.Text.colorizePct(this.m.FatigueThreshold, {InvertColor = true}), ::MSU.Text.colorNegative(::Math.round(this.m.FatigueThreshold * this.getContainer().getActor().getFatigueMax()))))
        mode = "pattern"
        en = "Becomes disabled when starting a turn with <v:val_tag> (<v2:val_tag>) or more [Fatigue|Concept.Fatigue] built"
        ru = "Отключается, если персонаж начинает ход с <v> (<v2>) или более [усталости|Concept.Fatigue]"
    }
    // FILE: scripts/skills/perks/perk_rf_ghostlike.nut
    {
        en = "The next movement will ignore [Zone of Control|Concept.ZoneOfControl]"
        ru = "Персонаж будет игнорировать [зоны контроля|Concept.ZoneOfControl] врага при следующем перемещении"
    }
    {
        // text = ::MSU.Text.colorizeMult(this.m.DamageTotalMult) + " more damage and " + ::MSU.Text.colorizePct(this.m.DirectDamageModifier, {AddSign = true}) + " damage ignoring armor against:",
        mode = "pattern"
        en = "<v:val_tag> more damage and <v2:val_tag> damage ignoring armor against:"
        ru = "+<v> к наносимому урону и <v2> к урону, игнорирующему броню, против:"
    }
    // FILE: scripts/skills/perks/perk_rf_hybridization.nut
    {
        en = "This character is skilled in both ranged and melee combat."
        ru = "Этот персонаж искусен как в дальнем, так и в ближнем бою."
    }
    {
        en = "Can switch to or from a throwing weapon for free"
        ru = "Может бесплатно заменять оружие ближнего боя метательным - и наоборот"
    }
    {
        en = "Will expire upon switching any item"
        ru = "Действие эффекта заканчивается после смены предмета"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(format("Has %s chance to hit due to [%s|Perk+%s]", ::MSU.Text.colorizeValue(rangedBonus, {AddSign = true, AddPercent = true}), this.m.Name, this.ClassName))
        mode = "pattern"
        en = "Has <v:val_tag> chance to hit due to [<n:str>|Perk+<cls:str>]"
        ru = "<v> к шансу попасть благодаря навыку [<n:t?>|Perk+<cls>]"
    }
    // FILE: scripts/skills/perks/perk_rf_king_of_all_weapons.nut
    {
        en = "This character is exceptionally skilled with the spear, which is known by many to be the king of all weapons."
        ru = "Этот персонаж исключительно хорош в обращении с копьём, которое по праву считается королём среди холодного оружия."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(format("Has %s chance to target the body part with the lower armor", ::MSU.Text.colorPositive(this.getChance() + "%")))
        mode = "pattern"
        en = "Has <v:val_tag> chance to target the body part with the lower armor"
        ru = "Шанс <v> нанести удар по части тела с наименьшей броней"
    }
    // FILE: scripts/skills/perks/perk_rf_man_of_steel.nut
    {
        en = "Attacks against this character don't even cause a tickle."
        ru = "Атаки врага для этого персонажа не опаснее щекотки."
    }
    {
        // text = "Armor penetrating damage through Head Armor is reduced by " + ::MSU.Text.colorPositive(headBonus + "%")
        mode = "pattern"
        en = "Armor penetrating damage through Head Armor is reduced by <v:val_tag>"
        ru = "Урон по голове, игнорирующий броню, уменьшается на <v>"
    }
    {
        // text = ::MSU.Text.colorNegative("This character\'s Head Armor is too damaged")
        mode = "pattern"
        en = "<o:tag>This character's Head Armor is too damaged<c:tag>"
        ru = "<o>Шлем этого персонажа слишком сильно повреждён<c>"
    }
    {
        // text = "Armor penetrating damage through Body Armor is reduced by " + ::MSU.Text.colorPositive(bodyBonus + "%")
        mode = "pattern"
        en = "Armor penetrating damage through Body Armor is reduced by <v:val_tag>"
        ru = "Урон по телу, игнорирующий броню, уменьшается на <v>"
    }
    {
        // text = ::MSU.Text.colorNegative("This character\'s Body Armor is too damaged")
        mode = "pattern"
        en = "<o:tag>This character's Body Armor is too damaged<c:tag>"
        ru = "<o>Доспех этого персонажа слишком сильно повреждён<c>"
    }
    // FILE: scripts/skills/perks/perk_rf_mauler.nut
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Inflicts additional [$ $|Skill+bleeding_effect] due to " + ::Reforged.NestedTooltips.getNestedPerkName(this))
        mode = "pattern"
        en = "Inflicts additional [$ $|Skill+bleeding_effect] due to <link:tag>"
        ru = "Накладывает дополнительный уровень эффекта [Кровотечение|Skill+bleeding_effect] благодаря навыку <link>"
    }
    // FILE: scripts/skills/perks/perk_rf_offhand_training.nut
    {
        en = "This character is skilled in the use of offhand items such as tools and bucklers."
        ru = "Этот персонаж мастерски использует дополнительное снаряжение, такое как баклеры и инструменты."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("The first use of any offhand item weighing less than " + ::MSU.Text.colorNegative(-this.m.StaminaModifierThreshold) + " this [turn|Concept.Turn] costs no [Action Points|Concept.ActionPoints]")
        mode = "pattern"
        en = "The first use of any offhand item weighing less than <v:val_tag> this [turn|Concept.Turn] costs no [Action Points|Concept.ActionPoints]"
        ru = "Первое использование любого предмета весом менее <v>, находящегося в левой руке, в текущем [ходу|Concept.Turn] не тратит [ОД|Concept.ActionPoints]"
    }
    // FILE: scripts/skills/perks/perk_rf_opportunist.nut
    {
        en = "This character wastes no opportunity to pull a weapon out of an enemy's corpse, only to launch it towards another!"
        ru = "Этот персонаж не упускает возможности вытащить снаряд из тела одного врага - чтобы метнуть его в другого!"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(format("The next %i %s attack(s) during this battle have their [Action Point|Concept.ActionPoints] costs %s. This effect expires in %s [turn(s)|Concept.Turn]", this.m.AttacksRemaining, weaponTypeName, ::MSU.Text.colorPositive("halved"), ::MSU.Text.colorNegative(this.m.TurnsRemaining)))
        plural = "n"
        en = "The next <n:int> <w:str> attack(s) during this battle have their [Action Point|Concept.ActionPoints] costs <o:tag>halved<c:tag>. This effect expires in <t:val_tag> [turn(s)|Concept.Turn]"
        n1 = "Следующая <n> атака метательным оружием в этом бою затрачивает <o>вдвое<c> меньше [ОД|Concept.ActionPoints]. Осталось [ходов|Concept.Turn]: <t>"
        n2 = "Следующие <n> атаки метательным оружием в этом бою затрачивают <o>вдвое<c> меньше [ОД|Concept.ActionPoints]. Осталось [ходов|Concept.Turn]: <t>"
        n5 = "Следующие <n> атак метательным оружием в этом бою затрачивают <o>вдвое<c> меньше [ОД|Concept.ActionPoints]. Осталось [ходов|Concept.Turn]: <t>"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(format("The next %s attack before [waiting|Concept.Wait] or ending the [turn|Concept.Turn] costs %s [Action Points|Concept.ActionPoints] and builds %s [Fatigue|Concept.Fatigue]", weaponTypeName, ::MSU.Text.colorPositive("no"), ::MSU.Text.colorizeMultWithText(this.m.FatigueCostMult, {InvertColor = true})))
        mode = "pattern"
        en = "The next <w:str> attack before [waiting|Concept.Wait] or ending the [turn|Concept.Turn] costs <o:tag>no<c:tag> [Action Points|Concept.ActionPoints] and builds <v:val_tag> <m:word> [Fatigue|Concept.Fatigue]"
        ru = "Следующая атака метательным оружием до [ожидания|Concept.Wait] или конца [хода|Concept.Turn] <o>не<c> затрачивает [ОД|Concept.ActionPoints] и затрачивает на <v> <m:t?> [выносливости|Concept.Fatigue]"
    }
    {
        // text = "Can be used for " + ::MSU.Text.colorPositive(this.getName())
        mode = "pattern"
        en = "Can be used for <name:str_tag>"
        ru = "Подойдёт для навыка <name>"
    }
    // FILE: scripts/skills/perks/perk_rf_pattern_recognition.nut
    {
        en = "This character is quick to understand the fighting style of opponents, getting better at fighting them as the combat draws on."
        ru = "Этот персонаж способен быстро понять стиль боя своего противника, и чем дольше длится бой, тем лучше он сражается."
    }
    {  // noqa: unmatched
        // text = ::MSU.Text.colorPositive("+" + this.getBonus(opponentID)) + " against " + ::Reforged.Mod.Tooltips.parseString(::Reforged.NestedTooltips.getNestedEntityName(opponent)),
        mode = "pattern"
        en = "<v:val_tag> against <o:tag><n:str><c:tag>"
        ru = "<v> против <o><n><c>"
    }
    // en = "<::MSU.Text.colorPositive(+ + this.getBonus(opponentID))> against <::Reforged.Mod.Tooltips.parseString(::Reforged.NestedTooltips.getNestedEntityName(opponent))>"
    {
        en = "Increased [Melee Skill|Concept.MeleeSkill] and [Melee Defense|Concept.MeleeDefense]"
        ru = "Увеличение [навыка ближнего боя|Concept.MeleeSkill] и [защиты в ближнем бою|Concept.MeleeDefense]"
    }
    // FILE: scripts/skills/perks/perk_rf_phalanx.nut
    {
        en = "This character is highly skilled in fighting in formation."
        ru = "Этот персонаж отлично сражается в строю."
    }
    {
        // local damageTypeString = requiredDamageType == null ? "attacking" : "attacking with a " + ::Const.Damage.getDamageTypeName(requiredDamageType).tolower() + " attack";
        en = "attacking"
        ru = "при атаке"
    }
    {  // noqa: unmatched
        // local damageTypeString = requiredDamageType == null ? "attacking" : "attacking with a " + ::Const.Damage.getDamageTypeName(requiredDamageType).tolower() + " attack";
        mode = "pattern"
        en = "<v:val_tag> [Reach|Concept.Reach] when defending or attacking with a <d:str> attack"
        ru = "<v> к [досягаемости|Concept.Reach] при защите или <d:fins> атаке"
    }
    // en = "attacking with a <::Const.Damage.getDamageTypeName(requiredDamageType).tolower()> attack"
    {  // noqa: unmatched
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorizeValue(reachModifier, {AddSign = true}) + " [Reach|Concept.Reach] when defending or " + damageTypeString)
        mode = "pattern"
        en = "<v:val_tag> [Reach|Concept.Reach] when defending or attacking"
        ru = "<v> к [досягаемости|Concept.Reach] при защите или атаке"
    }
    // en = "<::MSU.Text.colorizeValue(reachModifier, {AddSign=true})> [Reach|Concept.Reach] when defending or <damageTypeString>"
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Ignore the defense malus from being [surrounded|Concept.Surrounding] by up to " + ::MSU.Text.colorizeValue(surroundModifier) + " opponents")
        mode = "pattern"
        en = "Ignore the defense malus from being [surrounded|Concept.Surrounding] by up to <v:val_tag> opponents"
        ru = "Игнорирует штраф к защите, если персонажа [окружает|Concept.Surrounding] менее, чем <v> противников"
    }
    // FILE: scripts/skills/perks/perk_rf_poise.nut
    {
        en = "This character moves lithely, turning incoming attacks into somewhat glancing hits."
        ru = "Этот персонаж двигается столь ловко, что обращает сыпящиеся удары в лёгкие касания."
    }
    {  // noqa: unmatched
        // text = ::MSU.Text.colorNegative("This character\'s body and head armor are too heavy to gain any damage reduction from " + this.m.Name)
        mode = "pattern"
        en = "<o:tag>This character's body and head armor are too heavy to gain any damage reduction from <perk:str><c:tag>"
        ru = "<o>Доспех и шлем этого персонажа слишком тяжелы, чтобы навык '<perk:t?>' снижал урон<c>"
    }
    // en = "<::MSU.Text.colorNegative(This character's body and head armor are too heavy to gain any damage reduction from  + this.m.Name)>"
    // FILE: scripts/skills/perks/perk_rf_promised_potential.nut
    {
        en = "Realized potential"
        ru = "Реализовал потенциал"
    }
    {  // noqa: unmatched
        // actor.getBackground().m.Description += " Once a dreg of society, with your help, " + actor.getNameOnly() + " has grown into a full-fledged mercenary.";
        mode = "pattern"
        en = "<pre:str> Once a dreg of society, with your help, <n:str> has grown into a full-fledged mercenary."
        ru = "<pre:t?> Когда-то <n> был отбросом общества, но с вашей помощью стал настоящим наёмником."
    }
    // en = " Once a dreg of society, with your help, <actor.getNameOnly()> has grown into a full-fledged mercenary."
    // FILE: scripts/skills/perks/perk_rf_rebuke.nut
    {
        en = "This character has a chance to return any missed melee attacks from adjacent attackers with a free attack."
        ru = "Этот персонаж может парировать неудачную вражескую атаку ближнего боя своим бесплатным ударом."
    }
    {
        // text = ::MSU.Text.colorizeValue(this.getChance(), {AddPercent = true}) + " chance to perform a free attack against characters who miss a melee attack against this character"
        mode = "pattern"
        en = "<v:val_tag> chance to perform a free attack against characters who miss a melee attack against this character"
        ru = "<v> шанс провести бесплатную атаку против врага, промахнувшегося в ближнем бою ударом против этого персонажа"
    }
    {
        en = "The attack will build [Fatigue|Concept.Fatigue] unless you pass a [morale check|Concept.Morale]"
        ru = "Атака затратит [выносливость|Concept.Fatigue], если персонаж не пройдёт [проверку боевого духа|Concept.Morale]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorNegative("Requires a melee attack that exerts [Zone of Control|Concept.ZoneOfControl]"))
        mode = "pattern"
        en = "<o:tag>Requires a melee attack that exerts [Zone of Control|Concept.ZoneOfControl]<c:tag>"
        ru = "<o>Требуется атака от противника в пределах [зоны контроля|Concept.ZoneOfControl]<c>"
    }
    // FILE: scripts/skills/perks/perk_rf_retribution.nut
    {
        en = "This character hits significantly harder after taking a hit."
        ru = "После получения урона этот персонаж будет бить значительно сильнее."
    }
    // FILE: scripts/skills/perks/perk_rf_rising_star.nut
    {
        en = "This character is a destined for greatness."
        ru = "Этот персонаж обречён на величие."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Will gain " + ::MSU.Text.colorPositive(this.m.PerkPointsToGain) + " [perk points|Concept.Perk] at [level|Concept.Level] " + (this.m.StartLevel + this.m.LevelsRequiredForPerk))
        plural = "v"
        en = "Will gain <v:int_tag> [perk points|Concept.Perk] at [level|Concept.Level] <n:int>"
        n1 = "Получит <v> [очко навыков|Concept.Perk] на [уровне|Concept.Level] <n>"
        n2 = "Получит <v> [очка навыков|Concept.Perk] на [уровне|Concept.Level] <n>"
        n5 = "Получит <v> [очков навыков|Concept.Perk] на [уровне|Concept.Level] <n>"
    }
    // FILE: scripts/skills/perks/perk_rf_sanguinary.nut
    {
        en = "Gruesome kills revitalize you!"
        ru = "Ужасающие убийства придают персонажу новые силы!"
    }
    // en = " from a <::Const.Items.getWeaponTypeName(this.m.RequiredWeaponType)>"
    {  // noqa: unmatched
        // text = ::Reforged.Mod.Tooltips.parseString(format("The next %i%s attack(s) during your [turn|Concept.Turn]%s will recover %s [Action Points|Concept.ActionPoints] if they cause a fatality", this.m.UsesRemaining, attackString, weaponString, ::MSU.Text.colorPositive(this.m.RestoredActionPoints)))
        plural = "n"
        en = "The next <n:int> <d:str> attack(s) during your [turn|Concept.Turn] from a <w:str> will recover <v:val_tag> [Action Points|Concept.ActionPoints] if they cause a fatality"
        n1 = "Следующая <n> <d:fadj> атака <w:fins> в этот [ход|Concept.Turn] восстановит <v> [ОД|Concept.ActionPoints], если станут [смертельным ударом|Concept.Fatality]"
        n2 = "Следующие <n> <d:fpl> атаки <w:fins> в этот [ход|Concept.Turn] восстановят <v> [ОД|Concept.ActionPoints], если станут [смертельным ударом|Concept.Fatality]"
        n5 = "Следующие <n> <d:fgen> атак <w:fins> в этот [ход|Concept.Turn] восстановят <v> [ОД|Concept.ActionPoints], если станут [смертельным ударом|Concept.Fatality]"
    }
    // en = "The next <this.m.UsesRemaining><attackString> attack(s) during your [turn|Concept.Turn]<weaponString> will recover <::MSU.Text.colorPositive(this.m.RestoredActionPoints)> [Action Points|Concept.ActionPoints] if they cause a fatality"
    // FILE: scripts/skills/perks/perk_rf_second_wind.nut
    {
        en = "Upon waiting for a moment, this character will regain the strength for one more push."
        ru = "Подождав немного, этот персонаж восстановит силы для ещё одного рывка."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Will recover [Action Points|Concept.ActionPoints] upon [waiting|Concept.Wait] to end up with " + ::MSU.Text.colorPositive(this.m.ActionPointsTarget) + " total [Action Points|Concept.ActionPoints]")
        mode = "pattern"
        en = "Will recover [Action Points|Concept.ActionPoints] upon [waiting|Concept.Wait] to end up with <v:val_tag> total [Action Points|Concept.ActionPoints]"
        ru = "Восстановит [ОД|Concept.ActionPoints] после [ожидания|Concept.Wait], чтобы в итоге получить <v> [ОД|Concept.ActionPoints]"
    }
    // FILE: scripts/skills/perks/perk_rf_shield_sergeant.nut
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(ally) + " uses Shieldwall due to " + ::Const.UI.getColorizedEntityName(this.getContainer().getActor()) + "\'s " + this.getName() + " perk");
        mode = "pattern"
        en = "<who:str_tag> uses Shieldwall due to <who2:str_tag>'s <n:str> perk"
        ru = "<who> использует умение 'Стена щитов' благодаря навыку '<n:t?>' персонажа <who2>"
    }
    // FILE: scripts/skills/perks/perk_rf_skirmisher.nut
    {
        en = "This character moves faster than most."
        ru = "Этот персонаж может двигаться быстрее большинства."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("[Initiative|Concept.Initiative] loss due to built [Fatigue|Concept.Fatigue] is reduced by " + ::MSU.Text.colorPositive("50%"))
        mode = "pattern"
        en = "[Initiative|Concept.Initiative] loss due to built [Fatigue|Concept.Fatigue] is reduced by <v:val_tag>"
        ru = "Потери [инициативы|Concept.Initiative], из-за [усталости|Concept.Fatigue] снижаются на <v>"
    }
    // FILE: scripts/skills/perks/perk_rf_soul_link.nut
    {
        en = "This character has established a link with the souls of adjacent allies redirecting a portion of all incoming [Hitpoints|Concept.Hitpoints] damage."
        ru = "Этот персонаж имеет связь с душами рядом стоящих союзников и разделяет с ними часть получаемого урона по [ОЗ|Concept.Hitpoints]."
    }
    {
        en = "Died from Soul Link"
        ru = "Умер от 'Связи душ'"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorPositive((this.m.TransferedPart * 100) + "%") + " of damage received to [Hitpoints|Concept.Hitpoints] is redirected")
        mode = "pattern"
        en = "<v:val_tag> of damage received to [Hitpoints|Concept.Hitpoints] is redirected"
        ru = "<v> урона по [ОЗ|Concept.Hitpoints] распределяется между союзниками"
    }
    // FILE: scripts/skills/perks/perk_rf_steady_brace.nut
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Crossbows have " + ::MSU.Text.colorizeMult(1.0 + this.m.DamageDirectAddModifier, {AddSign = true}) + " armor penetration")
        mode = "pattern"
        en = "Crossbows have <v:val_tag> armor penetration"
        ru = "Арбалеты имеют <v> к пробиванию брони"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Firearms have " + ::MSU.Text.colorizeValue(this.m.RangedSkillModifier, {AddSign = true, AddPercent = true}) + " chance to hit")
        mode = "pattern"
        en = "Firearms have <v:val_tag> chance to hit"
        ru = "Пищали имеют <v> к шансу на попадание"
    }
    {
        en = "Will expire upon moving or swapping any item"
        ru = "Эффект пропадёт после перемещения или смены любого предмета"
    }
    // FILE: scripts/skills/perks/perk_rf_strength_in_numbers.nut
    {
        en = "This character's martial prowess increases when fighting adjacent to allies."
        ru = "Боевое мастерство этого персонажа повышается, когда он сражается плечом к плечу с союзниками."
    }
    // FILE: scripts/skills/perks/perk_rf_survival_instinct.nut
    {
        en = "This character's senses are heightened when faced with mortal danger."
        ru = "Инстинкты этого персонажа обостряются, когда он сталкивается лицом к лицу со смертельной опасностью."
    }
    {  // noqa: unmatched
        // name += " (x" + this.m.HitStacks + " hits, x" + this.m.MissStacks + " misses)";
        mode = "pattern"
        en = "<n:str> (x<h:int> hits, x<m:int> misses)"
        ru = "<n:t?> (попаданий: <h>, промахов: <m>)"
    }
    // en = "(x<this.m.HitStacks> hits, x<this.m.MissStacks> misses)"
    {  // noqa: unmatched
        // name += " (x" + this.m.HitStacks + " hits)";
        mode = "pattern"
        en = "<n:str> (x<h:int> hits)"
        ru = "<n:t?> (попаданий: <h>)"
    }
    // en = "(x<this.m.HitStacks> hits)"
    {  // noqa: unmatched
        // name += " (x" + this.m.MissStacks + " misses)";
        mode = "pattern"
        en = "<n:str> (x<m:int> misses)"
        ru = "<n:t?> (промахов: <m>)"
    }
    // en = "(x<this.m.MissStacks> misses)"
    // FILE: scripts/skills/perks/perk_rf_sweeping_strikes.nut
    {
        en = "This character is swinging his weapon in large sweeping motions, making it harder to approach him."
        ru = "Этот персонаж совершает широкие удары своим оружием, из-за чего врагам сложнее к нему подобраться."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorizeValue(this.m.ReachBonus, {AddSign = true}) + " [Reach|Concept.Reach] against attacks from:")
        mode = "pattern"
        en = "<v:val_tag> [Reach|Concept.Reach] against attacks from:"
        ru = "<v> к [досягаемости|Concept.Reach] против атак:"
    }
    // FILE: scripts/skills/perks/perk_rf_swift_stabs.nut
    {
        en = "This character has successfully found an opening in the target's armor and can quickly deliver several deadly stabs."
        ru = "Этот персонаж нашёл щель в доспехах цели и теперь может нанести туда несколько смертоносных тычков."
    }
    {
        // local attacksString = damageTypeString == "" && weaponTypeString == "" ? "Attacks" : " attacks";
        en = "Attacks"
        ru = "Атаки"
    }
    // en = " attacks"
    {  // noqa: unmatched
        // text = ::Reforged.Mod.Tooltips.parseString(format("%s%s%s cost %s [Action Point(s)|Concept.ActionPoints] to a minimum of %i",
        //            damageTypeString,
        //            weaponTypeString,
        //            attacksString,
        //            ::MSU.Text.colorizeValue(this.m.ActionPointCostModifier, {InvertColor = true, AddSign = true}),
        //            this.m.ActionPointCostMin))
        mode = "pattern"
        en = " <d:str> <w:word> attacks cost <v:val_tag> [Action Point(s)|Concept.ActionPoints] to a minimum of <m:int>"
        ru = "<d:fcap> атаки <w:fins> затрачивают <v> [ОД|Concept.ActionPoints], но не меньше <m>"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "Attacks cost <v:val_tag> [Action Point(s)|Concept.ActionPoints] to a minimum of <m:int>"
        ru = "Атаки затрачивают <v> [ОД|Concept.ActionPoints], но не меньше <m>"
    }
    // en = "<damageTypeString><weaponTypeString><attacksString> cost <::MSU.Text.colorizeValue(this.m.ActionPointCostModifier, {InvertColor=true, AddSign=true})> [Action Point(s)|Concept.ActionPoints] to a minimum of <this.m.ActionPointCostMin>"
    {
        en = "Will expire upon killing the target, switching targets, missing an attack, using any non-attack skill, swapping your weapon, or [waiting|Concept.Wait] or ending your [turn|Concept.Turn]"
        ru = "Действие эффекта заканчивается, если убить цель или атаковать другого противника, при использовании любых умений, не связанных с атакой, после смены оружия, после [ожидания|Concept.Wait] или завершения [хода|Concept.Turn]"
    }
    // FILE: scripts/skills/perks/perk_rf_swordmaster_metzger.nut
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Applies [$ $|Skill+bleeding_effect] due to " + ::Reforged.NestedTooltips.getNestedPerkName(this))
        mode = "pattern"
        en = "Applies [$ $|Skill+bleeding_effect] due to <link:tag>"
        ru = "Накладывает [кровотечение|Skill+bleeding_effect] благодаря навыку <link>"
    }
    // FILE: scripts/skills/perks/perk_rf_swordmaster_precise.nut
    {
        en = "This character is exceptionally precise with the sword, able to consistently strike at the most vulnerable parts. This effect becomes stronger with each [level|Concept.Level]."
        ru = "Этот персонаж удивительно хорошо владеет мечом, нанося точные удары в самые уязвимые места цели. Эффект становится сильнее с каждым [уровнем|Concept.Level]."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorizeMult(1.0 + this.getDirectDamageModifier(), {AddSign = true}) + " damage ignoring armor")
        mode = "pattern"
        en = "<v:val_tag> damage ignoring armor"
        ru = "<v> к урону, игнорирующему броню"
    }
    // FILE: scripts/skills/perks/perk_rf_tempo.nut
    {
        en = "This character is building upon the advantage of going first in the flow of battle."
        ru = "Этот персонаж использует как преимущество то, что он идёт в бой одним из первых."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorizeValue(this.m.APBonusThisTurn, {AddSign = true}) + " [Action Point(s)|Concept.ActionPoints]")
        mode = "pattern"
        en = "<v:val_tag> [Action Point(s)|Concept.ActionPoints]"
        ru = "<v> к [ОД|Concept.ActionPoints]"
    }
    // en = "<::Const.Items.getWeaponTypeName(this.m.RequiredWeaponType)> attacks"
    {  // noqa: unmatched
        // text = ::Reforged.Mod.Tooltips.parseString(startString + " build up " + ::MSU.Text.colorizeMultWithText(this.m.FatBonusThisTurn, {InvertColor = true}) + " [Fatigue|Concept.Fatigue]")
        mode = "pattern"
        en = "Attacks build up <v:val_tag> <m:word> [Fatigue|Concept.Fatigue]"
        ru = "Атаки затрачивают на <v> <m:t?> [выносливости|Concept.Fatigue]"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "<w:str> attacks build up <v:val_tag> <m:word> [Fatigue|Concept.Fatigue]"
        ru = "Атаки <w:fins> затрачивают на <v> <m:t?> [выносливости|Concept.Fatigue]"
    }
    // en = "<startString> build up <::MSU.Text.colorizeMultWithText(this.m.FatBonusThisTurn, {InvertColor=true})> [Fatigue|Concept.Fatigue]"
    {
        en = "The [Initiative|Concept.Initiative] bonus has been carried over from the previous [turn|Concept.Turn] and will expire after using a skill or upon [waiting|Concept.Wait] or ending this [turn|Concept.Turn]"
        ru = "Бонус к [инициативе|Concept.Initiative] остался у персонажа с предыдущего [хода|Concept.Turn], он исчезнет после использования умения, [ожидания|Concept.Wait] или окончания этого [хода|Concept.Turn]"
    }
    // en = "<startString> build up <::MSU.Text.colorizeMultWithText(this.getFatigueCostMultMult(), {InvertColor=true})> [Fatigue|Concept.Fatigue]"
    {
        en = "In the next [turn|Concept.Turn]:"
        ru = "В следующем [ходу:|Concept.Turn]"
    }
    // FILE: scripts/skills/perks/perk_rf_terrifying_visage.nut
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_targetEntity) + " is horrified");
        mode = "pattern"
        en = "<who:str_tag> is horrified"
        ru = "<who> объят ужасом"
    }
    // FILE: scripts/skills/perks/perk_rf_the_rush_of_battle.nut
    {
        en = "This character is in the thick of battle. The heart beats faster, pumping fresh blood through the veins."
        ru = "Этот персонаж живёт битвой. Сердце колотится, горяча кровь."
    }
    // en = "<this.m.Name> (x<stacks>)"
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Will lose " + ::MSU.Text.colorNegative(stacksToLose) + " stack(s) at the end of this [turn|Concept.Turn]")
        plural = "v"
        en = "Will lose <v:val_tag> stack(s) at the end of this [turn|Concept.Turn]"
        n1 = "Персонаж потеряет <v> уровень эффекта в конце этого [хода|Concept.Turn]"
        n2 = "Персонаж потеряет <v> уровня эффекта в конце этого [хода|Concept.Turn]"
        n5 = "Персонаж потеряет <v> уровней эффекта в конце этого [хода|Concept.Turn]"
    }
    // FILE: scripts/skills/perks/perk_rf_trip_artist.nut
    {
        en = "The next melee attack against an adjacent target will [stagger|Skill+staggered_effect] them"
        ru = "Следующая атака в ближнем бою по рядом стоящей цели [ошеломит|Skill+staggered_effect] её"
    }
    // FILE: scripts/skills/perks/perk_rf_unstoppable.nut
    {
        en = "This character is like a boulder rolling down a hill. Unstoppable!"
        ru = "Этот персонаж подобен валуну, скатывающемуся по склону, его не остановить!"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Will cause you to lose all stacks of " + ::Reforged.NestedTooltips.getNestedPerkName(this))
        mode = "pattern"
        en = "Will cause you to lose all stacks of <link:tag>"
        ru = "Персонаж потеряет все уровни эффекта от навыка <link>"
    }
    // FILE: scripts/skills/perks/perk_rf_vanquisher.nut
    {
        en = "Having just killed an opponent, this character is eager to take on another one!"
        ru = "Убив одного противника, этот персонаж сразу же жаждет сразиться с другим!"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("The next skill used costs " + ::MSU.Text.colorPositive("half") + " [Action Points|Concept.ActionPoints]")
        mode = "pattern"
        en = "The next skill used costs <o:tag>half<c:tag> [Action Points|Concept.ActionPoints]"
        ru = "Следующее использованное персонажем умение затратит только <o>половину<c> [ОД|Concept.ActionPoints]"
    }
    {
        en = "Will expire upon taking any action other than a skill usage"
        ru = "Действие эффекта заканчивается при выполнении любого действия, кроме использования умения"
    }
    // FILE: scripts/skills/perks/perk_rf_vengeful_spite.nut
    {
        en = "This character deals increasingly more damage as allies die nearby."
        ru = "Этот персонаж наносит увеличенный урон за каждого погибшего неподалёку союзника."
    }
    // FILE: scripts/skills/perks/perk_rf_vigilant.nut
    {
        en = "This character's eye is keen, his movements keener. Gain a portion of unspent [Action Points|Concept.ActionPoints] from the previous [turn|Concept.Turn]."
        ru = "Этот персонаж обладает зорким взглядом и отточенными движениями. Часть оставшихся у персонажа [ОД|Concept.ActionPoints] после завершения [хода|Concept.Turn] перейдёт в следующий."
    }
    // FILE: scripts/skills/perks/perk_rf_vigorous_assault.nut
    {
        en = "The momentum of this character's movement lends to an easier and faster attack."
        ru = "Ловкие движения этого персонажа помогают облегчить и ускорить его удары."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("The next attack costs " + ::MSU.Text.colorizeValue(actionPointCostModifier, {AddSign = true, InvertColor = true}) + " [Action Point(s)|Concept.ActionPoints]")
        mode = "pattern"
        en = "The next attack costs <v:val_tag> [Action Point(s)|Concept.ActionPoints]"
        ru = "Следующая атака затратит <v> [ОД|Concept.ActionPoints]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("The next attack builds up " + ::MSU.Text.colorizeMultWithText(this.getFatigueCostMultMult(), {InvertColor = true}) + " [Fatigue|Concept.Fatigue]")
        mode = "pattern"
        en = "The next attack builds up <v:val_tag> <w:word> [Fatigue|Concept.Fatigue]"
        ru = "Следующая атака затратит на <v> <w:t?> [выносливости|Concept.Fatigue]"
    }
    {
        en = "Will expire upon [waiting|Concept.Wait] or ending the [turn|Concept.Turn], using any skill, or swapping any item except to/from a throwing weapon"
        ru = "Действие эффекта заканчивается при использовании любых умений, после [ожидания|Concept.Wait] или завершения [хода|Concept.Turn], при смене любого предмета, за исключением метательного оружия"
    }
    // FILE: scripts/skills/perks/perk_rf_weapon_master.nut
    {
        en = "This character is skilled in the use of various weapons."
        ru = "Этот персонаж мастерски овладел различными видами оружия."
    }
    // FILE: scripts/skills/perks/perk_rf_whirling_death.nut
    {
        en = "This character's attacks are like a whirlwind, making it very dangerous to be near them."
        ru = "Атаки этого персонажа похожи на вихрь, поэтому находиться рядом с ним очень опасно."
    }
    {
        en = "Will expire upon swapping your weapon!"
        ru = "Действие эффекта заканчивается при смене оружия!"
    }
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_user) + " has " + this.m.Name);
        mode = "pattern"
        en = "<who:str_tag> has Whirling Death"
        ru = "<who> под эффектом 'Вихрь смерти'"
    }
    // FILE: scripts/skills/racial/rf_draugr_racial.nut
    {
        en = "This character is a Barrowkin."
        ru = "Этот персонаж - курганник."
    }
    {
        // text = ::MSU.Text.colorizeMultWithText(this.m.DamageMult_Burning, {InvertColor = true}) + " burning damage received"
        mode = "pattern"
        en = "<v:val_tag> <w:word> burning damage received"
        ru = "Получает на <v> <w:t?> урона от огня"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Receive " + ::MSU.Text.colorizePct(this.m.DamageReductionPerMoraleState) + " less melee damage per [morale|Concept.Morale] state the attacker is below Steady")
        mode = "pattern"
        en = "Receive <v:val_tag> less melee damage per [morale|Concept.Morale] state the attacker is below Steady"
        ru = "Получает на <v> меньше урона в ближнем бою за каждое состояние [боевого духа|Concept.Morale] атакующего ниже уравновешенного"
    }
    {
        en = "Not affected by [Fatigue|Concept.Fatigue]"
        ru = "Не подвержен [усталости|Concept.Fatigue]"
    }
    {
        en = "Immune to poison"
        ru = "Невосприимчив к яду"
    }
    // FILE: scripts/skills/racial/rf_goblin_racial.nut
    {
        en = "This character is a goblin."
        ru = "Этот персонаж - гоблин."
    }
    {
        en = "The range of [$ $|Skill+throw_net] is increased by 1 up to a maximum of 3 tiles"
        ru = "Дальность действия умения [Бросок сети|Skill+throw_net] увеличен на 1, вплоть до максимума в 3 клетки."
    }
    // FILE: scripts/skills/racial/rf_goblin_wolfrider_racial.nut
    {
        en = "Riding a Wolf"
        ru = "Верхом на волке"
    }
    {
        en = "This character is riding a wolf, which makes using weapons a little harder than usual."
        ru = "Этот персонаж оседлал волка, из-за чего ему стало сложнее использовать оружие."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Weapon skills cost " + ::MSU.Text.colorNegative("+1") + " [Action Point|Concept.ActionPoints]")
        mode = "pattern"
        en = "Weapon skills cost <v:val_tag> [Action Point|Concept.ActionPoints]"
        ru = "<v> [ОД|Concept.ActionPoints] к затратам умений оружия"
    }
    // FILE: scripts/skills/racial/rf_orc_racial.nut
    {
        en = "This character is an orc."
        ru = "Этот персонаж - орк."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("The [threshold|Concept.InjuryThreshold] to sustain [injuries|Concept.InjuryTemporary] on getting hit is increased by " + ::MSU.Text.colorPositive("25%"))
        mode = "pattern"
        en = "The [threshold|Concept.InjuryThreshold] to sustain [injuries|Concept.InjuryTemporary] on getting hit is increased by <v:val_tag>"
        ru = "[Порог|Concept.InjuryThreshold] получения [травм|Concept.InjuryTemporary] у этого персонажа выше на <v>"
    }
    // FILE: scripts/skills/racial/rf_zombie_racial.nut
    {
        en = "Wiederganger"
        ru = "Восставший"
    }
    {
        en = "This character is a wiederganger."
        ru = "Этот персонаж - восставший мертвец."
    }
    {
        en = "Build no [Fatigue|Concept.Fatigue]"
        ru = "Не [устаёт|Concept.Fatigue]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Build up " + ::MSU.Text.colorizeMult(this.m.FatigueEffectMult, {InvertColor = true}) + " less [Fatigue|Concept.Fatigue]")
        mode = "pattern"
        en = "Build up <v:val_tag> less [Fatigue|Concept.Fatigue]"
        ru = "Расходует на <v> меньше [выносливости|Concept.Fatigue]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Inflict " + ::MSU.Text.color(::Const.UI.Color.DamageValue, bonusFatiguePerHit) + " extra [Fatigue|Concept.Fatigue] on a hit")
        mode = "pattern"
        en = "Inflict <v:val_tag> extra [Fatigue|Concept.Fatigue] on a hit"
        ru = "При попадании дополнительно отнимает <v> [выносливости|Concept.Fatigue]"
    }
    {
        en = "Humans killed by you will rise as Wiedergangers after some time"
        ru = "Убитые данным персонажем люди через некоторое время станут восставшими мертвецами."
    }
    {
        en = "Not affected by nighttime penalties"
        ru = "Не подвержен ночным штрафам"
    }
    // FILE: scripts/skills/special/rf_direct_damage_limiter.nut
    // en = ", with a <::MSU.Text.colorPositive(this.m.FullArmorIgnoreChance + %)> chance of completely ignoring armor"
    // FILE: scripts/skills/special/rf_inspiring_presence_buff_effect.nut
    {
        en = "Feeling Inspired"
        ru = "Вдохновлён"
    }
    {
        en = "This character started the turn in the presence of a highly inspiring character!"
        ru = "Этот персонаж начал ход в присутствии очень вдохновляющего персонажа!"
    }
    {
        // text = ::MSU.Text.colorPositive("+" + this.m.BonusActionPoints) + " Action Points"
        mode = "pattern"
        en = "<v:val_tag> Action Points"
        ru = "<v> к ОД"
    }
    // FILE: scripts/skills/special/rf_naked.nut
    {
        en = "Naked"
        ru = "Голый"
    }
    {
        en = "This character's private parts are fully exposed, making it a rather nervous situation to be in."
        ru = "Части тела этого персонажа полностью обнажены, что делает ситуацию довольно неловкой."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorizeMultWithText(this.m.BraveryMult) + " [Resolve|Concept.Bravery]" + (::Tactical.isActive() ? "" : " during battle"))
        mode = "pattern"
        en = "<v:val_tag> <w:word> [Resolve|Concept.Bravery] during battle"
        ru = "<w:fs><v> к [решимости|Concept.Bravery] во время боя"
    }
    {
        en = "The following backgrounds are unaffected: "
        ru = "Эффект не влияет на следующие предыстории:"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Suffers no penalties from " + ::Reforged.NestedTooltips.getNestedSkillName(this))
        mode = "pattern"
        en = "Suffers no penalties from <link:tag>"
        ru = "Не получает штрафов от умения <link>"
    }
    // FILE: scripts/skills/special/rf_polearm_adjacency.nut
    {
        en = "Crowded"
        ru = "Стеснён"
    }
    {
        en = "Long range melee weapons are harder to use in a crowded environment. When using such weapons, any melee attack with a base range of 2 or more tiles may have its hitchance reduced."
        ru = "Оружие ближнего боя с дальностью атаки в 2 клетки сложнее использовать в тесном строю. При использовании такого оружия шанс попадания может быть снижен."
    }
    {  // noqa: unmatched
        // local numIgnoreString = this.m.NumEnemiesToIgnore == 0 ? "" : " excluding " + this.m.NumEnemiesToIgnore + " enemies";
        mode = "pattern"
        en = "<v:val_tag> chance to hit per adjacent enemy with lower [Reach|Concept.Reach] than you excluding <n:int> enemies"
        ru = "<v> к шансу попасть за каждого врага рядом с [досягаемостью|Concept.Reach] меньше, чем у персонажа, не считая <n>"
    }
    // en = " excluding <this.m.NumEnemiesToIgnore> enemies"
    {  // noqa: unmatched
        // text = ::Reforged.Mod.Tooltips.parseString(format("%s chance to hit per adjacent enemy with lower [Reach|Concept.Reach] than you%s", ::MSU.Text.colorizeValue(this.m.MeleeSkillModifierPerEnemy, {AddSign = true, AddPercent = true}), numIgnoreString))
        mode = "pattern"
        en = "<v:val_tag> chance to hit per adjacent enemy with lower [Reach|Concept.Reach] than you"
        ru = "<v> к шансу попасть за каждого врага рядом с [досягаемостью|Concept.Reach] меньше, чем у персонажа"
    }
    // en = "<::MSU.Text.colorizeValue(this.m.MeleeSkillModifierPerEnemy, {AddSign=true, AddPercent=true})> chance to hit per adjacent enemy with lower [Reach|Concept.Reach] than you<numIgnoreString>"
    {  // noqa: unmatched
        // local numIgnoreString = this.m.NumAlliesToIgnore == 0 ? "" : " excluding " + this.m.NumAlliesToIgnore + " allies";
        mode = "pattern"
        en = "<v:val_tag> chance to hit per adjacent ally excluding <n:int> allies"
        ru = "<v> к шансу попасть за каждого союзника рядом, не считая <n>"
    }
    // en = " excluding <this.m.NumAlliesToIgnore> allies"
    {  // noqa: unmatched
        // text = ::Reforged.Mod.Tooltips.parseString(format("%s chance to hit per adjacent ally%s", ::MSU.Text.colorizeValue(this.m.MeleeSkillModifierPerAlly, {AddSign = true, AddPercent = true}), numIgnoreString))
        mode = "pattern"
        en = "<v:val_tag> chance to hit per adjacent ally"
        ru = "<v> к шансу попасть за каждого союзника рядом"
    }
    // en = "<::MSU.Text.colorizeValue(this.m.MeleeSkillModifierPerAlly, {AddSign=true, AddPercent=true})> chance to hit per adjacent ally<numIgnoreString>"
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Can be affected by " + ::Reforged.NestedTooltips.getNestedSkillName(this))
        mode = "pattern"
        en = "Can be affected by <link:tag>"
        ru = "Может быть подвержен умению <link>"
    }
    // FILE: scripts/skills/special/rf_reach.nut
    {
        en = " (Irrelevant)"
        ru = " (Неактуально)"
    }
    {
        // text = "Current Reach: " + this.getContainer().getActor().getCurrentProperties().getReach()
        mode = "pattern"
        en = "Current Reach: <n:int>"
        ru = "Текущая досягаемость: <n>"
    }
    {
        // text = ::MSU.Text.colorizeValue(this.m.CurrBonus, {AddPercent = true}) + (this.m.CurrBonus > 0 ? " Reach Advantage" : " Reach Disadvantage")
        mode = "pattern"
        en = "<v:val_tag> Reach Advantage"
        ru = "<v> преимущество досягаемости"
    }
    {
        // text = ::MSU.Text.colorizeValue(this.m.CurrBonus, {AddPercent = true}) + (this.m.CurrBonus > 0 ? " Reach Advantage" : " Reach Disadvantage")
        mode = "pattern"
        en = "<v:val_tag> Reach Disadvantage"
        ru = "<v> недостаток досягаемости"
    }
    {
        en = "Too big to be [netted|Skill+net_effect]"
        ru = "Слишком большой, чтобы быть [пойманным в сеть|Skill+net_effect]"
    }
    // FILE: scripts/skills/special/rf_undead_injury_receiver.nut
    {  // noqa: unmatched
        // entry.text = ::Reforged.Mod.Tooltips.parseString(format("%s [threshold|Concept.InjuryThreshold] to receive [injuries|Concept.InjuryTemporary]", ::MSU.Text.colorizeMultWithText(this.m.ThresholdToReceiveInjuryMult, {Text = ["higher", "lower"]})))
        mode = "pattern"
        en = "<v:val_tag> <w:word> [threshold|Concept.InjuryThreshold] to receive [injuries|Concept.InjuryTemporary]"
        ru = "[Порог|Concept.InjuryThreshold] для получения [травм|Concept.InjuryTemporary] на <v> <w:t?>"
    }
    // en = "<::MSU.Text.colorizeMultWithText(this.m.ThresholdToReceiveInjuryMult, {Text=[higher, lower]})> [threshold|Concept.InjuryThreshold] to receive [injuries|Concept.InjuryTemporary]"
]
::Rosetta.add(rosetta, pairs);
::Rosetta.add(rosetta, ">=0.10.1", [
    // en = "UnitBlock.RF.NorthernSlave"
    {
        en = "{I keep hearing talk | Some traveller mentioned something | Some pilgrim mentioned something} about %legendaryLocationAdjectiveWithArticle% {place | location} {%direction% from here | %distance% from here %terrain%}."
        ru = "{Я постоянно слышу разговоры | Какой-то путник упоминал | Один паломник рассказывал}, что {к %direction% отсюда | %distance% отсюда, %terrain%} находится %legendaryLocationAdjective% место."
    }
    {
        en = "{An explorer | A cartographer} just recently came by, said he found {%legendaryLocationAdjectiveWithArticle% | some %legendaryLocationAdjective%} {place | location} %distance% from here {that he | } {called | named} %location%. If only some more details slipped out of his mouth..."
        ru = "Проходивший недавно {исследователь | картограф} упоминал, что обнаружил %legendaryLocationAdjective% место, %distance% отсюда, {он называл его | оно, кажется, называется} %location%. Если бы только из его уст прозвучало больше подробностей..."
    }
    {
        en = "Just {the other day | yesterday | this morning} a drunk guy {was talking | came up} to me, said he {discovered | found | stumbled upon} {a | some} {place | location} called %location% on one of his adventures. First he claimed it was {%direction%, then he corrected himself saying it was %wrongDirection% | %wrongDirection%, then he corrected himself saying it was %direction%}. In the end he {insisted | swore} on it being {%direction% | %wrongDirection%}."
        ru = "{На днях | Вчера | Утром} ко мне подошёл пьяный парень и рассказал, что во время одной из пьянок он {открыл | нашёл | наткнулся на} место под названием %location%. Сначала он уверял, что оно {к %direction% отсюда, потом вдруг сказал, что на самом деле оно к %wrongDirection% | к %wrongDirection% отсюда, потом вдруг сказал, что на самом деле оно к %direction%}. В конце концов он {настаивал | клялся}, что это всё же {к %direction% отсюда | к %wrongDirection% отсюда}."
    }
    {
        en = "{Some | %randomname%'s} kid told me {this | a} story {the other day | yesterday | this morning}. It was about {a | some} {place | location} {he calls | called} %location%. He told me it's supposed to be {%distance% | %wrongDistance%} to the {%direction% | %wrongDirection%} from here, {%terrain% | %wrongTerrain%}. You {know, I think that story is | believe any of this? Me neither, it's} a load of {horse | horse | horse | horse | unhold} shit."
        ru = "{Какой-то мальчишка рассказал мне | %randomname%, сирота, рассказал мне} {на днях | вчера | сегодня утром} историю. Он говорил про место, {под названием | что называется} %location%. А ещё сказал, что оно расположено {%distance% отсюда | %wrongDistance% отсюда}, к {%direction% | %wrongDirection%}, {%terrain% | %wrongTerrain%}. {Знаешь, я думаю, что эта история | Веришь? Думаю это} просто {лошадиное | ослиное | собачье | ведьминское | троллье} дерьмо."
    }
    {
        // "[$ $|Skill+crush_armor] and [$ $|Skill+demolish_armor_skill] inflict " + ::MSU.Text.colorPositive("33%") + " more damage against armor and apply the [$ $|Skill+rf_dented_armor_effect] effect on hitting an armor piece with at least " + ::MSU.Text.colorNegative("210") + " maximum durability.",
        mode = "pattern"
        en = "[$ $|Skill+crush_armor] and [$ $|Skill+demolish_armor_skill] inflict <v:val_tag> more damage against armor and apply the [$ $|Skill+rf_dented_armor_effect] effect on hitting an armor piece with at least <d:val_tag> maximum durability."
        ru = "Умения [Пробить броню|Skill+crush_armor] и [Расколоть броню|Skill+demolish_armor_skill] наносят на <v> больше урона броне и накладывают эффект [Помятая броня|Skill+rf_dented_armor_effect], если у поражённой брони или шлема максимальная прочность не меньше <d>."
    }
    {
        en = "Unlocks the [$ $|Skill+rf_blitzkrieg_skill] skill which allows you and members of your company to gain the [$ $|Skill+adrenaline_effect] effect."
        ru = "Становится доступным умение [Быстрое наступление|Skill+rf_blitzkrieg_skill], которое даёт эффект [Адреналин|Skill+adrenaline_effect] персонажу и членам отряда."
    }
    {
        en = "Unlocks the [$ $|Skill+rf_command_skill] skill which allows you to move allies forward in the turn order."
        ru = "Становится доступным умение [Приказ|Skill+rf_command_skill], которое позволяет сдвигать ход союзников к началу очерёдности."
    }
    {
        // "During your [turn|Concept.Turn], after a successful attack against a target, all subsequent attacks have a " + ::MSU.Text.colorNegative("33%") + " reduced [threshold|Concept.InjuryThreshold] to inflict [injury|Concept.InjuryTemporary] and will inflict [$ $|Skill+bleeding_effect]. If any of the attacks inflicted an [injury|Concept.InjuryTemporary], the attacks inflict additional [$ $|Skill+bleeding_effect].",
        mode = "pattern"
        en = "During your [turn|Concept.Turn], after a successful attack against a target, all subsequent attacks have a <v:val_tag> reduced [threshold|Concept.InjuryThreshold] to inflict [injury|Concept.InjuryTemporary] and will inflict [$ $|Skill+bleeding_effect]. If any of the attacks inflicted an [injury|Concept.InjuryTemporary], the attacks inflict additional [$ $|Skill+bleeding_effect]."
        ru = "Во время [хода|Concept.Turn] персонажа после успешной атаки по цели, все последующие удары имеют сниженный на <v> [порог|Concept.InjuryThreshold] нанесения [травм|Concept.InjuryTemporary] и наносят эффект [Кровотечение|Skill+bleeding_effect]. Если любая из атак нанесла противнику [травму|Concept.InjuryTemporary], то последующие атаки наносят дополнительное [Кровотечение|Skill+bleeding_effect]."
    }
    {
        // "Successful attacks have a " + ::MSU.Text.colorPositive("66%") + " chance to apply the [$ $|Skill+rf_dented_armor_effect] effect on hitting an armor piece with at least " + ::MSU.Text.colorNegative("210") + " maximum durability."
        mode = "pattern"
        en = "Successful attacks have a <v:val_tag> chance to apply the [$ $|Skill+rf_dented_armor_effect] effect on hitting an armor piece with at least <d:val_tag> maximum durability."
        ru = "Успешные атаки с шансом <v> накладывают эффект [Помятая броня|Skill+rf_dented_armor_effect], если у поражённой брони или шлема максимальная прочность не меньше <d>."
    }
    {
        en = "Two-Handed Melee Weapon"
        ru = "Двуручное оружие ближнего боя"
    }
    {
        en = "Unlocks the [$ $|Skill+rf_follow_up_skill] skill which allows you to attack enemies who are hit by your allies' melee attacks during your allies' [turn|Concept.Turn]."
        ru = "Становится доступным умение [На подхвате|Skill+rf_follow_up_skill], позволяющее нанести удар врагу, по которому союзник попал в ближнем бою во время своего [хода|Concept.Turn]."
    }
    {
        // "Before [waiting|Concept.Wait] in a [round|Concept.Round], the first skill use that costs [Action Points|Concept.ActionPoints] refunds " + ::MSU.Text.colorPositive("half") + " of its [Action Point|Concept.ActionPoints] cost, rounded down.",
        mode = "pattern"
        en = "Before [waiting|Concept.Wait] in a [round|Concept.Round], the first skill use that costs [Action Points|Concept.ActionPoints] refunds <o:tag>half<c:tag> of its [Action Point|Concept.ActionPoints] cost, rounded down."
        ru = "Если персонаж не использовал [ожидание|Concept.Wait] в текущем [раунде|Concept.Round], то первое использование умения, затрачивающего [ОД|Concept.ActionPoints], вернёт <o>половину<c> затраченных [ОД|Concept.ActionPoints] с округлением вниз."
    }
    {
        // "When unarmed or wielding a melee weapon with up to 4 [Reach|Concept.Reach] and ending your movement next to a [surrounded|Concept.Surrounding] enemy, the next attack against that enemy deals " + ::MSU.Text.colorPositive("25%") + " more damage and " + ::MSU.Text.colorPositive("+20%") + " damage ignoring armor. This bonus expires upon taking any action other than an attack."
        mode = "pattern"
        en = "When unarmed or wielding a melee weapon with up to 4 [Reach|Concept.Reach] and ending your movement next to a [surrounded|Concept.Surrounding] enemy, the next attack against that enemy deals <v:val_tag> more damage and <v2:val_tag> damage ignoring armor. This bonus expires upon taking any action other than an attack."
        ru = "Если персонаж безоружен или держит оружие ближнего боя с [досягаемостью|Concept.Reach] не больше 4 и закончил перемещение рядом с [окружённым|Concept.Surrounding] врагом, то следующая атака по этому врагу наносит на <v> больше урона и <v2> урона, игнорирующего броню. Бонус пропадает при любом действии, кроме атаки."
    }
    {
        // "Gain " + ::MSU.Text.colorPositive("+25%") + " chance to hit the head at a distance of up to 2 tiles. For every tile beyond that, this bonus is reduced by " + ::MSU.Text.colorNegative("-5%") + ".",
        mode = "pattern"
        en = "Gain <v:val_tag> chance to hit the head at a distance of up to 2 tiles. For every tile beyond that, this bonus is reduced by <v2:val_tag>."
        ru = "<v> к шансу попасть в голову на расстоянии до 2 клеток. За каждую следующую клетку этот бонус меняется на <v2>."
    }
    {
        // "If you have not moved from your position or swapped an item during your [turn|Concept.Turn], ranged attacks from crossbows have " + ::MSU.Text.colorPositive("+10%") + " armor penetration and those from firearms have " + ::MSU.Text.colorPositive("+10%") + " chance to hit."
        mode = "pattern"
        en = "If you have not moved from your position or swapped an item during your [turn|Concept.Turn], ranged attacks from crossbows have <v:val_tag> armor penetration and those from firearms have <v2:val_tag> chance to hit."
        ru = "Если персонаж не двигался с места и не менял предметы во время своего [хода|Concept.Turn], то атаки из арбалетов получат <v> к урону, проходящему сквозь броню, а из пищалей <v2> к шансу на попадание."
    }
    {
        // "Your [Ranged Skill|Concept.RangeSkill] counts as " + ::MSU.Text.colorPositive("halved") + " for attacks against allies, reducing the chance of friendly fire."
        mode = "pattern"
        en = "Your [Ranged Skill|Concept.RangeSkill] counts as <o:tag>halved<c:tag> for attacks against allies, reducing the chance of friendly fire."
        ru = "При атаках по союзникам [навык дальнего боя|Concept.RangeSkill] персонажа считается <o>вдвое<c> меньшим, и шанс попасть по своим ниже."
    }
    {
        en = "All stacks are lost if you end your [turn|Concept.Turn] with more than half of your [Action Points|Concept.ActionPoints] remaining, use [Wait|Concept.Wait] or [$ $|Skill+recover_skill], get [$ $|Skill+stunned_effect], rooted or [$ $|Skill+staggered_effect], or start [fleeing|Concept.Morale]."
        ru = "Все уровни эффекта теряются, если персонаж заканчивает свой [ход|Concept.Turn] более чем с половиной [ОД|Concept.ActionPoints], после [ожидания|Concept.Wait] или умения [Передышка|Skill+recover_skill], после [оглушения|Skill+stunned_effect], [обездвиживания|Skill+rooted_effect] или [ошеломления|Skill+staggered_effect], а также при [бегстве|Concept.Morale]."
    }
    {
        // "Whenever a member of your company dies adjacent to you, gain a stacking " + ::MSU.Text.colorPositive("5%") + " increased damage for the remainder of the combat."
        mode = "pattern"
        en = "Whenever a member of your company dies adjacent to you, gain a stacking <v:val_tag> increased damage for the remainder of the combat."
        ru = "Персонаж получает суммирующееся увеличение наносимого урона <v> до конца боя, когда рядом с ним погибает член отряда."
    }
    {
        en = "Only works for weapon [perk|Concept.Perk] groups that are in your [perk|Concept.Perk] tree."
        ru = "Действует только для тех групп [навыков|Concept.Perk] оружия, которые есть в дереве [навыков|Concept.Perk] персонажа."
    }
    {
        en = "Successful melee attacks apply the [$ $|Skill+rf_worn_down_effect] effect on the target."
        ru = "Успешные атаки ближнего боя накладывают на цель эффект [Измотан|Skill+rf_worn_down_effect]."
    }
    // en = "<prefix>Not scheduling due to navigator already traveling -- Caller: <info.Skill.ClassName>.<info.Func> (<info.Src> : <info.Line>), Callback: <info.Callback>"
    // en = "<prefix>Not scheduling due to navigator already traveling -- Caller: <split(info.Src, /).top()>.<info.Func> (<info.Src> : <info.Line>), Callback: <info.Callback>"
    {
        // entry.text = ::Reforged.Mod.Tooltips.parseString("Inflicts " + ::MSU.Text.colorDamage(this.m.BleedDamage / 5) + " stacks of [$ $|Skill+bleeding_effect]")
        plural = "v"
        en = "Inflicts <v:val_tag> stacks of [$ $|Skill+bleeding_effect]"
        n1 = "Накладывает <v> уровень эффекта [Кровотечение|Skill+bleeding_effect]"
        n2 = "Накладывает <v> уровня эффекта [Кровотечение|Skill+bleeding_effect]"
        n5 = "Накладывает <v> уровней эффекта [Кровотечение|Skill+bleeding_effect]"
    }
    {
        // text = "Chance to hit head " + ::MSU.Text.colorNegative(this.m.ChanceToHitHead + "%")
        mode = "pattern"
        en = "Chance to hit head <v:val_tag>"
        ru = "Шанс попасть в голову <v>"
    }
    {
        en = "Recovers armor, helmets and shields of your men even if they are broken"
        ru = "Чинит броню, шлемы и щиты ваших людей, даже если они сломаны"
    }
    {
        en = "Detonate a corpse or Flesh Cradle, destroying it in a gruesome explosion. The blast deals damage to any character standing on the corpse or on adjacent tiles, friend and foe alike, and leaves a lingering miasma on all affected tiles."
        ru = "Уничтожить труп или колыбель плоти с ужасающим взрывом. Взрыв наносит урон всем, кто стоит на трупе и на соседних клетках, и врагам, и союзникам, а также оставляет облако миазм на всех затронутых клетках."
    }
    // en = "ui/icons/special.png"
    // en = "<::Reforged.Mod.Tooltips.parseString(::Reforged.NestedTooltips.getNestedSkillImage(takeAim, entityId: + this.getContainer().getActor().getID()))>"
    {
        // text = takeAim == null ? "Can hit up to 6 targets" : "Can hit up to 9 targets at a distance of 2 tiles, or up to 6 targets at a greater distance"
        en = "Can hit up to 9 targets at a distance of 2 tiles, or up to 6 targets at a greater distance"
        ru = "Может задеть до 9 целей на расстоянии 2 клеток или до 6 целей на большем расстоянии"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Every enemy on the target tile and adjacent tiles receives a negative mental [morale check|Concept.Morale] with a " + ::MSU.Text.colorNegative(-15) + " penalty to [Resolve|Concept.Bravery]")
        mode = "pattern"
        en = "Every enemy on the target tile and adjacent tiles receives a negative mental [morale check|Concept.Morale] with a <v:val_tag> penalty to [Resolve|Concept.Bravery]"
        ru = "Каждый враг на выбранной и соседних клетках проходит ментальную [проверку на уменьшение боевого духа|Concept.Morale] со штрафом <v> к [решимости|Concept.Bravery]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Every affected enemy receives an additional mental [morale check|Concept.Morale] with a " + ::MSU.Text.colorNegative(-5) + " penalty to [Resolve|Concept.Bravery]. Failing the [morale check|Concept.Morale], the target gains the [$ $|Skill+horrified_effect] effect")
        mode = "pattern"
        en = "Every affected enemy receives an additional mental [morale check|Concept.Morale] with a <v:val_tag> penalty to [Resolve|Concept.Bravery]. Failing the [morale check|Concept.Morale], the target gains the [$ $|Skill+horrified_effect] effect"
        ru = "Каждый из них проходит дополнительную ментальную [проверку боевого духа|Concept.Morale] со штрафом <v> к [решимости|Concept.Bravery]. При провале [проверки|Concept.Morale] цель получает эффект [Охвачен ужасом|Skill+horrified_effect]"
    }
    {
        en = "Kills every adjacent enemy"
        ru = "Убивает всех врагов на соседних клетках"
    }
    {
        en = "A blunt melee attack that [dazes|Skill+dazed_effect] the target on hit if they are not immune to being [$ $|Skill+stunned_effect]."
        ru = "Дробящая атака ближнего боя, которая [выбивает дух|Skill+dazed_effect] из цели при попадании, если у неё нет невосприимчивости к [оглушению|Skill+stunned_effect]."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("All characters except the undead and those immune to poison receive " + ::MSU.Text.colorNegative(5) + " - " + ::MSU.Text.colorNegative(10) + " damage when they end their [turn|Concept.Turn] in the miasma")
        mode = "pattern"
        en = "All characters except the undead and those immune to poison receive <v:val_tag> - <v2:val_tag> damage when they end their [turn|Concept.Turn] in the miasma"
        ru = "Все персонажи, кроме нежити и невосприимчивых к яду, получают <v> - <v2> урона, когда заканчивают свой [ход|Concept.Turn] в облаке миазм"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Inflicts " + ::MSU.Text.colorDamage(25) + " - " + ::MSU.Text.colorDamage(30) + " damage that ignores armor, reduced by " + ::MSU.Text.colorDamage(1) + " for every " + ::MSU.Text.colorDamage(4) + " [Resolve|Concept.Bravery] of the target, down to a minimum of " + ::MSU.Text.colorDamage(5) + " - " + ::MSU.Text.colorDamage(10))
        mode = "pattern"
        en = "Inflicts <a:val_tag> - <b:val_tag> damage that ignores armor, reduced by <c:val_tag> for every <d:val_tag> [Resolve|Concept.Bravery] of the target, down to a minimum of <e:val_tag> - <f:val_tag>"
        ru = "Наносит <a> - <b> урона, игнорирующего броню: на <c> меньше за каждые <d> [решимости|Concept.Bravery] цели, но не меньше <e> - <f>"
    }
    {
        en = "Grants additional [Melee Defense|Concept.MeleeDefense] equal to that of the equipped shield for one [turn|Concept.Turn]"
        ru = "Даёт на один [ход|Concept.Turn] дополнительную [защиту в ближнем бою|Concept.MeleeDefense], равную такой же защите от щита"
    }
    {
        en = "Grants additional [Ranged Defense|Concept.RangeDefense] equal to that of the equipped shield for one [turn|Concept.Turn]"
        ru = "Даёт на один [ход|Concept.Turn] дополнительную [защиту в дальнем бою|Concept.RangeDefense], равную такой же защите от щита"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Grants another " + ::MSU.Text.colorPositive("+5") + " [Melee Defense|Concept.MeleeDefense] and [Ranged Defense|Concept.RangeDefense] for each adjacent ally also using Shieldwall, up to " + ::MSU.Text.colorPositive("+" + (5 * ::Const.Combat.ShieldWallMaxAllies)))
        mode = "pattern"
        en = "Grants another <v:val_tag> [Melee Defense|Concept.MeleeDefense] and [Ranged Defense|Concept.RangeDefense] for each adjacent ally also using Shieldwall, up to <m:val_tag>"
        ru = "Даёт ещё <v> к [защите в ближнем бою|Concept.MeleeDefense] и [защите в дальнем бою|Concept.RangeDefense] за каждого стоящего рядом союзника, также использующего 'Стену щитов', но не больше <m>"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Has a " + ::MSU.Text.colorNegative("100%") + " chance to [daze|Skill+dazed_effect] the target on a hit to the head")
        mode = "pattern"
        en = "Has a <v:val_tag> chance to [daze|Skill+dazed_effect] the target on a hit to the head"
        ru = "Имеет <v> шанс [выбить дух|Skill+dazed_effect] при попадании в голову цели"
    }
    {
        en = "A powerful piercing melee attack that strikes up to three targets in a line, friend and foe alike."
        ru = "Мощная колющая атака ближнего боя, поражающая до трёх целей в линию, и врагов, и союзников."
    }
    {
        en = "Slam your tail in a wide arc across three tiles, hitting friend and foe alike."
        ru = "Ударить хвостом по широкой дуге, накрыв три клетки: достанется и врагам, и союзникам."
    }
    {
        en = "Will randomly either [daze|Skill+dazed_effect], [stun|Skill+stunned_effect] or knock back each target hit"
        ru = "Каждой поражённой цели случайным образом либо [выбьет дух|Skill+dazed_effect], либо [оглушит|Skill+stunned_effect] её, либо отбросит"
    }
    // en = "one medium and two small <namePlural> adjacent to you"
    // en = "one small <name> adjacent to you"
    // en = "smaller <namePlural> adjacent to you: one medium and two small if you are large, one small if you are medium"
    {  // noqa: unmatched
        mode = "pattern"
        en = "Will reduce your size and spawn one medium and two small <who:str> adjacent to you"
        ru = "Уменьшает размер персонажа и порождает рядом одного среднего и двух маленьких <who:t?>"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "Will reduce your size and spawn one small <who:str> adjacent to you"
        ru = "Уменьшает размер персонажа и порождает рядом одного маленького: <who:t?>"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "Will reduce your size and spawn smaller <who:str> adjacent to you: one medium and two small if you are large, one small if you are medium"
        ru = "Уменьшает размер персонажа и порождает рядом <who:t?> поменьше: большой персонаж - одного среднего и двух маленьких, средний - одного маленького"
    }
    // en = "Will spawn <::Const.Strings.getArticle(name)><name> adjacent to the target"
    // en = "Will reduce your size and spawn <splitText>"
    {
        en = "Will [root|Skill+rooted_effect] the target upon a successful [attack of opportunity|Concept.ZoneOfControl]"
        ru = "При успешной атаке в [зоне контроля|Concept.ZoneOfControl] цель получает эффект [обездвижен|Skill+rooted_effect]"
    }
    {
        en = "After growing once / twice:"
        ru = "После первого / второго увеличения:"
    }
    // en = "[Hitpoints|Concept.Hitpoints]"
    // en = "[Melee Skill|Concept.MeleeSkill]"
    // en = "[Melee Defense|Concept.MeleeDefense]"
    // en = "[Ranged Defense|Concept.RangeDefense]"
    // en = "Minimum Damage"
    // en = "Maximum Damage"
    // en = "[Initiative|Concept.Initiative]"
    {  // noqa: unmatched
        mode = "pattern"
        en = "<a:val_tag> / <b:val_tag> [Hitpoints|Concept.Hitpoints]"
        ru = "<a> / <b> к [ОЗ|Concept.Hitpoints]"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "<a:val_tag> / <b:val_tag> [Melee Skill|Concept.MeleeSkill]"
        ru = "<a> / <b> к [навыку ближнего боя|Concept.MeleeSkill]"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "<a:val_tag> / <b:val_tag> [Melee Defense|Concept.MeleeDefense]"
        ru = "<a> / <b> к [защите в ближнем бою|Concept.MeleeDefense]"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "<a:val_tag> / <b:val_tag> [Ranged Defense|Concept.RangeDefense]"
        ru = "<a> / <b> к [защите в дальнем бою|Concept.RangeDefense]"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "<a:val_tag> / <b:val_tag> [Resolve|Concept.Bravery]"
        ru = "<a> / <b> к [решимости|Concept.Bravery]"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "<a:val_tag> / <b:val_tag> Minimum Damage"
        ru = "<a> / <b> к минимальному урону"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "<a:val_tag> / <b:val_tag> Maximum Damage"
        ru = "<a> / <b> к максимальному урону"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "<a:val_tag> / <b:val_tag> [Initiative|Concept.Initiative]"
        ru = "<a> / <b> к [инициативе|Concept.Initiative]"
    }
    {
        en = "Gain additional [Melee Defense|Concept.MeleeDefense] equal to that of the equipped shield"
        ru = "Даёт дополнительную [защиту в ближнем бою|Concept.MeleeDefense], равную такой же защите от щита"
    }
    {
        en = "Gain additional [Ranged Defense|Concept.RangeDefense] equal to that of the equipped shield"
        ru = "Даёт дополнительную [защиту в дальнем бою|Concept.RangeDefense], равную такой же защите от щита"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Gain another " + ::MSU.Text.colorPositive("+5") + " [Melee Defense|Concept.MeleeDefense] and [Ranged Defense|Concept.RangeDefense] for each adjacent ally also using Shieldwall, up to " + ::MSU.Text.colorPositive("+" + (5 * ::Const.Combat.ShieldWallMaxAllies)))
        mode = "pattern"
        en = "Gain another <v:val_tag> [Melee Defense|Concept.MeleeDefense] and [Ranged Defense|Concept.RangeDefense] for each adjacent ally also using Shieldwall, up to <m:val_tag>"
        ru = "Ещё <v> к [защите в ближнем бою|Concept.MeleeDefense] и [защите в дальнем бою|Concept.RangeDefense] за каждого стоящего рядом союзника, также использующего 'Стену щитов', но не больше <m>"
    }
    // en = "Will expire upon switching your weapon or moving more than <maxTilesAllowed> tile(s)"
    {
        // text = "Will expire upon switching your weapon or moving" + (maxTilesAllowed == 0 ? "" : " more than " + maxTilesAllowed + " tile(s)")
        plural = "n"
        en = "Will expire upon switching your weapon or moving more than <n:int> tile(s)"
        n1 = "Пропадёт при смене оружия или перемещении дальше чем на <n> клетку"
        n2 = "Пропадёт при смене оружия или перемещении дальше чем на <n> клетки"
        n5 = "Пропадёт при смене оружия или перемещении дальше чем на <n> клеток"
    }
    {
        // return ::Reforged.Mod.Tooltips.parseString("Upon receiving the next killing blow, this character will survive with " + ::MSU.Text.colorPositive(this.m.MinHP + "-" + this.m.MaxHP) + " [Hitpoints|Concept.Hitpoints], all damage over time [effects|Concept.StatusEffect] will be removed, and [Melee Defense|Concept.MeleeDefense], [Ranged Defense|Concept.RangeDefense], [Resolve|Concept.Bravery] and [Initiative|Concept.Initiative] will be increased until the start of their next [turn|Concept.Turn].");
        mode = "pattern"
        en = "Upon receiving the next killing blow, this character will survive with <v:str_tag> [Hitpoints|Concept.Hitpoints], all damage over time [effects|Concept.StatusEffect] will be removed, and [Melee Defense|Concept.MeleeDefense], [Ranged Defense|Concept.RangeDefense], [Resolve|Concept.Bravery] and [Initiative|Concept.Initiative] will be increased until the start of their next [turn|Concept.Turn]."
        ru = "Получив следующий добивающий удар, этот персонаж выживет с <v> [ОЗ|Concept.Hitpoints]. Все [эффекты|Concept.StatusEffect], наносящие урон со временем, при этом пропадут, а его [защита в ближнем бою|Concept.MeleeDefense], [защита в дальнем бою|Concept.RangeDefense], [решимость|Concept.Bravery] и [инициатива|Concept.Initiative] увеличатся до начала следующего [хода|Concept.Turn] персонажа."
    }
    {
        // entry.text = "Deal " + ::MSU.Text.colorPositive("+15%") + " Melee Damage on a hit to the head";
        mode = "pattern"
        en = "Deal <v:val_tag> Melee Damage on a hit to the head"
        ru = "<v> к урону в ближнем бою при попадании в голову"
    }
    {
        en = "When you reach the negotiation screen of a contract in a settlement, auto-negotiate it this many times for more payment. This process will stop as soon as the employer rejects a negotiation attempt (i.e. did not increase his offer), or the negotiations fail."
        ru = "При открытии переговоров по контракту в поселении автоматически торговаться столько раз ради большей оплаты. Процесс остановится, как только заказчик откажет (то есть не повысит цену) или переговоры провалятся."
    }
    {
        en = "In the tooltip during movement preview, opponents that your character cannot attack and whose predicted chance to hit him is equal to this or less are collapsed into a single tooltip entry."
        ru = "Противники, которых персонаж не может атаковать и чей шанс попасть по нему не больше этого, сворачиваются в подсказке при предпросмотре перемещения в одну строку."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Reach is a depiction of how far a character\'s attacks can reach, making melee combat easier against targets with shorter reach.\n\n[Melee skill|Concept.MeleeSkill] is increased when attacking opponents with shorter reach, and reduced against opponents with longer reach. Reach has diminishing returns, starting at " + ::Reforged.Reach.BonusPerReach + " and dropping by 1 to a minimum of 1. It only applies when attacking a target adjacent to you or up to 2 tiles away with nothing between you and the target.\n\nAfter a successful hit, the target\'s [Reach Advantage|Concept.ReachAdvantage] is lost until the attacker misses, swaps an item, waits or ends their turn.\n\nShields can negate some or all of the target\'s [Reach Advantage|Concept.ReachAdvantage]. Characters who are rooted have their Reach halved. Those without a melee attack have no Reach.")
        mode = "pattern"
        en = "Reach is a depiction of how far a character's attacks can reach, making melee combat easier against targets with shorter reach.\n\n[Melee skill|Concept.MeleeSkill] is increased when attacking opponents with shorter reach, and reduced against opponents with longer reach. Reach has diminishing returns, starting at <n:int> and dropping by 1 to a minimum of 1. It only applies when attacking a target adjacent to you or up to 2 tiles away with nothing between you and the target.\n\nAfter a successful hit, the target's [Reach Advantage|Concept.ReachAdvantage] is lost until the attacker misses, swaps an item, waits or ends their turn.\n\nShields can negate some or all of the target's [Reach Advantage|Concept.ReachAdvantage]. Characters who are rooted have their Reach halved. Those without a melee attack have no Reach."
        ru = "Досягаемость показывает, насколько далеко персонаж достаёт атаками: в ближнем бою легче сражаться с тем, у кого она меньше.\n\n[Навык ближнего боя|Concept.MeleeSkill] увеличивается при атаке противников с меньшей досягаемостью и уменьшается при атаке противников с большей. Каждое следующее очко разницы даёт меньше предыдущего: первое <n>, дальше на 1 меньше, вплоть до 1. Учитывается только при атаке цели на соседней клетке или в 2 клетках, если между ней и персонажем ничего нет.\n\nПосле успешного попадания цель теряет [преимущество досягаемости|Concept.ReachAdvantage], пока атакующий не промахнётся, не сменит предмет, не выберет ожидание или не закончит ход.\n\nЩиты могут свести на нет часть или всё [преимущество досягаемости|Concept.ReachAdvantage] цели. У обездвиженных персонажей досягаемость вдвое меньше. Без атаки ближнего боя нет и досягаемости."
    }
    // en = "Item+<equippedItem.ClassName>,itemId:<equippedItem.getInstanceID()>,itemOwner:entity,entityId:<_data.entityId>"
    {
        en = "The barrows give way to stonework as you approach the crypt, its entrance cut deep into the earth and sealed with slabs etched in symbols worn nearly smooth. This was no common grave. The air around it is colder still, heavy with the weight of time and remembrance, and your men fall quiet as if instinct demands it.\n\nFrom within comes the chant, steady and unbroken, echoing through stone corridors meant to carry it, rising and falling in a cadence that feels practiced beyond memory. The voice sends a dreadful chill down your spine, gnawing at any courage you thought you might have had. Moments later, the ground around the crypt stirs, and the dead answer, rising from their cold slumber.\n\nThen you feel it: a presence deeper within. This place was built for one who mattered, a forgotten hero whose name once carried weight enough to warrant stone walls and sealed doors. %randombrother% mutters that men are not laid in crypts like this unless they earned it in blood and battle. If the stories are even half true, the place will be full of arms and treasure worth killing for. The question is, are they worth dying for?"
        ru = "Курганы уступают место каменной кладке, когда вы приближаетесь к крипте. Её вход уходит глубоко в землю, он запечатан плитами с вырезанными, почти стёршимися символами. Это не простая могила. Воздух вокруг стал ещё холоднее и тяжелее от груза времени и памяти, и ваши люди замолкают, словно инстинкт требует этого.\n\nИзнутри доносится пение, ровное и не прерывающееся, эхом отражающееся от каменных коридоров, созданных, чтобы его разносить, поднимающееся и падающее в ритме, который кажется отточенным за пределами памяти. Голос посылает ужасный холод по вашему позвоночнику, подтачивая любую храбрость, которую, как вы думали, вы имели. Мгновением позже земля вокруг крипты шевелится, и мёртвые отвечают, поднимаясь из своего холодного сна.\n\nЗатем вы чувствуете нечто иное: присутствие кого-то ещё, кто погребён ещё глубже. Это место было построено для того, кто имел значение, забытого героя, чье имя когда-то имело достаточно веса, чтобы оправдать каменные стены и запертые двери. %randombrother% бормочет, что людей не кладут в такие крипты, если они не заслужили это кровью и битвами. Если истории хотя бы наполовину правдивы, внутри будет полно оружия и сокровищ, за которые стоит сражаться. Вопрос в том, стоят ли они того, чтобы умереть?"
    }
    {
        // this.Text = "%OOC%How this origin works:%OOC_OFF%\n- It\'s all about teaching your students. The game will end if you spend " + avatarEffect.m.DaysWithoutRecruitsMax + " days in total without at least " + (avatarEffect.m.NumRecruitsRequired - 1) + " other recruits.\n- Recruits gain the \'Swordmaster\'s Training\' effect which grants special bonuses when using swords and gets stronger with every level.\n- Recruits with access to the Sword perk group have a " + recruitEffect.m.FreePerkChancePerLevel + "% chance to gain a free sword perk upon leveling up.\n- Recruits who come with access to the Sword perk group lose all other melee weapon perk groups and gain access to the Swordmaster perk group with special perks related to swordfighting to allow for a variety of different specializations and fighting styles.\n- Cannot equip any weapon except swords, banner, or a ranged weapon.\n- Remember to check the tooltip of the \'Swordmaster\'s Training\' or \'Swordmaster\'s Finesse\' effects on your characters for important information regarding their bonuses (and penalties if applicable).\n- Limited to " + origin.m.BrothersMax + " total characters and maximum " + origin.m.BrothersMaxInCombat + " in battle.\n- The main character will get exhausted after every battle and will need a few days to get back in fighting shape. He will also get older over time and get various penalties.\n- Highly talented recruits can challenge swordmasters at settlements, and if successful, gain strong bonuses.\n- Character backgrounds highly proficient in melee combat are not recruitable.\n- The world tests your steel without restraint. Combat difficulty scales faster in this origin than usual, resulting in contracts being more deadly.\n- The Fountain of Youth (Grotesque Tree) location does not exist in this origin.\n- Named weapon drops from locations are more likely to be swords."
        plural = "d"
        en = "%OOC%How this origin works:%OOC_OFF%\n- It's all about teaching your students. The game will end if you spend <d:int> days in total without at least <n:int> other recruits.\n- Recruits gain the 'Swordmaster's Training' effect which grants special bonuses when using swords and gets stronger with every level.\n- Recruits with access to the Sword perk group have a <p:int>% chance to gain a free sword perk upon leveling up.\n- Recruits who come with access to the Sword perk group lose all other melee weapon perk groups and gain access to the Swordmaster perk group with special perks related to swordfighting to allow for a variety of different specializations and fighting styles.\n- Cannot equip any weapon except swords, banner, or a ranged weapon.\n- Remember to check the tooltip of the 'Swordmaster's Training' or 'Swordmaster's Finesse' effects on your characters for important information regarding their bonuses (and penalties if applicable).\n- Limited to <m:int> total characters and maximum <k:int> in battle.\n- The main character will get exhausted after every battle and will need a few days to get back in fighting shape. He will also get older over time and get various penalties.\n- Highly talented recruits can challenge swordmasters at settlements, and if successful, gain strong bonuses.\n- Character backgrounds highly proficient in melee combat are not recruitable.\n- The world tests your steel without restraint. Combat difficulty scales faster in this origin than usual, resulting in contracts being more deadly.\n- The Fountain of Youth (Grotesque Tree) location does not exist in this origin.\n- Named weapon drops from locations are more likely to be swords."
        n1 = "%OOC%Как работает это происхождение:%OOC_OFF%\n- Ваша главная цель - обучение учеников. Игра закончится, если вы проведёте в общей сложности <d> день, имея меньше чем <n> других новобранцев.\n- Новобранцы получают эффект 'Ученик мастера меча', который даёт особые бонусы при использовании мечей и становится сильнее с каждым уровнем.\n- Новобранцы, имеющие доступ к группе навыков 'Мечи', имеют шанс <p>% получить бесплатно навык из этой группы при повышении уровня.\n- Новобранцы, получившие доступ к группе навыков 'Мечи', теряют все остальные группы навыков оружия ближнего боя и получают доступ к группе навыков 'Мастер меча' со специальными навыками, связанными с боем на мечах, позволяющими использовать различные специализации и стили боя.\n- Нельзя брать в руки никакое оружие, кроме мечей, знамени и оружия дальнего боя.\n- Не забудьте проверить всплывающую подсказку эффектов 'Ученик мастера меча' или 'Искусность мастера меча' у ваших персонажей, чтобы получить важную информацию об их бонусах (и штрафах, если они применимы).\n- Размер отряда ограничен: не больше <m>, а в бою не больше <k>.\n- После каждого сражения главный герой выматывается, и ему требуется несколько дней, чтобы восстановить боевую форму. Кроме того, со временем он стареет, получая различные штрафы.\n- Талантливые новобранцы могут бросить вызов мастерам меча в поселениях и в случае успеха получить мощные бонусы.\n- Персонажи с высоким уровнем мастерства в ближнем бою не могут быть завербованы.\n- Мир постоянно испытывает ваши силы. Сложность боя в этом происхождении увеличивается быстрее обычного, из-за чего контракты становятся более смертоносными.\n- Локация 'Фонтан молодости' (Причудливое дерево) не появится в этой кампании.\n- Именное оружие, которое можно найти в локациях, чаще всего будет мечом."
        n2 = "%OOC%Как работает это происхождение:%OOC_OFF%\n- Ваша главная цель - обучение учеников. Игра закончится, если вы проведёте в общей сложности <d> дня, имея меньше чем <n> других новобранцев.\n- Новобранцы получают эффект 'Ученик мастера меча', который даёт особые бонусы при использовании мечей и становится сильнее с каждым уровнем.\n- Новобранцы, имеющие доступ к группе навыков 'Мечи', имеют шанс <p>% получить бесплатно навык из этой группы при повышении уровня.\n- Новобранцы, получившие доступ к группе навыков 'Мечи', теряют все остальные группы навыков оружия ближнего боя и получают доступ к группе навыков 'Мастер меча' со специальными навыками, связанными с боем на мечах, позволяющими использовать различные специализации и стили боя.\n- Нельзя брать в руки никакое оружие, кроме мечей, знамени и оружия дальнего боя.\n- Не забудьте проверить всплывающую подсказку эффектов 'Ученик мастера меча' или 'Искусность мастера меча' у ваших персонажей, чтобы получить важную информацию об их бонусах (и штрафах, если они применимы).\n- Размер отряда ограничен: не больше <m>, а в бою не больше <k>.\n- После каждого сражения главный герой выматывается, и ему требуется несколько дней, чтобы восстановить боевую форму. Кроме того, со временем он стареет, получая различные штрафы.\n- Талантливые новобранцы могут бросить вызов мастерам меча в поселениях и в случае успеха получить мощные бонусы.\n- Персонажи с высоким уровнем мастерства в ближнем бою не могут быть завербованы.\n- Мир постоянно испытывает ваши силы. Сложность боя в этом происхождении увеличивается быстрее обычного, из-за чего контракты становятся более смертоносными.\n- Локация 'Фонтан молодости' (Причудливое дерево) не появится в этой кампании.\n- Именное оружие, которое можно найти в локациях, чаще всего будет мечом."
        n5 = "%OOC%Как работает это происхождение:%OOC_OFF%\n- Ваша главная цель - обучение учеников. Игра закончится, если вы проведёте в общей сложности <d> дней, имея меньше чем <n> других новобранцев.\n- Новобранцы получают эффект 'Ученик мастера меча', который даёт особые бонусы при использовании мечей и становится сильнее с каждым уровнем.\n- Новобранцы, имеющие доступ к группе навыков 'Мечи', имеют шанс <p>% получить бесплатно навык из этой группы при повышении уровня.\n- Новобранцы, получившие доступ к группе навыков 'Мечи', теряют все остальные группы навыков оружия ближнего боя и получают доступ к группе навыков 'Мастер меча' со специальными навыками, связанными с боем на мечах, позволяющими использовать различные специализации и стили боя.\n- Нельзя брать в руки никакое оружие, кроме мечей, знамени и оружия дальнего боя.\n- Не забудьте проверить всплывающую подсказку эффектов 'Ученик мастера меча' или 'Искусность мастера меча' у ваших персонажей, чтобы получить важную информацию об их бонусах (и штрафах, если они применимы).\n- Размер отряда ограничен: не больше <m>, а в бою не больше <k>.\n- После каждого сражения главный герой выматывается, и ему требуется несколько дней, чтобы восстановить боевую форму. Кроме того, со временем он стареет, получая различные штрафы.\n- Талантливые новобранцы могут бросить вызов мастерам меча в поселениях и в случае успеха получить мощные бонусы.\n- Персонажи с высоким уровнем мастерства в ближнем бою не могут быть завербованы.\n- Мир постоянно испытывает ваши силы. Сложность боя в этом происхождении увеличивается быстрее обычного, из-за чего контракты становятся более смертоносными.\n- Локация 'Фонтан молодости' (Причудливое дерево) не появится в этой кампании.\n- Именное оружие, которое можно найти в локациях, чаще всего будет мечом."
    }
    {
        en = "[img]gfx/ui/events/event_64.png[/img]{%champion%'s lip curls upwards into a disgusted snarl, his eyes narrowing. His right leg rising into the air, abruptly stomping down like a child throwing a tantrum rather than a distinguished student. He even clenches his fist and seems poised to go into a rage, a tear welling up in the corner of his eye. Just as you think he is about to scream, his mouth opens and %champion% speaks - a quiver in his voice, turning his chin towards the heavens.%SPEECH_ON%I… will prove you wrong. I shall not be insulted in such a way. By my own master, my own -idol- even! I shall go. I- I shall slay this wretched hasbeen! And show you I can do this!%SPEECH_OFF%He sniffles and turns before you can even form a response to such an audacious display of immaturity from one of your own students. He immediately storms off and begins to gather his things, grasping his blade and donning his armor with speed you've never seen before. Tightening his boot laces and rising back up, standing tall as he can.%SPEECH_ON%Follow me if you'd like, I care not. You will witness greatness! I shall fell this knave in a single stroke of my blade. Not because of what you have taught me, master, but because I have outgrown your limitations! Mark. My. Words.%SPEECH_OFF%Without another word, he storms out of the camp, in the direction of %townname%. Your students give wary glances towards you, mixed emotions amongst them as some murmur in surprise, balk at such brazen disrespect, or subtly make bets with one another on the outcome. In an attempt to salvage the situation, you point towards a couple of your students, ordering them to accompany %champion% and make sure he doesn't do anything stupid. They oblige immediately, turning and jogging after him.}"
        ru = "[img]gfx/ui/events/event_64.png[/img]{%champion% сводит губы в отвратительную гримасу, сузив глаза. Он поднимает правую ногу и резко опускает её вниз, словно это капризный ребёнок закатывает истерику, а не выдающийся ученик. Он сжимает свои кулаки и выглядит так, словно готовится впасть в ярость, слёзы наворачиваются на краю глаз. Только вы подумали, что он вот-вот завопит, %champion% открывает рот и изрекает с дрожью в голосе, закинув свою голову назад и направив свой подбородок в сторону неба.%SPEECH_ON%Я... докажу, что вы ошибаетесь. Я не потерплю унижения даже от собственного учителя, моего кумира! Я обязан идти. Я... я должен сразить этого жалкого старика! И я докажу всем, что могу это сделать!%SPEECH_OFF%Он фыркает и тот час же отворачивается от вас ещё до того, как вы успеваете как-либо среагировать на это представление, на это дерзкое проявление незрелости от одного из ваших собственных учеников. Он тут же срывается с места и начинает собирать своё снаряжение, схватив меч и напялив на себя доспехи с невиданной ранее скоростью. Затянув шнурки на ботинках, он вытягивается настолько высоко, насколько он способен в этот момент.%SPEECH_ON%Последуете за мной или нет, - меня это не заботит. Вы всё равно будете свидетелями моего триумфа! Я сражу этого выскочку одним взмахом своего клинка. Не потому, чему вы меня научили, учитель, а потому, что я перерос установленные вами ограничения! Помяните. Мои. Слова.%SPEECH_OFF%Более не произнеся ни единого слова, он выбегает из лагеря, направившись в сторону города %townname%. Ваши ученики одаряют вас настороженными взглядами, смешанные эмоции испытывает каждый из них, они удивленно бормочут по поводу столь явно проявленного неуважения и перешёптываясь между собой делают ставки друг с другом на исход сего события. Пытаясь спасти ситуацию, вы приказываете паре учеников составить компанию этому беглецу и убедиться, что %champion% не натворит глупостей. Они реагируют незамедлительно, помчавшись трусцой вслед за ним.}"
    }
    {
        en = "A debilitating shot aimed at the knees of your target to cripple their ability to move. Can only be used against targets who can receive leg [injuries|Concept.InjuryTemporary]."
        ru = "Выстрелить в колено цели, чтобы ей стало трудно передвигаться. Можно использовать только против целей, которые могут получить [травму|Concept.InjuryTemporary] ноги."
    }
    {
        en = "Gain the [$ $|Skill+adrenaline_effect] effect"
        ru = "Персонаж получает эффект [Адреналин|Skill+adrenaline_effect]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Allies of your faction within " + ::MSU.Text.colorPositive("4") + " tiles who have at least " + ::MSU.Text.colorNegative("10") + " [Fatigue|Concept.Fatigue] remaining also gain the [$ $|Skill+adrenaline_effect] effect and build " + ::MSU.Text.colorNegative("10") + " [Fatigue|Concept.Fatigue]")
        mode = "pattern"
        en = "Allies of your faction within <v:val_tag> tiles who have at least <v2:val_tag> [Fatigue|Concept.Fatigue] remaining also gain the [$ $|Skill+adrenaline_effect] effect and build <v3:val_tag> [Fatigue|Concept.Fatigue]"
        ru = "Союзники из того же отряда в пределах <v> клеток, у которых осталось не менее <v2> [выносливости|Concept.Fatigue], тоже получают эффект [Адреналин|Skill+adrenaline_effect] и накапливают <v3> [усталости|Concept.Fatigue]"
    }
    {
        en = "Will trigger a negative [morale check|Concept.Morale] for the character hit and all adjacent enemies"
        ru = "Вызывает отрицательную [проверку боевого духа|Concept.Morale] для персонажа, в которого попали, и всех рядом стоящих врагов"
    }
    {
        en = "Prepare to attack any target in your attack range who gets hit by a melee attack of an ally during the ally's turn. If the attack hits several targets, only the first one counts."
        ru = "Приготовиться атаковать любую цель в пределах досягаемости атаки, по которой союзник в свой ход попадёт в ближнем бою. Если атака союзника поражает несколько целей, учитывается только первая."
    }
    {
        en = "Cannot be used while [engaged|Concept.ZoneOfControl] in melee"
        ru = "Нельзя использовать, если персонаж [вовлечён|Concept.ZoneOfControl] в ближний бой"
    }
    {
        en = "Once per [turn|Concept.Turn], the second successful use against the same target immediately after the first refunds all of its [Action Point|Concept.ActionPoints] cost"
        ru = "Один раз за [ход|Concept.Turn] второе успешное применение против той же цели сразу после первого возвращает все [ОД|Concept.ActionPoints], затраченные на это умение"
    }
    {
        // text = "Has " + ::MSU.Text.colorizeValue(this.m.AdjacentHitChanceModifier, {AddSign = true, AddPercent = true}) + " chance to hit targets directly adjacent"
        mode = "pattern"
        en = "Has <v:val_tag> chance to hit targets directly adjacent"
        ru = "<v> к шансу попасть по целям на соседних клетках"
    }
    {
        en = "Can only target characters at the same or lower height level"
        ru = "Целью может быть только персонаж на том же уровне высоты или ниже"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Any adjacent attacker who misses a melee attack against this character has a " + ::MSU.Text.colorPositive(this.m.StunChance + "%") + " chance to be [$ $|Skill+stunned_effect], " + ::MSU.Text.colorPositive((this.m.DazeChance - this.m.StunChance) + "%") + " chance to be [$ $|Skill+dazed_effect] or " + ::MSU.Text.colorPositive((this.m.StaggerChance - this.m.DazeChance) + "%") + " chance to be [$ $|Skill+staggered_effect]")
        mode = "pattern"
        en = "Any adjacent attacker who misses a melee attack against this character has a <v:val_tag> chance to be [$ $|Skill+stunned_effect], <v2:val_tag> chance to be [$ $|Skill+dazed_effect] or <v3:val_tag> chance to be [$ $|Skill+staggered_effect]"
        ru = "Любой враг, стоящий рядом с персонажем и промахнувшийся по нему в ближнем бою, с шансом <v> получает эффект [Оглушён|Skill+stunned_effect], с шансом <v2> - [Выбит дух|Skill+dazed_effect] или с шансом <v3> - [Ошеломлён|Skill+staggered_effect]"
    }
    {
        en = "This character used to move around freely like you, but then he took an arrow to the knee."
        ru = "Раньше этот персонаж порхал по полю боя, но потом получил стрелу в колено."
    }
    // en = "The next melee attack has a <chanceStr> to hit the head and deals <::MSU.Text.colorizeMultWithText(this.m.HeadshotDamageMult)> damage on such a hit"
    {  // noqa: unmatched
        mode = "pattern"
        en = "The next melee attack has a <v:val_tag> chance to hit the head and deals <v2:val_tag> <w:word> damage on such a hit"
        ru = "У следующей атаки ближнего боя <v> к шансу попасть в голову, такое попадание наносит на <v2> <w:t?> урона"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "The next melee attack has a chance equal to <p:val_tag> of [Melee Skill|Concept.MeleeSkill] to hit the head and deals <v2:val_tag> <w:word> damage on such a hit"
        ru = "У следующей атаки ближнего боя шанс попасть в голову равен <p> от [навыка ближнего боя|Concept.MeleeSkill], такое попадание наносит на <v2> <w:t?> урона"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorizeValue(this.m.InitiativeModifier, {AddSign = true}) + " [Initiative|Concept.Initiative] until the start of your [turn|Concept.Turn] in the next [round|Concept.Round]")
        mode = "pattern"
        en = "<v:val_tag> [Initiative|Concept.Initiative] until the start of your [turn|Concept.Turn] in the next [round|Concept.Round]"
        ru = "<v> к [инициативе|Concept.Initiative] до начала [хода|Concept.Turn] персонажа в следующем [раунде|Concept.Round]"
    }
    {
        en = "When an enemy in this character's attack range gets hit by a melee attack of an ally during the ally's turn, this character performs a free attack against that enemy with reduced damage. If the ally's attack hits several targets, only the first one counts."
        ru = "Когда союзник в свой ход попадает в ближнем бою по врагу в пределах досягаемости атаки этого персонажа, тот бесплатно атакует этого врага с уменьшенным уроном. Если атака союзника поражает несколько целей, учитывается только первая."
    }
    {
        // text = "The campaign will end if a total of " + ::MSU.Text.colorNegative(this.m.DaysWithoutRecruitsMax) + " days pass with fewer than " + ::MSU.Text.colorNegative(this.m.NumRecruitsRequired - 1) + " students in your company. Currently " + ::MSU.Text.colorNegative(this.m.DaysWithoutRecruits) + " such days have passed"
        mode = "pattern"
        en = "The campaign will end if a total of <v:val_tag> days pass with fewer than <v2:val_tag> students in your company. Currently <v3:val_tag> such days have passed"
        ru = "Кампания завершится, если дней, когда в отряде меньше учеников, чем <v2>, наберётся <v>. Сейчас таких дней: <v3>"
    }
    {
        en = "Energy radiates from within this character thanks to having ingested a fiery concoction."
        ru = "Благодаря приёму огненного снадобья этот персонаж полон энергии."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorPositive("+" + this.m.HitChanceIncrease) + " [Melee Skill|Concept.MeleeSkill] or ignore shield defense, and deal " + ::MSU.Text.colorizeMult(this.m.DamageTotalMult) + " more damage when attacking:")
        mode = "pattern"
        en = "<v:val_tag> [Melee Skill|Concept.MeleeSkill] or ignore shield defense, and deal <m:val_tag> more damage when attacking:"
        ru = "<v> к [навыку ближнего боя|Concept.MeleeSkill] или игнорирование защиты от щита, а также на <m> больше урона при атаке:"
    }
    {
        en = "The damage bonus will be lost upon any action other than an attack, [waiting|Concept.Wait] or ending your [turn|Concept.Turn]"
        ru = "Бонус к урону пропадёт при любом действии, кроме атаки, после [ожидания|Concept.Wait] или завершения [хода|Concept.Turn]"
    }
    // en = " (x<this.m.HitStacks> hits, x<this.m.MissStacks> misses)"
    // en = " (x<this.m.HitStacks> hits)"
    // en = " (x<this.m.MissStacks> misses)"
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Will expire upon using [Wait|Concept.Wait] or [$ $|Skill+recover_skill] or getting [$ $|Skill+stunned_effect], rooted, or [$ $|Skill+staggered_effect], or [fleeing|Concept.Morale], or ending the [turn|Concept.Turn] with more than " + ::Math.floor(this.getContainer().getActor().getActionPointsMax() / 2) + " [Action Points|Concept.ActionPoints] remaining")
        mode = "pattern"
        en = "Will expire upon using [Wait|Concept.Wait] or [$ $|Skill+recover_skill] or getting [$ $|Skill+stunned_effect], rooted, or [$ $|Skill+staggered_effect], or [fleeing|Concept.Morale], or ending the [turn|Concept.Turn] with more than <n:int> [Action Points|Concept.ActionPoints] remaining"
        ru = "Пропадёт при выборе [ожидания|Concept.Wait] или умения [$ $|Skill+recover_skill], от эффектов [$ $|Skill+stunned_effect] и [$ $|Skill+staggered_effect], при обездвиживании, при [бегстве|Concept.Morale] или если к концу [хода|Concept.Turn] осталось больше <n> [ОД|Concept.ActionPoints]"
    }
    {  // noqa: unmatched
        en = "Sling Gravedust Pot"
        ru = "Метнуть горшок могильной пыли пращой"
    }
    {  // noqa: unmatched
        en = "Sling a fragile pot filled with nefarious dust towards a target, where it will shatter and release its contents. The dust will affect any target who inhales it - friend and foe alike."
        ru = "Метнуть пращой хрупкий горшок с пагубной пылью в цель, где он разобьется и выпустит своё содержимое. Пыль поразит любого, кто её вдохнет - действует и на союзников, и на врагов."
    }
]);
::Rosetta.add(rosetta, "<0.10.1", [
    {
        en = "{I keep hearing talk | Some traveller mentioned something | Some pilgrim mentioned something} about a %legendaryLocationAdjective% {place | location} {%direction% from here | %distance% from here %terrain% }"
        ru = "{Я постоянно слышу разговоры | Какой-то путник упоминал | Один паломник рассказывал}, что {к %direction% отсюда | %distance% отсюда, %terrain%} находится %legendaryLocationAdjective% место."
    }
    {
        en = "{An explorer | A cartographer} just recently came by, said he found {a | some} %legendaryLocationAdjective% {place | location} %distance% from here {that he | } {called | named} %location%. If only some more details slipped out of his mouth..."
        ru = "Проходивший недавно {исследователь | картограф} упоминал, что обнаружил %legendaryLocationAdjective% место, %distance% отсюда, {он называл его | оно, кажется, называется} %location%. Если бы только из его уст прозвучало больше подробностей..."
    }
    {
        en = "Just {the other day | yesterday | this morning} a drunk guy {was talking | came up} to me, said he {discovered | found | stumbled upon} {a | some} {place | location} called %location% on one of his adventures. First he claimed it was {%direction%, then he corrected himself saying it was %wrongDirection% | %wrongDirection%, then he corrected himself saying it was %direction%}. In the end he {insisted | swore} on it being {%direction% | %wrongDirection%}"
        ru = "{На днях | Вчера | Утром} ко мне подошёл пьяный парень и рассказал, что во время одной из пьянок он {открыл | нашёл | наткнулся на} место под названием %location%. Сначала он уверял, что оно {к %direction% отсюда, потом вдруг сказал, что на самом деле оно к %wrongDirection% | к %wrongDirection% отсюда, потом вдруг сказал, что на самом деле оно к %direction%}. В конце концов он {настаивал | клялся}, что это всё же {к %direction% отсюда | к %wrongDirection% отсюда}."
    }
    {
        // "{Some | %randomname%s} kid told me {this | a} story {the other day | yesterday | this morning}. It was about {a | some} {place | location} {he calls | called} %location%. He told me it\'s supposed to be {%distance% | %wrongDistance%} to the {%direction% | %wrongDirection%} from here, {%terrain% | %wrongTerrain%}. You {know, I think that story is | believe any of this? Me neither, it\'s} a load of {horse | horse | horse | horse | unhold} shit."
        mode = "pattern"
        en = "{Some | %randomname%s} kid told me {this | a} story {the other day | yesterday | this morning}. It was about {a | some} {place | location} {he calls | called} %location%. He told me it's supposed to be {%distance% | %wrongDistance%} to the {%direction% | %wrongDirection%} from here, {%terrain% | %wrongTerrain%}. You {know, I think that story is | believe any of this? Me neither, it's} a load of {horse | horse | horse | horse | unhold} shit."
        ru = "{Какой-то мальчишка рассказал мне | %randomname%, сирота, рассказал мне} {на днях | вчера | сегодня утром} историю. Он говорил про место, {под названием | что называется} %location%. А ещё сказал, что оно расположено {%distance% отсюда | %wrongDistance% отсюда}, к {%direction% | %wrongDirection%}, {%terrain% | %wrongTerrain%}. {Знаешь, я думаю, что эта история | Веришь? Думаю это} просто {лошадиное | ослиное | собачье | ведьминское | троллье} дерьмо."
    }
    {
        // "[$ $|Skill+crush_armor] and [$ $|Skill+demolish_armor_skill] inflict " + ::MSU.Text.colorPositive("33%") + " more damage against armor and apply the [$ $|Skill+rf_dented_armor_effect] effect.",
        mode = "pattern"
        en = "[$ $|Skill+crush_armor] and [$ $|Skill+demolish_armor_skill] inflict <v:val_tag> more damage against armor and apply the [$ $|Skill+rf_dented_armor_effect] effect."
        ru = "Умения [Пробить броню|Skill+crush_armor] и [Расколоть броню|Skill+demolish_armor_skill] теперь наносят на <v> больше урона броне и накладывают эффект [помятая броня|Skill+rf_dented_armor_effect]."
    }
    {
        en = "Unlocks the [$ $|Skill+rf_blitzkrieg_skill] skill which allows you and the rest of your company to gain the [$ $|Skill+adrenaline_effect] effect."
        ru = "Становится доступным умение [Быстрое наступление|Skill+rf_blitzkrieg_skill], которое даёт эффект [Адреналин|Skill+adrenaline_effect] персонажу и другим членам отряда."
    }
    {
        en = "Unlocks the [$ $|Skill+rf_command_skill] skill which allows you move allies forward in the turn order."
        ru = "Становится доступным умение [Приказ|Skill+rf_command_skill], который позволяет сдвигать ход союзников в начало очерёдности действий."
    }
    {
        // "During your [turn|Concept.Turn], after a successful attack against a target, all subsequent attacks have a " + ::MSU.Text.colorNegative("33%") + " reduced [threshold|Concept.InjuryThreshold] to inflict [injury|Concept.InjuryTemporary] and will inflict [$ $|Skill+bleeding_effect]. If any of the attacks inflicted an [injury|Concept.InjuryTemporary]., the attacks inflict additional [$ $|Skill+bleeding_effect].",
        mode = "pattern"
        en = "During your [turn|Concept.Turn], after a successful attack against a target, all subsequent attacks have a <v:val_tag> reduced [threshold|Concept.InjuryThreshold] to inflict [injury|Concept.InjuryTemporary] and will inflict [$ $|Skill+bleeding_effect]. If any of the attacks inflicted an [injury|Concept.InjuryTemporary]., the attacks inflict additional [$ $|Skill+bleeding_effect]."
        ru = "Во время [хода|Concept.Turn] персонажа после успешной атаки по цели, все последующие удары имеют сниженный на <v> [порог|Concept.InjuryThreshold] нанесения [травм|Concept.InjuryTemporary] и наносят эффект [Кровотечение|Skill+bleeding_effect]. Если любая из атак нанесла противнику [травму|Concept.InjuryTemporary], то последующие атаки наносят дополнительное [Кровотечение|Skill+bleeding_effect]."
    }
    {
        // "Successful attacks have a " + ::MSU.Text.colorPositive("66%") + " chance to apply the [$ $|Skill+rf_dented_armor_effect] effect."
        mode = "pattern"
        en = "Successful attacks have a <v:val_tag> chance to apply the [$ $|Skill+rf_dented_armor_effect] effect."
        ru = "Успешные атаки с шансом <v> накладывают эффект [Помятая броня|Skill+rf_dented_armor_effect]."
    }
    {
        en = "Unlocks the [$ $|Skill+rf_follow_up_skill] skill which allows you to attack enemies who are hit by your allies during your allies' [turn|Concept.Turn]."
        ru = "Становится доступным умение [На подхвате|Skill+rf_follow_up_skill], позволяющее нанести удар врагу, которого успешно атаковал союзник во время своего [хода|Concept.Turn]"
    }
    {
        // "Before [waiting|Concept.Wait] in a [round|Concept.Round], the first skill use that costs [Action Points|Concept.ActionPoints] refunds " + ::MSU.Text.colorPositive("half") + " of its [Action Point|Concept.ActionPoint] cost.",
        mode = "pattern"
        en = "Before [waiting|Concept.Wait] in a [round|Concept.Round], the first skill use that costs [Action Points|Concept.ActionPoints] refunds <o:tag>half<c:tag> of its [Action Point|Concept.ActionPoint] cost."
        ru = "Если персонаж не использовал [ожидание|Concept.Wait] в текущем [раунде|Concept.Round], то первое использование умения, затрачивающего [ОД|Concept.ActionPoints] вернёт <o>половину<c> затраченных [ОД|Concept.ActionPoint]."
    }
    {
        // "When wielding a melee weapon with up to 4 [Reach|Concept.Reach] and ending your movement next to a [surrounded|Concept.Surrounding] enemy, the next attack against that enemy deals " + ::MSU.Text.colorPositive("25%") + " more damage and " + ::MSU.Text.colorPositive("+20%") + " damage ignoring armor. This bonus expires upon taking any action other than an attack."
        mode = "pattern"
        en = "When wielding a melee weapon with up to 4 [Reach|Concept.Reach] and ending your movement next to a [surrounded|Concept.Surrounding] enemy, the next attack against that enemy deals <v:val_tag> more damage and <v2:val_tag> damage ignoring armor. This bonus expires upon taking any action other than an attack."
        ru = "Если оружие ближнего боя с [досягаемостью|Concept.Reach] не больше 4 и персонаж закончил перемещение рядом с [окружённым|Concept.Surrounding] врагом, то следующая атака по этому врагу наносит на <v> больше урона и <v2> урона, игнорирующего броню. Бонус пропадает при любом действии, кроме атаки."
    }
    {
        // "Gain " + ::MSU.Text.colorPositive("+25%") + " chance to hit the head at a distance of 2 tiles. For every tile beyond that, this bonus is reduced by " + ::MSU.Text.colorNegative("-5%") + ".",
        mode = "pattern"
        en = "Gain <v:val_tag> chance to hit the head at a distance of 2 tiles. For every tile beyond that, this bonus is reduced by <v2:val_tag>."
        ru = "<v> к шансу попасть в голову на расстоянии 2 клеток. За каждую следующую клетку этот бонус меняется на <v2>."
    }
    {
        en = "Unlocks the [$ $|Skill+rf_passing_step_skill] skill which, immediately after a successful attack, allows you to move one tile ignoring [Zone of Control|Concept.ZoneOfControl] with reduced [Action Point|Concept.ActionPoints] cost and [Fatigue|Concept.Fatigue] cost of movement."
        ru = "Становится доступным умение [Шаги ката|Skill+rf_passing_step_skill], позволяющее персонажу сразу после успешной атаки переместиться на одну клетку, игнорируя [зоны контроля|Concept.ZoneOfControl] с уменьшенными затратами [ОД|Concept.ActionPoints] и [выносливости|Concept.Fatigue]."
    }
    {
        en = "Only works with Two-Handed swords or with One-Handed swords with the offhand free."
        ru = "Требуется двуручный меч или одноручный меч со свободной левой рукой."
    }
    {
        // "If you have not moved from your position during your [turn|Concept.Turn], ranged attacks from crossbows have " + ::MSU.Text.colorPositive("+10%") + " armor penetration and those from firearms have " + ::MSU.Text.colorPositive("+10%") + " chance to hit."
        mode = "pattern"
        en = "If you have not moved from your position during your [turn|Concept.Turn], ranged attacks from crossbows have <v:val_tag> armor penetration and those from firearms have <v2:val_tag> chance to hit."
        ru = "Если персонаж не двигался с места во время своего [хода|Concept.Turn], то дальнобойные атаки из арбалетов получат <v> к урону, проходящему сквозь броню, а пищали <v2> к шансу на попадание."
    }
    {
        // "Ranged attacks have a " + ::MSU.Text.colorPositive("50%") + " reduced chance to inflict friendly fire."
        mode = "pattern"
        en = "Ranged attacks have a <v:val_tag> reduced chance to inflict friendly fire."
        ru = "У атак дальнего боя на <v> снижен шанс попасть по союзникам."
    }
    {
        en = "All stacks are lost if you end your [turn|Concept.Turn] with more than half of your [Action Points|Concept.ActionPoints] remaining, use [Wait|Concept.Wait] or [$ $|Skill+recover_skill], or get [$ $|Skill+stunned_effect], rooted or [$ $|Skill+staggered_effect]."
        ru = "Все уровни эффекта теряются, если персонаж заканчивает свой [ход|Concept.Turn] более чем с половиной [ОД|Concept.ActionPoints], после [ожидания|Concept.Wait] или умения [Передышка|Skill+recover_skill], после [оглушения|Skill+stunned_effect], [обездвиживания|Skill+rooted_effect] или [ошеломления|Skill+staggered_effect]"
    }
    {
        // "Whenever an ally dies adjacent to you, gain a stacking " + ::MSU.Text.colorPositive("5%") + " increased damage for the remainder of the combat."
        mode = "pattern"
        en = "Whenever an ally dies adjacent to you, gain a stacking <v:val_tag> increased damage for the remainder of the combat."
        ru = "Персонаж получает суммирующееся увеличение наносимого урона <v> до конца боя при смерти союзника рядом."
    }
    {
        en = "Successful attacks apply the [$ $|Skill+rf_worn_down_effect] effect on the target."
        ru = "Успешные атаки накладывают на цель эффект [Измотан|Skill+rf_worn_down_effect]."
    }
    {
        // entry.text = ::Reforged.Mod.Tooltips.parseString("Inflicts " + ::MSU.Text.colorDamage(this.m.BleedDamage / 5) + " + stacks of [$ $|Skill+bleeding_effect]")
        plural = "v"
        en = "Inflicts <v:val_tag> + stacks of [$ $|Skill+bleeding_effect]"
        n1 = "Накладывает <v> уровень эффекта [Кровотечение|Skill+bleeding_effect]"
        n2 = "Накладывает <v> уровня эффекта [Кровотечение|Skill+bleeding_effect]"
        n5 = "Накладывает <v> уровней эффекта [Кровотечение|Skill+bleeding_effect]"
    }
    {
        en = ", weapons"
        ru = ", оружие"
    }
    {
        en = "Detonate a corpse or Flesh Cradle, destroying it in a gruesome explosion. The blast deals damage to any target standing on the corpse and all adjacent enemies and leaves a lingering miasma on all affected tiles."
        ru = "Уничтожить труп или колыбель плоти с ужасающим взрывом. Взрыв наносит урон любой цели, стоящей на трупе, и всем рядом стоящим врагам, а также оставляет облако миазм на всех затронутых клетках."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("The target receives a negative mental [morale check|Concept.Morale] with a " + ::MSU.Text.colorNegative(-15) + " penalty to [Resolve|Concept.Bravery]")
        mode = "pattern"
        en = "The target receives a negative mental [morale check|Concept.Morale] with a <v:val_tag> penalty to [Resolve|Concept.Bravery]"
        ru = "Цель проходит ментальную [проверку на уменьшение боевого духа|Concept.Morale] со штрафом <v> к [решимости|Concept.Bravery]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("The target receives an additional mental [morale check|Concept.Morale] with a " + ::MSU.Text.colorNegative(-5) + " penalty to [Resolve|Concept.Bravery]. If this [morale check|Concept.MoraleCheck] succeeds, the target gains the [$ $|Skill+horrified_effect] effect")
        mode = "pattern"
        en = "The target receives an additional mental [morale check|Concept.Morale] with a <v:val_tag> penalty to [Resolve|Concept.Bravery]. If this [morale check|Concept.MoraleCheck] succeeds, the target gains the [$ $|Skill+horrified_effect] effect"
        ru = "Цель проходит дополнительную ментальную [проверку боевого духа|Concept.Morale] со штрафом <v> к [решимости|Concept.Bravery]. Если эта [проверка боевого духа|Concept.MoraleCheck] успешна, то цель получает эффект [Охвачен ужасом|Skill+horrified_effect]"
    }
    {
        en = "Kills the target"
        ru = "Убивает цель"
    }
    {
        en = "A blunt melee attack that [$ $|Skill+dazed_effect] the target on hit if they are not immune to being [$ $|Skill+stunned_effect]."
        ru = "Тупая дробящая ближнего боя, которая [выбивает дух|Skill+dazed_effect] из цели при попадании, если у неё нет невосприимчивости к [оглушению|Skill+stunned_effect]."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("All characters except the undead receive " + ::MSU.Text.colorNegative(5) + " - " + ::MSU.Text.colorNegative(10) + " damage when they end their [turn|Concept.Turn] in the miasma")
        mode = "pattern"
        en = "All characters except the undead receive <v:val_tag> - <v2:val_tag> damage when they end their [turn|Concept.Turn] in the miasma"
        ru = "Все персонажи, кроме нежити, получают <v> - <v2> урона, когда заканчивают свой [ход|Concept.Turn] в облаке миазм"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Has a " + ::MSU.Text.colorNegative("100%") + " chance to [$ $|Skill+dazed_effect] the target on a hit to the head")
        mode = "pattern"
        en = "Has a <v:val_tag> chance to [$ $|Skill+dazed_effect] the target on a hit to the head"
        ru = "Имеет <v> шанс [выбить дух|Skill+dazed_effect] при попадании в голову цели"
    }
    {
        en = "A powerful piercing melee attack that strikes up to three enemies in a line."
        ru = "Мощная колющая атака ближнего боя, поражающая до трёх врагов в линию."
    }
    {
        en = "Slam your tail from above with full force to smash the target to bits."
        ru = "Удар хвостом с размаха, использующий всю силу для размазывания цели в месиво."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Will reduce your size and spawn two " + ::Const.Strings.EntityNamePlural[entityType] + " of this size adjacent to you")
        mode = "pattern"
        en = "Will reduce your size and spawn two <who:str> of this size adjacent to you"
        ru = "Уменьшает размер персонажа и порождает рядом двоих того же размера: <who:t?>"
    }
    {
        en = "Will [$ $|Skill+rooted_effect] the target upon a successful [attack of opportunity|Concept.ZoneOfControl]"
        ru = "При успешной атаке в [зоне контроля|Concept.ZoneOfControl] цель получает эффект [обездвижен|Skill+rooted_effect]"
    }
    {
        // text = "Will expire upon switching your weapon or moving" + (maxTilesAllowed == 0 ? "" : "more than " + maxTilesAllowed + " tile(s)")
        plural = "n"
        en = "Will expire upon switching your weapon or movingmore than <n:int> tile(s)"
        n1 = "Пропадёт при смене оружия или перемещении дальше чем на <n> клетку"
        n2 = "Пропадёт при смене оружия или перемещении дальше чем на <n> клетки"
        n5 = "Пропадёт при смене оружия или перемещении дальше чем на <n> клеток"
    }
    {
        // return ::Reforged.Mod.Tooltips.parseString("Upon receiving the next killing blow, this character will survive with " + ::MSU.Text.colorPositive(this.m.MinHP + "-" + this.m.MaxHP) + " [Hitpoints|Concept.Hitpoints], all damage over time [effects|Concept.StatusEffect] will be removed, and [Melee Skill|Concept.MeleeSkill], [Melee Defense|Concept.MeleeDefense], [Resolve|Concept.Bravery] and [Initiative|Concept.Initiative] will be increased until the start of their next [turn|Concept.Turn].");
        mode = "pattern"
        en = "Upon receiving the next killing blow, this character will survive with <v:str_tag> [Hitpoints|Concept.Hitpoints], all damage over time [effects|Concept.StatusEffect] will be removed, and [Melee Skill|Concept.MeleeSkill], [Melee Defense|Concept.MeleeDefense], [Resolve|Concept.Bravery] and [Initiative|Concept.Initiative] will be increased until the start of their next [turn|Concept.Turn]."
        ru = "Получив следующий добивающий удар, этот персонаж выживет с <v> [ОЗ|Concept.Hitpoints]. Все отрицательные [эффекты|Concept.StatusEffect] при этом излечиваются, а его [навык ближнего боя|Concept.MeleeSkill], [защита в ближнем бою|Concept.MeleeDefense], [решимость|Concept.Bravery] и [инициатива|Concept.Initiative] увеличиваются до начала следующего [хода|Concept.Turn] персонажа."
    }
    {
        // entry.text = "Deal " + ::MSU.Text.colorPositive("15%") + " more Melee Damage on a hit to the head";
        mode = "pattern"
        en = "Deal <v:val_tag> more Melee Damage on a hit to the head"
        ru = "Наносит на <v> больше урона в ближнем бою при попадании в голову"
    }
    {
        en = "When clicking on contracts in settlements, auto-negotiate them this many times for more payment. This process will stop as soon as the employer rejects a negotiation attempt (i.e. did not increase his offer), or the negotiations fail."
        ru = "При открытии контракта в поселении, автоматически вести переговоры с позиции повышения выплат. Процесс остановится, когда заказчик откажется от очередного предложения (то есть не примет очередное повышение цены), либо при провале переговоров."
    }
    {
        en = "In the tooltip during movement preview, opponents with a predicted hit chance equal to this or less are collapsed into a single tooltip entry."
        ru = "Противники с таким или меньшим шансом попадания сворачиваются в подсказке при предпросмотре перемещения в одну строку."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Reach is a depiction of how far a character\'s attacks can reach, making melee combat easier against targets with shorter reach.\n\n[Melee skill|Concept.MeleeSkill] is increased when attacking opponents with shorter reach, and reduced against opponents with longer reach. Reach has diminishing returns, starting at " + ::Reforged.Reach.BonusPerReach + " and dropping by 1 to a minimum of 1. It only applies when attacking a target adjacent to you or up to 2 tiles away with nothing between you and the target.\n\nAfter a successful hit, the target\'s [Reach Advantage|Concept.ReachAdvantage] is lost until the attacker waits or ends their turn.\n\nShields can negate some or all of the target\'s [Reach Advantage|Concept.ReachAdvantage]. Characters who are rooted have their Reach halved. Those without a melee attack have no Reach.")
        mode = "pattern"
        en = "Reach is a depiction of how far a character's attacks can reach, making melee combat easier against targets with shorter reach.\n\n[Melee skill|Concept.MeleeSkill] is increased when attacking opponents with shorter reach, and reduced against opponents with longer reach. Reach has diminishing returns, starting at <n:int> and dropping by 1 to a minimum of 1. It only applies when attacking a target adjacent to you or up to 2 tiles away with nothing between you and the target.\n\nAfter a successful hit, the target's [Reach Advantage|Concept.ReachAdvantage] is lost until the attacker waits or ends their turn.\n\nShields can negate some or all of the target's [Reach Advantage|Concept.ReachAdvantage]. Characters who are rooted have their Reach halved. Those without a melee attack have no Reach."
        ru = "Досягаемость показывает, насколько далеко персонаж достаёт атаками: в ближнем бою легче сражаться с тем, у кого она меньше.\n\n[Навык ближнего боя|Concept.MeleeSkill] увеличивается при атаке противников с меньшей досягаемостью и уменьшается при атаке противников с большей. Каждое следующее очко разницы даёт меньше предыдущего: первое <n>, дальше на 1 меньше, вплоть до 1. Учитывается только при атаке цели на соседней клетке или в 2 клетках, если между ней и персонажем ничего нет.\n\nПосле успешного попадания цель теряет [преимущество досягаемости|Concept.ReachAdvantage], пока атакующий не выберет ожидание или не закончит ход.\n\nЩиты могут свести на нет часть или всё [преимущество досягаемости|Concept.ReachAdvantage] цели. У обездвиженных персонажей досягаемость вдвое меньше. Без атаки ближнего боя нет и досягаемости."
    }
    {
        en = "The barrows give way to stonework as you approach the crypt, its entrance cut deep into the earth and sealed with slabs etched in symbols worn nearly smooth. This was no common grave. The air around it is colder still, heavy with the weight of time and remembrance, and your men fall quiet as if instinct demands it.\n\nFrom within comes the chant, steady and unbroken, echoing through stone corridors meant to carry it, rising and falling in a cadence that feels practiced beyond memory. The voice sends a dreadful chill down your spine, gnawing at any courage you thought you might have had. Momentarily, the ground around the crypt stirs, and the dead answer, rising from their cold slumber.\n\nThen you feel it: a presence deeper within. This place was built for one who mattered, a forgotten hero whose name once carried weight enough to warrant stone walls and sealed doors. %randombrother% mutters that men are not laid in crypts like this unless they earned it in blood and battle. If the stories are even half true, the place will be full of of arms and treasure worth killing for. The question is, are they worth dying for?"
        ru = "Курганы уступают место каменной кладке, когда вы приближаетесь к крипте. Её вход уходит глубоко в землю, он запечатан плитами с вырезанными, почти стёршимися символами. Это не простая могила. Воздух вокруг стал ещё холоднее и тяжелее от груза времени и памяти, и ваши люди замолкают, словно инстинкт требует этого.\n\nИзнутри доносится пение, ровное и не прерывающееся, эхом отражающееся от каменных коридоров, созданных, чтобы его разносить, поднимающееся и падающее в ритме, который кажется отточенным за пределами памяти. Голос посылает ужасный холод по вашему позвоночнику, подтачивая любую храбрость, которую, как вы думали, вы имели. На мгновение земля вокруг крипты шевелится, и мёртвые отвечают, поднимаясь из своего холодного сна.\n\nЗатем вы чувствуете нечто иное: присутствие кого-то ещё, кто погребён ещё глубже. Это место было построено для того, кто имел значение, забытого героя, чье имя когда-то имело достаточно веса, чтобы оправдать каменные стены и запертые двери. %randombrother% бормочет, что людей не кладут в такие крипты, если они не заслужили это кровью и битвами. Если истории хотя бы наполовину правдивы, внутри будет полно оружия и сокровищ, за которые стоит сражаться. Вопрос в том, стоят ли они того, чтобы умереть?"
    }
    {
        // this.Text = "%OOC%How this origin works:%OOC_OFF%\n- It\'s all about teaching your students. The game will end if you spend " + avatarEffect.m.DaysWithoutRecruitsMax + " days in total without at least " + (avatarEffect.m.NumRecruitsRequired - 1) + " other recruits.\n- Recruits gain the \'Swordmaster\'s Training\' effect which grants special bonuses when using swords and gets stronger with every level.\n- Recruits with access to the Sword perk group have a " + recruitEffect.m.FreePerkChancePerLevel + "% chance to gain a free sword perk upon leveling up.\n- Recruits who come with access to the Sword perk group lose all other weapon perk groups and gain access to the Swordmaster perk group with special perks related to swordfighting to allow for a variety of different specializations and fighting styles.\n- Cannot equip any weapon except swords, banner, or a ranged weapon.\n- Remember to check the tooltip of the \'Swordmaster\'s Training\' or \'Swordmaster\'s Finesse\' effects on your characters for important information regarding their bonuses (and penalties if applicable).\n- Limited to " + origin.m.BrothersMax + " total characters and maximum " + origin.m.BrothersMaxInCombat + " in battle.\n- The main character will get exhausted after every battle and will need a few days to get back in fighting shape. He will also get older over time and get various penalties.\n- Highly talented recruits can challenge swordmasters at settlements, and if successful, gain strong bonuses.\n- Character backgrounds highly proficient in melee combat are not recruitable.\n- The world tests your steel without restraint. Combat difficulty scales faster in this origin than usual, resulting in contracts being more deadly.\n- The Fountain of Youth (Grotesque Tree) location does not exist in this origin.\n- Named weapon drops from locations are more likely to be swords."
        plural = "d"
        en = "%OOC%How this origin works:%OOC_OFF%\n- It's all about teaching your students. The game will end if you spend <d:int> days in total without at least <n:int> other recruits.\n- Recruits gain the 'Swordmaster's Training' effect which grants special bonuses when using swords and gets stronger with every level.\n- Recruits with access to the Sword perk group have a <p:int>% chance to gain a free sword perk upon leveling up.\n- Recruits who come with access to the Sword perk group lose all other weapon perk groups and gain access to the Swordmaster perk group with special perks related to swordfighting to allow for a variety of different specializations and fighting styles.\n- Cannot equip any weapon except swords, banner, or a ranged weapon.\n- Remember to check the tooltip of the 'Swordmaster's Training' or 'Swordmaster's Finesse' effects on your characters for important information regarding their bonuses (and penalties if applicable).\n- Limited to <m:int> total characters and maximum <k:int> in battle.\n- The main character will get exhausted after every battle and will need a few days to get back in fighting shape. He will also get older over time and get various penalties.\n- Highly talented recruits can challenge swordmasters at settlements, and if successful, gain strong bonuses.\n- Character backgrounds highly proficient in melee combat are not recruitable.\n- The world tests your steel without restraint. Combat difficulty scales faster in this origin than usual, resulting in contracts being more deadly.\n- The Fountain of Youth (Grotesque Tree) location does not exist in this origin.\n- Named weapon drops from locations are more likely to be swords."
        n1 = "%OOC%Как работает это происхождение:%OOC_OFF%\n- Ваша главная цель - обучение учеников. Игра закончится, если вы проведёте в общей сложности <d> день, имея меньше чем <n> других новобранцев.\n- Новобранцы получают эффект 'Ученик мастера меча', который даёт особые бонусы при использовании мечей и становится сильнее с каждым уровнем.\n- Новобранцы, имеющие доступ к группе навыков 'Мечи', имеют шанс <p>% получить бесплатно навык из этой группы при повышении уровня.\n- Новобранцы, получившие доступ к группе навыков 'Мечи', теряют все остальные группы навыков 'Оружие' и получают доступ к группе навыков 'Мастер меча' со специальными навыками, связанными с боем на мечах, позволяющими использовать различные специализации и стили боя.\n- Нельзя брать в руки никакое оружие, кроме мечей, знамени и оружия дальнего боя.\n- Не забудьте проверить всплывающую подсказку эффектов 'Ученик мастера меча' или 'Искусность мастера меча' у ваших персонажей, чтобы получить важную информацию об их бонусах (и штрафах, если они применимы).\n- Размер отряда ограничен: не больше <m>, а в бою не больше <k>.\n- После каждого сражения главный герой выматывается, и ему требуется несколько дней, чтобы восстановить боевую форму. Кроме того, со временем он стареет, получая различные штрафы.\n- Талантливые новобранцы могут бросить вызов мастерам меча в поселениях и в случае успеха получить мощные бонусы.\n- Персонажи с высоким уровнем мастерства в ближнем бою не могут быть завербованы.\n- Мир постоянно испытывает ваши силы. Сложность боя в этом происхождении увеличивается быстрее обычного, из-за чего контракты становятся более смертоносными.\n- Локация 'Фонтан молодости' (Причудливое дерево) не появится в этой кампании.\n- Именное оружие, которое можно найти в локациях, чаще всего будет мечом."
        n2 = "%OOC%Как работает это происхождение:%OOC_OFF%\n- Ваша главная цель - обучение учеников. Игра закончится, если вы проведёте в общей сложности <d> дня, имея меньше чем <n> других новобранцев.\n- Новобранцы получают эффект 'Ученик мастера меча', который даёт особые бонусы при использовании мечей и становится сильнее с каждым уровнем.\n- Новобранцы, имеющие доступ к группе навыков 'Мечи', имеют шанс <p>% получить бесплатно навык из этой группы при повышении уровня.\n- Новобранцы, получившие доступ к группе навыков 'Мечи', теряют все остальные группы навыков 'Оружие' и получают доступ к группе навыков 'Мастер меча' со специальными навыками, связанными с боем на мечах, позволяющими использовать различные специализации и стили боя.\n- Нельзя брать в руки никакое оружие, кроме мечей, знамени и оружия дальнего боя.\n- Не забудьте проверить всплывающую подсказку эффектов 'Ученик мастера меча' или 'Искусность мастера меча' у ваших персонажей, чтобы получить важную информацию об их бонусах (и штрафах, если они применимы).\n- Размер отряда ограничен: не больше <m>, а в бою не больше <k>.\n- После каждого сражения главный герой выматывается, и ему требуется несколько дней, чтобы восстановить боевую форму. Кроме того, со временем он стареет, получая различные штрафы.\n- Талантливые новобранцы могут бросить вызов мастерам меча в поселениях и в случае успеха получить мощные бонусы.\n- Персонажи с высоким уровнем мастерства в ближнем бою не могут быть завербованы.\n- Мир постоянно испытывает ваши силы. Сложность боя в этом происхождении увеличивается быстрее обычного, из-за чего контракты становятся более смертоносными.\n- Локация 'Фонтан молодости' (Причудливое дерево) не появится в этой кампании.\n- Именное оружие, которое можно найти в локациях, чаще всего будет мечом."
        n5 = "%OOC%Как работает это происхождение:%OOC_OFF%\n- Ваша главная цель - обучение учеников. Игра закончится, если вы проведёте в общей сложности <d> дней, имея меньше чем <n> других новобранцев.\n- Новобранцы получают эффект 'Ученик мастера меча', который даёт особые бонусы при использовании мечей и становится сильнее с каждым уровнем.\n- Новобранцы, имеющие доступ к группе навыков 'Мечи', имеют шанс <p>% получить бесплатно навык из этой группы при повышении уровня.\n- Новобранцы, получившие доступ к группе навыков 'Мечи', теряют все остальные группы навыков 'Оружие' и получают доступ к группе навыков 'Мастер меча' со специальными навыками, связанными с боем на мечах, позволяющими использовать различные специализации и стили боя.\n- Нельзя брать в руки никакое оружие, кроме мечей, знамени и оружия дальнего боя.\n- Не забудьте проверить всплывающую подсказку эффектов 'Ученик мастера меча' или 'Искусность мастера меча' у ваших персонажей, чтобы получить важную информацию об их бонусах (и штрафах, если они применимы).\n- Размер отряда ограничен: не больше <m>, а в бою не больше <k>.\n- После каждого сражения главный герой выматывается, и ему требуется несколько дней, чтобы восстановить боевую форму. Кроме того, со временем он стареет, получая различные штрафы.\n- Талантливые новобранцы могут бросить вызов мастерам меча в поселениях и в случае успеха получить мощные бонусы.\n- Персонажи с высоким уровнем мастерства в ближнем бою не могут быть завербованы.\n- Мир постоянно испытывает ваши силы. Сложность боя в этом происхождении увеличивается быстрее обычного, из-за чего контракты становятся более смертоносными.\n- Локация 'Фонтан молодости' (Причудливое дерево) не появится в этой кампании.\n- Именное оружие, которое можно найти в локациях, чаще всего будет мечом."
    }
    {
        en = "[img]gfx/ui/events/event_64.png[/img]{%champion%/'s lip curls upwards into a disgusted snarl, his eyes narrowing. His right leg rising into the air, abruptly stomping down like a child throwing a tantrum rather than a distinguished student. He even clenches his fist and seems poised to go into a rage, a tear welling up in the corner of his eye. Just as you think he is about to scream, his mouth opens and %champion% speaks - a quiver in his voice, turning his chin towards the heavens.%SPEECH_ON%I… will prove you wrong. I shall not be insulted in such a way. By my own master, my own -idol- even! I shall go. I- I shall slay this wretched hasbeen! And show you I can do this!%SPEECH_OFF%He sniffles and turns before you can even form a response to such an audacious display of immaturity from one of your own students. He immediately storms off and begins to gather his things, grasping his blade and donning his armor with speed you've never seen before. Tightening his boot laces and rising back up, standing tall as he can.%SPEECH_ON%Follow me if you'd like, I care not. You will witness greatness! I shall fell this knave in a single stroke of my blade. Not because of what you have taught me, master, but because I have outgrown your limitations! Mark. My. Words.%SPEECH_OFF%Without another word, he storms out of the camp, in the direction of %townname%. Your students give wary glances towards you, mixed emotions amongst them as some murmur in surprise, balk at such brazen disrespect, or subtly make bets with one another on the outcome. In an attempt to salvage the situation, you point towards a couple of your students, ordering them to accompany %champion% and make sure he doesn't do anything stupid. They oblige immediately, turning and jogging after him.}"
        ru = "[img]gfx/ui/events/event_64.png[/img]{%champion% сводит губы в отвратительную гримасу, сузив глаза. Он поднимает правую ногу и резко опускает её вниз, словно это капризный ребёнок закатывает истерику, а не выдающийся ученик. Он сжимает свои кулаки и выглядит так, словно готовится впасть в ярость, слёзы наворачиваются на краю глаз. Только вы подумали, что он вот-вот завопит, %champion% открывает рот и изрекает с дрожью в голосе, закинув свою голову назад и направив свой подбородок в сторону неба.%SPEECH_ON%Я... докажу, что вы ошибаетесь. Я не потерплю унижения даже от собственного учителя, моего кумира! Я обязан идти. Я... я должен сразить этого жалкого старика! И я докажу всем, что могу это сделать!%SPEECH_OFF%Он фыркает и тот час же отворачивается от вас ещё до того, как вы успеваете как-либо среагировать на это представление, на это дерзкое проявление незрелости от одного из ваших собственных учеников. Он тут же срывается с места и начинает собирать своё снаряжение, схватив меч и напялив на себя доспехи с невиданной ранее скоростью. Затянув шнурки на ботинках, он вытягивается настолько высоко, насколько он способен в этот момент.%SPEECH_ON%Последуете за мной или нет, - меня это не заботит. Вы всё равно будете свидетелями моего триумфа! Я сражу этого выскочку одним взмахом своего клинка. Не потому, что вы меня так меня попросили, учитель, а потому, что я перерос установленные вами ограничения! Помяните. Мои. Слова.%SPEECH_OFF%Более не произнеся ни единого слова, он выбегает из лагеря, направившись в сторону города %townname%. Ваши ученики одаряют вас настороженными взглядами, смешанные эмоции испытывает каждый из них, они удивленно бормочут по поводу столь явно проявленного неуважения и перешёптываясь между собой делают ставки друг с другом на исход сего события. Пытаясь спасти ситуацию, вы приказывая паре учеников составить компанию этому беглецу и убедиться, что %champion% не натворит глупостей. Они реагируют незамедлительно, помчавшись трусцой вслед за ним.}"
    }
    {
        en = "A debilitating shot aimed at the knees of your target to cripple their ability to move and defend themselves. Can only be used against targets who can receive leg [injuries|Concept.InjuryTemporary]."
        ru = "Выстрелить в колено цели, чтобы ослабить её, обездвижить и лишить возможности защищаться. Можно использовать только против целей, которые могут получить [травму|Concept.InjuryTemporary]."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("You and allies of your faction within " + ::MSU.Text.colorPositive("4") + " tiles who have at least " + ::MSU.Text.colorNegative("10") + " [Fatigue|Concept.Fatigue] remaining gain the [$ $|Skill+adrenaline_effect] effect and build " + ::MSU.Text.colorNegative("10") + " [Fatigue|Concept.Fatigue]")
        mode = "pattern"
        en = "You and allies of your faction within <v:val_tag> tiles who have at least <v2:val_tag> [Fatigue|Concept.Fatigue] remaining gain the [$ $|Skill+adrenaline_effect] effect and build <v3:val_tag> [Fatigue|Concept.Fatigue]"
        ru = "В пределах <v> клеток члены и союзники отряда, у которых осталось не менее <v2> [выносливости|Concept.Fatigue] получают эффект [Адреналин|Skill+adrenaline_effect] и накапливают <v3> [усталости|Concept.Fatigue]"
    }
    {
        en = "Will trigger a negative [morale check|Concept.MoraleCheck] for the character hit and all adjacent enemies"
        ru = "Вызывает отрицательную [проверку боевого духа|Concept.MoraleCheck] для персонажа, в которого попали, и всех рядом стоящих врагов"
    }
    {
        en = "Prepare to attack any target in your attack range who gets hit by an ally."
        ru = "Приготовиться ударить цель на которую нападёт союзник. В пределах досягаемости оружия персонажа."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorNegative("Cannot be used while [engaged|Concept.ZoneOfControl] in melee"))
        mode = "pattern"
        en = "<o:tag>Cannot be used while [engaged|Concept.ZoneOfControl] in melee<c:tag>"
        ru = "<o>Нельзя использовать, если персонаж [вовлечён|Concept.ZoneOfControl] в ближний бой<c>"
    }
    {
        en = "Once per [turn|Concept.Turn], the second successful use against the same target refunds all of its [Action Point|Concept.ActionPoints] cost"
        ru = "Один раз за [ход|Concept.Turn], второе успешное применение против той же цели возвращает все [ОД|Concept.ActionPoints], затраченные на это умение"
    }
    {
        // text = ::MSU.Text.colorNegative("Cannot be used while Rooted")
        mode = "pattern"
        en = "<o:tag>Cannot be used while Rooted<c:tag>"
        ru = "<o>Нельзя использовать, пока персонаж обездвижен<c>"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Any adjacent attacker who misses a melee attack against this character has a " + ::MSU.Text.colorPositive(this.m.StunChance + "%") + " chance to be [$ $|Skill+stunned_effect], " + ::MSU.Text.colorPositive(this.m.DazeChance + "%") + " chance to be [$ $|Skill+dazed_effect] and " + ::MSU.Text.colorPositive(this.m.StaggerChance + "%") + " chance to be [$ $|Skill+staggered_effect]")
        mode = "pattern"
        en = "Any adjacent attacker who misses a melee attack against this character has a <v:val_tag> chance to be [$ $|Skill+stunned_effect], <v2:val_tag> chance to be [$ $|Skill+dazed_effect] and <v3:val_tag> chance to be [$ $|Skill+staggered_effect]"
        ru = "Любой враг, стоящий рядом с персонажем и промахнувшийся по нему в ближнем бою, имеет <v> шанс получить эффект [Оглушён|Skill+stunned_effect], <v2> [Выбит дух|Skill+dazed_effect] и <v3> [Ошеломлён|Skill+staggered_effect]"
    }
    {
        en = "This character used to move around freely like you, but then he took arrow to the knee."
        ru = "Раньше этот персонаж порхал по полю боя, но потом получил стрелу в колено."
    }
    {  // noqa: unmatched
        // text = ::Reforged.Mod.Tooltips.parseString("The next melee attack has a " + chanceStr + " to hit the head and deals " + ::MSU.Text.colorizeMultWithText(this.m.HeadshotDamageMult) + " damage on a such a hit")
        mode = "pattern"
        en = "The next melee attack has a <v:val_tag> chance to hit the head and deals <v2:val_tag> <w:word> damage on a such a hit"
        ru = "У следующей атаки ближнего боя <v> к шансу попасть в голову, такое попадание наносит на <v2> <w:t?> урона"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "The next melee attack has a chance equal to <p:val_tag> of [Melee Skill|Concept.MeleeSkill] to hit the head and deals <v2:val_tag> <w:word> damage on a such a hit"
        ru = "У следующей атаки ближнего боя шанс попасть в голову равен <p> от [навыка ближнего боя|Concept.MeleeSkill], такое попадание наносит на <v2> <w:t?> урона"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorizeValue(this.m.InitiativeModifier, {AddSign = true}) + " [Initiative|Concept.Initiative] until the start of the your [turn|Concept.Turn] in the next [round|Concept.Round]")
        mode = "pattern"
        en = "<v:val_tag> [Initiative|Concept.Initiative] until the start of the your [turn|Concept.Turn] in the next [round|Concept.Round]"
        ru = "<v> к [инициативе|Concept.Initiative] до начала [хода|Concept.Turn] персонажа в следующем [раунде|Concept.Round]"
    }
    {
        en = "Every time an enemy gets hit in this character's attack range by an ally, this character perform a free attack against that enemy with reduced damage."
        ru = "Каждый раз, когда союзник попадает по врагу в пределах досягаемости этого персонажа, тот бесплатно атакует этого врага с уменьшенным уроном."
    }
    {
        // text = "The campaign will end if a total of " + ::MSU.Text.colorNegative(this.m.DaysWithoutRecruitsMax) + " days pass with fewer than " + ::MSU.Text.colorNegative(this.m.NumRecruitsRequired) + " recruits in your company. Currently " + ::MSU.Text.colorNegative(this.m.DaysWithoutRecruits) + " such days have passed"
        mode = "pattern"
        en = "The campaign will end if a total of <v:val_tag> days pass with fewer than <v2:val_tag> recruits in your company. Currently <v3:val_tag> such days have passed"
        ru = "Кампания завершится, если дней, когда в отряде меньше новобранцев, чем <v2>, наберётся <v>. Сейчас таких дней: <v3>"
    }
    {
        en = "Energy radiates from the within this character thanks to having ingested a fiery concoction."
        ru = "Благодаря приёму огненного снадобья этот персонаж полон энергии."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(::MSU.Text.colorNegative("+" + this.m.HitChanceIncrease) + " [Melee Skill|Concept.MeleeSkill] or ignore shield defense when attacking:")
        mode = "pattern"
        en = "<v:val_tag> [Melee Skill|Concept.MeleeSkill] or ignore shield defense when attacking:"
        ru = "<v> к [навыку ближнего боя|Concept.MeleeSkill] или игнорирование защиты от щита при атаке:"
    }
    {
        en = "The damage bonus will be lost upon swapping an item or [waiting|Concept.Wait] or ending your [turn|Concept.Turn]"
        ru = "Бонус к урону будет потерян при смене любого предмета, после [ожидания|Concept.Wait] или завершения [хода|Concept.Turn]"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Will expire upon using [Wait|Concept.Wait] or [$ $|Skill+recover_skill] or getting [$ $|Skill+stunned_effect], rooted, or [$ $|Skill+staggered_effect] or ending the [turn|Concept.Turn] with more than " + ::Math.floor(this.getContainer().getActor().getActionPointsMax() / 2) + " [Action Points|Concept.ActionPoints] remaining")
        mode = "pattern"
        en = "Will expire upon using [Wait|Concept.Wait] or [$ $|Skill+recover_skill] or getting [$ $|Skill+stunned_effect], rooted, or [$ $|Skill+staggered_effect] or ending the [turn|Concept.Turn] with more than <n:int> [Action Points|Concept.ActionPoints] remaining"
        ru = "Пропадёт при выборе [ожидания|Concept.Wait] или умения [$ $|Skill+recover_skill], от эффектов [$ $|Skill+stunned_effect] и [$ $|Skill+staggered_effect], при обездвиживании или если к концу [хода|Concept.Turn] осталось больше <n> [ОД|Concept.ActionPoints]"
    }
]);
::Rosetta.add(rosetta, {js = true}, [
    // Titles in the character screen and the hire dialog
    {
        en = "Perks"
        ru = "Навыки"
    }
    {
        en = "Perk Groups"
        ru = "Группы навыков"
    }
]);
