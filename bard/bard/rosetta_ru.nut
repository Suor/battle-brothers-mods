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
        //     + " puts nobody to sleep. Playing the horn costs " + good(::Bard.Music.HornCost)
        //     + " AP instead of 6."
        mode = "pattern"
        en = "Master the lute and the horn.\n\nThe songs give <resolve:int_tag> Resolve instead of <was:int_tag>.\n\nPlaying the lute puts nobody to sleep. Playing the horn costs <ap:int_tag> AP instead of 6."
        ru = "Мастерство игры на лютне и роге.\n\nПесни дают <resolve> к решимости вместо <was>."
           + "\n\nИгра на лютне никого не усыпляет."
           + " Игра на роге стоит <ap> ОД вместо 6."
    }
    {
        en = "Rousing"
        ru = "Побудка"
    }
    {
        // Tooltip = "Learn a rousing song, for the lute or the horn. Allies near shake off everything"
        //     + " that dazes, puts to sleep, horrifies, staggers or distracts them, but not a stun."
        //     + "\n\nThey gain " + good("+" + ::Bard.Rousing.Initiative) + " Initiative for "
        //     + ::Bard.Rousing.Turns + " turns.\n\nOnly one song can be played a round."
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
        // text = "Maximum Fatigue " + ::std.Text.negative(this.m.StaminaModifier)}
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
]
::Rosetta.add(rosetta, pairs);
