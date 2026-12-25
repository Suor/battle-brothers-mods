# Новые прозвища — черновик для ревью

Стиль, факторы и уже добавленные прозвища — в `nicknames/titles.nut`.
Прозвища, уже существующие в игре — в `built-in.nut`.
Разъяснения смысла факторов — комментарии EXPLAINED в `titles.nut`.
Сюда добавляем только новые, не повторяя ни то, ни другое.

## Что работает

- **Короткое конкретное существительное** — 1–2 слова, знакомые всем.
  Хорошо: Малыш, Крыса, Крюк. Плохо: Дружинник, Ланцет, Завсегдатай.
- **Двойной смысл** — буквальное происхождение (фон/фактор) + боевая метафора.
  Хорошо: Гарпун (рыбак с копьём — одно и то же), Наковальня (берёт удары).
- **Ирония и метафоры** — хорошо, должны быть факторы как для буквального так и ироничного или метафорического варианта

## Что не работает

- **Прилагательные вместо существительных** — Желчный, Упёртый, Угрюмый — лучше заменить на существительные, если можно.
- **Поэтические/литературные образы** — Зарница, Буревестник, Ртуть, Соломинка — не язык лагерного костра.
- **Книжные слова** — Ворог, Скрытень — не в ходу у наёмников.
- **Слишком умные/специфические** — Ланцет, Богомол — для простых мужиков не так работает.

## Артикль `the` в английских вариантах

- **Одиночное существительное / прилагательное** → с `the`: `the Anvil`, `the Bear`, `the Lanky`, `the Crooked`, `the Falconer`.
- **Слитное составное слово (portmanteau)** → без `the`: `Hawkeye`, `Goodhand`, `Crackskull`, `Lightfoot`, `Lionheart`, `Quickfeet`.
- **Многословная фраза-кличка** → без `the`: `Eagle Eye`, `Four Fingers`, `Mama's Boy`, `Hard to Kill`, `Iron Tongs`.

## Ошибки с факторами

- `trait.brute` — агрессивный, бьёт в голову с плеча, грубая сила без тактики. **НЕ** значит "физически сильный" или "мощный удар". Не использовать там, где нужна просто сила.
- `background.hackflows_skirmisher` — лёгкий боец, не разведчик/дозорный. Для дозора — `background.hackflows_town_watchman`.

## Отвергнуты как неинтересные

Богомол, Выдра, Куница, Аист, Острие, Пест, Засада, Кистень, Желчный, Упёртый, Головня, Дутый,
Угрюмый, Дрёма, Соломинка, Буревестник, Зарница, Ртуть, Сквозняк, Порох, Скрытень, Мякина, Свалка,
Ворог, Сиделец, Ланцет, Ополченец, Завсегдатай, Дружинник, Жила, Псалом, Барчук, Шпора, Гость

```bash
./tools.nut new       # Проверить статус предложений (добавлено / в built-in / ещё нет)
./tools.nut prob new_titles.md  # Шансы сочетаний, слишком редкие и невозможные — в конце
./tools.nut load-new  # Загрузить новые прозвища
```

## Формат

**Прозвище / Nickname** — кому давать свободным текстом — `факторы`

Примеры:

**Волкодав / Wolfhound** — натаскан на тварей, знает как с ними — `trait.hate_beasts + attr.MeleeSkill.high`; `background.houndmaster + trait.hate_beasts`
**Крюк / Hook** — цепляется и не отпускает — `perk.crippling_strikes`; `background.hackflows_hangman`; `background.fisherman`

---

## Благородные, рыцари, оруженосцы

`background.adventurous_noble` не покрыт ни одним нашим прозвищем — начинаем с него.

// **Барчук / the Young Lord** — молодой господин поехал на войну как на охоту — `background.adventurous_noble`; `group.noble + trait.cocky`
// **Гость / the Guest** — в лагере он как в гостях: чужая посуда, чужие мозоли — `background.adventurous_noble`; `background.hackflows_outlander`
// **Шпора / the Spur** — звенит железом и вечно подгоняет остальных — `background.hedge_knight`; `background.squire`; `background.adventurous_noble`
// **Забрало / the Visor** — лица не видно, разговаривать бесполезно — `background.hedge_knight`; `perk.battle_forged + attr.MeleeDefense.high`
**Безземельный / the Landless** — герб есть, земли нет (как у Иоанна Безземельного) — `background.disowned_noble`; `group.noble + trait.pessimist`
// **Пасынок / the Stepson** — свой среди чужих, чужой среди своих — `background.bastard + trait.insecure`; `background.bastard + trait.pessimist`

## Мирные ремёсла

// **Отруби / the Bran** — мельничная пыль в бороде; и звучит как приказ — `background.miller`; `background.miller + trait.brute`
// **Мастерок / the Trowel** — кладёт ровно, что кирпич, что зубы — `background.mason`; `background.hackflows_carpenter`
// **Набат / the Alarm Bell** — по нему сбегается всё село — `background.militia`; `background.hackflows_town_watchman + trait.paranoid`
**Отрава / the Poison** — травил крыс, привычка осталась — `background.ratcatcher`; `background.hackflows_herbalist + trait.bloodthirsty`; `background.hackflows_cook + trait.clumsy`
// **Саван / the Shroud** — знает, во что заворачивать — `background.graverobber`; `background.gravedigger + trait.superstitious`
// **Верста / the Milepost** — считает вёрсты, а не привалы — `background.messenger`; `background.messenger + attr.Stamina.high`
// **Тис / the Yew** — из тиса гнут луки, из него — стрелков — `background.bowyer`; `background.hackflows_fletcher`; `weapon.bow + trait.determined`
// **Замок / the Lock** — открывает что угодно, кроме своего рта — `background.hackflows_locksmith`; `background.hackflows_locksmith + trait.bright`
// **Колокольчик / the Handbell** — прокажённому положено звенеть заранее — `background.hackflows_leper`; `background.hackflows_leper + trait.ailing`
**Пчела / the Bee** — жужжит с рассвета, к вечеру жалит — `background.hackflows_gardener`; `background.hackflows_herbalist + attr.Stamina.high`; `weapon.dagger + trait.swift`
**Уголёк / the Ember** — мелкий, чёрный и обжигает — `background.hackflows_blacksmith + trait.tiny`; `background.hackflows_blacksmith + trait.impatient`; `background.miner + trait.tiny`
**Работяга / the Toiler** — руки помнят работу, а не меч — `background.daytaler`; `group.peaceful + attr.Stamina.high`; `group.peaceful + trait.determined`
**Медяк / the Copper** — дешевле никого нет — `group.pauper`; `cost.low + group.lowborn`
**Чёрная кость / Black Bone** — не голубая кровь, а чёрная кость — `group.lowborn + trait.strong`; `group.lowborn + trait.tough`; `background.slave + trait.strong`
**Лыко / the Bast** — лыком шит, а держит — `group.lowborn + trait.dumb`; `group.pauper + trait.clumsy`; `group.pauper + trait.survivor`
// **Копна / the Haystack** — здоровый, лохматый, из деревни — `background.farmhand + trait.huge`; `trait.huge + group.lowborn`
// **Серп / the Sickle** — жал хлеб, жнёт остальное — `background.farmhand + weapon.cleaver`; `weapon.cleaver + group.lowborn`
// **Ухват / the Pot Hook** — двумя руками и в печь — `background.hackflows_cook + trait.strong`; `weapon.polearm + trait.strong`
**Чан / the Vat** — сколько влезет, столько и влезет — `background.hackflows_barkeep + trait.fat`; `background.hackflows_barkeep + trait.gluttonous`; `background.hackflows_cook + trait.fat`; `background.hackflows_cook + trait.gluttonous`
// **Невод / the Seine** — тянет вместе со всеми и вытянет — `background.fisherman + trait.teamplayer`; `background.fisherman + attr.Stamina.high`
// **Тюря / the Gruel** — хлеб, вода и никаких затей — `group.pauper + trait.gluttonous`; `background.beggar + attr.Stamina.low`
// **Смола / the Tar** — прилип — не отдерёшь — `trait.determined + trait.loyal`; `background.hackflows_roofer + trait.determined`

## Кровавые ремёсла

**Удавка / the Garrote** — тихо, коротко и без свидетелей — `background.assassin`; `background.hackflows_hangman`; `perk.backstabber + trait.weasel`
// **Колодка / the Shackle** — носил сам, теперь надевает другим — `background.slave`; `background.manhunter`; `background.hackflows_torturer`
**Костоправ / the Bonesetter** — правит кости, ломает по привычке — `background.hackflows_surgeon`; `background.anatomist`; `perk.crippling_strikes + attr.MeleeSkill.high`
**Требуха / the Offal** — знает, что внутри у человека — `background.anatomist`; `background.butcher + trait.bloodthirsty`; `background.hackflows_cook + trait.bloodthirsty`
// **Милость / the Mercy** — добивает раненых, называет это милостью — `perk.coup_de_grace`; `perk.coup_de_grace + trait.bloodthirsty`
// **Дым / the Smoke** — после него от деревни остаётся дым — `background.raider`; `background.hackflows_pirate`
// **Хвост / the Tail** — сел на след и не отвалится — `background.hackflows_bounty_hunter + trait.determined`; `background.manhunter + trait.determined`
// **Трофей / the Trophy** — клыки на поясе, счёт на память — `background.beast_slayer`; `trait.hate_beasts + trait.cocky`
// **Погост / the Boneyard** — за ним всегда идёт кто-то ещё — `background.necro`; `background.gravedigger + trait.night_owl`; `perk.necro.soul_link`

## Вера, арена, чужие земли

**Отец / Father** — командует и отпускает грехи, всё в одном — `background.hackflows_paladin_commander`; `background.paladin + perk.rally_the_troops`; `background.monk + perk.rally_the_troops`
// **Купель / the Font** — отмыли от прежней веры, следы остались — `background.converted_cultist`; `background.witchhunter + trait.superstitious`
// **Омела / the Mistletoe** — таскает пучки травы и бормочет — `background.hackflows_druid`; `background.shaman`
**Оберег / the Charm** — без своей тряпочки в бой не пойдёт — `trait.superstitious`; `trait.superstitious + attr.Bravery.low`; `trait.superstitious + trait.lucky`
**Песок / the Sand** — вырос на арене, песок в крови — `background.gladiator`; `background.gladiator + trait.survivor`; `background.nomad`
// **Венок / the Laurel** — победителю венок, остальным яма — `background.hackflows_champion`; `background.gladiator + trait.cocky`
**Веер / the Fan** — крутится с клинками, не подойти — `background.bladedancer`; `weapon.sword + perk.rotation`; `perk.footwork + weapon.sword`
// **Выпад / the Lunge** — учит одному движению, зато насмерть — `background.swordmaster`; `weapon.sword + perk.duelist`
// **Полынь / the Wormwood** — степная горечь, ничем не перебить — `background.nomad`; `background.nomad + trait.survivor`
// **Говор / the Accent** — двух слов не скажет, чтоб не выдать себя — `background.hackflows_outlander`; `background.nomad`
// **Пена / the Froth** — пена у рта раньше первой крови — `background.hackflows_berserker`; `perk.berserk + trait.irrational`

## Оружие

**Клюка / the Cane** — палка вместо меча, а хватает — `weapon.staff`; `background.cripple`; `injury.broken_knee + attr.Initiative.low`
// **Свирель / the Reed Pipe** — играет, пока другие копают могилы — `weapon.musical`; `background.shepherd + weapon.musical`
// **Топорик / Handaxe** — метнёт раньше, чем ты замахнёшься — `weapon.throwing`; `weapon.throwing + trait.strong`
**Козья ножка / the Goat Foot** — рычагом натягивает, руками не выходит — `weapon.crossbow + attr.Stamina.low`; `background.hackflows_atilliator`; `background.hackflows_arbalester`
// **Копоть / the Soot** — морда чёрная от пороха — `weapon.firearm`; `background.hackflows_blacksmith + weapon.firearm`
// **Свинец / the Lead** — свинец кладёт куда обещал — `weapon.firearm + attr.RangedSkill.high`; `weapon.sling + attr.RangedSkill.high`
// **Огниво / the Firesteel** — искру высечет из чего угодно — `weapon.firearm`; `perk.elem_fire_affinity`
// **Три локтя / Three Cubits** — три локтя древка между ним и тобой — `perk.reach_advantage`; `weapon.polearm + trait.huge`; `weapon.spear + perk.reach_advantage`
**Ёж / the Hedgehog** — со всех сторон колется, не подступишься — `weapon.spear + attr.MeleeDefense.high`; `perk.reach_advantage + attr.MeleeDefense.high`; `weapon.spear + trait.paranoid`
// **Тумак / the Wallop** — бьёт кулаком лучше, чем железом — `background.brawler + trait.strong`; `trait.brute + trait.strong`

## Перки и боевые привычки

// **Дар / the Gift** — всё даётся само, и это бесит — `perk.gifted`; `perk.gifted + attr.MeleeSkill.high`
// **Канат / the Tightrope** — стоит на одной ноге весь бой — `perk.hackflows.balance`; `background.juggler`
// **Кураж / the Swagger** — попал в кураж — не остановишь — `perk.hackflows.battle_flow`; `perk.killing_frenzy`
// **Заклёпка / the Rivet** — сидит крепко, не разболтается — `perk.hackflows.stabilized`; `background.hackflows_blacksmith + trait.tough`
// **Ящерица / the Lizard** — оторвут — отрастит — `perk.necro.regeneration`; `perk.hackflows.flesh_on_the_bones`
// **Второе дыхание / Second Wind** — выдохся и снова пошёл — `perk.recover`; `trait.iron_lungs + attr.Stamina.high`
// **Стойка / the Stance** — держит стойку; за стойкой и стоял — `perk.indomitable`; `perk.indomitable + attr.MeleeDefense.high`; `background.hackflows_barkeep`
// **На ногах / Still Standing** — уже не должен стоять, а стоит — `perk.hold_out`; `perk.hold_out + trait.tough`
// **Ломовой / the Drayhorse** — тянет и тянет, пока не кончится враг — `perk.relentless`; `perk.relentless + attr.Stamina.high`; `background.caravan_hand + trait.strong`
// **Обвал / the Landslide** — навалился — и всё, накрыло — `perk.overwhelm`; `perk.overwhelm + trait.strong`
**Рубаха / the Shirt** — в бой в одной рубахе; рубаха-парень — `trait.lucky + perk.nimble`; `group.lowborn + trait.lucky + attr.MeleeDefense.high`; `trait.optimist + trait.teamplayer`
// **Ремень / the Belt** — на нём висит всё, что нужно отряду — `perk.bags_and_belts`; `perk.quick_hands + perk.bags_and_belts`
// **Хребет / the Backbone** — на нём держится вся линия — `attr.MeleeDefense.high + trait.loyal`; `perk.shield_expert + trait.loyal`
// **Заслон / the Screen** — встанет перед тобой раньше, чем попросишь — `attr.MeleeDefense.high + trait.teamplayer`; `perk.shield_expert + trait.teamplayer`
// **Плетень / the Wattle** — стенка стенкой, а насквозь видно — `attr.MeleeDefense.high + attr.Hitpoints.low`; `perk.shield_expert + trait.fragile`
// **Мишень / the Target** — все стрелы почему-то его — `attr.MeleeDefense.low`; `attr.RangedDefense.low`
// **Сухарь / the Hardtack** — чёрствый, зато не портится — `trait.survivor + group.combat`; `trait.tough + group.combat`

## Травмы

// **Скрип / the Creak** — сустав слышно раньше, чем шаги — `injury.broken_knee`; `injury.broken_elbow_joint`
// **Локоть / the Elbow** — рука до конца не разгибается — `injury.broken_elbow_joint`; `injury.broken_elbow_joint + trait.brute`
// **Свистун / the Wheezer** — дышит со свистом, слышно через поле — `injury.collapsed_lung_part`; `trait.asthmatic + attr.Stamina.low`
**Сердечко / Little Heart** — сердечко пошаливает, а он всё лезет; или кладёт стрелу точно в сердечко — `injury.weakened_heart`; `injury.weakened_heart + trait.craven`; `perk.bullseye + attr.RangedSkill.high`
// **Дрожь / the Shakes** — руки не унимаются с той самой ночи — `injury.traumatized`; `injury.traumatized + trait.craven`
**Мизинчик / the Pinky** — не хватает малости — `injury.missing_finger`; `injury.missing_finger + trait.tiny`; `trait.tiny + attr.Hitpoints.low`
// **Слепыш / the Blindworm** — днём щурится, ночью вообще стоит — `trait.night_blind + trait.short_sighted`; `trait.short_sighted + attr.RangedSkill.low`
// **Ржа / the Rust** — старое железо, старый солдат — `background.retired_soldier + trait.ailing`; `cost.low + perk.battle_forged`

## Живность

// **Клоп / the Bedbug** — мелкий, липкий, тащит чужое — `trait.tiny + trait.weasel + trait.greedy`
// **Вошь / the Louse** — вывести невозможно — `trait.tiny + trait.survivor`; `group.pauper + trait.survivor`
// **Опарыш / the Maggot** — водится там, где уже никого — `background.gravedigger + trait.weasel`; `trait.weasel + trait.ailing`
// **Слизень / the Slug** — медленный и мягкий, наступать жалко — `attr.Initiative.low + trait.fragile`; `attr.Initiative.low + trait.insecure`
// **Уж / the Grass Snake** — на вид гадюка, а кусать нечем — `trait.weasel + trait.craven`; `trait.weasel + attr.MeleeSkill.low`
// **Суслик / the Gopher** — высунулся, посмотрел, спрятался — `trait.craven + trait.night_owl`; `background.miner + trait.craven`
// **Ягнёнок / the Lamb** — пас овец, сам как овца — `background.shepherd + trait.craven`; `trait.fainthearted + trait.tiny`
// **Коршун / the Kite** — кружит, пока не увидит слабого — `background.hackflows_falconer + trait.bloodthirsty`; `trait.eagle_eyes + trait.bloodthirsty`
// **Индюк / the Turkey** — надулся, а повернуться не может — `trait.cocky + trait.clumsy`; `trait.cocky + attr.Initiative.low`
// **Трутень / the Drone** — жрёт мёд, работать не по чину — `trait.legend_slack + trait.gluttonous`; `cost.high + trait.legend_slack`
// **Зубр / the Wisent** — старый, тяжёлый, лучше не трогать — `background.retired_soldier + trait.strong`; `perk.colossus + trait.determined`
// **Вьюн / the Loach** — в руках не удержишь — `trait.quick`; `trait.quick + trait.dexterous`; `background.fisherman + trait.swift`

## Стать и повадки

// **Плечи / Broad Shoulders** — в плечах косая сажень — `trait.athletic`; `trait.athletic + attr.Stamina.high`
// **Сажень / the Fathom** — мерят им, а не портновским аршином — `trait.athletic + trait.huge`; `trait.huge + perk.brawny`
// **Вожжа / the Rein** — вожжа под хвост попала — и понесло — `trait.irrational + attr.Initiative.high`; `background.caravan_hand + trait.impatient`
**Шкет / the Nipper** — мелкий, дешёвый, за старшими бегает — `trait.tiny + background.apprentice`; `trait.tiny + cost.low`; `background.thief + trait.tiny`
**Обормот / the Scapegrace** — ни ума, ни терпения, зато рвётся первым — `trait.dumb + trait.impatient`; `background.brawler + trait.dumb`

---

# Нелюди и другие неохваченные моды

Факторы, которые появились вместе с этими прозвищами:

- `background.nhr_*` и `group.orc`, `group.goblin`, `group.unhold` — Non-Human Recruits.
- `group.necro` — некроманты из Non-Human Recruits и Proper Necromancer.
- `background.crownling`, `indemnifier`, `priest`, `treasure_hunter` — Blazing Deserts+.
  Наёмник за большие деньги, раб-гвардеец, южный жрец-звездочёт, охотник за сокровищами.
- `background.companions_beastmaster` — укротитель из Accessory Companions.
- `trait.ph_fear_nobles`, `ph_hate_nobles`, `ph_keener_trait` — Pandora's Hobby.
  Последняя — старательный, вечно тренируется сверх меры.
- `trait.master` — Elite Few.

## Орки

**Огурец / the Cucumber** — зелёный, в пупырышках и пьёт рассол — `group.orc`; `group.goblin`; `trait.drunkard + trait.tough`; `trait.drunkard + attr.Initiative.high`; `trait.optimist + trait.tough`; `group.orc + trait.drunkard`; `group.goblin + trait.tough`
// **Сосед / the Neighbour** — раньше жёг деревню, теперь храпит рядом — `group.orc`; `group.goblin + trait.teamplayer`; `background.raider + trait.teamplayer`; `background.hackflows_outlander + trait.loyal`; `background.hackflows_pirate + trait.teamplayer`; `group.orc + trait.teamplayer`
// **Жених / the Bridegroom** — девки, как увидят, визжат — `group.orc`; `group.unhold`; `group.orc + trait.cocky`; `background.adventurous_noble + trait.greedy`; `trait.cocky + trait.athletic`; `group.noble + trait.optimist`; `background.eunuch + trait.optimist`
**Красавчик / Pretty Boy** — глаз не отвести, а хочется — `group.orc`; `group.goblin + trait.cocky`; `background.nhr_nachzehrer`; `injury.missing_nose`; `trait.cocky + trait.athletic`; `trait.brute + trait.cocky`; `background.hackflows_leper + trait.optimist`
// **Посол / the Envoy** — переговоры ведёт топором — `group.orc`; `group.goblin + trait.bright`; `group.orc + trait.impatient`; `trait.brute + trait.bright`; `background.messenger + trait.impatient`; `background.disowned_noble + trait.cocky`; `background.hackflows_outlander + trait.cocky`
// **Умник / Smarty** — считает до пяти и гордится — `group.orc + trait.bright`; `group.orc + trait.dumb`; `group.unhold + trait.dumb`; `trait.dumb + trait.cocky`; `trait.bright + trait.cocky`; `perk.student + trait.dumb`; `perk.student + trait.cocky`; `injury.brain_damage`
// **Ряженый / the Mummer** — в людской одёжке, как на ярмарке — `group.orc`; `group.goblin`; `background.minstrel`; `background.hackflows_con_artist + trait.cocky`; `background.killer_on_the_run + trait.paranoid`; `background.deserter + trait.paranoid`; `background.bastard + trait.cocky`; `group.orc + trait.cocky`
// **Вышибала / the Bouncer** — кто не ушёл сам, того вынесет — `group.orc`; `group.unhold`; `group.orc + trait.strong`; `background.hackflows_barkeep + trait.strong`; `background.hackflows_barkeep + trait.huge`; `background.brawler + trait.huge`; `background.brawler + trait.strong`; `background.hackflows_bodyguard + trait.strong`; `trait.huge + trait.brute`
// **Бульдог / the Bulldog** — челюсть вперёд, вцепился — не разожмёшь — `group.orc + trait.iron_jaw`; `group.orc + trait.determined`; `trait.iron_jaw + trait.determined`; `trait.iron_jaw + trait.loyal`; `trait.iron_jaw + trait.brute`; `background.hackflows_bodyguard + trait.loyal`; `background.hackflows_bounty_hunter + trait.determined`
**Сынок / Sonny** — в плечах два сотника, а всё равно молодой — `background.nhr_orc_young`; `background.nhr_orc_young + trait.insecure`; `background.apprentice + trait.insecure`; `background.squire + trait.teamplayer`; `background.bastard + trait.insecure`; `trait.tiny + trait.insecure`; `trait.huge + trait.insecure`; `perk.student + trait.insecure`
**Дитятко / Big Baby** — чадо вымахало выше колокольни — `background.nhr_orc_young`; `group.unhold`; `background.nhr_orc_young + trait.huge`; `trait.huge + trait.insecure`; `trait.huge + trait.craven`; `trait.huge + trait.fainthearted`; `background.apprentice + trait.huge`
**Детина / Big Lad** — силу девать некуда, ум не завезли — `background.nhr_orc_young + trait.strong`; `group.orc + trait.dumb`; `group.unhold + trait.strong`; `trait.huge`; `trait.huge + trait.strong`; `trait.huge + trait.dumb`; `trait.strong + trait.dumb`; `trait.strong + trait.optimist`; `trait.huge + attr.Hitpoints.high`; `perk.colossus + trait.huge`; `perk.brawny + trait.huge`; `background.farmhand + trait.strong`; `background.lumberjack + trait.huge`; `background.apprentice + trait.strong`; `background.daytaler + trait.huge`
**Капуста / Cabbage Head** — зелёный и в сто одёжек — `background.nhr_orc_warrior`; `background.nhr_orc_warrior + trait.tough`; `trait.paranoid + trait.fat`; `background.farmhand + trait.dumb`; `background.hackflows_gardener`; `trait.elem_fear_ice + trait.fat`
// **Ворота / the Gate** — закрыл проход собой, обойти негде — `background.nhr_orc_warrior`; `background.nhr_orc_warrior + trait.huge`; `trait.huge + attr.MeleeDefense.high`; `trait.huge + attr.MeleeDefense.low`; `background.hackflows_town_watchman + trait.huge`; `background.hackflows_town_watchman + trait.dumb`
// **Телега / the Cart** — разогнался — теперь не свернёт — `background.nhr_orc_warrior`; `background.nhr_orc_young`; `group.orc + trait.clumsy`; `background.caravan_hand + trait.strong`; `background.caravan_hand + trait.hesitant`; `trait.huge + trait.clumsy`; `attr.Initiative.low + trait.strong`; `attr.Initiative.low + trait.huge`; `perk.relentless + trait.huge`; `background.nhr_orc_warrior + trait.impatient`
// **Неженка / the Softie** — поцарапали — и обиделся на всех сразу — `background.nhr_orc_berserker`; `background.nhr_orc_young + trait.fragile`; `trait.fragile + group.noble`; `trait.fragile + trait.cocky`; `group.noble + attr.Stamina.low`; `trait.tough + trait.brute`; `trait.tough + trait.bloodthirsty`; `trait.bleeder + trait.insecure`
// **Тёща / Mother-in-Law** — орёт так, что хочется домой не идти — `background.nhr_orc_berserker`; `background.nhr_hexe`; `background.nhr_geist`; `perk.taunt + trait.pessimist`; `trait.pessimist + trait.impatient`; `trait.paranoid + trait.impatient`; `background.hackflows_berserker + trait.pessimist`; `background.nhr_orc_berserker + trait.pessimist`; `background.nhr_hexe + trait.pessimist`; `background.nhr_geist + trait.impatient`

## Гоблины

**Лопух / the Burdock** — зелёный, и уши соответствуют — `group.goblin`; `group.goblin + trait.dumb`; `trait.dumb + trait.optimist`; `trait.dumb + trait.insecure`; `trait.dumb + trait.loyal`; `background.farmhand + trait.dumb`; `background.miller + trait.dumb`; `injury.missing_ear`
// **Лягушонок / the Froglet** — мелкий, зелёный, прыгает — `group.goblin`; `group.goblin + trait.swift`; `trait.tiny + trait.swift`; `trait.tiny + trait.quick`; `perk.rotation + trait.tiny`; `trait.tiny + attr.Initiative.high`
// **Горошина / the Pea** — зелёная, мелкая, спать на ней неудобно — `group.goblin + trait.tiny`; `group.goblin + trait.tough`; `trait.tiny + trait.survivor`; `trait.tiny + trait.sure_footing`; `weapon.sling + trait.tiny`; `group.noble + trait.fragile`
**Карапуз / the Toddler** — ростом с дитё, а нож настоящий — `group.goblin`; `group.goblin + trait.tiny`; `trait.tiny + trait.fat`; `trait.tiny + trait.insecure`; `trait.tiny + trait.optimist`; `trait.tiny + trait.gluttonous`
// **Мелочь / Small Change** — и сам мелочь, и мелочь к рукам липнет — `group.goblin`; `group.goblin + trait.greedy`; `trait.tiny + trait.greedy`; `background.beggar + trait.tiny`; `background.thief + trait.greedy`; `cost.low + trait.tiny`
// **Кнопка / the Button** — от горшка два вершка — `group.goblin + trait.tiny`; `trait.tiny + trait.impatient`; `trait.tiny + trait.brave`; `trait.tiny + trait.fearless`; `background.tailor + trait.tiny`
// **Заусенец / the Hangnail** — мелочь, а достаёт весь день — `group.goblin`; `group.goblin + trait.impatient`; `trait.tiny + trait.impatient`; `trait.tiny + trait.disloyal`; `trait.disloyal + trait.impatient`; `background.tailor + trait.impatient`; `injury.missing_finger`
**Ушастый / Big Ears** — уши раньше хозяина из-за угла выходят — `group.goblin`; `group.goblin + trait.night_owl`; `trait.night_owl + trait.paranoid`; `trait.night_owl + trait.tiny`; `background.hackflows_town_watchman + trait.paranoid`; `background.hunter + trait.night_owl`; `background.poacher + trait.night_owl`; `injury.missing_ear`
// **Редиска / the Radish** — нехороший человек, хоть и гоблин — `group.goblin + trait.disloyal`; `group.goblin + trait.weasel`; `trait.disloyal + trait.weasel`; `trait.disloyal + trait.tiny`; `trait.disloyal + trait.optimist`; `background.thief + trait.disloyal`; `background.farmhand + trait.disloyal`
// **Ябеда / the Tattletale** — всё видел и всё расскажет — `group.goblin + trait.weasel`; `group.goblin + trait.craven`; `trait.weasel + trait.eagle_eyes`; `trait.weasel + trait.insecure`; `trait.disloyal + trait.craven`; `trait.disloyal + trait.dastard`; `background.apprentice + trait.weasel`
**Паразит / the Parasite** — кормится за чужой счёт — `group.goblin + trait.greedy`; `background.nhr_necrosavant`; `trait.weasel + trait.gluttonous`; `trait.greedy + trait.gluttonous`; `trait.greedy + attr.Stamina.low`; `background.beggar + trait.gluttonous`; `background.refugee + trait.gluttonous`; `perk.necro.blood_sucking`; `background.nhr_necrosavant + trait.greedy`
**Кусака / the Biter** — покажи палец — останешься без пальца — `group.goblin`; `background.nhr_goblin_wolfrider`; `background.nhr_nachzehrer`; `trait.tiny + trait.bloodthirsty`; `trait.iron_jaw + trait.bloodthirsty`; `trait.tiny + trait.fearless`; `background.houndmaster + trait.bloodthirsty`; `background.wildman + trait.bloodthirsty`; `group.goblin + trait.bloodthirsty`; `background.nhr_nachzehrer + trait.impatient`
// **Комар / the Mosquito** — мелкий, звенит и пьёт кровь — `background.nhr_goblin_skirmisher`; `background.nhr_goblin_ambusher`; `background.nhr_necrosavant`; `trait.tiny + trait.quick`; `trait.tiny + trait.bloodthirsty`; `trait.tiny + attr.Initiative.high`; `weapon.dagger + trait.tiny`; `perk.necro.blood_sucking`; `group.goblin + trait.quick`
// **Шпилька / the Hairpin** — короткая, острая и всегда вбок — `background.nhr_goblin_skirmisher + weapon.dagger`; `background.nhr_goblin_skirmisher`; `background.nhr_hexe`; `weapon.dagger + trait.tiny`; `weapon.dagger + trait.cocky`; `weapon.dagger + trait.dexterous`; `background.assassin`
// **Пакость / the Nuisance** — мелкая, зато каждый день — `background.nhr_goblin_ambusher`; `group.goblin + trait.bloodthirsty`; `trait.disloyal + trait.weasel`; `trait.weasel + trait.impatient`; `background.thief + trait.tiny`; `background.ratcatcher + trait.weasel`
// **Куст / the Bush** — был куст, стала стрела в заднице — `background.nhr_goblin_ambusher`; `background.nhr_schrat`; `background.poacher + trait.night_owl`; `background.poacher + trait.craven`; `background.deserter + trait.craven`; `weapon.bow + trait.craven`; `type.ranged + trait.paranoid`; `background.hackflows_gardener`; `background.nhr_goblin_ambusher + trait.paranoid`; `background.nhr_schrat + trait.hesitant`
// **Поганка / Death Cap** — бледная, ядовитая, в суп не клади — `background.nhr_goblin_ambusher`; `background.nhr_alp`; `trait.ailing + trait.disloyal`; `trait.ailing + trait.pessimist`; `trait.tiny + trait.ailing`; `background.hackflows_herbalist + trait.disloyal`; `background.hackflows_herbalist + trait.weasel`; `background.nhr_goblin_ambusher + trait.disloyal`; `background.nhr_alp + trait.pessimist`
**Полволка / Half a Wolf** — вторая половина — гоблин — `background.nhr_goblin_wolfrider`; `background.houndmaster + trait.brave`; `trait.tiny + trait.bloodthirsty`; `trait.tiny + trait.brave`; `background.hunter + trait.tiny`; `trait.feral`; `background.nhr_goblin_wolfrider + trait.loyal`
// **Седло / the Saddle** — без волка сразу стал короче — `background.nhr_goblin_wolfrider`; `background.nhr_goblin_wolfrider + trait.tiny`; `background.hackflows_lancer`; `background.hackflows_lancer + trait.swift`; `background.messenger + trait.loyal`; `background.caravan_hand + trait.loyal`
// **Кучер / the Coachman** — но-о, серый! — `background.nhr_goblin_wolfrider`; `background.nhr_goblin_wolfrider + trait.impatient`; `background.caravan_hand + trait.drunkard`; `background.caravan_hand + trait.impatient`; `background.caravan_hand + trait.cocky`; `background.messenger + trait.impatient`
// **Блохастый / Fleabag** — чешутся оба: и он, и волк — `background.nhr_goblin_wolfrider`; `background.nhr_unhold_frost`; `background.houndmaster + trait.ailing`; `background.vagabond + trait.ailing`; `group.pauper + trait.ailing`; `group.pauper + trait.impatient`; `background.wildman + trait.irrational`
// **Собачник / Dog Man** — волк, говорит, та же собака — `background.nhr_goblin_wolfrider`; `background.companions_beastmaster`; `background.houndmaster`; `background.houndmaster + trait.loyal`; `background.houndmaster + trait.teamplayer`; `background.wildman + trait.loyal`; `background.nhr_goblin_wolfrider + trait.loyal`
// **Красная Шапочка / Red Riding Hood** — та тоже с волком договорилась — `background.nhr_goblin_wolfrider`; `background.nhr_goblin_wolfrider + trait.fear_beasts`; `trait.fear_beasts + trait.tiny`; `trait.hate_beasts + trait.tiny`; `trait.fear_beasts + trait.loyal`; `background.messenger + trait.fear_beasts`
// **Пасечник / the Beekeeper** — натравит рой, а мёда не даст — `background.nhr_goblin_shaman`; `background.hackflows_gardener`; `background.farmhand + trait.tough`; `background.farmhand + trait.fearless`; `background.farmhand + trait.gluttonous`; `trait.fat + trait.tough`; `background.nhr_goblin_shaman + trait.irrational`
// **Улей / the Beehive** — внутри гудит, лучше не стучать — `background.nhr_goblin_shaman`; `background.nhr_schrat`; `trait.irrational + trait.impatient`; `trait.irrational + trait.paranoid`; `trait.irrational + trait.fat`; `trait.fat + trait.impatient`; `injury.brain_damage`; `background.nhr_goblin_shaman + trait.impatient`; `background.nhr_schrat + trait.irrational`
**Корешок / Little Root** — корнями вяжет; и вообще свой парень — `background.nhr_goblin_shaman`; `background.nhr_schrat`; `background.nhr_schrat + trait.teamplayer`; `trait.teamplayer + trait.loyal`; `trait.teamplayer + trait.optimist`; `trait.teamplayer + trait.tiny`; `background.hackflows_herbalist`; `background.hackflows_druid`
**Настойка / the Tincture** — на чём настояно, лучше не спрашивать — `background.nhr_goblin_shaman`; `background.nhr_hexe + trait.drunkard`; `background.hackflows_herbalist`; `background.anatomist`; `trait.drunkard + trait.superstitious`; `background.hackflows_barkeep + trait.superstitious`

## Унхольды

**Кроха / the Crumb** — кому кроха, а кому пол-избы — `group.unhold`; `group.goblin + trait.tiny`; `trait.tiny + trait.gluttonous`; `trait.tiny + trait.brave`; `trait.huge + trait.optimist`; `trait.huge + trait.loyal`; `group.unhold + trait.insecure`
// **Пушинка / the Fluff** — сел на телегу — нет телеги — `group.unhold`; `background.nhr_unhold_frost`; `group.orc + trait.huge`; `trait.huge + trait.fat`; `trait.huge + trait.swift`; `trait.fat + trait.optimist`; `trait.fat + trait.sure_footing`; `perk.dodge + trait.huge`; `background.nhr_unhold_frost + trait.optimist`
// **Дюймовочка / Thumbelina** — на ладони поместится: ты у неё — `group.unhold`; `group.goblin + trait.tiny`; `trait.tiny + trait.fragile`; `trait.tiny + trait.insecure`; `trait.huge + trait.brute`; `trait.huge + trait.strong`; `background.servant + trait.tiny`
// **Сарай / the Shed** — большой, пустой, и ветер внутри — `group.unhold`; `group.unhold + trait.dumb`; `trait.huge + trait.dumb`; `trait.huge + trait.clumsy`; `trait.huge + attr.RangedDefense.low`; `background.daytaler + trait.clumsy`
// **Мост / the Bridge** — такие под мостами живут и плату берут — `group.unhold`; `group.unhold + trait.greedy`; `trait.huge + trait.greedy`; `trait.strong + trait.teamplayer`; `perk.hold_out + trait.strong`; `background.vagabond + trait.greedy`; `background.beggar + trait.huge`; `background.mason + trait.strong`
// **Катапульта / the Catapult** — швыряет всё, что подвернётся, даже своих — `group.unhold`; `group.unhold + trait.impatient`; `weapon.throwing + trait.strong`; `weapon.throwing + trait.huge`; `weapon.throwing + trait.brute`; `weapon.sling + trait.strong`; `trait.strong + trait.impatient`
// **Нянька / the Nanny** — на ручки возьмёт; спать уложит — `group.unhold`; `group.unhold + trait.loyal`; `background.nhr_alp`; `background.servant + trait.teamplayer`; `background.servant + trait.loyal`; `background.hackflows_bodyguard + trait.teamplayer`; `background.retired_soldier + trait.teamplayer`; `background.shepherd + trait.teamplayer`; `trait.huge + trait.teamplayer`
// **Подорожник / the Plantain** — приложил — и зажило — `group.unhold`; `background.nhr_goblin_shaman`; `background.hackflows_herbalist + trait.teamplayer`; `background.hackflows_herbalist + trait.optimist`; `background.vagabond + trait.survivor`; `background.hackflows_drifter + trait.survivor`; `background.messenger + trait.survivor`; `perk.necro.regeneration`; `group.unhold + trait.survivor`; `background.nhr_goblin_shaman + trait.teamplayer`
**Шуба / Fur Coat** — скорняк уже спрашивал почём — `background.nhr_unhold_frost`; `background.hunter + trait.greedy`; `background.poacher + trait.greedy`; `group.noble + trait.greedy`; `trait.fat + trait.tough`; `trait.elem_fear_ice + trait.greedy`; `background.nhr_unhold_frost + trait.greedy`
// **Сугроб / the Snowdrift** — думали, сугроб, а он встал — `background.nhr_unhold_frost`; `background.nhr_unhold_frost + trait.hesitant`; `trait.fat + trait.hesitant`; `trait.huge + trait.hesitant`; `trait.fat + attr.Initiative.low`; `trait.elem_fear_ice + trait.hesitant`; `trait.elem_fear_ice + trait.fat`
**Снеговик / the Snowman** — слепили на совесть, морковку съел — `background.nhr_unhold_frost`; `background.nhr_unhold_frost + trait.gluttonous`; `trait.fat + trait.dumb`; `trait.elem_fear_fire + trait.fat`; `trait.elem_fear_fire + trait.hesitant`; `background.farmhand + trait.elem_fear_fire`; `trait.elem_fear_ice + trait.optimist`
// **Сосулька / the Icicle** — под таким лучше не стоять — `background.nhr_unhold_frost`; `background.nhr_unhold_frost + trait.drunkard`; `trait.elem_fear_ice + trait.huge`; `trait.elem_fear_ice + trait.drunkard`; `trait.huge + attr.Hitpoints.low`; `weapon.spear + trait.elem_fear_ice`; `perk.elem_ice_affinity`
**Дед Мороз / Father Frost** — с севера, бородатый, гостинцы раздаёт дубиной — `background.nhr_unhold_frost`; `background.nhr_unhold_frost + trait.optimist`; `background.peddler + trait.optimist`; `background.retired_soldier + trait.optimist`; `background.retired_soldier + trait.drunkard`; `background.thief + trait.optimist`; `trait.elem_fear_ice + trait.optimist`; `perk.elem_ice_affinity`
// **Духи / the Perfume** — слышно за версту, если ветер от него — `background.nhr_unhold_bog`; `background.nhr_nachzehrer`; `background.ratcatcher + trait.optimist`; `background.miner + trait.cocky`; `background.butcher + trait.cocky`; `background.fisherman + trait.cocky`; `background.beggar + trait.optimist`; `group.noble + trait.cocky`; `background.nhr_unhold_bog + trait.cocky`; `background.nhr_nachzehrer + trait.cocky`
// **Баня / the Bathhouse** — давно по нему плачет — `background.nhr_unhold_bog`; `background.nhr_unhold_bog + trait.optimist`; `trait.fat + trait.drunkard`; `trait.elem_fear_ice + trait.drunkard`; `background.ratcatcher + trait.optimist`; `background.miner + trait.drunkard`; `background.miner + trait.optimist`
// **Кочка / the Hummock** — присел на такую — а она с глазами — `background.nhr_unhold_bog`; `background.nhr_unhold_bog + trait.hesitant`; `trait.clumsy + trait.clubfooted`; `trait.clumsy + trait.dumb`; `trait.clumsy + attr.Initiative.low`; `trait.tiny + trait.fat`; `trait.tiny + trait.hesitant`
// **Тина / Pond Scum** — свисает, капает, тянется следом — `background.nhr_unhold_bog`; `background.fisherman + trait.hesitant`; `background.fisherman + trait.disloyal`; `background.fisherman + trait.insecure`; `trait.weasel + trait.hesitant`; `background.nhr_unhold_bog + trait.loyal`
// **Кикимора / Bog Hag** — болотная красота — `background.nhr_unhold_bog`; `background.nhr_hexe`; `trait.ailing + trait.pessimist`; `trait.ailing + trait.irrational`; `background.hackflows_herbalist + trait.pessimist`; `background.hackflows_herbalist + trait.irrational`; `background.hackflows_druid + trait.night_owl`; `background.nhr_unhold_bog + trait.superstitious`; `background.nhr_hexe + trait.superstitious`
// **Клюква / the Cranberry** — на болоте вырос, оттого и кислый — `background.nhr_unhold_bog`; `background.nhr_unhold_bog + trait.pessimist`; `trait.bleeder + trait.pessimist`; `trait.bleeder + trait.optimist`; `trait.bleeder + trait.craven`; `background.fisherman + trait.pessimist`; `background.hackflows_herbalist + trait.pessimist`

## Альп и гейст

// **Колыбельная / the Lullaby** — споёт — и не проснёшься — `background.nhr_alp`; `background.minstrel`; `background.minstrel + trait.hesitant`; `weapon.mace + trait.brute`; `weapon.mace + trait.strong`; `weapon.mace + trait.teamplayer`; `weapon.hammer + trait.strong`; `background.nhr_alp + trait.teamplayer`
// **Перина / the Featherbed** — рядом с ним сразу тянет прилечь — `background.nhr_alp`; `trait.fat + trait.teamplayer`; `trait.fat + trait.hesitant`; `trait.fat + attr.Initiative.low`; `group.noble + attr.Stamina.low`; `background.nhr_alp + trait.optimist`
**Зевок / the Yawn** — зевнул один — легла вся шеренга — `background.nhr_alp`; `background.nhr_alp + trait.hesitant`; `trait.hesitant + attr.Stamina.low`; `trait.hesitant + trait.night_owl`; `trait.night_owl + attr.Stamina.low`; `background.hackflows_town_watchman + trait.hesitant`; `background.hackflows_town_watchman + attr.Stamina.low`
// **Бессонница / the Insomnia** — с ним в одном шатре глаз не сомкнёшь — `background.nhr_alp`; `trait.night_owl + trait.paranoid`; `trait.superstitious + trait.paranoid`; `background.hackflows_town_watchman + trait.paranoid`; `background.hackflows_town_watchman + trait.night_owl`; `background.killer_on_the_run + trait.paranoid`; `injury.traumatized`; `background.nhr_alp + trait.paranoid`
**Туши Свет / Lights Out** — глянул — и темно в глазах — `background.nhr_alp`; `background.nhr_alp + trait.night_owl`; `trait.night_owl + trait.bloodthirsty`; `trait.night_blind + trait.paranoid`; `trait.night_blind + trait.craven`; `weapon.mace + trait.strong`; `weapon.mace + trait.night_owl`; `weapon.mace + trait.brute`; `weapon.flail + trait.brute`; `trait.brute + trait.strong`; `perk.head_hunter`
// **Сметана / Sour Cream** — белый, как из крынки вылез — `background.nhr_alp`; `background.nhr_necrosavant`; `trait.ailing + trait.fat`; `trait.ailing + trait.craven`; `trait.craven + attr.Hitpoints.low`; `background.farmhand + trait.fragile`; `background.farmhand + trait.fat`; `background.nhr_alp + trait.ailing`; `background.nhr_necrosavant + trait.ailing`
// **Простыня / the Bedsheet** — летает белое и воет — `background.nhr_geist`; `background.nhr_alp`; `trait.craven + trait.fear_undead`; `trait.ailing + trait.fear_undead`; `trait.superstitious + trait.fear_undead`; `background.servant + trait.fear_undead`; `background.servant + trait.craven`; `background.nhr_geist + trait.optimist`
// **Холодец / the Aspic** — холодный, прозрачный и трясётся — `background.nhr_geist`; `background.nhr_geist + trait.insecure`; `trait.fat + trait.craven`; `trait.fat + trait.insecure`; `trait.fat + trait.elem_fear_ice`; `background.hackflows_cook + trait.fat`; `background.hackflows_cook + trait.craven`; `background.butcher + trait.craven`
// **Пустое Место / the Nobody** — сквозь него видно костёр — `background.nhr_geist`; `background.nhr_geist + trait.insecure`; `trait.insecure + trait.tiny`; `trait.insecure + trait.fragile`; `trait.insecure + attr.MeleeSkill.low`; `perk.dodge + trait.insecure`; `background.servant + trait.insecure`; `injury.missing_nose`
**Покойничек / Dear Departed** — о нём либо хорошо, либо ничего — `background.nhr_geist`; `background.nhr_necrosavant`; `group.necro + trait.ailing`; `background.gravedigger`; `background.graverobber`; `perk.nine_lives`; `trait.ailing + trait.pessimist`; `trait.ailing + attr.Hitpoints.low`; `trait.deathwish + trait.pessimist`
// **Вчерашний / Yesterday** — его время уже прошло, а он ходит — `background.nhr_geist`; `background.nhr_necrosavant`; `trait.drunkard + trait.hesitant`; `trait.drunkard + trait.pessimist`; `trait.hesitant + trait.dumb`; `background.retired_soldier + trait.drunkard`; `background.retired_soldier + trait.pessimist`; `background.historian + trait.hesitant`; `background.nhr_geist + trait.hesitant`; `background.nhr_necrosavant + trait.pessimist`
// **Соловей / the Nightingale** — как запоёт, так уши и закладывает — `background.nhr_geist`; `background.nhr_orc_berserker`; `background.minstrel`; `background.raider + trait.cocky`; `background.raider + trait.optimist`; `trait.iron_lungs + trait.cocky`; `trait.iron_lungs + trait.optimist`; `trait.asthmatic + trait.cocky`; `background.minstrel + trait.asthmatic`; `background.nhr_geist + trait.cocky`
// **Вой / the Howl** — слышно раньше, чем видно — `background.nhr_geist`; `background.nhr_goblin_wolfrider`; `trait.iron_lungs + trait.pessimist`; `trait.pessimist + trait.night_owl`; `background.houndmaster + trait.pessimist`; `background.wildman + trait.night_owl`; `background.hackflows_berserker + trait.iron_lungs`; `trait.feral`; `background.nhr_geist + trait.pessimist`; `background.nhr_goblin_wolfrider + trait.night_owl`

## Нахцерер

**Гурман / the Gourmet** — предпочитает выдержанное — `background.nhr_nachzehrer`; `trait.gluttonous + cost.high`; `group.noble + trait.gluttonous`; `background.ratcatcher + trait.gluttonous`; `background.beggar + trait.gluttonous`; `background.hackflows_cook + trait.gluttonous`; `background.fisherman + trait.gluttonous`; `background.nhr_nachzehrer + trait.cocky`; `background.butcher + trait.gluttonous`; `background.hackflows_barkeep + trait.gluttonous`; `trait.gluttonous + trait.fat`; `trait.gluttonous + trait.cocky`; `trait.fat + trait.cocky`; `perk.necro.blood_sucking`
// **Объедки / the Leftovers** — что останется, то его; а что останется от тебя? — `background.nhr_nachzehrer`; `background.nhr_nachzehrer + trait.greedy`; `group.pauper + trait.gluttonous`; `background.beggar`; `background.servant + trait.gluttonous`; `background.cripple + trait.gluttonous`; `background.refugee + trait.gluttonous`
// **Добавка / Second Helping** — бой кончился, а он ещё не наелся — `background.nhr_nachzehrer`; `background.nhr_nachzehrer + trait.gluttonous`; `trait.gluttonous + trait.fat`; `trait.gluttonous + trait.bloodthirsty`; `trait.gluttonous + trait.strong`; `trait.gluttonous + trait.impatient`; `background.brawler + trait.bloodthirsty`
**Проглот / the Gulper** — целиком, с сапогами — `background.nhr_nachzehrer`; `background.nhr_nachzehrer + trait.gluttonous`; `trait.gluttonous`; `trait.gluttonous + trait.impatient`; `trait.gluttonous + trait.huge`; `trait.gluttonous + trait.tiny`; `background.beggar + trait.gluttonous`
// **Ужин / the Supper** — зовёт на ужин, меню не говорит — `background.nhr_nachzehrer`; `background.nhr_necrosavant`; `trait.fat + trait.fear_beasts`; `trait.fat + trait.craven`; `background.hackflows_cook + trait.fear_beasts`; `background.shepherd + trait.fear_beasts`; `background.hackflows_cook + trait.teamplayer`; `background.nhr_nachzehrer + trait.teamplayer`
// **Чистюля / Neat Freak** — после него на поле ни косточки — `background.nhr_nachzehrer`; `background.nhr_unhold_bog`; `trait.paranoid + trait.superstitious`; `background.miner + trait.cocky`; `background.gravedigger + trait.determined`; `background.butcher + trait.bloodthirsty`; `group.noble + trait.insecure`; `background.nhr_nachzehrer + trait.determined`
// **Помойка / Slop Pit** — всё туда — `background.nhr_nachzehrer`; `background.nhr_nachzehrer + trait.tough`; `trait.gluttonous + trait.tough`; `group.pauper + trait.gluttonous`; `background.ratcatcher + trait.gluttonous`; `background.ratcatcher + trait.drunkard`
// **Поминки / the Wake** — ни одних не пропустил — `background.nhr_nachzehrer`; `background.nhr_necromancer`; `trait.drunkard + trait.pessimist`; `trait.drunkard + trait.deathwish`; `background.gravedigger + trait.drunkard`; `background.gravedigger + trait.gluttonous`; `background.executioner + trait.drunkard`; `background.monk + trait.drunkard`

## Некромант и некросавант

**Подъём / Rise and Shine** — скомандовал — и встали, хоть и мёртвые — `group.necro`; `perk.adrenaline + trait.impatient`; `perk.nine_lives + trait.optimist`; `perk.recover + trait.survivor`; `background.retired_soldier + trait.impatient`; `background.hackflows_town_watchman + trait.impatient`; `group.necro + trait.impatient`
// **Перекличка / Roll Call** — убитые тоже отзываются — `background.nhr_necromancer`; `background.retired_soldier + trait.paranoid`; `background.retired_soldier + trait.determined`; `background.militia + trait.paranoid`; `background.militia + trait.loyal`; `background.hackflows_town_watchman + trait.determined`; `background.nhr_necromancer + trait.determined`
// **Вербовщик / the Recruiter** — берёт всех, согласия не спрашивает — `background.nhr_necromancer`; `background.manhunter`; `background.manhunter + trait.greedy`; `background.retired_soldier + trait.cocky`; `background.sellsword + trait.greedy`; `background.sellsword + trait.teamplayer`; `background.hackflows_con_artist + trait.lucky`; `background.nhr_necromancer + trait.greedy`
**Второй Шанс / Second Chance** — помер — не повод прохлаждаться — `group.necro`; `perk.nine_lives + trait.optimist`; `perk.hold_out + trait.survivor`; `background.deserter + trait.survivor`; `background.deserter + trait.lucky`; `background.cripple + trait.determined`; `background.thief + trait.survivor`; `background.raider + trait.optimist`; `group.necro + trait.optimist`
// **Графин / the Decanter** — вроде граф, а внутри красное — `background.nhr_necrosavant`; `group.noble + trait.drunkard`; `background.disowned_noble + trait.drunkard`; `background.bastard + trait.drunkard`; `background.hackflows_barkeep + trait.drunkard`; `background.hackflows_barkeep + trait.fragile`; `background.nhr_necrosavant + trait.cocky`
// **Красное Сухое / Dry Red** — любимое; сам тоже высох — `background.nhr_necrosavant`; `trait.drunkard + trait.bloodthirsty`; `trait.drunkard + trait.bleeder`; `group.noble + trait.bloodthirsty`; `background.hackflows_barkeep + trait.drunkard`; `perk.necro.blood_sucking`; `background.nhr_necrosavant + trait.optimist`
// **Винодел / the Vintner** — давит красное босиком — `background.nhr_necrosavant`; `background.nhr_necrosavant + trait.bloodthirsty`; `trait.drunkard + trait.bloodthirsty`; `background.hackflows_barkeep + trait.drunkard`; `background.hackflows_barkeep + trait.greedy`; `background.monk + trait.drunkard`; `background.farmhand + trait.drunkard`
// **Прадед / Great-Grandpa** — моложе его в отряде все, включая крепость — `background.nhr_necrosavant`; `background.retired_soldier + trait.pessimist`; `background.retired_soldier + trait.survivor`; `background.retired_soldier + trait.ailing`; `background.historian + trait.ailing`; `background.apprentice + trait.pessimist`; `background.apprentice + trait.hesitant`; `background.swordmaster`; `background.nhr_necrosavant + trait.pessimist`
// **Похмелье / the Hangover** — бледный, света не любит, пить хочет — `background.nhr_necrosavant`; `trait.drunkard + trait.ailing`; `trait.drunkard + trait.pessimist`; `trait.drunkard + trait.impatient`; `trait.drunkard + attr.Initiative.low`; `background.hackflows_barkeep + trait.drunkard`; `background.monk + trait.drunkard`; `background.nhr_necrosavant + trait.hesitant`
// **Загар / the Suntan** — солнце видел, ему не понравилось — `background.nhr_necrosavant`; `background.nhr_alp`; `background.farmhand + trait.ailing`; `background.miner + trait.ailing`; `background.miner + trait.optimist`; `background.farmhand + trait.elem_fear_fire`; `trait.night_owl + trait.ailing`; `background.nomad`; `background.nhr_necrosavant + trait.optimist`

## Ведьма

**Бабуля / Granny** — на вид двадцать, пирожкам триста — `background.nhr_hexe`; `trait.ailing + trait.insecure`; `trait.superstitious + trait.insecure`; `trait.superstitious + trait.pessimist`; `background.hackflows_herbalist + trait.superstitious`; `background.hackflows_herbalist + trait.teamplayer`; `background.servant + trait.superstitious`; `background.nhr_hexe + trait.ailing`
**Невеста / the Bride** — женихи были, все кончились — `background.nhr_hexe`; `background.nhr_hexe + trait.optimist`; `trait.hesitant + trait.insecure`; `trait.tiny + trait.hesitant`; `group.noble + trait.insecure`; `background.apprentice + trait.insecure`; `background.servant + trait.insecure`; `background.eunuch`
**Приворот / Love Potion** — а ведь капитан её брать не хотел — `background.nhr_hexe`; `background.hackflows_herbalist + trait.cocky`; `background.hackflows_herbalist + trait.loyal`; `background.hackflows_con_artist + trait.cocky`; `background.hackflows_con_artist + trait.superstitious`; `background.hackflows_druid`; `background.nhr_hexe + trait.greedy`
// **Любовь Моя / My Beloved** — так её зовут все, кого завтра хоронить — `background.nhr_hexe`; `trait.loyal + trait.insecure`; `background.minstrel + trait.cocky`; `background.minstrel + trait.optimist`; `background.executioner + trait.loyal`; `group.noble + trait.optimist`; `background.hackflows_torturer`; `background.nhr_hexe + trait.loyal`
// **Разлучница / the Homewrecker** — своих со своими ссорит — `background.nhr_hexe`; `background.nhr_hexe + trait.disloyal`; `weapon.axe + trait.bloodthirsty`; `weapon.axe + trait.strong`; `weapon.axe + trait.disloyal`; `weapon.cleaver + trait.bloodthirsty`; `background.lumberjack + trait.disloyal`; `background.executioner`
// **Зеркальце / Hand Mirror** — кто хорош? а ударишь её — больно тебе — `background.nhr_hexe`; `background.nhr_hexe + trait.cocky`; `trait.cocky + trait.fragile`; `trait.cocky + trait.athletic`; `group.noble + trait.cocky`; `background.thief + trait.cocky`; `injury.missing_nose`
// **Помело / the Broomstick** — летает, метёт и болтает лишнее — `background.nhr_hexe`; `background.nhr_hexe + trait.swift`; `trait.cocky + trait.disloyal`; `weapon.polearm + trait.cocky`; `weapon.polearm + trait.clumsy`; `background.daytaler + trait.impatient`; `background.caravan_hand + trait.cocky`; `background.daytaler + trait.cocky`
// **Царевна-лягушка / Frog Princess** — днём одна, ночью другая — `background.nhr_hexe`; `group.goblin + trait.cocky`; `group.noble + trait.insecure`; `group.noble + trait.tiny`; `trait.tiny + trait.cocky`; `trait.fragile + trait.cocky`; `background.bastard + trait.cocky`

## Шрат

**Табуретка / the Stool** — плотник смотрит на него и мечтает — `background.nhr_schrat`; `background.nhr_schrat + trait.insecure`; `background.brawler + trait.drunkard`; `background.brawler + trait.strong`; `background.hackflows_barkeep + trait.tiny`; `background.hackflows_barkeep + trait.drunkard`; `background.hackflows_carpenter`
**Дрова / the Firewood** — в холодную ночь на него странно косятся — `background.nhr_schrat`; `background.nhr_schrat + trait.pessimist`; `trait.drunkard + trait.clumsy`; `trait.drunkard + attr.MeleeSkill.low`; `weapon.axe + trait.dumb`; `weapon.axe + trait.strong`; `background.lumberjack + trait.drunkard`; `background.lumberjack + trait.elem_fear_fire`
// **Жёлудь / the Acorn** — это он ещё маленький — `background.nhr_schrat`; `background.nhr_schrat + trait.optimist`; `trait.tiny + trait.survivor`; `trait.tiny + trait.determined`; `background.squire + trait.determined`; `background.apprentice + trait.strong`; `background.apprentice + trait.determined`; `background.apprentice + trait.tough`
**Шишка / Pine Cone** — упала с дерева; большая шишка — `background.nhr_schrat`; `group.noble + trait.cocky`; `cost.high + trait.cocky`; `perk.steel_brow + trait.cocky`; `perk.steel_brow + trait.clumsy`; `trait.clumsy + trait.impatient`; `background.lumberjack + trait.cocky`
// **Ёлка / Fir Tree** — стоит нарядный, а трогать колко — `background.nhr_schrat`; `background.nhr_schrat + trait.optimist`; `weapon.spear + trait.huge`; `trait.huge + trait.cocky`; `background.lumberjack + trait.optimist`; `background.lumberjack + trait.elem_fear_ice`; `group.noble + trait.cocky`
**Дупло / Tree Hollow** — внутри пусто, зато белки — `background.nhr_schrat + trait.dumb`; `background.nhr_schrat`; `trait.dumb + trait.hesitant`; `trait.dumb + trait.gluttonous`; `trait.dumb + trait.iron_jaw`; `background.lumberjack + trait.dumb`; `injury.brain_damage`; `injury.missing_eye`
// **Дятел / the Woodpecker** — долбит одно и то же; а этого — долбят — `background.nhr_schrat`; `trait.dumb + trait.determined`; `trait.dumb + trait.impatient`; `weapon.hammer + trait.dumb`; `weapon.hammer + trait.determined`; `perk.steel_brow + trait.dumb`; `background.lumberjack + trait.dumb`; `background.farmhand + trait.dumb`
// **Короед / Bark Beetle** — завёлся и точит — `background.nhr_schrat`; `background.nhr_goblin_shaman`; `group.pauper + trait.gluttonous`; `trait.tiny + trait.gluttonous`; `background.lumberjack + trait.gluttonous`; `background.refugee + trait.gluttonous`; `background.lumberjack + trait.greedy`; `background.nhr_schrat + trait.ailing`; `background.nhr_goblin_shaman + trait.weasel`

## Пустыня: Blazing Deserts+

// **Ценник / Price Tag** — сперва цена, потом «здравствуй» — `background.crownling`; `cost.high + trait.greedy`; `cost.high + attr.MeleeSkill.low`; `background.sellsword + trait.greedy`; `background.peddler + trait.greedy`; `background.sellsword + trait.cocky`; `background.hackflows_bounty_hunter + trait.greedy`
// **Наценка / the Markup** — вчера стоил дешевле — `background.crownling`; `background.crownling + trait.greedy`; `cost.high + trait.cocky`; `cost.high + trait.ailing`; `cost.high + trait.hesitant`; `background.peddler + trait.greedy`; `background.peddler + trait.disloyal`; `background.sellsword + trait.cocky`; `background.hackflows_barkeep + trait.greedy`
// **Позолота / the Gilt** — блестит сверху, поскреби — головорез — `background.crownling`; `background.priest`; `group.noble + trait.disloyal`; `group.noble + attr.MeleeSkill.low`; `background.disowned_noble + trait.cocky`; `background.gladiator + trait.cocky`; `background.hackflows_painter`
// **Расписка / the IOU** — расплатился за себя сам, бумага при нём — `background.indemnifier`; `background.gambler + trait.greedy`; `background.gambler + trait.disloyal`; `background.gambler + trait.pessimist`; `background.gambler + trait.lucky`; `background.peddler + trait.disloyal`; `background.slave + trait.pessimist`; `background.indemnifier + trait.pessimist`
// **Казарма / the Barracks** — там вырос, там и остался — `background.indemnifier`; `background.retired_soldier + trait.loyal`; `background.retired_soldier + trait.teamplayer`; `background.militia + trait.determined`; `background.militia + trait.teamplayer`; `background.sellsword + trait.drunkard`; `background.deserter + trait.pessimist`; `background.indemnifier + trait.determined`
// **Проповедь / the Sermon** — начал с утра, конца не видно — `background.priest`; `background.monk + trait.determined`; `background.monk + trait.loyal`; `background.monk + trait.pessimist`; `background.monk + trait.drunkard`; `background.flagellant + trait.determined`; `background.paladin + trait.cocky`
// **Коврик / Prayer Mat** — молится на нём, на нём же и лежит — `background.priest`; `background.priest + trait.fainthearted`; `trait.craven + trait.insecure`; `trait.insecure + attr.MeleeDefense.low`; `background.servant + trait.insecure`; `background.monk + trait.insecure`; `background.monk + trait.fainthearted`; `background.slave + trait.insecure`; `background.slave + trait.hesitant`
// **Затмение / the Eclipse** — предсказал одно, случилось на всех — `background.priest`; `background.priest + trait.pessimist`; `trait.superstitious + trait.pessimist`; `trait.superstitious + trait.night_blind`; `trait.fat + trait.huge`; `background.cultist + trait.irrational`; `background.cultist + trait.pessimist`; `injury.brain_damage`
**Клад / Buried Hoard** — ищет клад, а сам — подарок — `background.treasure_hunter`; `background.treasure_hunter + trait.greedy`; `trait.greedy + trait.lucky`; `trait.greedy + trait.dumb`; `background.graverobber + trait.lucky`; `background.gravedigger + trait.lucky`; `background.farmhand + trait.lucky`; `background.thief + trait.lucky`
// **Крестик / X Marks** — на карте крестик, над ним потом тоже — `background.treasure_hunter`; `background.treasure_hunter + trait.pessimist`; `background.gravedigger + trait.pessimist`; `background.gravedigger + trait.superstitious`; `background.witchhunter + trait.determined`; `background.monk + trait.pessimist`; `background.hackflows_cartographer`; `background.hackflows_cartographer + trait.lucky`; `background.tailor + trait.dexterous`
// **Мумия / the Mummy** — из гробницы вылез, бинты прихватил — `background.treasure_hunter`; `background.nhr_necrosavant`; `trait.bleeder + perk.nine_lives`; `trait.bleeder + trait.ailing`; `perk.hold_out + trait.bleeder`; `background.graverobber + trait.paranoid`; `background.graverobber + trait.ailing`; `background.anatomist`; `background.hackflows_leper`; `background.treasure_hunter + trait.ailing`

## Укротитель

**Зверинец / the Menagerie** — с ним заводятся все, кроме людей — `background.companions_beastmaster`; `background.houndmaster + trait.teamplayer`; `background.houndmaster + trait.irrational`; `background.ratcatcher + trait.teamplayer`; `background.hackflows_falconer`; `background.companions_beastmaster + trait.teamplayer`
// **Намордник / Muzzle Strap** — неясно, на кого надевать — `background.companions_beastmaster`; `background.companions_beastmaster + trait.brute`; `trait.iron_jaw + trait.bloodthirsty`; `trait.iron_jaw + trait.brute`; `trait.iron_jaw + trait.cocky`; `background.houndmaster + trait.bloodthirsty`; `background.wildman + trait.bloodthirsty`; `background.hackflows_berserker + trait.iron_jaw`; `injury.missing_nose`
// **Поводок / the Leash** — кто кого ведёт — вопрос — `background.companions_beastmaster`; `trait.loyal + trait.impatient`; `trait.loyal + trait.bloodthirsty`; `background.houndmaster + trait.hesitant`; `background.houndmaster + trait.loyal`; `background.manhunter + trait.loyal`; `background.squire + trait.loyal`; `background.hackflows_bodyguard + trait.loyal`
// **Кормушка / the Feeder** — кормил с рук, пока было чем — `background.companions_beastmaster`; `trait.fat + trait.teamplayer`; `background.houndmaster + trait.fat`; `background.hackflows_cook + trait.teamplayer`; `background.hackflows_cook + trait.gluttonous`; `background.shepherd + trait.teamplayer`; `background.farmhand + trait.teamplayer`; `background.companions_beastmaster + trait.fat`

## Черты

// **Шапка Долой / Hats Off** — завидит герб — уже без шапки — `trait.ph_fear_nobles`; `trait.ph_fear_nobles + group.lowborn`; `group.lowborn + trait.insecure`; `background.slave + trait.insecure`; `weapon.axe + trait.bloodthirsty`; `background.servant + trait.insecure`; `background.farmhand + trait.insecure`; `background.beggar + trait.insecure`; `background.executioner`; `trait.legend_fear_nobles`
// **Ваша Милость / Your Grace** — на всякий случай так зовёт всех — `trait.ph_fear_nobles`; `group.pauper + trait.cocky`; `group.lowborn + trait.cocky`; `group.noble + trait.insecure`; `background.apprentice + trait.cocky`; `background.bastard + trait.cocky`; `background.disowned_noble`; `trait.legend_fear_nobles`
// **Крепостной / the Bondsman** — барина нет, а спина помнит — `trait.ph_fear_nobles + group.lowborn`; `background.farmhand + trait.ph_fear_nobles`; `background.farmhand + trait.loyal`; `background.farmhand + trait.insecure`; `background.slave + trait.hesitant`; `background.servant + trait.loyal`; `background.servant + trait.hesitant`; `trait.legend_fear_nobles`
**Красный Петух / Red Rooster** — пустил такого в барскую усадьбу — `trait.ph_hate_nobles`; `trait.ph_hate_nobles + group.lowborn`; `trait.cocky + trait.impatient`; `trait.cocky + trait.irrational`; `background.raider + trait.impatient`; `background.raider + trait.irrational`; `background.killer_on_the_run + trait.impatient`; `background.hackflows_dissenter`; `perk.elem_fire_affinity`
// **Бунт / the Riot** — где двое слушают, там уже начал — `trait.ph_hate_nobles`; `trait.ph_hate_nobles + trait.impatient`; `trait.disloyal + trait.impatient`; `background.deserter + trait.disloyal`; `background.hackflows_folk_hero + trait.impatient`; `background.slave + trait.disloyal`; `background.farmhand + trait.disloyal`; `background.hackflows_dissenter`
// **Корона Набекрень / Crooked Crown** — поправил бы вместе с головой — `trait.ph_hate_nobles`; `background.crownling + trait.cocky`; `trait.cocky + trait.irrational`; `group.noble + trait.drunkard`; `group.noble + trait.irrational`; `background.bastard + trait.cocky`; `background.bastard + trait.drunkard`; `background.disowned_noble + trait.drunkard`
// **Жаворонок / Early Bird** — встал до зари и всех поднял — `trait.ph_keener_trait`; `trait.ph_keener_trait + trait.optimist`; `trait.optimist + attr.Initiative.high`; `trait.night_blind + trait.optimist`; `trait.night_blind + trait.impatient`; `background.farmhand + trait.optimist`; `background.shepherd + trait.optimist`; `background.hackflows_town_watchman + trait.impatient`
**Выскочка / the Upstart** — не просили, а он уже сделал — `trait.ph_keener_trait`; `trait.ph_keener_trait + trait.impatient`; `trait.cocky + trait.impatient`; `trait.cocky + attr.Initiative.high`; `perk.student + trait.cocky`; `group.lowborn + trait.cocky`; `background.bastard + trait.cocky`; `background.squire + trait.impatient`; `background.apprentice + trait.cocky`
// **Пример / Good Example** — всем его в пример, за это и не любят — `trait.ph_keener_trait`; `trait.ph_keener_trait + trait.loyal`; `trait.loyal + trait.determined`; `trait.loyal + trait.brave`; `trait.drunkard + trait.disloyal`; `trait.drunkard + trait.weasel`; `perk.student + trait.loyal`; `background.squire + trait.loyal`; `background.apprentice + trait.loyal`; `background.paladin`
// **Есть Идея / I Have an Idea** — после этих слов все берутся за щиты — `trait.cp_creative`; `trait.cp_creative + trait.irrational`; `trait.bright + trait.irrational`; `trait.bright + trait.impatient`; `trait.bright + trait.optimist`; `trait.dumb + trait.optimist`; `trait.dumb + trait.irrational`; `perk.fast_adaption + trait.bright`; `background.anatomist`
**Затейник / the Prankster** — скучно не будет, целы — не обещал — `trait.bright + trait.optimist`; `trait.dexterous + trait.irrational`; `trait.dexterous + trait.optimist`; `background.minstrel + trait.bright`; `background.juggler`; `background.hackflows_torturer`
// **Фокус / the Trick** — следи за левой рукой — `trait.cp_creative`; `trait.cp_creative + trait.dexterous`; `perk.quick_hands + trait.dexterous`; `background.hackflows_con_artist + trait.dexterous`; `background.gambler + trait.dexterous`; `background.thief + trait.dexterous`; `background.minstrel + trait.dexterous`; `background.juggler`
**На Все Руки / Jack of Trades** — и швец, и жнец, и в глаз даст — `trait.master`; `perk.gifted + trait.dexterous`; `perk.quick_hands + trait.bright`; `background.daytaler + trait.dexterous`; `background.daytaler + trait.bright`; `background.apprentice + trait.bright`; `background.farmhand + trait.dexterous`; `background.vagabond + trait.dexterous`
**Белая Ворона / White Crow** — слишком хорош для этой компании — `trait.master`; `trait.master + group.lowborn`; `group.noble + trait.insecure`; `group.peaceful + trait.brave`; `group.peaceful + trait.fearless`; `group.peaceful + trait.bloodthirsty`; `group.lowborn + perk.gifted + trait.bright`; `background.hackflows_outlander`
// **Козырь / Trump Card** — придержи до последнего — `trait.master`; `perk.gifted + trait.lucky`; `trait.lucky + trait.bright`; `cost.high + trait.lucky`; `background.gambler + trait.lucky`; `background.gambler + trait.disloyal`; `background.gambler + trait.bright`
// **Сокровище / the Treasure** — нашли в канаве, цены нет — `trait.master`; `background.treasure_hunter`; `background.nhr_hexe`; `trait.greedy + trait.lucky`; `trait.dumb + trait.clumsy`; `cost.high + trait.disloyal`; `cost.high + trait.clumsy`; `group.pauper + perk.gifted`; `group.pauper + attr.MeleeSkill.high`
