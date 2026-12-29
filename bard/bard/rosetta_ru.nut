local rosetta = {
    mod = {id = ::Bard.ID, version = ::Bard.Version}
    author = "hackflow"
    lang = "ru"
    min_rosetta = "0.6.0"
}

if (!("Rosetta" in getroottable())) return;
if ("checkVersion" in ::Rosetta) { if (!::Rosetta.checkVersion(rosetta)) return }
else if (::Hooks.SQClass.ModVersion(::Rosetta.Version)
    < ::Hooks.SQClass.ModVersion(rosetta.min_rosetta)) return;

local pairs = [
    // FILE: bard/hooks.nut
    // en = "Head"
    // en = "Body"
    // en = "small"
    // en = "medium"
    // en = "large"
    // en = "tundra"
    // en = "snow"
    // en = "village"
    // en = "fort"
    {
        en = "Bard"
        ru = "Бард"
    }
    // FILE: bard/perks.nut
    {
        en = "Music"
        ru = "Музыка"
    }
    {
        // Tooltip = "Master the lute and the horn.\n\nThe songs give " + good("+" + ::Bard.Music.Resolve)
        //     + " Resolve instead of " + good("+" + ::Bard.Play.Resolve) + ".\n\nPlaying the lute"
        //     + " puts only enemies to sleep, never allies. Playing the horn costs "
        //     + good(::Bard.Music.HornCost)
        //     + " AP instead of 6."
        //     + (::Bard.HasDrum ? "\n\nBeating a drum relieves allies of " + good(::Bard.Music.DrumRelief)
        //         + " Fatigue instead of " + good(::Bard.Drum.FatigueRelief) + "." : "")
        mode = "pattern"
        en = "Master the lute and the horn.\n\nThe songs give <resolve:int_tag> Resolve instead of <was:int_tag>.\n\nPlaying the lute puts only enemies to sleep, never allies. Playing the horn costs <ap:int_tag> AP instead of 6."
        ru = "Мастерство игры на лютне и роге.\n\nПесни дают <resolve> к решимости вместо <was>."
           + "\n\nЛютня больше не усыпляет союзников, только врагов."
           + " Игра на роге стоит <ap> ОД вместо 6."
    }
    {
        // Tooltip = "Master the lute and the horn.\n\nThe songs give " + good("+" + ::Bard.Music.Resolve)
        //     + " Resolve instead of " + good("+" + ::Bard.Play.Resolve) + ".\n\nPlaying the lute"
        //     + " puts only enemies to sleep, never allies. Playing the horn costs "
        //     + good(::Bard.Music.HornCost)
        //     + " AP instead of 6."
        //     + (::Bard.HasDrum ? "\n\nBeating a drum relieves allies of " + good(::Bard.Music.DrumRelief)
        //         + " Fatigue instead of " + good(::Bard.Drum.FatigueRelief) + "." : "")
        mode = "pattern"
        en = "Master the lute and the horn.\n\nThe songs give <resolve:int_tag> Resolve instead of <was:int_tag>.\n\nPlaying the lute puts only enemies to sleep, never allies. Playing the horn costs <ap:int_tag> AP instead of 6.\n\nBeating a drum relieves allies of <relief:int_tag> Fatigue instead of <old:int_tag>."
        ru = "Мастерство игры на лютне и роге.\n\nПесни дают <resolve> к решимости вместо <was>."
           + "\n\nЛютня больше не усыпляет союзников, только врагов."
           + " Игра на роге стоит <ap> ОД вместо 6."
           + "\n\nПод барабан союзники восстанавливают <relief> выносливости вместо <old>."
    }
    {
        en = "Rousing"
        ru = "Побудка"
    }
    {
        // Tooltip = "Learn a rousing song, for the lute or the horn. Allies near shake off everything"
        //     + " that dazes, puts to sleep, horrifies, staggers or distracts them, but not a stun."
        //     + "\n\nThey gain " + good("+" + ::Bard.Rousing.Initiative) + " Initiative for "
        //     + ::Bard.Rousing.Turns + " turns."
        //     + (::Bard.HasDrum ? "\n\nA drum gives as much Initiative, dulls the pain of injuries"
        //         + " and has a " + good(::Bard.Rousing.ShockChance + "%")
        //         + " chance to shellshock each enemy near." : "")
        //     + "\n\nOnly one song can be played a round."
        plural = "turns"
        en = "Learn a rousing song, for the lute or the horn. Allies near shake off everything that dazes, puts to sleep, horrifies, staggers or distracts them, but not a stun.\n\nThey gain <initiative:int_tag> Initiative for <turns:int> turns.\n\nOnly one song can be played a round."
        n1 = "Бодрящая песня для лютни или рога. Ближайшие союзники стряхивают с себя сон, ужас,"
           + " растерянность и всё, что выбило из них дух или ошеломило, но не оглушение."
           + "\n\nОни получают <initiative> к инициативе на <turns> ход."
           + "\n\nЗа раунд можно сыграть только одну песню."
        n2 = "Бодрящая песня для лютни или рога. Ближайшие союзники стряхивают с себя сон, ужас,"
           + " растерянность и всё, что выбило из них дух или ошеломило, но не оглушение."
           + "\n\nОни получают <initiative> к инициативе на <turns> хода."
           + "\n\nЗа раунд можно сыграть только одну песню."
        n5 = "Бодрящая песня для лютни или рога. Ближайшие союзники стряхивают с себя сон, ужас,"
           + " растерянность и всё, что выбило из них дух или ошеломило, но не оглушение."
           + "\n\nОни получают <initiative> к инициативе на <turns> ходов."
           + "\n\nЗа раунд можно сыграть только одну песню."
    }
    {
        // Tooltip = "Learn a rousing song, for the lute or the horn. Allies near shake off everything"
        //     + " that dazes, puts to sleep, horrifies, staggers or distracts them, but not a stun."
        //     + "\n\nThey gain " + good("+" + ::Bard.Rousing.Initiative) + " Initiative for "
        //     + ::Bard.Rousing.Turns + " turns."
        //     + (::Bard.HasDrum ? "\n\nA drum gives as much Initiative, dulls the pain of injuries"
        //         + " and has a " + good(::Bard.Rousing.ShockChance + "%")
        //         + " chance to shellshock each enemy near." : "")
        //     + "\n\nOnly one song can be played a round."
        plural = "turns"
        en = "Learn a rousing song, for the lute or the horn. Allies near shake off everything that dazes, puts to sleep, horrifies, staggers or distracts them, but not a stun.\n\nThey gain <initiative:int_tag> Initiative for <turns:int> turns.\n\nA drum gives as much Initiative, dulls the pain of injuries and has a <chance:str_tag> chance to shellshock each enemy near.\n\nOnly one song can be played a round."
        n1 = "Бодрящая песня для лютни или рога. Ближайшие союзники стряхивают с себя сон, ужас,"
           + " растерянность и всё, что выбило из них дух или ошеломило, но не оглушение."
           + "\n\nОни получают <initiative> к инициативе на <turns> ход."
           + "\n\nБарабан даёт столько же инициативы, заглушает боль от травм"
           + " и с шансом <chance> контузит каждого врага рядом."
           + "\n\nЗа раунд можно сыграть только одну песню."
        n2 = "Бодрящая песня для лютни или рога. Ближайшие союзники стряхивают с себя сон, ужас,"
           + " растерянность и всё, что выбило из них дух или ошеломило, но не оглушение."
           + "\n\nОни получают <initiative> к инициативе на <turns> хода."
           + "\n\nБарабан даёт столько же инициативы, заглушает боль от травм"
           + " и с шансом <chance> контузит каждого врага рядом."
           + "\n\nЗа раунд можно сыграть только одну песню."
        n5 = "Бодрящая песня для лютни или рога. Ближайшие союзники стряхивают с себя сон, ужас,"
           + " растерянность и всё, что выбило из них дух или ошеломило, но не оглушение."
           + "\n\nОни получают <initiative> к инициативе на <turns> ходов."
           + "\n\nБарабан даёт столько же инициативы, заглушает боль от травм"
           + " и с шансом <chance> контузит каждого врага рядом."
           + "\n\nЗа раунд можно сыграть только одну песню."
    }
    // FILE: scripts/!mods_preload/mod_bard.nut
    {
        en = "Proper Bard"
        ru = "Настоящий бард"
    }
    // FILE: scripts/items/tools/bard_horn.nut
    // en = "image"
    {
        en = "Horn"
        ru = "Рог"
    }
    {
        // this.m.Description = "An ox horn bound with brass. Its call carries over the din of battle,"
        //     + " and a hand is left free for a weapon.";
        en = "An ox horn bound with brass. Its call carries over the din of battle, and a hand is left free for a weapon."
        ru = "Бычий рог, окованный латунью. Его зов слышен сквозь шум битвы, а одна рука остаётся"
           + " свободной для оружия."
    }
    {
        en = "Worn in Offhand"
        ru = "Берётся в левую руку"
    }
    {
        // text = "Maximum Fatigue " + ::std.Text.negative(_item.m.StaminaModifier)}
        mode = "pattern"
        en = "Maximum Fatigue <stamina:int_tag>"
        ru = "Выносливость <stamina>"
    }
    // FILE: scripts/skills/actives/bard_horn_skill.nut
    {
        en = "Play Horn"
        ru = "Игра на роге"
    }
    {
        // this.m.Description = "Blow the horn, easing the weariness of nearby allies"
        //     + " and lifting their spirits.";
        en = "Blow the horn, easing the weariness of nearby allies and lifting their spirits."
        ru = "Затрубить в рог, который восстановит силы ближайших союзников"
           + " и поднимет им настроение."
    }
    // FILE: scripts/skills/actives/bard_play_skill.nut
    {
        en = "Play Lute"
        ru = "Игра на лютне"
    }
    {
        // this.m.Description = "Strike up a tune, easing the weariness of nearby allies"
        //     + " and lifting their spirits.";
        en = "Strike up a tune, easing the weariness of nearby allies and lifting their spirits."
        ru = "Затянуть мотив, который восстановит силы ближайших союзников"
           + " и поднимет им настроение."
    }
    {
        // text = "Allies within " + this.m.Radius + " tiles lose " + good(p.FatigueRelief)
        //     + " Fatigue and gain " + good("+" + this.getResolve()) + " Resolve for "
        //     + p.Turns + " turns"});
        plural = "turns"
        en = "Allies within <range:int> tiles lose <fatigue:int_tag> Fatigue and gain <resolve:int_tag> Resolve for <turns:int> turns"
        n1 = "Союзники в радиусе <range> клеток восстанавливают <fatigue> выносливости"
           + " и получают <resolve> к решимости на <turns> ход"
        n2 = "Союзники в радиусе <range> клеток восстанавливают <fatigue> выносливости"
           + " и получают <resolve> к решимости на <turns> хода"
        n5 = "Союзники в радиусе <range> клеток восстанавливают <fatigue> выносливости"
           + " и получают <resolve> к решимости на <turns> ходов"
    }
    {
        // text = "Each ally and enemy in range has a " + bad(ally + "%")
        //     + " chance to fall asleep"});
        mode = "pattern"
        en = "Each ally and enemy in range has a <chance:val_tag> chance to fall asleep"
        ru = "Каждый союзник и враг в этом радиусе засыпает с шансом <chance>"
    }
    {
        // text = "Each enemy in range has a " + good(foe + "%")
        //     + " chance to fall asleep"});
        mode = "pattern"
        en = "Each enemy in range has a <chance:val_tag> chance to fall asleep"
        ru = "Каждый враг в этом радиусе засыпает с шансом <chance>"
    }
    {
        // text = "Each ally in range has a " + bad(ally + "%")
        //     + " chance to fall asleep, and each enemy a " + good(foe + "%") + " one"});
        mode = "pattern"
        en = "Each ally in range has a <ally:val_tag> chance to fall asleep, and each enemy a <foe:val_tag> one"
        ru = "Каждый союзник в этом радиусе засыпает с шансом <ally>, а каждый враг с шансом <foe>"
    }
    {
        // ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(target)
        //     + " is lulled to sleep by the music");
        mode = "pattern"
        en = "<name:str_tag> is lulled to sleep by the music"
        ru = "<name> засыпает под музыку"
    }
    {
        en = "Can be used once a round"
        ru = "Можно использовать раз в раунд"
    }
    {
        // text = "[color=" + ::Const.UI.Color.NegativeValue
        //     + "]Can not be used because this character is engaged in melee[/color]"});
        mode = "pattern"
        en = "<open:tag>Can not be used because this character is engaged in melee<close:tag>"
        ru = "<open>Нельзя использовать, пока персонаж вовлечён в ближний бой<close>"
    }
    // FILE: scripts/skills/actives/bard_rousing_skill.nut
    {
        en = "Strike up a tune that brings nearby allies to their senses."
        ru = "Затянуть мотив, который приведёт ближайших союзников в чувство."
    }
    {
        // text = "Allies within " + this.m.Radius + " tiles shake off everything that dazes,"
        //     + " puts to sleep, horrifies, staggers or distracts them, but not a stun"});
        mode = "pattern"
        en = "Allies within <range:int> tiles shake off everything that dazes, puts to sleep, horrifies, staggers or distracts them, but not a stun"
        ru = "Союзники в радиусе <range> клеток стряхивают с себя сон, ужас, растерянность и всё,"
           + " что выбило из них дух или ошеломило, но не оглушение"
    }
    {
        // text = "They gain " + ::std.Text.positive("+" + r.Initiative) + " Initiative for "
        //     + r.Turns + " turns"});
        plural = "turns"
        en = "They gain <initiative:int_tag> Initiative for <turns:int> turns"
        n1 = "Они получают <initiative> к инициативе на <turns> ход"
        n2 = "Они получают <initiative> к инициативе на <turns> хода"
        n5 = "Они получают <initiative> к инициативе на <turns> ходов"
    }
    {
        en = "Only one song can be played a round"
        ru = "За раунд можно сыграть только одну песню"
    }
    // FILE: scripts/skills/effects/bard_roused_effect.nut
    {
        en = "Roused"
        ru = "Взбодрён"
    }
    {
        // return "A rousing tune has brought this character to their senses. It will last for "
        //     + this.m.TurnsLeft + " more turn(s).";
        plural = "turns"
        en = "A rousing tune has brought this character to their senses. It will last for <turns:int> more turn(s)."
        n1 = "Бодрая мелодия привела этого персонажа в чувство. Эффект спадёт через <turns> ход."
        n2 = "Бодрая мелодия привела этого персонажа в чувство. Эффект спадёт через <turns> хода."
        n5 = "Бодрая мелодия привела этого персонажа в чувство. Эффект спадёт через <turns> ходов."
    }
    // FILE: scripts/skills/effects/bard_song_effect.nut
    {
        en = "Bard's Song"
        ru = "Песня барда"
    }
    {
        // return "A tune still rings in this character's ears, lifting their spirits."
        //     + " It will last for "
        //     + this.m.TurnsLeft + " more turn(s).";
        plural = "turns"
        en = "A tune still rings in this character's ears, lifting their spirits. It will last for <turns:int> more turn(s)."
        n1 = "В ушах этого персонажа всё ещё звучит мелодия, и на душе у него веселее."
           + " Эффект спадёт через <turns> ход."
        n2 = "В ушах этого персонажа всё ещё звучит мелодия, и на душе у него веселее."
           + " Эффект спадёт через <turns> хода."
        n5 = "В ушах этого персонажа всё ещё звучит мелодия, и на душе у него веселее."
           + " Эффект спадёт через <turns> ходов."
    }
    // FILE: bard/origin.nut
    {
        en = "Sing"
        ru = "Спеть"
    }
    {
        en = "Sing for the Patrons"
        ru = "Спеть для посетителей"
    }
    {
        en = "Your bard sings of the company's deeds. Pocket the coins thrown or buy everyone a round with them."
        ru = "Бард споёт о подвигах отряда. Брошенные монеты можно забрать, а можно угостить на них всю таверну."
    }
    {
        mode = "pattern"
        en = "They have heard this one, <chance:str_tag> chance of a brawl. Win a battle to have a new song"
        ru = "Эту песню тут уже слышали, шанс драки <chance>. Выиграйте бой, и будет новая"
    }
    // FILE: scripts/events/events/bard/bard_scenario_intro_event.nut
    // en = "A"
    {
        en = "[img]gfx/ui/events/event_06.png[/img]It had been such a good night. %bard% blew the horn, the whole tavern of %townname% roared along, and %barbarian% had just beaten the miller at arm wrestling for the third time. Then %bard% made up a verse about the miller's wife.\n\nNobody recalls who threw the first mug. %brawler% swears it was not him, though he limps the worst of you all. What you do recall is the door, the snow behind it, and the innkeeper listing the broken benches.%SPEECH_ON%And don't come back till you've something better to sing about!%SPEECH_OFF%%wildman% spits out a tooth, not his own, and laughs. The purse is light, the heads are heavy, and word of tonight will be all over the north by noon. Well then. Folk pay for swords, and swords make for songs."
        ru = "[img]gfx/ui/events/event_06.png[/img]А ведь какой был вечер! %bard% дул в рог, вся таверна ревела в такт, а %barbarian% в третий раз подряд переборол здешнего мельника на руках. А потом %bard% сочинил куплет о мельниковой жене.\n\nКто первым бросил кружку, никто не помнит. %brawler% клянётся, что не он, хотя хромает теперь сильнее всех. Зато вы хорошо помните дверь, снег за ней и трактирщика, который перечислял сломанные лавки.%SPEECH_ON%И не возвращайтесь в %townname%, пока не найдёте, о чём спеть получше!%SPEECH_OFF%%wildman% сплёвывает чужой зуб и хохочет. Кошель лёгкий, головы тяжёлые, а к полудню об этой ночи будет знать весь север. Ну что ж. За мечи платят, а где мечи, там и песни."
    }
    {
        en = "Let's go and earn ourselves a better song."
        ru = "Пойдём заработаем себе песню получше."
    }
    {
        en = "The Merry Band"
        ru = "Весёлая ватага"
    }
    // en = "bard"
    // en = "barbarian"
    // en = "brawler"
    // en = "wildman"
    // en = "townname"
    // FILE: scripts/events/events/bard/bard_tavern_event.nut
    {
        en = "In the tavern..."
        ru = "В таверне..."
    }
    // en = "Song"
    {
        en = "[img]gfx/ui/events/event_04.png[/img]{%bard% climbs onto a table and starts to sing of the company. There are more foes in it than you remember, and all of them are taller. By the last verse the patrons stamp along so hard that the mugs jump, and coins rain onto the boards. | The talk dies down as %bard% begins. The song has the company in it, and blood, and a goat for some reason. The goat is a success. Coins fly from every corner of the tavern. | %bard% sings, and even the innkeeper stops wiping the same mug. When it is over, the patrons bang on the tables and throw coins.}\n\nYou count %coins% crowns."
        ru = "[img]gfx/ui/events/event_04.png[/img]{%bard% забирается на стол и заводит песню об отряде. Врагов в ней больше, чем вы помните, и все они выше ростом. К последнему куплету посетители топают так, что подпрыгивают кружки, и на доски дождём сыплются монеты. | %bard% начинает, и разговоры стихают. В песне есть ваш отряд, есть кровь и почему-то коза. Коза имеет успех. Монеты летят изо всех углов таверны. | %bard% поёт, и даже трактирщик перестаёт протирать одну и ту же кружку. Когда песня кончается, посетители стучат по столам и бросают монеты.}\n\nВы насчитали крон: %coins%."
    }
    {
        en = "We'll take the coins."
        ru = "Монеты нам пригодятся."
    }
    {
        en = "A round for everyone!"
        ru = "Всем по кружке!"
    }
    // en = "Round"
    {
        en = "[img]gfx/ui/events/event_26.png[/img]You sweep the coins off the table and into the innkeeper's hands. The tavern roars. Strangers hug your men, your men hug strangers, and somebody asks %bard% for one more."
        ru = "[img]gfx/ui/events/event_26.png[/img]Вы сгребаете монеты со стола и высыпаете их трактирщику в ладони. Таверна ревёт. Незнакомцы обнимают ваших людей, ваши люди обнимают незнакомцев, и кто-то просит: %bard%, давай ещё одну!"
    }
    {
        en = "To friends!"
        ru = "За друзей!"
    }
    // en = "Brawl"
    {
        en = "[img]gfx/ui/events/event_06.png[/img]{%SPEECH_START%We've heard that one!%SPEECH_OFF%A mug hits the wall by %bard%'s head. %bard% answers with a verse about whoever threw it, and it is a good verse, which only makes things worse. | %bard% gets through a verse and a half before somebody finishes the line for him, with his own words and none of them kind. One of your men gets up to discuss it.} Then the benches fly.\n\nWhen it is over you are out in the street, and the innkeeper is counting the damage aloud."
        ru = "[img]gfx/ui/events/event_06.png[/img]{%SPEECH_START%Да слышали мы это!%SPEECH_OFF%О стену разбивается кружка. %bard% отвечает куплетом о том, кто её бросил, и куплет выходит удачный, отчего всё становится только хуже. | %bard% успевает спеть полтора куплета, когда кто-то заканчивает строчку за него, своими словами и совсем не добрыми. Один из ваших людей встаёт, чтобы это обсудить.} А потом в ход идут лавки.\n\nКогда всё кончается, вы стоите на улице, а трактирщик вслух подсчитывает убытки."
    }
    {
        en = "Next time we need a new song."
        ru = "В следующий раз нужна новая песня."
    }
    {
        mode = "pattern"
        en = "Your relations to <name:str> improve"
        ru = "<name>: отношения улучшаются"
    }
    {
        mode = "pattern"
        en = "Your relations to <name:str> suffer"
        ru = "<name>: отношения ухудшаются"
    }
    {
        en = "Bought everyone a round"
        ru = "Угостили всю таверну"
    }
    {
        en = "You started a brawl in the tavern"
        ru = "Вы устроили драку в таверне"
    }
    {
        en = "Had a good brawl"
        ru = "Принял участие в славной драке"
    }
    {
        mode = "pattern"
        en = "<name:str> suffers light wounds"
        ru = "<name> получает лёгкие ранения"
    }
    // en = "coins"
    // FILE: scripts/scenarios/world/bard_scenario.nut
    {
        en = "[p=c][img]gfx/ui/events/event_26.png[/img][/p][p]Four northerners, one horn and a tavern that will not have you back. There is coin to be made with a sword, and a song to be made of it.\n\n[color=#bcad8c]Songs:[/color] Your bard can sing in taverns. Take the coins or buy everyone a round and make friends.\n[color=#bcad8c]Loud Fame:[/color] Relations change by half more, for better or worse.\n[color=#bcad8c]Rowdy Lot:[/color] Brawlers and barbarians hire on for less, monks and witch hunters want more.[/p]"
        ru = "[p=c][img]gfx/ui/events/event_26.png[/img][/p][p]Четверо северян, один рог и таверна, куда вас больше не пустят. Мечом можно заработать на жизнь, а из этого выйдет хорошая песня.\n\n[color=#bcad8c]Песни:[/color] Ваш бард может петь в тавернах. Заберите монеты или угостите всех и заведите друзей.\n[color=#bcad8c]Громкая слава:[/color] Отношения меняются в полтора раза сильнее и в лучшую, и в худшую сторону.\n[color=#bcad8c]Разгульный набор:[/color] Дебоширы и варвары нанимаются дешевле, монахи и охотники на ведьм просят больше.[/p]"
    }
    // en = "minstrel"
    {
        en = "Had a merry night"
        ru = "Весело провёл ночь"
    }
    // en = "Mainhand"
    // en = "Offhand"
    // en = "Settlement"
    // en = "NobleHouse"
    // en = "OrientalCityState"
    // FILE: bard/drum.nut
    {
        // this.m.Description = "Hides stretched over a hollow log. Its beat keeps weary men going,"
        //     + " and takes both hands to make.";
        en = "Hides stretched over a hollow log. Its beat keeps weary men going, and takes both hands to make."
        ru = "Шкура, натянутая на полое бревно. Его бой не даёт усталым бойцам свалиться с ног,"
           + " но занимает обе руки."
    }
    {
        en = "Two-Handed"
        ru = "Двуручное"
    }
    // FILE: bard/barbarians.nut
    {
        en = "Barbarian Bard"
        ru = "Варвар-бард"
    }
    // FILE: scripts/skills/actives/bard_drum_skill.nut
    {
        en = "Beat the Drum"
        ru = "Бить в барабан"
    }
    {
        en = "Beat a steady rhythm that keeps nearby allies going."
        ru = "Отбивать мерный ритм, который восстановит силы ближайших союзников."
    }
    {
        // text = "Allies within " + this.m.Radius + " tiles lose "
        //     + ::std.Text.positive(this.getRelief()) + " Fatigue"});
        mode = "pattern"
        en = "Allies within <range:int> tiles lose <fatigue:int_tag> Fatigue"
        ru = "Союзники в радиусе <range> клеток восстанавливают <fatigue> выносливости"
    }
    // FILE: scripts/skills/effects/bard_drum_effect.nut
    {
        en = "Drumbeat"
        ru = "Бой барабана"
    }
    // FILE: scripts/skills/actives/bard_frenzy_skill.nut
    {
        en = "Battle Frenzy"
        ru = "Боевой раж"
    }
    {
        en = "Beat a wild rhythm that drives nearby allies into a frenzy and rings in the ears of the enemy."
        ru = "Отбивать бешеный ритм, от которого ближайшие союзники впадают в раж, а у врагов звенит в ушах."
    }
    {
        // text = "Allies within " + this.m.Radius + " tiles gain " + good("+" + r.Initiative)
        //     + " Initiative and feel no temporary injuries for " + r.Turns + " turns"});
        plural = "turns"
        en = "Allies within <range:int> tiles gain <initiative:int_tag> Initiative and feel no temporary injuries for <turns:int> turns"
        n1 = "Союзники в радиусе <range> клеток получают <initiative> к инициативе"
           + " и не чувствуют временных травм <turns> ход"
        n2 = "Союзники в радиусе <range> клеток получают <initiative> к инициативе"
           + " и не чувствуют временных травм <turns> хода"
        n5 = "Союзники в радиусе <range> клеток получают <initiative> к инициативе"
           + " и не чувствуют временных травм <turns> ходов"
    }
    {
        // text = "Each enemy in range has a " + good(r.ShockChance + "%")
        //     + " chance to be shellshocked"});
        mode = "pattern"
        en = "Each enemy in range has a <chance:str_tag> chance to be shellshocked"
        ru = "Каждый враг в этом радиусе получает контузию с шансом <chance>"
    }
    // FILE: scripts/skills/effects/bard_frenzy_effect.nut
    {
        // return "The beat of a drum drives this character on. It will last for "
        //     + this.m.TurnsLeft + " more turn(s).";
        plural = "turns"
        en = "The beat of a drum drives this character on. It will last for <turns:int> more turn(s)."
        n1 = "Барабанный бой гонит этого персонажа вперёд. Эффект спадёт через <turns> ход."
        n2 = "Барабанный бой гонит этого персонажа вперёд. Эффект спадёт через <turns> хода."
        n5 = "Барабанный бой гонит этого персонажа вперёд. Эффект спадёт через <turns> ходов."
    }
    {
        en = "Not affected by temporary injuries"
        ru = "Не чувствует временных травм"
    }
]
::Rosetta.add(rosetta, pairs);
