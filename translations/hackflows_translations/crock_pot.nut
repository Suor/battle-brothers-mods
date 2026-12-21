local rosetta = {
    mod = {id = "mod_crock_pot", version = "0.10.6"}
    author = "hackflow"
    lang = "ru"
    min_rosetta = "0.6.0"
}

if (!("Rosetta" in getroottable())) return;
if ("checkVersion" in ::Rosetta) { if (!::Rosetta.checkVersion(rosetta)) return }
else if (::Hooks.SQClass.ModVersion(::Rosetta.Version) < ::Hooks.SQClass.ModVersion(rosetta.min_rosetta)) return;

local pairs = [
    // FILE: mod_crock_pot/api/hooks/entity/world/location.nut
    {
        // entry.text = ::Reforged.Mod.Tooltips.parseString("This Location is currently [$ $|Concept.Vacant] (" + hoursVacant + " hours left)");
        plural = "h"
        en = "This Location is currently <o:tag>Vacant<c:tag> (<h:int> hours left)"
        n1 = "Это место сейчас <o>покинуто<c> (осталось <h> час)"
        n2 = "Это место сейчас <o>покинуто<c> (осталось <h> часа)"
        n5 = "Это место сейчас <o>покинуто<c> (осталось <h> часов)"
    }
    {
        // entry.text = "This location is " + this.m.CP_TacticalTextOverwrite;
        mode = "pattern"
        en = "This location is <where:str>"
        ru = "Это место находится <where:t>"
    }
    // FILE: mod_crock_pot/api/hooks/items/item.nut
    // en = "image"
    // en = "progressbar"
    {
        en = "Cannot be repaired"
        ru = "Нельзя починить"
    }
    // en = "Worn in <slotName> Slot"
    {
        // text = "Worn in " + slotName + " Slot",
        en = "Worn in Mainhand Slot"
        ru = "Берётся в руку вместо оружия"
        skip_unmatched = true  // glued from a ::Const.ItemSlot key, only the torch shows it
    }
    {
        // text = "Maximum Fatigue [color=" + ::Const.UI.Color.NegativeValue + "]" + this.m.StaminaModifier + "[/color]",
        mode = "pattern"
        en = "Maximum Fatigue <v:val_tag>"
        ru = "Выносливость <v>"
    }
    // FILE: mod_crock_pot/api/hooks/items/weapons/weapon.nut
    {
        en = "Dormant Effects:"
        ru = "Дремлющие эффекты:"
    }
    // FILE: mod_crock_pot/hooks/config/character_names.nut
    {
        en = "the Ashen"
        ru = "Пепельный"
    }
    {
        en = "the Blacksmoke"
        ru = "Чёрный Дым"
    }
    {
        en = "the Blast"
        ru = "Гром"
    }
    {
        en = "the Burner"
        ru = "Поджигатель"
    }
    {
        en = "the Cinder"
        ru = "Головешка"
    }
    {
        en = "the Firestarter"
        ru = "Запальщик"
    }
    {
        en = "the Flash"
        ru = "Вспышка"
    }
    {
        en = "the Kindler"
        ru = "Растопщик"
    }
    {
        en = "the Torch"
        ru = "Факел"
    }
    {
        en = "the Scorcher"
        ru = "Опалитель"
    }
    {
        en = "the Wildfire"
        ru = "Пожар"
    }
    // en = "%randomname%"
    {
        en = "the Breaklance"
        ru = "Ломикопьё"
    }
    {
        en = "the Charger"
        ru = "Таран"
    }
    {
        en = "the Gallows Pike"
        ru = "Висельная Пика"
    }
    {
        en = "the Impaler"
        ru = "Пронзатель"
    }
    {
        en = "the Jouster"
        ru = "Поединщик"
    }
    {
        en = "the Lance"
        ru = "Копьё"
    }
    {
        en = "the Longreach"
        ru = "Длинная Рука"
    }
    {
        en = "the Piercer"
        ru = "Шило"
    }
    {
        en = "the Runthrough"
        ru = "Насквозь"
    }
    {
        en = "the Skewer"
        ru = "Вертел"
    }
    {
        en = "the Tilt"
        ru = "Наскок"
    }
    {
        en = "the Anvil"
        ru = "Наковальня"
    }
    {
        en = "the Bastion"
        ru = "Бастион"
    }
    {
        en = "the Bulwark"
        ru = "Оплот"
    }
    {
        en = "the Gate"
        ru = "Ворота"
    }
    {
        en = "the Holdfast"
        ru = "Цепкий"
    }
    {
        en = "the Ironclad"
        ru = "Железнобокий"
    }
    {
        en = "the Steadfast"
        ru = "Непреклонный"
    }
    {
        en = "the Shield"
        ru = "Щит"
    }
    {
        en = "the Unyielding"
        ru = "Несгибаемый"
    }
    {
        en = "the Wall"
        ru = "Стена"
    }
    {
        en = "the Ward"
        ru = "Страж"
    }
    // FILE: mod_crock_pot/hooks/config/tip_of_the_day.nut
    {
        en = "Crock Pot: Nachzehrer Caves are only found in the Swamp"
        ru = "Crock Pot: пещеры нахцереров встречаются только на болотах"
    }
    {
        en = "Crock Pot: Direwolf Caves are only found in the Forest"
        ru = "Crock Pot: пещеры лютоволков встречаются только в лесу"
    }
    {
        en = "Crock Pot: Webknecht Caves are only found in the Forest but not in the Snow"
        ru = "Crock Pot: пещеры сетеплётов встречаются только в лесу, но не в снегах"
    }
    {
        en = "Crock Pot: Serpent Caves can be found anywhere in the desert"
        ru = "Crock Pot: пещеры аспидов встречаются по всей пустыне"
    }
    {
        en = "Crock Pot: Lindwurm Caves are only found in the Desert or Steppe far away from civilization"
        ru = "Crock Pot: пещеры линдвурмов встречаются только в пустыне или степи, вдали от людей"
    }
    {
        en = "Crock Pot: Hyena Caves can be found anywhere in the desert"
        ru = "Crock Pot: пещеры гиен встречаются по всей пустыне"
    }
    {
        en = "Crock Pot: Bog Unhold Caves are only found in the Swamp"
        ru = "Crock Pot: пещеры болотных троллей встречаются только на болотах"
    }
    {
        en = "Crock Pot: Unhold Caves are only found in Hills or Mountains"
        ru = "Crock Pot: пещеры троллей встречаются только в холмах и горах"
    }
    {
        en = "Crock Pot: Frost Unhold Caves are only found in the Snow or in Mountains"
        ru = "Crock Pot: пещеры снежных троллей встречаются только в снегах и горах"
    }
    {
        en = "Crock Pot: If you spot wild beasts, then the Cave they came from must be nearby"
        ru = "Crock Pot: если заметили диких зверей, значит, их пещера где-то рядом"
    }
    {
        en = "Crock Pot: Beast Caves and the Beasts spawned by them are much harder to spot"
        ru = "Crock Pot: звериные пещеры и их обитателей заметить куда труднее"
    }
    // FILE: mod_crock_pot/hooks/config/world_location_names.nut
    {
        en = "Ancient"
        fm = "Древний"
        ff = "Древняя"
        fn = "Древнее"
        fp = "Древние"
    }
    {
        en = "Black"
        fm = "Чёрный"
        ff = "Чёрная"
        fn = "Чёрное"
        fp = "Чёрные"
    }
    {
        en = "Child-Snatcher's"
        fm = "Детокрадов"
        ff = "Детокрадова"
        fn = "Детокрадово"
        fp = "Детокрадовы"
    }
    {
        en = "Cold"
        fm = "Холодный"
        ff = "Холодная"
        fn = "Холодное"
        fp = "Холодные"
    }
    {
        en = "Dark"
        fm = "Тёмный"
        ff = "Тёмная"
        fn = "Тёмное"
        fp = "Тёмные"
    }
    {
        en = "Deep"
        fm = "Глубокий"
        ff = "Глубокая"
        fn = "Глубокое"
        fp = "Глубокие"
    }
    {
        en = "Echoing"
        fm = "Гулкий"
        ff = "Гулкая"
        fn = "Гулкое"
        fp = "Гулкие"
    }
    {
        en = "Flesheater's"
        fm = "Людоедов"
        ff = "Людоедова"
        fn = "Людоедово"
        fp = "Людоедовы"
    }
    {
        en = "Foul"
        fm = "Смрадный"
        ff = "Смрадная"
        fn = "Смрадное"
        fp = "Смрадные"
    }
    {
        en = "Forgotten"
        fm = "Забытый"
        ff = "Забытая"
        fn = "Забытое"
        fp = "Забытые"
    }
    {
        en = "Grim"
        fm = "Мрачный"
        ff = "Мрачная"
        fn = "Мрачное"
        fp = "Мрачные"
    }
    {
        en = "Hidden"
        fm = "Потаённый"
        ff = "Потаённая"
        fn = "Потаённое"
        fp = "Потаённые"
    }
    {
        en = "Murky"
        fm = "Сумрачный"
        ff = "Сумрачная"
        fn = "Сумрачное"
        fp = "Сумрачные"
    }
    {
        en = "Occupied"
        fm = "Обжитый"
        ff = "Обжитая"
        fn = "Обжитое"
        fp = "Обжитые"
    }
    {
        en = "Shadow"
        fm = "Теневой"
        ff = "Теневая"
        fn = "Теневое"
        fp = "Теневые"
    }
    {
        en = "Stone"
        fm = "Каменный"
        ff = "Каменная"
        fn = "Каменное"
        fp = "Каменные"
    }
    {
        en = "Uncharted"
        fm = "Неведомый"
        ff = "Неведомая"
        fn = "Неведомое"
        fp = "Неведомые"
    }
    {
        mode = "pattern"
        en = "<adj:word> Burrow"
        ru = "<adj:ff> нора"
        skip_unmatched = true  // glued at runtime from two name lists
    }
    {
        mode = "pattern"
        en = "<adj:word> Cave"
        ru = "<adj:ff> пещера"
        skip_unmatched = true  // glued at runtime from two name lists
    }
    {
        mode = "pattern"
        en = "<adj:word> Cavern"
        ru = "<adj:fn> подземелье"
        skip_unmatched = true  // glued at runtime from two name lists
    }
    {
        mode = "pattern"
        en = "<adj:word> Den"
        ru = "<adj:ff> берлога"
        skip_unmatched = true  // glued at runtime from two name lists
    }
    {
        mode = "pattern"
        en = "<adj:word> Grotto"
        ru = "<adj:fm> грот"
        skip_unmatched = true  // glued at runtime from two name lists
    }
    {
        mode = "pattern"
        en = "<adj:word> Hollow"
        ru = "<adj:ff> расселина"
        skip_unmatched = true  // glued at runtime from two name lists
    }
    {
        mode = "pattern"
        en = "<adj:word> Lair"
        ru = "<adj:fn> логово"
        skip_unmatched = true  // glued at runtime from two name lists
    }
    {
        mode = "pattern"
        en = "<adj:word> Nest"
        ru = "<adj:fn> гнездо"
        skip_unmatched = true  // glued at runtime from two name lists
    }
    {
        mode = "pattern"
        en = "<adj:word> Tangle"
        ru = "<adj:fm> бурелом"
        skip_unmatched = true  // glued at runtime from two name lists
    }
    {
        mode = "pattern"
        en = "<adj:word> Warren"
        ru = "<adj:fp> катакомбы"
        skip_unmatched = true  // glued at runtime from two name lists
    }
    // en = "Burrow"
    // en = "Cave"
    // en = "Cavern"
    // en = "Den"
    // en = "Grotto"
    // en = "Hollow"
    // en = "Lair"
    // en = "Nest"
    // en = "Tangle"
    // en = "Warren"
    {
        en = "Bewitched"
        fm = "Заколдованный"
        ff = "Заколдованная"
    }
    {
        en = "Crone's"
        fm = "Старухин"
        ff = "Старухина"
    }
    {
        en = "Cursewood"
        fm = "Гиблый"
        ff = "Гиблая"
    }
    {
        en = "Cursed"
        fm = "Проклятый"
        ff = "Проклятая"
    }
    {
        en = "Crooked"
        fm = "Кособокий"
        ff = "Кособокая"
    }
    {
        en = "Deceiver's"
        fm = "Лиходеев"
        ff = "Лиходеева"
    }
    {
        en = "Hag's"
        fm = "Каргин"
        ff = "Каргина"
    }
    {
        en = "Hexroot"
        fm = "Порченый"
        ff = "Порченая"
    }
    {
        en = "Witchbound"
        fm = "Ведьмин"
        ff = "Ведьмина"
    }
    {
        en = "Whispering"
        fm = "Шепчущий"
        ff = "Шепчущая"
    }
    {
        mode = "pattern"
        en = "<adj:word> Cabin"
        ru = "<adj:ff> изба"
        skip_unmatched = true  // glued at runtime from two name lists
    }
    {
        mode = "pattern"
        en = "<adj:word> Hut"
        ru = "<adj:ff> хижина"
        skip_unmatched = true  // glued at runtime from two name lists
    }
    {
        mode = "pattern"
        en = "<adj:word> Lodge"
        ru = "<adj:ff> сторожка"
        skip_unmatched = true  // glued at runtime from two name lists
    }
    {
        mode = "pattern"
        en = "<adj:word> Retreat"
        ru = "<adj:fm> приют"
        skip_unmatched = true  // glued at runtime from two name lists
    }
    {
        mode = "pattern"
        en = "<adj:word> Shack"
        ru = "<adj:ff> лачуга"
        skip_unmatched = true  // glued at runtime from two name lists
    }
    {
        mode = "pattern"
        en = "<adj:word> Shed"
        ru = "<adj:fm> сарай"
        skip_unmatched = true  // glued at runtime from two name lists
    }
    // en = "Cabin"
    // en = "Hut"
    // en = "Lodge"
    // en = "Retreat"
    // en = "Shack"
    // en = "Shed"
    // FILE: mod_crock_pot/hooks/entity/tactical/enemies/goblin_shaman.nut
    {
        en = "Goblin Shaman Elder"
        ru = "Старший гоблин-шаман"
    }
    // FILE: mod_crock_pot/hooks/entity/tactical/enemies/necromancer.nut
    // en = "grey"
    // FILE: mod_crock_pot/hooks/entity/world/attached_location/witch_hut_location.nut
    {
        en = "The Witch Hut"
        ru = "Ведьмина хижина"
    }
    // FILE: mod_crock_pot/hooks/entity/world/locations/orc_cave_location.nut
    // en = "tactical.CP_cave"
    {
        en = "in a cave"
        ru = "в пещере"
    }
    {
        en = "Amidst rugged terrain, a cave entrance invites exploration into the unknown depths."
        ru = "Среди скал чернеет вход в пещеру — так и манит спуститься в неведомые глубины."
    }
    // FILE: mod_crock_pot/hooks/items/helmets/undertaker_hat.nut
    {
        en = "A wide-brimmed feathered hat. Durable enough to protect against weather and scratches."
        ru = "Широкополая шляпа с пером. Защитит от непогоды и царапин."
    }
    {
        en = "A wide-brimmed feathered hat with a scarf to cover the mouth. Durable enough to protect against weather and scratches."
        ru = "Широкополая шляпа с пером и шарфом, закрывающим рот. Защитит от непогоды и царапин."
    }
    // FILE: mod_crock_pot/hooks/mods/mod_reforged/dynamic_spawns/blocks/bandit_blocks.nut
    // en = "UnitBlock.RF.BanditElite"
    // en = "Unit.CP.CP_Firebrand"
    // en = "Unit.CP.CP_FreeLancer"
    // en = "Unit.CP.CP_Ironguard"
    // FILE: mod_crock_pot/hooks/mods/mod_reforged/dynamic_spawns/blocks/goblin_blocks.nut
    // en = "UnitBlock.RF.GoblinBoss"
    // en = "Unit.CP.CP_GoblinTaskmaster"
    // en = "UnitBlock.RF.GoblinSupport"
    // en = "Unit.CP.CP_GoblinShaman"
    // FILE: mod_crock_pot/hooks/mods/mod_reforged/dynamic_spawns/blocks/human_blocks.nut
    // en = "UnitBlock.RF.Peasant"
    // en = "Unit.CP.CP_CitizenNorth"
    // en = "Unit.CP.CP_CitizenNorthBodyguards"
    // en = "Unit.CP.CP_CouncilmanBodyguards"
    // en = "UnitBlock.RF.SouthernPeasant"
    // en = "Unit.CP.CP_CitizenSouth"
    // en = "UnitBlock.RF.MercenaryFrontline"
    // en = "Unit.CP.CP_Sellsword"
    // en = "UnitBlock.RF.BountyHunter"
    // en = "Unit.CP.CP_Crowntaker"
    // en = "UnitBlock.RF.MercenaryElite"
    // en = "UnitBlock.CP.CP_Councilman"
    // FILE: mod_crock_pot/hooks/mods/mod_reforged/dynamic_spawns/blocks/southern_blocks.nut
    // en = "UnitBlock.CP.CaravanGuardSouthern"
    // en = "Unit.CP.CP_CaravanHandSouthern"
    // en = "Unit.RF.Conscript"
    // en = "Unit.RF.Officer"
    // en = "UnitBlock.CP.CaravanHandSouthern"
    // FILE: mod_crock_pot/hooks/mods/mod_reforged/dynamic_spawns/blocks/zombie_blocks.nut
    // en = "UnitBlock.RF.Necromancer"
    // en = "Unit.CP.CP_HoodedMan"
    // en = "UnitBlock.RF.NecromancerWithBodyguards"
    // en = "Unit.CP.CP_HoodedManWithBodyguards"
    // en = "UnitBlock.RF.NecromancerWithBodyguardsNomad"
    // en = "Unit.CP.CP_HoodedManWithBodyguardsNomad"
    // FILE: mod_crock_pot/hooks/mods/mod_reforged/dynamic_spawns/parties/human_parties.nut
    // en = "Caravan"
    // FILE: mod_crock_pot/hooks/mods/mod_reforged/dynamic_spawns/parties/southern_parties.nut
    // en = "UnitBlock.RF.SouthernFrontline"
    // en = "UnitBlock.RF.Officer"
    // FILE: mod_crock_pot/hooks/mods/mod_reforged/dynamic_spawns/units/human_units.nut
    // en = "Unit.CP.Councilman"
    // en = "Unit.CP.CP_PersonalGuard"
    // FILE: mod_crock_pot/hooks/mods/mod_reforged/dynamic_spawns/units/zombie_units.nut
    // en = "Unit.RF.Necromancer"
    // en = "Unit.RF.NecromancerWithBodyguards"
    // en = "Unit.RF.NecromancerWithBodyguardsNomad"
    // FILE: mod_crock_pot/hooks_first_world_init/nested_tooltips.nut
    {
        en = "Vacant"
        ru = "Покинуто"
    }
    {
        // "Some locations that send out world parties will become vacant for some time or until that party returns.\n\n" +
        // "A vacant location cannot send out patrols and cannot be attacked."
        en = "Some locations that send out world parties will become vacant for some time or until that party returns.\n\nA vacant location cannot send out patrols and cannot be attacked."
        ru = "Некоторые места пустеют, когда выпускают отряд на карту, — на время или пока отряд не вернётся.\n\nПокинутое место не высылает патрули, и напасть на него нельзя."
    }
    // FILE: mod_crock_pot/hooks_late/config/faction_civilian.nut
    {
        en = "Caravan Hand"
        ru = "Караванщик"
    }
    {
        en = "Caravan Hands"
        ru = "Караванщики"
        fgen = "караванщиков"
    }
    {
        en = "Peasant"
        ru = "Крестьянин"
    }
    {
        en = "Peasants"
        ru = "Крестьяне"
    }
    {
        en = "Citizen"
        ru = "Горожанин"
    }
    {
        en = "Citizens"
        ru = "Горожане"
        fgen = "горожан"
    }
    {
        en = "Councilman"
        ru = "Советник"
    }
    {
        en = "Councilmen"
        ru = "Советники"
        fgen = "советников"
    }
    {
        en = "Personal Guard"
        ru = "Телохранитель"
    }
    {
        en = "Personal Guards"
        ru = "Телохранители"
        fgen = "телохранителей"
    }
    {
        en = "Crowntaker"
        ru = "Охотник за наградой"
        fgen = "охотников за наградой"
    }
    {
        en = "Sellsword"
        ru = "Наёмник"
    }
    {
        en = "Sellswords"
        ru = "Наёмники"
        fgen = "наёмников"
    }
    {
        en = "Firebrand"
        ru = "Поджигатель"
    }
    {
        en = "Firebrands"
        ru = "Поджигатели"
        fgen = "поджигателей"
    }
    {
        en = "Free Lancer"
        ru = "Вольный копейщик"
        fgen = "вольных копейщиков"
    }
    {
        en = "Ironguard"
        ru = "Железный страж"
    }
    {
        en = "Ironguards"
        ru = "Железные стражи"
        fgen = "железных стражей"
    }
    // The русификатор glues the count to a group's plural, so these are never in the source
    {
        mode = "pattern"
        en = "Несколько <name:str>"
        skip_unmatched = true
        ru = "Несколько <name:fgen>"
    }
    {
        mode = "pattern"
        en = "Немного <name:str>"
        skip_unmatched = true
        ru = "Немного <name:fgen>"
    }
    {
        mode = "pattern"
        en = "Много <name:str>"
        skip_unmatched = true
        ru = "Много <name:fgen>"
    }
    {
        mode = "pattern"
        en = "Очень много <name:str>"
        skip_unmatched = true
        ru = "Очень много <name:fgen>"
    }
    {
        mode = "pattern"
        en = "Орда <name:str>"
        skip_unmatched = true
        ru = "Орда <name:fgen>"
    }
    // FILE: mod_crock_pot/hooks_late/config/faction_greenskins.nut
    {
        en = "Goblin Taskmaster"
        ru = "Гоблин-надсмотрщик"
        fgen = "гоблинов-надсмотрщиков"
    }
    {
        en = "Goblin Shaman"
        ru = "Гоблин-шаман"
        fgen = "гоблинов-шаманов"
    }
    // FILE: mod_crock_pot/hooks_late/config/faction_undead.nut
    {
        en = "Hooded Man"
        ru = "Человек в капюшоне"
    }
    {
        en = "Hooded Men"
        ru = "Люди в капюшонах"
        fgen = "людей в капюшонах"
    }
    {
        en = "Necromancer"
        ru = "Некромант"
    }
    // FILE: scripts/!mods_preload/main_crock_pot.nut
    // en = "Crock Pot"
    // en = "mod_reforged >= 0.8.0-alpha"
    // FILE: scripts/entity/tactical/enemies/cp_hooded_man.nut
    // en = "black"
    // FILE: scripts/entity/world/locations/cp_bandit_fort_location.nut
    {
        en = "A stone fortress, where elite bandits train, plan their raids, and revel in luxury from their plundered treasures."
        ru = "Каменная крепость, где отборные разбойники упражняются, готовят набеги и роскошествуют на награбленное."
    }
    // FILE: scripts/entity/world/locations/cp_beast_locations/cp_beast_direwolf_location.nut
    {
        en = "Direwolves"
        ru = "Лютоволки"
    }
    {
        en = "A pack of ferocious direwolves on the hunt for prey."
        ru = "Стая свирепых лютоволков в поисках жертвы."
    }
    // FILE: scripts/entity/world/locations/cp_beast_locations/cp_beast_ghoul_location.nut
    {
        en = "Nachzehrers"
        ru = "Нахцереры"
    }
    {
        en = "A flock of scavenging nachzehrers."
        ru = "Стая питающихся мертвечиной нахцереров."
    }
    // FILE: scripts/entity/world/locations/cp_beast_locations/cp_beast_hexe_location.nut
    {
        en = "A skewed and withered hut that looks like it could collapse at any moment. Smoke is rising from an awry chimney."
        ru = "Кривая трухлявая хижина, того и гляди рухнет. Из косой трубы валит дым."
    }
    {
        en = "Hexen"
        ru = "Ведьмы"
    }
    {
        en = "A malevolent old crone, said to lure and abduct little children to make broth and concoctions out of, strike sinister pacts with villagers, and weave curses."
        ru = "Злобная старая карга. Говорят, она заманивает и крадёт малых детей на похлёбку и зелья, заключает с селянами зловещие договоры и насылает проклятья."
    }
    // FILE: scripts/entity/world/locations/cp_beast_locations/cp_beast_hyena_location.nut
    {
        en = "Hyenas"
        ru = "Гиены"
    }
    {
        en = "A pack of esurient hyenas on the hunt for prey."
        ru = "Стая голодных гиен в поисках добычи."
    }
    // FILE: scripts/entity/world/locations/cp_beast_locations/cp_beast_lindwurm_location.nut
    {
        en = "Lindwurms"
        ru = "Линдвурмы"
    }
    {
        en = "A Lindwurm - a wingless bipedal dragon resembling a giant snake."
        ru = "Линдвурм - бескрылый двуногий дракон, похожий на гигантскую змею."
    }
    // FILE: scripts/entity/world/locations/cp_beast_locations/cp_beast_serpent_location.nut
    {
        en = "Serpents"
        ru = "Аспиды"
    }
    {
        en = "Giant serpents slithering about."
        ru = "Огромные змеи, обитающие в округе."
    }
    // FILE: scripts/entity/world/locations/cp_beast_locations/cp_beast_unhold_bog_location.nut
    {
        en = "Unholds"
        ru = "Тролли"
    }
    {
        en = "One or more lumbering giants."
        ru = "Один или несколько неуклюжих великанов."
    }
    // FILE: scripts/entity/world/locations/cp_beast_locations/cp_beast_webknecht_location.nut
    {
        en = "Webknechts"
        ru = "Сетеплёты"
    }
    {
        en = "A swarm of webknechts skittering about."
        ru = "Рой суетящихся сетеплётов."
    }
    // FILE: scripts/entity/world/settlements/cp_medium_southern_village.nut
    {
        en = "Al-Damara"
        ru = "Аль-Дамара"
    }
    {
        en = "Al-Rimal"
        ru = "Аль-Рималь"
    }
    {
        en = "Al-Fajr"
        ru = "Аль-Фаджр"
    }
    {
        en = "El-Khafa"
        ru = "Эль-Хафа"
    }
    {
        en = "Al-Qasr"
        ru = "Аль-Каср"
    }
    {
        en = "Al-Naqa"
        ru = "Аль-Нака"
    }
    {
        en = "Al-Zahra"
        ru = "Аль-Захра"
    }
    {
        en = "Al-Jadid"
        ru = "Аль-Джадид"
    }
    {
        en = "Al-Rajil"
        ru = "Аль-Раджиль"
    }
    {
        en = "A scattered desert village living off trade and what little the sands provide"
        ru = "Разбросанная по пустыне деревня, что живёт торговлей и тем немногим, что дают пески"
    }
    {
        en = "A scattered desert village living off trade and what little the sands provide."
        ru = "Разбросанная по пустыне деревня, что живёт торговлей и тем немногим, что дают пески."
    }
    // FILE: scripts/entity/world/settlements/situations/cp_grand_travelling_show_situation.nut
    {
        en = "Grand Travelling Show"
        ru = "Бродячий балаган"
    }
    {
        en = "A great caravan of entertainers, beast handlers, and wandering oddities has rolled into the settlement, drawing crowds from near and far."
        ru = "В поселение въехал огромный караван артистов, укротителей и бродячих диковин. Поглазеть сходятся со всей округи."
    }
    {
        // "They say a big show come to %settlement%, with jugglers, beast tamers, and wildmen. Folks are coming from all over to see it.",
        mode = "pattern"
        en = "They say a big show come to %settlement%, with jugglers, beast tamers, and wildmen. Folks are coming from all over to see it."
        ru = "Говорят, в %settlement% приехал большой балаган: жонглёры, укротители, дикари. Народ валит отовсюду поглазеть."
    }
    {
        // "Heard %settlement% got a traveling troupe with strange folks and beasts. The place is full, and food\'s gettin\' pricey.",
        mode = "pattern"
        en = "Heard %settlement% got a traveling troupe with strange folks and beasts. The place is full, and food's gettin' pricey."
        ru = "Слыхал, в %settlement% бродячая труппа со всякими чудиками и зверьём. Народу битком, и еда дорожает."
    }
    {
        // "I heard the noise from %settlement% far off. A grand show\'s there, bringing crowds. The talk all around is about them performers and animals.",
        mode = "pattern"
        en = "I heard the noise from %settlement% far off. A grand show's there, bringing crowds. The talk all around is about them performers and animals."
        ru = "Шум из %settlement% слышно издалека. Там большое представление, народ толпами. Только и разговоров, что про артистов да зверей."
    }
    {
        // return _s + " now has a " + this.m.Name;
        mode = "pattern"
        en = "<s:str> now has a <n:str>"
        ru = "<s> теперь имеет статус <n:t>"
    }
    {
        // return _s + " no longer has a " + this.m.Name;
        mode = "pattern"
        en = "<s:str> no longer has a <n:str>"
        ru = "<s> утратил статус <n:t>"
    }
    // FILE: scripts/entity/world/settlements/situations/cp_physicians_gathering_situation.nut
    {
        en = "Physician's Gathering"
        ru = "Съезд лекарей"
    }
    {
        en = "Healers, physicians, and scholars of the body have come together in this settlement to share knowledge and discuss their craft. Traders have taken notice, offering herbs, salves, and remedies in greater numbers to meet the demand."
        ru = "В поселении собрались целители, лекари и знатоки тела — делиться знаниями и спорить о ремесле. Торговцы смекнули и навезли трав, мазей и снадобий."
    }
    {
        // "Seems like all the healers and doctors are gathered in %settlement%. They say there\'s plenty of medicine to be had if you know where to look.",
        mode = "pattern"
        en = "Seems like all the healers and doctors are gathered in %settlement%. They say there's plenty of medicine to be had if you know where to look."
        ru = "Похоже, все лекари да врачеватели съехались в %settlement%. Говорят, снадобий там полно, если знать, где искать."
    }
    {
        // "I heard %settlement% is full of folks in robes talking about cures and potions. Traders are selling herbs and salves like never before.",
        mode = "pattern"
        en = "I heard %settlement% is full of folks in robes talking about cures and potions. Traders are selling herbs and salves like never before."
        ru = "Слыхал, в %settlement% полно людей в мантиях, всё толкуют про лекарства да зелья. Торговцы сбывают травы и мази как никогда."
    }
    {
        // "Some say the smartest minds of the land are meeting in %settlement%... others say it's just a bunch of madmen arguing over how much blood to drain."
        mode = "pattern"
        en = "Some say the smartest minds of the land are meeting in %settlement%... others say it's just a bunch of madmen arguing over how much blood to drain."
        ru = "Одни говорят, в %settlement% собрались светлейшие умы края... другие — что это просто сборище безумцев, спорящих, сколько крови пускать."
    }
    // FILE: scripts/entity/world/settlements/situations/cp_restored_order_situation.nut
    {
        en = "Restored Order"
        ru = "Порядок наведён"
    }
    {
        en = "The town watch has arrested many criminals and seized stolen goods in an effort to restore order. Much of the confiscated property has since been returned to circulation, leaving the markets better supplied than usual."
        ru = "Городская стража переловила кучу преступников и изъяла краденое. Многое из конфискованного вернулось в оборот, и рынки полны как никогда."
    }
    {
        // "The gaols in %settlement% are said to be overflowing. Either the watch finally started doing their job, or someone needed the cells filled.",
        mode = "pattern"
        en = "The gaols in %settlement% are said to be overflowing. Either the watch finally started doing their job, or someone needed the cells filled."
        ru = "Говорят, темницы в %settlement% набиты битком. То ли стража наконец взялась за дело, то ли кому-то понадобилось заполнить камеры."
    }
    {
        // "They say the markets in %settlement% are full of goods seized from criminals. Whatever the truth of it, merchants there seem well stocked."
        mode = "pattern"
        en = "They say the markets in %settlement% are full of goods seized from criminals. Whatever the truth of it, merchants there seem well stocked."
        ru = "Говорят, рынки в %settlement% ломятся от добра, отнятого у преступников. Правда или нет, а товара у купцов там вдоволь."
    }
    {
        // "They hauled so many thieves off in irons in %settlement% that honest folk can walk the streets without checking their coin pouch every minute."
        mode = "pattern"
        en = "They hauled so many thieves off in irons in %settlement% that honest folk can walk the streets without checking their coin pouch every minute."
        ru = "В %settlement% столько воров заковали в кандалы, что честный люд ходит по улицам, не хватаясь каждую минуту за кошель."
    }
    // FILE: scripts/factions/actions/beasts/cp_build_ghouls_camp_action.nut
    // en = "Ghouls"
    // FILE: scripts/factions/actions/beasts/cp_build_lindwurm_camp_action.nut
    // en = "Lindwurm"
    // FILE: scripts/factions/actions/beasts/cp_build_unhold_camp_action.nut
    // en = "Unhold"
    // FILE: scripts/factions/actions/beasts/cp_build_webknecht_camp_action.nut
    // en = "Spiders"
    // FILE: scripts/factions/cp_southern_settlement_faction.nut
    {
        // character.setTitle("of " + this.m.Name);
        mode = "pattern"
        en = "of <town:str>"
        ru = "из <town>"
    }
    // FILE: scripts/items/accessory/cp_bird.nut
    // en = "TODO"
    // en = "TODO."
    {
        en = "Will be automatically released without effect when you take damage"
        ru = "Улетает без всякого эффекта, если персонаж получает урон"
    }
    {
        // return this.item.getName() + " (Released)";
        mode = "pattern"
        en = "<n:str> (Released)"
        ru = "<n:t> (на воле)"
    }
    // FILE: scripts/items/accessory/cp_bottomless_bag.nut
    {
        en = "Bottomless Bag"
        ru = "Бездонная сумка"
    }
    {
        en = "A bag with a sheer endless supply of utility items"
        ru = "Сумка с поистине бесконечным запасом полезных вещиц"
    }
    // en = "Gain [$ $|Skill+cp_bottomless_bag_effect]"
    {
        mode = "pattern"
        en = "Gain <o:tag><name:str><c:tag>"
        ru = "Получает <o><name:t><c>"
        skip_unmatched = true  // parseString() turns [text|Key] into tags
    }
    // FILE: scripts/items/accessory/cp_falcon_item.nut
    {
        en = "Falcon"
        ru = "Сокол"
    }
    {
        en = "A trained falcon that grants initiative while by your side. Can be released in battle to discover hidden prey."
        ru = "Обученный сокол. Пока он рядом, повышает инициативу. В бою его можно выпустить, чтобы обнаружить затаившуюся добычу."
    }
    // FILE: scripts/items/accessory/cp_hawk_item.nut
    {
        en = "Hawk"
        ru = "Ястреб"
    }
    {
        en = "A trained hawk that grants initiative while by your side. Can be released in battle to hinder the movement of your prey."
        ru = "Обученный ястреб. Пока он рядом, повышает инициативу. В бою его можно выпустить, чтобы мешать добыче двигаться."
    }
    // FILE: scripts/items/accessory/cp_owl_item.nut
    {
        en = "Owl"
        ru = "Сова"
    }
    {
        en = "A trained owl that grants ranged defense while by your side. Can be released in battle to scare an enemy."
        ru = "Обученная сова. Пока она рядом, повышает защиту в дальнем бою. В бою её можно выпустить, чтобы напугать врага."
    }
    // FILE: scripts/items/accessory/cp_vulture_item.nut
    {
        en = "Vulture"
        ru = "Стервятник"
    }
    {
        en = "A trained vulture that scares adjacent enemies while by your side. Can be released in battle to consume a corpse."
        ru = "Обученный стервятник. Пока он рядом, пугает соседних врагов. В бою его можно выпустить, чтобы он сожрал труп."
    }
    {
        // text = "Adjacent enemies have " + ::MSU.Text.colorizeValue(-1 * this.m.ThreatModifier, {AddSign = true}) + " Resolve during Morale Checks."
        mode = "pattern"
        en = "Adjacent enemies have <v:val_tag> Resolve during Morale Checks."
        ru = "Соседние враги получают <v> к решимости при проверках боевого духа."
    }
    // FILE: scripts/items/ammo/cp_incendiary_bag.nut
    {
        en = "Bag of incendiary Shot"
        ru = "Мешочек зажигательной дроби"
    }
    {
        en = "A bag of specially prepared shot that bursts into flames on impact."
        ru = "Мешочек особой дроби, что вспыхивает при попадании."
    }
    // en = "Gain [$ $|Skill+cp_loaded_incendiary_shot_effect] when you reload your weapon"
    {
        mode = "pattern"
        en = "Gain <o:tag><name:str><c:tag> when you reload your weapon"
        ru = "Получает <o><name:t><c> при перезарядке оружия"
        skip_unmatched = true  // parseString() turns [text|Key] into tags
    }
    // FILE: scripts/items/ammo/cp_incendiary_bag_large.nut
    {
        en = "Large Bag of incendiary Shot"
        ru = "Большой мешок зажигательной дроби"
    }
    // FILE: scripts/items/ammo/cp_net_bag.nut
    {
        en = "Bag of compressed Nets"
        ru = "Мешочек сжатых сетей"
    }
    {
        en = "A bag of tightly bound throwing nets, folded to unfurl upon launch and entangle their target."
        ru = "Мешочек туго свёрнутых метательных сетей: в полёте они раскрываются и опутывают цель."
    }
    // en = "Gain [$ $|Skill+cp_loaded_compressed_net_effect] when you reload your weapon"
    // FILE: scripts/items/ammo/cp_net_bag_large.nut
    {
        en = "Large Bag of compressed Nets"
        ru = "Большой мешок сжатых сетей"
    }
    {
        en = "A large bag of tightly bound throwing nets, folded to unfurl upon launch and entangle their target."
        ru = "Большой мешок туго свёрнутых метательных сетей: в полёте они раскрываются и опутывают цель."
    }
    // FILE: scripts/items/consumable/cp_ayahuasca.nut
    {
        en = "Ayahuasca"
        ru = "Аяуаска"
    }
    {
        en = "Experience a higher state of consciousness and unlock the ability to learn advanced perks sooner than before."
        ru = "Позволяет достичь высшего состояния сознания и раньше времени открыть доступ к продвинутым навыкам."
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Increase your [Perk Tier|Concept.PerkTier] by " + ::MSU.Text.colorPositive("1"))
        mode = "pattern"
        en = "Increase your <o:tag>Perk Tier<c:tag> by <n:int_tag>"
        ru = "Повышает <o>уровень навыков<c> на <n>"
    }
    {
        en = "Right-click or drag onto the currently selected character in order to drink. This item will be consumed in the process."
        ru = "Нажмите ПКМ или перетащите на выбранного персонажа, чтобы выпить зелье. Исчезает после использования."
    }
    {
        en = "Causes temporary sickness"
        ru = "Вызывает временную хворь"
    }
    // FILE: scripts/items/consumable/cp_forgetfulness_potion.nut
    {
        en = "Forgetfulness Potion"
        ru = "Зелье забвения"
    }
    {
        en = "A single sip clouds the mind, wiping away what once was known."
        ru = "Один глоток туманит разум и стирает всё, что было известно."
    }
    {
        en = "Refund two random perk points."
        ru = "Возвращает два очка навыков, сбрасывая случайные навыки."
    }
    // FILE: scripts/items/helmets/named/named_cp_physician_mask.nut
    {
        en = "This physician's mask bears the marks of a master leatherworker, its beak reinforced with polished brass fittings and careful stitching. It seems made to outlast the pestilence it was meant to face."
        ru = "На этой маске лекаря видна рука мастера-кожевника: клюв укреплён начищенной латунью и аккуратно прошит. Кажется, она переживёт само поветрие, от которого защищает."
    }
    {
        en = "Black Beak"
        ru = "Чёрный Клюв"
    }
    {
        en = "Carrion Beak"
        ru = "Трупный Клюв"
    }
    {
        en = "Pestbane"
        ru = "Моровая Погибель"
    }
    {
        en = "Pestwarden"
        ru = "Моровой Страж"
    }
    {
        en = "Plaguebane"
        ru = "Чумоборец"
    }
    {
        en = "Plaguewarden"
        ru = "Чумной Страж"
    }
    {
        en = "Poxwalker"
        ru = "Оспоход"
    }
    {
        en = "Raven Mask"
        ru = "Воронья маска"
    }
    {
        // text = "Take " + ::MSU.Text.colorizeMultWithText(this.m.CP_DamageReceivedMiasmaMult, {InvertColor = true}) + " Miasma Damage",
        mode = "pattern"
        en = "Take <m:val_tag> <more:word> Miasma Damage"
        ru = "Получает на <m> <more:t> урона от миазмов"
    }
    {
        en = "more"
        ru = "больше"
        skip_unmatched = true  // comes from MSU colorizeMultWithText()
    }
    {
        en = "less"
        ru = "меньше"
        skip_unmatched = true  // comes from MSU colorizeMultWithText()
    }
    // FILE: scripts/items/tools/cp_wooden_torch.nut
    {
        en = "A simple wooden torch wrapped with a head of flammable material, ready to be lit."
        ru = "Простой деревянный факел, обмотанный горючей паклей. Осталось только поджечь."
    }
    {
        en = "A wooden torch burning with an open flame."
        ru = "Деревянный факел, горящий открытым пламенем."
    }
    {
        en = "Wooden Torch"
        ru = "Деревянный факел"
    }
    {
        en = "Extinguishes when unequipped"
        ru = "Гаснет, если убрать из рук"
    }
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(actor) + "\'s " + this.getName() + " has broken!");
        mode = "pattern"
        en = "<a:str_tag>'s <i:str> has broken!"
        ru = "<i:t> персонажа <a> приходит в негодность!"
    }
    // FILE: scripts/items/weapons/cp_reinforced_wooden_staff.nut
    {
        en = "Reinforced Wooden Staff"
        ru = "Окованный посох"
    }
    {
        en = "A sturdy wooden staff reinforced at both ends, capable of delivering powerful blows from a safe distance."
        ru = "Крепкий деревянный посох, окованный с обоих концов. Бьёт мощно и с безопасного расстояния."
    }
    {
        en = "Mace, Two-Handed"
        ru = "Булава, двуручное"
    }
    // FILE: scripts/scenarios/world/cp_lowborn_trio.nut
    {
        en = "Crock Pot - Lowborn Trio"
        ru = "Crock Pot - Трое простолюдинов"
    }
    {
        en = "[p=c][img]gfx/ui/events/event_80.png[/img][/p][p]A random start into the world, without any particular advantages or disadvantages.\n\n[color=#bcad8c]Random Start:[/color] Start with a roster of 3 random lowborn.\n[color=#bcad8c]Talented:[/color] Your starting characters are level 2 and always have 2 stars in their talents.[/p]"
        ru = "[p=c][img]gfx/ui/events/event_80.png[/img][/p][p]Случайное начало без особых преимуществ и недостатков.\n\n[color=#bcad8c]Случайный старт:[/color] в отряде трое случайных простолюдинов.\n[color=#bcad8c]Талантливые:[/color] стартовые персонажи 2-го уровня, и у них всегда по 2 звезды в талантах.[/p]"
    }
    {
        en = "Joined a mercenary company"
        ru = "Присоединился к отряду наёмников"
    }
    // FILE: scripts/skills/actives/cp_ignite_torch_skill.nut
    {
        en = "Ignite Torch"
        ru = "Зажечь факел"
    }
    {
        en = "Set your torch alight."
        ru = "Зажигает факел."
    }
    // en = "Gain [$ $|Skill+cp_burning_torch_effect]"
    {
        en = "Cannot be used, because your torch is already lit"
        ru = "Нельзя использовать: факел уже горит"
    }
    {
        en = "Cannot be used, because your torch is broken"
        ru = "Нельзя использовать: факел сломан"
    }
    // FILE: scripts/skills/actives/cp_lesser_root_skill.nut
    {
        en = "Lesser Root"
        ru = "Малые корни"
    }
    // en = "Inflict [$ $|Skill+rooted_effect] to the target"
    {
        mode = "pattern"
        en = "Inflict <o:tag><name:str><c:tag> to the target"
        ru = "Накладывает на цель <o><name:t><c>"
        skip_unmatched = true  // parseString() turns [text|Key] into tags
    }
    {
        // text = "Has a range of " + ::MSU.Text.colorizeValue(this.getMaxRange()) + " tiles",
        plural = "r"
        en = "Has a range of <r:int_tag> tiles"
        n1 = "Имеет дальность в <r> клетку"
        n2 = "Имеет дальность в <r> клетки"
        n5 = "Имеет дальность в <r> клеток"
    }
    // FILE: scripts/skills/actives/cp_release_hawk_skill.nut
    {
        en = "Release Hawk"
        ru = "Выпустить ястреба"
    }
    {
        en = "Release your hawk to hinder the movement of an enemy until the end of their turn. Can only be used once on any entity per battle."
        ru = "Выпускает ястреба, чтобы мешать врагу двигаться до конца его хода. На каждого противника можно применить лишь раз за бой."
    }
    {
        // text = "Has a range of " + ::MSU.Text.colorPositive(this.getMaxRange()) + " tiles."
        plural = "r"
        en = "Has a range of <r:int_tag> tiles."
        n1 = "Имеет дальность в <r> клетку."
        n2 = "Имеет дальность в <r> клетки."
        n5 = "Имеет дальность в <r> клеток."
    }
    // en = "Apply the [Harassed by Hawk effect|Skill+cp_harassed_by_hawk_effect] to the target for 1 turn."
    {
        mode = "pattern"
        en = "Apply the <o:tag>Harassed by Hawk effect<c:tag> to the target for 1 turn."
        ru = "Накладывает на цель эффект <o>'Ястреб мешает'<c> на 1 ход."
        skip_unmatched = true  // parseString() turns [text|Key] into tags
    }
    // FILE: scripts/skills/actives/cp_release_owl_skill.nut
    {
        en = "Release Owl"
        ru = "Выпустить сову"
    }
    {
        en = "Release your owl to scare an enemy."
        ru = "Выпускает сову, чтобы напугать врага."
    }
    {
        // text = "Trigger a negative morale check on the target with a additional difficulty of " + ::MSU.Text.colorPositive(this.getMoraleCheckPenalty()) + "."
        mode = "pattern"
        en = "Trigger a negative morale check on the target with a additional difficulty of <n:int_tag>."
        ru = "Вызывает у цели проверку боевого духа со штрафом <n>."
    }
    // FILE: scripts/skills/actives/cp_release_vulture_skill.nut
    {
        en = "Release Vulture"
        ru = "Выпустить стервятника"
    }
    {
        en = "Release your vulture to feast on a corpse, preventing it from being reanimated or consumed. The targeted tile must be empty."
        ru = "Выпускает стервятника на труп: после пиршества его уже не поднять и не сожрать. Клетка должна быть свободна."
    }
    {
        en = "Destroy a consumable corpse"
        ru = "Уничтожает труп"
    }
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_user) + "\'s " + this.getItem().getName() + " feasts on a corpse");
        mode = "pattern"
        en = "<a:str_tag>'s <i:str> feasts on a corpse"
        ru = "<i:t> персонажа <a> пирует на трупе"
    }
    // FILE: scripts/skills/actives/cp_set_fire_skill.nut
    {
        en = "Set Fire"
        ru = "Поджечь"
    }
    {
        en = "Use your burning torch to set the nearby ground alight."
        ru = "Поджигает землю рядом горящим факелом."
    }
    {
        // text = "Set an empty tile on fire for " + ::MSU.Text.colorPositive(this.m.BurningGroundDuration) + " rounds. Water and snow can not burn.",
        plural = "n"
        en = "Set an empty tile on fire for <n:int_tag> rounds. Water and snow can not burn."
        n1 = "Поджигает пустую клетку на <n> ход боя. Вода и снег не горят."
        n2 = "Поджигает пустую клетку на <n> хода боя. Вода и снег не горят."
        n5 = "Поджигает пустую клетку на <n> ходов боя. Вода и снег не горят."
    }
    {
        en = "Destroy any consumable corpse on the targeted tile."
        ru = "Уничтожает труп на выбранной клетке."
    }
    {
        en = "Requires a burning torch"
        ru = "Нужен горящий факел"
    }
    {
        // text = "Will destroy corpse of " + ::MSU.Text.colorPositive(_tile.Properties.get("Corpse").CP_OriginalName),
        mode = "pattern"
        en = "Will destroy corpse of <n:str_tag>"
        ru = "Уничтожит труп: <n>"
    }
    {
        // text = "Corpse of " + ::MSU.Text.colorPositive(_tile.Properties.get("Corpse").CP_OriginalName) + " cannot be destroyed!",
        mode = "pattern"
        en = "Corpse of <n:str_tag> cannot be destroyed!"
        ru = "Этот труп нельзя уничтожить: <n>!"
    }
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(this.getContainer().getActor()) + " destroys the corpse of " + ::MSU.Text.colorPositive(corpseName));
        mode = "pattern"
        en = "<a:str_tag> destroys the corpse of <n:str_tag>"
        ru = "<a> уничтожает труп: <n>"
    }
    // FILE: scripts/skills/effects/cp_bottomless_bag_effect.nut
    {
        en = "You are carrying a bag with a sheer endless supply of utility items"
        ru = "При себе сумка с поистине бесконечным запасом полезных вещиц"
    }
    // en = "[<item.getName()>|Item+<item.ClassName>]"
    {
        en = "At the end of your turn, equip one of the following items at random"
        ru = "В конце хода берёт в руки случайный предмет из списка"
    }
    // en = "Will not trigger because you are [stunned|Skill+stunned_effect]"
    {
        mode = "pattern"
        en = "Will not trigger because you are <o:tag>stunned<c:tag>"
        ru = "Не сработает: персонаж <o>оглушён<c>"
        skip_unmatched = true  // parseString() turns [text|Key] into tags
    }
    {
        en = "Will not trigger because you are fleeing"
        ru = "Не сработает: персонаж отступает"
    }
    // en = "Does not trigger while [stunned|Skill+stunned_effect] or fleeing"
    {
        mode = "pattern"
        en = "Does not trigger while <o:tag>stunned<c:tag> or fleeing"
        ru = "Не срабатывает, если персонаж <o>оглушён<c> или отступает"
        skip_unmatched = true  // parseString() turns [text|Key] into tags
    }
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(actor) + " equips " + ::MSU.Text.colorPositive(randomItem.getName()));
        mode = "pattern"
        en = "<a:str_tag> equips <i:str_tag>"
        ru = "<a> берёт в руки <i>"
    }
    // FILE: scripts/skills/effects/cp_burning_torch_effect.nut
    {
        en = "Burning Torch"
        ru = "Горящий факел"
    }
    {
        en = "Your torch casts a warm light through the darkness. The sight of fire keeps many beasts at bay."
        ru = "Факел разгоняет тьму тёплым светом. Вид огня отпугивает многих зверей."
    }
    {
        // text = "During your turn, reveal tiles and hidden characters in a radius of " + ::MSU.Text.colorPositive(this.m.RevealRadius) + " tiles",
        plural = "n"
        en = "During your turn, reveal tiles and hidden characters in a radius of <n:int_tag> tiles"
        n1 = "В свой ход открывает клетки и скрытых персонажей в радиусе <n> клетки"
        n2 = "В свой ход открывает клетки и скрытых персонажей в радиусе <n> клеток"
        n5 = "В свой ход открывает клетки и скрытых персонажей в радиусе <n> клеток"
    }
    {
        // text = ::MSU.Text.colorizeValue(this.getResolveModifier(), {AddSign = true}) + ::Reforged.Mod.Tooltips.parseString(" [Resolve|Concept.Bravery]"),
        mode = "pattern"
        en = "<v:val_tag> <o:tag>Resolve<c:tag>"
        ru = "<v> к <o>решимости<c>"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(format("%s [Melee Defense|Concept.MeleeDefense] against %s characters", ::MSU.Text.colorizeValue(this.getMeleeDefenseModifier(), {AddSign = true}), ::Hooks.hasMod("mod_hardened") ? "[$ $|Concept.Unarmed]" : "unarmed")),
        mode = "pattern"
        en = "<v:val_tag> <o:tag>Melee Defense<c:tag> against <o2:tag><u:str><c2:tag> characters"
        ru = "<v> к <o>защите в ближнем бою<c> против <o2>безоружных<c2>"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(format("%s [Melee Defense|Concept.MeleeDefense] against %s characters", ::MSU.Text.colorizeValue(this.getMeleeDefenseModifier(), {AddSign = true}), ::Hooks.hasMod("mod_hardened") ? "[$ $|Concept.Unarmed]" : "unarmed")),
        mode = "pattern"
        en = "<v:val_tag> <o:tag>Melee Defense<c:tag> against unarmed characters"
        ru = "<v> к <o>защите в ближнем бою<c> против безоружных"
    }
    {
        // local torchString = ::MSU.isNull(this.getItem()) ? "Your torch" : ::Reforged.NestedTooltips.getNestedItemName(this.getItem());
        en = "Your torch"
        ru = "Ваш факел"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString(torchString + " loses " + ::MSU.Text.colorNegative(this.m.ConditionLossPerRound) + " condition at the end of each [round|Concept.Round]"),
        mode = "pattern"
        en = "Your torch loses <n:int_tag> condition at the end of each <o:tag>round<c:tag>"
        ru = "Ваш факел теряет <n> ед. прочности в конце каждого <o>хода боя<c>"
    }
    {
        mode = "pattern"
        en = "<o1:tag><t:str><c1:tag> loses <n:int_tag> condition at the end of each <o:tag>round<c:tag>"
        ru = "<o1><t:t><c1> теряет <n> ед. прочности в конце каждого <o>хода боя<c>"
        skip_unmatched = true  // parseString() turns [text|Key] into tags
    }
    // FILE: scripts/skills/effects/cp_creative_effect.nut
    {
        en = "Creative"
        ru = "Изобретательный"
    }
    {
        en = "It's only a matter of time before this character finally gets that spark of inspiration."
        ru = "Рано или поздно этого персонажа осенит."
    }
    {
        // return this.m.Name + " (Active)";
        mode = "pattern"
        en = "<n:str> (Active)"
        ru = "<n:t> (действует)"
    }
    {
        // return this.m.Name + " (Dormant)";
        mode = "pattern"
        en = "<n:str> (Dormant)"
        ru = "<n:t> (дремлет)"
    }
    {
        // text = ::MSU.Text.colorizeValue(this.m.ActionPointBonus) + " Action Points",
        mode = "pattern"
        en = "<v:val_tag> Action Points"
        ru = "<v> ОД"
    }
    {
        // text = "At the start of each round you have a " + ::MSU.Text.colorPositive(this.m.ChanceToTrigger + "%") + " to gain " + ::MSU.Text.colorizeValue(this.m.ActionPointBonus) + " Action Points. Can only trigger once per battle. Does not trigger while stunned or fleeing.",
        mode = "pattern"
        en = "At the start of each round you have a <c:val_tag> to gain <v:val_tag> Action Points. Can only trigger once per battle. Does not trigger while stunned or fleeing."
        ru = "В начале каждого хода боя с шансом <c> получает <v> ОД. Срабатывает лишь раз за бой. Не срабатывает, если персонаж оглушён или отступает."
    }
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(actor) + " has a creative idea!");
        mode = "pattern"
        en = "<a:str_tag> has a creative idea!"
        ru = "<a> осеняет блестящая мысль!"
    }
    {
        en = "It was only a matter of time before this character finally got that spark of inspiration."
        ru = "Рано или поздно этого персонажа должно было осенить."
    }
    // FILE: scripts/skills/effects/cp_harassed_by_hawk_effect.nut
    {
        en = "Harassed by Hawk"
        ru = "Ястреб мешает"
    }
    {
        en = "This character is being harassed by a hawk hindering their movement."
        ru = "Ястреб кружит над персонажем и мешает ему двигаться."
    }
    {
        // text = ::MSU.Text.colorRed(this.m.MovementAPCostAdditional) + " additional Action Points per tile moved"
        mode = "pattern"
        en = "<n:int_tag> additional Action Points per tile moved"
        ru = "Каждая клетка пути стоит на <n> ОД больше"
    }
    {
        // text = "Lasts " + ::MSU.Text.colorRed(this.m.TurnsLeft) + " more turn(s)"
        plural = "n"
        en = "Lasts <n:int_tag> more turn(s)"
        n1 = "Продлится ещё <n> ход"
        n2 = "Продлится ещё <n> хода"
        n5 = "Продлится ещё <n> ходов"
    }
    // FILE: scripts/skills/effects/cp_loaded_compressed_net_effect.nut
    {
        en = "Loaded with Compressed Net"
        ru = "Заряжено сжатой сетью"
    }
    {
        en = "Your firearm is currently loaded with a compressed net."
        ru = "Огнестрел заряжен сжатой сетью."
    }
    // en = "Inflict [$ $|Skill+net_effect] on a hit"
    {
        mode = "pattern"
        en = "Inflict <o:tag><name:str><c:tag> on a hit"
        ru = "При попадании накладывает <o><name:t><c>"
        skip_unmatched = true  // parseString() turns [text|Key] into tags
    }
    {
        // text = "Deal " + ::MSU.Text.colorizeMultWithText(this.m.CP_DamageTotalMult) + " damage",
        mode = "pattern"
        en = "Deal <m:val_tag> <more:word> damage"
        ru = "Наносит на <m> <more:t> урона"
    }
    {
        // text = "Lasts until you attack with " + ::MSU.Text.colorPositive(this.getItem().getName()),
        mode = "pattern"
        en = "Lasts until you attack with <i:str_tag>"
        ru = "Действует до атаки оружием <i>"
    }
    // en = "entityId:<this.getContainer().getActor().getID()>"
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Affected by " + ::Reforged.NestedTooltips.getNestedSkillName(this, extraData)),
        mode = "pattern"
        en = "Affected by <o:tag><name:str><c:tag>"
        ru = "Под действием: <o><name:t><c>"
    }
    // FILE: scripts/skills/effects/cp_loaded_incendiary_shot_effect.nut
    {
        en = "Loaded with Incendiary Ammo"
        ru = "Заряжено зажигательной дробью"
    }
    {
        en = "Your firearm is currently loaded with incendiary shot."
        ru = "Огнестрел заряжен зажигательной дробью."
    }
    {
        en = "Convert all weapon damage to fire damage"
        ru = "Весь урон оружия становится огненным"
    }
    {
        // text = "Convert all damage to fire damage with " + ::MSU.Text.colorPositive(this.getItem().getName()),
        mode = "pattern"
        en = "Convert all damage to fire damage with <i:str_tag>"
        ru = "Весь урон при атаке оружием <i> становится огненным"
    }
    {
        // text = ::Reforged.Mod.Tooltips.parseString("Light the targeted tile on fire for " + ::MSU.Text.colorPositive(this.m.CP_BurningGroundDuration) + ::Reforged.Mod.Tooltips.parseString(" [turn(s)|Concept.Turn] on a hit")),
        plural = "n"
        en = "Light the targeted tile on fire for <n:int_tag> <o:tag>turn(s)<c:tag> on a hit"
        n1 = "При попадании поджигает клетку цели на <n> <o>ход<c>"
        n2 = "При попадании поджигает клетку цели на <n> <o>хода<c>"
        n5 = "При попадании поджигает клетку цели на <n> <o>ходов<c>"
    }
    // FILE: scripts/skills/special/cp_bird_auto_release.nut
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(owner) + "\'s " + this.getItem().getName() + " got scared and flew away.");
        mode = "pattern"
        en = "<a:str_tag>'s <i:str> got scared and flew away."
        ru = "<i:t> персонажа <a> пугается и улетает."
    }
    // FILE: scripts/skills/traits/cp_creative_trait.nut
    {
        en = "This character is a source of innovation, occasionally finding brilliant solutions in the heat of battle."
        ru = "Этот персонаж — кладезь задумок: порой и в пылу боя находит блестящие решения."
    }
]
::Rosetta.add(rosetta, pairs);
