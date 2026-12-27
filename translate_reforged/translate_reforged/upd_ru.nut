local rosetta = {
    mod = {id = "mod_upd", version = "0.1.2"}
    author = "hackflow"
    lang = "ru"
    min_rosetta = "0.7.0"
}

if (!("Rosetta" in getroottable())) return;
if ("checkVersion" in ::Rosetta) { if (!::Rosetta.checkVersion(rosetta)) return }
else if (::Hooks.SQClass.ModVersion(::Rosetta.Version) < ::Hooks.SQClass.ModVersion(rosetta.min_rosetta)) return;

local pairs = [
    // FILE: upd/config.nut
    {
        en = "Requires"
        ru = "Требуется"
    }
    {
        en = "Passive"
        ru = "Пассивные эффекты"
    }
    {
        en = "Active"
        ru = "Активные эффекты"
    }
    {
        en = "One-Time Effect"
        ru = "Одноразовый эффект"
    }
    // en = "<::MSU.Text.color(this.getHeaderColor(_headerType), [u]this.getHeaderString(_headerType):[/u])>"
    // en = "<::MSU.Text.color(this.getHeaderColor(_headerType), [u]this.getHeaderString(_headerType):  + _heading[/u])>"
    // FILE: upd/vanilla_perk_descriptions.nut
    {
        en = "Relentless"
        ru = "Упорный"
    }
    {
        en = "Don't slow down!"
        ru = "Не останавливайся!"
    }
    {
        // "Initiative is reduced only by [color=" + ::Const.UI.Color.NegativeValue + "]50%[/color] of your accumulated Fatigue, instead of all of it.",
        mode = "pattern"
        en = "Initiative is reduced only by <v:val_tag> of your accumulated Fatigue, instead of all of it."
        ru = "Инициатива персонажа снижается только на <v> накопленной усталости"
    }
    {
        en = "Using the 'Wait' command will no longer give you a penalty to Initiative in the next round."
        ru = "Использование ожидания в бою более не даёт штрафа к инициативе персонажа на следующий ход."
    }
    {
        en = "Rotation"
        ru = "Рокировка"
    }
    {
        en = "Allows to switch places with an adjacent allied character while ignoring Zone of Control."
        ru = "Позволяет поменяться местами с рядом стоящим союзником, игнорируя зону контроля противника."
    }
    {
        en = "Does not work if either character is stunned, rooted or otherwise disabled."
        ru = "Не работает, если один из персонажей оглушён, обездвижен или иным образом выведен из строя."
    }
    {
        en = "Footwork"
        ru = "Изворотливость"
    }
    {
        en = "Allows to leave a Zone of Control without triggering free attacks."
        ru = "Позволяет избежать свободных атак противника при попытке покинуть его зону контроля."
    }
    {
        en = "Indomitable"
        ru = "Непоколебимый"
    }
    {
        // "Grants a [color=" + ::Const.UI.Color.PositiveValue + "]50%[/color] damage reduction and immunity to being stunned, knocked back or grabbed for one turn."
        mode = "pattern"
        en = "Grants a <v:val_tag> damage reduction and immunity to being stunned, knocked back or grabbed for one turn."
        ru = "На один ход предоставляет:\n• уменьшение входящего урона на <v>;\n• невосприимчивость к оглушению, отталкиванию или захвату."
    }
    {
        en = "Rally fleeing allies, and raise morale of all nearby allies to a steady level."
        ru = "Повышает боевой дух ближайших союзников до 'уравновешенного', даже если они бегут с поля боя."
    }
    {
        en = "The higher the Resolve of the character using the skill, the higher the chance to succeed."
        ru = "Чем выше решимость персонажа, который применяет умение, тем выше шанс на успех."
    }
    {
        en = "Adrenaline"
        ru = "Адреналин"
    }
    {
        en = "Feel the adrenaline rushing through your veins!"
        ru = "Почувствуй пульсацию адреналина в своих венах!"
    }
    {
        en = "Puts you first in the turn order for the next round, to have another turn before your enemies do."
        ru = "Позволяет персонажу действовать первым на следующий ход, опережая противников."
    }
    {
        en = "Fearsome"
        ru = "Устрашающий"
    }
    {
        en = "Make them scatter and flee!"
        ru = "Заставь их разбежаться в ужасе!"
    }
    {
        en = "Any attack that inflicts at least 1 point of damage to hitpoints triggers a morale check for the opponent with an additional penalty."
        ru = "Любая атака персонажа, наносящая хотя бы одну единицу урона ОЗ, запускает проверку боевого духа противника с дополнительным штрафом."
    }
    {
        // "This penalty is [color=" + ::Const.UI.Color.NegativeValue + "]20%[/color] of (Resolve - 10)",
        mode = "pattern"
        en = "This penalty is <v:val_tag> of (Resolve - 10)"
        ru = "Этот штраф составляет <v> от (решимость - 10)."
    }
    {
        en = "The penalty can not be greater than 20."
        ru = "Штраф не может быть больше 20-ти."
    }
    {
        en = "Go for the head!"
        ru = "Целься в голову!"
    }
    {
        en = "Hitting the head of a target will give you a guaranteed hit to the head also with your next hit."
        ru = "За каждое попадание по голове противника, персонаж получает 100% шанс попадания в голову при следующей атаке."
    }
    {
        en = "Connecting with your hit will reset the effect."
        ru = "Если персонаж попал по противнику второй раз, то эффект от навыка сбрасывается."
    }
    {
        en = "A miss does not reset the effect."
        ru = "В случае промаха эффект от навыка не сбрасывается."
    }
    {
        en = "Adapt to your opponent's moves!"
        ru = "Подстройся под движения противника!"
    }
    {
        // "Gain an additional stacking [color=" + ::Const.UI.Color.PositiveValue + "]+10%[/color] chance to hit with each attack that misses an opponent.",
        mode = "pattern"
        en = "Gain an additional stacking <v:val_tag> chance to hit with each attack that misses an opponent."
        ru = "За каждый свой промах, персонаж получает дополнительные <v> к шансу на попадание."
    }
    {
        en = "Bonus is reset upon landing a hit."
        ru = "Бонус накапливается, пока удар не достигнет цели."
    }
    {
        // "Inflict additional [color=" + ::Const.UI.Color.PositiveValue + "]20%[/color] damage against targets that have sustained any injury effects, like a broken arm."
        mode = "pattern"
        en = "Inflict additional <v:val_tag> damage against targets that have sustained any injury effects, like a broken arm."
        ru = "Наносит дополнительные <v> урона по целям, страдающим от любой травмы, например, от сломанной руки."
    }
    {
        en = "Hits to the head no longer cause critical damage to this character."
        ru = "Попадания по голове больше не вызывают критических повреждений у данного персонажа."
    }
    {
        en = "Anticipation"
        ru = "Предвидение"
    }
    {
        // "When being attacked with ranged weapons, gain [color=" + ::Const.UI.Color.PositiveValue + "]1 + 10% of your base Ranged Defense[/color] as additional Ranged Defense per tile that the attacker is away.",
        mode = "pattern"
        en = "When being attacked with ranged weapons, gain <o:tag>1 + 10% of your base Ranged Defense<c:tag> as additional Ranged Defense per tile that the attacker is away."
        ru = "Персонаж, атакованный любым стрелковым оружием, получает бонус к защите в дальнем бою. За каждую клетку до стрелка защита увеличивается на <o>1, а также ещё на 10% от базового значения защиты персонажа в дальнем бою<c>."
    }
    {
        // "This bonus is always at least [color=" + ::Const.UI.Color.PositiveValue + "]+10[/color] to Ranged Defense."
        mode = "pattern"
        en = "This bonus is always at least <v:val_tag> to Ranged Defense."
        ru = "При этом, увеличение защиты в дальнем бою от данного навыка не может быть меньше, чем <v>."
    }
    {
        en = "Keep it together!"
        ru = "Держи себя в руках!"
    }
    {
        // "Any negative status effect with a finite duration (e.g. Bleeding, Charmed) has its duration reduced to [color=" + ::Const.UI.Color.NegativeValue + "]1[/color] turn.",
        mode = "pattern"
        en = "Any negative status effect with a finite duration (e.g. Bleeding, Charmed) has its duration reduced to <v:val_tag> turn."
        ru = "Любой отрицательный эффект, имеющий продолжительность (кровотечение, очарование), длится лишь <v> ход."
    }
    {
        en = "Status effects that have their effects grow weaker over several turns (e.g. Goblin Poison) are at their weakest state from the start."
        ru = "Эффекты, ослабевающие со временем (например, яд гоблинов), имеют минимальное значение с самого начала действия."
    }
    {
        en = "Dodge"
        ru = "Уклонение"
    }
    {
        en = "Too fast for you!"
        ru = "Слишком быстр для тебя!"
    }
    {
        // "Gain [color=" + ::Const.UI.Color.PositiveValue + "]15%[/color] of the character\'s current Initiative as a bonus to Melee and Ranged Defense."
        mode = "pattern"
        en = "Gain <v:val_tag> of the character's current Initiative as a bonus to Melee and Ranged Defense."
        ru = "Персонаж получает <v> от текущего значения инициативы в качестве бонуса к защите в ближнем и дальнем бою."
    }
    {
        en = "Nimble"
        ru = "Ловкач"
    }
    {
        en = "Specialize in light armor! By nimbly dodging or deflecting blows, convert any hits to glancing hits."
        ru = "Стань специалистом по лёгкой броне! Ловко уклоняясь или отражая удары, преобразуйте любые атаки в скользящие удары."
    }
    {
        // "Hitpoint damage taken is reduced by up to [color=" + ::Const.UI.Color.PositiveValue + "]60%[/color]",
        mode = "pattern"
        en = "Hitpoint damage taken is reduced by up to <v:val_tag>"
        ru = "Входящий урон по ОЗ сокращается на <v>."
    }
    {
        // "This bonus is lowered exponentially by the total penalty to Maximum Fatigue from body and head armor above [color=" + ::Const.UI.Color.PositiveValue + "]15[/color].",
        mode = "pattern"
        en = "This bonus is lowered exponentially by the total penalty to Maximum Fatigue from body and head armor above <v:val_tag>."
        ru = "Это уменьшение снижается с ростом штрафа к выносливости от доспехов и шлема, если он превышает <v> единиц."
    }
    {
        en = "Brawny does not affect this perk."
        ru = "Навык 'Двужильный' не влияет на значение уменьшения урона."
    }
    {
        en = "Does not affect damage from mental attacks or status effects."
        ru = "Не влияет на урон от ментальных атак или эффектов состояния."
    }
    {
        en = "Specialize in heavy armor!"
        ru = "Стань специалистом по тяжёлой броне!"
    }
    {
        // "Armor damage taken is reduced by a percentage equal to [color=" + ::Const.UI.Color.PositiveValue + "]5%[/color] of the current total armor value of both body and head armor.",
        mode = "pattern"
        en = "Armor damage taken is reduced by a percentage equal to <v:val_tag> of the current total armor value of both body and head armor."
        ru = "Урон, наносимый броне персонажа, снижается на процент, равный <v> от текущей суммарной прочности доспеха и шлема."
    }
    {
        en = "Duelist"
        ru = "Дуэлянт"
    }
    {
        en = "Become one with your weapon and go for the weak spots!"
        ru = "Стань единым целым со своим оружием и поражай уязвимые точки в защите противника!"
    }
    {
        en = "One-Handed Weapon, Unarmed"
        ru = "Одноручное оружие, без оружия"
    }
    {
        // "With the offhand free or carrying a throwable tool (e.g. throwing net), an additional [color=" + ::Const.UI.Color.PositiveValue + "]+25%[/color] of any damage ignores armor."
        mode = "pattern"
        en = "With the offhand free or carrying a throwable tool (e.g. throwing net), an additional <v:val_tag> of any damage ignores armor."
        ru = "Если вторая рука персонажа с навыком 'Дуэлянт' свободна или сжимает метательное приспособление (например, ловчую сеть или фляжку с кислотой), то дополнительные <v> от наносимого урона будут игнорировать броню (урон по ОЗ)."
    }
    {
        en = "Cripple your enemies!"
        ru = "Покалечь врага!"
    }
    {
        // "Lowers the threshold to inflict injuries by [color=" + ::Const.UI.Color.NegativeValue + "]33%[/color] for both melee and ranged attacks."
        mode = "pattern"
        en = "Lowers the threshold to inflict injuries by <v:val_tag> for both melee and ranged attacks."
        ru = "Снижает порог урона, необходимый для нанесения травм, на <v> для ближних и дальних атак."
    }
    {
        en = "Looking for this?"
        ru = "Не это ли ищешь?"
    }
    {
        en = "Swapping any item in battle except for shields becomes a free action with no Action Point cost once every turn."
        ru = "Смена предметов в бою, за исключением щитов, не тратит ОД один раз за ход."
    }
    {
        en = "Bullseye"
        ru = "В яблочко"
    }
    {
        en = "Nailed it!"
        ru = "Ровно промеж глаз!"
    }
    {
        // "The penalty to hitchance when shooting at a target you have no clear line of fire to is reduced from [color=" + ::Const.UI.Color.NegativeValue + "]75%[/color] to [color=" + ::Const.UI.Color.NegativeValue + "]50%[/color] for ranged weapons."
        mode = "pattern"
        en = "The penalty to hitchance when shooting at a target you have no clear line of fire to is reduced from <v:val_tag> to <v2:val_tag> for ranged weapons."
        ru = "Штраф к точности попадания по цели вне прямой линии огня снижается с <v> до <v2> для любого стрелкового и метательного оружия."
    }
    {
        en = "Berserk"
        ru = "Берсерк"
    }
    {
        en = "RAAARGH!"
        ru = "Познай первобытную ярость!"
    }
    {
        // "Once per turn, upon killing an enemy, [color=" + ::Const.UI.Color.PositiveValue + "]4[/color] Action Points are immediately regained.",
        mode = "pattern"
        en = "Once per turn, upon killing an enemy, <v:val_tag> Action Points are immediately regained."
        ru = "Один раз за ход, при убийстве врага, персонаж восстанавливает <v> ОД."
    }
    {
        en = "Characters can not regain more than their maximum Action Points and no more than 4 for a single attack."
        ru = "Невозможно превысить максимальное количество ОД персонажа, а также восстановить больше 4 ОД за одну атаку."
    }
    {
        en = "Go into a killing frenzy!"
        ru = "Познай боевое безумие!"
    }
    {
        // "A kill increases all damage by [color=" + ::Const.UI.Color.PositiveValue + "]25%[/color] for 2 turns.",
        mode = "pattern"
        en = "A kill increases all damage by <v:val_tag> for 2 turns."
        ru = "Убийство врага увеличивает весь урон персонажа на <v> на два хода."
    }
    {
        en = "Does not stack, but another kill will reset the timer."
        ru = "Эффект не суммируется, но следующее убийство восстанавливает длительность навыка."
    }
    {
        en = "Brawny"
        ru = "Двужильный"
    }
    {
        // "The fatigue and initiative penalty from wearing armor and helmet is reduced by [color=" + ::Const.UI.Color.NegativeValue + "]30%[/color]."
        mode = "pattern"
        en = "The fatigue and initiative penalty from wearing armor and helmet is reduced by <v:val_tag>."
        ru = "Штраф к выносливости и инициативе от надетых доспеха и шлема сокращается на <v>."
    }
    {
        en = "Taunt"
        ru = "Провокация"
    }
    {
        en = "Makes the targeted opponent take offensive actions instead of defensive ones, and attack the taunting character over another, potentially more vulnerable one."
        ru = "Заставляет противников забыть о защите и броситься в атаку на персонажа, применившего умение, вместо более предпочтительных целей."
    }
    {
        en = "Bring it on!"
        ru = "К бою готов!"
    }
    {
        // "Hitpoints are increased by [color=" + ::Const.UI.Color.PositiveValue + "]25%[/color], which also reduces the chance to sustain debilitating injuries when being hit."
        mode = "pattern"
        en = "Hitpoints are increased by <v:val_tag>, which also reduces the chance to sustain debilitating injuries when being hit."
        ru = "Увеличивает ОЗ на <v>, что снижает шанс получить травму, когда персонажу наносят урон."
    }
    {
        en = "Learn to better deflect hits to the side instead of blocking them head on."
        ru = "Персонаж обучается обращению с щитом, чтобы отклонять удары при помощи щита, а не просто блокировать их."
    }
    {
        en = "Shield"
        ru = "Щит"
    }
    {
        // "The shield defense bonus is increased by [color=" + ::Const.UI.Color.PositiveValue + "]25%[/color]. This also applies to the additional defense bonus of the Shieldwall skill.",
        mode = "pattern"
        en = "The shield defense bonus is increased by <v:val_tag>. This also applies to the additional defense bonus of the Shieldwall skill."
        ru = "Защитные бонусы щита увеличиваются на <v>. Эффект также распространяется на бонус от умения 'Стена щитов'."
    }
    {
        // "Shield damage received is reduced by [color=" + ::Const.UI.Color.NegativeValue + "]50%[/color] to a minimum of 1.",
        mode = "pattern"
        en = "Shield damage received is reduced by <v:val_tag> to a minimum of 1."
        ru = "Кроме того, урон принимаемый щитом уменьшен на <v> вплоть до минимума в 1 единицу прочности."
    }
    {
        // "The \'Knock Back\' skill gains [color=" + ::Const.UI.Color.PositiveValue + "]+15%[/color] chance to hit."
        mode = "pattern"
        en = "The 'Knock Back' skill gains <v:val_tag> chance to hit."
        ru = "Умение 'Отбрасывание' получает <v> к шансу на попадание."
    }
    {
        en = "Once per battle, upon receiving a killing blow, survive instead with a few hitpoints left and have all damage over time effects (e.g. bleeding, poisoned) cured."
        ru = "Один раз за бой, получив смертельный удар, персонаж выживет с парой ОЗ. Все отрицательные эффекты, наносящие урон (отравление, кровотечение), при этом излечиваются."
    }
    {
        en = "When this effect triggeres, gain increased stats until your next turn"
        ru = "Когда срабатывает этот эффект, персонаж получает увеличенные показатели до следующего хода."
    }
    {
        en = "Unlock two extra bag slots to carry all your favorite things."
        ru = "Становятся доступны две дополнительные ячейки."
    }
    {
        en = "Items placed in bags no longer give a penalty to Maximum Fatigue, except for two-handed weapons."
        ru = "Помещённые в поясные сумки вещи, за исключением двуручного оружия, больше не дают штрафов к выносливости."
    }
    {
        en = "Student"
        ru = "Ученик"
    }
    {
        en = "Everything can be learned if you put your mind to it."
        ru = "Всё можно изучить, если прикладывать усилия."
    }
    {
        en = "At the eleventh character level, you gain an additional perk point and this perk becomes inert."
        ru = "По достижении одиннадцатого уровня он получит дополнительный навык, а этот станет неактивным."
    }
    {
        en = "Playing the 'Manhunters' origin, your indebted get the perk point refunded at the seventh character level."
        ru = "При выборе происхождения 'Погонщики рабов' непрощённые получат дополнительный навык на седьмом уровне."
    }
    {
        // "Gain additional [color=" + ::Const.UI.Color.PositiveValue + "]20%[/color] experience from battle."
        mode = "pattern"
        en = "Gain additional <v:val_tag> experience from battle."
        ru = "Персонаж получает дополнительно <v> опыта за бой."
    }
    {
        en = "Gifted"
        ru = "Одарённый"
    }
    {
        en = "Mercenary life comes easy when you're naturally gifted."
        ru = "Одарённому наёмнику живётся легче."
    }
    {
        en = "Instantly gain a levelup to increase this character's attributes with maximum rolls, but without talents."
        ru = "Персонаж моментально получит уровень, позволяющий увеличить его характеристики на максимально возможное значение без учёта талантов."
    }
    {
        en = "Pathfinder"
        ru = "Следопыт"
    }
    {
        en = "Learn to move on difficult terrain."
        ru = "Научитесь передвигаться по труднопроходимой местности."
    }
    {
        // "Action Point costs for movement on all terrain is reduced by [color=" + ::Const.UI.Color.NegativeValue + "]-1[/color] to a minimum of 2 Action Points per tile, and Fatigue cost is reduced to half.",
        mode = "pattern"
        en = "Action Point costs for movement on all terrain is reduced by <v:val_tag> to a minimum of 2 Action Points per tile, and Fatigue cost is reduced to half."
        ru = "Персонажу с этим навыком понадобится на <v> ОД меньше при передвижении по любой местности вплоть до минимума в 2 ОД за клетку, а затраты выносливости снижены в 2 раза."
    }
    {
        en = "Changing height levels also has no additional Action Point cost anymore."
        ru = "Смена высоты теперь не требует дополнительных затрат ОД."
    }
    {
        en = "An iron will is not swayed from the true path easily."
        ru = "Железная воля не позволит сбиться с праведного пути."
    }
    {
        // "Resolve is increased by [color=" + ::Const.UI.Color.PositiveValue + "]25%[/color]."
        mode = "pattern"
        en = "Resolve is increased by <v:val_tag>."
        ru = "Решимость увеличивается на <v>."
    }
    {
        en = "Underdog"
        ru = "Горемыка"
    }
    {
        en = "I'm used to it."
        ru = "Да ладно, я уже привык."
    }
    {
        en = "The defense malus due to being surrounded by opponents no longer applies to this character."
        ru = "Штрафы к защите при окружении врагами больше не действуют на данного персонажа."
    }
    {
        en = "If an attacker has the Backstabber perk, the effect of that perk is negated, and the normal defense malus due to being surrounded is applied instead."
        ru = "Эффект от навыка 'Командная работа' отменяется для атакующего, вместо этого, шанс попадания рассчитывается по обычной механике."
    }
    {
        en = "Recover"
        ru = "Передышка"
    }
    {
        // "Allows for resting a turn in order to reduce accumulated Fatigue by [color=" + ::Const.UI.Color.NegativeValue + "]50%[/color]."
        mode = "pattern"
        en = "Allows for resting a turn in order to reduce accumulated Fatigue by <v:val_tag>."
        ru = "Позволяет персонажу пропустить ход, чтобы снизить накопленную усталость на <v>."
    }
    {
        en = "Backstabber"
        ru = "Предатель"
    }
    {
        en = "Honor doesn't win you fights, stabbing the enemy where it hurts does."
        ru = "Один в поле не воин!"
    }
    {
        // "The bonus to hitchance in melee is doubled to [color=" + ::Const.UI.Color.PositiveValue + "]+10%[/color] for each ally surrounding and distracting your target."
        mode = "pattern"
        en = "The bonus to hitchance in melee is doubled to <v:val_tag> for each ally surrounding and distracting your target."
        ru = "Бонус к шансу попасть в ближнем бою удваивается с базовых +5% до <v> за каждого союзника, окружившего и отвлекающего цель."
    }
    {
        en = "I work best alone."
        ru = "Я лучше справляюсь в одиночку."
    }
    {
        // "With no ally within 3 tiles of distance, gain a [color=" + ::Const.UI.Color.PositiveValue + "]15%[/color] bonus to Melee Skill, Ranged Skill, Melee Defense, Ranged Defense, and Resolve."
        mode = "pattern"
        en = "With no ally within 3 tiles of distance, gain a <v:val_tag> bonus to Melee Skill, Ranged Skill, Melee Defense, Ranged Defense, and Resolve."
        ru = "При отсутствии союзника на расстоянии 3-х клеток персонаж получает бонус в <v> к дальнему и ближнему бою, защите в ближнем и дальнем бою, а также к решимости."
    }
    {
        en = "Learn to use the superior reach of large weapons to keep the enemy from getting close enough to land a good hit."
        ru = "Персонаж обучается обращению с двуручным оружием, чтобы не подпускать врага, и, тем самым, не давать ему возможности нанести точный удар."
    }
    {
        en = "Two-Handed Melee Weapon"
        ru = "Двуручное оружие ближнего боя"
    }
    {
        // "Each hit with a two-handed melee weapon adds a stack of Reach Advantage that increases your Melee Defense by [color=" + ::Const.UI.Color.PositiveValue + "]+5[/color], up to a maximum of 5 stacks, until this character\'s next turn.",
        mode = "pattern"
        en = "Each hit with a two-handed melee weapon adds a stack of Reach Advantage that increases your Melee Defense by <v:val_tag>, up to a maximum of 5 stacks, until this character's next turn."
        ru = "Каждое попадание двуручным оружием увеличивает исходную защиту в ближнем бою на <v>, вплоть до +25, пока не наступит следующий ход этого персонажа."
    }
    {
        en = "A single attack hitting multiple targets can add several stacks at once."
        ru = "При атаке нескольких целей одновременно, будет добавлено по +5 к защите в ближнем бою за каждого поражённого противника."
    }
    {
        en = "If you put away your weapon, you lose all stacks."
        ru = "Если убрать оружие, то накопленный бонус сбросится."
    }
    {
        en = "Overwhelm"
        ru = "Подавление"
    }
    {
        en = "Learn to take advantage of your high Initiative and prevent the enemy from attacking effectively by overwhelming them with your attacks!"
        ru = "Персонаж обучается использовать преимущества высокой инициативы для подавления противников, лишая их концентрации и вынуждая совершать ошибки в нападении."
    }
    {
        en = "With every attack, hit or miss, against an opponent that acts after you in the current round, inflict the 'Overwhelmed' status."
        ru = "При каждой атаке персонажа, успешной или нет, на врага накладывается статус 'Подавлен'."
    }
    {
        // "The \'Overwhelmed\' effect lowers both Melee Skill and Ranged Skill by [color=" + ::Const.UI.Color.NegativeValue + "]10%[/color] for one turn.",
        mode = "pattern"
        en = "The 'Overwhelmed' effect lowers both Melee Skill and Ranged Skill by <v:val_tag> for one turn."
        ru = "Эффект 'Подавлен', снижает навыки ближнего и дальнего боя на <v> на один ход."
    }
    {
        en = "The effect stacks with each attack, and can be applied to multiple targets at once with a single attack."
        ru = "Действует только на противников, ещё не совершивших свой ход. Эффект суммируется с каждой атакой и может быть применён за один удар сразу к нескольким целям."
    }
    {
        en = "Master the art of archery and pelting your opponents with arrows from afar."
        ru = "Персонаж становится мастером лука и знает как издалека осыпать врагов градом из стрел."
    }
    {
        en = "Bow"
        ru = "Лук"
    }
    {
        // "Skills build up [color=" + ::Const.UI.Color.NegativeValue + "]25%[/color] less Fatigue.",
        mode = "pattern"
        en = "Skills build up <v:val_tag> less Fatigue."
        ru = "Умения тратят на <v> меньше выносливости."
    }
    {
        // "View range is increased by [color=" + ::Const.UI.Color.PositiveValue + "]+1[/color].",
        mode = "pattern"
        en = "View range is increased by <v:val_tag>."
        ru = "Радиус обзора увеличивается на <v>."
    }
    {
        // "Maximum firing range with bows is increased by [color=" + ::Const.UI.Color.PositiveValue + "]+1[/color]."
        mode = "pattern"
        en = "Maximum firing range with bows is increased by <v:val_tag>."
        ru = "Максимальная дальность стрельбы из лука увеличивается на <v>."
    }
    {
        en = "Master crossbows and firearms, and learn where to aim best."
        ru = "Станьте мастером арбалета и пищали, пригвоздите врага!"
    }
    {
        en = "Crossbow, Firearm"
        ru = "Арбалет или пищаль"
    }
    {
        // "An additional [color=" + ::Const.UI.Color.PositiveValue + "]20%[/color] of damage inflicted with crossbows ignores armor.",
        mode = "pattern"
        en = "An additional <v:val_tag> of damage inflicted with crossbows ignores armor."
        ru = "Дополнительные <v> урона, наносимого арбалетом, теперь игнорируют броню (урон по ОЗ)."
    }
    {
        // "Handgonnes now require [color=" + ::Const.UI.Color.NegativeValue + "]6[/color] Action Points to reload and can be fired every turn instead of every other turn."
        mode = "pattern"
        en = "Handgonnes now require <v:val_tag> Action Points to reload and can be fired every turn instead of every other turn."
        ru = "Ручницы отныне требуют лишь <v> ОД на перезарядку и могут стрелять каждый ход вместо каждого второго."
    }
    {
        en = "Master throwing weapons to wound or kill the enemy before they even get close."
        ru = "Персонаж становится мастером метательного оружия и знает как изранить или даже убить врага раньше, чем тот успеет приблизиться."
    }
    {
        en = "Throwing Weapon"
        ru = "Метательное оружие"
    }
    {
        // "Damage is increased by [color=" + ::Const.UI.Color.PositiveValue + "]30%[/color] when attacking at 2 tiles of distance.",
        mode = "pattern"
        en = "Damage is increased by <v:val_tag> when attacking at 2 tiles of distance."
        ru = "Наносимый урон увеличивается на <v> при атаке на расстоянии 2 клетки."
    }
    {
        // "Damage is increased by [color=" + ::Const.UI.Color.PositiveValue + "]20%[/color] when attacking at 3 tiles of distance."
        mode = "pattern"
        en = "Damage is increased by <v:val_tag> when attacking at 3 tiles of distance."
        ru = "Наносимый урон увеличивается на <v> при атаке на расстоянии 3 клетки."
    }
    {
        en = "Master combat with axes and destroying shields."
        ru = "Персонаж становится мастером топора и знает как крушить щиты."
    }
    {
        en = "Axe"
        ru = "Топор"
    }
    {
        // "Split Shield damage to shields is increased by [color=" + ::Const.UI.Color.PositiveValue + "]50%[/color] when used with axes.",
        mode = "pattern"
        en = "Split Shield damage to shields is increased by <v:val_tag> when used with axes."
        ru = "Умение 'Раскол щита' наносит на <v> больше урона щитам при использовании топоров."
    }
    {
        // "Round Swing gains [color=" + ::Const.UI.Color.PositiveValue + "]+5%[/color] chance to hit.",
        mode = "pattern"
        en = "Round Swing gains <v:val_tag> chance to hit."
        ru = "Шанс попасть умением 'Круговой удар' увеличивается на <v>."
    }
    {
        en = "The Longaxe no longer has a penalty for attacking targets directly adjacent."
        ru = "Секира теперь не получает штрафа к попаданию при атаке целей, стоящих рядом."
    }
    {
        en = "Master cleavers to inflict gruesome wounds."
        ru = "Персонаж становится мастером тесака и знает как наносить ужасные раны."
    }
    {
        en = "Cleaver"
        ru = "Тесак"
    }
    {
        // "Bleeding damage inflicted by cleavers and whips is doubled to [color=" + ::Const.UI.Color.PositiveValue + "]10[/color] and [color=" + ::Const.UI.Color.PositiveValue + "]20[/color] per turn, respectively.",
        mode = "pattern"
        en = "Bleeding damage inflicted by cleavers and whips is doubled to <v:val_tag> and <v2:val_tag> per turn, respectively."
        ru = "Урон от кровотечения, вызванного тесаками и кнутами, удвоен до <v> и <v2> единиц за ход, соответственно."
    }
    {
        en = "Disarm only has half the penalty to hit."
        ru = "Умение 'Обезоружить' теперь имеет лишь 10% штрафа к попаданию вместо исходных 20%."
    }
    {
        en = "Master swift and deadly daggers."
        ru = "Персонаж становится мастером быстрого и смертоносного кинжала."
    }
    {
        en = "Dagger"
        ru = "Кинжал"
    }
    {
        en = "Stab, Puncture and Deathblow have a reduced Action Point cost to allow for an additional attack each turn."
        ru = "Умения 'Укол', 'Прокол' и 'Убийственный удар' теперь тратят меньше ОД, что даёт возможность проводить дополнительную атаку в каждом ходу."
    }
    {
        en = "Master the art of swordfighting and using your opponent's mistakes to your advantage."
        ru = "Персонаж становится мастером искусства боя на мечах и знает как превратить ошибки противника в своё преимущество."
    }
    {
        en = "Sword"
        ru = "Меч"
    }
    {
        en = "Riposte no longer has a penalty to hitchance."
        ru = "Умение 'Контратака' больше не имеет штрафа к шансу на попадание."
    }
    {
        // "Gash has a [color=" + ::Const.UI.Color.NegativeValue + "]50%[/color] lower threshold to inflict injuries.",
        mode = "pattern"
        en = "Gash has a <v:val_tag> lower threshold to inflict injuries."
        ru = "Для умения 'Вспарывание' на <v> снижен порог для нанесения травмы."
    }
    {
        // "Split and Swing no longer have a penalty to hitchance and gain [color=" + ::Const.UI.Color.PositiveValue + "]+5%[/color] chance to hit."
        mode = "pattern"
        en = "Split and Swing no longer have a penalty to hitchance and gain <v:val_tag> chance to hit."
        ru = "Умения 'Рассекание' и 'Размах' вместо штрафа получают <v> к шансу на попадание."
    }
    {
        en = "Master fighting with spears and keeping the enemy at bay."
        ru = "Персонаж становится мастером копья и знает как держать врага на расстоянии."
    }
    {
        en = "Spear"
        ru = "Копьё"
    }
    {
        en = "Spearwall is no longer disabled once an opponent manages to overcome it."
        ru = "Умение 'Стена копий' не перестаёт действовать в случае успешного подхода противника, а продолжает действовать при попытках подхода следующих противников."
    }
    {
        en = "Spearwall can now be used while adjacent to an opponent."
        ru = "Умение 'Стена копий' теперь можно использовать, находясь рядом с противником."
    }
    {
        en = "The Spetum and Warfork no longer have a penalty for attacking targets directly adjacent."
        ru = "Рунка и боевая коса теперь не получают штрафа к попаданию при атаке целей, стоящих рядом."
    }
    {
        en = "Master polearms and keeping the enemy at bay."
        ru = "Персонаж становится мастером древкового оружия и знает как держать врага на расстоянии."
    }
    {
        en = "Polearm"
        ru = "Древковое"
    }
    {
        // "Polearm skills have their Action Point cost reduced to [color=" + ::Const.UI.Color.NegativeValue + "]5[/color]",
        mode = "pattern"
        en = "Polearm skills have their Action Point cost reduced to <v:val_tag>"
        ru = "Затраты ОД на умения древкового оружия уменьшены до <v>"
    }
    {
        en = "Polearms no longer have a penalty for attacking targets directly adjacent."
        ru = "Удары древковым оружием теперь не получают штрафа к попаданию при атаке целей, стоящих рядом."
    }
    {
        en = "Master hammers and fighting against heavily armored opponents."
        ru = "Персонаж становится мастером молота и знает как сражаться с противниками в тяжёлой броне."
    }
    {
        en = "Hammer"
        ru = "Молот"
    }
    {
        // "Destroy Armor and Demolish Armor inflict [color=" + ::Const.UI.Color.PositiveValue + "]33%[/color] more damage against armor.",
        mode = "pattern"
        en = "Destroy Armor and Demolish Armor inflict <v:val_tag> more damage against armor."
        ru = "Умения 'Пробить броню' и 'Расколоть броню' теперь наносят на <v> больше урона броне."
    }
    {
        // "Shatter gains [color=" + ::Const.UI.Color.PositiveValue + "]+5%[/color] chance to hit.",
        mode = "pattern"
        en = "Shatter gains <v:val_tag> chance to hit."
        ru = "Шанс попасть умением 'Разрушение' увеличивается на <v>."
    }
    {
        en = "The Polehammer no longer has a penalty for attacking targets directly adjacent."
        ru = "Полекс теперь не получает штрафа к попаданию при атаке целей, стоящих рядом."
    }
    {
        en = "Master maces to beat your opponents into submission, armored or not."
        ru = "Персонаж становится мастером булавы и знает как поразить своих врагов, бронированных или нет."
    }
    {
        en = "Mace"
        ru = "Булава"
    }
    {
        // "Knock Out, Knock Over and Strike Down have a [color=" + ::Const.UI.Color.PositiveValue + "]100%[/color] chance to stun the target if not immune.",
        mode = "pattern"
        en = "Knock Out, Knock Over and Strike Down have a <v:val_tag> chance to stun the target if not immune."
        ru = "Оглушающие умения получают <v> шанс срабатывания, если противник не обладает невосприимчивостью к оглушению."
    }
    {
        en = "The Polemace no longer has a penalty for attacking targets directly adjacent."
        ru = "Буздыхан теперь не получает штрафа к попаданию при атаке целей, стоящих рядом."
    }
    {
        en = "Master flails and circumvent your opponent's shield."
        ru = "Персонаж становится мастером кистеня и знает как обходить щит противника."
    }
    {
        en = "Flail"
        ru = "Кистень"
    }
    {
        en = "Lash and Hail ignore the defense bonus of shields."
        ru = "Умения 'Удар в голову' и 'Град' теперь игнорируют прибавку защиты от щитов."
    }
    {
        // "Pound ignores an additional [color=" + ::Const.UI.Color.PositiveValue + "]+10%[/color] of armor on head hits.",
        mode = "pattern"
        en = "Pound ignores an additional <v:val_tag> of armor on head hits."
        ru = "При попадании в голову умением 'Отбивная' на <v> больше урона игнорирует броню."
    }
    {
        // "Thresh gains [color=" + ::Const.UI.Color.PositiveValue + "]+5%[/color] chance to hit."
        mode = "pattern"
        en = "Thresh gains <v:val_tag> chance to hit."
        ru = "Шанс попасть умением 'Мельница' увеличивается на <v>."
    }
    // en = "Colossus"
    // Not shown to the player
    // en = "Unified Perk Descriptions (UPD)"
    // en = "test fluff"
    // en = "test requirement"
    // en = "Does something"
    // en = "Does something 2"
    // en = "Does something 3"
    // en = "Does something 4"
    // en = "One Time effect 1"
    // en = "One Time effect 2"
    // en = "test footer"
]
::Rosetta.add(rosetta, pairs);
