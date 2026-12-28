local rosetta = {
    mod = {id = "blazing_deserts_plus", version = 0.12}
    author = "hackflow"
    lang = "ru"
    min_rosetta = "0.6.0"
}

if (!("Rosetta" in getroottable())) return;
if ("checkVersion" in ::Rosetta) { if (!::Rosetta.checkVersion(rosetta)) return }
else if (::Hooks.SQClass.ModVersion(::Rosetta.Version) < ::Hooks.SQClass.ModVersion(rosetta.min_rosetta)) return;

local pairs = [
    // FILE: script_hooks/!bdp_constants.nut
    {
        en = "Indebted"
        ru = "Непрощённые"
    }
    // en = "Gladiator"
    // en = "Mercenary"
    // en = "Swordmaster"
    // en = "Oathbringer"
    // en = "Direwolf"
    {
        en = "Lindwurm"
        ru = "Линдвурм"
    }
    // en = "Unhold"
    // en = "Webknecht"
    // en = "Serpent"
    // en = "Hyena"
    // en = "Wardog"
    // en = "Warhound"
    {
        en = "Blade Dancer"
        ru = "Танцующий с клинком"
    }
    {
        en = "Desert Devil"
        ru = "Пустынный дьявол"
    }
    {
        en = "Sword Devil"
        ru = "Дьявол клинка"
    }
    {
        en = "Sword Saint"
        ru = "Святой меча"
    }
    {
        en = "Direwolves"
        ru = "Лютоволки"
    }
    {
        en = "Hounds"
        ru = "Псы"
    }
    {
        en = "Bloodhounds"
        ru = "Ищейки"
    }
    {
        en = "Pack Hunters"
        ru = "Стайные охотники"
    }
    {
        en = "Wardogs"
        ru = "Боевые псы"
    }
    {
        en = "Canines"
        ru = "Псовые"
    }
    {
        en = "Wolf Pack"
        ru = "Волчья стая"
    }
    {
        en = "Pit Fighters"
        ru = "Бойцы ям"
    }
    {
        en = "Gladiators"
        ru = "Гладиаторы"
    }
    {
        en = "Champions"
        ru = "Чемпионы"
    }
    {
        en = "Fighters"
        ru = "Бойцы"
    }
    {
        en = "Arena Masters"
        ru = "Мастера боёв"
    }
    {
        en = "Men"
        ru = "Люди"
    }
    {
        en = "Hyenas"
        ru = "Гиены"
    }
    {
        en = "Blood Pack"
        ru = "Кровавая стая"
    }
    {
        en = "Mongrels"
        ru = "Дворняги"
    }
    {
        en = "Carrion Eaters"
        ru = "Падальщики"
    }
    {
        en = "Slaves"
        ru = "Рабы"
    }
    {
        en = "Laborers"
        ru = "Работяги"
    }
    {
        en = "War Criminals"
        ru = "Военные преступники"
    }
    {
        en = "Deserters"
        ru = "Дезертиры"
    }
    {
        en = "Lindwurms"
        ru = "Линдвурмы"
    }
    {
        en = "Great Serpents"
        ru = "Великие змеи"
    }
    {
        en = "Giant Serpents"
        ru = "Исполинские змеи"
    }
    {
        en = "Dragons"
        ru = "Драконы"
    }
    {
        en = "Demi-Dragons"
        ru = "Полудраконы"
    }
    {
        en = "Northwurms"
        ru = "Северные вурмы"
    }
    {
        en = "Iron Ravens"
        ru = "Железные Вороны"
    }
    {
        en = "Golden Order"
        ru = "Золотой Орден"
    }
    {
        en = "Swords of the South"
        ru = "Мечи Юга"
    }
    {
        en = "Wolves of Bleak Forest"
        ru = "Волки Мрачнолесья"
    }
    {
        en = "Black Shields"
        ru = "Черные Щиты"
    }
    {
        en = "Iron Crown Company"
        ru = "Железные Короны"
    }
    {
        en = "Radobrecht's Swords"
        ru = "Мечи Радобрехта"
    }
    {
        en = "Whistling Arrows"
        ru = "Свистящие Стрелы"
    }
    {
        en = "Azure Boars"
        ru = "Лазурные Пики"
    }
    {
        en = "Fang and Coin"
        ru = "Золотые Клыки"
    }
    {
        en = "Red Legion"
        ru = "Красный Легион"
    }
    {
        en = "Hungry Hounds"
        ru = "Голодные Псы"
    }
    {
        en = "Crimson Daggers"
        ru = "Алые Кинжалы"
    }
    {
        en = "King's End Company"
        ru = "Конец короля"
    }
    {
        en = "Black Company"
        ru = "Черный Отряд"
    }
    {
        en = "Second Sons"
        ru = "Вторые Сыновья"
    }
    {
        en = "Walther's Fellowship"
        ru = "Братство Вальтера"
    }
    {
        en = "Grudgebringers"
        ru = "Завистники"
    }
    {
        en = "Bernhard's Bears"
        ru = "Медведи Бернхарда"
    }
    {
        en = "Silver Claw"
        ru = "Серебряный Коготь"
    }
    {
        en = "Iron Brotherhood"
        ru = "Железное Братство"
    }
    {
        en = "Orcbane Company"
        ru = "Проклятье Орков"
    }
    {
        en = "Iron Covenant"
        ru = "Железный Завет"
    }
    {
        en = "Unbroken Third"
        ru = "Непокоренная Троица"
    }
    {
        en = "Dogs of War"
        ru = "Псы Войны"
    }
    {
        en = "Falkenberg's Legion"
        ru = "Легион Фалькенберга"
    }
    {
        en = "Free Men"
        ru = "Вольные Люди"
    }
    {
        en = "Lords of War"
        ru = "Владыки Войны"
    }
    {
        en = "Northern Company"
        ru = "Северный Отряд"
    }
    {
        en = "Forsaken Returned"
        ru = "Отступники"
    }
    {
        en = "White Company"
        ru = "Белый Отряд"
    }
    {
        en = "Widowmakers"
        ru = "Вдоводелы"
    }
    {
        en = "Cold Hearts Company"
        ru = "Жестокосердные"
    }
    {
        en = "Burning Sun Company"
        ru = "Ярость Солнца"
    }
    {
        en = "Chosen Few"
        ru = "Избранные"
    }
    {
        en = "Dead Men"
        ru = "Мертвецы"
    }
    {
        en = "Bronzeheads"
        ru = "Бронзоголовые"
    }
    {
        en = "Markland Pikes"
        ru = "Пики Маркланда"
    }
    {
        en = "Hammerguard"
        ru = "Гвардия Молота"
    }
    {
        en = "Crowntakers"
        ru = "Казнокрады"
    }
    {
        en = "Silverreach Spears"
        ru = "Серебряные Шипы"
    }
    {
        en = "Iron Pact"
        ru = "Стальной Пакт"
    }
    {
        en = "Blood Bound"
        ru = "Братья по Крови"
    }
    {
        en = "Bulwark"
        ru = "Оплот"
    }
    {
        en = "Dawn's March"
        ru = "Поступь рассвета"
    }
    {
        en = "Sons of Winter"
        ru = "Сыновья Зимы"
    }
    {
        en = "Company of the River House"
        ru = "Отряд Междуречья"
    }
    {
        en = "Flaming Comet Company"
        ru = "Отряд Багровой Звезды"
    }
    {
        en = "Grand Company"
        ru = "Великая Компания"
    }
    {
        en = "Rightful Ravagers"
        ru = "Праведные Опустошители"
    }
    {
        en = "Forsaken Brigade"
        ru = "Когорта Отринутых"
    }
    {
        en = "Battle's Chosen"
        ru = "Избранники битвы"
    }
    {
        en = "Bringers of Peace"
        ru = "Приносящие Мир"
    }
    {
        en = "Shields of the Night"
        ru = "Темные Щиты"
    }
    {
        en = "Bone Wardens"
        ru = "Костяные Стражи"
    }
    {
        en = "Lost Legion"
        ru = "Потерянный Легион"
    }
    {
        en = "Jackals of Seigau"
        ru = "Шакалы Зайгау"
    }
    {
        en = "Nachzehrers"
        ru = "Нахцереры"
    }
    {
        en = "Ghouls"
        ru = "Упыри"
    }
    {
        en = "Devourers"
        ru = "Пожиратели"
    }
    {
        en = "Gore Eaters"
        ru = "Кровоеды"
    }
    {
        en = "Nomads"
        ru = "Кочевники"
    }
    {
        en = "Scourge"
        ru = "Гроза"
    }
    {
        en = "Tyrants"
        ru = "Тираны"
    }
    {
        en = "Serpents"
        ru = "Аспиды"
    }
    {
        en = "Scorpions"
        ru = "Скорпионы"
    }
    {
        en = "Wanderers"
        ru = "Странники"
    }
    {
        en = "Bandits"
        ru = "Разбойники"
    }
    {
        en = "Outlaws"
        ru = "Беззаконники"
    }
    {
        en = "Unholds"
        ru = "Тролли"
    }
    {
        en = "Giants"
        ru = "Великаны"
    }
    {
        en = "Trolls"
        ru = "Тролли-людоеды"
    }
    {
        en = "Snakes"
        ru = "Змеи"
    }
    {
        en = "Constrictors"
        ru = "Удавы"
    }
    {
        en = "Webknechts"
        ru = "Сетеплёты"
    }
    {
        en = "Spiders"
        ru = "Пауки"
    }
    {
        en = "Arachnids"
        ru = "Паукообразные"
    }
    {
        en = "Beholders"
        ru = "Многоглазы"
    }
    {
        en = "the Dune Sea"
        fg = "Моря дюн"
    }
    {
        en = "the Silver Sands"
        fg = "Серебряных песков"
    }
    {
        en = "the Dead Sands"
        fg = "Мёртвых песков"
    }
    {
        en = "the Golden Flats"
        fg = "Золотых равнин"
    }
    {
        en = "the Timeless Sands"
        fg = "Вечных песков"
    }
    {
        en = "the Glittering Sands"
        fg = "Блестящих песков"
    }
    {
        en = "the Scorching Desert"
        fg = "Палящей пустыни"
    }
    {
        en = "Emptiness"
        fg = "Пустоты"
    }
    {
        en = "the Emptiness"
        fg = "Пустоты"
    }
    {
        en = "the Burning Barrens"
        fg = "Горящих пустошей"
    }
    {
        en = "the Southern Sands"
        fg = "Южных песков"
    }
    {
        en = "the Dusty Desert"
        fg = "Пыльной пустыни"
    }
    {
        en = "the Sea of Sand"
        fg = "Песчаного моря"
    }
    {
        en = "the Great Desert"
        fg = "Великой пустыни"
    }
    {
        en = "the Neverending Sands"
        fg = "Бескрайних песков"
    }
    {
        en = "the Southern Reach"
        fg = "Южных пределов"
    }
    {
        en = "the Mumbling Sands"
        fg = "Бормочущих песков"
    }
    {
        en = "the Whispering Sands"
        fg = "Шепчущих песков"
    }
    {
        en = "the Shifting Sands"
        fg = "Блуждающих песков"
    }
    {
        en = "the Moaning Sands"
        fg = "Стонущих песков"
    }
    {
        en = "the Sparkling Sands"
        fg = "Искристых песков"
    }
    {
        en = "the Glistening Flats"
        fg = "Сверкающих равнин"
    }
    {
        en = "the Dry Wastes"
        fg = "Сухих пустошей"
    }
    {
        en = "the Lost Oasis"
        fg = "Затерянного оазиса"
    }
    {
        en = "the Green Shallows"
        fg = "Зелёных отмелей"
    }
    {
        en = "the Emerald Basin"
        fg = "Изумрудной низины"
    }
    {
        en = "the Fruitful Shallows"
        fg = "Плодородных отмелей"
    }
    {
        en = "the Springs of Life"
        fg = "Источников жизни"
    }
    {
        en = "the Gift of God"
        fg = "Дара божьего"
    }
    {
        en = "the Prophet's Salvation"
        fg = "Спасения пророка"
    }
    {
        en = "the Wetlands"
        fg = "Топей"
    }
    {
        en = "Bleak Forest"
        fg = "Мрачного леса"
    }
    {
        en = "Dire Woods"
        fg = "Зловещего леса"
    }
    {
        en = "Dismal Woods"
        fg = "Унылого леса"
    }
    {
        en = "Dusky Forest"
        fg = "Сумеречного леса"
    }
    {
        en = "Scoundrels' Forest"
        fg = "Леса негодяев"
    }
    {
        en = "Boar Woods"
        fg = "Кабаньего леса"
    }
    {
        en = "Bandit's Rest"
        fg = "Разбойничьего привала"
    }
    {
        en = "Splinterdale"
        fg = "Щепного дола"
    }
    {
        en = "Spiderwood"
        fg = "Паучьего леса"
    }
    {
        en = "Tickbrake"
        fg = "Клещевой чащи"
    }
    {
        en = "the Druid's Grove"
        fg = "Рощи друида"
    }
    {
        en = "Brittle Branch Woods"
        fg = "Леса ломких веток"
    }
    {
        en = "Ravenhold"
        fg = "Воронова гнезда"
    }
    {
        en = "Needlegrove"
        fg = "Игольчатой рощи"
    }
    {
        en = "the Rustling Thicket"
        fg = "Шуршащей чащи"
    }
    {
        en = "Mossy Pine Woods"
        fg = "Мшистого сосняка"
    }
    {
        en = "Crows Nest"
        fg = "Вороньего гнезда"
    }
    {
        en = "Black Forest"
        fg = "Чёрного леса"
    }
    {
        en = "Prowlers' Woods"
        fg = "Леса лиходеев"
    }
    {
        en = "Gloomy Woods"
        fg = "Хмурого леса"
    }
    {
        en = "Wolfwood"
        fg = "Волчьего леса"
    }
    {
        en = "Black Woods"
        fg = "Чёрных дебрей"
    }
    {
        en = "Murmuring Woods"
        fg = "Шепчущего леса"
    }
    {
        en = "Dark Thorn Wilds"
        fg = "Чернотерновой глуши"
    }
    {
        en = "Hedgehog Thicket"
        fg = "Ежовой чащи"
    }
    {
        en = "the Misty Covert"
        fg = "Туманного укрытия"
    }
    {
        en = "Borderdale"
        fg = "Пограничного дола"
    }
    {
        en = "the Temple Grove"
        fg = "Храмовой рощи"
    }
    {
        en = "Wretched Woods"
        fg = "Жалкого леса"
    }
    {
        en = "Elder Woods"
        fg = "Старшего леса"
    }
    {
        en = "the Hexenwald"
        fg = "Ведьминого леса"
    }
    {
        en = "the Ancient Forest"
        fg = "Древнего леса"
    }
    {
        en = "Ranger's Rest"
        fg = "Привала следопыта"
    }
    {
        en = "Oldgrowth"
        fg = "Старолесья"
    }
    {
        en = "Hunter's Bosk"
        fg = "Охотничьей рощи"
    }
    {
        en = "Sylvan Woods"
        fg = "Лесной глуши"
    }
    {
        en = "Snapping Twig Forest"
        fg = "Леса хрустящих веток"
    }
    {
        en = "Antlerfold"
        fg = "Оленьего лога"
    }
    {
        en = "Old Forest"
        fg = "Старого леса"
    }
    {
        en = "Greenwood Forest"
        fg = "Зелёного леса"
    }
    {
        en = "Mossy Woods"
        fg = "Мшистого леса"
    }
    {
        en = "Misty Woods"
        fg = "Туманного леса"
    }
    {
        en = "Timberland"
        fg = "Строевого бора"
    }
    {
        en = "Whispering Groves"
        fg = "Шепчущих рощ"
    }
    {
        en = "Grand Hare Woods"
        fg = "Большого заячьего леса"
    }
    {
        en = "the Chestnut Grove"
        fg = "Каштановой рощи"
    }
    {
        en = "Blackwood Forest"
        fg = "Чернолесья"
    }
    {
        en = "Stormy Woods"
        fg = "Грозового леса"
    }
    {
        en = "the Wicked Woods"
        fg = "Недоброго леса"
    }
    {
        en = "Gray Toad Woodlands"
        fg = "Леса серых жаб"
    }
    {
        en = "Crowned Oak Forest"
        fg = "Леса венценосного дуба"
    }
    {
        en = "Elderberry Woods"
        fg = "Бузинного леса"
    }
    {
        en = "the Elm Grove"
        fg = "Вязовой рощи"
    }
    {
        en = "Black Mole Woods"
        fg = "Леса чёрного крота"
    }
    {
        en = "Brookwood"
        fg = "Ручейного леса"
    }
    {
        en = "Springwood"
        fg = "Родникового леса"
    }
    {
        en = "Everwoods"
        fg = "Вечного леса"
    }
    {
        en = "Red Worm Woods"
        fg = "Леса красных червей"
    }
    {
        en = "Fiery Woods"
        fg = "Огненного леса"
    }
    {
        en = "Smoldering Woods"
        fg = "Тлеющего леса"
    }
    {
        en = "Ember Forest"
        fg = "Угольного леса"
    }
    {
        en = "the Vibrant Grove"
        fg = "Цветущей рощи"
    }
    {
        en = "Foxfold Forest"
        fg = "Лисьего леса"
    }
    {
        en = "Somerhurst"
        fg = "Летнего холма"
    }
    {
        en = "Fireander"
        fg = "Огнеземья"
    }
    {
        en = "Blood Woods"
        fg = "Кровавого леса"
    }
    {
        en = "Blazing Forest"
        fg = "Пылающего леса"
    }
    {
        en = "the Vermillion Woods"
        fg = "Алого леса"
    }
    {
        en = "Crimson Forest"
        fg = "Багрового леса"
    }
    {
        en = "Auburn Woods"
        fg = "Рыжего леса"
    }
    {
        en = "Redwood"
        fg = "Краснолесья"
    }
    {
        en = "Birch Timberland"
        fg = "Березняка"
    }
    {
        en = "Waterwood Forest"
        fg = "Заводного леса"
    }
    {
        en = "Pyrewood"
        fg = "Кострового леса"
    }
    {
        en = "Beatroot Wilds"
        fg = "Свекольной глуши"
    }
    {
        en = "Bogwood Grove"
        fg = "Болотной рощи"
    }
    {
        en = "Yellowleaf's Range"
        fg = "Желтолистья"
    }
    {
        en = "Bloodbloom Woods"
        fg = "Леса кровоцвета"
    }
    {
        en = "Redbark Forest"
        fg = "Краснокорого леса"
    }
    {
        en = "Firerock Grove"
        fg = "Рощи огненного камня"
    }
    {
        en = "Bonefold Barrow"
        fg = "Костяного кургана"
    }
    {
        en = "Knight's Axe Hills"
        fg = "Холмов рыцарского топора"
    }
    {
        en = "Skullsbreath Mound"
        fg = "Кургана дыхания черепов"
    }
    {
        en = "the Ancient Knolls"
        fg = "Древних бугров"
    }
    {
        en = "Oldlock Hills"
        fg = "Холмов старого замка"
    }
    {
        en = "the Hummocks"
        fg = "Кочек"
    }
    {
        en = "Knowesfold"
        fg = "Холмогорья"
    }
    {
        en = "the Ancient Cairns"
        fg = "Древних пирамид"
    }
    {
        en = "Humming Hills"
        fg = "Гудящих холмов"
    }
    {
        en = "the Misty Barrows"
        fg = "Туманных курганов"
    }
    {
        en = "Boulderhills"
        fg = "Валунных холмов"
    }
    {
        en = "the Ghost Hills"
        fg = "Призрачных холмов"
    }
    {
        en = "the Shinglehumps"
        fg = "Галечных горбов"
    }
    {
        en = "Earthwatch Hills"
        fg = "Дозорных холмов"
    }
    {
        en = "the Giant's Pebbles"
        fg = "Камешков великана"
    }
    {
        en = "Buried Snake Hills"
        fg = "Холмов погребённой змеи"
    }
    {
        en = "Skullslide Hills"
        fg = "Холмов катящихся черепов"
    }
    {
        en = "Rustcave Hills"
        fg = "Холмов ржавых пещер"
    }
    {
        en = "Witchmount Hills"
        fg = "Ведьминых холмов"
    }
    {
        en = "Juniper Hills"
        fg = "Можжевеловых холмов"
    }
    {
        en = "White Goat Mounds"
        fg = "Курганов белой козы"
    }
    {
        en = "Barum"
        fg = "Барума"
    }
    {
        en = "the Reach"
        fg = "Предела"
    }
    {
        en = "the Whispering Hills"
        fg = "Шепчущих холмов"
    }
    {
        en = "the Bronze Hills"
        fg = "Бронзовых холмов"
    }
    {
        en = "Willowshire Hillside"
        fg = "Ивовых склонов"
    }
    {
        en = "the Scarlet Hills"
        fg = "Алых холмов"
    }
    {
        en = "the Giant's Slopes"
        fg = "Склонов великана"
    }
    {
        en = "the Gloomy Hills"
        fg = "Хмурых холмов"
    }
    {
        en = "the Collapsing Hills"
        fg = "Осыпающихся холмов"
    }
    {
        en = "the Spine of the World"
        fg = "Хребта мира"
    }
    {
        en = "Sleeping Giant's Back"
        fg = "Спины спящего великана"
    }
    {
        en = "the Jagged Spires"
        fg = "Зубчатых шпилей"
    }
    {
        en = "the Wall of the Gods"
        fg = "Стены богов"
    }
    {
        en = "the Dreaded Rocks"
        fg = "Страшных скал"
    }
    {
        en = "Rocky Ridge"
        fg = "Скалистого гребня"
    }
    {
        en = "Jagged Summit"
        fg = "Зубчатой вершины"
    }
    {
        en = "Silver Ridge"
        fg = "Серебряного гребня"
    }
    {
        en = "Misty Summit"
        fg = "Туманной вершины"
    }
    {
        en = "the Iron Mountains"
        fg = "Железных гор"
    }
    {
        en = "Dragonteeth Mountain"
        fg = "Горы драконьих зубов"
    }
    {
        en = "Eagleflight Mountain"
        fg = "Горы орлиного полёта"
    }
    {
        en = "Mount Grimroof"
        fg = "Горы Гримруф"
    }
    {
        en = "the Dunspike"
        fg = "Бурого пика"
    }
    {
        en = "Dreadhorn"
        fg = "Жуткого рога"
    }
    {
        en = "Ravensbeak"
        fg = "Вороньего клюва"
    }
    {
        en = "Mount Bulkhead"
        fg = "Горы Балкхед"
    }
    {
        en = "the Bulwark"
        fg = "Оплота"
    }
    {
        en = "the Cloddheads"
        fg = "Глиняных голов"
    }
    {
        en = "Hero's Fall"
        fg = "Гибели героя"
    }
    {
        en = "the Yawning Gaps"
        fg = "Зияющих провалов"
    }
    {
        en = "Mammothshoulders"
        fg = "Мамонтовых плеч"
    }
    {
        en = "Swellpike Heights"
        fg = "Пиковых высот"
    }
    {
        en = "the Cloudcrest Mountains"
        fg = "Заоблачных гор"
    }
    {
        en = "the Evermist Mountains"
        fg = "Вечнотуманных гор"
    }
    {
        en = "Slaughtermount"
        fg = "Горы резни"
    }
    {
        en = "the Rift"
        fg = "Разлома"
    }
    {
        en = "Thundering Peaks"
        fg = "Гремящих вершин"
    }
    {
        en = "Glistening Heights"
        fg = "Сверкающих высот"
    }
    {
        en = "the Deserted Rise"
        fg = "Безлюдной возвышенности"
    }
    {
        en = "the Vast Rise"
        fg = "Обширной возвышенности"
    }
    {
        en = "Moonlit Peaks"
        fg = "Лунных вершин"
    }
    {
        en = "the Ashen Pinnacle"
        fg = "Пепельной вершины"
    }
    {
        en = "the Bare Peaks"
        fg = "Голых вершин"
    }
    {
        en = "Shadow Mountain"
        fg = "Теневой горы"
    }
    {
        en = "Grimestone Peaks"
        fg = "Вершин грязного камня"
    }
    {
        en = "Brimstone Shoulders"
        fg = "Серных плеч"
    }
    {
        en = "the Iron Peaks"
        fg = "Железных вершин"
    }
    {
        en = "Vendland"
        fg = "Вендланда"
    }
    {
        en = "Speedwell Fields"
        fg = "Верониковых полей"
    }
    {
        en = "Plainshire"
        fg = "Равнинного края"
    }
    {
        en = "Vinland"
        fg = "Винланда"
    }
    {
        en = "the Lowlands"
        fg = "Низин"
    }
    {
        en = "the Windlands"
        fg = "Ветреных земель"
    }
    {
        en = "the Wide Watch"
        fg = "Широкого дозора"
    }
    {
        en = "the Glaucious Domain"
        fg = "Сизых владений"
    }
    {
        en = "Markland"
        fg = "Маркланда"
    }
    {
        en = "Fast Clouds County"
        fg = "Края быстрых облаков"
    }
    {
        en = "Fairdale"
        fg = "Ясного дола"
    }
    {
        en = "Fleetfeet's Range"
        fg = "Угодий быстроногих"
    }
    {
        en = "Wanderer's Boon"
        fg = "Отрады странника"
    }
    {
        en = "Valeshire"
        fg = "Долинного края"
    }
    {
        en = "Ridland"
        fg = "Ридланда"
    }
    {
        en = "Greenfold"
        fg = "Зелёного лога"
    }
    {
        en = "Hogfolk"
        fg = "Свинопасов"
    }
    {
        en = "Durum"
        fg = "Дурума"
    }
    {
        en = "Shallowford"
        fg = "Мелкого брода"
    }
    {
        en = "Two Fields"
        fg = "Двух полей"
    }
    {
        en = "Kingmill"
        fg = "Королевской мельницы"
    }
    {
        en = "Minceacre"
        fg = "Мясной десятины"
    }
    {
        en = "Glendale"
        fg = "Лощин"
    }
    {
        en = "Brillfold"
        fg = "Бриллфолда"
    }
    {
        en = "Kindon"
        fg = "Киндона"
    }
    {
        en = "Greenmere"
        fg = "Зелёного озера"
    }
    {
        en = "Mooseridge"
        fg = "Лосиного гребня"
    }
    {
        en = "Altmark"
        fg = "Альтмарка"
    }
    {
        en = "Neumark"
        fg = "Ноймарка"
    }
    {
        en = "Fair Range"
        fg = "Ясных угодий"
    }
    {
        en = "Middlemark"
        fg = "Мидлмарка"
    }
    {
        en = "the Grasslands"
        fg = "Лугов"
    }
    {
        en = "Moss Valley"
        fg = "Мшистой долины"
    }
    {
        en = "Wideacre"
        fg = "Широкой десятины"
    }
    {
        en = "Southbloom"
        fg = "Южного цвета"
    }
    {
        en = "Dawnland"
        fg = "Рассветного края"
    }
    {
        en = "Oak Wood Meadows"
        fg = "Дубравных лугов"
    }
    {
        en = "Southwind Acres"
        fg = "Полей южного ветра"
    }
    {
        en = "Meadowcove"
        fg = "Лугового залива"
    }
    {
        en = "Willow's Fields"
        fg = "Ивовых полей"
    }
    {
        en = "Nightingale Valley"
        fg = "Соловьиной долины"
    }
    {
        en = "Silversage Fields"
        fg = "Полей серебристого шалфея"
    }
    {
        en = "Heartsong's Range"
        fg = "Угодий сердечной песни"
    }
    {
        en = "the Scrublands"
        fg = "Кустарников"
    }
    {
        en = "the Drylands"
        fg = "Засушливых земель"
    }
    {
        en = "the Torched Plains"
        fg = "Выжженных равнин"
    }
    {
        en = "the Red Lowlands"
        fg = "Красных низин"
    }
    {
        en = "the Scorching Shire"
        fg = "Палящего края"
    }
    {
        en = "Golden Valley"
        fg = "Золотой долины"
    }
    {
        en = "the Southern Steppe"
        fg = "Южной степи"
    }
    {
        en = "Southmark"
        fg = "Зюдмарка"
    }
    {
        en = "the Scald"
        fg = "Ожога"
    }
    {
        en = "Bleached Bone Dale"
        fg = "Дола белёных костей"
    }
    {
        en = "Droughtshire"
        fg = "Края засухи"
    }
    {
        en = "the Sunpan"
        fg = "Солнечной сковороды"
    }
    {
        en = "the Dryweeds"
        fg = "Сухотравья"
    }
    {
        en = "Thornvale"
        fg = "Терновой долины"
    }
    {
        en = "the Bronze Flats"
        fg = "Бронзовых равнин"
    }
    {
        en = "Dire Hold"
        fg = "Зловещей твердыни"
    }
    {
        en = "Parcheim"
        fg = "Пархейма"
    }
    {
        en = "Smallriver Hold"
        fg = "Твердыни малой реки"
    }
    {
        en = "Razorshrub"
        fg = "Острого кустарника"
    }
    {
        en = "Gnarlheim"
        fg = "Гнарльхейма"
    }
    {
        en = "Gritstone"
        fg = "Песчаника"
    }
    {
        en = "Suderos"
        fg = "Судероса"
    }
    {
        en = "Suderland"
        fg = "Судерланда"
    }
    {
        en = "Solsweald"
        fg = "Сольсвальда"
    }
    {
        en = "Rustyblade Mesa"
        fg = "Плато ржавого клинка"
    }
    {
        en = "Muskena"
        fg = "Мускены"
    }
    {
        en = "Solstein"
        fg = "Сольштейна"
    }
    {
        en = "Southwatch"
        fg = "Южного дозора"
    }
    {
        en = "Sunreach"
        fg = "Солнечного предела"
    }
    {
        en = "Sandshear"
        fg = "Песчаных ножниц"
    }
    {
        en = "Skauna"
        fg = "Скауны"
    }
    {
        en = "Caskain"
        fg = "Каскайна"
    }
    {
        en = "Maraman"
        fg = "Марамана"
    }
    {
        en = "Jundland"
        fg = "Юндланда"
    }
    {
        en = "the Borderlands"
        fg = "Пограничья"
    }
    {
        en = "the Black Marshes"
        fg = "Чёрных болот"
    }
    {
        en = "the Dead Ponds"
        fg = "Мёртвых прудов"
    }
    {
        en = "the Tar Fields"
        fg = "Смоляных полей"
    }
    {
        en = "Peatfold"
        fg = "Торфяного лога"
    }
    {
        en = "the Suffocating Bog"
        fg = "Удушливой трясины"
    }
    {
        en = "the Eerie Marshes"
        fg = "Жутких болот"
    }
    {
        en = "the Black Morass"
        fg = "Чёрной трясины"
    }
    {
        en = "the Sticky Wallow"
        fg = "Липкой лужи"
    }
    {
        en = "the Dreaded Mire"
        fg = "Страшной топи"
    }
    {
        en = "the Murky Swamplands"
        fg = "Мутных болот"
    }
    {
        en = "Mortun"
        fg = "Мортуна"
    }
    {
        en = "Blackfan"
        fg = "Чёрного веера"
    }
    {
        en = "Gallowsbog"
        fg = "Висельного болота"
    }
    {
        en = "Dungslump"
        fg = "Навозной кучи"
    }
    {
        en = "Houndsmarsh"
        fg = "Собачьего болота"
    }
    {
        en = "Shipreath Marsh"
        fg = "Корабельного болота"
    }
    {
        en = "the Cursed Lands"
        fg = "Проклятых земель"
    }
    {
        en = "Grimdowns"
        fg = "Угрюмых низин"
    }
    {
        en = "the Reeds"
        fg = "Камышей"
    }
    {
        en = "Froghold"
        fg = "Лягушачьей твердыни"
    }
    {
        en = "Spidergrove"
        fg = "Паучьей рощи"
    }
    {
        en = "Duke's Demise"
        fg = "Погибели герцога"
    }
    {
        en = "the Bottomless Pits"
        fg = "Бездонных ям"
    }
    {
        en = "Poisonbreath Marshes"
        fg = "Болот ядовитого дыхания"
    }
    {
        en = "Froglickers Grove"
        fg = "Рощи жаболизов"
    }
    {
        en = "Deadbottom"
        fg = "Мёртвого дна"
    }
    {
        en = "the Marshlands"
        fg = "Болотистых земель"
    }
    {
        en = "the Desolate Moor"
        fg = "Безлюдной пустоши"
    }
    {
        en = "Black Fumes Polder"
        fg = "Польдера чёрных испарений"
    }
    {
        en = "the Endless Polder"
        fg = "Бескрайнего польдера"
    }
    {
        en = "Riverland Glades"
        fg = "Приречных полян"
    }
    {
        en = "Southland Bowels"
        fg = "Недр юга"
    }
    {
        en = "the Azure Marsh"
        fg = "Лазурного болота"
    }
    {
        en = "Thousand Mirrors Bog"
        fg = "Топи тысячи зеркал"
    }
    {
        en = "the Narrow Quag"
        fg = "Узкой трясины"
    }
    {
        en = "the Glades of Decay"
        fg = "Гниющих полян"
    }
    {
        en = "the Ashen Wetlands"
        fg = "Пепельных топей"
    }
    {
        en = "the Savage Bog"
        fg = "Дикой трясины"
    }
    {
        en = "the Forbidden Waters"
        fg = "Запретных вод"
    }
    {
        en = "Dreadmoor"
        fg = "Жуткой пустоши"
    }
    {
        en = "Shuffling Bones Swale"
        fg = "Топи шаркающих костей"
    }
    {
        en = "the Plague Graves"
        fg = "Чумных могил"
    }
    {
        en = "Rotting Bones Rest"
        fg = "Покоя гнилых костей"
    }
    {
        en = "White Bones Hollow"
        fg = "Пещеры белых костей"
    }
    {
        en = "Adventure's End"
        fg = "Конца странствий"
    }
    {
        en = "Last Hope's End"
        fg = "Конца последней надежды"
    }
    {
        en = "the Sunken Battlefield"
        fg = "Затонувшего поля боя"
    }
    {
        en = "the Overflowing Grave"
        fg = "Переполненной могилы"
    }
    {
        en = "the Field of Bones"
        fg = "Поля костей"
    }
    {
        en = "the Doomed Fields"
        fg = "Обречённых полей"
    }
    {
        en = "the Defiled Battlefield"
        fg = "Осквернённого поля боя"
    }
    {
        en = "White Bones Menagerie"
        fg = "Белокостного зверинца"
    }
    {
        en = "Vulture's Feast"
        fg = "Пира стервятников"
    }
    {
        en = "Last Lord's Demise"
        fg = "Погибели последнего лорда"
    }
    {
        en = "Skeleton Mountains"
        fg = "Костяных гор"
    }
    {
        en = "the Desert Tents"
        fg = "Пустынных шатров"
    }
    {
        en = "the Hidden Tents"
        fg = "Скрытых шатров"
    }
    {
        en = "the Fleeting Camp"
        fg = "Мимолётного лагеря"
    }
    {
        en = "the Flying Tents"
        fg = "Летящих шатров"
    }
    {
        en = "the Moving Tents"
        fg = "Кочующих шатров"
    }
    {
        en = "the Golden Tents"
        fg = "Золотых шатров"
    }
    {
        en = "the Crimson Tents"
        fg = "Багровых шатров"
    }
    {
        en = "the Blazing Shelter"
        fg = "Пылающего приюта"
    }
    {
        en = "the Wandering Tents"
        fg = "Странствующих шатров"
    }
    {
        en = "the Sandcovered Tents"
        fg = "Занесённых песком шатров"
    }
    {
        en = "the Hidden Camp"
        fg = "Скрытого лагеря"
    }
    {
        en = "the Travelers' Camp"
        fg = "Лагеря путников"
    }
    {
        en = "the Desert Shelter"
        fg = "Пустынного приюта"
    }
    {
        en = "Desert Scourge Camp"
        fg = "Лагеря бича пустыни"
    }
    {
        en = "Raiders' Retreat"
        fg = "Убежища налётчиков"
    }
    {
        en = "Red Sands Camp"
        fg = "Лагеря кровавых шатров"
    }
    {
        en = "Burning Sands Camp"
        fg = "Лагеря пылающих песков"
    }
    {
        en = "White Sands Camp"
        fg = "Лагеря белых песков"
    }
    {
        en = "Free-Souls Encampment"
        fg = "Стоянки свободных"
    }
    {
        en = "Golden Sun Hideout"
        fg = "Убежища златого солнца"
    }
    {
        en = "Shifting Sands Hideout"
        fg = "Убежища блуждающих песков"
    }
    {
        en = "the City of Tents"
        fg = "Города шатров"
    }
    {
        en = "the Wandering City"
        fg = "Странствующего города"
    }
    {
        en = "Blazing Sun Camp"
        fg = "Лагеря палящего солнца"
    }
    {
        en = "the Wandering Kingdom"
        fg = "Странствующего царства"
    }
    {
        en = "Dead Oasis Camp"
        fg = "Лагеря засохшего оазиса"
    }
    {
        en = "the City of Golden Sands"
        fg = "Города золотых песков"
    }
    {
        en = "the North"
        fg = "Севера"
    }
    {
        en = "the Highlands"
        fg = "Нагорья"
    }
    {
        en = "the Hills"
        fg = "Холмов"
    }
    {
        en = "the Shadowed Lands"
        fg = "Сумрачных земель"
    }
    {
        en = "the Slitherer's Den"
        fg = "Логова ползуна"
    }
    {
        en = "the Hissing Fang"
        fg = "Шипящего клыка"
    }
    {
        en = "the Iridescent Scale"
        fg = "Радужной чешуи"
    }
    {
        en = "the Broodmother"
        fg = "Матери выводка"
    }
    {
        en = "the Silk Oasis"
        fg = "Шёлкового оазиса"
    }
    {
        en = "A free crownling company travelling the lands and lending their swords to the highest bidder."
        ru = "Вольный отряд алчущих крон, что странствует по миру и продаёт свои мечи тому, кто больше заплатит."
    }
    {
        en = "Peregrine's Answer"
        ru = "Ответ сапсана"
    }
    {
        en = "Hand of Al-Kashim"
        ru = "Рука Аль-Кашима"
    }
    {
        en = "Tearful Hyenas"
        ru = "Плачущие гиены"
    }
    {
        en = "Keepers of the Vault"
        ru = "Хранители подземелья"
    }
    {
        en = "Sand and Sulphur Company"
        ru = "Песок и сера"
    }
    {
        en = "Company of the Lone Tree"
        ru = "Отряд одинокого древа"
    }
    // FILE: script_hooks/bdp_add_arena_module.nut
    // en = "Saving with Blazing Deserts+ version: <bdpVersion>"
    // en = "BDPVersion"
    // en = "Blazing Deserts+ version: <World.Statistics.getFlags().getAsInt(BDPVersion)>"
    // en = "destroy"
    // en = "clear"
    // FILE: script_hooks/bdp_arena_building.nut
    {
        en = "Arena"
        ru = "Арена"
    }
    {
        en = "The arena offers an opportunity to earn gold and fame in fights that are to the death, and in front of crowds that cheer for the most gruesome manner in which lives are dispatched."
        ru = "Арена позволяет заработать золото и славу в смертельных боях на глазах у ликующей толпы, услаждая её ужасным кровопролитием."
    }
    {
        en = "No more matches take place here today. Come back tomorrow!"
        ru = "Сегодня боёв больше не будет. Приходите завтра!"
    }
    // FILE: script_hooks/bdp_arena_traits.nut
    {
        // ret.insert(1, { id = 2, type = "description", text = getDescription() + " So far, this character has survived " + (matches > 1 ? matches + " matches." : "one match.") });
        plural = "n"
        en = "<d:str> So far, this character has survived <n:int> matches."
        n1 = "<d> Этот персонаж пережил <n> бой на арене."
        n2 = "<d> Этот персонаж пережил <n> боя на арене."
        n5 = "<d> Этот персонаж пережил <n> боёв на арене."
    }
    {
        // ret.insert(1, { id = 2, type = "description", text = getDescription() + " So far, this character has survived " + (matches > 1 ? matches + " matches." : "one match.") });
        mode = "pattern"
        en = "<d:str> So far, this character has survived one match."
        ru = "<d> Этот персонаж пережил один бой на арене."
    }
    // FILE: script_hooks/bdp_existing_backgrounds.nut
    // en = "Excluded"
    // en = "create"
    {
        en = "Will start combat at confident morale when fighting in the arena"
        ru = "Начинает бой на арене с решительным боевым духом"
    }
    // FILE: script_hooks/bdp_new_entities.nut
    {
        en = "Crownling"
        ru = "Алчущий крон"
    }
    {
        en = "Crownlings"
        ru = "Алчущие крон"
    }
    {
        en = "Indemnifier"
        ru = "Искупивший"
    }
    {
        en = "Indemnifiers"
        ru = "Искупившие"
    }
    {
        en = "the Gilded"
        ru = "Озарённый"
    }
    // FILE: scripts/!mods_preload/!mod_bd_plus.nut
    // en = "Blazing Deserts+"
    // FILE: scripts/arena/compositions/arena_composition.nut
    {
        // _conditions.push({ Text = "Take up to " + getAllowedEntrants() + " brothers into battle" });
        plural = "n"
        en = "Take up to <n:int> brothers into battle"
        n1 = "Можно выставить не больше <n> брата"
        n2 = "Можно выставить не больше <n> братьев"
        n5 = "Можно выставить не больше <n> братьев"
    }
    {
        // _conditions.push({ Icon = item.getIcon(), Text = "Gain " + Const.Strings.getArticle(item.getName()) + item.getName() + " upon victory" });
        mode = "pattern"
        en = "Gain <item:str> upon victory"
        ru = "Награда за победу: <item:t>"
    }
    {
        en = "Gain a named item upon victory"
        ru = "За победу вы получите именной предмет"
    }
    {
        // _conditions.push({ Text = "Gain " + getPay() + " Crowns upon victory" });
        plural = "n"
        en = "Gain <n:int> Crowns upon victory"
        n1 = "За победу вы получите <n> крону"
        n2 = "За победу вы получите <n> кроны"
        n5 = "За победу вы получите <n> крон"
    }
    {
        // _conditions.push({ Text = "Gain up to " + ::BDP.Helpers.beautifyNumber(getPay() * ::BDP.Arena.PartialForceModifier * (getAllowedEntrants() - 1)) + " Crowns upon victory for fielding a partial force" });
        plural = "n"
        en = "Gain up to <n:int> Crowns upon victory for fielding a partial force"
        n1 = "За победу неполным составом вы получите ещё до <n> кроны"
        n2 = "За победу неполным составом вы получите ещё до <n> крон"
        n5 = "За победу неполным составом вы получите ещё до <n> крон"
    }
    {
        // _conditions.push({ Text = "Gain " + ::BDP.Helpers.beautifyNumber(getPay() * ::BDP.Arena.CasualtyModifier) + " Crowns upon victory for each of your casualties" });
        plural = "n"
        en = "Gain <n:int> Crowns upon victory for each of your casualties"
        n1 = "За победу вы получите <n> крону за каждого павшего брата"
        n2 = "За победу вы получите <n> кроны за каждого павшего брата"
        n5 = "За победу вы получите <n> крон за каждого павшего брата"
    }
    // FILE: scripts/arena/compositions/blade_dancer_arena_composition.nut
    {
        en = "\"A blade dancer of the nomad tribes is on the docket. Now, he might look a bit foppish, but to get the title of 'blade dancer' you must be as articulate with the blade as a bird is with the wind. Dancing expertise is optional, but they're all pretty good at that, too.\""
        ru = "\"В моём списке значится танцующий с клинком одного из пустынных племён. Слушай, хоть он и выглядит как щёголь, но звание танцующего с клинком даётся лишь тем, кто управляется с мечом лучше, чем птица с крыльями. Умение танцевать при этом необязательно, хотя и в этом деле они тоже хороши.\""
    }
    // en = "<names[Math.rand(0, names.len()-1)]> of <titles[Math.rand(0, titles.len()-1)]>"
    // Fights are named from two lists. Cities and viziers have no `fg`: they go in brackets.
    {
        mode = "pattern"
        en = "Blade Dancer of <where:str>"
        ru = "Танцующий с клинком <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Blade Dancer of <town:str>"
        ru = "Танцующий с клинком (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Desert Devil of <where:str>"
        ru = "Пустынный дьявол <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Desert Devil of <town:str>"
        ru = "Пустынный дьявол (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Sword Devil of <where:str>"
        ru = "Дьявол клинка <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Sword Devil of <town:str>"
        ru = "Дьявол клинка (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Sword Saint of <where:str>"
        ru = "Святой меча <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Sword Saint of <town:str>"
        ru = "Святой меча (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Direwolves of <where:str>"
        ru = "Лютоволки <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Direwolves of <town:str>"
        ru = "Лютоволки (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Hounds of <where:str>"
        ru = "Псы <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Hounds of <town:str>"
        ru = "Псы (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Bloodhounds of <where:str>"
        ru = "Ищейки <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Bloodhounds of <town:str>"
        ru = "Ищейки (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Pack Hunters of <where:str>"
        ru = "Стайные охотники <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Pack Hunters of <town:str>"
        ru = "Стайные охотники (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Wardogs of <where:str>"
        ru = "Боевые псы <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Wardogs of <town:str>"
        ru = "Боевые псы (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Canines of <where:str>"
        ru = "Псовые <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Canines of <town:str>"
        ru = "Псовые (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Wolf Pack of <where:str>"
        ru = "Волчья стая <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Wolf Pack of <town:str>"
        ru = "Волчья стая (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Pit Fighters of <where:str>"
        ru = "Бойцы ям <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Pit Fighters of <town:str>"
        ru = "Бойцы ям (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Gladiators of <where:str>"
        ru = "Гладиаторы <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Gladiators of <town:str>"
        ru = "Гладиаторы (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Champions of <where:str>"
        ru = "Чемпионы <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Champions of <town:str>"
        ru = "Чемпионы (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Fighters of <where:str>"
        ru = "Бойцы <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Fighters of <town:str>"
        ru = "Бойцы (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Arena Masters of <where:str>"
        ru = "Мастера боёв <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Arena Masters of <town:str>"
        ru = "Мастера боёв (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Men of <where:str>"
        ru = "Люди <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Men of <town:str>"
        ru = "Люди (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Hyenas of <where:str>"
        ru = "Гиены <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Hyenas of <town:str>"
        ru = "Гиены (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Blood Pack of <where:str>"
        ru = "Кровавая стая <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Blood Pack of <town:str>"
        ru = "Кровавая стая (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Mongrels of <where:str>"
        ru = "Дворняги <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Mongrels of <town:str>"
        ru = "Дворняги (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Carrion Eaters of <where:str>"
        ru = "Падальщики <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Carrion Eaters of <town:str>"
        ru = "Падальщики (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Indebted of <where:str>"
        ru = "Непрощённые <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Indebted of <town:str>"
        ru = "Непрощённые (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Slaves of <where:str>"
        ru = "Рабы <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Slaves of <town:str>"
        ru = "Рабы (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Laborers of <where:str>"
        ru = "Работяги <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Laborers of <town:str>"
        ru = "Работяги (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "War Criminals of <where:str>"
        ru = "Военные преступники <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "War Criminals of <town:str>"
        ru = "Военные преступники (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Deserters of <where:str>"
        ru = "Дезертиры <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Deserters of <town:str>"
        ru = "Дезертиры (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Lindwurms of <where:str>"
        ru = "Линдвурмы <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Lindwurms of <town:str>"
        ru = "Линдвурмы (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Great Serpents of <where:str>"
        ru = "Великие змеи <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Great Serpents of <town:str>"
        ru = "Великие змеи (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Giant Serpents of <where:str>"
        ru = "Исполинские змеи <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Giant Serpents of <town:str>"
        ru = "Исполинские змеи (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Dragons of <where:str>"
        ru = "Драконы <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Dragons of <town:str>"
        ru = "Драконы (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Demi-Dragons of <where:str>"
        ru = "Полудраконы <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Demi-Dragons of <town:str>"
        ru = "Полудраконы (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Northwurms of <where:str>"
        ru = "Северные вурмы <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Northwurms of <town:str>"
        ru = "Северные вурмы (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Nachzehrers of <where:str>"
        ru = "Нахцереры <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Nachzehrers of <town:str>"
        ru = "Нахцереры (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Ghouls of <where:str>"
        ru = "Упыри <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Ghouls of <town:str>"
        ru = "Упыри (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Devourers of <where:str>"
        ru = "Пожиратели <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Devourers of <town:str>"
        ru = "Пожиратели (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Gore Eaters of <where:str>"
        ru = "Кровоеды <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Gore Eaters of <town:str>"
        ru = "Кровоеды (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Nomads of <where:str>"
        ru = "Кочевники <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Nomads of <town:str>"
        ru = "Кочевники (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Scourge of <where:str>"
        ru = "Гроза <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Scourge of <town:str>"
        ru = "Гроза (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Tyrants of <where:str>"
        ru = "Тираны <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Tyrants of <town:str>"
        ru = "Тираны (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Serpents of <where:str>"
        ru = "Аспиды <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Serpents of <town:str>"
        ru = "Аспиды (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Scorpions of <where:str>"
        ru = "Скорпионы <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Scorpions of <town:str>"
        ru = "Скорпионы (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Wanderers of <where:str>"
        ru = "Странники <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Wanderers of <town:str>"
        ru = "Странники (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Bandits of <where:str>"
        ru = "Разбойники <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Bandits of <town:str>"
        ru = "Разбойники (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Outlaws of <where:str>"
        ru = "Беззаконники <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Outlaws of <town:str>"
        ru = "Беззаконники (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Unholds of <where:str>"
        ru = "Тролли <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Unholds of <town:str>"
        ru = "Тролли (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Giants of <where:str>"
        ru = "Великаны <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Giants of <town:str>"
        ru = "Великаны (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Trolls of <where:str>"
        ru = "Тролли-людоеды <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Trolls of <town:str>"
        ru = "Тролли-людоеды (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Snakes of <where:str>"
        ru = "Змеи <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Snakes of <town:str>"
        ru = "Змеи (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Constrictors of <where:str>"
        ru = "Удавы <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Constrictors of <town:str>"
        ru = "Удавы (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Webknechts of <where:str>"
        ru = "Сетеплёты <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Webknechts of <town:str>"
        ru = "Сетеплёты (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Spiders of <where:str>"
        ru = "Пауки <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Spiders of <town:str>"
        ru = "Пауки (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Arachnids of <where:str>"
        ru = "Паукообразные <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Arachnids of <town:str>"
        ru = "Паукообразные (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Beholders of <where:str>"
        ru = "Многоглазы <where:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "Beholders of <town:str>"
        ru = "Многоглазы (<town:t>)"
        skip_unmatched = true
    }
    {
        en = "the Arena"
        fg = "Арены"
        skip_unmatched = true  // extracted with the " of " it is glued by
    }
    {
        en = "the Ring"
        fg = "Круга"
        skip_unmatched = true  // extracted with the " of " it is glued by
    }
    {
        en = "the Coliseum"
        fg = "Колизея"
        skip_unmatched = true  // extracted with the " of " it is glued by
    }
    {
        en = "Bloodsport"
        fg = "Кровавых забав"
        skip_unmatched = true  // extracted with the " of " it is glued by
    }
    // FILE: scripts/arena/compositions/direwolves_arena_composition.nut
    {
        en = "\"You'll be facing hounds from up north. Now, they look like any other mongrels to me, but apparently the northerners call them 'direwolves' and tell stories of them walking on two legs like men. Pah! Down here we call them that because they 'die' swiftly when they wander into the deserts, haghaghagh!\""
        ru = "\"Тебе предстоит встретиться с псами с севера. Как по мне, обычные дворняги, но северяне зовут их 'лютоволками' и рассказывают, будто те ходят на двух ногах, словно люди. Ха! По мне, лютые они только до тех пор, пока не забредут в пустыню, а там дохнут, как мухи, гха-ха-ха!\""
    }
    // FILE: scripts/arena/compositions/direwolves_frenzied_arena_composition.nut
    {
        en = "Frenzied Direwolves"
        ru = "Бешеные лютоволки"
    }
    // FILE: scripts/arena/compositions/gladiators_arena_composition.nut
    {
        en = "\"Well, heh, the Gilder must have a sense of humor. You'll be facing trained gladiators. May your path be ever Gilded, but to be honest, I said that to the gladiators. And I've been saying it to them every day. Understand? You should prepare to the best of your abilities.\""
        ru = "\"Что же, кхм... чувство юмора Златоликого безгранично, ведь тебе предстоит встретиться с обученными гладиаторами. Пусть Златоликий озарит твой путь - именно так я и сказал гладиаторам, говоря начистоту. И я говорю им это каждый день. Понимаешь? Тебе стоит подготовиться и показать всё, на что ты способен.\""
    }
    // en = " of the Arena"
    // en = " of the Ring"
    // en = " of the Coliseum"
    // en = " of Bloodsport"
    // en = " of <getArena().getCityState().getName()>"
    // FILE: scripts/arena/compositions/hyenas_arena_composition.nut
    {
        en = "\"Hyenas. Heeheehee. Hyenas. Several of the giggling mutts, in fact. Good luck, and may the Gilder watch over you.\""
        ru = "\"Гиены. Ихи-хи-хи-хи. Гиены. Целая свора хихикающих шавок, если быть точным. Удачи, пусть Златоликий озарит своим взором твой путь.\""
    }
    // FILE: scripts/arena/compositions/hyenas_frenzied_arena_composition.nut
    {
        en = "Frenzied Hyenas"
        ru = "Бешеные гиены"
    }
    // FILE: scripts/arena/compositions/indebted_arena_composition.nut
    {
        en = "\"It appears the Viziers wishes to winnow his laborers. You've got a number of Indebted on the docket. They shouldn't give you much trouble - they do not let them off the shackles if they're any good, understand?\""
        ru = "\"Похоже, визири желают избавиться от лишних работников. В моём списке несколько непрощённых. Хлопот с ними быть не должно: тех, кто хоть чего-то стоит, с цепи не спускают, понимаешь?\""
    }
    // FILE: scripts/arena/compositions/indebted_northern_arena_composition.nut
    {
        en = "Northern Indebted"
        ru = "Северные непрощённые"
    }
    // FILE: scripts/arena/compositions/lindwurms_arena_composition.nut
    {
        en = "\"Your opponent is a... a... what is this? A worm? It's green. Never seen a worm that col- oh! A wyrm! No wait, 'wurm.' Wurm? A lindwurm! I gots'ta be honest with ya, I don't know what the hell this is, but I imagine our dear matchmakers won't be having you fightin' a worm of the regular sort. Or maybe they is. Maybe they'll just have ye eat it for our entertainment. Maybe they ain't matchmakers, but tastemakers! Herghgheeagghheeehoogh. Ha.\""
        ru = "\"Твой противник - это, э-э-э... как там его? Ящур? Зелёный такой. Никогда не видывал ящерицы такого цвета... Ящерица! Нет, подожди, ящер. Или же вурм. Точно, линдвурм! Честно говоря, понятия не имею, что это за тварь такая, но подозреваю, что наши обожаемые устроители боёв не выставят против тебя обычную ящерицу. А может и выставят... Они могут заставить тебя съесть её ради развлечения публики. Может, они устроители вовсе не боёв, а обедов! Ха-ха-гхм-кх-кха! Ха.\""
    }
    // FILE: scripts/arena/compositions/mercenaries_arena_composition.nut
    {
        en = "\"Crownlings like you have ventured down from the north. Up there, they call them 'sellswords.' Hagh! What sort of attempt at poetry is that? Don't they know not every man even uses a sword? They ain't the brightest up there. That's why I like it in the south. The sun is bright, and thus so are we.\""
        ru = "\"Алчущие крон, подобные тебе, пришли к нам с севера. Там их называют наёмными мечами. Ха! Что за жалкая поэзия! Они что, не знают, что далеко не каждый воин сражается мечом? Впрочем, они там, на севере, все туповаты. Вот почему я люблю мой родной юг. Здесь всегда светит солнце, здесь светло, а потому и умы наши светлы.\""
    }
    // FILE: scripts/arena/compositions/nachzehrers_low_arena_composition.nut
    {
        en = "\"The alchemists call them, well, I can't even pronounce it. My tongue simply cannot shape itself to the word for it requires specialized northern lexicography and I've no time to narrow northern verbiage in a fruitless matter of mundane minutiae. Do I look like a phonetician to you? Let's just call them 'gnashslashers.' They're ghoulish cretins, it's several of them, and I've seen them eat men alive, so you'd best hope the Gilder is watching - I don't think He'll have any light for you in the belly of one of those beasts!\""
        ru = "\"Алхимики называют их нашхшцш... нет, я этого выговорить не смогу. Мой язык не способен извернуться в северных судорогах, да и желания изучать их варварские словоблудия ради знания пары слов я никогда не испытывал. Я что, похож на учёного? Назовём их 'трупогрызы'. Омерзительные твари, и тебя ждёт целая стая - я видел, как они жрут людей заживо, так что тебе остаётся надеяться лишь на милость Златоликого, ведь в их брюхе его сияние тебя уже не озарит!\""
    }
    // FILE: scripts/arena/compositions/nomads_low_arena_composition.nut
    {
        en = "\"Your opponents will be a number of recently retired desert bandits. And by retired, I mean taken by manhunters, of course. No bandit willingly steps foot in here, haghaghagh!\""
        ru = "\"Твоими противниками будут пустынные разбойники, не так давно отошедшие от дел. И говоря 'отошедшие от дел', я, разумеется, имею в виду, что их схватили погонщики рабов. Ни один разбойник не окажется здесь по своей воле, ха-ха-ха!\""
    }
    // FILE: scripts/arena/compositions/serpents_arena_composition.nut
    {
        en = "\"What do you mean you don't understand? Huh, it's just a squiggly line? No. Look, this is its tail, and that's the head. It's a snake. You're fighting snakes. 'Serpents' the alchemists like to call them, but if I wanted to draw a serpent I'd just draw an alchemist haghaghagh!\""
        ru = "\"Ты не понимаешь, почему здесь нарисована волнистая линия? Смотри, вот хвост, а вот голова. Это же змея! Ты сразишься со змеями. 'Аспидами', как их называют алхимики. А это лишь набросок. Если б я хотел нарисовать ползучего гада, то нарисовал бы алхимика, гха-ха-ха-ха!\""
    }
    // FILE: scripts/arena/compositions/unholds_arena_composition.nut
    {
        en = "\"You're up against what the northern scum refer to as an 'unhold.' The Vizier pays a proper pile of coin to get them here, and the masses love the giant bastards. They do a good job smashing fighters and, on occasion, heaving a warrior clear into the crowds. It's quite wonderful. I think some of the unholds even learn to enjoy it the longer they stay here, like they learn what spurs the mob to cheers and jeer. The brutality is something else. Anyway, may the Gilder watch over you.\""
        ru = "\"Ты сразишься с теми, кого северное отребье зовёт 'троллями'. Визирь заплатил целую гору золота, чтобы доставить их сюда, а толпа полюбила этих огромных ублюдков. Они хорошо делают свою работу, давя воинов, а иногда даже швыряя их на трибуны прямо в зрителей. Чудесное зрелище. Мне кажется, некоторым троллям даже нравится здесь, ведь они стремятся сотворить нечто, от чего толпа взревёт в восторге. Это явно не просто жестокость. В любом случае, пусть Златоликий озарит твой путь.\""
    }
    // FILE: scripts/arena/compositions/webknechts_arena_composition.nut
    {
        en = "\"That is not a fig tree, it's a spider. The alchemists, bless their learned hearts, call them webknechts which is a silly northern name, in truth they're spiders. Unfortunately for you, there are several of them and a boot will not be sufficient this time around.\""
        ru = "\"Вон там вовсе не фиговое дерево, это паук. Алхимики, благослови Златоликий их учёные сердца, называют их сетеплётами - глупое северное прозвище. На самом деле это пауки. К твоему сожалению, их здесь несколько, и подошвы сапога в этот раз будет недостаточно.\""
    }
    // FILE: scripts/arena/twists/arena_twist.nut
    // en = "A"
    // FILE: scripts/arena/twists/beast_slayer_twist.nut
    // en = "Beast Slayer"
    {
        en = "As you approach the Arena..."
        ru = "По пути на арену..."
    }
    {
        // Text = "[img]gfx/ui/events/event_plus_02.png[/img]A shifty looking man in a cloak stops you on your way to the arena.%SPEECH_ON%Hey, you're the mercs fighting those monsters in the pits, ain't you? I've got an offer to make you.%SPEECH_OFF%Your hand reflexively fingering the pommel of your sword, you nod for him to continue.%SPEECH_ON%My mates and I had a deal with the arena master here to supply him with beasts for the games. Well, our last run went bad and not all of us made it back. The pit boss decided we weren't owed the dead men's pay.%SPEECH_OFF%He sneers, hocks and spits on the ground, and points to a discrete entrance in the side of the arena, which you understand leads to holding pens of some sort.%SPEECH_ON%I know how to capture them creatures you'll be fighting, and I know how to weaken 'em too. Gimme " + bribe + " crowns for me mates' dues, and I'll see to it that your monsters ain't quite so monstrous when you go to fight 'em, yeah?%SPEECH_OFF%";
        mode = "pattern"
        en = "[img]gfx/ui/events/event_plus_02.png[/img]A shifty looking man in a cloak stops you on your way to the arena.%SPEECH_ON%Hey, you're the mercs fighting those monsters in the pits, ain't you? I've got an offer to make you.%SPEECH_OFF%Your hand reflexively fingering the pommel of your sword, you nod for him to continue.%SPEECH_ON%My mates and I had a deal with the arena master here to supply him with beasts for the games. Well, our last run went bad and not all of us made it back. The pit boss decided we weren't owed the dead men's pay.%SPEECH_OFF%He sneers, hocks and spits on the ground, and points to a discrete entrance in the side of the arena, which you understand leads to holding pens of some sort.%SPEECH_ON%I know how to capture them creatures you'll be fighting, and I know how to weaken 'em too. Gimme <bribe:int> crowns for me mates' dues, and I'll see to it that your monsters ain't quite so monstrous when you go to fight 'em, yeah?%SPEECH_OFF%"
        ru = "[img]gfx/ui/events/event_plus_02.png[/img]По пути на арену вас останавливает подозрительный тип в плаще.%SPEECH_ON%Эй, это же вы наёмники, что дерутся в ямах с чудищами? Есть у меня к вам предложение.%SPEECH_OFF%Невольно поглаживая навершие меча, вы киваете, чтобы он продолжал.%SPEECH_ON%У нас с ребятами был уговор с распорядителем арены: мы ловим зверей для боёв, он платит. Последняя вылазка вышла паршивой, и вернулись не все. А этот хозяин ям решил, что долю мертвецов нам не должен.%SPEECH_OFF%Он кривится, харкает на землю и указывает на неприметный вход сбоку арены, ведущий, как вы понимаете, к загонам.%SPEECH_ON%Я знаю, как ловить тварей, с которыми вам драться, знаю и как их ослабить. Гони <bribe> крон за моих ребят, и я позабочусь, чтобы ваши чудища вышли к вам не такими уж чудищными, а?%SPEECH_OFF%"
    }
    {
        // Text = "Alright, you have a deal. " + bribe + " crowns."
        mode = "pattern"
        en = "Alright, you have a deal. <n:int> crowns."
        ru = "Ладно, договорились. Крон: <n>."
    }
    {
        en = "We don't need your help."
        ru = "Обойдёмся без твоей помощи."
    }
    {
        en = "[img]gfx/ui/events/event_155.png[/img]You agree and hand the man a pouch of crowns. He quickly hides it underneath his cloak and gives you a curt nod.%SPEECH_ON%Pleasure doing business with you. I'll be watching from the stands, hurt 'em extra for me, yeah?%SPEECH_OFF%He slinks off and you move to the holding area, wondering how this will pay off.\n\nAs you await your turn, you focus on the roars and cheers of the crowd above. The sounds are almost calming, settling you into the familiar soundscape of battle and bloodlust and distracting you from the comings and goings of the guards. You stay in that state for what felt like an instant but what must have been some time, for your reverie is broken as you're thrust out the gate into the blinding light of the arena..."
        ru = "[img]gfx/ui/events/event_155.png[/img]Вы соглашаетесь и вручаете незнакомцу кошель с кронами. Он быстро прячет его под плащ и коротко кивает.%SPEECH_ON%Приятно иметь с вами дело. Я буду смотреть с трибун, вы уж врежьте им за меня посильнее, а?%SPEECH_OFF%Он ускользает прочь, а вы идёте ждать своего выхода, гадая, окупится ли эта затея.\n\nПока не настал ваш черёд, вы прислушиваетесь к рёву и крикам толпы наверху. Эти звуки почти успокаивают, погружая вас в привычный гул битвы и кровожадности и отвлекая от снующей туда-сюда стражи. Кажется, проходит одно мгновение, хотя на деле, должно быть, куда больше: ваша задумчивость обрывается, когда вас выталкивают за ворота, в слепящий свет арены..."
    }
    {
        en = "{Let's give the crowd something to cheer for! | We shall turn the sand red with blood! | I want to hear the crowd chant our names! | We'll slaughter them like lambs!}"
        ru = "{Дадим толпе повод для ликования! | Мы окрасим песок в красный цвет! | Я хочу слышать, как толпа выкрикивает наши имена! | Мы перережем их, как ягнят!}"
    }
    {
        // List.push({ id = 10, icon = "ui/icons/asset_money.png", text = "You lose [color=" + Const.UI.Color.NegativeEventValue + "]" + bribe + "[/color] Crowns" });
        plural = "n"
        en = "You lose <n:int_tag> Crowns"
        n1 = "Вы теряете <n> крону"
        n2 = "Вы теряете <n> кроны"
        n5 = "Вы теряете <n> крон"
    }
    {
        en = "[img]gfx/ui/events/event_155.png[/img]You shake your head slowly.%SPEECH_ON%Settle your grudge yourself.%SPEECH_OFF%The man spits and stalks off.%SPEECH_ON%Pah, fine. You'll be wishing you took my offer when your throat gets ripped out, but I'll be enjoying my view from the stands.%SPEECH_OFF%You continue into the holding area and await your turn. In a dark corner you vaguely make out the shape of a mongrel picking at a meaty bone. You stop looking before you can make out what manner of creature it came from and focus on the fight ahead of you..."
        ru = "[img]gfx/ui/events/event_155.png[/img]Вы медленно качаете головой.%SPEECH_ON%Своди свои счёты сам.%SPEECH_OFF%Незнакомец сплёвывает и шагает прочь.%SPEECH_ON%Тьфу, ну и ладно. Ещё пожалеете, что отказались, когда вам перегрызут глотку, а я полюбуюсь на это с трибун.%SPEECH_OFF%Вы проходите внутрь и ждёте своего выхода. В тёмном углу смутно виднеется дворняга, обгладывающая мясистую кость. Вы отводите взгляд прежде, чем успеваете понять, какому существу эта кость принадлежала, и думаете о предстоящем бое..."
    }
    {
        en = "[img]gfx/ui/events/event_147.png[/img]You walk up to the arena master for your pay. He gives you a puzzled look.%SPEECH_ON%Those beasts are usually much more vicious, you know?%SPEECH_OFF%You shrug. He returns the gesture.%SPEECH_ON%I suppose yours was the Gilded path, not theirs. Here's your pay, come again.%SPEECH_OFF%"
        ru = "[img]gfx/ui/events/event_147.png[/img]Вы подходите к распорядителю арены за платой. Он озадаченно смотрит на вас.%SPEECH_ON%Обычно эти звери куда злее, знаешь ли.%SPEECH_OFF%Вы пожимаете плечами. Он отвечает тем же.%SPEECH_ON%Видимо, Златоликий озарил твой путь, а не их. Вот твоя плата, приходи ещё.%SPEECH_OFF%"
    }
    {
        en = "That went well."
        ru = "Всё прошло успешно."
    }
    {
        en = "[img]gfx/ui/events/event_147.png[/img]You walk up to the arena master for your pay. He hands you a pouch of crowns, but holds it back as you reach to take it.%SPEECH_ON%I know what you've been up to, Crownling. Don't let it happen again, for I don't intend to.%SPEECH_OFF%He lets go and you snatch the crowns away. As you leave, you hand the crowns to %randombrother% and realize that there's blood on your hand, and that the pouch you held is actually a familiar looking hood..."
        ru = "[img]gfx/ui/events/event_147.png[/img]Вы подходите к распорядителю арены за платой. Он протягивает кошель с кронами, но, когда вы тянетесь за ним, отводит руку.%SPEECH_ON%Я знаю, что ты затеял, алчущий крон. Больше так не делай, ведь и я не хочу повторять то, что сделал.%SPEECH_OFF%Он разжимает пальцы, и вы выхватываете кроны. Уже на выходе вы отдаёте их своему брату по имени %randombrother% и замечаете, что рука у вас в крови, а кошель, который вы держали, - это очень знакомый капюшон..."
    }
    {
        en = "Let's hope they have short memories here..."
        ru = "Будем надеяться, память у них тут короткая..."
    }
    // FILE: scripts/arena/twists/coward_afraid_of_gladiators_twist.nut
    // en = "Coward Afraid of Gladiators"
    {
        en = "Lost his nerve in the arena"
        ru = "Струсил на арене"
    }
    {
        // Text = "[img]gfx/ui/events/event_155.png[/img]%SPEECH_ON%I'm telling you, it's hopeless!%SPEECH_OFF%It seems that the upcoming match against professional gladiators has " + _event.m.Coward.getNameOnly() + " losing his nerve.%SPEECH_ON%The arena is THEIR territory. Naught but a few of us, strolling in? We're like lambs going to the slaughter!%SPEECH_OFF%You give the man a sharp smack upside the head and remind him that his opponents are men, nothing more. The %companyname% have slain plenty like them before, and will slay plenty more tomorrow as well. You can tell your words have little effect on his confidence, but at least you put a stop to his hysterics before they started to affect anyone else.";
        mode = "pattern"
        en = "[img]gfx/ui/events/event_155.png[/img]%SPEECH_ON%I'm telling you, it's hopeless!%SPEECH_OFF%It seems that the upcoming match against professional gladiators has <c:str> losing his nerve.%SPEECH_ON%The arena is THEIR territory. Naught but a few of us, strolling in? We're like lambs going to the slaughter!%SPEECH_OFF%You give the man a sharp smack upside the head and remind him that his opponents are men, nothing more. The %companyname% have slain plenty like them before, and will slay plenty more tomorrow as well. You can tell your words have little effect on his confidence, but at least you put a stop to his hysterics before they started to affect anyone else."
        ru = "[img]gfx/ui/events/event_155.png[/img]%SPEECH_ON%Говорю вам, всё пропало!%SPEECH_OFF%<c> явно трусит перед боем с настоящими гладиаторами.%SPEECH_ON%Арена - это ИХ земля. А нас всего горстка, и мы вот так просто туда войдём? Да мы же ягнята, идущие на бойню!%SPEECH_OFF%Вы отвешиваете ему крепкий подзатыльник и напоминаете, что его противники - всего лишь люди. Отряд '%companyname%' перебил уже немало таких и завтра перебьёт ещё больше. Видно, что ваши слова не слишком прибавили ему смелости, но хотя бы его причитания прекратились прежде, чем заразили остальных."
    }
    {
        en = "Keep it together, man."
        ru = "Возьми себя в руки."
    }
    {
        en = "See that you don't."
        ru = "Уж постарайся."
    }
    {
        // Text = "[img]gfx/ui/events/event_147.png[/img]After the match, you find " + _event.m.Coward.getNameOnly() + " sulking in a corner. Seeing you approach, he straightens up and tries to clear his throat.%SPEECH_ON%Ah, sorry about before, captain. Feel stupid now, but I couldn't get the thought out of my head, being hunted down alone in the ring by those pit fighters, it...%SPEECH_OFF%He trails off and seems to choke up a bit.%SPEECH_ON%Won't let it happen again, sir.%SPEECH_OFF%";
        mode = "pattern"
        en = "[img]gfx/ui/events/event_147.png[/img]After the match, you find <c:str> sulking in a corner. Seeing you approach, he straightens up and tries to clear his throat.%SPEECH_ON%Ah, sorry about before, captain. Feel stupid now, but I couldn't get the thought out of my head, being hunted down alone in the ring by those pit fighters, it...%SPEECH_OFF%He trails off and seems to choke up a bit.%SPEECH_ON%Won't let it happen again, sir.%SPEECH_OFF%"
        ru = "[img]gfx/ui/events/event_147.png[/img]После боя вы замечаете, что <c> хандрит в углу. Увидев вас, он выпрямляется и пытается откашляться.%SPEECH_ON%Кхм, простите за прежнее, капитан. Теперь самому стыдно, но я никак не мог выбросить из головы, как эти бойцы загоняют меня одного посреди арены, и...%SPEECH_OFF%Он умолкает, и к его горлу, похоже, подступает комок.%SPEECH_ON%Больше такого не повторится.%SPEECH_OFF%"
    }
    {
        en = "Glad to hear it."
        ru = "Рад это слышать."
    }
    {
        // Text = "[img]gfx/ui/events/event_147.png[/img]" + _event.m.Coward.getNameOnly() + " comes to find you after the match.%SPEECH_ON%Cap, did you see that! I was sure those pit fighters would be the end of me, right up until I was standing over their corpses! Look at me now, standing here just how they thought they'd be. Ha!%SPEECH_OFF%He leans in and adopts a more serious tone.%SPEECH_ON%In truth, that whole fight has got me rethinking some things, and, well. Not quite sure how to put it yet, but it feels better. Thanks, cap.%SPEECH_OFF%";
        mode = "pattern"
        en = "[img]gfx/ui/events/event_147.png[/img]<c:str> comes to find you after the match.%SPEECH_ON%Cap, did you see that! I was sure those pit fighters would be the end of me, right up until I was standing over their corpses! Look at me now, standing here just how they thought they'd be. Ha!%SPEECH_OFF%He leans in and adopts a more serious tone.%SPEECH_ON%In truth, that whole fight has got me rethinking some things, and, well. Not quite sure how to put it yet, but it feels better. Thanks, cap.%SPEECH_OFF%"
        ru = "[img]gfx/ui/events/event_147.png[/img]После боя <c> сам находит вас.%SPEECH_ON%Капитан, вы это видели! Я был уверен, что эти бойцы меня прикончат, а потом гляжу - стою над их трупами! И вот он я, стою здесь точь-в-точь так, как собирались стоять они. Ха!%SPEECH_OFF%Он наклоняется ближе и продолжает уже серьёзнее.%SPEECH_ON%По правде говоря, этот бой заставил меня кое о чём задуматься, и, ну... Пока не знаю, как это сказать, но мне стало легче. Спасибо, капитан.%SPEECH_OFF%"
    }
    {
        // List = [ { id = 10, icon = trait.getIcon(), text = _event.m.Coward.getName() + " is no longer a coward" } ];
        mode = "pattern"
        en = "<name:str> is no longer a coward"
        ru = "<name> больше не трус"
    }
    {
        en = "Just don't lose your nerve next time."
        ru = "Только в следующий раз не трусь."
    }
    {
        // Text = "[img]gfx/ui/events/event_147.png[/img]You check on the fighters after the match and find " + _event.m.Coward.getNameOnly() + " in a good mood.%SPEECH_ON%Didja see us, cap? We trounced 'em! Ha! And to think I was scared, those arena whelps are nothing, nothing I say!%SPEECH_OFF%You decide overconfidence is preferable to the alternative and leave the man to his jubilations.";
        mode = "pattern"
        en = "[img]gfx/ui/events/event_147.png[/img]You check on the fighters after the match and find <c:str> in a good mood.%SPEECH_ON%Didja see us, cap? We trounced 'em! Ha! And to think I was scared, those arena whelps are nothing, nothing I say!%SPEECH_OFF%You decide overconfidence is preferable to the alternative and leave the man to his jubilations."
        ru = "[img]gfx/ui/events/event_147.png[/img]После боя вы идёте проведать бойцов, и <c> встречает вас в отличном настроении.%SPEECH_ON%Видали нас, капитан? Мы их размазали! Ха! А я ещё боялся! Да эти щенки с арены - пустое место, пустое место, говорю вам!%SPEECH_OFF%Вы решаете, что самоуверенность всё же лучше трусости, и оставляете его праздновать."
    }
    {
        // List.push({ id = 16, icon = "ui/icons/bravery.png", text = _event.m.Coward.getName() + " gains [color=" + Const.UI.Color.PositiveEventValue + "]+" + resolveBoost + "[/color] Resolve" });
        mode = "pattern"
        en = "<name:str> gains <n:int_tag> Resolve"
        ru = "<name> получает <n> к решимости"
    }
    // FILE: scripts/arena/twists/wardogs_twist.nut
    {
        en = "[img]gfx/ui/events/event_47.png[/img]As you prepare to enter the arena, %randombrother% comes up to you.%SPEECH_ON%Uh, hey, cap? Maybe you should take a look at this.%SPEECH_OFF%You follow the man around a side passage to an animal pen. Specifically, the pen holding the beasts you're soon to fight, only it's inhabitants aren't vicious direwolves, but a collection of scared-looking dogs.\n\nWhile certainly dangerous in their own way, these mongrels hardly represent the same dangers as a wolfpack. The sad creatures cower at the mere passing of their captors, and some no longer even have the energy to growl.%SPEECH_ON%What kind of match are we supposed to have against a bunch of mutts?%SPEECH_OFF%%randombrother% despondently says. The man's got a point. You get paid either way, but the coliseum wants bloodsport, not just blood. No matter how ferocious the match organizers think they are, you won't win many fans just by putting down dogs."
        ru = "[img]gfx/ui/events/event_47.png[/img]Вы готовитесь выйти на арену, когда к вам подходит %randombrother%.%SPEECH_ON%Э-э, капитан? Вам бы на это взглянуть.%SPEECH_OFF%Он ведёт вас боковым проходом к загону для зверей. Тому самому, где держат тварей, с которыми вам предстоит сразиться, вот только сидят в нём не свирепые лютоволки, а кучка перепуганных собак.\n\nПо-своему они, конечно, опасны, но до волчьей стаи этим дворнягам далеко. Бедняги съёживаются, стоит надсмотрщику пройти мимо, а у некоторых уже нет сил даже рычать.%SPEECH_ON%И что это за бой будет против своры шавок?%SPEECH_OFF%Уныло спрашивает %randombrother%. И он прав. Вам заплатят в любом случае, но колизей жаждет зрелища, а не просто крови. Какими бы свирепыми ни считали этих зверей устроители, усыпляя собак, любовь толпы не заслужить."
    }
    {
        en = "Coin is coin. If they want to send dogs at us, so be it."
        ru = "Кроны есть кроны. Хотят натравить на нас собак - так тому и быть."
    }
    {
        en = "We'd only harm our reputation putting on such a sad spectacle. Call off the fight."
        ru = "Такое жалкое зрелище только навредит нашей славе. Отменяем бой."
    }
    {
        // Text = "I wonder what " + _event.m.Houndmaster.getNameOnly() + " the houndmaster would think of this?"
        mode = "pattern"
        en = "I wonder what <name:str> the houndmaster would think of this?"
        ru = "Интересно, что об этом скажет наш псарь, <name>?"
    }
    {
        en = "[img]gfx/ui/events/event_155.png[/img]You enter the arena with little enthusiasm, as if to match the beasts being poked and prodded out opposite you. The hounds are no more ferocious than they were in the pens, but with a particularly desperate whipping from their handler they reluctantly muster one final charge, snarling and whimpering, in your direction..."
        ru = "[img]gfx/ui/events/event_155.png[/img]Вы выходите на арену без особого пыла, под стать зверям, которых палками выгоняют вам навстречу. Псы ничуть не свирепее, чем были в загоне, но после особенно отчаянных ударов кнута они нехотя собираются с силами и, рыча и поскуливая, бросаются на вас в последний раз..."
    }
    {
        en = "To arms!"
        ru = "К оружию!"
    }
    {
        en = "[img]gfx/ui/events/event_147.png[/img]The fight was about as entertaining as you feared. You return to the arena master to collect your pay, but a man you don't recognize awaits.%SPEECH_ON%You played your role, crownling, and so here is your pay. You may leave now.%SPEECH_OFF%You take the pouch of coins and leave. Around town, disparaging rumors have started to circulate about a band of mercenaries, 'The Muttslayers', who played foil to one of the least exciting arena matches in remembrance. The reputation will fade in the time, but for now the %companyname% will have to endure a stain on its record."
        ru = "[img]gfx/ui/events/event_147.png[/img]Бой вышел именно таким увлекательным, как вы и опасались. Вы возвращаетесь к распорядителю арены за платой, но вас ждёт незнакомец.%SPEECH_ON%Ты сыграл свою роль, алчущий крон, вот твоя плата. Можешь идти.%SPEECH_OFF%Вы забираете кошель и уходите. По городу уже ползут издевательские слухи о шайке наёмников по прозвищу 'Живодёры', что отметились в одном из самых скучных боёв на людской памяти. Со временем это забудется, но пока отряду '%companyname%' придётся жить с пятном на репутации."
    }
    {
        en = "Damn."
        ru = "Проклятье."
    }
    {
        en = "The company lost renown"
        ru = "Известность отряда падает"
    }
    {
        en = "[img]gfx/ui/events/event_163.png[/img]Mercenaries are already looked down upon in the south. Cementing a reputation as a band only capable of killing dogs will just hurt the company in the long run. You tell the arena master you're out and turn your back on the ensuing litany of protests and curses.\n\nLater that day, word gets around to you about how poorly the show went, and how apparently the dogs just ran into a corner and cowered, awaiting death. Amidst the general disappointment in the show, you do also hear the occasional mention of the %companyname% and how they refused to be a part of such an insulting match. The arena master may not be happy with your decision, but the audience certainly holds you in higher regard now."
        ru = "[img]gfx/ui/events/event_163.png[/img]На юге наёмников и так презирают. Если за отрядом закрепится слава тех, кто способен убивать только собак, ничего хорошего это не принесёт. Вы говорите распорядителю арены, что отказываетесь, и поворачиваетесь спиной к потоку возражений и проклятий.\n\nПозже в тот же день до вас доходят вести о том, как плохо прошло представление: собаки просто забились в угол и дрожали, ожидая смерти. Среди всеобщего разочарования порой звучит и '%companyname%' - отряд, отказавшийся участвовать в таком позорище. Распорядитель, может, и недоволен, зато зрители теперь уважают вас куда больше."
    }
    {
        en = "It all works  out in the end."
        ru = "Всё хорошо, что хорошо кончается."
    }
    {
        en = "Backed out of an arena fight after agreeing to it"
        ru = "Отказался от уже обещанного боя на арене"
    }
    {
        en = "The company gained renown"
        ru = "Известность отряда растёт"
    }
    {
        en = "At least we got something out of this."
        ru = "Хоть что-то мы с этого получили."
    }
    {
        // Text = "[img]gfx/ui/events/event_47.png[/img]" + _event.m.Houndmaster.getNameOnly() + " the houndmaster walks up to the dogs, and, ignoring the panicked warning of the nearby handler, makes a subtle hand motion and sticks his arm into the pen. The dogs within immediately walk up and start sniffing and licking at the appendage, somehow intuiting the mercenary is a friend. He turns to the handler.%SPEECH_ON%They can be trained, but they'll never be show dogs, you know? Not the right kind of beast.%SPEECH_OFF%The handler's shoulders slump in resignation.%SPEECH_ON%Yes, I suppose you're right. Not the right kind.%SPEECH_OFF%He wanders off, dejected. " + _event.m.Houndmaster.getNameOnly() + " turns to you, a smile cracking his face as the mutts crowd around him.%SPEECH_ON%Think we can keep a few of 'em, sir?%SPEECH_OFF%You glance at a nearby attendant, who shrugs.%SPEECH_ON%Yeah, alright.%SPEECH_OFF%";
        mode = "pattern"
        en = "[img]gfx/ui/events/event_47.png[/img]<h:str> the houndmaster walks up to the dogs, and, ignoring the panicked warning of the nearby handler, makes a subtle hand motion and sticks his arm into the pen. The dogs within immediately walk up and start sniffing and licking at the appendage, somehow intuiting the mercenary is a friend. He turns to the handler.%SPEECH_ON%They can be trained, but they'll never be show dogs, you know? Not the right kind of beast.%SPEECH_OFF%The handler's shoulders slump in resignation.%SPEECH_ON%Yes, I suppose you're right. Not the right kind.%SPEECH_OFF%He wanders off, dejected. <h2:str> turns to you, a smile cracking his face as the mutts crowd around him.%SPEECH_ON%Think we can keep a few of 'em, sir?%SPEECH_OFF%You glance at a nearby attendant, who shrugs.%SPEECH_ON%Yeah, alright.%SPEECH_OFF%"
        ru = "[img]gfx/ui/events/event_47.png[/img]<h>, псарь, подходит к собакам и, не слушая испуганных предостережений надсмотрщика, делает едва заметный жест и суёт руку в загон. Псы тут же подходят и принимаются обнюхивать и лизать её, каким-то образом чуя в наёмнике друга. Он поворачивается к надсмотрщику.%SPEECH_ON%Их можно обучить, но для арены они никогда не сгодятся, понимаешь? Не та порода.%SPEECH_OFF%Плечи надсмотрщика опускаются.%SPEECH_ON%Да, пожалуй, ты прав. Не та порода.%SPEECH_OFF%Он уныло бредёт прочь. <h> поворачивается к вам, расплываясь в улыбке, пока дворняги толпятся вокруг.%SPEECH_ON%Может, оставим парочку, капитан?%SPEECH_OFF%Вы смотрите на стоящего рядом служителя, и тот пожимает плечами.%SPEECH_ON%Да ладно, берите.%SPEECH_OFF%"
    }
    {
        // List.push( { id = 10, icon = "ui/items/" + item.getIcon(), text = "You gain " + item.getName() } );
        mode = "pattern"
        en = "You gain <item:str>"
        ru = "Вы получаете <item:t>"
    }
    // FILE: scripts/events/events/bdp_assassin_vs_killer_on_the_run_event.nut
    {
        en = "During camp..."
        ru = "На привале..."
    }
    {
        en = "[img]gfx/ui/events/event_05.png[/img]{You decide to check on the men and find %assassin% and %killer_on_the_run% conversing at the fire. You decide you're not entirely comfortable with a professional assassin conspiring with an amateur one and listen in.%SPEECH_ON%I'll tell you what I'm sick of, is those farkers wearing a whole mine's worth of metal. What the hell are we supposed to do? Dagger work is all well and good but there needs to be a gap in the armor to puncture in the first place!%SPEECH_OFF%The killer grumbles, idly picking at his teeth with a knifepoint.%SPEECH_ON%Is the foe taller or shorter?%SPEECH_OFF%%killer_on_the_run% cocks his head at the assassin's question, clearly not following. %assassin% slowly brings two fingers to his neck, near the collarbone, and draws them down to his chest.%SPEECH_ON%If shorter, you bring your blade through here, entering the body just as the air that brings them life does. No matter the armor, it is always weak to directed blows at the neck. Whether you pierce the throat or the lung, all it takes is a strike brought depth by purpose.%SPEECH_OFF%He then lifts one arm and places his fingers at the base of the armpit.%SPEECH_ON%If taller, you will not be able to bring enough force to bear. Instead, aim here, where significant would just impede their ability to attack. Again, you must commit to the blow. Drive your weapon through, all the way to the heart or lungs. A nihilistic blade will only wound, not kill. Armor or no, it is intent that spells a man's end. This is why, in the guilds, it is taught that you should always spend twice the effort planning the strike as you do on executing it. To do any less is a disrespect to your target, and thus yourself. Do you understand?%SPEECH_OFF%%killer_on_the_run% doesn't say anything at first, his eyes wide and darting between %assassin%'s neck and armpit with excitement. He starts suddenly from his reverie, realizing he missed the question.%SPEECH_ON%Ah, yeah, right...hehehe. Makes sense. Hehehe...%SPEECH_OFF%}"
        ru = "[img]gfx/ui/events/event_05.png[/img]{Вы решаете проведать людей и видите у костра двоих за беседой: это %assassin% и %killer_on_the_run%. Рассудив, что сговор настоящего ассасина с убийцей-самоучкой вам не слишком по душе, вы прислушиваетесь.%SPEECH_ON%Знаешь, что меня бесит? Эти уроды, которые таскают на себе целый рудник железа. И что с ними прикажешь делать? Кинжал - штука хорошая, но сперва в броне должна найтись щель, чтобы было куда его воткнуть!%SPEECH_OFF%Убийца ворчит, лениво ковыряя в зубах кончиком ножа.%SPEECH_ON%Враг выше тебя или ниже?%SPEECH_OFF%%killer_on_the_run% склоняет голову набок, явно не понимая вопроса. %assassin% медленно подносит два пальца к своей шее, туда, где ключица, и ведёт ими вниз, к груди.%SPEECH_ON%Если ниже, веди клинок сюда, чтобы он вошёл в тело тем же путём, каким входит дарящий жизнь воздух. Какой бы ни была броня, она всегда слаба против точного удара в шею. Горло ты пронзишь или лёгкое - неважно, нужен лишь один удар, которому глубину придаёт намерение.%SPEECH_OFF%Затем он поднимает руку и касается пальцами подмышки.%SPEECH_ON%Если выше, тебе не хватит силы. Тогда целься сюда: даже простая рана помешает ему бить в ответ. И снова: бей без колебаний. Вгоняй клинок до конца, до самого сердца или лёгких. Равнодушный клинок ранит, но не убивает. В броне человек или нет, конец ему несёт именно намерение. Вот почему в гильдиях учат обдумывать удар вдвое дольше, чем его наносить. Поступать иначе - значит не уважать свою цель, а стало быть, и себя. Ты понял?%SPEECH_OFF%%killer_on_the_run% отвечает не сразу: распахнутые глаза восторженно бегают от шеи собеседника к его подмышке и обратно. Вдруг он вздрагивает, сообразив, что прослушал вопрос.%SPEECH_ON%А, да, точно... хе-хе-хе. Понятно. Хе-хе-хе...%SPEECH_OFF%}"
    }
    {
        en = "Best use those learnings on the enemy, %killer_on_the_run%."
        ru = "Лучше примени эти знания на врагах, %killer_on_the_run%."
    }
    {
        en = "Successfully imparted some wisdom to another killer"
        ru = "Поделился мудростью с другим убийцей"
    }
    {
        en = "Learned new ways to kill"
        ru = "Узнал новые способы убивать"
    }
    {
        // List.push({ id = 16, icon = "ui/icons/melee_skill.png", text = _event.m.KillerOnTheRun.getName() + " gains [color=" + Const.UI.Color.PositiveEventValue + "]+" + meleeSkillBoost + "[/color] Melee Skill" });
        mode = "pattern"
        en = "<name:str> gains <n:int_tag> Melee Skill"
        ru = "<name> получает <n> к навыку ближнего боя"
    }
    // en = "assassin"
    // FILE: scripts/events/events/special/arena_event.nut
    // en = "In <World.Arena.getCurrentArena().getName()>..."
    // en = "[img]gfx/ui/events/event_155.png[/img]Dozens of men mingle about the arena's entrance. Some stand stoically, not wishing to give any hint of their capabilities. Others, however, boast and brag with aplomb, either sincerely confident in their martial skills or hoping their bravado masks any holes in their game.\n\n"
    {
        mode = "pattern"
        en = "[img]gfx/ui/events/event_155.png[/img]Dozens of men mingle about the arena's entrance. Some stand stoically, not wishing to give any hint of their capabilities. Others, however, boast and brag with aplomb, either sincerely confident in their martial skills or hoping their bravado masks any holes in their game.\n\nA grizzled man, the master of the arena, holds up a scroll and taps it with a hook for a hand.\n\n%SPEECH_ON%You'll be facing the <who:str>. Either you leave the arena alive, or they do. See that it's you, aye? May your path be ever Gilded.%SPEECH_OFF%"
        ru = "[img]gfx/ui/events/event_155.png[/img]У входа на арену столпились десятки бойцов. Некоторые стоят молча, не желая давать другим хоть какого-то намёка относительно своих способностей. Однако другие с лихвой затмевают их немногословность, напропалую хвастаясь своими умениями, то ли будучи уверенными в своей силе, то ли надеясь скрыть страх за показной храбростью.\n\nСедой распорядитель арены поднимает свиток и постукивает по нему крюком, закреплённым на обрубке другой руки.\n\n%SPEECH_ON%Твой противник сегодня - <who:t>. С арены живым уйдёт кто-то один. Уж постарайся, чтобы это был ты, а? Пусть Златоликий вечно озаряет твой путь.%SPEECH_OFF%"
        skip_unmatched = true  // glued from three strings
    }
    // en = "A grizzled man, the master of the arena, holds up a scroll and taps it with a hook for a hand.\n\n"
    // en = "%SPEECH_ON%You'll be facing the <World.Arena.getCurrentComposition().getDisplayName()>. Either you leave the arena alive, or they do. See that it's you, aye? May your path be ever Gilded.%SPEECH_OFF%"
    // en = "[img]gfx/ui/events/event_147.png[/img]{The arena master talks as if he doesn't even remember your face, then again he probably doesn't.%SPEECH_ON%Here's your pay, please come again.%SPEECH_OFF% | Without even raising his head from a rag of papyrus, the arena master throws you a purse of coin.%SPEECH_ON%I heard the crowds, and so here are your crowns. May you come visit the pits again.%SPEECH_OFF% | The arena master is waiting for you.%SPEECH_ON%That was a mighty fine show, Crownling. Would not mind it in the slightest if you come back again.%SPEECH_OFF%}"
    {
        en = "[img]gfx/ui/events/event_147.png[/img]{The arena master talks as if he doesn't even remember your face, then again he probably doesn't.%SPEECH_ON%Here's your pay, please come again.%SPEECH_OFF% | Without even raising his head from a rag of papyrus, the arena master throws you a purse of coin.%SPEECH_ON%I heard the crowds, and so here are your crowns. May you come visit the pits again.%SPEECH_OFF% | The arena master is waiting for you.%SPEECH_ON%That was a mighty fine show, Crownling. Would not mind it in the slightest if you come back again.%SPEECH_OFF%}There are still other matches you could participate in today, if you so choose."
        ru = "[img]gfx/ui/events/event_147.png[/img]{Распорядитель арены обращается к вам так, будто не помнит вашего лица - впрочем, скорее всего, и правда не помнит.%SPEECH_ON%Вот твоя плата. Прошу, приходи снова.%SPEECH_OFF% | Даже не подняв взгляд от папирусного свитка, распорядитель арены бросает вам кошель, полный крон.%SPEECH_ON%Я слышал ликование зрителей, а вот и твои кроны. Надеюсь, ты посетишь нашу арену ещё раз.%SPEECH_OFF% | Распорядитель арены ждёт вас.%SPEECH_ON%Отличное представление, алчущий крон. Нисколько не возражаю, если ты вернёшься сюда снова.%SPEECH_OFF%}Сегодня можно провести и другие бои, если пожелаете."
        skip_unmatched = true  // glued from two strings
    }
    {
        en = "[img]gfx/ui/events/event_147.png[/img]{The arena master talks as if he doesn't even remember your face, then again he probably doesn't.%SPEECH_ON%Here's your pay, please come again.%SPEECH_OFF% | Without even raising his head from a rag of papyrus, the arena master throws you a purse of coin.%SPEECH_ON%I heard the crowds, and so here are your crowns. May you come visit the pits again.%SPEECH_OFF% | The arena master is waiting for you.%SPEECH_ON%That was a mighty fine show, Crownling. Would not mind it in the slightest if you come back again.%SPEECH_OFF%}The arena will be closed for the day, but you could return as early as tomorrow."
        ru = "[img]gfx/ui/events/event_147.png[/img]{Распорядитель арены обращается к вам так, будто не помнит вашего лица - впрочем, скорее всего, и правда не помнит.%SPEECH_ON%Вот твоя плата. Прошу, приходи снова.%SPEECH_OFF% | Даже не подняв взгляд от папирусного свитка, распорядитель арены бросает вам кошель, полный крон.%SPEECH_ON%Я слышал ликование зрителей, а вот и твои кроны. Надеюсь, ты посетишь нашу арену ещё раз.%SPEECH_OFF% | Распорядитель арены ждёт вас.%SPEECH_ON%Отличное представление, алчущий крон. Нисколько не возражаю, если ты вернёшься сюда снова.%SPEECH_OFF%}Арена закрыта на сегодня, но вы можете вернуться завтра."
        skip_unmatched = true  // glued from two strings
    }
    {
        en = "{Victory! | Are you not entertained?! | Killed it. | A bloody spectacle.}"
        ru = "{Победа! | Вы довольны теперь?! Вы ведь за этим сюда пришли?! | Как муху прихлопнуть. | Воистину кровавое представление.}"
    }
    // en = "There are still other matches you could participate in today, if you so choose."
    // en = "The arena will be closed for the day, but you could return as early as tomorrow."
    {
        en = "[img]gfx/ui/events/event_147.png[/img]{The %companyname%'s men have been defeated, either dead or, perhaps worse, badly mangled. At least the crowds are happy. In the pits, any showing, even that which ends in demise, is a good showing.}"
        ru = "[img]gfx/ui/events/event_147.png[/img]{Воины отряда '%companyname%' побеждены, мертвы или, что ещё хуже, искалечены. Как бы там ни было, толпа счастлива. В ямах любое представление, особенно закончившееся гибелью - это хорошее представление.}"
    }
    {
        en = "Damnit!"
        ru = "Проклятье!"
    }
    {
        // list.push({ id = 10, icon = "ui/icons/asset_money.png", text = "You gain [color=" + Const.UI.Color.PositiveEventValue + "]" + rewards.BasePay + "[/color] Crowns" });
        plural = "n"
        en = "You gain <n:int_tag> Crowns"
        n1 = "Вы получаете <n> крону"
        n2 = "Вы получаете <n> кроны"
        n5 = "Вы получаете <n> крон"
    }
    {
        // list.push({ id = 10, icon = "ui/icons/asset_money.png", text = "You gain [color=" + Const.UI.Color.PositiveEventValue + "]" + rewards.PartialForceBonus + "[/color] Crowns for fielding a partial force" });
        plural = "n"
        en = "You gain <n:int_tag> Crowns for fielding a partial force"
        n1 = "Вы получаете <n> крону за бой неполным составом"
        n2 = "Вы получаете <n> кроны за бой неполным составом"
        n5 = "Вы получаете <n> крон за бой неполным составом"
    }
    {
        // list.push({ id = 10, icon = "ui/icons/asset_money.png", text = "You gain [color=" + Const.UI.Color.PositiveEventValue + "]" + rewards.CasualtyBonus + "[/color] Crowns for your casualties" });
        plural = "n"
        en = "You gain <n:int_tag> Crowns for your casualties"
        n1 = "Вы получаете <n> крону за павших братьев"
        n2 = "Вы получаете <n> кроны за павших братьев"
        n5 = "Вы получаете <n> крон за павших братьев"
    }
    {
        // promotions.push({ id = 10, icon = skill.getIcon(), text = bro.getName() + " is now " + Const.Strings.getArticle(skill.getName()) + skill.getName() });
        mode = "pattern"
        en = "<bro:str> is now <trait:str>"
        ru = "<bro> теперь <trait:t>"
    }
    // FILE: scripts/skills/backgrounds/blade_dancer_background.nut
    {
        en = "A blade dancer is a lithe, deadly expert in melee combat, though he's more used to duels than battlefields."
        ru = "Танцующий с клинком - гибкий и смертоносный мастер ближнего боя, хотя поединки ему привычнее полей сражений."
    }
    {
        en = "%name% the blade dancer departed the %companyname% not long after you retired, seeking greater challenges elsewhere. Last you heard, he was making a name for himself up north fighting barbarians. Peasants in the clanlands have dubbed him 'the sword saint', and apparently the savages have a number of less-flattering names for him."
        ru = "%name%, танцующий с клинком, покинул отряд '%companyname%' вскоре после вашего ухода в отставку, отправившись искать достойных испытаний. По последним слухам, он прославился на севере, сражаясь с варварами. Крестьяне тех краёв прозвали его 'святым меча', а у дикарей для него, похоже, есть несколько куда менее лестных прозвищ."
    }
    {
        en = "%name% the blade dancer departed the %companyname% not long after you retired, seeking greater challenges elsewhere. Unfortunately, his journey met with an abrupt end when a patrol of conscripts, mistaking him for a criminal, rushed him. He only killed one before a spear pierced him through the heart."
        ru = "%name%, танцующий с клинком, покинул отряд '%companyname%' вскоре после вашего ухода в отставку, отправившись искать достойных испытаний. К несчастью, путь его оборвался внезапно: дозор новобранцев принял его за преступника и набросился всем скопом. Он успел убить лишь одного, прежде чем копьё пронзило ему сердце."
    }
    {
        en = "the Blade Dancer"
        ru = "Танцующий с клинком"
    }
    {
        en = "the Desert Devil"
        ru = "Пустынный дьявол"
    }
    {
        en = "the Lithe"
        ru = "Гибкий"
    }
    {
        en = "the Sandstorm"
        ru = "Песчаная буря"
    }
    {
        en = "the Dervish"
        ru = "Дервиш"
    }
    {
        en = "{%name% cuts through men like a fish cuts through water. | %name% moves with an ethereal grace, gliding effortlessly through city squares and battlefields alike. | %name% carries himself with a relaxed confidence seen only in fighters with no experience, and in those with a lifetime of it. His age suggests he's the former, but his eyes tell a different story. | Though reticent and refined, %name% has an unnerving air about him, as though simply standing near him will shorten your lifespan. | %name% has a piercing gaze that seems to miss nothing, effortlessly finding flaws in an opponent's stance and pathways through impenetrable crowds.} {For years he lived contentedly with a group of nomads out in the sands. Something terrible happened, however, and one day the blade dancer slaughtered the tribe to the last, traveling to the nearest city-state with a group of terrified merchants who happened upon the carnage. He refuses to elaborate on the incident no matter how hard he is pressed. | The blade dancer once led a decadent life in %randomcitystate%, until he was found having 'improper relations' with {a vizier's concubine | a court official | a high priest}. Normally such transgressions would see him clapped in irons and sold into servitude, but it seems there's a shortage of guards willing to apprehend the sword wielding criminal. | When the blade dancer slew his mentor in a disagreement over a woman, the chieftain of the nomads he lived with banished him from the tribe. He has wandered from place to place ever since, leaving bodies and stories of peerless swordsmanship in his wake. | The blade dancer is a wanted man in %randomcitystate% for his association with nomad raiders, but no guard dares approach him after he slew the first dozen men that attempted an arrest. | He's something of a local legend in %randomcitystate%, having single-handedly defeated an ifrit with only his sword and quick wits. Rumors abound that the sand demon was the spirit of his dead mentor, come to take revenge on a traitorous pupil, but none dare make the such an accusation within earshot.} {Unable to find worthy opponents, the man has become rather bored, and wishes to join a mercenary company for glory. | He now seeks the company of sellswords, driven to fulfill some quest of which only he knows the details. | Having grown bored of street fights and run-ins with hapless conscripts, he now seeks to ply his skills farther afield. | The man casually slices the hand off a pickpocket reaching for your purse and, ignoring the screams, asks if you're mercenaries and have room for another hire.}"
        ru = "{%name% рассекает людей, как рыба рассекает воду. | %name% движется с неземным изяществом, легко скользя что по городским площадям, что по полям сражений. | %name% держится с той спокойной уверенностью, какая бывает лишь у бойцов без всякого опыта да у тех, кто сражался всю жизнь. Судя по возрасту, он из первых, но глаза говорят об обратном. | %name% немногословен и утончён, но рядом с ним не по себе: кажется, будто просто стоять возле него - значит укорачивать себе жизнь. | %name% смотрит пронзительно и, похоже, не упускает ничего, без труда находя изъяны в стойке противника и проходы в непролазной толпе.} {Долгие годы он мирно жил среди пустынных кочевников. Но случилось нечто ужасное, и однажды танцующий с клинком вырезал всё племя до последнего человека, а затем добрался до ближайшего города с перепуганными торговцами, набредшими на место резни. Как его ни расспрашивай, о том дне он молчит. | Когда-то танцующий с клинком жил в роскоши в городе %randomcitystate%, пока его не застали в 'неподобающей связи' с {наложницей визиря | придворным | верховным жрецом}. Обычно за такое заковывают в цепи и продают в рабство, но стражников, готовых задержать преступника с мечом, отчего-то не нашлось. | Когда танцующий с клинком убил своего наставника в ссоре из-за женщины, вождь кочевников изгнал его из племени. С тех пор он бродит с места на место, оставляя за собой трупы и рассказы о непревзойдённом владении мечом. | В городе %randomcitystate% танцующего с клинком разыскивают за связь с кочевниками-налётчиками, но с тех пор, как он зарубил первую дюжину пришедших за ним, ни один стражник не смеет к нему подойти. | В городе %randomcitystate% он что-то вроде местной легенды: в одиночку одолел ифрита, имея при себе лишь меч да смекалку. Поговаривают, что песчаный демон был духом его мёртвого наставника, пришедшим отомстить вероломному ученику, но при нём такого никто не скажет.} {Не находя достойных противников, он заскучал и теперь хочет вступить в наёмный отряд ради славы. | Теперь он ищет общества наёмников, движимый некой целью, подробности которой известны лишь ему одному. | Устав от уличных драк и стычек с беспомощными новобранцами, он хочет применить своё мастерство в дальних краях. | Он небрежно отсекает руку карманнику, потянувшемуся к вашему кошелю, и, не обращая внимания на вопли, спрашивает, не наёмники ли вы и не найдётся ли у вас места ещё для одного.}"
    }
    // FILE: scripts/skills/backgrounds/crownling_background.nut
    {
        en = "Crownlings charge a premium for their services, but any who live long in the profession can back it up with skill."
        ru = "Алчущие крон дорого берут за свои услуги, но те, кто долго прожил в этом ремесле, умеют подкрепить цену мастерством."
    }
    {
        en = "%name% the crownling eventually left the %companyname% and started his own mercenary company. Last you heard, they're so highly regarded that the viziers keep them on retainer just to ensure no northern lord gains control of their services."
        ru = "%name%, алчущий крон, со временем покинул отряд '%companyname%' и основал собственный. По последним слухам, его люди в такой цене, что визири платят им постоянно, лишь бы их услугами не завладел какой-нибудь северный лорд."
    }
    {
        en = "%name% the crownling left the %companyname% and started his own competing company. The venture was cut short when a vizier decided the man had a poor attitude and ordered them slain on the spot. He made it palace gates before a conscript ran him through."
        ru = "%name%, алчущий крон, покинул отряд '%companyname%' и собрал собственный, вам в пику. Затея быстро закончилась: визирю не понравился его тон, и он велел перебить всех на месте. До ворот дворца он добежал, но там его и проткнул новобранец."
    }
    {
        en = "{Uncommon in the south, %name% is a Crownling, a sword for hire. | Though not as common than their northern counterparts, the Crownlings of the south are no less eager for combat if the coin is right. %name% is one such mercenary. | %name% was once a dockworker, until one day he got into a fight with a Crownling and killed the man. The mercenary's captain hired him on the spot, and he's risen through death ever since. | Always drawing the wrong kind of attention to himself, %name% joined a passing Crownling band to avoid being branded indebted. | %name% is a consummate Crownling, a cutthroat killer ready to ply his trade for coin. | Crownlings are often looked down upon in the south, viewed as just another kind of slave, shackled by the pursuit of gold. %name%'s own trail of blood and coin as a mercenary suggests he doesn't particularly care. | A former gladiator, %name% turned to mercenary work when he realized his career in the arena would be short. His long stint as a Crownling has proven much more successful and no less bloody. | Though often shunned in the south, Crownlings like %name% never go long without work.} {An expert with weapons both exotic and common, his skills have been tested by battle over and over again. | The man boasts he once negotiated a contract over breakfast, slaughtered per its terms before lunch, and used his pay to buy dinner. | Absentmindedly tending this piece of gear and that, he carries himself with the practiced efficiency of a seasoned warrior. | Though he claims to have an affinity for firearms and other exotic weapons, he's clearly no stranger to the shieldwall, either. | With practiced ease, the man recites how many men he's killed in the past month. He says he doesn't keep track of beasts. | From guarding caravans to manhunts to fighting professional soldiers, the man has seen it all.} {A loner at heart, %name% mostly keeps to himself but will occasionally share a tale from this campaign or that. | %name% keeps his own company in camp, having seen too many in his trade die already to grow attached. | %name% has seen bloody carnage and wanton destruction that would scar most men, but to him are just another day on the job. | While the prospect of combat brings out despair in some, it seems to be the only thing that elicits cheer from %name%. | Some passersby whisper that %name% is ensorcelled by an ifrit, and now carries their bloodlust in his heart. A raised eyebrow sends them scuttling off in fear.} {Murmuring some aphorism about the Gilder's gleam, he claps his hands together and inquires about pay. | He gives an easy smile with no emotion behind it, and sits down to discuss contract terms. | With the slightest of nods, he agrees to sign off if the pay is acceptable. | Though he claims he follows the Gilder's will, you know he'll tread any trail as long as it's paved with gold. | With a quick flourish of his weapon and a quicker prayer, he says he'll offer you a fair rate if you wish to hire him on.}"
        ru = "{%name% - алчущий крон, наёмный меч, каких на юге встретишь нечасто. | Алчущих крон на юге меньше, чем наёмников на севере, но в бой за хорошую плату они рвутся ничуть не меньше. %name% - один из них. | %name% был грузчиком в порту, пока однажды не подрался с алчущим крон и не убил его. Капитан наёмника нанял его прямо на месте, и с тех пор он поднимается всё выше по чужим трупам. | %name% вечно привлекал к себе ненужное внимание и примкнул к проходившему мимо отряду алчущих крон, чтобы не попасть в непрощённые. | %name% - настоящий алчущий крон, головорез, готовый торговать своим ремеслом за звонкую монету. | На юге на алчущих крон часто смотрят свысока, считая их такими же рабами, только закованными в погоню за золотом. Судя по кровавому и звонкому следу, который тянет за собой %name%, его это не слишком волнует. | Бывший гладиатор, %name% подался в наёмники, когда понял, что на арене долго не живут. Ремесло алчущего крон оказалось куда прибыльнее и ничуть не менее кровавым. | Алчущих крон на юге сторонятся, но %name% и ему подобные никогда не сидят без работы подолгу.} {Он мастерски владеет оружием, и привычным, и диковинным, и его умения не раз проверены в бою. | Он хвастается, что однажды сторговался о цене за завтраком, до обеда перерезал всех, кого следовало, а на полученную плату поужинал. | Рассеянно подправляя то одно, то другое в своём снаряжении, он держится с отточенной сноровкой бывалого воина. | Хоть он и уверяет, что питает слабость к огнестрельному и прочему диковинному оружию, в стене щитов он тоже явно не новичок. | Он привычно и без запинки перечисляет, сколько человек убил за последний месяц. Зверей, по его словам, он не считает. | Охрана караванов, облавы на людей, битвы с настоящими солдатами - он повидал всё.} {Одиночка по натуре, %name% обычно держится особняком, но порой делится рассказом о том или ином походе. | %name% в лагере держится сам по себе: слишком многие его товарищи по ремеслу уже погибли, чтобы к кому-то привязываться. | %name% видел кровавую резню и бессмысленные разрушения, от которых большинство людей не оправилось бы, но для него это просто ещё один рабочий день. | Одних предстоящий бой повергает в отчаяние, а %name%, похоже, только ему и радуется. | Прохожие шепчутся, что ифрит околдовал его и %name% теперь носит в сердце его жажду крови. Стоит ему приподнять бровь, как они в страхе разбегаются.} {Пробормотав что-то о сиянии Златоликого, он хлопает в ладоши и спрашивает о плате. | Он легко улыбается, не вкладывая в улыбку ничего, и садится обсуждать условия. | Едва заметно кивнув, он соглашается вступить в отряд, если плата его устроит. | Хоть он и говорит, что следует воле Златоликого, вы знаете: он пойдёт любой дорогой, лишь бы она была вымощена золотом. | Быстро взмахнув оружием и ещё быстрее помолившись, он обещает не заламывать цену, если вы хотите его нанять.}"
    }
    // FILE: scripts/skills/backgrounds/indemnifier_background.nut
    {
        en = "Indemnifiers are proud, highly disciplined men, all too familiar with the rigors of combat and physical labor."
        ru = "Искупившие горды и приучены к порядку, а тяготы боя и тяжёлого труда им знакомы даже слишком хорошо."
    }
    {
        en = "%name% the indemnifier eventually left the company, claiming the Gilder's will obligated his presence elsewhere. Last you heard, the knightly slave had returned to the south and remains there to this day, serving as a general for one of the city-state armies. Supposedly his authority on martial matters rivals that of the viziers, and on religious matters, that of the high priests."
        ru = "%name%, искупивший, со временем покинул отряд, заявив, что воля Златоликого зовёт его в другое место. По последним слухам, этот раб-рыцарь вернулся на юг и поныне командует войском одного из вольных городов. Говорят, в делах войны к нему прислушиваются не меньше, чем к визирям, а в делах веры - не меньше, чем к верховным жрецам."
    }
    {
        en = "%name% the indemnifier eventually left the company, claiming the Gilder's will obligated his presence elsewhere. Not long after, he ran afoul a group of manhunters who mistook him for an escaped slave. He willingly gave himself up, believing the courts of the south would clear up the misunderstanding, but he was sent to labor camp with other indebted without ever setting foot in the city. Last you heard, he was lynched by his fellow slaves when he tried to dissuade them from uprising."
        ru = "%name%, искупивший, со временем покинул отряд, заявив, что воля Златоликого зовёт его в другое место. Вскоре он наткнулся на погонщиков рабов, принявших его за беглого раба. Он сдался добровольно, веря, что южный суд во всём разберётся, но его отправили на каторгу к прочим непрощённым, даже не заведя в город. Последнее, что вы слышали: его растерзали другие рабы, когда он попытался отговорить их от восстания."
    }
    {
        en = "{As with many indemnifiers, %name% was taken at a young age and raised in a barracks with similarly brawny captives. | %name% is an indemnifier, a slave that has repaid their debt to the Gilder and is granted special privileges and combat training in return. | Once an indebted forced to fight in a gladiatorial pit, a wealthy patron saw %name%'s skill and had the man sent to the indemnifier barracks. | Indemnifiers are slave-knights used as bodyguards, soldiers, and civil servants. %name% is one such man. | For years, %name% toiled in the fields as an indebted. Then a passing vizier took notice of him, and for years more he trained in the barracks as an indemnifier. | %name%'s scarred body cuts an imposing figure, standing taller and wider than most men you've met. Such is the stock of prisoners that are molded into indemnifiers.} {While the man was paid wages and enjoyed a freedom out of reach for slaves and citizens alike, it was pride and esprit de corps that kept him content in his duties. | The man is wholly unlike the typical slaves of the south, bearing the discipline of a drill sergeant, the faith of a priest, and the composure of a statue. | As with most indemnifiers, the man holds no grudges about his imprisonment, instead embracing his role as an executor of the Gilder's will. | He holds a book of scriptures in one hand and a weapon in the other. Both are heavily worn from use. | Clad in heavy armor and shielded by his faith in the Gilder, you've seen fortresses less sturdy than the man before you. | At first embittered by his cruel fate, eventually the man embraced his new role and pursued his duties with an almost unnerving devotion.} {After years of service, some unknown circumstance forced %name% to leave his cohort. He refuses to elaborate on the matter. | As part of his duties, %name% served as a fire fighter. When a city district was set ablaze in the hedonistic carousal of a careless vizier, his entire cohort resigned in disgust. None dared stop them. | While policing the streets, he cut off the hand of a thief who stole from a petitioner. The thief turned out to be the son of a vizier, and the scandal saw %name% quietly expelled from his cohort's ranks. He doesn't seem to mind, affirmed in the justice of his actions. | One day, his patron was caught in a scandal and made indebted. While most of the estate was confiscated, the retainers were turned loose, and %name% found himself with none to command his loyalty. | He and the others in his cohort were sent to fight a hopeless battle, and %name% was the only survivor. Abandoned by the officer he fought under, the man wandered the deserts for a time before ending up here. He's surprisingly circumspect about the situation. | %name%'s cohort found their patron guilty of heresy and summarily executed him. His successor decided it prudent to simply discharge them without further punishment.} {With no where else to go, he now finds himself in the company of Crownlings and scapegraces. Perhaps this, too, is part of the Gilded path? | While it's unusual to find an indemnifier open to sellswording, any band of fighters would benefit from his skill. | Ready for a career change, the indemnifier now seeks the company of mercenaries, though you suspect he's more interested in testing his loyalty to the Gilder than finding a new regent on the face of a coin. | The indemnifier approaches you with slow, deliberate movements and introduces himself in a steady voice. This act is enough to send the other men nearby fleeing in panic. Hmm. | Seeking new avenues for battles that shall bring glory to his god's name, the indemnifier now finds himself in the company of mercenaries. | Eager to get back to work, the man introduces himself and enthusiastically shakes your hand. Ow.}"
        ru = "{Как и многих искупивших, его забрали ещё ребёнком, и %name% вырос в казармах среди таких же крепких пленников. | %name% - искупивший, раб, что выплатил свой долг Златоликому и получил за это особые права и боевую выучку. | %name% был непрощённым и сражался в гладиаторских ямах, пока богатый покровитель не разглядел его талант и не отправил в казармы искупивших. | Искупившие - это рабы-рыцари, что служат телохранителями, солдатами и чиновниками. %name% - один из них. | Долгие годы %name% гнул спину в полях, будучи непрощённым. Потом его заметил проезжавший мимо визирь, и ещё многие годы он учился в казармах искупивших. | %name% покрыт шрамами и внушает трепет: он выше и шире большинства людей, которых вы встречали. Именно из таких пленников и куют искупивших.} {Ему платили жалованье, и он пользовался свободой, недоступной ни рабам, ни горожанам, но верность долгу в нём держалась на гордости и духе товарищества. | Он совсем не похож на обычных рабов юга: выправка как у десятника, вера как у жреца, а невозмутимость как у статуи. | Как и большинство искупивших, он не держит зла за свою неволю и с радостью исполняет волю Златоликого. | В одной руке у него книга священных писаний, в другой - оружие. И то и другое изрядно истёрто. | Закованный в тяжёлую броню и хранимый верой в Златоликого, он кажется крепче иных крепостей, что вам доводилось видеть. | Поначалу озлобленный жестокой судьбой, он со временем принял новую роль и исполнял свой долг с рвением, от которого становилось не по себе.} {После многих лет службы %name% по какой-то причине был вынужден оставить свою когорту. Говорить об этом он отказывается. | Среди прочего %name% тушил пожары. Когда беспечный визирь в разгар попойки спалил целый квартал, вся когорта с отвращением оставила службу. Никто не посмел их остановить. | Следя за порядком на улицах, он отрубил руку вору, обокравшему просителя. Вор оказался сыном визиря, поднялся шум, и %name% был без огласки изгнан из когорты. Его это, похоже, не тревожит: он уверен, что поступил справедливо. | Однажды его покровитель попал в опалу и сам стал непрощённым. Имущество отобрали, слуг отпустили на все четыре стороны, и %name% остался без того, кому мог бы служить. | Его когорту отправили в безнадёжный бой, и %name% уцелел один. Брошенный своим командиром, он какое-то время скитался по пустыне, пока не оказался здесь. Говорит он об этом на удивление сдержанно. | Когорта, где служил %name%, уличила своего покровителя в ереси и казнила его на месте. Преемник рассудил, что благоразумнее просто отпустить их без дальнейшего наказания.} {Идти ему больше некуда, и теперь он среди алчущих крон и прочих пропащих. Быть может, и это часть озарённого пути? | Искупивший, готовый стать наёмником, - редкость, но его мастерство пригодится любому отряду. | Готовый сменить ремесло, искупивший ищет общества наёмников, хотя вы подозреваете, что ему скорее хочется испытать свою верность Златоликому, чем найти нового повелителя, отчеканенного на монете. | Искупивший приближается к вам медленно и размеренно и представляется ровным голосом. Этого хватает, чтобы все вокруг в ужасе разбежались. Хм. | В поисках новых битв, что прославят имя его бога, искупивший очутился среди наёмников. | Ему не терпится снова взяться за дело: он представляется и с жаром жмёт вам руку. Ай.}"
    }
    // FILE: scripts/skills/backgrounds/priest_background.nut
    {
        en = "Priest"
        ru = "Жрец"
    }
    {
        en = "Priests are resolute in their faith, but unused to the rigors of combat."
        ru = "Жрецы тверды в вере, но непривычны к тяготам боя."
    }
    {
        en = "%name% the priest eventually left the company and returned to the south. His escapades as a Crownling caused no small amount of controversy, but ultimately the man proved his faith none the lesser for his time sellswording and he is now looked to as an authority in matters of spiritual balance."
        ru = "%name%, жрец, со временем покинул отряд и вернулся на юг. Его похождения среди алчущих крон наделали немало шума, но в конце концов он доказал, что годы наёмничества ничуть не пошатнули его веру, и теперь к его слову прислушиваются во всём, что касается равновесия духа."
    }
    {
        en = "%name% the priest eventually succumbed to the vices of the secular world and turned his back on the Gilder's path. Last you heard, he fell in with a bizarre death cult seeking to spread its faith to the south."
        ru = "%name%, жрец, в конце концов поддался мирским порокам и свернул с пути Златоликого. По последним слухам, он связался с каким-то странным культом смерти, желающим принести свою веру на юг."
    }
    {
        en = "the Faithful"
        ru = "Праведный"
    }
    {
        en = "the Priest"
        ru = "Жрец"
    }
    {
        en = "the Scholar"
        ru = "Школяр"
    }
    {
        en = "the Astronomer"
        ru = "Звездочёт"
    }
    {
        en = "the Wise"
        ru = "Мудрый"
    }
    {
        en = "the Quiet"
        ru = "Молчун"
    }
    {
        en = "{As a boy, %name% gazed with wonderment at the stars of the night sky. Perhaps it is little wonder, then, that he devoted himself to the Gilder's glory as a man. | Born into the family of a high ranking priest, there was never any question that %name% would join the clergy as well. | Originally a nomad, a spiritual experience out in the desert convinced %name% to join the priesthood and devote himself to religious study. | A priest in one of the many temples of the Southern city-states, %name% has devoted his life to the study and recitation of religious dogma. | %name% is a priest, one of the many students of the Gilder's teachings.} {But one day, his research into the stars mired him in scandal, and he was forced to flee the temple before he found himself indebted. | But the hedonism of the grand temples wore on his soul, and eventually he turned away from their excess in disgust and pursed a life of asceticism instead. | He refuses to elaborate, but apparently one day he committed some heresy and now seeks redemption in self-imposed exile. | But when his own son was branded indebted for a petty crime, he had a crisis of faith and left the temple to pursue the Gilder's gleam on his own. | One day he met an anatomist from the north, and was so struck with wonder at the man's research that he resolved to further his own studies out in the world instead of cloistered in his temple.} {Though not a warrior in the traditional sense, %name% faces the world with a dauntless calm that rivals that of the boldest knight. | If battles could be won through sheer force of will, %name% would be peerless in combat. He bleeds as well as the next man regardless. | %name% stops and kneels on the ground for his fifth prayer of the day. As long as he stays on his feet during battle, you suppose... | %name%'s face is gaunt and his body looks as worn as his clothing, but there's a fire in his eyes that would make the hardiest warrior back away. Wait, is he praying or did he just faint? | %name% claims he must “make pilgrimage to a humbler, worldlier station” if he is to truly earn the Gilder's favor. You suppose an early grave is worldly in a literal sense, but keep that to yourself and nod along. | %name% has abandoned most of his possessions and stands before you ready to serve in the Gilder's name, naked of avarice and ambition. You stop him when he tries to give a nearby beggar his shirt. | Murmuring a prayer under his breath, %name% would probably flatten a mountain if the Gilder willed it. You'll settle for the next infidel the company is contracted to kill instead.}"
        ru = "{В детстве %name% с восхищением смотрел на звёзды ночного неба. Неудивительно, что, повзрослев, он посвятил себя славе Златоликого. | %name% родился в семье верховного жреца, и никто никогда не сомневался, что и он примет сан. | %name% был кочевником, пока пережитое в пустыне откровение не убедило его стать жрецом и посвятить себя изучению веры. | %name% - жрец одного из множества храмов южных городов, посвятивший жизнь изучению и чтению священных текстов. | %name% - жрец, один из многих, кто постигает учение Златоликого.} {Но однажды его наблюдения за звёздами обернулись скандалом, и ему пришлось бежать из храма, чтобы не оказаться среди непрощённых. | Но разгул, царивший в великих храмах, тяготил его душу, и в конце концов он с отвращением отвернулся от излишеств и избрал жизнь аскета. | Подробностей он не рассказывает, но однажды, по-видимому, впал в ересь и теперь ищет искупления в добровольном изгнании. | Но когда его собственного сына за мелкий проступок объявили непрощённым, вера его дала трещину, и он покинул храм, чтобы самому искать сияние Златоликого. | Однажды он встретил анатома с севера и был так поражён его изысканиями, что решил и сам постигать мир, а не сидеть взаперти в храме.} {%name% - не воин в привычном смысле, но встречает мир с неустрашимым спокойствием, которому позавидует храбрейший из рыцарей. | Если бы битвы выигрывались одной лишь силой воли, %name% не знал бы равных. Впрочем, кровь у него течёт так же, как у всех. | %name% останавливается и опускается на колени для пятой за день молитвы. Что ж, лишь бы в бою стоял на ногах... | У него впалые щёки, а тело выглядит таким же изношенным, как и одежда, но в глазах, которыми смотрит %name%, горит огонь, способный обратить вспять самого закалённого воина. Погодите, он молится или просто упал в обморок? | %name% утверждает, что должен 'совершить паломничество к более скромному и земному уделу', дабы и впрямь заслужить милость Златоликого. Ранняя могила - удел вполне земной, думаете вы, но держите это при себе и киваете. | %name% раздал почти всё своё имущество и стоит перед вами, готовый служить во имя Златоликого, нагой от алчности и гордыни. Вы останавливаете его, когда он пытается отдать ближайшему нищему рубаху. | %name% бормочет себе под нос молитву и, верно, сровнял бы с землёй гору, будь на то воля Златоликого. Вам же хватит и очередного неверного, за чью голову заплатят отряду.}"
    }
    // FILE: scripts/skills/backgrounds/treasure_hunter_background.nut
    {
        en = "Treasure Hunter"
        ru = "Охотник за сокровищами"
    }
    {
        en = "Treasure Hunters are bold and adventurous."
        ru = "Охотники за сокровищами храбры и падки на приключения."
    }
    {
        en = "You weren't sure how a man like %name% would fare as a mercenary, with his head more full of fantasies about lost riches than aptitude for combat. The treasure hunter surprised you, though, seeming to have found a different sort of wealth in claiming glory alongside the %companyname%. From what you hear he's decided to forge a name for himself such that his own equipment will be regarded the sort of legendary treasure he once sought."
        ru = "Вы сомневались, выйдет ли из него наёмник: %name% больше грезил о потерянных богатствах, чем умел сражаться. Но охотник за сокровищами вас удивил, найдя, похоже, богатство иного рода - славу в рядах отряда '%companyname%'. Говорят, теперь он хочет так прославить своё имя, чтобы его собственное снаряжение стало тем легендарным сокровищем, какие он когда-то искал."
    }
    {
        en = "For all the romanticism of delving into the ruins of old and coming out with ancient riches, the fact of the matter is that most expeditions for lost wealth turn up nothing at all, and most treasure hunters are one bad haul away from becoming brigands. Unfortunately, %name% was no exception. With the %companyname% falling on hard times and the treasure hunter having failed to secure riches now in two professions, the man left the company and turned to raiding merchants on the road. Last you heard, he's on the run after a caravan guard cut off his hand."
        ru = "Как ни заманчиво звучит спуск в древние руины за несметными богатствами, на деле большинство таких вылазок не приносит ничего, а большинство охотников за сокровищами - в одной неудаче от того, чтобы податься в разбойники. К несчастью, %name% не стал исключением. Когда для отряда '%companyname%' настали тяжёлые времена, охотник за сокровищами, не разбогатевший уже во втором ремесле, ушёл и стал грабить торговцев на дорогах. По последним слухам, он в бегах после того, как караванный стражник отрубил ему руку."
    }
    {
        en = "{In his youth, %name% distracted himself from ever-present hunger with wonderous tales the nomads weaved of great treasures lost in the desert sands. As an adult, he distracts himself by chasing those treasures. | A treasure hunter, %name% has never stayed in one place for too long, always chasing after the next rumor or folktale in search of riches. | Legends speak of a great many artifacts and relics lost to the wilderness. To some these are mere fanciful myths, but to treasure hunters like %name% they're a clue to the next payday. | As a boy, %name% was warned of the many dangers within lost vaults and ancient crypts. As a man, he's far more afraid of starvation, and so he ventures off in search of unclaimed treasures. | %name% is a treasure hunter, one of the many adventurous spirits that raom the sands in search of treasure and lost riches.} {He was always a self-assured loner, taking both danger and reward solely upon his own shoulders. His most recent tomb expedition changed his mind, though he won't elaborate on what he saw down there. | He was not alone in these pursuits, however, and developed a particularly bitter rivalry with a nomad tribe. After barely escaping an ambush they set for him, he's started to consider other careers. | One day he discovered a tomb and full of untold riches. The next day, he discovered it was that of the vizier's ancestor. The day after that, he discovered wealth means little if you can't carry it with you on the road. | His bronze skin, silver tongue, and golden jewelry made him popular with the ladies. A little too popular, perhaps, as attention from a concubine in the vizier's harem now has him on the run. | One day he discovered what seemed to be a whole city-state lost in the sands. Exploring the place, he learned a terrible truth and decided it was time to leave the South. He refuses to share more.} {While unaccustomed to wielding a blade, %name% has faced plenty of danger before and can hold his ground in a shieldline. Probably. | Seeking protection in the company of hardened warriors, %name% now hopes to join a mercenary company. | Deciding that the ruins of yore hold too many dangers for one man alone to face, %name% now seeks his fortune as a crownling. | Though adorned in golden baubles and jeweled accessories, %name%'s dusty boots and tattered cloak show his true nature. Perhaps the life of a sellsword would suit him? | Wondering if he shouldn't seek the gold of the living rather than the dead, %name% now finds himself considering life as a crownling.}"
        ru = "{В юности %name% заглушал вечный голод рассказами кочевников о великих сокровищах, затерянных в песках пустыни. Повзрослев, он заглушает его погоней за этими сокровищами. | %name% - охотник за сокровищами и нигде не задерживается надолго, вечно гоняясь за очередным слухом или сказкой в поисках богатств. | Легенды говорят о множестве древних диковин, затерянных в глуши. Для одних это лишь выдумки, а для охотников за сокровищами, таких как %name%, - подсказка, где лежит следующая добыча. | В детстве его предупреждали об опасностях забытых подземелий и древних склепов. Теперь %name% куда больше боится голода, а потому отправляется на поиски ничейных сокровищ. | %name% - охотник за сокровищами, один из многих искателей приключений, что бродят по пескам в поисках утраченных богатств.} {Он всегда был самоуверенным одиночкой и брал на себя и всю опасность, и всю награду. Последняя вылазка в гробницу заставила его передумать, хотя о том, что он там увидел, он не рассказывает. | Впрочем, в этих поисках он был не один и нажил себе заклятых врагов в лице одного племени кочевников. Едва уйдя живым из их засады, он начал подумывать о другом ремесле. | Однажды он нашёл гробницу, полную несметных богатств. На следующий день он узнал, что это гробница предка визиря. А ещё через день понял, что от богатства мало толку, если его не увезти с собой. | Бронзовая кожа, серебряный язык и золотые украшения сделали его любимцем женщин. Пожалуй, даже слишком: теперь он в бегах из-за внимания одной наложницы из гарема визиря. | Однажды он набрёл на целый город, затерянный в песках. Блуждая по нему, он узнал страшную правду и решил, что пора покинуть юг. Больше он ничего не рассказывает.} {С клинком %name% обращаться не привык, но опасностей повидал немало и в строю устоит. Наверное. | Ища защиты среди закалённых воинов, %name% надеется вступить в отряд наёмников. | Решив, что древние руины слишком опасны для одиночки, %name% хочет попытать счастья среди алчущих крон. | %name% весь в золотых безделушках и драгоценных камнях, но пыльные сапоги и рваный плащ выдают его истинное лицо. Быть может, ему подойдёт жизнь наёмника? | Задумавшись, не лучше ли искать золото живых, чем золото мёртвых, %name% теперь подумывает о жизни алчущего крон.}"
    }
    // FILE: scripts/states/world/arena_manager.nut
    // en = "Coliseum"
    // en = "Pits"
    // en = "Fighting Pit"
    // en = "Ampitheater"
    {
        en = "the Sands"
        fg = "Песков"
    }
    {
        en = "the South"
        fg = "Юга"
    }
    // en = "The "
    // en = " of <suffixes[Math.rand(0, suffixes.len()-1)]>"
    // Arenas are named from three lists
    {
        en = "Great"
        fm = "Великий"
        ff = "Великая"
        fp = "Великие"
    }
    {
        en = "Glorious"
        fm = "Славный"
        ff = "Славная"
        fp = "Славные"
    }
    {
        en = "Crimson"
        fm = "Багровый"
        ff = "Багровая"
        fp = "Багровые"
    }
    {
        en = "Gilder's"
        fm = "Озарённый"
        ff = "Озарённая"
        fp = "Озарённые"
    }
    {
        en = "Gilded"
        fm = "Золотой"
        ff = "Золотая"
        fp = "Золотые"
    }
    {
        mode = "pattern"
        en = "The <how:word> Fighting Pit of <whose:str>"
        ru = "<how:ff> бойцовая яма <whose:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "The <how:word> Fighting Pit of <town:str>"
        ru = "<how:ff> бойцовая яма (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "The Fighting Pit of <whose:str>"
        ru = "Бойцовая яма <whose:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "The Fighting Pit of <town:str>"
        ru = "Бойцовая яма (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "The <how:word> Fighting Pit"
        ru = "<how:ff> бойцовая яма"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "The <how:word> Arena of <whose:str>"
        ru = "<how:ff> арена <whose:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "The <how:word> Arena of <town:str>"
        ru = "<how:ff> арена (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "The Arena of <whose:str>"
        ru = "Арена <whose:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "The Arena of <town:str>"
        ru = "Арена (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "The <how:word> Arena"
        ru = "<how:ff> арена"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "The <how:word> Coliseum of <whose:str>"
        ru = "<how:fm> колизей <whose:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "The <how:word> Coliseum of <town:str>"
        ru = "<how:fm> колизей (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "The Coliseum of <whose:str>"
        ru = "Колизей <whose:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "The Coliseum of <town:str>"
        ru = "Колизей (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "The <how:word> Coliseum"
        ru = "<how:fm> колизей"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "The <how:word> Pits of <whose:str>"
        ru = "<how:fp> ямы <whose:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "The <how:word> Pits of <town:str>"
        ru = "<how:fp> ямы (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "The Pits of <whose:str>"
        ru = "Ямы <whose:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "The Pits of <town:str>"
        ru = "Ямы (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "The <how:word> Pits"
        ru = "<how:fp> ямы"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "The <how:word> Ampitheater of <whose:str>"
        ru = "<how:fm> амфитеатр <whose:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "The <how:word> Ampitheater of <town:str>"
        ru = "<how:fm> амфитеатр (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "The Ampitheater of <whose:str>"
        ru = "Амфитеатр <whose:fg>"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "The Ampitheater of <town:str>"
        ru = "Амфитеатр (<town:t>)"
        skip_unmatched = true
    }
    {
        mode = "pattern"
        en = "The <how:word> Ampitheater"
        ru = "<how:fm> амфитеатр"
        skip_unmatched = true
    }
]
::Rosetta.add(rosetta, pairs);

// Its arena window is made of its own js, which gets the texts as they are
if (!::Hooks.hasMod("blazing_deserts_plus") || ::Rosetta.active != "ru") return;

local _ = ::Rosetta._, mh = ::HackflowsTranslations.mh;
mh.hook("scripts/ui/screens/world/world_town_screen/town_arena_dialog_module", function (q) {
    q.queryArenaInformation = @(__original) function () {
        local ret = __original();
        ret.Title = _(ret.Title);
        foreach (fight in ret.Fights) {
            fight.Name = _(fight.Name);
            fight.Text = _(fight.Text);
            foreach (condition in fight.Conditions) condition.Text = _(condition.Text);
        }
        return ret;
    }
});
// A pair for "In <arena:str>..." would be tried on any other string too
mh.hook("scripts/events/events/special/arena_event", function (q) {
    q.getUITitle = @(__original) function () {
        if (m.Title.find("In ") != 0) return __original();
        return _(m.Title.slice(3, -3)) + "...";
    }
});
::Hooks.registerLateJS("ui/mods/hackflows_translations/blazing_deserts_plus.js");
