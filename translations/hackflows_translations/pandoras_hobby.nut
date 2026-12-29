local rosetta = {
    mod = {id = "mod_pandoras_hobby", version = "1.2.18"}
    author = "hackflow"
    lang = "ru"
    min_rosetta = "0.6.0"
}

if (!("Rosetta" in getroottable())) return;
if ("checkVersion" in ::Rosetta) { if (!::Rosetta.checkVersion(rosetta)) return }
else if (::Hooks.SQClass.ModVersion(::Rosetta.Version) < ::Hooks.SQClass.ModVersion(rosetta.min_rosetta)) return;

local pairs = [
    // FILE: mod_pandoras_hobby/config/dreadwolf.nut
    {
        en = "Headcrusher"
        ru = "Головодав"
    }
    {
        en = "Shieldbender"
        ru = "Щитогнёт"
    }
    {
        en = "Crusher"
        ru = "Крушила"
    }
    {
        en = "Skullcracker"
        ru = "Черепокол"
    }
    {
        en = "Bonegrinder"
        ru = "Костолом"
    }
    {
        en = "Maimer"
        ru = "Увечник"
    }
    {
        en = "Punisher"
        ru = "Каратель"
    }
    {
        en = "Harvester"
        ru = "Жнец"
    }
    {
        en = "Thing"
        ru = "Тварь"
    }
    {
        en = "Beast"
        ru = "Зверь"
    }
    {
        en = "Snap"
        ru = "Хвать"
    }
    {
        en = "Monster"
        ru = "Чудище"
    }
    {
        en = "Biter"
        ru = "Кусака"
    }
    {
        en = "Spirit"
        ru = "Дух"
    }
    {
        en = "Howler"
        ru = "Завывала"
    }
    {
        en = "Throatripper"
        ru = "Глотодёр"
    }
    {
        en = "Bear"
        ru = "Мишка"
    }
    {
        en = "Man-eater"
        ru = "Людоед"
    }
    {
        en = "Lil Bastard"
        ru = "Гадёныш"
    }
    {
        en = "Offal"
        ru = "Требуха"
    }
    {
        en = "Nightmare"
        ru = "Кошмар"
    }
    {
        en = "Midnight"
        ru = "Полночь"
    }
    {
        en = "Blacky"
        ru = "Уголёк"
    }
    // FILE: mod_pandoras_hobby/config/follower.nut
    {
        en = "Agent"
        ru = "Посредник"
    }
    {
        en = "Officer"
        ru = "Офицер"
    }
    {
        en = "Healer"
        ru = "Лекарь"
    }
    {
        en = "Steward"
        ru = "Обозный"
    }
    {
        en = "Ranger"
        ru = "Следопыт"
    }
    // FILE: mod_pandoras_hobby/config/retinue.nut
    {
        en = "Donkey"
        ru = "Осёл"
    }
    {
        en = "Enhanced Donkey"
        ru = "Подкованный осёл"
    }
    {
        en = "Cart"
        ru = "Телега"
    }
    {
        en = "Improved Cart"
        ru = "Улучшенная телега"
    }
    {
        en = "Wagon"
        ru = "Повозка"
    }
    {
        en = "Improved Wagon"
        ru = "Улучшенная повозка"
    }
    {
        en = "Big Wagon"
        ru = "Подвода"
    }
    {
        en = "Big Wagon o' Swag"
        ru = "Нарядная подвода"
    }
    {
        en = "Ultimate Wagon"
        ru = "Царь-подвода"
    }
    {
        en = "Enhance your Donkey"
        ru = "Подковать осла"
    }
    {
        en = "Buy a Cart"
        ru = "Купить телегу"
    }
    {
        en = "Improve your Cart"
        ru = "Улучшить телегу"
    }
    {
        en = "Buy a Wagon"
        ru = "Купить повозку"
    }
    {
        en = "Improve your Wagon"
        ru = "Улучшить повозку"
    }
    {
        en = "Buy a Big Wagon"
        ru = "Купить подводу"
    }
    {
        en = "Swag your Big Wagon"
        ru = "Нарядить подводу"
    }
    {
        en = "Create the Ultimate Wagon"
        ru = "Собрать царь-подводу"
    }
    {
        en = "enhance your donkey"
        ru = "подковать осла"
    }
    {
        en = "buy a cart"
        ru = "купить телегу"
    }
    {
        en = "improve your cart"
        ru = "улучшить телегу"
    }
    {
        en = "buy a wagon"
        ru = "купить повозку"
    }
    {
        en = "improve your wagon"
        ru = "улучшить повозку"
    }
    {
        en = "buy a big wagon"
        ru = "купить подводу"
    }
    {
        en = "swag your big wagon"
        ru = "нарядить подводу"
    }
    {
        en = "create the ultimate wagon"
        ru = "собрать царь-подводу"
    }
    // FILE: mod_pandoras_hobby/config/strings.nut
    {
        en = "Fenrir"
        ru = "Фенрир"
    }
    {
        en = "Grimfang"
        ru = "Мрачноклык"
    }
    {
        en = "Ravencall"
        ru = "Воронозов"
    }
    {
        en = "Dreadhowl"
        ru = "Жутковой"
    }
    {
        en = "Ironjaw"
        ru = "Железнопасть"
    }
    {
        en = "Whitefang"
        ru = "Белый клык"
    }
    {
        en = "Ivoryfang"
        ru = "Костеклык"
    }
    {
        en = "Snowpelt"
        ru = "Снегошкур"
    }
    {
        en = "Bloodbane"
        ru = "Кровомор"
    }
    {
        en = "Voidmaw"
        ru = "Пасть бездны"
    }
    {
        en = "White Devil"
        ru = "Белый дьявол"
    }
    {
        en = "Myst"
        ru = "Мист"
    }
    {
        en = "Arie"
        ru = "Ари"
    }
    {
        en = "Muse"
        ru = "Муза"
    }
    {
        en = "Shaydo"
        ru = "Шейдо"
    }
    {
        en = "Spec "
        ru = "Спек "
    }
    {
        en = "Daimon"
        ru = "Даймон"
    }
    {
        en = "Waythe"
        ru = "Уэйт"
    }
    {
        en = "Torne"
        ru = "Торн"
    }
    {
        en = "Curce"
        ru = "Керс"
    }
    {
        en = "Ethern "
        ru = "Этерн "
    }
    {
        en = "Guardi"
        ru = "Гуарди"
    }
    {
        en = "Flowe"
        ru = "Флоу"
    }
    {
        en = "Auris"
        ru = "Аурис"
    }
    {
        en = "Guya"
        ru = "Гуйя"
    }
    {
        en = "Aethe "
        ru = "Эте "
    }
    {
        en = "Auriel"
        ru = "Ауриэль"
    }
    {
        en = "Ellis"
        ru = "Эллис"
    }
    {
        en = "Gloria"
        ru = "Глория"
    }
    {
        en = "Sentina "
        ru = "Сентина "
    }
    {
        en = "The Moaning Banshee"
        ru = "Стонущая банши"
    }
    {
        en = "The Grievous Angel"
        ru = "Скорбный ангел"
    }
    {
        en = "The Heartrending Fiancee"
        ru = "Душераздирающая суженая"
    }
    {
        en = "The Woeful Widow"
        ru = "Горестная вдова"
    }
    {
        en = "The Craven Dame"
        ru = "Трусливая дама"
    }
    {
        en = "The Fading Bride"
        ru = "Угасающая невеста"
    }
    {
        en = "The Skinny Soul"
        ru = "Тощая душа"
    }
    {
        en = "The Humming Daughter"
        ru = "Напевающая дочь"
    }
    {
        en = "The Forsaken Mother"
        ru = "Покинутая мать"
    }
    {
        en = "The Dread Matriarch"
        ru = "Грозная праматерь"
    }
    {
        en = "The Drifting Nurse "
        ru = "Блуждающая сиделка "
    }
    {
        en = "The Thin Servant"
        ru = "Худая служанка"
    }
    {
        en = "The Running Wraith"
        ru = "Бегущая тень"
    }
    {
        en = "The Drained Angel"
        ru = "Иссохший ангел"
    }
    {
        en = "The Sorrowing Gal"
        ru = "Печальная девица"
    }
    {
        en = "The Whimpering Fiancee"
        ru = "Хнычущая суженая"
    }
    {
        en = "The Silver Wraith"
        ru = "Серебряная тень"
    }
    {
        en = "The Sniveling Soul"
        ru = "Всхлипывающая душа"
    }
    {
        en = "The Fading Specter"
        ru = "Тающий призрак"
    }
    {
        en = "The Tortured Spirit"
        ru = "Измученный дух"
    }
    {
        en = "The Flustered Dame"
        ru = "Смущённая дама"
    }
    {
        en = "Caeso Turullius Synistor"
        ru = "Цезон Туруллий Синистор"
    }
    {
        en = "Spurius Julius Rullus"
        ru = "Спурий Юлий Рулл"
    }
    {
        en = "Octavianus Petilius Iustus"
        ru = "Октавиан Петилий Юст"
    }
    {
        en = "Aulus Sextius Fadus"
        ru = "Авл Секстий Фад"
    }
    {
        en = "Decius Titiedius Linus"
        ru = "Деций Титиедий Лин"
    }
    {
        en = "Aulus Caesennius Traianus"
        ru = "Авл Цезенний Траян"
    }
    {
        en = "Galerius Calventius Ursacius"
        ru = "Галерий Кальвенций Урсаций"
    }
    {
        en = "Cnaeus Caerellius Bonifatius"
        ru = "Гней Цереллий Бонифаций"
    }
    {
        en = "Titus Mucius Antius"
        ru = "Тит Муций Анций"
    }
    {
        en = "Titus Licinius Quietus"
        ru = "Тит Лициний Квиет"
    }
    {
        en = "Lars Bruccius Rectus"
        ru = "Ларс Брукций Рект"
    }
    {
        en = "Mamercus Gellius Banquerius"
        ru = "Мамерк Геллий Банкверий"
    }
    {
        en = "Gnaeus Pompeius Facilis"
        ru = "Гней Помпей Фацилис"
    }
    {
        en = "Lucius Caecius Valentinian"
        ru = "Луций Цеций Валентиниан"
    }
    {
        en = "Quintus Spurius Carantus"
        ru = "Квинт Спурий Карант"
    }
    {
        en = "Faustus Petilius Bibaculus"
        ru = "Фавст Петилий Бибакул"
    }
    {
        en = "Nonus Vesuvius Nerva"
        ru = "Нон Везувий Нерва"
    }
    {
        en = "Opiter Amatius Surus"
        ru = "Опитер Аматий Сур"
    }
    {
        en = "Caelus Canuleius Tertulus"
        ru = "Целий Канулей Тертул"
    }
    {
        en = "Amulius Helvetius Tertulus"
        ru = "Амулий Гельвеций Тертул"
    }
    {
        en = "Senqul"
        ru = "Сенкул"
    }
    {
        en = "Zolnurhes"
        ru = "Зольнурхес"
    }
    {
        en = "Lhortirhith"
        ru = "Лортирит"
    }
    {
        en = "Klanquh"
        ru = "Кланкух"
    }
    {
        en = "Klochishreth"
        ru = "Клочишрет"
    }
    {
        en = "Henchal"
        ru = "Хенчал"
    }
    {
        en = "Szassal"
        ru = "Сзассал"
    }
    {
        en = "Qheezhuvhel"
        ru = "Кхиижувхел"
    }
    {
        en = "Soth'ezher"
        ru = "Сот'эжер"
    }
    {
        en = "Lith'ashi "
        ru = "Лит'аши "
    }
    {
        en = "Zhozsor"
        ru = "Жозсор"
    }
    {
        en = "Rhet'ieve"
        ru = "Рет'иев"
    }
    {
        en = "In'qer"
        ru = "Ин'кер"
    }
    {
        en = "Lezukka"
        ru = "Лезукка"
    }
    {
        en = "Qecheq'riq"
        ru = "Кечек'рик"
    }
    {
        en = "Lekkaq"
        ru = "Леккак"
    }
    {
        en = "Laqerteh"
        ru = "Лакертех"
    }
    {
        en = "Lakicheer"
        ru = "Лакичир"
    }
    {
        en = "Chicaq"
        ru = "Чикак"
    }
    {
        en = "Centi "
        ru = "Сенти "
    }
    {
        en = "Aq'zacer"
        ru = "Ак'засер"
    }
    {
        en = "Ozsad"
        ru = "Озсад"
    }
    {
        en = "Okzot"
        ru = "Окзот"
    }
    {
        en = "Qiarrovis"
        ru = "Киарровис"
    }
    {
        en = "Ikki"
        ru = "Икки"
    }
    {
        en = "Qiq'zad"
        ru = "Кик'зад"
    }
    {
        en = "Reecud"
        ru = "Рикуд"
    }
    {
        en = "Zrairantiq"
        ru = "Зрайрантик"
    }
    {
        en = "Nezrieq"
        ru = "Незрик"
    }
    {
        en = "Checheciq"
        ru = "Чечесик"
    }
    {
        en = "the Hag"
        ru = "Карга"
    }
    {
        en = "the Witch-Queen"
        ru = "Королева ведьм"
    }
    {
        en = "the Coven-Mistress"
        ru = "Владычица ковена"
    }
    {
        en = "the Dark"
        ru = "Тёмная"
    }
    {
        en = "the Beldame"
        ru = "Старуха"
    }
    {
        en = "the Carlin"
        ru = "Бабка"
    }
    {
        en = "the Seeress"
        ru = "Провидица"
    }
    {
        en = "the Thaumaturge"
        ru = "Чудотворица"
    }
    {
        en = "Joz"
        ru = "Джоз"
    }
    {
        en = "Khox"
        ru = "Хокс"
    }
    {
        en = "Chud"
        ru = "Чад"
    }
    {
        en = "Zunkuq"
        ru = "Зункук"
    }
    {
        en = "Chusqoc"
        ru = "Чускок"
    }
    {
        en = "Rablud"
        ru = "Раблуд"
    }
    {
        en = "Boz"
        ru = "Боз"
    }
    {
        en = "Khak"
        ru = "Хак"
    }
    {
        en = "Kox"
        ru = "Кокс"
    }
    {
        en = "Zuznux"
        ru = "Зузнукс"
    }
    {
        en = "Kixzix"
        ru = "Киксзикс"
    }
    {
        en = "Utgag"
        ru = "Утгаг"
    }
    {
        en = "Mirechewer"
        ru = "Грязежор"
    }
    {
        en = "Fangsplitter"
        ru = "Клыколом"
    }
    {
        en = "Hairdripper"
        ru = "Мокрогрив"
    }
    {
        en = "Siltflayer"
        ru = "Илодёр"
    }
    {
        en = "Sludgefang"
        ru = "Слизеклык"
    }
    {
        en = "Blightcrown"
        ru = "Гнилоглав"
    }
    {
        en = "Cursestrider"
        ru = "Проклятоход"
    }
    {
        en = "Grumblebrace"
        ru = "Брюзгач"
    }
    {
        en = "Zseeke"
        ru = "Зсик"
    }
    {
        en = "Ikhe"
        ru = "Ихе"
    }
    {
        en = "Xacserzuz"
        ru = "Ксаксерзуз"
    }
    {
        en = "Shirzosko"
        ru = "Ширзоско"
    }
    {
        en = "Ikshatshi"
        ru = "Икшатши"
    }
    {
        en = "Jonja"
        ru = "Джонджа"
    }
    {
        en = "Ayacshetsaiss"
        ru = "Аякшецайсс"
    }
    {
        en = "Nathinkhu"
        ru = "Натинху"
    }
    {
        en = "Syaishiezs"
        ru = "Сяйшиезс"
    }
    {
        en = "Vrathamvrabha"
        ru = "Вратхамврабха"
    }
    {
        en = "ZIXOM"
        ru = "ЗИКСОМ"
    }
    {
        en = "KREOG"
        ru = "КРЕОГ"
    }
    {
        en = "ALOS"
        ru = "АЛОС"
    }
    {
        en = "GRAZGIR"
        ru = "ГРАЗГИР"
    }
    {
        en = "SRUFUR"
        ru = "СРУФУР"
    }
    {
        en = "ZLOGRYM"
        ru = "ЗЛОГРИМ"
    }
    {
        en = "KRAZKAOS"
        ru = "КРАЗКАОС"
    }
    {
        en = "ITOR"
        ru = "ИТОР"
    }
    {
        en = "TEKRUS"
        ru = "ТЕКРУС"
    }
    {
        en = "DRAFUR"
        ru = "ДРАФУР"
    }
    {
        en = "RACOS"
        ru = "РАКОС"
    }
    {
        en = "AIVAR"
        ru = "АЙВАР"
    }
    {
        en = "EGGAN"
        ru = "ЭГГАН"
    }
    {
        en = "JISOG"
        ru = "ДЖИСОГ"
    }
    {
        en = "MEGAM"
        ru = "МЕГАМ"
    }
    {
        en = "NEDMALOG"
        ru = "НЕДМАЛОГ"
    }
    {
        en = "SIGAN"
        ru = "СИГАН"
    }
    {
        en = "WIBOG"
        ru = "ВИБОГ"
    }
    {
        en = "BOTHOR"
        ru = "БОТОР"
    }
    {
        en = "KLAKDHOR"
        ru = "КЛАКДОР"
    }
    {
        en = "Larchroar"
        ru = "Лиственрёв"
    }
    {
        en = "Densesprout"
        ru = "Густопрут"
    }
    {
        en = "Ashstump"
        ru = "Ясенепень"
    }
    {
        en = "Alderhusk"
        ru = "Ольхошкур"
    }
    {
        en = "Burnoak"
        ru = "Горелодуб"
    }
    {
        en = "Canelaurel"
        ru = "Канелавр"
    }
    {
        en = "Canella"
        ru = "Канелла"
    }
    {
        en = "Cecos"
        ru = "Цекос"
    }
    {
        en = "Cecropia"
        ru = "Цекропия"
    }
    {
        en = "Delonin"
        ru = "Делонин"
    }
    {
        en = "Delonix"
        ru = "Делоникс"
    }
    {
        en = "Ulmal"
        ru = "Ульмал"
    }
    {
        en = "Ulmus"
        ru = "Ульмус"
    }
    {
        en = "Talisarian"
        ru = "Талисариан"
    }
    {
        en = "Talipariti"
        ru = "Талипарити"
    }
    {
        en = "Epcoatl"
        ru = "Эпкоатль"
    }
    {
        en = "Iztaayocoatl"
        ru = "Истаайокоатль"
    }
    {
        en = "Miccatecoatl"
        ru = "Миккатекоатль"
    }
    {
        en = "Tapachcoatl"
        ru = "Тапачкоатль"
    }
    {
        en = "Huehxolocoatl"
        ru = "Уэшолокоатль"
    }
    {
        en = "Ilhuicaacoatl"
        ru = "Ильуикаакоатль"
    }
    {
        en = "Izhuacoatl"
        ru = "Изуакоатль"
    }
    {
        en = "Tlacamayecoatl"
        ru = "Тлакамайекоатль"
    }
    {
        en = "Ticicoatl"
        ru = "Тисикоатль"
    }
    {
        en = "Colcoatl"
        ru = "Колькоатль"
    }
    {
        en = "Tlahuilcoatl"
        ru = "Тлауилькоатль"
    }
    {
        en = "Miquilizcoatl"
        ru = "Микилискоатль"
    }
    {
        en = "Miztoncoatl"
        ru = "Мистонкоатль"
    }
    {
        en = "Yecacoatl"
        ru = "Йекакоатль"
    }
    {
        en = "Xocoatl"
        ru = "Шокоатль"
    }
    {
        en = "Xihuicoatl"
        ru = "Шиуикоатль"
    }
    {
        en = "Ichcacoatl"
        ru = "Ичкакоатль"
    }
    {
        en = "Tlacatecolocoatl"
        ru = "Тлакатеколокоатль"
    }
    {
        en = "Nacacehcoatl"
        ru = "Накасекоатль"
    }
    {
        en = "Papalocoatl"
        ru = "Папалокоатль"
    }
    // FILE: mod_pandoras_hobby/config/tooltips.nut
    {
        en = "Learn Skill"
        ru = "Выучить умение"
    }
    // FILE: mod_pandoras_hobby/hooks/entity/tactical/enemies/alp.nut
    // en = "alp"
    // FILE: mod_pandoras_hobby/hooks/entity/tactical/enemies/direwolf.nut
    // en = "direwolf"
    // en = "Corpse"
    // FILE: mod_pandoras_hobby/hooks/entity/tactical/enemies/ghost.nut
    // en = "geist"
    // FILE: mod_pandoras_hobby/hooks/entity/tactical/enemies/ghoul.nut
    // en = "nachzehrer"
    // FILE: mod_pandoras_hobby/hooks/entity/tactical/enemies/hexe.nut
    // en = "hexe"
    // FILE: mod_pandoras_hobby/hooks/entity/tactical/enemies/hyena.nut
    // en = "hyena"
    // FILE: mod_pandoras_hobby/hooks/entity/tactical/enemies/lindwurm.nut
    // en = "lindwurm"
    // FILE: mod_pandoras_hobby/hooks/entity/tactical/enemies/necromancer.nut
    // en = "necromancer"
    // FILE: mod_pandoras_hobby/hooks/entity/tactical/enemies/sand_golem.nut
    // en = "ifrit"
    // FILE: mod_pandoras_hobby/hooks/entity/tactical/enemies/schrat.nut
    // en = "schrat"
    // FILE: mod_pandoras_hobby/hooks/entity/tactical/enemies/serpent.nut
    // en = "serpent"
    // FILE: mod_pandoras_hobby/hooks/entity/tactical/enemies/spider.nut
    // en = "webknecht"
    // FILE: mod_pandoras_hobby/hooks/entity/tactical/enemies/unhold.nut
    // en = "unhold"
    // FILE: mod_pandoras_hobby/hooks/entity/tactical/enemies/vampire.nut
    // en = "necrosavant"
    // FILE: mod_pandoras_hobby/hooks/entity/tactical/enemies/zombie_knight.nut
    // en = "wiederganger"
    // FILE: mod_pandoras_hobby/hooks/entity/world/settlement.nut
    {
        en = "Agent reports"
        ru = "Донесения посредника"
    }
    // FILE: mod_pandoras_hobby/hooks/items/item.nut
    // A pair for each role: with a capture there the pattern would have no word of its own
    {  // noqa: unmatched
        mode = "pattern"
        en = "<name:str> (Agent):"
        ru = "<name:t> (Посредник):"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "<name:str> (Officer):"
        ru = "<name:t> (Офицер):"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "<name:str> (Healer):"
        ru = "<name:t> (Лекарь):"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "<name:str> (Steward):"
        ru = "<name:t> (Обозный):"
    }
    {  // noqa: unmatched
        mode = "pattern"
        en = "<name:str> (Ranger):"
        ru = "<name:t> (Следопыт):"
    }
    // FILE: mod_pandoras_hobby/hooks/items/misc/anatomist/anatomist_potion_item.nut
    // en = "misc."
    // en = "effects."
    // FILE: mod_pandoras_hobby/hooks/items/misc/anatomist/apotheosis_potion_item.nut
    // en = "image"
    {
        en = "Can be used to improve the effects of a previous Apotheosis potion with only minor sickness."
        ru = "Позволяет усилить действие ранее выпитого зелья идеала, вызвав лишь лёгкое недомогание."
    }
    {
        en = "Right-click or drag onto the currently selected character in order to drink. This item will be consumed in the process."
        ru = "Нажмите ПКМ или перетащите на выбранного персонажа, чтобы выпить зелье. Исчезает после использования."
    }
    {
        en = "Mutates the body, causing sickness"
        ru = "Изменяет тело, вызывая недомогание"
    }
    // FILE: mod_pandoras_hobby/hooks/items/special/bodily_reward_item.nut
    {
        en = "A recipe that has been fiercely gaurded by northern hags for a century. A potent elixir of regeneration that instantly heals anything that would heal on its own. "
        ru = "Рецепт, который северные карги ревниво берегли целый век. Сильнейший эликсир восстановления, мгновенно исцеляющий всё, что зажило бы и само. "
    }
    {
        en = "Tends 'permanent' injuries that have been treated at the Temple."
        ru = "Лечит 'неизлечимые' увечья, если их уже лечили в храме."
    }
    // FILE: mod_pandoras_hobby/hooks/items/special/spiritual_reward_item.nut
    {
        en = "A special potion made using secret methods of extracting knowledge and memories from the dead. It is said to impart the wisdom of the fallen to those who imbide it."
        ru = "Особое зелье, сваренное по тайным рецептам извлечения знаний и памяти из мертвецов. Говорят, оно передаёт выпившему мудрость павших."
    }
    // FILE: mod_pandoras_hobby/hooks/scenarios/world/anatomists_scenario.nut
    {
        en = "The Conqueror: Skulltaker's Essence"
        ru = "Завоеватель: эссенция собирателя черепов"
    }
    // FILE: mod_pandoras_hobby/hooks/skills/actives/unleash_wolf.nut
    {
        en = "Unleash Wolf"
        ru = "Спустить волка"
    }
    {
        en = "Unleash your wolf and send him charging into the enemy. Needs a free tile adjacent."
        ru = "Спустить волка, натравив его на врага. Необходима свободная клетка."
    }
    // FILE: mod_pandoras_hobby/hooks/skills/injury_permanent/permanent_injury.nut
    {
        en = "Treatment at the Temple has reduced the duration of this injury."
        ru = "Лечение в храме сократило срок этого увечья."
    }
    {
        en = "Will not heal because you have no medical supplies"
        ru = "Не заживает из-за отсутствия медикаментов."
    }
    {
        en = "Will not heal because this character has taken an oath of sacrifice"
        ru = "Не может быть вылечен из-за данного персонажем обета самопожертвования"
    }
    {
        // d = "Will heal in " + ht.Min + " days";
        mode = "pattern"
        plural = "n"
        en = "Will heal in <n:int> days"
        n1 = "Пройдёт через <n> день"
        n2 = "Пройдёт через <n> дня"
        n5 = "Пройдёт через <n> дней"
    }
    {
        // d = "Will heal in " + ht.Min + " to " + ht.Max + " days";
        mode = "pattern"
        plural = "max"
        en = "Will heal in <min:int> to <max:int> days"
        n1 = "Пройдёт через <min>–<max> день"
        n2 = "Пройдёт через <min>–<max> дня"
        n5 = "Пройдёт через <min>–<max> дней"
    }
    {
        en = "Will heal by tomorrow"
        ru = "Пройдёт к завтрашнему дню"
    }
    // FILE: mod_pandoras_hobby/hooks/ui/screens/world/modules/world_town_screen/town_temple_dialog_module.nut
    {
        en = "Temple"
        ru = "Храм"
    }
    {
        en = "Have your wounded treated and prayed for by priests"
        ru = "Священники исцелят ваших раненых и помолятся за них"
    }
    // FILE: scripts/!mods_preload/mod_pandoras_hobby.nut
    // en = "Pandora's Hobby"
    // FILE: scripts/crafting/blueprints/pandora/cook/ph_date_bar_01_blueprint.nut
    {
        // return this.m.PreviewCraftable.getName() + " x5";
        mode = "pattern"
        en = "<item:str> x5"
        ru = "<item:t> x5"
    }
    // FILE: scripts/crafting/blueprints/pandora/medicine/ph_holy_water_blueprint.nut
    {
        // return this.m.PreviewCraftable.getName() + " x3";
        mode = "pattern"
        en = "<item:str> x3"
        ru = "<item:t> x3"
    }
    {
        en = "For a tithe plus a small service fee, I can get all the blessed water you need. Great against the undead."
        ru = "За десятину и скромную плату за хлопоты добуду сколько угодно святой воды. Отличное средство против нежити."
    }
    // FILE: scripts/crafting/blueprints/pandora/medicine/ph_small_med_01_blueprint.nut
    {
        en = "Small bundle of medical supplies"
        ru = "Малый запас медикаментов"
    }
    {
        en = "Produces a small bundle of 10 to 25 medical supplies."
        ru = "Даёт малый запас медикаментов: от 10 до 25."
    }
    // FILE: scripts/crafting/blueprints/pandora/medicine/ph_small_med_02_blueprint.nut
    {
        en = "Produces a small bundle of 10 to 35 medical supplies."
        ru = "Даёт малый запас медикаментов: от 10 до 35."
    }
    // FILE: scripts/entity/tactical/ph_dreadwolf.nut
    {
        en = "Dread Warwolf"
        ru = "Жуткий боевой волк"
    }
    // FILE: scripts/events/events/pandora/ph_artificer_armor_dropoff_event.nut
    {
        en = "While in town..."
        ru = "В городе..."
    }
    // en = "A"
    {
        en = "[img]gfx/ui/events/ph_event_workshop.png[/img]{As the company navigates the sun-bleached alleys of %townname%, an ill-kept old man emerges from a cluttered shop and approaches your cart. His grease-stained clothing and burn-scarred hands mark him as some sort of metalworker or craftsman of sorts. The men are cautious and you see them tensing to push the troublemaker away. You speak up to delay any unecessary violence, %SPEECH_ON%Hail friend. What in our cart has taken your interest? We may be willing to sell it.%SPEECH_OFF% Following your lead the men relax, and you even hear a few chuckles. The tinker's eyes never leaver the cart as he replies, %SPEECH_ON%I'll take all the ancient mail & plates, some acids to scour it, a couple thousand crowns, and a week to work.%SPEECH_OFF% This may be a case of mistaken identity (or just a damned eccentric who forgot how to speak), but his offer may be worth the risk. Ancient armor is mostly rusted trash anyways.}"
        ru = "[img]gfx/ui/events/ph_event_workshop.png[/img]{Пока отряд пробирается выбеленными солнцем переулками %townname%, из захламлённой лавки выходит неопрятный старик и направляется к вашей телеге. Засаленная одежда и обожжённые руки выдают в нём то ли кузнеца, то ли какого-то мастерового. Люди настороже, и вы видите, как они подбираются, готовые отпихнуть смутьяна. Вы заговариваете первым, чтобы оттянуть ненужное кровопролитие, %SPEECH_ON%Здравствуй, друг. Что в нашей телеге тебя так заинтересовало? Может, и продадим.%SPEECH_OFF% Следуя вашему примеру, люди расслабляются, кто-то даже посмеивается. Старик-лудильщик не сводит глаз с телеги и отвечает, %SPEECH_ON%Я возьму все древние кольчуги и латы, немного кислоты, чтобы их отчистить, пару тысяч крон и неделю на работу.%SPEECH_OFF% Может, он вас с кем-то спутал (или это просто чокнутый чудак, разучившийся говорить по-людски), но его предложение, пожалуй, стоит риска. Древние доспехи всё равно по большей части ржавый хлам.}"
    }
    {
        en = "Lads, haul it all into the shop."
        ru = "Парни, тащите всё в лавку."
    }
    // en = "B"
    {
        en = "I'll pass."
        ru = "Обойдусь."
    }
    {
        en = "[img]gfx/ui/events/ph_event_workshop.png[/img]{The men glance at each other in confusion for a moment, but surprisingly they don't waste any time arguing and get to work. It doesn't take them long to be haul everything into the small shop. You pull out a sack of crowns to hand the tinker and extend a hand to shake on the deal. As he turns towards the sound of your approach you see his eyes have been bleached white from acid burns. Regardless his grip is firm as he confidently reaffirms %SPEECH_ON%One week.%SPEECH_OFF%. He mumbles something about the Gilder as he returns to his shop, but your thoughts are too loud to hear it.}"
        ru = "[img]gfx/ui/events/ph_event_workshop.png[/img]{Люди растерянно переглядываются, но, на удивление, не тратят времени на споры и берутся за дело. Вскоре всё перетаскано в тесную лавку. Вы достаёте мешок крон для лудильщика и протягиваете руку, чтобы скрепить сделку. Когда он поворачивается на звук ваших шагов, вы видите, что глаза его выбелены ожогами от кислоты. И всё же рукопожатие у него крепкое, и он уверенно повторяет %SPEECH_ON%Неделя.%SPEECH_OFF%. Возвращаясь в лавку, он бормочет что-то о Златоликом, но ваши мысли слишком громки, чтобы это расслышать.}"
    }
    {
        en = "One week."
        ru = "Неделя."
    }
    {
        // text = "You spent [color=" + this.Const.UI.Color.NegativeEventValue + "]2000[/color] Crown"
        mode = "pattern"
        en = "You spent <open:tag>2000<close:tag> Crown"
        ru = "Вы потратили <open>2000<close> крон"
    }
    {
        // text = "You lose " + item.getName()
        mode = "pattern"
        en = "You lose <item:str>"
        ru = "Вы теряете <item:t>"
    }
    // en = " >> >> Armor Event Score === <score>"
    // en = "townname"
    // FILE: scripts/events/events/pandora/ph_artificer_armor_pickup_event.nut
    {
        en = "[img]gfx/ui/events/ph_event_workshop.png[/img]{You slowly navigate the narrow alleys that lead to the tinker's small shop. The men haven't said it to your face, but you know the've been taking bets on how badly you were swindled. As you near the small shop you see the old tinker, looking even more dishevelled if that's possible, tilt head in your direction before turning to rummage through a crate wedged under his workbench. By the time the company reaches the shop, the tinker has walked out to meet you. He hands you a fresh suit of mail and merely says %SPEECH_ON%It is done,%SPEECH_OFF% before returning to his shop. You call after him in thanks:}"
        ru = "[img]gfx/ui/events/ph_event_workshop.png[/img]{Вы медленно пробираетесь узкими переулками к тесной лавке лудильщика. В лицо вам никто ничего не говорил, но вы знаете, что люди бьются об заклад, насколько сильно вас облапошили. Подходя к лавке, вы видите старого лудильщика, который, если такое вообще возможно, выглядит ещё неряшливее прежнего. Он кивает в вашу сторону и тут же принимается рыться в ящике под верстаком. Когда отряд добирается до лавки, лудильщик уже выходит вам навстречу. Он вручает вам новенькую кольчугу и говорит лишь %SPEECH_ON%Готово,%SPEECH_OFF% после чего возвращается в лавку. Вы кричите ему вслед слова благодарности:}"
    }
    {
        en = "The work of a master craftsman."
        ru = "Работа настоящего мастера."
    }
    {
        en = "Great work, tinker."
        ru = "Отличная работа, лудильщик."
    }
    {
        en = "The Gilder bless you and your shop."
        ru = "Да благословит Златоликий тебя и твою лавку."
    }
    {
        // text = "You gain " + item.getName()
        mode = "pattern"
        en = "You gain <item:str>"
        ru = "Вы получаете <item:t>"
    }
    // FILE: scripts/events/events/pandora/ph_artificer_helmet_dropoff_event.nut
    {
        en = "[img]gfx/ui/events/ph_event_workshop2.png[/img]{While passing through %townname%, you notice a tidy shop whose sign is emblazoned with 'Gilder's Finest', so much for modesty. The proprietor is, for a crasftman, rather clean and immaculately dressed. The shelves are crammed full of acids, oils, tinctures, and bits of old armor. You approach the man to inquire what services he sells, but he speaks before you can open your mouth, %SPEECH_ON%Greetings, sellsword. I am Arlo the finest artificer you'll find, well, anywhere. If you have some ancient samples to work with and the gold to purchase my services I will craft you the finest helmet you've ever seen.%SPEECH_OFF% Definitely no modesty in this one, but if he's as good as his shop would indicate, then it will be a fine helmet indeed. But can you spare the loot and 4000 crowns he asking for?}"
        ru = "[img]gfx/ui/events/ph_event_workshop2.png[/img]{Проезжая через %townname%, вы замечаете опрятную лавку с вывеской 'Лучшее от Златоликого', вот вам и скромность. Хозяин, для мастерового, на удивление чист и безупречно одет. Полки ломятся от кислот, масел, настоек и обломков старых доспехов. Вы подходите спросить, чем он торгует, но он заговаривает прежде, чем вы успеваете открыть рот, %SPEECH_ON%Приветствую, наёмник. Я Арло, лучший мастер, какого вы найдёте, ну, где угодно. Если у вас есть древние образцы для работы и золото на мои услуги, я сделаю вам лучший шлем, какой вы только видели.%SPEECH_OFF% Скромностью тут и не пахнет, но если он так же хорош, как его лавка, шлем и впрямь выйдет на славу. Но готовы ли вы расстаться с добычей и 4000 крон, которые он просит?}"
    }
    {
        en = "Deal. Show us what you do, Arlo."
        ru = "По рукам. Покажи, на что способен, Арло."
    }
    {
        en = "No, I think we'll pass."
        ru = "Нет, пожалуй, откажемся."
    }
    {
        en = "[img]gfx/ui/events/ph_event_workshop2.png[/img]{%SPEECH_ON%Excellent. Have your men haul everything into the shop. Leave your payment and then return in nine days time to claim your helmet.%SPEECH_OFF% You count out the large sack of crowns while the men haul sacks of rusty old helmets into the shop. With a curt nod and a slight bow you and your men are dismissed from the shop so the artificer can begin his work. Whatever he makes has to better than what you've given him, right?}"
        ru = "[img]gfx/ui/events/ph_event_workshop2.png[/img]{%SPEECH_ON%Превосходно. Пусть ваши люди занесут всё в лавку. Оставьте плату и возвращайтесь через девять дней за своим шлемом.%SPEECH_OFF% Вы отсчитываете увесистый мешок крон, пока люди таскают в лавку мешки ржавых старых шлемов. Коротким кивком и лёгким поклоном вас с людьми выпроваживают, чтобы мастер мог взяться за работу. Что бы он ни сделал, это будет получше того, что вы ему отдали, верно?}"
    }
    {
        en = "In nine days, then."
        ru = "Значит, через девять дней."
    }
    {
        // text = "You spent [color=" + this.Const.UI.Color.NegativeEventValue + "]4000[/color] Crown"
        mode = "pattern"
        en = "You spent <open:tag>4000<close:tag> Crown"
        ru = "Вы потратили <open>4000<close> крон"
    }
    // en = " >> >> Helemt Event Score === <score>"
    // FILE: scripts/events/events/pandora/ph_artificer_helmet_pickup_event.nut
    {
        en = "[img]gfx/ui/events/ph_event_workshop2.png[/img]{You slowly navigate the narrow alleys that lead to the tinker's small shop. The men haven't said it to your face, but you know the've been taking bets on how badly you were swindled. As you near the small shop you see the old tinker, looking even more dishevelled if that's possible, tilt head in your direction before turning to rummage through a crate wedged under his workbench. By the time the company reaches the shop, the tinker has walked out to meet you. He hands you a fresh suit of mail and merely says %SPEECH_ON%It is done,%SPEECH_OFF% before returning to his shop. You call after him in thanks:}"
        ru = "[img]gfx/ui/events/ph_event_workshop2.png[/img]{Вы медленно пробираетесь узкими переулками к тесной лавке лудильщика. В лицо вам никто ничего не говорил, но вы знаете, что люди бьются об заклад, насколько сильно вас облапошили. Подходя к лавке, вы видите старого лудильщика, который, если такое вообще возможно, выглядит ещё неряшливее прежнего. Он кивает в вашу сторону и тут же принимается рыться в ящике под верстаком. Когда отряд добирается до лавки, лудильщик уже выходит вам навстречу. Он вручает вам новенькую кольчугу и говорит лишь %SPEECH_ON%Готово,%SPEECH_OFF% после чего возвращается в лавку. Вы кричите ему вслед слова благодарности:}"
    }
    {
        en = "Great work, artificer."
        ru = "Отличная работа, мастер."
    }
    // FILE: scripts/events/events/pandora/ph_cultist_flock_event.nut
    {
        en = "Along the road..."
        ru = "По дороге..."
    }
    {
        en = "[img]gfx/ui/events/event_03.png[/img]%joiner%, a wandering devotee of Davkul, is in need of a flock. As the company approaches he gestures at the many spiraled scards about his skull. He obviously expects them to mean something to you and is clearly looking for a company to join, albeit one that's a bit odder than the company you generally like to keep. He stares at you imploringly, mumbling some rubbish about chasing shadows and death."
        ru = "[img]gfx/ui/events/event_03.png[/img]%joiner%, бродячий последователь Давкула, ищет себе паству. Когда отряд приближается, он указывает на многочисленные спиральные шрамы на своём черепе. Очевидно, он ждёт, что они вам о чём-то скажут, и явно ищет отряд, к которому можно примкнуть, пусть и куда более странный, чем та компания, которую вы обычно водите. Он умоляюще смотрит на вас, бормоча какую-то чушь о погоне за тенями и о смерти."
    }
    {
        en = "Sure, whatever. He's not that much odder than the rest of them."
        ru = "Ладно, чёрт с ним. Не намного он чуднее остальных."
    }
    {
        en = "I've got my hands full with the idiots we have already. No."
        ru = "Мне и своих идиотов хватает. Нет."
    }
    // en = "joiner"
    // FILE: scripts/events/events/pandora/ph_davkuls_favor_event.nut
    {
        en = "During camp..."
        ru = "На привале..."
    }
    {
        // Text = "[img]gfx/ui/events/event_03.png[/img]%sacrifice% enters your tent, a cold biting wind chasing after him. He stumbles into your table, scattering your scrolls and notes. Awkwardly bracing himself with a hand and elbow on the sturdy wood, he leans close enough for you to see his missing pupils and the drool on his face. He leans closer still and whispers %SPEECH_ON%Davkul... calls...me.%SPEECH_OFF% choking on each word. It's always a damn mess with these cultist types about, and its unfortunately your job to deal with it.",
        mode = "pattern"
        en = "[img]gfx/ui/events/event_03.png[/img]%sacrifice% enters your tent, a cold biting wind chasing after him. He stumbles into your table, scattering your scrolls and notes. Awkwardly bracing himself with a hand and elbow on the sturdy wood, he leans close enough for you to see his missing pupils and the drool on his face. He leans closer still and whispers %SPEECH_ON%Davkul... calls...me.%SPEECH_OFF% choking on each word. It's always a damn mess with these cultist types about, and its unfortunately your job to deal with it."
        ru = "[img]gfx/ui/events/event_03.png[/img]%sacrifice% входит в ваш шатёр, а следом врывается холодный пронизывающий ветер. Он натыкается на стол, разбрасывая ваши свитки и записи. Неуклюже упёршись ладонью и локтем в крепкое дерево, он наклоняется так близко, что вы видите его пропавшие зрачки и слюну на лице. Он склоняется ещё ближе и шепчет %SPEECH_ON%Давкул... зовёт... меня.%SPEECH_OFF% давясь каждым словом. С этими культистами вечно какая-то чертовщина, и разбираться с ней, увы, вам."
    }
    {
        en = "Well, go on an answer his call then."
        ru = "Ну так ступай, откликнись на его зов."
    }
    {
        en = "Absolutely not!"
        ru = "Ни за что!"
    }
    // en = "F"
    {
        // Text = "[img]gfx/ui/events/event_33.png[/img]%sacrifice_short% shambles out of your tent with less grace than a wiederganger, his body joltting and flopping to the side with every step. You remain pensive as the sound of his clomping steps slowly fades.",
        mode = "pattern"
        en = "[img]gfx/ui/events/event_33.png[/img]%sacrifice_short% shambles out of your tent with less grace than a wiederganger, his body joltting and flopping to the side with every step. You remain pensive as the sound of his clomping steps slowly fades."
        ru = "[img]gfx/ui/events/event_33.png[/img]%sacrifice_short% ковыляет из шатра неуклюжее любого восставшего из мёртвых, на каждом шагу его тело дёргается и заваливается набок. Вы задумчиво слушаете, как медленно стихает топот его шагов."
    }
    {
        en = "Whatever, let possessed cultists lie--"
        ru = "Не буди лихо, пока культист тихо--"
    }
    // en = "C"
    {
        // Text = "[img]gfx/ui/events/event_36.png[/img]As you stoop to gather the items that %sacrifice% pushes off your table, a gut-wrenching scream sounds from just outside of camp. When you emerge from your tent you find everyone but %sacrifice_short% is outside as well. An dense unnatural fog has settled around the camp making it impossible to see anything beyound your small circle of tents. The men are startled and looking to you for orders. Orders you take a breath to give, but choke them down startled. Barely human howls of pain echo out of the fog. Directionless and unending, the sounds wash over the camp from every angle. The camp is in chaos, some pray, others curse. A few men return to their tents to stuff straw in their ears. A few others dash into the fog only to return to camp a moment later, a few feet from where they entered, confused and shivering violently.",
        mode = "pattern"
        en = "[img]gfx/ui/events/event_36.png[/img]As you stoop to gather the items that %sacrifice% pushes off your table, a gut-wrenching scream sounds from just outside of camp. When you emerge from your tent you find everyone but %sacrifice_short% is outside as well. An dense unnatural fog has settled around the camp making it impossible to see anything beyound your small circle of tents. The men are startled and looking to you for orders. Orders you take a breath to give, but choke them down startled. Barely human howls of pain echo out of the fog. Directionless and unending, the sounds wash over the camp from every angle. The camp is in chaos, some pray, others curse. A few men return to their tents to stuff straw in their ears. A few others dash into the fog only to return to camp a moment later, a few feet from where they entered, confused and shivering violently."
        ru = "[img]gfx/ui/events/event_36.png[/img]Когда вы нагибаетесь собрать вещи, которые %sacrifice% смахнул со стола, прямо за лагерем раздаётся душераздирающий крик. Выйдя из шатра, вы видите, что снаружи все, кроме %sacrifice_short%. Лагерь окутал густой неестественный туман, сквозь который не видно ничего дальше вашего маленького круга шатров. Люди перепуганы и ждут ваших приказов. Вы набираете воздуха, чтобы их отдать, но слова застревают в горле. Из тумана доносятся едва ли человеческие вопли боли. Отовсюду и без конца звуки накатывают на лагерь со всех сторон. В лагере хаос: кто-то молится, кто-то сыплет проклятиями. Несколько человек возвращаются в шатры, чтобы заткнуть уши соломой. Ещё несколько бросаются в туман, но через мгновение выходят обратно в лагерь, в паре шагов от того места, где вошли, растерянные и дрожащие всем телом."
    }
    {
        en = "What the farking hell..."
        ru = "Какого чёрта..."
    }
    // en = "D"
    {
        // Text = "[img]gfx/ui/events/ph_event_26.png[/img]You take a few moments to breathe, wrap wads of cloth around your ears, and school your features. It feels like hours have passed by the time you've gathered everyone around the fire, and stoked the coals into a small inferno. Now, properly wrapped in makeshift turbans of cloth and straw that'd make even an indebted smirk, %sacrifice%'s wailing can only just be heard over the popping of the fire... and the men have mostly stopped muttering about falling into hell.",
        mode = "pattern"
        en = "[img]gfx/ui/events/ph_event_26.png[/img]You take a few moments to breathe, wrap wads of cloth around your ears, and school your features. It feels like hours have passed by the time you've gathered everyone around the fire, and stoked the coals into a small inferno. Now, properly wrapped in makeshift turbans of cloth and straw that'd make even an indebted smirk, %sacrifice%'s wailing can only just be heard over the popping of the fire... and the men have mostly stopped muttering about falling into hell."
        ru = "[img]gfx/ui/events/ph_event_26.png[/img]Вы позволяете себе несколько мгновений перевести дух, обматываете уши тряпками и придаёте лицу невозмутимый вид. Кажется, прошли часы, пока вы собрали всех у костра и раздули угли в небольшой пожар. Теперь, когда все замотаны в самодельные тюрбаны из тряпья и соломы, над которыми ухмыльнулся бы даже непрощённый, вопли, что издаёт %sacrifice%, едва слышны за треском костра... и люди почти перестали бормотать, что проваливаются в преисподнюю."
    }
    {
        en = "It's going to be a long night."
        ru = "Долгая будет ночка."
    }
    // en = "E"
    {
        // Text = "[img]gfx/ui/events/event_46.png[/img]No one is quite sure when the screaming stopped. Or, the fog lifted. Or, even when the sun rose. The important thing was that it didn't take long to find a %sacrifice_short%. Well at least a dry old skeleton wearing his clothes. It doesn't make any sense. But neither does the strange red lump that was found nearby. The nasty little lump is slick and randomly spasms like its alive. The cultists fawn over it and coo like doting mothers.",
        mode = "pattern"
        en = "[img]gfx/ui/events/event_46.png[/img]No one is quite sure when the screaming stopped. Or, the fog lifted. Or, even when the sun rose. The important thing was that it didn't take long to find a %sacrifice_short%. Well at least a dry old skeleton wearing his clothes. It doesn't make any sense. But neither does the strange red lump that was found nearby. The nasty little lump is slick and randomly spasms like its alive. The cultists fawn over it and coo like doting mothers."
        ru = "[img]gfx/ui/events/event_46.png[/img]Никто толком не знает, когда стихли крики. Или когда рассеялся туман. Или даже когда взошло солнце. Главное, что %sacrifice_short% нашёлся быстро. Ну, по крайней мере, высохший старый скелет в его одежде. В этом нет никакого смысла. Как нет его и в странном красном комке, найденном неподалёку. Мерзкий комочек скользкий и то и дело судорожно дёргается, будто живой. Культисты увиваются вокруг него и воркуют, словно любящие мамаши."
    }
    {
        en = "This ugly thing had better be worth it."
        ru = "Надеюсь, эта мерзость того стоит."
    }
    {
        en = "Sacrificed to Davkul"
        ru = "Принесён в жертву Давкулу"
    }
    {
        // text = _event.m.Sacrifice.getName() + " has died"
        mode = "pattern"
        en = "<name:str> has died"
        ru = "<name> погибает"
    }
    {
        en = "Blessed by Davkul"
        ru = "Благословлён Давкулом"
    }
    {
        // bro.worsenMood(3.0, "Horrified by the death of " + _event.m.Sacrifice.getName());
        mode = "pattern"
        en = "Horrified by the death of <name:str>"
        ru = "В ужасе от того, что погиб <name>"
    }
    {
        // Text = "[img]gfx/ui/events/event_18.png[/img]%SPEECH_ON%DAVKUL-%SPEECH_OFF% You slap %sacrifice_short% to silence him before he can call anymore cultists to your tent. To your great surprise, and a small boost to your ego, he lists to the side and collapses, wholly unconscious. He's not out for long. But, when he comes to, %sacrifice% is weak and far too green around the gills. You call a couple of men to carry him to his tent.",
        mode = "pattern"
        en = "[img]gfx/ui/events/event_18.png[/img]%SPEECH_ON%DAVKUL-%SPEECH_OFF% You slap %sacrifice_short% to silence him before he can call anymore cultists to your tent. To your great surprise, and a small boost to your ego, he lists to the side and collapses, wholly unconscious. He's not out for long. But, when he comes to, %sacrifice% is weak and far too green around the gills. You call a couple of men to carry him to his tent."
        ru = "[img]gfx/ui/events/event_18.png[/img]%SPEECH_ON%ДАВКУЛ-%SPEECH_OFF% Вы отвешиваете пощёчину, чтобы %sacrifice_short% замолк, пока на его зов не сбежались другие культисты. К вашему великому удивлению и маленькой радости для самолюбия, он кренится набок и валится без чувств. В отключке он недолго. Но когда он приходит в себя, %sacrifice% слаб и зелен, как жаба. Вы зовёте пару человек, чтобы отнесли его в шатёр."
    }
    {
        en = "Nothing he won't live through, hopefully."
        ru = "Будем надеяться, переживёт."
    }
    {
        en = "ennui"
        ru = "Тоска"
    }
    // en = "sacrifice"
    // FILE: scripts/items/accessory/legendary/ph_ancient_necro_ammy_item.nut
    {
        en = "Ancient Necromancer's Talisman"
        ru = "Талисман древнего некроманта"
    }
    {
        en = "Experiment #1909: A most curious reaction was discovered when the skull was filled with a mixture of powdered ancient bones and the hair of an especially powerful warlock. As of yet we have found no means of controlling or inhibiting the reaction, but the current results are exceptionally promising."
        ru = "Опыт 1909: Любопытнейшая реакция обнаружилась, когда череп наполнили смесью толчёных древних костей и волос особо могущественного колдуна. Пока что мы не нашли способа ни управлять реакцией, ни подавить её, но нынешние результаты исключительно многообещающи."
    }
    {
        en = "Worn in Accessory Slot"
        ru = "Размещается в ячейке снаряжения"
    }
    {
        // text = "Periodically raises Ancient Dead (" + ::MSU.Text.colorPositive("friendly ones") + ")."
        mode = "pattern"
        en = "Periodically raises Ancient Dead (<open:tag>friendly ones<close:tag>)."
        ru = "Время от времени поднимает древних мертвецов (<open>дружественных<close>)."
    }
    // FILE: scripts/items/accessory/legendary/ph_grisly_trophy_item.nut
    {
        en = "Grisly Trophy Necklace"
        ru = "Жуткое ожерелье из трофеев"
    }
    {
        en = "This necklace fashioned from trophies taken from a variety of foul champions is a declaration of war against all creatures that lurk in the dark."
        ru = "Это ожерелье из трофеев, снятых с самых разных мерзких чемпионов, — объявление войны всем тварям, что таятся во тьме."
    }
    {
        // text = "[color=" + this.Const.UI.Color.PositiveValue + "]+10[/color] Resolve at morale checks against fear, panic or mind control effects"
        mode = "pattern"
        en = "<bonus:val_tag> Resolve at morale checks against fear, panic or mind control effects"
        ru = "<bonus> к решимости при проверках боевого духа на сопротивление страху, панике или умениям контроля сознания"
    }
    // FILE: scripts/items/accessory/legendary/ph_poison_pot_item.nut
    {
        en = "'Endless' Poison Pot"
        ru = "'Бездонный' горшок с ядом"
    }
    {
        en = "Experiment #2416: Two parts verdant slime, one relatively full large webknecht gland, plus a slowing toxin to stabalize. The end result of this particular experiment is a pot of foul smelling poisonous sludge that does not lose it potency despite extended use and exposure to the elements."
        ru = "Эксперимент 2416: две части зелёной слизи, одна почти полная железа крупного сетеплёта и замедляющий токсин для устойчивости. Итог этого опыта — горшок зловонной ядовитой жижи, что не теряет силы, сколько её ни расходуй и сколько ни держи под открытым небом."
    }
    {
        en = "A pot of poison that can be used to coat your weapons. Be careful not to spill!"
        ru = "Горшок яда, которым можно смазывать оружие. Смотри не пролей!"
    }
    {
        en = "It really is endless."
        ru = "Он и правда бездонный."
    }
    // FILE: scripts/items/accessory/legendary/ph_wailing_jar_item.nut
    {
        en = "Wailing Jar"
        ru = "Воющий кувшин"
    }
    {
        en = "Experiment #1537: While all attempts to harness the energies and knowledge trapped in ectoplasm were ostensibly failures, placing the resulting liquid in a vial with this ingenious stopper creates a rather startling result when shaken."
        ru = "Эксперимент 1537: все попытки обуздать силы и знания, заключённые в эктоплазме, вроде бы провалились, однако если закупорить получившуюся жидкость в склянке этой хитроумной пробкой и встряхнуть, результат выходит весьма ошеломительный."
    }
    {
        en = "Releases a geistly wail when shaken!"
        ru = "Если встряхнуть, издаёт вой призрака!"
    }
    // FILE: scripts/items/accessory/ph_dreadwolf_item.nut
    {
        en = "Dreadwolf Collar"
        ru = "Ошейник жуткого волка"
    }
    {
        en = "The collar of a Dreadwolf that has been unleashed onto the battlefield. The old gods take them."
        ru = "Ошейник жуткого волка, спущенного на поле боя. Да заберут их старые боги."
    }
    {
        // this.m.Name = ::Const.Strings.DreadwolfNames[this.Math.rand(0, ::Const.Strings.DreadwolfNames.len() - 1)] + " the Dreadwolf";
        mode = "pattern"
        en = "<name:str> the Dreadwolf"
        ru = "<name:t>, жуткий волк"
    }
    {
        en = "A blood thirsty beast created through experiments to unlock the ancestral powers of wolves. Excels at cutting down routed enemies."
        ru = "Кровожадная тварь, выведенная в опытах по пробуждению древней силы волков. Мастерски добивает бегущих врагов."
    }
    // FILE: scripts/items/accessory/ph_unbreakable_will_potion_item.nut
    {
        en = "Unbreakable Will Potion"
        ru = "Зелье несгибаемой воли"
    }
    {
        en = "A drink to to leave the pangs of your mortality behind. Lasts for the next battle."
        ru = "Глоток — и муки бренной плоти позади. Действует до конца следующей битвы."
    }
    {
        en = "Not affected by non-permanent injuries, new or old"
        ru = "Невосприимчивость к эффектам от ранений, новых и старых"
    }
    {
        en = "No morale check triggered upon allies dying"
        ru = "При гибели соратников не происходит проверки боевого духа"
    }
    {
        en = "No morale check triggered upon losing hitpoints"
        ru = "При потере здоровья не происходит проверки боевого духа"
    }
    {
        en = "Will not cause sickness!"
        ru = "Не вызывает болезни!"
    }
    // FILE: scripts/items/ammo/ph_giant_powder_bag.nut
    {
        en = "Giant Powder Bag"
        ru = "Огромная пороховница"
    }
    {
        en = "A giant bag of black powder, used for arming exotic firearms. Is automatically refilled after each battle if you have enough ammunition."
        ru = "Огромный мешок чёрного пороха для заряжания диковинного огнестрельного оружия. Сам пополняется после каждого боя, если хватает боеприпасов."
    }
    // FILE: scripts/items/ammo/ph_giant_quiver_of_arrows.nut
    {
        en = "Giant Quiver of Arrows"
        ru = "Огромный колчан стрел"
    }
    {
        en = "A giant quiver of arrows, required to use bows of all kinds. Is automatically refilled after each battle if you have enough ammunition."
        ru = "Огромный колчан стрел, без которых не выстрелить ни из какого лука. Сам пополняется после каждого боя, если хватает боеприпасов."
    }
    // FILE: scripts/items/ammo/ph_giant_quiver_of_bolts.nut
    {
        en = "Giant Quiver of Bolts"
        ru = "Огромный колчан болтов"
    }
    {
        en = "A giant quiver of bolts, required to use crossbows. Is automatically refilled after each battle if you have enough ammunition."
        ru = "Огромный колчан болтов, без которых не выстрелить из арбалета. Сам пополняется после каждого боя, если хватает боеприпасов."
    }
    // FILE: scripts/items/armor/legendary/ph_artificer_armor.nut
    {
        en = "Honor"
        ru = "Честь"
    }
    {
        en = "The incredible work of a blind tinker. This ancient armor has been polished, passivated, gilded, and expertly refurbished."
        ru = "Невероятная работа слепого лудильщика. Этот древний доспех отполирован, воронён, позолочен и искусно восстановлен."
    }
    {
        en = "Unaffected by acidic Lindwurm blood"
        ru = "Невосприимчив к кислотной крови линдвурма"
    }
    {
        // text = "Reduces any ranged damage to the body by [color=" + this.Const.UI.Color.NegativeValue + "]-10%[/color]"
        mode = "pattern"
        en = "Reduces any ranged damage to the body by <v:val_tag>"
        ru = "Снижает урон по телу от атак дальнего боя на <v>"
    }
    {
        // text = "Somewhat [color=" + this.Const.UI.Color.NegativeValue + "]more likely[/color] to be attacked"
        mode = "pattern"
        en = "Somewhat <o:tag>more likely<c:tag> to be attacked"
        ru = "Несколько <o>чаще<c> становится целью атак"
    }
    {
        en = "Grants a unique skill when worn with the matching helmet."
        ru = "Даёт особое умение, если надет вместе с парным шлемом."
    }
    // FILE: scripts/items/armor/named/ph_named_adventurers_carapace.nut
    {
        en = "A finely crafted adventurer's carapce armor modified to suit the Gilder's tastes. As always, the result is almost too shiny to sully in battle."
        ru = "Искусно сработанный панцирь искателя приключений, переделанный во вкусе Златоликого. Как всегда, блестит так, что и в бою пачкать жалко."
    }
    {
        en = "Gilded Beetle"
        ru = "Золочёный жук"
    }
    {
        en = "Gilder's Beetle Mail"
        ru = "Жучья броня Златоликого"
    }
    {
        en = "Desert Carapace"
        ru = "Пустынный панцирь"
    }
    {
        en = "Golden Prophet"
        ru = "Золотой пророк"
    }
    {
        en = "Wasteland Wayfinder"
        ru = "Странник пустошей"
    }
    // FILE: scripts/items/armor/ph_adventurers_carapace.nut
    {
        en = "Adventurer's Carapace"
        ru = "Панцирь искателя приключений"
    }
    {
        en = "A fine beetle-like carapce of light scales worn over a thick leather coat worn over a sturdy tunic, reinforced with iron bracers and improved with additional pouches for tools."
        ru = "Добротный панцирь из лёгких чешуек, похожий на жучиный, поверх толстой кожаной куртки и крепкой туники, усиленный железными наручами и снабжённый подсумками для инструментов."
    }
    // FILE: scripts/items/armor_upgrades/legendary/ph_champ_bone_plating_upgrade.nut
    {
        en = "Heavy Bone Plating"
        ru = "Тяжёлые костяные пластины"
    }
    {
        en = "Crafted from surprisingly strong bones, these dense platings make for an ablative armor to be worn ontop of regular armor."
        ru = "Изготовленные из на удивление прочных костей, эти плотные пластины носят поверх обычного доспеха, чтобы они принимали удары на себя."
    }
    {
        en = "A layer of heavy bone plates is attached to this armor."
        ru = "К этому доспеху прикреплён слой тяжёлых костяных пластин."
    }
    {
        en = "Completely absorbs the first two hits of every combat encounter which doesn't ignore armor"
        ru = "Урон от первых двух ударов в бою полностью поглощается пластинами, если только он не нанесён непосредственно по ОЗ"
    }
    // FILE: scripts/items/armor_upgrades/named/ph_named_armor_upgrade.nut
    {
        // return ::MSU.Array.rand(this.m.CreatureNames) + "\'s " + ::MSU.Array.rand(this.m.NameList);
        mode = "pattern"
        en = "<name:str>'s Pelt Mantle"
        ru = "Накидка из шкур <name:t>"
    }
    {
        // return ::MSU.Array.rand(this.m.CreatureNames) + "\'s " + ::MSU.Array.rand(this.m.NameList);
        mode = "pattern"
        en = "<name:str>'s Emerald Scale Mantle"
        ru = "Накидка из изумрудной чешуи <name:t>"
    }
    {
        // return ::MSU.Array.rand(this.m.CreatureNames) + "\'s " + ::MSU.Array.rand(this.m.NameList);
        mode = "pattern"
        en = "<name:str>'s Spidersilk Padding"
        ru = "Подбой из паучьего шёлка <name:t>"
    }
    {
        // return ::MSU.Array.rand(this.m.CreatureNames) + "\'s " + ::MSU.Array.rand(this.m.NameList);
        mode = "pattern"
        en = "<name:str>'s Schrat Liver Paste"
        ru = "Паста из печени лешего <name:t>"
    }
    // en = "randomname"
    // en = "randomtown"
    // en = "<leader>'s <::MSU.Array.rand(this.m.NameList)>"
    // en = "<::MSU.Array.rand(::Const.Strings.KnightNames)>'s <::MSU.Array.rand(this.m.NameList)>"
    // FILE: scripts/items/armor_upgrades/named/ph_named_direwolf_mantle_upgrade.nut
    {
        en = "Pelts taken from terrible albino direwolves, cured and sewn together to be worn as a beast hunter's trophy around the neck. Donning the skin of these beasts turns one into a terrifying figure."
        ru = "Шкуры свирепых лютоволков-альбиносов, выделанные и сшитые в накидку, которую охотник на чудовищ носит на шее как трофей. Облачившись в шкуру этих зверей, обретаешь воистину устрашающий вид."
    }
    {
        en = "A mantle of albino direwolf pelts has been attached to this armor, which transforms the wearer into a terrifying figure."
        ru = "К этому доспеху прикреплена накидка из шкур лютоволков-альбиносов, придающая владельцу устрашающий вид."
    }
    {
        en = "Pelt Mantle"
        ru = "Накидка из шкур"
    }
    // FILE: scripts/items/armor_upgrades/named/ph_named_light_padding_replacement_upgrade.nut
    {
        en = "Crafted from exotic materials, this replacement padding can provide more protection than regular padding and less weight."
        ru = "Этот подбой, созданный из необычных материалов, защищает лучше обычного при меньшем весе."
    }
    {
        en = "This armor has its padding replaced by a lighter and slightly more durable one."
        ru = "Подбой этого доспеха заменён на более лёгкий и чуть более прочный."
    }
    {
        en = "Spidersilk Padding"
        ru = "Подбой из паучьего шёлка"
    }
    {
        // text = "Reduces an armor\'s penalty to Maximum Fatigue by [color=" + this.Const.UI.Color.NegativeValue + "]" + this.m.SpecialModifier +"%[/color]"
        mode = "pattern"
        en = "Reduces an armor's penalty to Maximum Fatigue by <v:val_tag>"
        ru = "Уменьшает штраф к выносливости брони на <v>"
    }
    // FILE: scripts/items/armor_upgrades/named/ph_named_serpent_skin_upgrade.nut
    {
        en = "A mantle crafted from the thin and shimmering scales of desert serpents, especially resistant to heat and flames."
        ru = "Накидка, сделанная из тонкой и блестящей чешуи пустынных змей, особенно устойчива к жаре и пламени."
    }
    {
        en = "A mantle of serpent skin has been attached to this armor, which makes it more resistant to heat and flames."
        ru = "К этому доспеху прикреплена накидка из змеиной кожи, делающая его устойчивее к жаре и пламени."
    }
    {
        en = "Emerald Scale Mantle"
        ru = "Накидка из изумрудной чешуи"
    }
    {
        // text = "Reduces damage from fire and firearms by [color=" + this.Const.UI.Color.NegativeValue + "]33%[/color]"
        mode = "pattern"
        en = "Reduces damage from fire and firearms by <v:val_tag>"
        ru = "Снижает получаемый урон от огня и огнестрельного оружия на <v>"
    }
    // FILE: scripts/items/armor_upgrades/named/ph_twig_liver_mash_upgrade.nut
    {
        en = "A paste made from unhold liver and schrat sprouts, a fouler version of moss milk, but the idea is the same. Coat an armor with it and watch it grow."
        ru = "Паста из печени тролля и побегов лешего — то же моховое молоко, только мерзче. Намажь ею доспех и смотри, как он растёт."
    }
    {
        en = "The inside of this armor has been coated in a liver-sprout slime that requires frequent trimming."
        ru = "Изнутри этот доспех покрыт слизью из печени и побегов, которую приходится часто подстригать."
    }
    {
        en = "Schrat Liver Paste"
        ru = "Паста из печени лешего"
    }
    {
        en = "Removes 1 stack of bleeding per turn, while regrowing."
        ru = "Пока отрастает, снимает 1 уровень кровотечения за ход."
    }
    {
        // text = "Stores growth based on " + this.m.SpecialModifier + "% of hitpoint damage received and regrows up to " + this.m.ConditionModifier + " armor each turn.",
        mode = "pattern"
        en = "Stores growth based on <p:int>% of hitpoint damage received and regrows up to <a:int> armor each turn."
        ru = "Копит рост в размере <p>% от полученного урона по ОЗ и каждый ход отращивает до <a> ед. прочности доспеха."
    }
    {
        // local msg = "'s armor has regrown " + regen + " durability";
        mode = "pattern"
        en = "'s armor has regrown <regen:int> durability"
        ru = ": доспех отрастил <regen> ед. прочности"
    }
    {
        en = " and a bleeding wound has been sealed (-1 bleed stack)."
        ru = " и закрылась кровоточащая рана (-1 уровень кровотечения)."
    }
    {
        // this.Tactical.EventLog.log(this.Const.UI.getColorizedEntityName(actor) + " heals for " + healthAdded + " points");
        mode = "pattern"
        en = "<actor:str_tag> heals for <hp:int> points"
        ru = "<actor> восстанавливает <hp> ОЗ"
    }
    // FILE: scripts/items/helmets/legendary/ph_artificer_helm.nut
    {
        en = "Judgement"
        ru = "Правосудие"
    }
    {
        en = "A somehwat ostentatious ancient helm that has been masterfully restored and augmented with padding, mask, and a garish plume."
        ru = "Несколько вычурный древний шлем, мастерски восстановленный и дополненный подбивкой, маской и кричащим плюмажем."
    }
    {
        // text = "This character is [color=" + this.Const.UI.Color.PositiveValue + "]immune[/color] to Daze"
        mode = "pattern"
        en = "This character is <o:tag>immune<c:tag> to Daze"
        ru = "Персонаж <o>невосприимчив<c> к состоянию \'Выбит дух\'"
    }
    {
        // text = "Reduces any ranged damage to the head by [color=" + this.Const.UI.Color.NegativeValue + "]-10%[/color]"
        mode = "pattern"
        en = "Reduces any ranged damage to the head by <v:val_tag>"
        ru = "Снижает урон по голове от атак дальнего боя на <v>"
    }
    {
        en = "Grants a unique skill when worn with the matching armor."
        ru = "Даёт особое умение, если надет вместе с парным доспехом."
    }
    // FILE: scripts/items/helmets/named/ph_named_adventurers_headgear.nut
    {
        en = "A gilded beaked helmet worn only by the highest ranking anatomists in the southern city states."
        ru = "Позолоченный клювастый шлем, который носят лишь высшие чины среди анатомов южных городов-государств."
    }
    {
        en = "Mask of the Vizier"
        ru = "Маска визиря"
    }
    {
        en = "Gilder's Messenger"
        ru = "Вестник Златоликого"
    }
    {
        en = "Gilded Headgear"
        ru = "Золочёный шлем"
    }
    {
        en = "Gilded Buzzard"
        ru = "Золочёный стервятник"
    }
    {
        en = "Helm of the Corpse Eater"
        ru = "Шлем трупоеда"
    }
    {
        en = "Sun Searcher"
        ru = "Искатель солнца"
    }
    {
        // text = "Only take [color=" + this.Const.UI.Color.PositiveValue + "]50%[/color] of damage inflicted by harmful miasmas"
        mode = "pattern"
        en = "Only take <v:val_tag> of damage inflicted by harmful miasmas"
        ru = "Получает лишь <v> урона, наносимого ядовитыми миазмами"
    }
    // FILE: scripts/items/helmets/named/ph_named_ancient_diadem.nut
    {
        en = "A rather ostentatious piece of headgear once worn by an Ancient Priest."
        ru = "Весьма вычурный головной убор, который некогда носил древний жрец."
    }
    {
        en = "Diadem"
        ru = "Обруч"
    }
    {
        en = "Crown"
        ru = "Венец"
    }
    {
        en = "Coronet"
        ru = "Ободок"
    }
    {
        // return ::MSU.Array.rand(::Const.Strings.AncientDeadNames) + "\'s " + ::MSU.Array.rand(this.m.NameList);
        mode = "pattern"
        en = "<name:str>'s Diadem"
        ru = "Обруч <name:t>"
    }
    {
        // return ::MSU.Array.rand(::Const.Strings.AncientDeadNames) + "\'s " + ::MSU.Array.rand(this.m.NameList);
        mode = "pattern"
        en = "<name:str>'s Crown"
        ru = "Венец <name:t>"
    }
    {
        // return ::MSU.Array.rand(::Const.Strings.AncientDeadNames) + "\'s " + ::MSU.Array.rand(this.m.NameList);
        mode = "pattern"
        en = "<name:str>'s Coronet"
        ru = "Ободок <name:t>"
    }
    // FILE: scripts/items/helmets/ph_adventurers_headgear.nut
    {
        en = "Adventurer's Headgear"
        ru = "Шлем искателя приключений"
    }
    {
        en = "A flat-topped metal helmet with a distinctive, bird-like faceplate filled with herbs to ward away sickness and disease."
        ru = "Металлический шлем с плоским верхом и приметной птичьей личиной, набитой травами, чтобы отгонять хвори и заразу."
    }
    // FILE: scripts/items/loot/ph_ancient_tome_item.nut
    {
        en = "Ancient Tome of Unkown Lore"
        ru = "Древний фолиант неведомых знаний"
    }
    {
        en = "Research Note #171: An ancient tome filled with as of yet indecipherable writings and inscrutable diagrams. One can only wonder on its contents. Personal journal of some long dead librarian? A favored storybook? Or perhaps the records of a lost civilization?"
        ru = "Заметка исследователя 171: древний фолиант, полный пока не расшифрованных записей и непостижимых схем. Остаётся лишь гадать о его содержании. Личный дневник давно почившего библиотекаря? Любимая книжка сказок? Или, быть может, летопись сгинувшей цивилизации?"
    }
    // FILE: scripts/items/loot/ph_bros_coin_00_item.nut
    {
        en = "Contract"
        ru = "Контракт"
    }
    {
        en = "Nobody"
        ru = "Никто"
    }
    {
        en = "A mercenary's contract.. freshly signed.."
        ru = "Контракт наёмника.. только что подписан.."
    }
    {
        // return this.m.BrothersName + "\'s " + this.m.Name;
        mode = "pattern"
        en = "<name:str>'s Contract"
        ru = "Контракт <name>"
    }
    {
        // return this.m.BrothersName + "\'s " + this.m.Name;
        mode = "pattern"
        en = "<name:str>'s (Un)Lucky Copper"
        ru = "(Не)счастливый медяк <name>"
    }
    {
        // return this.m.BrothersName + "\'s " + this.m.Name;
        mode = "pattern"
        en = "<name:str>'s Lucky Silver"
        ru = "Счастливый серебряк <name>"
    }
    {
        // return this.m.BrothersName + "\'s " + this.m.Name;
        mode = "pattern"
        en = "<name:str>'s Gold Coin"
        ru = "Золотая монета <name>"
    }
    {
        // return this.m.BrothersName + "\'s " + this.m.Name;
        mode = "pattern"
        en = "<name:str>'s Favorite Spoon"
        ru = "Любимая ложка <name>"
    }
    {
        // return this.m.BrothersName + "\'s " + this.m.Name;
        mode = "pattern"
        en = "<name:str>'s Davkul's Favor"
        ru = "Милость Давкула <name>"
    }
    {
        // this.m.Description = "Barely knew " + this.m.BrothersName + ".";
        mode = "pattern"
        en = "Barely knew <name:str>."
        ru = "<name>? Едва его знали."
    }
    {
        // this.m.Description = this.m.BrothersName + " wasn't with the company very long.";
        mode = "pattern"
        en = "<name:str> wasn't with the company very long."
        ru = "<name> недолго пробыл в отряде."
    }
    {
        // this.m.Description = this.m.BrothersName + " just wasn't cut out for mercenary life.";
        mode = "pattern"
        en = "<name:str> just wasn't cut out for mercenary life."
        ru = "<name> просто не был создан для жизни наёмника."
    }
    {
        // this.m.Description = this.m.BrothersName + "'s contract.. the ink's still wet..";
        mode = "pattern"
        en = "<name:str>'s contract.. the ink's still wet.."
        ru = "<name> подписал контракт.. чернила ещё не высохли.."
    }
    {
        // this.m.Description = this.m.BrothersName + " kept a copy of his contract in his pocket. Guess he had to remind himself why he here.";
        mode = "pattern"
        en = "<name:str> kept a copy of his contract in his pocket. Guess he had to remind himself why he here."
        ru = "<name> носил копию контракта в кармане. Видать, напоминал себе, зачем он здесь."
    }
    // FILE: scripts/items/loot/ph_bros_coin_01_item.nut
    {
        en = "(Un)Lucky Copper"
        ru = "(Не)счастливый медяк"
    }
    {
        en = "A single copper coin."
        ru = "Одна медная монета."
    }
    {
        // this.m.Description = "The first copper " + this.m.BrothersName + " earned as a mercenary.";
        mode = "pattern"
        en = "The first copper <name:str> earned as a mercenary."
        ru = "Первый медяк, что <name> заработал наёмником."
    }
    {
        // this.m.Description = this.m.BrothersName + " was given this coin by his parents when he left home.";
        mode = "pattern"
        en = "<name:str> was given this coin by his parents when he left home."
        ru = "Эту монету <name> получил от родителей, когда уходил из дома."
    }
    {
        // this.m.Description = this.m.BrothersName + " always kept this coin in his left boot. Fark knows how he walked on it.";
        mode = "pattern"
        en = "<name:str> always kept this coin in his left boot. Fark knows how he walked on it."
        ru = "<name> всегда держал эту монету в левом сапоге. Чёрт его знает, как он с ней ходил."
    }
    {
        // this.m.Description = "A single copper that was found next to " + this.m.BrothersName + "\'s body after the battle.";
        mode = "pattern"
        en = "A single copper that was found next to <name:str>'s body after the battle."
        ru = "Этот медяк нашли после боя рядом с телом. Там, где пал <name>."
    }
    // FILE: scripts/items/loot/ph_bros_coin_02_item.nut
    {
        en = "Lucky Silver"
        ru = "Счастливый серебряк"
    }
    {
        en = "A single silver coin."
        ru = "Одна серебряная монета."
    }
    {
        // this.m.Description = this.m.BrothersName + " was going to give it to his first born.. Now he never will.";
        mode = "pattern"
        en = "<name:str> was going to give it to his first born.. Now he never will."
        ru = "<name> хотел отдать её своему первенцу.. Теперь уже не отдаст."
    }
    {
        // this.m.Description = "A fortune teller once told " + this.m.BrothersName + " to always keep it with him. Not sure it helped.";
        mode = "pattern"
        en = "A fortune teller once told <name:str> to always keep it with him. Not sure it helped."
        ru = "Гадалка как-то велела, чтобы <name> всегда носил её при себе. Не похоже, чтобы помогло."
    }
    // FILE: scripts/items/loot/ph_bros_coin_03_item.nut
    {
        en = "Gold Coin"
        ru = "Золотая монета"
    }
    {
        en = "A single gold coin."
        ru = "Одна золотая монета."
    }
    {
        // this.m.Description = this.m.BrothersName + " said it was the last coin he won in a tourney. Still dreamed of he old life. He did."
        mode = "pattern"
        en = "<name:str> said it was the last coin he won in a tourney. Still dreamed of he old life. He did."
        ru = "<name> говорил, что это последняя монета, выигранная им на турнире. Всё мечтал о прежней жизни. Правда мечтал."
    }
    {
        // this.m.Description = this.m.BrothersName + " said he found it layin on the ground. Someone musta had a hole in his pocket. Cheeky bastard."
        mode = "pattern"
        en = "<name:str> said he found it layin on the ground. Someone musta had a hole in his pocket. Cheeky bastard."
        ru = "<name> говорил, что нашёл её на земле. У кого-то, видать, карман прохудился. Вот наглец."
    }
    {
        // this.m.Description = "Said he won in a game of cards. Reckon he cheated. " + this.m.BrothersName + " was a good cheater."
        mode = "pattern"
        en = "Said he won in a game of cards. Reckon he cheated. <name:str> was a good cheater."
        ru = "Говорил, что выиграл в карты. Небось, жульничал. <name> был знатным жуликом."
    }
    {
        // this.m.Description = this.m.BrothersName + " won it in the arena. Damn proud of it he was."
        mode = "pattern"
        en = "<name:str> won it in the arena. Damn proud of it he was."
        ru = "<name> выиграл её на арене. Чертовски этим гордился."
    }
    {
        // this.m.Description = "It took " + this.m.BrothersName + " months to save up the crowns for this.. Dammit.";
        mode = "pattern"
        en = "It took <name:str> months to save up the crowns for this.. Dammit."
        ru = "<name> месяцами копил на неё кроны.. Проклятье."
    }
    // FILE: scripts/items/loot/ph_bros_coin_04_item.nut
    {
        en = "Favorite Spoon"
        ru = "Любимая ложка"
    }
    {
        en = "A large bent silver spoon."
        ru = "Большая гнутая серебряная ложка."
    }
    {
        // this.m.Description = this.m.BrothersName + " ate everything with a spoon. Even dirt. He was a good brother.";
        mode = "pattern"
        en = "<name:str> ate everything with a spoon. Even dirt. He was a good brother."
        ru = "<name> всё ел ложкой. Даже грязь. Хороший был брат."
    }
    {
        // this.m.Description = "We still put it next to the fire when we stop to eat. " + this.m.BrothersName + " always liked when we stopped to eat.";
        mode = "pattern"
        en = "We still put it next to the fire when we stop to eat. <name:str> always liked when we stopped to eat."
        ru = "Мы до сих пор кладём её у костра, когда садимся поесть. <name> всегда любил, когда мы садились поесть."
    }
    {
        // this.m.Description = "It's all we've got left of " + this.m.BrothersName + ".. this and the memories.";
        mode = "pattern"
        en = "It's all we've got left of <name:str>.. this and the memories."
        ru = "<name>.. Только это от него и осталось, это да воспоминания."
    }
    // FILE: scripts/items/loot/ph_davkuls_favor.nut
    {
        en = "Davkul's Favor"
        ru = "Милость Давкула"
    }
    {
        en = "What the fark?"
        ru = "Какого чёрта?"
    }
    {
        // this.m.Description = this.m.BrothersName + " was strong with Davkul. This terrible gift from Davkul must be used in accordance with his will."
        mode = "pattern"
        en = "<name:str> was strong with Davkul. This terrible gift from Davkul must be used in accordance with his will."
        ru = "<name> был силён милостью Давкула. Этим страшным даром Давкула должно распорядиться согласно его воле."
    }
    {
        // this.m.Description = "It was found on " + this.m.BrothersName + "'s withered body after he fell in battle. His bloody death was Davkul's will. Another will be his chosen."
        mode = "pattern"
        en = "It was found on <name:str>'s withered body after he fell in battle. His bloody death was Davkul's will. Another will be his chosen."
        ru = "Это нашли на иссохшем теле, когда <name> пал в бою. Его кровавая смерть была волей Давкула. Избранным станет другой."
    }
    // FILE: scripts/items/loot/ph_skele_jewelry_item.nut
    {
        en = "Ruined Ancient Jewelry"
        ru = "Попорченные древние украшения"
    }
    {
        en = "Research Note #509: By all appearances the ancients possessed an abundance of jewelry. A great deal of their society must have necessarily been focused on its manufacture. For near every ancient corpse is draped in some finery or another. With such obsessions did they neglect to provide for the regular obligations and necessities of life? Is this the hubris that felled their empire?"
        ru = "Заметка исследователя 509: судя по всему, украшений у древних было в изобилии. Немалая часть их общества, должно быть, только их и изготавливала. Ведь почти на каждом древнем трупе висит та или иная побрякушка. Не забросили ли они, одержимые этим, обычные обязанности и насущные нужды? Не эта ли гордыня погубила их империю?"
    }
    // FILE: scripts/items/misc/anatomist/pandora/ph_inc_alp_potion_item.nut
    {
        en = "Incomplete Nightking's Draft"
        ru = "Незавершённая вытяжка владыки ночи"
    }
    // FILE: scripts/items/misc/anatomist/pandora/ph_inc_ancient_priest_potion_item.nut
    {
        en = "Incomplete Dastard's Valor"
        ru = "Незавершённая доблесть труса"
    }
    // FILE: scripts/items/misc/anatomist/pandora/ph_inc_direwolf_potion_item.nut
    {
        en = "Incomplete Potion of Blade Dancing"
        ru = "Незавершённое зелье танца клинков"
    }
    // FILE: scripts/items/misc/anatomist/pandora/ph_inc_fallen_hero_potion_item.nut
    {
        en = "Incomplete Elixir of Perseverance"
        ru = "Незавершённый эликсир настойчивости"
    }
    // FILE: scripts/items/misc/anatomist/pandora/ph_inc_geist_potion_item.nut
    {
        en = "Incomplete Deadman's Drink"
        ru = "Незавершённая выпивка мертвеца"
    }
    // FILE: scripts/items/misc/anatomist/pandora/ph_inc_goblin_grunt_potion_item.nut
    {
        en = "Incomplete Potion of Fleetfoot"
        ru = "Незавершённое зелье стремительности"
    }
    // FILE: scripts/items/misc/anatomist/pandora/ph_inc_goblin_overseer_potion_item.nut
    {
        en = "Incomplete Deadeye's Draught"
        ru = "Незавершённое варево меткого глаза"
    }
    // FILE: scripts/items/misc/anatomist/pandora/ph_inc_goblin_shaman_potion_item.nut
    {
        en = "Incomplete Greasejar Potion"
        ru = "Незавершённое зелье маслянистости"
    }
    // FILE: scripts/items/misc/anatomist/pandora/ph_inc_grand_diviner_potion_item.nut
    {
        en = "Incomplete Elixir of Enlightenment"
        ru = "Незавершённый эликсир просветления"
    }
    // FILE: scripts/items/misc/anatomist/pandora/ph_inc_greater_flesh_golem_potion_item.nut
    {
        en = "Incomplete Potion of Progress"
        ru = "Незавершённое зелье совершенствования"
    }
    // FILE: scripts/items/misc/anatomist/pandora/ph_inc_hexe_potion_item.nut
    {
        en = "Incomplete Potion of Malevolence"
        ru = "Незавершённое зелье зловредности"
    }
    // FILE: scripts/items/misc/anatomist/pandora/ph_inc_honor_guard_potion_item.nut
    {
        en = "Incomplete Elixir of Boneflesh"
        ru = "Незавершённый эликсир окостенелой плоти"
    }
    // FILE: scripts/items/misc/anatomist/pandora/ph_inc_hyena_potion_item.nut
    {
        en = "Incomplete Bloodgate Brew"
        ru = "Незавершённый напиток кровавых врат"
    }
    // FILE: scripts/items/misc/anatomist/pandora/ph_inc_ifrit_potion_item.nut
    {
        en = "Incomplete Potion of Stoneskin"
        ru = "Незавершённое зелье каменной кожи"
    }
    // FILE: scripts/items/misc/anatomist/pandora/ph_inc_ijirok_potion_item.nut
    {
        en = "Incomplete Elixir of the Mad God"
        ru = "Незавершённый эликсир безумного бога"
    }
    // FILE: scripts/items/misc/anatomist/pandora/ph_inc_kraken_potion_item.nut
    {
        en = "Incomplete Bog King's Draught"
        ru = "Незавершённое варево болотного владыки"
    }
    // FILE: scripts/items/misc/anatomist/pandora/ph_inc_lesser_flesh_golem_potion_item.nut
    {
        en = "Incomplete Potion of Change"
        ru = "Незавершённое зелье изменения"
    }
    // FILE: scripts/items/misc/anatomist/pandora/ph_inc_lindwurm_potion_item.nut
    {
        en = "Incomplete Tincture of Emberblood"
        ru = "Незавершённая микстура жгучей плоти"
    }
    // FILE: scripts/items/misc/anatomist/pandora/ph_inc_lorekeeper_potion_item.nut
    {
        en = "Incomplete Potion of Inner Sanctum"
        ru = "Незавершённое зелье внутренней филактерии"
    }
    // FILE: scripts/items/misc/anatomist/pandora/ph_inc_nachzehrer_potion_item.nut
    {
        en = "Incomplete Potion of Flesh Knitting"
        ru = "Незавершённое зелье сращения плоти"
    }
    // FILE: scripts/items/misc/anatomist/pandora/ph_inc_necromancer_potion_item.nut
    {
        en = "Incomplete King in Chains"
        ru = "Незавершённый Король цепей"
    }
    // FILE: scripts/items/misc/anatomist/pandora/ph_inc_necrosavant_potion_item.nut
    {
        en = "Incomplete Potion of the Nightstalker"
        ru = "Незавершённое зелье ночного охотника"
    }
    // FILE: scripts/items/misc/anatomist/pandora/ph_inc_orc_berserker_potion_item.nut
    {
        en = "Incomplete Rose Philter"
        ru = "Незавершённое багряное снадобье"
    }
    // FILE: scripts/items/misc/anatomist/pandora/ph_inc_orc_warlord_potion_item.nut
    {
        en = "Incomplete Font of Strength"
        ru = "Незавершённый источник силы"
    }
    // FILE: scripts/items/misc/anatomist/pandora/ph_inc_orc_warrior_potion_item.nut
    {
        en = "Incomplete Ironhead Potion"
        ru = "Незавершённое зелье твердолобости"
    }
    // FILE: scripts/items/misc/anatomist/pandora/ph_inc_orc_young_potion_item.nut
    {
        en = "Incomplete Kineticist's Draft"
        ru = "Незавершённый отвар могущества"
    }
    // FILE: scripts/items/misc/anatomist/pandora/ph_inc_ph_conqueror_potion_item.nut
    {
        en = "Incomplete Skulltaker's Essence"
        ru = "Незавершённая эссенция собирателя черепов"
    }
    // FILE: scripts/items/misc/anatomist/pandora/ph_inc_rachegeist_potion_item.nut
    {
        en = "Incomplete Knife Edge Potion"
        ru = "Незавершённое зелье кромки лезвия"
    }
    // FILE: scripts/items/misc/anatomist/pandora/ph_inc_schrat_potion_item.nut
    {
        en = "Incomplete Godtree Roots"
        ru = "Незавершённое варево из корней богодрева"
    }
    // FILE: scripts/items/misc/anatomist/pandora/ph_inc_serpent_potion_item.nut
    {
        en = "Incomplete Quickfang Potion"
        ru = "Незавершённое зелье быстрых клыков"
    }
    // FILE: scripts/items/misc/anatomist/pandora/ph_inc_skeleton_warrior_potion_item.nut
    {
        en = "Incomplete Potion of the Sleepless"
        ru = "Незавершённое зелье бессонных"
    }
    // FILE: scripts/items/misc/anatomist/pandora/ph_inc_unhold_potion_item.nut
    {
        en = "Incomplete Fool's Treasure Potion"
        ru = "Незавершённое зелье золота дураков"
    }
    // FILE: scripts/items/misc/anatomist/pandora/ph_inc_webknecht_potion_item.nut
    {
        en = "Incomplete Venomblood Potion"
        ru = "Незавершённое зелье ядовитой крови"
    }
    // FILE: scripts/items/misc/anatomist/pandora/ph_inc_wiederganger_potion_item.nut
    {
        en = "Incomplete Potion of Leather Skin"
        ru = "Незавершённое зелье второй кожи"
    }
    // FILE: scripts/items/misc/anatomist/pandora/ph_incomplete_anatomist_potion_item.nut
    {
        en = "This incomplete concoction presents the possibility of future miracles that continue the expansion of the horizon of scientific achievement."
        ru = "Эта незавершённая смесь сулит грядущие чудеса, что и дальше будут раздвигать горизонты научных свершений."
    }
    // FILE: scripts/items/misc/anatomist/ph_conqueror_potion_item.nut
    {
        en = "Skulltaker's Essence"
        ru = "Эссенция собирателя черепов"
    }
    {
        en = "This rather dangerous tincture contains a distillate extracted from the bones of an ancient emporer. Those who imbibe this concentrated extract will find themselves driven to conquest, domination, ...and to the collecting of skulls for their throne..."
        ru = "Эта довольно опасная настойка содержит дистиллят, извлечённый из костей древнего императора. Испивший эту крепкую вытяжку ощутит неодолимую тягу к завоеваниям, господству... и к сбору черепов для своего трона..."
    }
    {
        en = "+7% chance to hit the head. +21% chance to decapitate with any weapon."
        ru = "+7% к шансу попасть в голову. +21% к шансу обезглавить любым оружием."
    }
    // FILE: scripts/items/misc/anatomist/ph_unknown_potion_item.nut
    {
        en = "Experimental Potion"
        ru = "Экспериментальное зелье"
    }
    {
        en = "Will cause an unknown anatomical mutation. Rare. Profound. Unpredictable."
        ru = "Вызывает неизвестную анатомическую мутацию. Редкую. Глубокую. Непредсказуемую."
    }
    // en = "effects.<entry[1]>"
    // FILE: scripts/items/misc/ph_alp_eye_item.nut
    {
        en = "Dreaming Eye"
        ru = "Грезящий глаз"
    }
    {
        en = "Research Note #2492 - A most fascinating creature, the alp is said to see using a secret third eye, like this particularly fine specimen. There is however, the oft neglected detail that alp bodies are covered in a variety of soft 'horns' that I surmise must serve a similar function as a cat's whiskers."
        ru = "Заметка исследователя 2492 — удивительнейшее создание: говорят, альп видит тайным третьим глазом, вроде этого на редкость прекрасного образца. Однако часто упускают из виду, что тела альпов покрыты множеством мягких 'рожек', которые, как я полагаю, служат той же цели, что и кошачьи усы."
    }
    // FILE: scripts/items/misc/ph_broken_net.nut
    {
        en = "Broken Net"
        ru = "Порванная сеть"
    }
    {
        en = "A broken net. Can be fixed or scrapped."
        ru = "Порванная сеть. Можно починить или разобрать."
    }
    // FILE: scripts/items/misc/ph_generic_sample_item.nut
    {
        en = "Inferior Research Sample"
        ru = "Негодный образец"
    }
    {
        en = "Research Note #42: Another of the plethora of poorly collected and inadaquately preserved research samples. And, yet there may still be secrets of profound and terrible importance slowly decaying inside this jar."
        ru = "Заметка исследователя 42: очередной из множества кое-как собранных и плохо сохранённых образцов. И всё же в этой банке, быть может, медленно разлагаются тайны глубокой и страшной важности."
    }
    // FILE: scripts/items/misc/ph_ghost_blood_item.nut
    {
        en = "Ectoplasm"
        ru = "Эктоплазма"
    }
    {
        en = "Research Note #1537 - By what process do ethereal vapors or geist 'flesh' become denatured into this gelatinous blood-like substance? If one could reverse this process a man could walk through walls!"
        ru = "Заметка исследователя 1537 — как эфирные испарения или 'плоть' призрака превращаются в это студенистое, похожее на кровь вещество? Обратив этот процесс, человек смог бы ходить сквозь стены!"
    }
    // FILE: scripts/items/misc/ph_ghoul_brain_item.nut
    {
        en = "Nachzehrer Brain (unusual hue)"
        ru = "Мозг нахцерера (необычного оттенка)"
    }
    {
        en = "Research Note #1842-B: This particular brain is slightly remarkable for its unusual color, however, this particular quirk elucidates little."
        ru = "Заметка исследователя 1842-B: этот мозг слегка примечателен своим необычным цветом, однако сия причуда мало что проясняет."
    }
    // FILE: scripts/items/misc/ph_ghoul_guts_item.nut
    {
        en = "Nachzehrer Guts"
        ru = "Кишки нахцерера"
    }
    {
        en = "Research Note #1842: What allows the insatiable ghouls to grow so rapidly? Swallow men whole? And, how does one extract the answers from this mass of foul festering filth?"
        ru = "Заметка исследователя 1842: что позволяет ненасытным нахцерерам так быстро расти? И глотать людей целиком? И как извлечь ответы из этой массы мерзкой гниющей дряни?"
    }
    // FILE: scripts/items/misc/ph_goblin_champ_ear_item.nut
    {
        en = "Goblin Champion's Ear"
        ru = "Ухо гоблина-чемпиона"
    }
    {
        en = "Research Note #1860: Largely identical to samples retrieved from lesser goblins. No great differences in physiology. Cheap jewelry does little to improve its scientific or market value."
        ru = "Заметка исследователя 1860: почти не отличается от образцов, взятых у гоблинов попроще. Существенных различий в строении нет. Дешёвые украшения мало прибавляют ему научной или рыночной ценности."
    }
    // FILE: scripts/items/misc/ph_goblin_fetish_item.nut
    {
        en = "Shaman's Fetish"
        ru = "Фетиш шамана"
    }
    {
        en = "Research Note #1954: Greenfolk Shaman's oft exhibit a proclivity for all manner of strange unexplained abilities the lay folk refer to as 'magic'. Their bodies and personal effects must hold some clues as to the nature of their uncanny abilities. What purpose does the fetish serve? Also, our inability to procure a fully intact fetish is a curious detail in itself."
        ru = "Заметка исследователя 1954: шаманы зеленокожих частенько выказывают всяческие странные необъяснимые способности, которые простой люд зовёт 'магией'. Их тела и личные вещи должны хранить подсказки о природе этих жутких способностей. Зачем нужен фетиш? Любопытно и то, что нам никак не удаётся добыть хоть один целый фетиш."
    }
    // FILE: scripts/items/misc/ph_hexe_head_item.nut
    {
        en = "Hexe Head (shaved)"
        ru = "Голова ведьмы (бритая)"
    }
    {
        en = "Research Note #2078 - in a florid cursive sccrawl: One hexe head. Hair shorn off; still frightens superstisious folk - alas research requires funding. Prelimenary measures within human parameters. Question: If hexe magic is in the brain, is it safe to cut the skull? Unknown."
        ru = "Заметка исследователя 2078, витиеватыми каракулями: одна голова ведьмы. Волосы сбриты; суеверный люд всё равно пугается — увы, исследованиям нужны деньги. Предварительные замеры в пределах человеческих. Вопрос: если ведьмина магия в мозге, безопасно ли вскрывать череп? Неизвестно."
    }
    // FILE: scripts/items/misc/ph_hyena_gland_item.nut
    {
        en = "Hyenal Gland"
        ru = "Гиенья железа"
    }
    {
        en = "Research Note #1992-W: The enlarged & discolored adrenal gland of a particularly terrible direwolf specimen. If one could reduce the size of these glands, perhaps a less irascible direwolf might be created?"
        ru = "Заметка исследователя 1992-W: увеличенный и обесцвеченный надпочечник особо жуткого лютоволка. Если уменьшить эти железы, быть может, удастся вывести лютоволка посговорчивее?"
    }
    {
        en = "Research Note #1992-H: The presumed adrenal gland of a southern hyena that bares a remarkable sembalace to that of the northen direwolf. Are these species perhaps realted? Was there once a terrible dire-hyena-wolf that sired them both?"
        ru = "Заметка исследователя 1992-H: предположительно надпочечник южной гиены, на диво схожий с надпочечником северного лютоволка. Не родня ли эти виды? Не было ли некогда жуткого гиено-лютоволка, от которого пошли оба?"
    }
    // FILE: scripts/items/misc/ph_orc_head_item.nut
    {
        en = "Orc Head"
        ru = "Голова орка"
    }
    {
        en = "Research Note #590: If one could somehow grant life or perhaps even undeath to a severed head would it still retain its secrets? Or, when the spark of life flees the body does it extract our truths as well as our being? The undead do seem to wholly lack intelligence and exhibit only the faintest will, most likely instilled by the master that granted them undeath. Erm. One Orc head. Largely intact, with a forehead hard as plate."
        ru = "Заметка исследователя 590: если бы отрубленной голове удалось даровать жизнь или хотя бы нежизнь, сохранила бы она свои тайны? Или искра жизни, покидая тело, уносит с собой не только наше существо, но и наши истины? Нежить и впрямь, похоже, начисто лишена разума и выказывает лишь слабейшую волю, скорее всего вложенную хозяином, что даровал ей нежизнь. Кхм. Одна голова орка. Почти целая, лоб твёрдый, как латы."
    }
    // FILE: scripts/items/misc/ph_sand_jar_item.nut
    {
        en = "Jar of 'Dead' Sand"
        ru = "Банка 'мёртвого' песка"
    }
    {
        en = "Research Note #2180 - How does unlife beget life? And, how again does it lose it? Is the spark of life so fragile that through the meanest force one may extinguish it even in so sturdy and unliving of a vessel?"
        ru = "Заметка исследователя 2180 - Как не-жизнь порождает жизнь? И как она снова её теряет? Неужели искра жизни столь хрупка, что даже ничтожнейшая сила способна погасить её в столь прочном и неживом сосуде?"
    }
    // FILE: scripts/items/misc/ph_schrat_sprouts_item.nut
    {
        en = "Schrat Roots"
        ru = "Корни лешего"
    }
    {
        en = "Research Note #2782: How have schrat crossed the line between plant and animal? Or, perhaps, one should consider a more mundane line of inquiry? Roots? Rhizomes? Neither? Are these tendrils edible? A Schrat could provide a near endless supply of this ruffage..."
        ru = "Заметка исследователя 2782: Как лешие перешли черту между растением и животным? Или, быть может, стоит задаться вопросом попроще? Корни? Корневища? Ни то, ни другое? Съедобны ли эти побеги? Леший мог бы снабжать нас этим грубым кормом почти без конца..."
    }
    // FILE: scripts/items/misc/ph_skele_clavicle_item.nut
    {
        en = "Sturdy Ancient Clavicle"
        ru = "Крепкая древняя ключица"
    }
    {
        en = "Research Note #2935: Despite their advanced age which should have rendered them into dust and fertilizer, the bones of the Ancient Dead are unfathomably sturdy. If one we could grant such prowess to men; they would be as lesser gods with bones of stone and iron."
        ru = "Заметка исследователя 2935: Несмотря на почтенный возраст, который давно должен был обратить их в прах и удобрение, кости древних мертвецов непостижимо крепки. Если бы мы могли даровать такую мощь людям, они стали бы младшими богами с костями из камня и железа."
    }
    // FILE: scripts/items/misc/ph_skele_skull_item.nut
    {
        en = "Ancient Skull (intact)"
        ru = "Древний череп (целый)"
    }
    {
        en = "Research Note #1909: The fully intact skull of an Ancient Dead of some regard. What secrets did this vessel once hold? What great ideas and lost technologies could be rediscovered if one could interrogate these wisened dead? Does such great knowledge leave any indelible marks or energies behind that we may yet still extract?"
        ru = "Заметка исследователя 1909: Совершенно целый череп одного из древних мертвецов, и не из последних. Какие тайны некогда хранил этот сосуд? Какие великие идеи и утраченные знания можно было бы открыть заново, если бы удалось допросить этих премудрых мертвецов? Оставляет ли столь великое знание неизгладимые следы или силы, которые мы ещё сумеем извлечь?"
    }
    // FILE: scripts/items/misc/ph_skele_sternum_item.nut
    {
        en = "Ancient Sternum with Ribs"
        ru = "Древняя грудина с рёбрами"
    }
    {
        en = "Research Note #2766: The Ancient Dead lack flesh to wound. Strikes that should pierce them find no flesh to bite and are turned aside by their unnaturally sturdy bones. A man with such ribs would alas still bleed, however, this inner armor would still as such protect and limit mortal wounds to his most vital organs."
        ru = "Заметка исследователя 2766: У древних мертвецов нет плоти, которую можно ранить. Удары, что должны пронзить их, не находят плоти и отскакивают от их неестественно крепких костей. Человек с такими рёбрами, увы, всё равно истекал бы кровью, однако эта внутренняя броня всё же защитила бы его самые важные органы и уберегла от смертельных ран."
    }
    // FILE: scripts/items/misc/ph_snake_scales_item.nut
    {
        en = "Verdant Scales"
        ru = "Изумрудная чешуя"
    }
    {
        en = "Research Note #657: Serpents are a cylindrical vessel of dense muscle surrounding a disgestive tract and covered in a layer of natural chainmail. One might expect a serpent clad in armor thus to be as slow as the perverbial snail who carries a house upon his back, but the coiled muscles of a serpent propel its strikes with speed surpassing that of any man."
        ru = "Заметка исследователя 657: Аспид - это цилиндрический сосуд из плотных мышц вокруг пищеварительного тракта, покрытый слоем природной кольчуги. Можно было бы ожидать, что закованный в такую броню аспид будет медлителен, как пресловутая улитка, что носит дом на спине, однако свитые кольцами мышцы бросают аспида в атаку быстрее, чем ударит любой человек."
    }
    // FILE: scripts/items/misc/ph_spider_eyes_item.nut
    {
        en = "'Preserved' Spider Eyes"
        ru = "'Законсервированные' паучьи глаза"
    }
    {
        en = "Research Note #2416: A simultaneous analysis the properties of the blood, venom, and eyes of these fascinating arachnids could uncover both the nature of their excellent vision and new preservation techniques for organic matter... Alas, both are unlikely as the mixture is steadily disolving into a simple verdant slime."
        ru = "Заметка исследователя 2416: Совместный анализ свойств крови, яда и глаз этих удивительных паукообразных мог бы раскрыть и природу их превосходного зрения, и новые способы сохранения органики... Увы, и то и другое маловероятно: смесь неуклонно растворяется в обычную зелёную слизь."
    }
    // FILE: scripts/items/misc/ph_spider_gland_item.nut
    {
        en = "Unusual Poison Gland"
        ru = "Необычная ядовитая железа"
    }
    {
        en = "Research Note #2416G: The auxillary poison gland of a mutant Webknecht. This gland is unique in both color and poison. Why would a Webknecht require such potent venom? Perhaps its progeny one day cannibalize its own kin?"
        ru = "Заметка исследователя 2416G: Добавочная ядовитая железа сетеплёта-мутанта. Эта железа уникальна и цветом, и ядом. Зачем сетеплёту такой сильный яд? Быть может, его потомство однажды пожирает собственных сородичей?"
    }
    // FILE: scripts/items/misc/ph_spider_silk_item.nut
    {
        en = "Iron Gossamer"
        ru = "Железный паучий шёлк"
    }
    {
        en = "Research Note #2416s: Silk threads of unusual strength and hue. Did the creature that excreted them have an especially iron-rich diet?"
        ru = "Заметка исследователя 2416s: Шёлковые нити необычайной прочности и оттенка. Неужто тварь, что их выделила, питалась чем-то особенно богатым железом?"
    }
    // FILE: scripts/items/misc/ph_unhold_bones_item.nut
    {
        en = "Behemoth Bones"
        ru = "Исполинские кости"
    }
    {
        en = "Research Note #61U -- phalic doodles have been scribbled in the margins: Disregard the churlish marginalia; idle mercenaries have no respect for science. These remarkable bones are both larger and sturdier than 'common' giant's bones. Thes giants must consume an inordinate quantity of bones."
        ru = "Заметка исследователя 61U -- на полях намалёваны похабные каракули: Не обращайте внимания на хамские приписки: праздные наёмники науку не уважают. Эти поразительные кости и крупнее, и крепче 'обычных' костей троллей. Видимо, эти тролли пожирают неимоверное количество костей."
    }
    // FILE: scripts/items/misc/ph_unhold_heart_item.nut
    {
        en = "Hallowed Heart"
        ru = "Освящённое сердце"
    }
    {
        en = "Research Note #61C: This marvelous cardiac specimen is a solid wall of muscle with an unatural hue. Superstitious folk claim it was 'touched' by the Ijirok. Supposedly, consuming it will soemtimes bestow his blessing upon the eater, but suitable volunteers have been hard to retain."
        ru = "Заметка исследователя 61C: Этот изумительный образец сердечной мышцы - сплошная стена мускулов неестественного оттенка. Суеверный люд твердит, что его 'коснулся' Иджирок. Говорят, съевший его порой получает благословение Иджирока, но добровольцы почему-то надолго не задерживаются."
    }
    // FILE: scripts/items/misc/ph_unhold_liver_item.nut
    {
        en = "Immortal Liver"
        ru = "Бессмертная печень"
    }
    {
        en = "Research Note #61 - traced over until it cut through the page: Superstitious fools focus on the grandiose cardiac muscles when the real science involves this infinitely regenerating organ. It must be the source of the beast's uncanny regenerative abilities."
        ru = "Заметка исследователя 61 - обведено столько раз, что бумага прорвалась: Суеверные глупцы восхищаются величественной сердечной мышцей, тогда как настоящая наука кроется в этом бесконечно восстанавливающемся органе. Именно он, должно быть, источник сверхъестественной живучести зверя."
    }
    // FILE: scripts/items/misc/ph_vamp_skull_item.nut
    {
        en = "Fanged Skull with Fragments"
        ru = "Клыкастый череп с осколками"
    }
    {
        en = "Research Note #185: Upon death the necrosavant's body is reduced to ashes, yet its skull remains intact. Further examination shows the bone is of typical hardness, but yields no further explaination for this phenomenon. There is also the supposition that necromancers and necrosavants may related, however, I have found no evidence as such."
        ru = "Заметка исследователя 185: После смерти тело некрокультиста обращается в пепел, но череп остаётся целым. Дальнейшее изучение показывает, что кость самой обычной твёрдости, и иного объяснения этому явлению не даёт. Есть также предположение, что некроманты и некрокультисты в родстве, однако никаких тому доказательств я не нашёл."
    }
    // FILE: scripts/items/misc/ph_warlock_hair_item.nut
    {
        en = "Warlock's Locks"
        ru = "Пряди колдуна"
    }
    {
        en = "Research Note #849 - on a page marred with dark smudges: Studies on the nature #f undeath have #ften been postulated to be the ### to unlocking th# secrets of immortal###. Whatever ### methods achieved, the donor ## #### sample has decayed at an alarming rate; turning enitrely to ash!"
        ru = "Заметка исследователя 849 - на странице в тёмных пятнах: Изучение природы #е-смерти ч#сто называют ### к разгадке та#н бессмерт###. Каким бы ### методом ни был получен, ## #### образец донора распадается с пугающей быстротой, целиком обращаясь в пепел!"
    }
    // FILE: scripts/items/misc/ph_wolf_pelt_item.nut
    {
        en = "Unusually Large Albino Wolf Pelt"
        ru = "Необычайно большая шкура волка-альбиноса"
    }
    {
        en = "Research Note #1992: Particularly irascible direwolf specimen are apparently predisposed to albinism. This leaves one to ponder, is their albinism the cause of their terrible nature or has some other feature of their anatomy stripped them of both their pigmentation and their sanity?"
        ru = "Заметка исследователя 1992: Особо злобные лютоволки, по-видимому, предрасположены к альбинизму. Остаётся лишь гадать: альбинизм ли причина их ужасного нрава, или же какая-то иная особенность их строения лишила их разом и окраски, и рассудка?"
    }
    // FILE: scripts/items/misc/ph_wurm_scales_item.nut
    {
        en = "Golden Scales"
        ru = "Золотая чешуя"
    }
    {
        en = "Research Note #2901: I hypothesize, that with a sufficient application of alkali, the soft tissues of the rather vexing creature known as the lindwurm may be preserved for further study. Mayhaps, one day, we will have the ability to render fighting men and their arms immune to the foul acidic blood."
        ru = "Заметка исследователя 2901: Предполагаю, что при достаточном количестве щёлочи мягкие ткани весьма досадного создания, известного как линдвурм, можно сохранить для дальнейшего изучения. Быть может, однажды мы научимся делать бойцов и их оружие неуязвимыми для мерзкой кислотной крови."
    }
    // FILE: scripts/items/misc/ph_zombie_blood_item.nut
    {
        en = "Flesh of the Fallen"
        ru = "Плоть павших"
    }
    {
        en = "Research Note #341 - hastily scribbled in a margin: A simultaneously grotesque and rather disappointing sample. This lump of necrotized flesh and congealed blood is nearly devoid of scientific intrigue."
        ru = "Заметка исследователя 341 - торопливо нацарапано на полях: Образец одновременно гротескный и довольно разочаровывающий. Этот ком омертвевшей плоти и свернувшейся крови почти лишён научного интереса."
    }
    // FILE: scripts/items/misc/ph_zombie_ring_item.nut
    {
        en = "Tarnished Signet Ring"
        ru = "Потускневшее кольцо с печаткой"
    }
    {
        en = "Research Note #1069: Signet ring. Damaged beyond repair. Recovered from one of the especially large walking corpses colloquially referred to as a Fallen Hero. Was this man truly a hero? Could he not have been just a random brigand, bastard, or forgotten hedge knight that received the misfortunate gift of putrified undeath. Only this ring may hold the answer to that inquiry."
        ru = "Заметка исследователя 1069: Перстень с печаткой. Повреждён безвозвратно. Снят с одного из особенно крупных ходячих трупов, в народе именуемых павшими героями. Был ли этот человек и вправду героем? Или то был обычный разбойник, ублюдок или забытый странствующий рыцарь, которому выпал злосчастный дар гнилой нежизни? Ответ может хранить лишь это кольцо."
    }
    // FILE: scripts/items/shields/named/ph_named_craftable_lindwurm_shield.nut
    // PrefixList, the game puts it before a name from ShieldNames
    {  // noqa: unmatched
        // en = "Golden"
        mode = "pattern"
        en = "Golden <name:str>"
        ru = "Золотой <name:t>"
    }
    {  // noqa: unmatched
        // en = "Lindwurm"
        mode = "pattern"
        en = "Lindwurm <name:str>"
        ru = "Линдвурмов <name:t>"
    }
    {  // noqa: unmatched
        // en = "Scaly"
        mode = "pattern"
        en = "Scaly <name:str>"
        ru = "Чешуйчатый <name:t>"
    }
    {  // noqa: unmatched
        // en = "Wurm"
        mode = "pattern"
        en = "Wurm <name:str>"
        ru = "Драконий <name:t>"
    }
    {
        en = "This sturdy shield fashioned from the shimmering golden scales of a Lindwurm champion makes for protection nigh indestructible."
        ru = "Этот прочный щит из переливчатой золотой чешуи чемпиона-линдвурма даёт почти несокрушимую защиту."
    }
    // FILE: scripts/items/shields/named/ph_named_craftable_schrat_shield.nut
    {  // noqa: unmatched
        // en = "Living"
        mode = "pattern"
        en = "Living <name:str>"
        ru = "Живой <name:t>"
    }
    {  // noqa: unmatched
        // en = "Ever-growing"
        mode = "pattern"
        en = "Ever-growing <name:str>"
        ru = "Вечнорастущий <name:t>"
    }
    {  // noqa: unmatched
        // en = "Woody"
        mode = "pattern"
        en = "Woody <name:str>"
        ru = "Древесный <name:t>"
    }
    {  // noqa: unmatched
        // en = "Schrat"
        mode = "pattern"
        en = "Schrat <name:str>"
        ru = "Лешачий <name:t>"
    }
    {
        en = "A schrat shield that has been fed some sprouts to grow. It's hideous, but it sort of grows on you."
        ru = "Щит лешего, который подкормили побегами, чтобы подрос. Уродлив, но к нему как-то прирастаешь."
    }
    {
        // text = "Regenerates itself by [color=" + this.Const.UI.Color.PositiveValue + "]20[/color] points of durability each turn."
        mode = "pattern"
        en = "Regenerates itself by <v:int_tag> points of durability each turn."
        ru = "Восстанавливает <v> ед. прочности каждый ход."
    }
    // FILE: scripts/items/special/ph_barb_king_potion_item.nut
    {
        en = "Old God's Fire"
        ru = "Огонь старых богов"
    }
    {
        en = "An odd smelling liqour that burns like seven hells going down. Supposedly it contains the spirits of long dead barbarian kings."
        ru = "Странно пахнущее пойло, которое жжёт глотку, как семь преисподних. Говорят, в нём живут духи давно умерших варварских королей."
    }
    {
        en = "The longer the fire of the old gods burns within you, the greater the blessings."
        ru = "Чем дольше в тебе горит огонь старых богов, тем щедрее их благословения."
    }
    {
        // text = "Called to Valhalla: This character will " + ::MSU.Text.colorNegative("always die") + " if they fall in battle."
        mode = "pattern"
        en = "Called to Valhalla: This character will <open:tag>always die<close:tag> if they fall in battle."
        ru = "Призван в Вальхаллу: этот персонаж <open>всегда погибает<close>, если падёт в бою."
    }
    {
        en = "Bonuses are acquired for each level gained after drinking the potion. Low level bros are best!"
        ru = "Бонусы даются за каждый уровень, полученный после того, как выпито зелье. Лучше всего давать низкоуровневым братьям!"
    }
    {
        en = "Caution: The old gods do not approve of diluting their blessings with those of other gods!"
        ru = "Осторожно: старые боги не терпят, когда их благословения разбавляют дарами других богов!"
    }
    // FILE: scripts/items/special/ph_cultist_potion_00_item.nut
    {
        en = "Potion of Devotion"
        ru = "Зелье преданности"
    }
    {
        en = "Imbibe to begin your journey with Davkul."
        ru = "Выпей, чтобы начать свой путь с Давкулом."
    }
    // FILE: scripts/items/special/ph_cultist_potion_01_item.nut
    {
        en = "Potion of Fanaticism"
        ru = "Зелье фанатизма"
    }
    {
        en = "Imbibe to crawl closer to Davkul."
        ru = "Выпей, чтобы подползти ближе к Давкулу."
    }
    // FILE: scripts/items/special/ph_cultist_potion_02_item.nut
    {
        en = "Potion of Zealotry"
        ru = "Зелье рвения"
    }
    {
        en = "Imbibe to slither closer to Davkul."
        ru = "Выпей, чтобы змеёй скользнуть ближе к Давкулу."
    }
    // FILE: scripts/items/special/ph_cultist_potion_03_item.nut
    {
        en = "Potion of the Acolyte"
        ru = "Зелье послушника"
    }
    {
        en = "Imbibe to wriggle closer to Davkul."
        ru = "Выпей, чтобы, извиваясь, пробраться ближе к Давкулу."
    }
    // FILE: scripts/items/special/ph_cultist_potion_04_item.nut
    {
        en = "Potion of the Disciple"
        ru = "Зелье ученика"
    }
    {
        en = "Imbibe to stumble closer to Davkul."
        ru = "Выпей, чтобы, спотыкаясь, подойти ближе к Давкулу."
    }
    // FILE: scripts/items/special/ph_cultist_potion_05_item.nut
    {
        en = "Potion of Selection"
        ru = "Зелье избрания"
    }
    {
        en = "Imbibe to writhe for Davkul."
        ru = "Выпей, чтобы корчиться во славу Давкула."
    }
    // FILE: scripts/items/special/ph_cultist_potion_06_item.nut
    {
        en = "Potion of Prophecy"
        ru = "Зелье пророчества"
    }
    {
        en = "Imbibe to speak to Davkul."
        ru = "Выпей, чтобы говорить с Давкулом."
    }
    // FILE: scripts/items/special/ph_cultist_potion_item.nut
    {
        en = "A curious and devilish concoction. Its ingredients include the blood of one of our Brothers. Through imbibing this foul drink one may place themselves on the path to Davkul."
        ru = "Любопытное и дьявольское варево. Среди его составляющих - кровь одного из наших братьев. Испивший эту мерзость может встать на путь к Давкулу."
    }
    {
        // text = ::MSU.Text.colorNegative("May inflict ") + "Dumb and/or Brain Damage."
        mode = "pattern"
        en = "<open:tag>May inflict <close:tag>Dumb and/or Brain Damage."
        ru = "<open>Может наградить<close> чертой Тупица и/или увечьем Повреждение мозга."
    }
    {
        en = "Caution: Cannot be combined with other divine elixirs."
        ru = "Осторожно: нельзя сочетать с другими божественными эликсирами."
    }
    // FILE: scripts/items/special/ph_hags_brew_item.nut
    {
        en = "Hag's Brew"
        ru = "Варево карги"
    }
    {
        en = "A swamp witch's cure for common sickness. After you finish wretching you won't feel sick anymore. Sometimes the cure is poison, afterall."
        ru = "Средство болотной ведьмы от обычных хворей. Проблюёшься - и болезни как не бывало. В конце концов, иногда лекарство и есть яд."
    }
    {
        // text = ::MSU.Text.colorPositive("Cures or Treats Sickness")
        mode = "pattern"
        en = "<open:tag>Cures or Treats Sickness<close:tag>"
        ru = "<open>Излечивает или облегчает болезнь<close>"
    }
    {
        // text = ::MSU.Text.colorNegative("Caution: Will inflict damage, and may inflict injury, sometimes but rarely permanent.")
        mode = "pattern"
        en = "<open:tag>Caution: Will inflict damage, and may inflict injury, sometimes but rarely permanent.<close:tag>"
        ru = "<open>Осторожно: наносит урон и может нанести травму, иногда, хоть и редко, необратимую.<close>"
    }
    {
        // text = "Perks & Traits such as " + ::Const.Strings.PerkName.HoldOut + ", " + ::Const.Strings.PerkName.NineLives + ", Tough, and Survivor generally improve patient outcomes."
        mode = "pattern"
        en = "Perks & Traits such as <a:str>, <b:str>, Tough, and Survivor generally improve patient outcomes."
        ru = "Навыки и черты вроде <a:t>, <b:t>, Стойкий и Последний герой обычно повышают шансы пациента."
    }
    // FILE: scripts/items/special/ph_perk_powder_item.nut
    {
        en = "The Trickster God's Blessings"
        ru = "Благословения бога-обманщика"
    }
    {
        en = "A powder made from the ground hearts of especially powerful giants. It conveys a powerful blessing, but nothing is gained for free."
        ru = "Порошок из толчёных сердец особенно могучих великанов. Он даёт могучее благословение, но даром ничего не бывает."
    }
    {
        en = "Grants a perk point"
        ru = "Даёт очко навыков"
    }
    {
        en = "There will be a cost."
        ru = "Придётся заплатить."
    }
    {
        en = "Cost increases with the number of blessings received."
        ru = "Цена растёт с каждым полученным благословением."
    }
    {
        en = "Right-click or drag onto the currently selected character in order to consume. This item will be consumed in the process."
        ru = "Нажмите ПКМ или перетащите на выбранного персонажа, чтобы употребить. Исчезает после использования."
    }
    // FILE: scripts/items/supplies/ph_date_bar_item.nut
    {
        en = "Date Bar"
        ru = "Финиковый батончик"
    }
    {
        en = "Provisions. Dried dates mixed with dried fruit and berries. South meets North in a bar."
        ru = "Провизия. Сушёные финики вперемешку с сухофруктами и ягодами. Встретились как-то Юг и Север в одном батончике..."
    }
    // FILE: scripts/items/supplies/ph_gruel_item.nut
    {
        en = "Gruel"
        ru = "Каша"
    }
    {
        en = "Provisions. Cooked grains. It is satiating but largely tasteless."
        ru = "Провизия. Варёное зерно. Сытно, но почти безвкусно."
    }
    // FILE: scripts/items/supplies/ph_jerky_item.nut
    {
        en = "Jerky"
        ru = "Вяленое мясо"
    }
    {
        en = "Provisions. Dried and seasoned mystery meat. It's food, don't think about it too much."
        ru = "Провизия. Вяленое мясо с приправами, неизвестно чьё. Это еда, лучше не задумывайся."
    }
    // FILE: scripts/items/tools/ph_player_banner_heavy.nut
    {
        en = "Heavy Battle Standard"
        ru = "Тяжёлое боевое знамя"
    }
    {
        en = "A company standard to take into battle. Held high, allies will rally around it with renewed resolve, and enemies will know well who is about to crush them. Reinforced for greater battle potential."
        ru = "Боевое знамя вашего отряда. Гордо рея, оно воодушевляет союзников, придавая им решимости, а врагам указывает, кто сокрушит их. Укреплено, чтобы пригодиться и в драке."
    }
    // FILE: scripts/items/tools/ph_player_banner_light.nut
    {
        en = "Light Battle Standard"
        ru = "Лёгкое боевое знамя"
    }
    {
        en = "A company standard to take into battle. Held high, allies will rally around it with renewed resolve, and enemies will know well who is about to crush them. On a smaller pole, less weaponized but more defensive."
        ru = "Боевое знамя вашего отряда. Гордо рея, оно воодушевляет союзников, придавая им решимости, а врагам указывает, кто сокрушит их. Древко покороче: как оружие похуже, зато лучше для обороны."
    }
    {
        en = "Spear, One-Handed"
        ru = "Копьё, одноручное"
    }
    // FILE: scripts/items/tools/ph_toothed_throwing_net.nut
    {
        en = "Toothed Throwing Net"
        ru = "Зубчатая ловчая сеть"
    }
    {
        en = "Fish's devilish invention. A net strengthened with webknecht silk and studded with Nachzehrer teeth. Damned difficult to escape from."
        ru = "Дьявольское изобретение Пескаря. Сеть, укреплённая шёлком сетеплёта и утыканная зубами нахцереров. Выбраться из неё чертовски трудно."
    }
    {
        en = "Worn in Offhand"
        ru = "Берётся в левую руку"
    }
    {
        // text = "Range of [color=" + this.Const.UI.Color.PositiveValue + "]" + this.m.RangeMax + "[/color] tiles"
        mode = "pattern"
        plural = "r"
        en = "Range of <r:int_tag> tiles"
        n1 = "Имеет дальность в <r> клетку"
        n2 = "Имеет дальность в <r> клетки"
        n5 = "Имеет дальность в <r> клеток"
    }
    {
        // text = "Maximum Fatigue [color=" + this.Const.UI.Color.NegativeValue + "]" + this.m.StaminaModifier + "[/color]"
        mode = "pattern"
        en = "Maximum Fatigue <v:int_tag>"
        ru = "Выносливость <v>"
    }
    {
        en = "Will root a target in place and reduce their defenses"
        ru = "Обездвиживает цель и уменьшает её защиту"
    }
    {
        en = "Is destroyed on use"
        ru = "Уничтожается при использовании"
    }
    {
        // text = "Chance to break free is reduced by [color=" + this.Const.UI.Color.NegativeValue + "]-22[/color]"
        mode = "pattern"
        en = "Chance to break free is reduced by <v:int_tag>"
        ru = "Шанс вырваться снижен на <v>"
    }
    // FILE: scripts/items/weapons/legendary/ph_golden_whacker.nut
    {
        en = "The Golden Whacker"
        ru = "Золотая колотушка"
    }
    {
        en = "At first glance this large hammer appears to be a crudely fashioned golden bludgeon, a rather unsuitable material, however, through some hidden genius the golden goose affixed as the head now produces gold during battle!"
        ru = "На первый взгляд этот большой молот кажется грубо сработанной золотой дубиной, да и материал неподходящий, однако благодаря некоему скрытому гению золотой гусь, приделанный вместо навершия, несёт золото прямо в бою!"
    }
    {
        en = "Hammer, Two-Handed"
        ru = "Молот, двуручное"
    }
    {
        en = "Enemies drop gold when slain!"
        ru = "Убитые враги роняют золото!"
    }
    {
        en = "Gold is a soft material with increased durability lost."
        ru = "Золото - мягкий металл, прочность теряется быстрее."
    }
    // FILE: scripts/items/weapons/legendary/ph_hexe_wand.nut
    {
        en = "Hexe Wand"
        ru = "Жезл ведьмы"
    }
    {
        en = "A macabre amalgamation of 'magic' objects and ancient scribbles. While lacking as a bludgeon, one does witness strange events on the battlefield when wielding it."
        ru = "Жуткая мешанина 'магических' предметов и древних каракулей. Дубина из него никудышная, но, когда держишь его в руках, на поле боя творятся странные вещи."
    }
    {
        en = "Mace, One-Handed"
        ru = "Булава, одноручное"
    }
    // FILE: scripts/items/weapons/named/ph_named_goblin_crossbow.nut
    {
        en = "A large and heavy crossbow with menacing spikes in front. More like a minitature ballista, it shoots stakes with enough force to knock back a target hit."
        ru = "Большой и тяжёлый арбалет с грозными шипами спереди. Скорее маленькая баллиста: он мечет колья с такой силой, что отбрасывает поражённую цель."
    }
    {
        en = "Bow, Two-Handed"
        ru = "Лук, двуручное"
    }
    // FILE: scripts/items/weapons/ph_scalpel.nut
    {
        en = "Bistoury"
        ru = "Ланцет"
    }
    {
        en = "A common tool of the trade. Poorly suited for battle, but one must be remiss to forgo the collection of precious samples."
        ru = "Обычный рабочий инструмент. Для боя годится плохо, но негоже упускать случай собрать драгоценные образцы."
    }
    {
        en = "Dagger, One-Handed"
        ru = "Кинжал, одноручное"
    }
    {
        en = "The perfect tool for inflicting cuts and bleeds."
        ru = "Идеальный инструмент, чтобы наносить порезы и пускать кровь."
    }
    {
        en = "Can inflict cuts and bleeds on the wielder as well. Dagger Mastery reduces the odds."
        ru = "Может порезать и пустить кровь и самому владельцу. Мастер кинжала снижает этот шанс."
    }
    // FILE: scripts/items/weapons/ph_scalpel_grip.nut
    {
        en = "Bistoury with Grip"
        ru = "Ланцет с рукоятью"
    }
    {
        en = "This tool is markedly superior to its precursors. Sometimes the most exceptional advancements are mundane improvements in basic functionality."
        ru = "Этот инструмент заметно превосходит своих предшественников. Порой самые выдающиеся достижения - это простые улучшения самого основного."
    }
    {
        en = "Gripped handle reduces odds of self harm."
        ru = "Рукоять снижает шанс пораниться самому."
    }
    // FILE: scripts/retinue/pandora_followers/agent_00_follower.nut
    {
        // this.m.Requirements[0].Text = "Paid for " + ::Math.min(10, ::World.Statistics.getFlags().getAsInt("PH_RumorsBought")) + "/5 rumors in the tavern.";
        mode = "pattern"
        en = "Paid for <n:int>/5 rumors in the tavern.<rest:str>"
        ru = "Оплатить <n>/5 слухов в таверне.<rest>"
    }
    {
        en = "Little Bird"
        ru = "Пташка"
    }
    {
        en = "Songbird"
        ru = "Соловушка"
    }
    {
        en = "A clever little thing with a knack for hearing things and learning secrets."
        ru = "Смышлёная малышка, у которой талант подслушивать и выведывать секреты."
    }
    {
        en = "She never runs out of rumors, and they're always start with 'a little bird told me'."
        ru = "Слухи у неё не кончаются, и все начинаются со слов 'птичка на хвосте принесла'."
    }
    {
        en = "No longer a 'little' bird, but sharper than ever."
        ru = "Уже не 'пташка', но смекалистее прежнего."
    }
    {
        en = "Possessing of a clear voice and even clearer hearing, Songbird excells at gathering and spreading rumors."
        ru = "С чистым голосом и ещё более чутким слухом Соловушка мастерски собирает и распускает слухи."
    }
    {
        en = "Makes tavern rumors more likely to contain useful information"
        ru = "Увеличивается вероятность того, что слухи в таверне будут содержать полезную информацию"
    }
    {
        en = "Makes tavern rumors more likely to contain useful information & +10% renown gain"
        ru = "Увеличивается вероятность того, что слухи в таверне будут содержать полезную информацию, и +10% к получаемой известности"
    }
    {
        en = "Makes tavern rumors more likely to contain useful information & +10% renown gain & good relations decay 10% slower"
        ru = "Увеличивается вероятность того, что слухи в таверне будут содержать полезную информацию, +10% к получаемой известности, и хорошие отношения портятся на 10% медленнее"
    }
    {
        // this.m.Effects.push("Has learned " + used + " skills & has " + free + " unused points");
        mode = "pattern"
        en = "Has learned <used:int> skills & has <free:int> unused points"
        ru = "Изучено умений: <used>, свободных очков умений: <free>"
    }
    // FILE: scripts/retinue/pandora_followers/agent_11_follower.nut
    {
        // this.m.Requirements[0].Text = "Visited " + settlementsVisited + "/" + maxSettlements + " settlements";
        mode = "pattern"
        en = "Visited <n:int>/<max:int> settlements<rest:str>"
        ru = "Посетить <n>/<max> поселений<rest>"
    }
    {
        // this.m.Requirements[1].Text = "Have " + ::Const.Strings.BusinessReputation[5] + " reputation. (" + ::World.Assets.getBusinessReputation() + "/" + ::Const.BusinessReputation[5] + ")";
        mode = "pattern"
        en = "Have <rep:str> reputation. (<cur:int>/<need:int>)<rest:str>"
        ru = "Иметь репутацию '<rep:t>'. (<cur>/<need>)<rest>"
    }
    {
        en = "Porter"
        ru = "Носильщик"
    }
    {
        en = "Monger"
        ru = "Барыга"
    }
    {
        en = "An experienced porter hand who knows where to find trade goods, and the occasional special trinket."
        ru = "Бывалый носильщик, который знает, где раздобыть товары, а порой и какую-нибудь особую безделушку."
    }
    {
        en = "An experienced trader who ensures that merchants don't hold any of their wares back when dealing with the company."
        ru = "Опытный торговец: при нём купцы не придерживают товар, имея дело с отрядом."
    }
    {
        en = "15% increased shop item rarity"
        ru = "Редкость предметов в магазинах выше на 15%"
    }
    {
        en = "+1 trade goods in shops & trade goods are 100% more common"
        ru = "+1 к товарам в магазинах, и товары встречаются на 100% чаще"
    }
    {
        en = "+1 maximum amount of each type of Trade Goods for sale"
        ru = "+1 к наибольшему количеству товаров каждого вида в продаже"
    }
    {
        // this.m.Effects[0] = "15% increased shop item rarity & 1% additional rarity per 25 trade goods sold (up to 15%) [+" + this.getShopRarityBonus() + "%]";
        mode = "pattern"
        en = "15% increased shop item rarity & 1% additional rarity per 25 trade goods sold (up to 15%) [+<b:int>%]"
        ru = "Редкость предметов в магазинах выше на 15% и ещё на 1% за каждые 25 проданных товаров (до 15%) [+<b>%]"
    }
    {
        en = "15% increased shop item rarity & 1% additional rarity per 25 trade goods sold (up to 15%)"
        ru = "Редкость предметов в магазинах выше на 15% и ещё на 1% за каждые 25 проданных товаров (до 15%)"
    }
    // FILE: scripts/retinue/pandora_followers/agent_22_follower.nut
    {
        en = "Have allied relations with a noble house or city state"
        ru = "Достичь союзных отношений с благородным домом или городом-государством"
    }
    {  // noqa: unmatched (" [+N]" is glued on while the requirement is not met)
        mode = "pattern"
        en = "Have allied relations with a noble house or city state [+<cost:int>]"
        ru = "Достичь союзных отношений с благородным домом или городом-государством [+<cost>]"
    }
    {
        en = "Joro"
        ru = "Джоро"
    }
    {
        en = "Joro 'The Spider' is the daughter of a fallen noble family and a master negotiator who knows how to get what she wants from any merchant or petty noble."
        ru = "Джоро по прозвищу 'Паучиха' - дочь павшего дворянского рода и мастер переговоров, умеющая добиться своего от любого торговца или мелкого дворянчика."
    }
    {
        en = "Allows for many more rounds of contract negotiations with potential employers, and without any hit to relations"
        ru = "Позволяет гораздо дольше торговаться с нанимателями об условиях контракта, да ещё и без ущерба для отношений"
    }
    {
        en = "A Master of Negotiation and Diplomacy"
        ru = "Мастер переговоров и дипломатии"
    }
    // FILE: scripts/retinue/pandora_followers/healer_00_follower.nut
    {
        // this.m.Requirements[0].Text = "Treated " + ::Math.min(5, ::World.Statistics.getFlags().getAsInt("InjuriesTreatedAtTemple")) + "/5 men with injuries at a Temple";
        mode = "pattern"
        en = "Treated <n:int>/5 men with injuries at a Temple<rest:str>"
        ru = "Вылечить <n>/5 бойцов с ранениями в храме<rest>"
    }
    {
        en = "Foundling"
        ru = "Подкидыш"
    }
    {
        en = "A young foundling who was left at the temple. With time & training he could become an asset."
        ru = "Юный подкидыш, оставленный при храме. Со временем и выучкой из него выйдет толк."
    }
    {
        en = "A fine young man who has honed the skills he learned at the Temple."
        ru = "Славный юноша, отточивший всё, чему научился при храме."
    }
    {
        en = "Foundling knows how to pack more medicine into every man's kit, an asset for any mercenary company."
        ru = "Подкидыш умеет уложить в котомку каждого бойца побольше снадобий — находка для любого наёмного отряда."
    }
    {
        en = "Foundling was abandoned at a Temple as a babe and he spent his time there as an errand boy. He can neatly fold and stuff extra bandages into every man's kit, and is primed to continue training as a healer."
        ru = "Подкидыша младенцем бросили у храма, где он и рос на побегушках. Он ловко складывает и распихивает лишние бинты по котомкам бойцов и вполне готов учиться дальше на лекаря."
    }
    {
        en = "+10 Medical Supply Capacity"
        ru = "+10 к запасу медикаментов"
    }
    {
        en = "+20 Medical Supply Capacity"
        ru = "+20 к запасу медикаментов"
    }
    {
        en = "+50 Medical Supply Capacity"
        ru = "+50 к запасу медикаментов"
    }
    // FILE: scripts/retinue/pandora_followers/healer_11_follower.nut
    {
        // this.m.Requirements[0].Text = "Treated " + ::Math.min(10, numTreated) + "/10 men with injuries at a Temple or with Bandages in the field";
        mode = "pattern"
        en = "Treated <n:int>/10 men with injuries at a Temple or with Bandages in the field<rest:str>"
        ru = "Вылечить <n>/10 бойцов с ранениями в храме или бинтами в походе<rest>"
    }
    {
        // this.m.Requirements[0].Text = "Treated " + ::Math.min(10, numTreated) + "/10 men with injuries at a Temple";
        mode = "pattern"
        en = "Treated <n:int>/10 men with injuries at a Temple<rest:str>"
        ru = "Вылечить <n>/10 бойцов с ранениями в храме<rest>"
    }
    {
        en = "Quack"
        ru = "Коновал"
    }
    {
        en = "A trained physician looking to put his skills to use in the field."
        ru = "Учёный врач, который рвётся применить своё искусство в походе."
    }
    {
        en = "A true master of his craft, but the men still give him a hard time."
        ru = "Подлинный мастер своего дела, но бойцы всё равно над ним потешаются."
    }
    {
        en = "Significantly reduces the infection chance of injuries"
        ru = "Заметно снижает шанс заражения травм"
    }
    {
        en = "Can save men who fall in battle & unlocks medical recipes"
        ru = "Может спасти павших в бою и открывает лечебные рецепты"
    }
    {
        en = "Greatly reduces the infection chance of injuries"
        ru = "Значительно снижает шанс заражения травм"
    }
    // FILE: scripts/retinue/pandora_followers/healer_22_follower.nut
    {
        // this.m.Requirements[0].Text = "Have a Moral Reputation of " + ::Const.Strings.MoralReputation[3] + " or darker. [" + ::World.Assets.getMoralReputationAsText() + "]";
        mode = "pattern"
        en = "Have a Moral Reputation of <rep:str> or darker. [<cur:str>]<rest:str>"
        ru = "Иметь репутацию <rep:t> или хуже. [<cur:t>]<rest>"
    }
    {
        en = "Have at least one cultist or converted cultist on your roster"
        ru = "Иметь в отряде хотя бы одного культиста или обращённого культиста"
    }
    {  // noqa: unmatched (" [+N]" is glued on while the requirement is not met)
        mode = "pattern"
        en = "Have at least one cultist or converted cultist on your roster [+<cost:int>]"
        ru = "Иметь в отряде хотя бы одного культиста или обращённого культиста [+<cost>]"
    }
    {
        en = "Spook"
        ru = "Страшила"
    }
    {
        en = "Spook is a surprisingly skilled follower. His obsession with Davkul can really grate on you though."
        ru = "Страшила на удивление толковый спутник, хотя его одержимость Давкулом изрядно действует на нервы."
    }
    {
        en = "Counts as a true Cultist for events & Cultist Potions require 1 less Snake Oil to craft"
        ru = "Считается истинным культистом в событиях, а зелья культистов требуют на 1 змеиное масло меньше"
    }
    {
        en = "Unlocks Snake Oil & Cultist recipes"
        ru = "Открывает рецепты змеиного масла и культистов"
    }
    // FILE: scripts/retinue/pandora_followers/officer_00_follower.nut
    {
        // this.m.Requirements[0].Text = "Recruited " + ::Math.min(10, ::World.Statistics.getFlags().getAsInt("BrosHired")) + "/10 men";
        mode = "pattern"
        en = "Recruited <n:int>/10 men<rest:str>"
        ru = "Нанять <n>/10 человек<rest>"
    }
    {
        en = "Brat"
        ru = "Паршивец"
    }
    {
        en = "Mecks"
        ru = "Мекс"
    }
    {
        en = "A brat with a real talent at egging men on."
        ru = "Паршивец с истинным даром подзуживать людей."
    }
    {
        en = "Has a rare talent for goading men into actions they will regret later, yet leaving them with only themselves to blame."
        ru = "Обладает редким даром подбивать людей на поступки, о которых они потом пожалеют, да так, что винить им некого, кроме себя."
    }
    {
        en = "A skilled recruiter1 and negotiator. A perfect addition to a growing company."
        ru = "Умелый вербовщик и переговорщик. То, что нужно растущему отряду."
    }
    {
        en = "Mecks has a rare talent for goading men into actions they will regret later, yet leaving them with only themselves to blame."
        ru = "У Мекса редкий дар подбивать людей на поступки, о которых они потом пожалеют, да так, что винить им некого, кроме себя."
    }
    {
        en = "You pay 5% less up front for hiring new men"
        ru = "Плата за наём новых людей меньше на 5%"
    }
    {
        en = "You pay 10% less up front for hiring new men"
        ru = "Плата за наём новых людей меньше на 10%"
    }
    {
        en = "You pay 15% less up front for hiring new men"
        ru = "Плата за наём новых людей меньше на 15%"
    }
    // FILE: scripts/retinue/pandora_followers/officer_11_follower.nut
    {
        en = "Slay a Champion"
        ru = "Убить чемпиона"
    }
    {  // noqa: unmatched (" [+N]" is glued on while the requirement is not met)
        mode = "pattern"
        en = "Slay a Champion [+<cost:int>]"
        ru = "Убить чемпиона [+<cost>]"
    }
    {
        en = "The Collector"
        ru = "Коллекционер"
    }
    {
        en = "With a disposition as fiery as her mane, The Collector cares only about driving the company to slay the toughest enemies we can find."
        ru = "Нрав у неё огненный, под стать гриве, и Коллекционер думает лишь о том, как погнать отряд на самых грозных врагов, каких только сыщем."
    }
    {
        en = "You aren't sure where her money comes from or who the fark would buy such grisly trophies, but as long as the company gets a cut, it isn't your problem."
        ru = "Откуда у неё деньги и какой чёрт покупает такие жуткие трофеи, вы не знаете, но пока отряду перепадает доля, это не ваша забота."
    }
    {
        en = "You aren't sure where his money comes from or who the fark would buy such grisly trophies, but as long as the company gets a cut, it isn't your problem."
        ru = "Откуда у него деньги и какой чёрт покупает такие жуткие трофеи, вы не знаете, но пока отряду перепадает доля, это не ваша забота."
    }
    {
        en = "Pays up to 200 crowns for each champion slain"
        ru = "Платит до 200 крон за каждого убитого чемпиона"
    }
    {
        en = "3% increased chance for champions"
        ru = "Шанс встретить чемпионов выше на 3%"
    }
    {
        en = "Pays up to 300 crowns for each champion slain"
        ru = "Платит до 300 крон за каждого убитого чемпиона"
    }
    // FILE: scripts/retinue/pandora_followers/officer_22_follower.nut
    {
        en = "Retired a man with a permanent injury that isn't indebted"
        ru = "Отправить в отставку бойца с увечьем, не из непрощённых"
    }
    {  // noqa: unmatched (" [+N]" is glued on while the requirement is not met)
        mode = "pattern"
        en = "Retired a man with a permanent injury that isn't indebted [+<cost:int>]"
        ru = "Отправить в отставку бойца с увечьем, не из непрощённых [+<cost>]"
    }
    {
        en = "Ol' Wardog"
        ru = "Старый пёс"
    }
    {
        en = "A veteran of many battles, Ol' Wardog commands absolute loyalty from the men. Their moods may be poor, but they will never desert the company."
        ru = "Ветеран многих битв, Старый пёс пользуется безоговорочной преданностью бойцов. Пусть они и не в духе, но отряд не бросят никогда."
    }
    {
        en = "Your men will never desert the company."
        ru = "Ваши люди никогда не дезертируют из отряда."
    }
    {
        en = "Also a skilled Drill Seargent and Recruiter"
        ru = "А ещё умелый сержант-инструктор и вербовщик"
    }
    // FILE: scripts/retinue/pandora_followers/ranger_00_follower.nut
    {
        en = "Have a heart"
        ru = "Иметь доброе сердце"
    }
    {
        en = "Pup"
        ru = "Щенок"
    }
    {
        en = "Poacher"
        ru = "Браконьер"
    }
    {
        en = "A couple of young pups with more energy than skill."
        ru = "Пара юных щенков: прыти больше, чем умения."
    }
    {
        en = "A couple of fine young pups that can sometimes feed themselves."
        ru = "Пара славных молодых щенков, которые порой и сами прокормятся."
    }
    {
        en = "Pup and his pups only really care about food. An honest pursuit."
        ru = "Щенка и его щенят заботит только еда. Честное занятие."
    }
    {
        en = "Mercenaries love fresh meat, and aren't too concerned about who owns the land. Poacher feels the same way."
        ru = "Наёмники любят свежее мясо и не особо задумываются, чья это земля. Браконьер с ними согласен."
    }
    {
        en = "Slightly better hunting yields than other Rangers"
        ru = "Охота приносит чуть больше добычи, чем у других следопытов"
    }
    {
        en = "Sometimes hunts for extra food. Best in Forests"
        ru = "Иногда добывает охотой лишнюю еду. Лучше всего в лесах"
    }
    {
        en = "Somewhat better hunting yields than other Rangers"
        ru = "Охота приносит заметно больше добычи, чем у других следопытов"
    }
    {
        en = "Better hunting yields than other Rangers"
        ru = "Охота приносит больше добычи, чем у других следопытов"
    }
    // FILE: scripts/retinue/pandora_followers/ranger_11_follower.nut
    {
        // this.m.Requirements[0].Text = "Completed " + ::Math.min(5, numCaravans) + "/5 caravan escort contracts";
        mode = "pattern"
        en = "Completed <n:int>/5 caravan escort contracts<rest:str>"
        ru = "Завершить <n>/5 контрактов на сопровождение каравана<rest>"
    }
    {
        en = "Rambler"
        ru = "Бродяга"
    }
    {
        en = "A skilled young caravan hand who grew bored of staying on the roads."
        ru = "Толковый молодой караванщик, которому наскучило торчать на дорогах."
    }
    {
        en = "Rambler always finds the path that's a bit smoother than the rest."
        ru = "Бродяга всегда отыщет путь чуть ровнее прочих."
    }
    {
        en = "Travel 5% faster on Plains, Farmland, Steppe, Badlands, & Oasis."
        ru = "Передвижение по равнинам, пашням, степям, пустошам и оазисам на 5% быстрее."
    }
    {
        en = "Travel 20% faster on Forest & Swamp + Prevents sickness and accidents due to terrain"
        ru = "Передвижение по лесам и болотам на 20% быстрее + защита от болезней и несчастных случаев из-за местности"
    }
    {
        en = "Travel 10% faster on Plains, Farmland, Steppe, Badlands, & Oasis."
        ru = "Передвижение по равнинам, пашням, степям, пустошам и оазисам на 10% быстрее."
    }
    // FILE: scripts/retinue/pandora_followers/ranger_22_follower.nut
    {
        en = "Raider's Spirit.... and a bucket of gold."
        ru = "Дух налётчика.... и ведро золота."
    }
    {
        en = "Old Bear"
        ru = "Старый медведь"
    }
    {
        en = "A retired barbarian raider is a rare bird, but Old Bear wasn't in a hurry to see Valahlla."
        ru = "Варвар-налётчик на покое — птица редкая, но Старый медведь не спешил в Вальхаллу."
    }
    {
        en = "+5 Ammo Capacity per man on your Roster"
        ru = "+5 к запасу боеприпасов за каждого бойца в отряде"
    }
    {
        en = "+15% speed on snow & tundra"
        ru = "+15% к скорости по снегу и тундре"
    }
    // FILE: scripts/retinue/pandora_followers/steward_00_follower.nut
    {
        // this.m.Requirements[0].Text = "Used a port to travel " + ::Math.min(5, ::World.Statistics.getFlags().getAsInt("PH_PortFastTravelUsed")) + "/5 times";
        mode = "pattern"
        en = "Used a port to travel <n:int>/5 times<rest:str>"
        ru = "Отплыть из порта <n>/5 раз<rest>"
    }
    {
        en = "Fish"
        ru = "Пескарь"
    }
    {
        en = "A young fisherboy who knows how to work with nets."
        ru = "Юный рыбачок, умеющий обращаться с сетями."
    }
    {
        en = "An adventurous lad who chose a life of chasing after mercenaries instead of working the docks."
        ru = "Отчаянный парень, который предпочёл таскаться за наёмниками, а не горбатиться в доках."
    }
    {
        en = "Fish left the docks long ago, but the docks never left him. He's the finest net-maker you'll ever find."
        ru = "Пескарь давно ушёл из доков, но доки из него так и не ушли. Лучшего мастера сетей вам не сыскать."
    }
    {
        en = "A young fisherboy who knows how to work with nets. He also has an idea for a new type of net."
        ru = "Юный рыбачок, умеющий обращаться с сетями. А ещё он придумал сеть нового вида."
    }
    {
        en = "Will repair 1 broken net in stash each day (costs ammo/tools)"
        ru = "Каждый день чинит 1 порванную сеть в обозе (расходует боеприпасы/инструменты)"
    }
    {
        en = "Will repair and upgrade 1 net in stash each day (costs ammo/tools/web)"
        ru = "Каждый день чинит и улучшает 1 сеть в обозе (расходует боеприпасы/инструменты/паучий шёлк)"
    }
    {
        en = "Unlock Toothed Net recipe + Will repair and upgrade 1 net in stash each day (costs ammo/tools/web/teeth)"
        ru = "Открывает рецепт зубчатой ловчей сети + каждый день чинит и улучшает 1 сеть в обозе (расходует боеприпасы/инструменты/паучий шёлк/зубы)"
    }
    // FILE: scripts/retinue/pandora_followers/steward_11_follower.nut
    {
        // this.m.Requirements[0].Text = "Have " + ::Math.min(6, numGrains) + "/6 grains or rice in your stash";
        mode = "pattern"
        en = "Have <n:int>/6 grains or rice in your stash<rest:str>"
        ru = "Иметь в обозе <n>/6 зерна или риса<rest>"
    }
    {
        en = "Cookie"
        ru = "Поварёшка"
    }
    {
        en = "Gruel learned to cook during his days in the militia. Apparently they 'guarded' a granary."
        ru = "Каша научился стряпать ещё в ополчении. Видать, они 'охраняли' амбар."
    }
    {
        en = "What Gruel's cooking lacks in flavor it makes up for in shelf life. Gruel is a master at stretching your provisions as far as they can go."
        ru = "Стряпне Каши недостаёт вкуса, зато она не портится. Каша мастерски растягивает провизию до последней крошки."
    }
    {
        en = "Cookie has a habit of turning everything in poorage, but its still better than anything the men can make."
        ru = "Поварёшка что угодно превратит в размазню, но и это лучше всего, что могут состряпать бойцы."
    }
    {
        en = "Each day, will turn some provisions into gruel"
        ru = "Каждый день превращает часть провизии в кашу"
    }
    {
        en = "Extends provision by 5 days and knows cooking recipes"
        ru = "Провизия хранится на 5 дней дольше, знает кулинарные рецепты"
    }
    {
        en = "Each day, will turn some provisions into gruel or jerky"
        ru = "Каждый день превращает часть провизии в кашу или вяленое мясо"
    }
    // FILE: scripts/retinue/pandora_followers/steward_22_follower.nut
    {
        // this.m.Requirements[0].Text = "Had " + this.Math.min(5, ::World.Statistics.getFlags().getAsInt("ItemsRepaired")) + "/5 items repaired at a town\'s smith";
        mode = "pattern"
        en = "Had <n:int>/5 items repaired at a town's smith<rest:str>"
        ru = "Отремонтировать <n>/5 предметов у кузнеца в поселении<rest>"
    }
    {
        en = "Tinker"
        ru = "Лудильщик"
    }
    {
        en = "Possessed by curiosity and a seemingly limitless number of pockets, Tinker is an experienced craftsman looking for some fresh air and new trinkets to work on."
        ru = "Одержимый любопытством и обладатель, похоже, бессчётного числа карманов, Лудильщик — опытный мастер, которому нужны свежий воздух и новые безделушки для работы."
    }
    {
        en = "Increases tool storage by 50"
        ru = "Запас инструментов больше на 50"
    }
    {
        en = "Unlocks Champ gear recipes + scavenges + 25% faster repair speed"
        ru = "Открывает рецепты снаряжения чемпионов + собирает трофеи + ремонт на 25% быстрее"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_agent_00.nut
    {
        en = "Settlement Situations"
        ru = "Обстановка в поселениях"
    }
    {
        en = "Reveals available contracts and active situations in the tooltip of settlements no matter where you are"
        ru = "Показывает доступные контракты и активные ситуации в подсказке поселений, где бы вы ни были"
    }
    {
        // this.m.Requirements[0].Text = "An available skill point (You have " + this.getAvailableSkillPoints() + ")";
        mode = "pattern"
        en = "An available skill point (You have <n:int>)"
        ru = "Свободное очко умений (у вас: <n>)"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_agent_10.nut
    {
        en = "Common Caravan Routes"
        ru = "Обычные караванные пути"
    }
    {
        en = "Makes you see the position of some caravans at all times and even if outside your sight radius"
        ru = "Некоторые караваны видны в любое время, даже если они находятся вне вашего поля зрения"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_alch_00.nut
    {
        en = "101 Ways to Make Snake Oil"
        ru = "101 рецепт змеиного масла"
    }
    {
        en = "Has a 25% chance of not consuming any crafting component used by you"
        ru = "25% шанс не потратить любую составляющую рецепта при изготовлении"
    }
    {
        en = "Unlocks 'Snake Oil' recipes to earn money by crafting from various low tier components"
        ru = "Открывает рецепты 'Змеиного масла', чтобы зарабатывать, изготавливая его из простых составляющих"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_alch_01.nut
    {
        en = "10% More Snake Oil"
        ru = "На 10% больше змеиного масла"
    }
    {
        en = "10% Chance to produce an extra Snake Oil when crafting"
        ru = "10% шанс получить лишнее змеиное масло при изготовлении"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_alch_10.nut
    {
        en = "Uncommon Potion Recipes"
        ru = "Редкие рецепты зелий"
    }
    {
        en = "Unlocks common Potion recipes, some with alternate ingredients"
        ru = "Открывает простые рецепты зелий, некоторые — с другими ингредиентами"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_alch_11.nut
    {
        en = "Advanced Potions"
        ru = "Сложные зелья"
    }
    {
        en = "Unlocks all Potion recipes"
        ru = "Открывает все рецепты зелий"
    }
    {
        en = "Unlocks reagent conversion recipes"
        ru = "Открывает рецепты переработки реагентов"
    }
    {
        en = "Medicinal Concoctions"
        ru = "Лечебные снадобья"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_anat_30.nut
    {
        en = "Flesh & Insight"
        ru = "Плоть и прозрение"
    }
    {
        en = "Champions will drops incomplete anatomist potions"
        ru = "С чемпионов выпадают незавершённые зелья анатомов"
    }
    {
        en = "Unlocks most anatomist potion crafting recipes"
        ru = "Открывает большинство рецептов зелий анатомов"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_anat_31.nut
    {
        en = "Purging Transient Infirmity"
        ru = "Изгнание бренной немощи"
    }
    {
        en = "Allows sickness to be treated at the Temple"
        ru = "Позволяет лечить болезни в храме"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_anat_32.nut
    {
        en = "Apotheosis Incarnate"
        ru = "Воплощённый идеал"
    }
    {
        en = "Unique/legendary enemies will drop incomplete potions"
        ru = "С уникальных и легендарных врагов выпадают незавершённые зелья"
    }
    {
        en = "Unlocks all anatomist potion crafting recipes"
        ru = "Открывает все рецепты зелий анатомов"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_bounty_00.nut
    {
        en = "Bounty Hunting"
        ru = "Охота за головами"
    }
    {
        en = "3% increased chance to encounter champions"
        ru = "Шанс встретить чемпионов выше на 3%"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_bounty_01.nut
    {
        en = "Chump or Champion?"
        ru = "Слабак или чемпион?"
    }
    {
        en = "5% increased chance to encounter champions"
        ru = "Шанс встретить чемпионов выше на 5%"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_bounty_02.nut
    {
        en = "Trophy Hunting"
        ru = "Охота за трофеями"
    }
    {
        en = "6% increased chance to encounter champions"
        ru = "Шанс встретить чемпионов выше на 6%"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_bounty_03.nut
    {
        en = "Champion Hunter"
        ru = "Охотник на чемпионов"
    }
    {
        en = "7% increased chance to encounter champions"
        ru = "Шанс встретить чемпионов выше на 7%"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_bounty_04.nut
    {
        en = "Ultimate Thrillseeker"
        ru = "Сорвиголова до мозга костей"
    }
    {
        en = "8% increased chance to encounter champions"
        ru = "Шанс встретить чемпионов выше на 8%"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_carto_00.nut
    {
        en = "Cartography for Profit"
        ru = "Доходная картография"
    }
    {
        en = "Pays you 100 to 400 crowns for each location you discover. The further from civilization, the more you're paid. Legendary locations pay double."
        ru = "Вы получаете от 100 до 400 крон за открытие нового места. Чем дальше оно от света цивилизации, тем больше денег вы получите. За открытие легендарной локации плата удваивается."
    }
    // FILE: scripts/retinue/pandora_trainers/ph_cook_00.nut
    {
        en = "Preserve & Persevere"
        ru = "Запасай и выживай"
    }
    {
        en = "Makes all provisions last 5 extra days"
        ru = "Вся провизия хранится на 5 дней дольше"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_cook_10.nut
    {
        en = "Kettles & Cauldrons"
        ru = "Котлы и котелки"
    }
    {
        en = "Unlocks cooking recipes"
        ru = "Открывает кулинарные рецепты"
    }
    {
        en = "Prevents 'Spoiled Food' event"
        ru = "Предотвращает событие 'Испорченная еда'"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_cult_20.nut
    {
        en = "Davkul, The Elder God"
        ru = "Давкул, древний бог"
    }
    {
        en = "Unlocks all Cultist-related recipes"
        ru = "Открывает все рецепты культистов"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_drill_00.nut
    {
        en = "Training Drills"
        ru = "Строевая муштра"
    }
    {
        en = "Makes your men gain 20% more experience at level 1, with 2% less at each further level"
        ru = "Ваши люди получают на 20% больше опыта на 1-м уровне. Прибавка уменьшается на 2% за уровень"
    }
    {
        en = "Makes men in reserve never lose mood from not taking part in battles"
        ru = "У ваших людей в резерве не ухудшается настроение из-за неучастия в битвах"
    }
    {
        en = "Makes your men gain 40% more experience at level 1, with 4% less at each further level"
        ru = "Ваши люди получают на 40% больше опыта на 1-м уровне. Прибавка уменьшается на 4% за уровень"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_drill_01.nut
    {
        en = "Personalized Training"
        ru = "Личные тренировки"
    }
    {
        en = "Will train at least 1 uninjured man a day, bestowing a temporary buff to 1 of their attributes"
        ru = "Каждый день тренирует хотя бы 1 бойца без травм, временно повышая 1 его характеристику"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_drill_02.nut
    {
        en = "Intensive Training"
        ru = "Усиленные тренировки"
    }
    {
        en = "Will train at least 1 uninjured man a day, bestowing a temporary buff to 2 of their attributes"
        ru = "Каждый день тренирует хотя бы 1 бойца без травм, временно повышая 2 его характеристики"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_drill_03.nut
    {
        en = "Protagonist Training"
        ru = "Подготовка героя"
    }
    {
        en = "Will train at least 1 uninjured man a day, bestowing a temporary buff to 3 of their attributes"
        ru = "Каждый день тренирует хотя бы 1 бойца без травм, временно повышая 3 его характеристики"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_guide_00.nut
    {
        en = "Pathfinding & Logistics"
        ru = "Поиск путей и снабжение"
    }
    {
        en = "Travel 20% faster on Forest & Swamp"
        ru = "Передвижение по лесам и болотам на 20% быстрее"
    }
    {
        en = "Prevents sickness and accidents due to terrain"
        ru = "Защищает от болезней и несчастных случаев из-за местности"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_guide_10.nut
    {
        en = "Hunting"
        ru = "Охота"
    }
    {
        en = "Can sometimes hunt for extra food. Best odds in Forests."
        ru = "Иногда может добыть охотой лишнюю еду. Больше всего шансов в лесах."
    }
    // FILE: scripts/retinue/pandora_trainers/ph_guide_11.nut
    {
        en = "Hunting & Gathering"
        ru = "Охота и собирательство"
    }
    {
        en = "Can often hunt for extra food. Best odds in Forests."
        ru = "Часто может добыть охотой лишнюю еду. Больше всего шансов в лесах."
    }
    // FILE: scripts/retinue/pandora_trainers/ph_lookout_00.nut
    {
        en = "Scounting 101: Tracking"
        ru = "Разведка-101: выслеживание"
    }
    {
        en = "30% increased footprint view radius"
        ru = "Следы видны на 30% дальше"
    }
    {
        en = "Extended footprint information"
        ru = "Подробные сведения о следах"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_lookout_01.nut
    {
        en = "Scouting 102: Reports"
        ru = "Разведка-102: донесения"
    }
    {
        en = "Always receive a scouting report for enemies near you"
        ru = "Вы всегда получаете донесения разведки о ближайших врагах"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_lookout_10.nut
    {
        en = "Scounting 201: High Ground"
        ru = "Разведка-201: высоты"
    }
    {
        en = "25% more Vision while on a Hill or Mountain"
        ru = "Обзор на 25% больше на холмах и в горах"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_lookout_11.nut
    {
        en = "Scounting 202: Farsight"
        ru = "Разведка-202: дальнозоркость"
    }
    {
        en = "Increases your sight radius by 10%"
        ru = "Радиус обзора увеличивается на 10%"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_medic_00.nut
    {
        en = "Unlocks a variety of recipes for helpful medicines"
        ru = "Открывает множество рецептов полезных снадобий"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_medic_10.nut
    {
        en = "On Acquiring Holy Water"
        ru = "О добыче святой воды"
    }
    {
        en = "Unlocks a 'recipe' for Holy Water"
        ru = "Открывает 'рецепт' святой воды"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_medic_20.nut
    {
        en = "Emergency Field Medicine"
        ru = "Первая помощь в поле"
    }
    {
        en = "Makes every man without a permanent injury guaranteed to survive an otherwise fatal blow"
        ru = "Каждый боец без увечий гарантированно переживёт смертельный удар"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_medic_21.nut
    {
        en = "Advanced Trauma Care"
        ru = "Лечение тяжёлых ран"
    }
    {
        en = "Allows for Permanent Injuries to be Treated at the Temple (they will become regular injuries)"
        ru = "Позволяет лечить увечья в храме (они становятся обычными травмами)"
    }
    {
        en = "Improved Wound Care and You"
        ru = "Уход за ранами и вы"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_medic_30.nut
    {
        en = "Improved Wound Care & You"
        ru = "Уход за ранами и вы"
    }
    {
        en = "Increases hitpoint recovery by 1 per hour"
        ru = "Восстановление ОЗ увеличено на 1 в час"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_medic_31.nut
    {
        en = "On the Care of Acute Injury"
        ru = "О лечении острых травм"
    }
    {
        en = "Provides a daily chance to tend or treat your injured men"
        ru = "Каждый день даёт шанс подлечить или вылечить ваших раненых"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_minst_00.nut
    {
        en = "Writing Balads"
        ru = "Сочинение баллад"
    }
    {
        en = "Makes you earn 15% more renown with every action"
        ru = "Каждое действие приносит на 15% больше известности"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_minst_01.nut
    {
        en = "Spreading Rumors"
        ru = "Распускание слухов"
    }
    {
        en = "Makes you earn 20% more renown with every action"
        ru = "Каждое действие приносит на 20% больше известности"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_nego_00.nut
    {
        en = "Contract Negotiation"
        ru = "Переговоры о контрактах"
    }
    {
        en = "Allows for more rounds of contract negotiations with potential employers, and without any hit to relations"
        ru = "Позволяет дольше торговаться с нанимателями об условиях контракта, да ещё и без ущерба для отношений"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_nego_01.nut
    {
        en = "Maintaining your Rep"
        ru = "Держать марку"
    }
    {
        en = "Bad Relations recover 15% faster"
        ru = "Плохие отношения восстанавливаются на 15% быстрее"
    }
    {
        en = "Good Relations decay 15% slower"
        ru = "Хорошие отношения портятся на 15% медленнее"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_nego_02.nut
    {
        en = "Earning Forgiveness"
        ru = "Заслужить прощение"
    }
    {
        en = "Bad Relations recover 50% faster"
        ru = "Плохие отношения восстанавливаются на 50% быстрее"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_nego_03.nut
    {
        en = "Tabula Rasa"
        ru = "С чистого листа"
    }
    {
        en = "Bad Relations recover 100% faster"
        ru = "Плохие отношения восстанавливаются на 100% быстрее"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_paymaster_00.nut
    {
        en = "Cutting Expenses"
        ru = "Урезание расходов"
    }
    {
        en = "Reduces the daily wage of each man by 15%"
        ru = "Снижает ежедневное жалованье каждого бойца на 15%"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_paymaster_01.nut
    {
        en = "Suppressing Wages"
        ru = "Сдерживание жалованья"
    }
    {
        en = "Reduces the daily wage of each man by 25%"
        ru = "Снижает ежедневное жалованье каждого бойца на 25%"
    }
    {
        en = "Reduces desertion by 50% + Prevents men demanding more pay"
        ru = "Снижает вероятность дезертирства на 50% + бойцы не требуют прибавки к жалованью"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_quart_00.nut
    {
        en = "How to Hoard"
        ru = "Искусство запасов"
    }
    {
        // "Increases Ammo, Tool, & Medicine storage by 20 plus 10 per cart upgrade [Currently: +" + num + "]",
        mode = "pattern"
        en = "Increases Ammo, Tool, & Medicine storage by 20 plus 10 per cart upgrade [Currently: +<num:int>]"
        ru = "Запас боеприпасов, инструментов и медикаментов больше на 20 и ещё на 10 за каждое улучшение повозки [сейчас: +<num>]"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_quart_01.nut
    {
        en = "Advanced Hoarding Techniques"
        ru = "Продвинутое накопительство"
    }
    {
        // "Increases Ammo, Tool, & Medicine storage by 30 plus 15 per cart upgrade [Currently: +" + num + "]",
        mode = "pattern"
        en = "Increases Ammo, Tool, & Medicine storage by 30 plus 15 per cart upgrade [Currently: +<num:int>]"
        ru = "Запас боеприпасов, инструментов и медикаментов больше на 30 и ещё на 15 за каждое улучшение повозки [сейчас: +<num>]"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_quart_02.nut
    {
        en = "Hoard like a Dragon"
        ru = "Копить, как дракон"
    }
    {
        // "Increases Ammo, Tool, & Medicine storage by 40 plus 20 per cart upgrade [Currently: +" + num + "]",
        mode = "pattern"
        en = "Increases Ammo, Tool, & Medicine storage by 40 plus 20 per cart upgrade [Currently: +<num:int>]"
        ru = "Запас боеприпасов, инструментов и медикаментов больше на 40 и ещё на 20 за каждое улучшение повозки [сейчас: +<num>]"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_raider_00.nut
    {
        en = "Northern Logistics I: Snow"
        ru = "Северные походы I: снег"
    }
    {
        en = "Travel 10% faster on snow & tundra"
        ru = "Передвижение по снегу и тундре на 10% быстрее"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_raider_01.nut
    {
        en = "Northern Logistics II: Snow!"
        ru = "Северные походы II: снег!"
    }
    {
        en = "Travel 15% faster on snow & tundra (+5% upgrade)"
        ru = "Передвижение по снегу и тундре на 15% быстрее (+5% к прежнему)"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_raider_10.nut
    {
        en = "Mountaineering"
        ru = "Горные тропы"
    }
    {
        en = "Travel 20% faster on mountains"
        ru = "Передвижение по горам на 20% быстрее"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_raider_20.nut
    {
        en = "Closing the Gap"
        ru = "Сократить разрыв"
    }
    {
        en = "Travel 20% faster while following a visible enemy"
        ru = "Передвижение на 20% быстрее при погоне за видимым врагом"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_recruit_00.nut
    {
        en = "Holding Tryouts"
        ru = "Смотр новобранцев"
    }
    {
        en = "Makes you pay 50% less for tryouts"
        ru = "Плата за испытание меньше на 50%"
    }
    {
        en = "Makes up to 3 additional men available to recruit in every settlement"
        ru = "Дополнительно становится доступно до 3 человек для найма в каждом поселении"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_recruit_01.nut
    {
        en = "Making Muster"
        ru = "Годен к службе"
    }
    {
        en = "Makes up to 6 additional men available to recruit in every settlement"
        ru = "Дополнительно становится доступно до 6 человек для найма в каждом поселении"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_scav_00.nut
    {
        en = "Leave no Trace"
        ru = "Не оставлять следов"
    }
    {
        en = "Recovers all equipment worn by your men even if broken or lost because of death"
        ru = "Восстанавливает всё снаряжение, носимое вашими людьми, даже если оно сломано или потеряно из-за смерти братьев"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_scav_10.nut
    {
        en = "Battlefield Scavenger"
        ru = "Шарпальщик поля боя"
    }
    {
        en = "Recovers a part of all ammo you use during battle"
        ru = "Восстанавливает часть боеприпасов, использованных во время боя"
    }
    {
        en = "Recovers tools and supplies from every armor destroyed by you during battle"
        ru = "Восстанавливает инструменты и материалы из каждой брони, уничтоженной во время боя"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_scav_11.nut
    {
        en = "A Gleaning Obsession"
        ru = "Страсть к подбиранию"
    }
    {
        en = "Recovers up to 100% more tools & ammo after a battle"
        ru = "После боя собирает до 100% больше инструментов и боеприпасов"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_smith_00.nut
    {
        en = "The Art of Gear Repair"
        ru = "Искусство починки"
    }
    {
        en = "Increases repair speed by 20%"
        ru = "Скорость ремонта увеличена на 20%"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_smith_01.nut
    {
        en = "Advaned Smithing"
        ru = "Кузнечное мастерство"
    }
    {
        en = "Unlocks recipes for crafting with champion loot, altering your banner, etc"
        ru = "Открывает рецепты изготовления из трофеев чемпионов, переделки знамени и прочего"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_smith_02.nut
    {
        en = "There is no Tool"
        ru = "Инструмента нет"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_trade_00.nut
    {
        en = "The Art of the Trade"
        ru = "Искусство торговли"
    }
    {
        en = "Trade Goods are 100% more common in shops"
        ru = "Товары для торговли встречаются в лавках на 100% чаще"
    }
    // FILE: scripts/retinue/pandora_trainers/ph_trade_01.nut
    {
        en = "Finding Hidden Gems"
        ru = "Поиск скрытых сокровищ"
    }
    {
        en = "10% increased maximum rarity of items in shops"
        ru = "Наибольшая редкость товаров в лавках выше на 10%"
    }
    // FILE: scripts/retinue/ph_follower.nut
    {
        // return this.getBaseName() + " (" + ::PandorasHobby.Follower.ArchetypeStrings[this.m.Archetype] + ": lvl " + this.m.Level + ")";
        mode = "pattern"
        en = "<name:str> (<arch:word>: lvl <lvl:int>)"
        ru = "<name:t> (<arch:t>: ур. <lvl>)"
    }
    {
        // return this.getBaseName() + " (" + ::PandorasHobby.Follower.ArchetypeStrings[this.m.Archetype] + ": lvl " + this.m.Level + ") R" + (this.m.Age+1);
        mode = "pattern"
        en = "<name:str> (<arch:word>: lvl <lvl:int>) R<rank:int>"
        ru = "<name:t> (<arch:t>: ур. <lvl>) R<rank>"
    }
    {
        // return this.getBaseName() + " (" + ::PandorasHobby.Follower.ArchetypeStrings[this.m.Archetype] + ": lvl " + this.m.Level + ") R" + (this.m.Age+1);
        mode = "pattern"
        en = "<name:str> (<arch:word>: lvl <lvl:int>) R<age:int>"
        ru = "<name:t> (<arch:t>: ур. <lvl>) R<age>"
    }
    // en = "Age"
    // en = "XP"
    // en = "LVL"
    // en = "LVLSpent"
    // en = "Skills"
    // en = "progressbar"
    {
        // text = "Daily XP Odds: (" + this.m.DailyOdds + "/" + this.m.DailyMax + ") = " + ::Math.round(this.m.DailyOdds * 100.0 / this.m.DailyMax) + "%"
        mode = "pattern"
        en = "Daily XP Odds: (<odds:int>/<max:int>) = <pct:int>%"
        ru = "Шанс опыта за день: (<odds>/<max>) = <pct>%"
    }
    {
        en = "Followers update XP & levels daily."
        ru = "Опыт и уровни спутников обновляются раз в день."
    }
    {
        en = "Open Upgrade Screen to spend available levels"
        ru = "Откройте экран улучшений, чтобы потратить уровни"
    }
    {
        en = "Open Hiring Screen to replace"
        ru = "Откройте экран найма, чтобы заменить"
    }
    // FILE: scripts/retinue/ph_follower_agent.nut
    {
        en = "Earn 1 XP: Complete a contract, or Sell 5 trade goods. Daily Bonus XP based on settlement, noble, & citystate relations."
        ru = "1 опыта: выполнить контракт или продать 5 товаров для торговли. Ежедневный бонус опыта зависит от отношений с поселениями, знатью и городами-государствами."
    }
    {
        en = "Good relations decay 15% slower"
        ru = "Хорошие отношения портятся на 15% медленнее"
    }
    {
        en = "Bad relations decay 100% faster"
        ru = "Плохие отношения забываются на 100% быстрее"
    }
    {
        en = "Bad relations decay 50% faster"
        ru = "Плохие отношения забываются на 50% быстрее"
    }
    {
        en = "Bad relations decay 15% faster"
        ru = "Плохие отношения забываются на 15% быстрее"
    }
    {
        en = "10% increased shop item rarity"
        ru = "Редкость товаров в лавках выше на 10%"
    }
    // FILE: scripts/retinue/ph_follower_healer.nut
    {
        en = "Earn 1 XP: Craft a potion or reagent, Bandage an injury in battle, Treat an injury at a temple (2x if permanent). Daily Bonus XP based on # of current injuries & wounds."
        ru = "1 опыта: изготовить зелье или реагент, перевязать травму в бою, вылечить травму в храме (вдвое за увечье). Ежедневный бонус опыта зависит от числа текущих травм и ран."
    }
    {
        en = "Earn 1 XP: Craft a potion or reagent, Treat an injury at a temple (2x if permanent). Daily Bonus XP based on # of current injuries & wounds."
        ru = "1 опыта: изготовить зелье или реагент, вылечить травму в храме (вдвое за увечье). Ежедневный бонус опыта зависит от числа текущих травм и ран."
    }
    {
        en = "Unlocks all 'Snake Oil' recipes & 10% chance to produce an extra Snake Oil"
        ru = "Открывает все рецепты 'Змеиного масла' и даёт 10% шанс получить лишнее змеиное масло"
    }
    {
        en = "Unlocks all 'Snake Oil' recipes"
        ru = "Открывает все рецепты 'Змеиного масла'"
    }
    {
        en = "Unlocks all alchemy recipes"
        ru = "Открывает все алхимические рецепты"
    }
    {
        en = "Unlocks common alchemy recipes"
        ru = "Открывает простые алхимические рецепты"
    }
    {
        en = "Unlocks medicinal recipes"
        ru = "Открывает лечебные рецепты"
    }
    {
        en = "Unlocks holy water recipe"
        ru = "Открывает рецепт святой воды"
    }
    {
        en = "Every man without a permanent injury guaranteed to survive an otherwise fatal blow"
        ru = "Каждый боец без увечий гарантированно переживёт смертельный удар"
    }
    {
        en = "Allows Permanent Injuries to be treated at the Temple"
        ru = "Позволяет лечить увечья в храме"
    }
    {
        en = "Makes every injury take one less day to heal"
        ru = "Все травмы излечиваются на 1 день быстрее"
    }
    {
        en = "Sometimes tends or treats wounds (requires supplies)"
        ru = "Иногда подлечивает или лечит раны (нужны медикаменты)"
    }
    {
        en = "Unlocks all cultist-related recipes"
        ru = "Открывает все рецепты культистов"
    }
    {
        en = "Unlocks all anatomist potion recipes & Allows sickness to be treated at the Temple"
        ru = "Открывает все рецепты зелий анатомов и позволяет лечить болезни в храме"
    }
    {
        en = "Unlocks most anatomist potion recipes & Allows sickness to be treated at the Temple"
        ru = "Открывает большинство рецептов зелий анатомов и позволяет лечить болезни в храме"
    }
    {
        en = "Unlocks most anatomist potion recipes"
        ru = "Открывает большинство рецептов зелий анатомов"
    }
    // FILE: scripts/retinue/ph_follower_officer.nut
    {
        en = "Earn 1 XP: Slay a champion, Train in town, Hire a recruit, Win a Battle, or Buy 5 tryouts. Daily Bonus XP based on # of men"
        ru = "1 опыта за: убийство чемпиона, тренировку в городе, наём новобранца, победу в бою или 5 смотров новобранцев. Ежедневный бонус опыта зависит от числа бойцов"
    }
    {
        en = "Will train at least 1 uninjured man a day, buffing to 3 of their attributes"
        ru = "Каждый день тренирует хотя бы одного здорового бойца, повышая до 3 его характеристик"
    }
    {
        en = "Will train at least 1 uninjured man a day, buffing to 2 of their attributes"
        ru = "Каждый день тренирует хотя бы одного здорового бойца, повышая до 2 его характеристик"
    }
    {
        en = "Will train at least 1 uninjured man a day, buffing to 1 of their attributes"
        ru = "Каждый день тренирует хотя бы одного здорового бойца, повышая одну его характеристику"
    }
    {
        en = "Prevents men demanding more pay in events"
        ru = "Люди не требуют повышения платы в случайных событиях"
    }
    {
        en = "Prevents men demanding more pay in events & Reduces desertion by 50%"
        ru = "Люди не требуют повышения платы в случайных событиях, а вероятность дезертирства снижена на 50%"
    }
    // FILE: scripts/retinue/ph_follower_ranger.nut
    {
        en = "Earn 1 XP: Battle Beasts, Complete a non-caravan Contract, Raid a Caravan, or Discover a Location. Daily Bonus XP based on # of legendary locations found."
        ru = "1 опыта за: бой с чудовищами, выполнение контракта (кроме охраны каравана), набег на караван или открытие нового места. Ежедневный бонус опыта зависит от числа найденных легендарных мест."
    }
    {
        en = "30% increased footprint view radius + Extended footprint information"
        ru = "Следы видны на 30% дальше + подробные сведения о следах"
    }
    {
        en = "Travel 15% faster on Snow & Tundra"
        ru = "Отряд движется на 15% быстрее по снегу и тундре"
    }
    {
        en = "Travel 10% faster on Snow & Tundra"
        ru = "Отряд движется на 10% быстрее по снегу и тундре"
    }
    {
        en = "Travel 20% faster on Mountains"
        ru = "Отряд движется на 20% быстрее по горам"
    }
    {
        en = "10% increased sight radius"
        ru = "+10% к радиусу обзора"
    }
    {
        en = "Earn up to 400 crowns for each location you discover. Double for Legendary."
        ru = "До 400 крон за каждое открытое место. За легендарное — вдвое больше."
    }
    {
        en = "Often hunts for extra food. Best in Forests."
        ru = "Часто добывает охотой дополнительную еду. Лучше всего в лесах."
    }
    {
        en = "Sometimes hunts for extra food. Best in Forests."
        ru = "Иногда добывает охотой дополнительную еду. Лучше всего в лесах."
    }
    // FILE: scripts/retinue/ph_follower_steward.nut
    {
        en = "Earn 1 XP: Craft gear, attachments, or food, Repair in town, Paint 5 items, or Use 5 attachments. Daily Bonus XP based on # of cart upgrades."
        ru = "1 опыта за: изготовление снаряжения, навесок или еды, ремонт в городе, покраску 5 предметов или установку 5 навесок. Ежедневный бонус опыта зависит от числа улучшений телеги."
    }
    {
        en = "Earn 1 XP: Craft gear, attachments, or food, or Repair an item in town. Daily Bonus XP based on # of cart upgrades."
        ru = "1 опыта за: изготовление снаряжения, навесок или еды или ремонт предмета в городе. Ежедневный бонус опыта зависит от числа улучшений телеги."
    }
    {
        en = "Reduces tool consumption by 20%"
        ru = "Расход инструментов снижен на 20%"
    }
    {
        en = "Unlocks crafting recipes for champion gear"
        ru = "Открывает рецепты снаряжения чемпионов"
    }
    {
        en = "Unlocks all cooking recipes + prevents rotten food event"
        ru = "Открывает все кулинарные рецепты + еда больше не гниёт в событиях"
    }
    {
        // this.m.TooltipEffects.push("Increases Ammo, Tool, & Medicine storage by " + flat + " plus " + scale + " per cart upgrade [+" + num + "]");
        mode = "pattern"
        en = "Increases Ammo, Tool, & Medicine storage by <flat:int> plus <scale:int> per cart upgrade [+<num:int>]"
        ru = "Запас боеприпасов, инструментов и медикаментов больше на <flat> и ещё на <scale> за каждое улучшение телеги [+<num>]"
    }
    {
        en = "Recovers a part of all ammo you use during battle (boosted)"
        ru = "Восстанавливает часть боеприпасов, использованных во время боя (усилено)"
    }
    {
        en = "Recovers tools and supplies from every armor destroyed by you during battle (boosted)"
        ru = "Восстанавливает инструменты и материалы из каждой брони, уничтоженной вами во время боя (усилено)"
    }
    // FILE: scripts/skills/actives/ph_bro_slap.nut
    {
        en = "Bro Slap"
        ru = "Братская оплеуха"
    }
    {
        en = "Get their attention with an open palm."
        ru = "Привлечь внимание открытой ладонью."
    }
    {
        en = "Slapped"
        ru = "Зашлёпан"
    }
    {
        en = "Causes a morale check (2x on hitpoint damage). Improves ally morale, decreases enemy morale."
        ru = "Вызывает проверку боевого духа (две, если ранит). Союзникам поднимает боевой дух, врагам — понижает."
    }
    {
        en = "Small chance to Distract the target and do an additional morale check."
        ru = "Небольшой шанс отвлечь цель и вызвать дополнительную проверку боевого духа."
    }
    {
        en = "Accuracy is significatnly reduced if used without an empty hand. Accuracy is increased greatly when targeting an ally."
        ru = "Точность сильно снижается, если нет свободной руки. По союзнику попасть гораздо проще."
    }
    {
        en = "Guaranteed to strike the head."
        ru = "Всегда бьёт в голову."
    }
    {
        // this.Tactical.EventLog.log(this.Const.UI.getColorizedEntityName(actor) + " distracted " + this.Const.UI.getColorizedEntityName(_targetEntity) + " with a bro slap to the face.");
        mode = "pattern"
        en = "<actor:str_tag> distracted <target:str_tag> with a bro slap to the face."
        ru = "<actor> отвлекает <target> братской оплеухой."
    }
    {
        // this.Tactical.EventLog.log(this.Const.UI.getColorizedEntityName(actor) + " boosted " + this.Const.UI.getColorizedEntityName(_targetEntity) + "'s morale with a bro slap to the face.");
        mode = "pattern"
        en = "<actor:str_tag> boosted <target:str_tag>'s morale with a bro slap to the face."
        ru = "<actor> братской оплеухой поднимает боевой дух союзника <target>."
    }
    {
        // this.Tactical.EventLog.log(this.Const.UI.getColorizedEntityName(actor) + " failed to improve " + this.Const.UI.getColorizedEntityName(_targetEntity) + "'s morale.");
        mode = "pattern"
        en = "<actor:str_tag> failed to improve <target:str_tag>'s morale."
        ru = "<actor> не удаётся поднять боевой дух союзника <target>."
    }
    {
        // this.Tactical.EventLog.log(this.Const.UI.getColorizedEntityName(actor) + " intimidated " + this.Const.UI.getColorizedEntityName(_targetEntity) + " with a bro slap to the face.");
        mode = "pattern"
        en = "<actor:str_tag> intimidated <target:str_tag> with a bro slap to the face."
        ru = "<actor> запугивает противника <target> братской оплеухой."
    }
    {
        // this.Tactical.EventLog.log(this.Const.UI.getColorizedEntityName(actor) + " failed to intimidate " + this.Const.UI.getColorizedEntityName(_targetEntity) + ".");
        mode = "pattern"
        en = "<actor:str_tag> failed to intimidate <target:str_tag>."
        ru = "<actor> не удаётся запугать противника <target>."
    }
    // FILE: scripts/skills/actives/ph_coat_with_spider_poison_skill.nut
    {
        en = "Use 'Endless' Poison Pot"
        ru = "Использовать 'Бездонный' горшок с ядом"
    }
    {
        en = "Coat your weapons and arrowtips with poison. Can not be used while engaged in melee."
        ru = "Покройте своё оружие и наконечники стрел ядом. Нельзя использовать, пока персонаж вовлечён в ближний бой."
    }
    {
        // text = "The next [color=" + this.Const.UI.Color.PositiveValue + "]4[/color] attacks will apply the Poisoned status effect for [color=" + this.Const.UI.Color.NegativeValue + "]10[/color] damage per turn."
        mode = "pattern"
        en = "The next <n:int_tag> attacks will apply the Poisoned status effect for <dmg:int_tag> damage per turn."
        ru = "Следующие <n> атаки накладывают эффект \'отравление\', наносящий <dmg> урона здоровью за ход."
    }
    {
        // text = "[color=" + this.Const.UI.Color.NegativeValue + "]Can not be used because this character is engaged in melee[/color]"
        mode = "pattern"
        en = "<open:tag>Can not be used because this character is engaged in melee<close:tag>"
        ru = "<open>Нельзя использовать, пока персонаж вовлечён в ближний бой<close>"
    }
    // FILE: scripts/skills/actives/ph_magic_bonk.nut
    {
        en = "Bonk"
        ru = "Тюк"
    }
    {
        en = "A brute force attack that inflicts additional fatigue with every hit."
        ru = "Удар грубой силой, с каждым попаданием изматывающий врага."
    }
    {
        en = "Clubbed to death"
        ru = "Забит до смерти"
    }
    {
        // text = "Inflicts [color=" + this.Const.UI.Color.DamageValue + "]" + this.Const.Combat.FatigueReceivedPerHit * 2 + "[/color] extra fatigue"
        mode = "pattern"
        en = "Inflicts <n:int_tag> extra fatigue"
        ru = "Наносит <n> дополнительного урона выносливости"
    }
    // en = "miasma"
    {
        en = "Miasma lingers here, harmful to any living being"
        ru = "Миазмы скопились здесь, отравляя любое живое создание"
    }
    {
        // this.Tactical.EventLog.log(this.Const.UI.getColorizedEntityName(target) + " resists being hexed thanks to his unnatural physiology");
        mode = "pattern"
        en = "<target:str_tag> resists being hexed thanks to his unnatural physiology"
        ru = "<target> сопротивляется проклятию благодаря своей неестественной физиологии"
    }
    {
        // this.Tactical.EventLog.log(this.Const.UI.getColorizedEntityName(_user) + " hexes " + this.Const.UI.getColorizedEntityName(target));
        mode = "pattern"
        en = "<user:str_tag> hexes <target:str_tag>"
        ru = "<user> наводит порчу на противника <target>"
    }
    {
        // this.Tactical.EventLog.log(this.Const.UI.getColorizedEntityName(target) + " resists being charmed thanks to his resolve");
        mode = "pattern"
        en = "<target:str_tag> resists being charmed thanks to his resolve"
        ru = "<target> сопротивляется очарованию благодаря своей решимости"
    }
    {
        // this.Tactical.EventLog.log(this.Const.UI.getColorizedEntityName(target) + " resists being charmed thanks to his unnatural physiology");
        mode = "pattern"
        en = "<target:str_tag> resists being charmed thanks to his unnatural physiology"
        ru = "<target> сопротивляется очарованию благодаря своей неестественной физиологии"
    }
    {
        // this.Tactical.EventLog.log(this.Const.UI.getColorizedEntityName(target) + " is charmed");
        mode = "pattern"
        en = "<target:str_tag> is charmed"
        ru = "<target> очарован"
    }
    {
        // this.Tactical.EventLog.log(this.Const.UI.getColorizedEntityName(target) + " resists the urge to sleep thanks to his resolve");
        mode = "pattern"
        en = "<target:str_tag> resists the urge to sleep thanks to his resolve"
        ru = "<target> сопротивляется сну благодаря своей решимости"
    }
    {
        // this.Tactical.EventLog.log(this.Const.UI.getColorizedEntityName(target) + " falls to sleep");
        mode = "pattern"
        en = "<target:str_tag> falls to sleep"
        ru = "<target> засыпает под действием чар"
    }
    // FILE: scripts/skills/actives/ph_scalpel_stab.nut
    {
        en = "Perforate"
        ru = "Прокол"
    }
    {
        en = "Deliberate and rather inefficient misuse of a medical instrument in a potentially misguided attempt to inflict greater bodily harm on the opponent than thyself."
        ru = "Намеренное и довольно бестолковое применение лекарского инструмента не по назначению в, возможно, напрасной надежде покалечить противника сильнее, чем себя."
    }
    {
        en = "Perforated"
        ru = "Продырявлен"
    }
    {
        en = "+10 maximum damage."
        ru = "+10 к максимальному урону."
    }
    {
        en = "Inflicts 1 bleed for every 10 damage dealt to HP."
        ru = "Накладывает 1 кровотечение за каждые 10 урона по ОЗ."
    }
    {
        en = "Dagger mastery guarantees at least 5 damage to HP."
        ru = "С навыком 'Мастер кинжала' наносит не менее 5 урона по ОЗ."
    }
    // FILE: scripts/skills/actives/ph_spin_to_win.nut
    {
        en = "Spin to Win"
        ru = "Мельница"
    }
    {
        en = "Mow down all the targets around you, foe and friend alike, with a reckless round swing. Not hard to evade because it is not aimed at anything, but can be devastating if it connects. Be careful around your own men unless you want to relieve your payroll!"
        ru = "Безрассудный круговой удар, косящий всех вокруг: и врагов, и друзей. От него несложно увернуться, ведь он ни в кого не нацелен, но при попадании он сокрушителен. Будьте осторожны рядом со своими, если только не хотите сэкономить на жалованье!"
    }
    {
        en = "Crushed"
        ru = "Сокрушён"
    }
    {
        // text = "Has [color=" + this.Const.UI.Color.NegativeValue + "]" + hitchanceBonus + "%[/color] chance to hit"
        mode = "pattern"
        en = "Has <bonus:val_tag> chance to hit"
        ru = "<bonus> к шансу на попадание"
    }
    {
        en = "Can hit up to 6 targets"
        ru = "Может поразить до шести целей"
    }
    {
        // text = "Has a [color=" + this.Const.UI.Color.PositiveValue + "]33%[/color] chance to stagger on a hit"
        mode = "pattern"
        en = "Has a <open:tag>33%<close:tag> chance to stagger on a hit"
        ru = "Шанс <open>33%<close> ошеломить цель при попадании"
    }
    {
        // text = "Has a [color=" + this.Const.UI.Color.PositiveValue + "]33%[/color] chance to knock back on a hit"
        mode = "pattern"
        en = "Has a <open:tag>33%<close:tag> chance to knock back on a hit"
        ru = "Шанс <open>33%<close> отбросить цель при попадании"
    }
    {
        // this.Tactical.EventLog.log(this.Const.UI.getColorizedEntityName(_user) + " has knocked back " + this.Const.UI.getColorizedEntityName(_target));
        mode = "pattern"
        en = "<user:str_tag> has knocked back <target:str_tag>"
        ru = "<user> отбрасывает <target>"
    }
    {
        // this.Tactical.EventLog.log(this.Const.UI.getColorizedEntityName(_user) + " has staggered " + this.Const.UI.getColorizedEntityName(_target) + " for one turn");
        mode = "pattern"
        en = "<user:str_tag> has staggered <target:str_tag> for one turn"
        ru = "<user> ошеломляет <target> на один ход"
    }
    // FILE: scripts/skills/actives/ph_unleash_dreadwolf.nut
    {
        en = "Unleash Dreadwolf"
        ru = "Спустить жуткого волка"
    }
    {
        en = "Unleash your dreadwolf and send him charging into the enemy. Needs a free tile adjacent."
        ru = "Спустить жуткого волка, натравив его на врага. Необходима свободная клетка рядом."
    }
    // FILE: scripts/skills/actives/ph_vivisect.nut
    {
        en = "Vivisect"
        ru = "Вивисекция"
    }
    {
        en = "One can only learn so much from a cadaver. Unfortunately, the living.. they simply do not apreciate science.."
        ru = "Мертвец может научить лишь немногому. Увы, живые... они просто не ценят науку..."
    }
    {
        en = "Vivisected"
        ru = "Препарирован"
    }
    {
        en = "Deals significantly increased damage but cannot pierce armor."
        ru = "Наносит намного больше урона, но не пробивает броню."
    }
    {
        en = "Inflicts multiple bleed based on damage dealt to hitpoints."
        ru = "Накладывает несколько кровотечений в зависимости от урона по ОЗ."
    }
    {
        // text = ::MSU.Text.colorNegative(this.m.HitChanceBonus) + " hit chance."
        mode = "pattern"
        en = "<bonus:val_tag> hit chance."
        ru = "<bonus> к шансу на попадание."
    }
    {
        // text = "Has " + ::MSU.Text.colorNegative(this.m.AccMod) + " hit chance. Dagger Mastery & Anatomists increase hit chance by " + ::MSU.Text.colorPositive("5%") + " each."
        mode = "pattern"
        en = "Has <bonus:val_tag> hit chance. Dagger Mastery & Anatomists increase hit chance by <inc:val_tag> each."
        ru = "<bonus> к шансу на попадание. Навык 'Мастер кинжала' и происхождение 'Анатомы' добавляют по <inc> к шансу на попадание."
    }
    // FILE: scripts/skills/actives/ph_wailing_jar_skill.nut
    {
        en = "Wailing Scream"
        ru = "Воющий крик"
    }
    {
        en = "Shake the Wailing Jar to release a Horrific Scream."
        ru = "Встряхнуть Воющий кувшин, чтобы выпустить Ужасающий крик."
    }
    {
        en = "Intensity of the wail increases with each use during the same battle."
        ru = "Вой усиливается с каждым применением в одном бою."
    }
    {
        en = "Has a chance to go off each time the holder takes damage."
        ru = "Может сработать сам всякий раз, когда владелец получает урон."
    }
    {
        en = "Will target allies or self as the intensity increases."
        ru = "С ростом силы воя задевает союзников и самого владельца."
    }
    {
        en = "The Wailing Jar releases a Horrific Scream"
        ru = "Воющий кувшин испускает Ужасающий крик"
    }
    {
        // ::Tactical.EventLog.log( ::Const.UI.getColorizedEntityName(_user) + " shakes the Wailing Jar to release a Horrific Scream" );
        mode = "pattern"
        en = "<user:str_tag> shakes the Wailing Jar to release a Horrific Scream"
        ru = "<user> встряхивает Воющий кувшин, и тот испускает Ужасающий крик"
    }
    // FILE: scripts/skills/actives/ph_whack.nut
    {
        en = "Whack"
        ru = "Хрясь"
    }
    {
        en = "A slow overhead strike performed with full force to smash a target to bits. Anyone hit will be staggered and lose initiative."
        ru = "Медленный удар с размаха, использующий всю силу для разбивания цели на куски. Успешно поражённая цель будет ошеломлена и потеряет инициативу."
    }
    {
        en = "Whacked"
        ru = "Пришиблен"
    }
    {
        // text = "Inflicts [color=" + this.Const.UI.Color.DamageValue + "]" + damage_regular_min + "[/color] - [color=" + this.Const.UI.Color.DamageValue + "]" + damage_regular_max + "[/color] damage to hitpoints, of which [color=" + this.Const.UI.Color.DamageValue + "]0[/color] - [color=" + this.Const.UI.Color.DamageValue + "]" + damage_direct_max + "[/color] can ignore armor"
        mode = "pattern"
        en = "Inflicts <min:int_tag> - <max:int_tag> damage to hitpoints, of which <dmin:int_tag> - <dmax:int_tag> can ignore armor"
        ru = "Наносит <min> - <max> урона ОЗ, из которых <dmin> - <dmax> может игнорировать броню"
    }
    {
        // text = "Inflicts [color=" + this.Const.UI.Color.DamageValue + "]" + damage_Armor_min + "[/color] - [color=" + this.Const.UI.Color.DamageValue + "]" + damage_Armor_max + "[/color] damage to armor"
        mode = "pattern"
        en = "Inflicts <min:int_tag> - <max:int_tag> damage to armor"
        ru = "Наносит <min> - <max> урона броне"
    }
    {
        // text = "Has a [color=" + this.Const.UI.Color.PositiveValue + "]100%[/color] chance to stagger on a hit"
        mode = "pattern"
        en = "Has a <open:tag>100%<close:tag> chance to stagger on a hit"
        ru = "Шанс <open>100%<close> ошеломить цель при попадании"
    }
    // FILE: scripts/skills/backgrounds/ph_converted_barbarian_background.nut
    {
        en = "Barbarian"
        ru = "Варвар"
    }
    {
        en = "{%name% survived the battle between yourself and his own tribe of warriors. He offered himself to your company or to your sword. Impressed by his bravery, you chose to take him in. A foreign brute, he hardly speaks your native tongue and he is not well liked by the rest of the company. But if anything can bond two men it is fighting beside one another, killing when it counts, and drinking the night away at the tavern.}"
        ru = "{%name% выжил в битве между вашим отрядом и воинами его племени. Он предложил вам выбор: взять его в отряд или зарубить. Впечатлённые его храбростью, вы приняли его к себе. Чужеземный громила почти не говорит на вашем языке, а остальной отряд его недолюбливает. Но если что-то и сближает двух мужчин, так это бой плечом к плечу, убийства, когда это важно, и ночи, пропитые в таверне.}"
    }
    {
        en = "Who this man once was no longer matters. He now bears the mark of Davkul on his forehead and while his lips do not yet know the words of his newfound religion, they speak of the cult's fascination in a familiar tongue. Darkness, he says, is coming."
        ru = "Кем был он - неважно. Ныне несёт он печать Давкула на челе, и пусть уста его пока не знают слов новой веры, он говорит о её чарах на привычном языке. \'Тьма грядёт\', - говорит он."
    }
    {
        en = "Who this man once was no longer matters. He now carries the fire of the Old Gods within him. The other men of your company were frightened by his sudden fanaticism, but until the Old Gods come to claim, the company will be glad to have him on the battlefield."
        ru = "Кем был он - неважно. Ныне в нём горит огонь старых богов. Внезапный фанатизм его напугал остальных бойцов отряда, но пока старые боги не призвали его к себе, отряд рад видеть его на поле боя."
    }
    // FILE: scripts/skills/effects/ph_barb_king_potion_effect.nut
    {
        en = "This character has received the blessing of the old gods. They will receive boons to enhance their battle prowess, however, they also feel an irresistable tug that beckons them to the beyond."
        ru = "Этот персонаж получил благословение старых богов. Их дары сделают его сильнее в бою, но он чувствует и неодолимый зов, манящий его в мир иной."
    }
    {
        // text = this.getName() + " (level " + this.m.LevelsGained + ")"
        mode = "pattern"
        en = "<name:str> (level <level:int>)"
        ru = "<name:t> (уровень <level>)"
    }
    // en = "health"
    // en = "bravery"
    // en = "fatigue"
    // en = "initiative"
    {
        en = "Hitpoints"
        ru = "ОЗ"
    }
    {
        en = "Resolve"
        ru = "Решимость"
    }
    {
        en = "Max Fatigue"
        ru = "Выносливость"
    }
    {
        en = "Initiative"
        ru = "Инициатива"
    }
    {
        en = "Melee Skill"
        ru = "Навык ближнего боя"
    }
    {
        en = "Ranged Skill"
        ru = "Навык дальнего боя"
    }
    {
        en = "Melee Defense"
        ru = "Защита в ближнем бою"
    }
    {
        en = "Ranged Defense"
        ru = "Защита в дальнем бою"
    }
    {
        en = "No morale check triggered upon allies fleeing"
        ru = "Бегство союзников не вызывает проверки боевого духа"
    }
    {
        en = "Is not affected by injuries"
        ru = "Не страдает от травм"
    }
    {
        en = "Is not affected by fresh injuries sustained during the current battle"
        ru = "Не страдает от свежих травм, полученных в текущем бою"
    }
    {
        // text = ::MSU.Text.colorPositive("+" + this.m.MentalMoraleMult + "%") + " resistance to mental morale checks"
        mode = "pattern"
        en = "<bonus:val_tag> resistance to mental morale checks"
        ru = "<bonus> к сопротивлению ментальным проверкам боевого духа"
    }
    {
        // text = "Northern Piety: " + ::MSU.Text.colorPositive("+" + this.m.InitiativeForTurnOrderMult + "%") + " turn order initiative"
        mode = "pattern"
        en = "Northern Piety: <bonus:val_tag> turn order initiative"
        ru = "Северное благочестие: <bonus> к инициативе для очерёдности хода"
    }
    {
        en = "Old God's Fire will increase in effect for each level gained through battle since it was applied."
        ru = "Огонь старых богов усиливается с каждым уровнем, полученным в боях после его принятия."
    }
    {
        en = "The old gods do not approve of Cultists or Grand Diviners or their potions!"
        ru = "Старые боги не жалуют культистов, великих прорицателей и их зелья!"
    }
    {
        // text = "Called to Valhalla: This character " + ::MSU.Text.colorNegative("will always die") + " if they fall in battle."
        mode = "pattern"
        en = "Called to Valhalla: This character <open:tag>will always die<close:tag> if they fall in battle."
        ru = "Зов Вальхаллы: этот персонаж <open>всегда погибает<close>, если падёт в бою."
    }
    // FILE: scripts/skills/effects/ph_champ_venom_effect.nut
    {
        en = "Poisoned!! (spider)"
        ru = "Отравлен!! (паук)"
    }
    {
        en = "This character has an incurable deadly poison running through his veins."
        ru = "По жилам этого персонажа течёт смертельный яд, от которого нет лекарства."
    }
    {
        en = "Died from incurable poison"
        ru = "Умер от неизлечимого яда"
    }
    // en = "Once per [round|Concept.Round], when you [wait|Concept.Wait] or end your [turn|Concept.Turn], take <::MSU.Text.colorNegative(this.m.Damage/2)> [Hitpoint|Concept.Hitpoints] Damage"
    // en = "Once per [round|Concept.Round], when you [wait|Concept.Wait] or end your [turn|Concept.Turn], take <::MSU.Text.colorNegative(this.m.Damage)> [Hitpoint|Concept.Hitpoints] Damage"
    {  // noqa: unmatched (parseString() turns [text|Key] into tags)
        mode = "pattern"
        en = "Once per <o1:tag>round<c1:tag>, when you <o2:tag>wait<c2:tag> or end your <o3:tag>turn<c3:tag>, take <dmg:val_tag> <o4:tag>Hitpoint<c4:tag> Damage"
        ru = "Раз за <o1>ход боя<c1>, при <o2>ожидании<c2> или в конце своего <o3>хода<c3>, получает <dmg> урона <o4>ОЗ<c4>"
    }
    // en = "Recover <::MSU.Text.colorizeMultWithText(this.m.HitpointRecoveryMult)> [Hitpoints|Concept.Hitpoints]"
    {  // noqa: unmatched (parseString() turns [text|Key] into tags)
        mode = "pattern"
        en = "Recover <mult:val_tag> <more:word> <o:tag>Hitpoints<c:tag>"
        ru = "Восстанавливает на <mult> <more:t> <o>ОЗ<c>"
    }
    {  // noqa: unmatched (comes from MSU colorizeMultWithText())
        en = "more"
        ru = "больше"
    }
    {  // noqa: unmatched (comes from MSU colorizeMultWithText())
        en = "less"
        ru = "меньше"
    }
    // FILE: scripts/skills/effects/ph_conqueror_potion_effect.nut
    {
        en = "Skulltaker's Focus"
        ru = "Сосредоточенность собирателя черепов"
    }
    {
        en = "This character is driven by an irresitable urge to collect the skulls of the slain. Their aim drifts against their will and their strikes lead to an unnatural amount of decapitations."
        ru = "Этого персонажа гонит неодолимая тяга собирать черепа павших. Его оружие само тянется к шеям, и головы с плеч летят противоестественно часто."
    }
    {
        en = "+9% chance to hit the head."
        ru = "+9% к шансу попасть в голову."
    }
    {
        en = "+31% chance to decapitate with any weapon."
        ru = "+31% к шансу обезглавить любым оружием."
    }
    // FILE: scripts/skills/effects/ph_personal_training_effect.nut
    {
        en = "Extra Training"
        ru = "Дополнительная тренировка"
    }
    {
        en = "Thanks to the extra time they spent with the drill instructor, this character feels especially ready for the next battle."
        ru = "Благодаря лишним часам с сержантом-инструктором этот персонаж чувствует себя особенно готовым к следующему бою."
    }
    // FILE: scripts/skills/effects/ph_unbreakable_will_effect.nut
    {
        en = "Iron Will"
        ru = "Железная воля"
    }
    {
        en = "'The spirit is strong.'"
        ru = "'Дух бодр.'"
    }
    {
        en = "Not affected by non-permanent injuries"
        ru = "Не страдает от временных травм"
    }
    {
        en = "Will be gone after 1 more battle"
        ru = "Пройдёт после ещё одного боя"
    }
    // FILE: scripts/skills/injury_permanent/ph_faith_crisis.nut
    {
        en = "Crisis of Faith"
        ru = "Кризис веры"
    }
    {
        en = "This character is trapped in a personal crisis. Their faith is split between the Old Gods and Davkul. Does he wish to reforge the world in their honor or bask in the end of days?"
        ru = "Этот персонаж переживает глубокий душевный кризис. Его вера разрывается между старыми богами и Давкулом. Перековать ли мир во славу богов или упиваться концом времён?"
    }
    // FILE: scripts/skills/ph_champs/chilling_aura.nut
    {
        en = "Chilling Aura"
        ru = "Леденящая аура"
    }
    {
        en = "This creature drains the all the warmth from its surroundings."
        ru = "Это существо вытягивает всё тепло из окружающего мира."
    }
    // FILE: scripts/skills/ph_champs/ethereal.nut
    {
        en = "Ethereal"
        ru = "Бестелесность"
    }
    {
        en = "This creature is a semi-solid apparation, which makes it devilishly hard to kill."
        ru = "Это существо — полуосязаемый призрак, и убить его чертовски трудно."
    }
    {
        en = "Greatly reduces all incoming damage. Receives increased damage from holy water and named & legendary weapons."
        ru = "Значительно снижает весь получаемый урон. Получает повышенный урон от святой воды, именного и легендарного оружия."
    }
    {
        // text = "Restores up to [color=" + this.Const.UI.Color.PositiveValue + "]5[/color] Spirit each turn"
        mode = "pattern"
        en = "Restores up to <n:int_tag> Spirit each turn"
        ru = "Каждый ход восстанавливает до <n> ед. духа"
    }
    {
        en = "Ignores zones of control."
        ru = "Игнорирует зоны контроля."
    }
    {
        en = "Immune to damage reflection."
        ru = "Невосприимчиво к отражению урона."
    }
    // FILE: scripts/skills/ph_champs/ph_champ_ghastly_touch.nut
    {
        en = "Withering Touch"
        ru = "Иссушающее прикосновение"
    }
    {
        en = "Attack the very soul of an opponent, damaging them through their armor."
        ru = "Атаковать саму душу противника, нанося урон сквозь броню."
    }
    {
        en = "Frightened to death"
        ru = "Напуган до смерти"
    }
    // en = "Inflicts [$ $|Skill+withered_effect] on hit"
    {  // noqa: unmatched (parseString() turns [text|Key] into tags)
        mode = "pattern"
        en = "Inflicts <o:tag><effect:str><c:tag> on hit"
        ru = "Накладывает на цель эффект <o><effect:t><c> при попадании"
    }
    // FILE: scripts/skills/ph_champs/ph_champ_horrific_scream.nut
    {
        en = "Banshee Wail"
        ru = "Вой банши"
    }
    {
        en = "Let loose an echoing wail causing your enemies to flee and scatter!"
        ru = "Издать раскатистый вой, обращающий врагов в беспорядочное бегство!"
    }
    {
        // this.Tactical.EventLog.log(::Const.UI.getColorizedEntityName(_user) + " uses Horrific Scream");
        mode = "pattern"
        en = "<user:str_tag> uses Horrific Scream"
        ru = "<user> использует умение \'Ужасающий крик\'"
    }
    // en = "All targets in radius receive one or more mental [morale checks|Concept.Morale]"
    {  // noqa: unmatched (parseString() turns [text|Key] into tags)
        mode = "pattern"
        en = "All targets in radius receive one or more mental <o:tag>morale checks<c:tag>"
        ru = "Все цели в радиусе проходят одну или несколько ментальных <o>проверок боевого духа<c>"
    }
    {
        en = "Wail originates from the user, then echoes on each adjacent tile."
        ru = "Вой исходит от владельца и эхом раскатывается по каждой соседней клетке."
    }
    // FILE: scripts/skills/ph_champs/ph_champ_venom.nut
    {
        en = "Deadly Poison"
        ru = "Смертельный яд"
    }
    {
        en = "This creature's attacks inflict a deadly poison."
        ru = "Атаки этого существа отравляют смертельным ядом."
    }
    {
        // this.Tactical.EventLog.log(this.Const.UI.getColorizedEntityName(_targetEntity) + " is poisoned");
        mode = "pattern"
        en = "<target:str_tag> is poisoned"
        ru = "<target> отравлен"
    }
    // FILE: scripts/skills/ph_champs/uber_necro_raise_dead.nut
    {
        en = "Rise!!"
        ru = "Восстаньте!!"
    }
    {
        en = "Through an unknown pact with fark only knows what, this one has gained the ability to raise an endless army of zombies."
        ru = "Заключив договор с чёрт знает кем, этот некромант обрёл способность поднимать бесконечную армию мертвецов."
    }
    // FILE: scripts/skills/special/ph_golden_eggs.nut
    {
        en = "Golden Eggs"
        ru = "Золотые яйца"
    }
    {
        en = "Stores and drops gold earned by Golden Whacker"
        ru = "Хранит и роняет золото, добытое Золотой колотушкой"
    }
    // FILE: scripts/skills/special/ph_necro_ammy_effect.nut
    {
        en = "Ancient Necromancer's Gift"
        ru = "Дар древнего некроманта"
    }
    {
        en = "Occasionally raise skeletal minions at uncontrollable intervals."
        ru = "Время от времени, когда вздумается, поднимает прислужников-скелетов."
    }
    // FILE: scripts/skills/traits/ph_fear_nobles_trait.nut
    {
        en = "Fear of Nobles"
        ru = "Боится знати"
    }
    {
        en = "Some past event or particularly convincing story in this character's life has left him scared of the nobility, making him less reliable when facing them on the battlefield."
        ru = "Какое-то событие из прошлого или чей-то особенно убедительный рассказ заставили этого персонажа бояться знати, и в бою с ней на него трудно положиться."
    }
    {
        // text = "[color=" + this.Const.UI.Color.NegativeValue + "]-10[/color] Resolve when in battle with the forces of Noble Houses or City States."
        mode = "pattern"
        en = "<v:int_tag> Resolve when in battle with the forces of Noble Houses or City States."
        ru = "<v> к решимости в бою с войсками знатных домов или городов-государств."
    }
    // FILE: scripts/skills/traits/ph_hate_nobles_trait.nut
    {
        en = "Hate for Nobles"
        ru = "Ненавидит знать"
    }
    {
        en = "Some past event in this character's life has fueled a burning hatred for everything and anything to do with the Nobility."
        ru = "Какое-то событие из прошлого разожгло в этом персонаже жгучую ненависть ко всему, что связано со знатью."
    }
    {
        en = "Kingslayer"
        ru = "Цареубийца"
    }
    {
        en = "Proletariat"
        ru = "Голытьба"
    }
    // FILE: scripts/skills/traits/ph_keener_trait.nut
    {
        en = "Keener"
        ru = "Усердный"
    }
    {
        en = "This character is dedicated to doing their best, whether its work or training, they are always putting in extra hours to hone their skills."
        ru = "Этот персонаж выкладывается по полной, будь то работа или тренировка, и всегда трудится сверх нормы, оттачивая мастерство."
    }
    {
        en = "the Keener"
        ru = "Усердный"
    }
    {
        en = "the Tryhard"
        ru = "Старательный"
    }
    {
        en = "the Tireless"
        ru = "Неутомимый"
    }
    {
        en = "Today's Gains: Spirit!"
        ru = "Итог дня: дух!"
    }
]
::Rosetta.add(rosetta, pairs);
