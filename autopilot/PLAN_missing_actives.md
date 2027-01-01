# Автопилот: неиспользуемые активные способности модов

## Запрос пользователя

> Some of the newer mods I installed, i.e. Black Pyramid or whatnot add some new weapons, i.e.
> Anatimists starting weird knife and it looks like Autopilot New doesnt use its skills.
> Please fix. Probably just need to add them to some behavior, like attack_default. Find any new
> active skills in there and if that is simple like that then fix. If not then make a list of all
> the active skills in any installed mods that wont be used and make recommendations

> But fix that anatomists knife before doing the hard stuff

> make a list of what's need to be implemented. Group by simplicity of implementation

## Факты

Обследованы все 80 зипов из `DATA_DIR`. Найдено 96 определений `m.ID = "actives.*"`, из них
64 упоминались в каком-либо `PossibleSkills` (ваниль + моды + `mods/`).

- Агент брата — `military_melee_agent` / `military_ranged_agent` плюс список из
  `autopilot/hooks/player.nut:67-94`. Способность попадает в игру, только если её ID лежит в
  `PossibleSkills` поведения, которое реально добавлено этому агенту.
- `m.AIBehaviorID` (`autopilot/hooks/player.nut:143-146`) добавляет агенту *поведение*, но не
  кладёт ID скилла в его `PossibleSkills` — это Reforged делает отдельными хуками
  (`mod_reforged/hooks/ai/tactical/behaviors/ai_attack_default.nut`).
- Reforged содержит 11 собственных behavior-файлов (`scripts/ai/tactical/behaviors/ai_rf_*.nut`) —
  ровно под те 11 скиллов, что объявляют `AIBehaviorID` с RF-шным ID. Все они носятся врагами
  (драугры, вампиры, сержанты). Для скиллов игровых перков поведений нет: `grep -rn rf_sprint` по
  моду даёт только определение, эффект, строку тултипа и `perk_footwork.nut`.
- RF-агенты (`rf_military_sergeant_agent` и др.) — наследники ванильных с подкруткой
  `PreferCarefulEngage`/`PreferWait`, новых поведений не добавляют.
- `ai_boost_morale` есть только у `goblin_leader_agent`; ни один мод и ни один из `mods/` его не
  добавляет. В `onEvaluate` (`ai_boost_morale.nut:33`) отказ, если сам в ZoC врага.
- `ai_throw_bomb` намеренно отключён (`player.nut:88`): не смотрит в offhand/рюкзак, плюс своя
  бухгалтерия `BombsMax`/`hasEmptySlot` (`ai_throw_bomb.nut:11,56`).
- `ai_charge` скилл не применяет: `onEvaluate` только выставляет `EngageRange*` и всегда
  возвращает `Score.Zero`. Рывок выполняет `ai_engage_melee` — `actives.charge` лежит в его
  `PossibleSkills` (`ai_engage_melee.nut:9-13`), применение на строке 1421.
- `ai_always_use` агенту брата не добавлен. Условий в `onEvaluate` кроме «не оглушён / не бежит /
  скилл доступен» нет, `onExecute` делает `use(_entity.getTile())` — годится для самобафов.
- Шаблоны для новых поведений уже есть: `autopilot_unleash_dog` (призыв на соседний тайл),
  `autopilot_heal_ally` (лечение союзника с выбором самого пострадавшего).

## Сделано

Одна строка в существующий `PossibleSkills` — всё, что подошло без новой логики:

- `ai_attack_default`: `ph_scalpel_stab`, `ph_vivisect` (скальпель анатома), `ph_whack`,
  `ph_magic_bonk`, `ph_bro_slap`
- `ai_attack_bow`: `rf_arrow_to_the_knee`
- `autopilot_unleash_dog`: `ph_unleash_dreadwolf`
- `ai_engage_melee`: `rf_swordmaster_charge` (перк Juggernaut) — по полям копия ванильного
  `charge` (`UtilityTargeted`, `IsTargetingActor = false`, дальность 1–2, `MaxLevelDifference 1`),
  отличается только ценой в AP

Подключены агенту брата два ванильных поведения (`player.nut`) с пушем ID:

- `ai_always_use` ← `ph_coat_with_spider_poison` (Poison Pot, самобаф оружия на бой)
- `ai_boost_morale` ← `rf_encourage` (перк Supporter)

Обе вписаны безопасно: их ванильные скиллы (`crack_the_whip`, `goblin_whip`, `explode`,
`load_mortar`, `geomancy`, `raise_all_undead`) выдаются напрямую сущностям врагов, не предметам,
так что брат их получить не может — поведения простаивают, пока у него нет модовского скилла.

`autopilot_regrowth` переименован в `autopilot_heal_ally` (`AP_Regrowth` → `AP_HealAlly`) и
обобщён на второе умение — `actives.bp_aug.laying_on_hands` (BP Augmenteds, перк Qi Energy).
Различия скиллов вынесены в таблицу `healSkills`: блокирующий эффект (у регроста свой же HoT),
вес за стак DoT и таблица снимаемых эффектов. Оценка цели = рана + снимаемое, порог и формула
счёта прежние, так что поведение регроста не изменилось. Из блока `mod_druid` в `player.nut`
поведение вынесено — оно теперь добавляется всегда и молчит, пока нет ни одного из умений.

Новое поведение `autopilot_cleanse_ally` — снятие дебафа с союзника. Умения сами фильтруют цель
в `onVerifyTarget`, поэтому поведение только взвешивает, насколько дебаф плох
(`scripts/ai/autopilot_cleanse_ally.nut`, таблица `cureWeights`):

- `actives.bandage_ally` — ваниль, от аксессуара «бинты»; кровь (стаки складываются) и свежие
  `injury.cut_artery` / `cut_throat` / `grazed_neck`. Свежесть держится всю текущую битву —
  `IsFresh` сбрасывается только в `injury.nut:onCombatStarted`
- `actives.break_ally_free` — ваниль, есть у каждого брата; сеть, паутина, корни, щупальце кракена
- `actives.wake_ally` — ваниль, сон от альпа
- `actives.rf_adjust_dented_armor_ally` — Reforged, выдаётся каждому брату хуком мода

`effects.charmed` снять нечем: `charmed_effect.onAdded` делает `setFaction(MasterFaction)`, цель
перестаёт быть союзником, и `isAlliedWith` в `onVerifyTarget` любого лечащего умения откажет.
Запись `"effects.charmed"` в `CharmEffectIDs` у `laying_on_hands` по этой же причине мертва.

Новое поведение `autopilot_voice_of_davkul` — наследник `ai_boost_stamina`, добавляется брату
только при `actives.voice_of_davkul`. Считает уставших (> 20) союзников-культистов по всему полю
(у Legends — по `BackgroundType`), пропускает уже услышавших `effects.voice_of_davkul`.

Перед выстрелом из арбалета — `rf_take_aim` (Reforged, перк на арбалеты, 2 AP и 25 усталости):
стрелок целится, когда на пути помеха и хватает AP и усталости на выстрел после него. Такой
выстрел оценивается как чистый (`shotOdds`), промах никуда не уходит. Ручка —
`::Autopilot.Weights.aim`.

Осталось проверить в бою: `ai_boost_morale.onEvaluate` отказывает, если сам стоит в ZoC врага
(`ai_boost_morale.nut:33`). Для заднего ряда, где Supporter обычно и стоит, это не мешает. Если
отказов окажется много, клаузу снимать переопределением `onEvaluate` в хуке — тем же приёмом, что
применён к `ai_attack_default`: `__original` для чужих, копия тела без ZoC-проверки для
`"_autopilot" in _entity.m`.

## Что осталось, по возрастанию сложности

### Группа 1 — новое поведение по готовому шаблону

Работа: копия одного из `scripts/ai/autopilot_*.nut` с заменой условия выбора цели.

1. **`cp_release_hawk` / `_owl` / `_vulture`** (Crock Pot, аксессуары) — шаблон
   `autopilot_unleash_dog`, но он перебирает только 6 соседних тайлов, а птицы бьют на 1–8.
   Нужен поиск тайла в радиусе. Проверка: брат с аксессуаром выпускает птицу по дальней цели.
*(пп. 2, 3 и 11 — лечение, снятие дебафов с союзника, `voice_of_davkul` — сделаны, см. «Сделано»)*

### Группа 2 — новое поведение с собственной эвристикой

Работа: своя логика оценки, готового аналога нет.

4. **Семейство «самобаф под следующую атаку»**: `rf_take_aim` сделан, см. «Сделано». Остальные
   отложены до просьбы игроков. Они написаны и проверены сказом в ветке `ap-askills`: усиление
   берётся прямо перед ударом, когда на него остаются AP.
   - Пробовали на взрослых отрядах против бандитов: `rf_between_the_eyes` и `rf_cheap_trick` у
     каждого бойца, 48 боёв, по 96 на вид. Спасено −0,55 ± 0,97 бойца за бой: пользы не видно,
     вред не исключён. Трюк тогда шёл и по броне.
   - AP на них и правда лишние, а 10 усталости нет: они стоят не меньше 0,24 удара потом.
   - `rf_between_the_eyes` (2 AP): с усталостью чуть в плюсе, но в обычном отряде это самое
     большее 0,04 бойца за бой.
   - `rf_cheap_trick` (0 AP, +25 к попаданию, −50 % урона): окупается, только когда добивает и
     половиной урона, самое большее 0,02 бойца за бой на владельца. По броне и по живучей цели в
     убыток.
   - `knock_over` булавы на древке (ваниль, ИИ его не просит): оглушение вместо удара, 30
     усталости против 15. Грубо до 0,04 бойца за бой, польза не показана.
5. **`rf_sprint`** (перк Footwork) — 0 AP, +перемещение. Осмысленно только в связке с
   `ai_engage_melee`/`ai_disengage`: жать, когда до желаемого тайла не хватает шагов. Проверка:
   брат добегает до цели за ход там, где раньше вставал на полпути.
6. **`rf_swordmaster_stance_*`** (3 переключателя, перк Versatile Swordsman) — нужно решать не
   «применять ли», а «какую». Эвристика по цели: полухват против брони, мастерский удар против
   лёгких, обратный хват в окружении. Проверка: смена стойки при смене типа противника.
7. **`bp_aug.cloak`** (перк Disguise Master) — самомаскировка за 4 AP. Осмысленна только
    стрелкам и до входа в контакт. Проверка: стрелок маскируется, а не жмёт её в мясорубке.
8. **`ph_spin_to_win`** (Golden Whacker) — `IsAOE`, бьёт всех соседей включая своих, при этом
    `getAffectedTiles()` не определён, так что `ai_attack_swing` посчитает её однотилевой.
    Нужна своя оценка «врагов вокруг минус союзников». Проверка: применяется в окружении врагами
    и не применяется рядом со своими.
9. **`rf_throw_grave_chill_bomb`** — упирается в починку `ai_throw_bomb` целиком (offhand,
    рюкзак, собственный учёт бомб). Проверка: брат кидает горшок и не ломает при этом сумки.
10. **`rf_dynamic_duo_select_partner`** (перк Dynamic Duo) — разовый выбор напарника в начале
    боя, 0 AP, дальность 99. Без него уже подключённый `rf_dynamic_duo_shuffle` в
    `ai_defend_rotation` работать не будет. Проверка: напарник назначается сам, шафл срабатывает.

## Вне списка

- `rf_gore_zoc_skill`, `rf_sling_item_dummy` — внутренние заглушки.
- `ph_golden_eggs` — скрытая пассивка (`IsActive = false`).
- `ph_champ_venom`, `spit_acid` — вражеские. Отдельно: чемпион-линдвурм из champion_beasts свой
  `spit_acid` не использует никогда, ни одного упоминания в `PossibleSkills` — баг того мода.
- `leash_companion` (AC) — обратная операция к спуску пса, автопилоту не нужна.
- `rf_adjust_dented_armor` (на себя) — чинится вне боя, ценность близка к нулю.
- `rf_en_garde_toggle` — уже закрыт хуком Reforged на `ai_defend_riposte`.

## Открытые вопросы

- Q1: нужен ли на новые поведения переключатель в конфиге, как `dogs`/`nets`, или включать
  безусловно при наличии скилла.
