if (!("Rosetta" in getroottable())) return;
if (::Hooks.SQClass.ModVersion(::Rosetta.Version) < ::Hooks.SQClass.ModVersion("0.4.0")) return;

local rosetta = {
    mod = {id = ::Autopilot.ID, version = ::Autopilot.Version}
    author = "hackflow"
    lang = "ru"
}
local pairs = [
    // FILE: autopilot/hooks/tooltip_events.nut
    {
        en = "Mass Wait Turn (H)"
        ru = "Массовое ожидание (H)"
    }
    {
        en = "Pauses all characters' turns and moves them to the end of the queue, if they haven't waited already. Waiting this turn will also have them act later next round."
        ru = "Откладывает ход всех бойцов, ещё не ждавших в этом раунде, и отправляет их в конец очереди. Ожидание в этом ходу отодвинет их и в следующем раунде."
    }
    {
        en = "Ignore (X)"
        ru = "Игнорировать (X)"
    }
    {
        en = "Ends this character's turn and causes him to be ignored on future turns."
        ru = "Завершает ход бойца и заставляет пропускать его на последующих ходах."
    }
    {
        en = "Cancel (V)"
        ru = "Отмена (V)"
    }
    {
        en = "Cancels effects such as End Round, Mass Wait, Mass Shield Wall, Ignore, and AI Control."
        ru = "Отменяет такие действия, как Конец раунда, Массовое ожидание, Массовую стену щитов, Игнорирование и Управление ИИ."
    }
    {
        en = "Mass Shield Wall (N)"
        ru = "Массовая стена щитов (N)"
    }
    {
        en = "Makes all characters automatically use the Shieldwall skill at the start of their turn this round, if possible."
        ru = "Заставляет всех бойцов в этом раунде автоматически вставать в Стену щитов в начале своего хода, если это возможно."
    }
    {
        en = "AI Control (Q)"
        ru = "Управление ИИ (Q)"
    }
    {
        en = "Give control of the party to the AI."
        ru = "Передать управление отрядом ИИ."
    }
    // FILE: autopilot/hooks/turn_sequence_bar.nut — showDialogPopup, via Rosetta's dialog_screen hook
    {
        en = "Wait"
        ru = "Ожидание"
    }
    {
        en = "Have all your characters wait until the second phase?"
        ru = "Отложить ход всех бойцов до второй фазы?"
    }
    {
        en = "Shield Wall"
        ru = "Стена щитов"
    }
    {
        en = "Have all your characters shieldwall this turn if they can?"
        ru = "Поставить всех бойцов в стену щитов в этом ходу, если возможно?"
    }
    {
        en = "AI Control"
        ru = "Управление ИИ"
    }
    {
        en = "Hand over to the AI?"
        ru = "Передать в управление ИИ?"
    }
    {
        en = "All"
        ru = "Всех"
    }
    {
        en = "This one"
        ru = "Вот этого"
    }
    {
        // text = "Switch to " + item.getName()
        mode = "pattern"
        en = "Switch to <item:str>"
        ru = "Сменить на <item:t>"
    }
    {
        en = "Quickly switch to another item from your bag."
        ru = "Быстро сменить предмет на другой из сумки."
    }
    {
        // text = "Costs [b]" + ::std.Text.positive(cost) + "[/b] AP to switch."
        mode = "pattern"
        en = "Costs [b]<cost:int_tag>[/b] AP to switch."
        ru = "Смена стоит [b]<cost>[/b] ОД."
    }
    // FILE: scripts/!mods_preload/mod_autopilot_new.nut
    {
        en = "Autopilot New"
        ru = "Автопилот New"
    }
    {
        en = "Autopilot"
        ru = "Автопилот"
    }
    {
        en = "Auto Player Characters"
        ru = "Автопилот для игровых персонажей"
    }
    {
        en = "Uncheck this for autopilot mode to skip Player Characters"
        ru = "Снимите галочку, чтобы автопилот пропускал игровых персонажей"
    }
    {
        en = "Behaviors"
        ru = "Управление ИИ"
    }
    {
        en = "Let The Dogs Out"
        ru = "Спустить псов"
    }
    {
        en = "How eagerly to unleash dogs in autopilot mode:\n\n[color=#222222]never[/color] - keep them leashed\n[color=#1e468f]chase[/color] - only to run down fleeing foes\n[color=#1e861e]defensive[/color] - when outnumbered or wounded\n[color=#8f1e1e]at will[/color] - for use and fun"
        ru = "Насколько охотно автопилот спускает псов:\n\n[color=#222222]никогда[/color] — держать на привязи\n[color=#1e468f]в погоню[/color] — только вдогонку бегущим\n[color=#1e861e]для защиты[/color] — когда враги в большинстве или боец ранен\n[color=#8f1e1e]по желанию[/color] — и для дела, и забавы ради"
    }
    {
        en = "never"
        ru = "никогда"
    }
    {
        en = "chase"
        ru = "в погоню"
    }
    {
        en = "defensive"
        ru = "для защиты"
    }
    {
        en = "at will"
        ru = "по желанию"
    }
    {
        en = "Requires Legends"
        ru = "Требует Legends"
    }
    {
        en = "Fix enemy AI bugs"
        ru = "Чинить ИИ врагов"
    }
    {
        en = "Fix the game's AI bugs for enemies too, e.g. shooters ignoring taunt"
        ru = "Чинить ошибки ИИ игры и у врагов, например стрелков, не замечающих насмешку"
    }
    {
        en = "Play Safe"
        ru = "Беречь раненых"
    }
    {
        en = "Badly wounded bros don't approach enemies while others are fit to fight"
        ru = "Тяжелораненые бойцы не лезут к врагам, пока есть кому драться"
    }
    {
        en = "Throw Nets"
        ru = "Метать сети"
    }
    {
        en = "Use Throwing Nets when in autopilot mode"
        ru = "Использовать метательные сети в режиме автопилота"
    }
    {
        en = "Throw Backup Weapons"
        ru = "Метать запасное оружие"
    }
    {
        en = "Throw backup axes, spears and daggers in autopilot mode"
        ru = "Метать запасные топоры, копья и кинжалы в режиме автопилота"
    }
    // MSU appends the lock and its reason to the description
    {  // noqa: unmatched (MSU glues the lock reason to the description)
        en = "Throw backup axes, spears and daggers in autopilot mode\n<lock:str>"
        split = "\n"
    }
    {
        en = "Auto break free and wake up"
        ru = "Рвать сети и будить"
    }
    {
        en = "Throw Bombs"
        ru = "Метать бомбы"
    }
    {
        en = "Throw bombs and flasks, taking them out of the bag if needed"
        ru = "Метать бомбы и фляги, при нужде доставая их из сумки"
    }
    {
        en = "Use Poisons"
        ru = "Использовать яды"
    }
    {
        en = "Coat weapons with poison"
        ru = "Смазывать оружие ядом"
    }
    {
        en = "Break free out of nets and webs and wake up allies"
        ru = "Вырываться из сетей и паутины и будить союзников"
    }
    {
        en = "Use Bandages"
        ru = "Использовать бинты"
    }
    {
        en = "Use bandages on yourself and allies"
        ru = "Перевязывать себя и союзников"
    }
    {
        en = "Auto reload"
        ru = "Перезарядка"
    }
    {
        en = "Reload crossbows and firearms"
        ru = "Перезаряжать арбалеты и огнестрельное оружие"
    }
    {
        en = "Auto recover"
        ru = "Передышка"
    }
    {
        en = "Use Recover at the end of turn when fatigued"
        ru = "Применять 'Передышку' в конце хода, если боец устал"
    }
    {
        en = "Verbose AI"
        ru = "Подробный лог ИИ"
    }
    {
        en = "Show AI debugging for auto bros"
        ru = "Показывать отладку ИИ для автоматических бойцов"
    }
    // FILE: autopilot/better_behavior.nut
    {
        // ::Tactical.EventLog.logEx(::Const.UI.getColorizedEntityName(_user) + " draws the bow to it's maximum and prepares a shot");
        mode = "pattern"
        en = "<actor:str_tag> draws the bow to it's maximum and prepares a shot"
        ru = "<actor> натягивает лук до предела и готовит выстрел"
    }
    // Setting value id, only its label is shown.
    // FILE: scripts/!mods_preload/mod_autopilot_new.nut
    // en = "atwill"
    // Internal ActorRef suffix used only in warning/crash messages — not user-facing.
    // FILE: autopilot/fixes.nut
    // en = " of <_obj.getName()>"
    // Verbose-mode AI debug logs (snh_log), shown only with VerboseMode — not user-facing.
    // FILE: scripts/ai/autopilot_step_n_hit.nut
    // en = "step_n_hit: "
    // en = "a step has failed this turn"
    // en = "no melee weapon"
    // en = "AP below auto-end threshold"
    // en = "no known opponent"
    // en = "fleeing"
    // en = "rooted"
    // en = "in opponent ZoC (would AoO on leave)"
    // en = "no candidates (examined=<examined> rej notEmpty=<rejNotEmpty> occupied=<rejOccupied> zoc=<rejZoc> skillUsable=<rejSkillUsable> danger=<rejDanger> noPath=<rejNoPath> costIncomplete=<rejCostIncomplete> wrongEnd=<rejWrongEnd> overBudget=<rejOverBudget> targetValue=<rejTargetValue>) myDanger=<myDanger> skill=<skill.getID()> fullAP=<fullAP> fullFat=<fullFat> apForAttack=<apForAttack>"
    // en = "picked dest=(<choice.Tile.SquareCoords.X>,<choice.Tile.SquareCoords.Y>) target=<choice.Target.getName()> skill=<choice.Skill.getID()> innerScore=<choice.Score> mult(behavior=<behaviorMult> fatigue=<fatigueMult>) finalScore=<finalScore> candidates=<candidates.len()> maxInner=<maxScore>"
    // en = "execute: target=(<this.m.TargetTile.SquareCoords.X>,<this.m.TargetTile.SquareCoords.Y>) attacking=<this.m.TargetActor.getName()> ap=<_entity.getActionPoints()> fat=<_entity.getFatigue()>/<_entity.getFatigueMax()> skillAP=<this.m.Skill.getActionPointCost()> skillFat=<this.m.Skill.getFatigueCost()>"
    // en = "execute: travel finished at (<_entity.getTile().SquareCoords.X>,<_entity.getTile().SquareCoords.Y>)"
    // en = "execute: attacking <target.getName()> with <skill.getID()>"
    // en = "no usable 2-reach melee attack"
    // FILE: autopilot/better_behavior.nut
    // en = "actives.DS_split"
    // en = "actives.DS_shatter"
    // en = "actives.DS_round_swing"
    // en = "actives.DS_split_shield"
    // FILE: autopilot/hooks/player.nut
    // en = "hit"
    // en = "<::std.Util.isKindOf(a, , , player)&&stayingPower(a)>=::Autopilot.CarefulBelow>"
    // FILE: autopilot/hooks/turn_sequence_bar.nut
    // en = "<::std.Util.isKindOf(_entity, , , player)&&!_entity.isGuest()&&!>_isIgnored<in_entity.m||!_entity.m._isIgnored&&::Autopilot.conf(player)||!_entity.getSkills().hasSkill(trait.player)>"
    // FILE: autopilot/engage_melee.nut
    // en = "skill"
    // en = "range"
    // en = "taken"
    // en = "lock"
    // en = "height"
    // en = "outnumbered"
    // en = "spearwall"
    // en = "line"
    // en = "ground"
    // en = "effect"
    // en = "formation"
    // en = "cover"
    // en = "nobody"
    // FILE: autopilot/engage_ranged.nut
    // en = "polearms"
    // en = "targets"
    // en = "Miasma"
    // en = "Horror"
    // FILE: autopilot/orders.nut
    // en = "skeleton"
    // en = "stay"
    // en = "orc"
    // en = "order"
    // en = "met"
    // en = "foes stay"
    // en = "outshot"
    // en = "waiting is bad"
    // en = "cancelled"
]
::Rosetta.add(rosetta, pairs);
