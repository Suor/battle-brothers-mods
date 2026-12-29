// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_bard@dev mod_rosetta@dev stdlib@dev
// langs: ru

// Text without its color tags
local function plain(_text) {
    local re = regexp(@"\[/?color[^\]]*\]"), m;
    while (m = re.search(_text)) _text = _text.slice(0, m.begin) + _text.slice(m.end);
    return _text;
}

test("ru: the background, Play and the song", function (t) {
    ::Tales.toughen(null, true);
    local b = ::Tales.hireTough("minstrel_background");
    ::Tales.equip(b, "scripts/items/weapons/lute");
    t.eq([b.getBackground().getName(), b.getBackground().getNameOnly()],
        ["Предыстория: Бард", "Бард"]);

    local out = t.state.out <- {};
    t.state.bard <- b;
    local steps = [function (t) {
        local b = t.state.bard, out = t.state.out;
        local tips = ::TooltipScreen.getTooltipEvents(), id = b.getID();
        local text = @(_rows) _rows.filter(@(_, r) "text" in r && (r.id <= 2 || r.id >= 10))
            .map(@(r) plain(r.text));
        local song = @() text(tips.onQueryStatusEffectTooltipData(id, "effects.bard_song"));
        local thug = "scripts/entity/tactical/enemies/bandit_thug";
        ::Tales.spawn(thug, ::Tales.freeNear(b), ::Tales.hostiles()[0].getFaction());
        out.play <- text(tips.onQuerySkillTooltipData(id, "actives.bard_play"));
        b.getSkills().add(::new("scripts/skills/effects/bard_song_effect"));
        out.song <- song();
        b.getSkills().getSkillByID("effects.bard_song").m.TurnsLeft = 1;
        out.last <- song()[1];
    }];
    yield t.battle({entities = ::Tales.thugs(2, 3), maxFrames = 20000,
        player = ::Tales.scripted(steps, @() ::Tales.hostiles()[0], @() true)});

    t.eq(out.play, ["Игра на лютне",
        "Затянуть мотив, который восстановит силы ближайших союзников и поднимет им настроение.",
        "Союзники в радиусе 4 клеток восстанавливают 5 выносливости"
            + " и получают +10 к решимости на 2 хода",
        "Каждый союзник и враг в этом радиусе засыпает с шансом 5%",
        "Можно использовать раз в раунд",
        "Нельзя использовать, пока персонаж вовлечён в ближний бой"]);
    t.eq(out.song, ["Песня барда",
        "В ушах этого персонажа всё ещё звучит мелодия, и на душе у него веселее. "
            + "Эффект спадёт через 2 хода.",
        "+10 к решимости"]);
    t.eq(out.last, "В ушах этого персонажа всё ещё звучит мелодия, и на душе у него веселее. "
        + "Эффект спадёт через 1 ход.");
});

test("ru: the horn and Music", function (t) {
    local b = ::Tales.hireTough("minstrel_background");
    ::Tales.equip(b, "scripts/items/tools/bard_horn");
    local tips = ::TooltipScreen.getTooltipEvents(), id = b.getID();
    local texts = @(_rows, _ids) _rows.filter(@(_, r) _ids.find(r.id) != null && "text" in r)
        .map(@(r) plain(r.text));
    local item = b.getItems().getItemAtSlot(::Const.ItemSlot.Offhand);
    t.eq(texts(tips.onQueryUIItemTooltipData(id, item.getInstanceID(), "entity"),
        [1, 2, 64, 8]).slice(0, 4), ["Рог",
        "Бычий рог, окованный латунью. Его зов слышен сквозь шум битвы, а одна рука остаётся "
            + "свободной для оружия.",
        "Берётся в левую руку", "Выносливость -2"]);
    t.eq(texts(tips.onQuerySkillTooltipData(id, "actives.bard_horn"), [1, 2, 10]),
        ["Игра на роге",
        "Затрубить в рог, который восстановит силы ближайших союзников и поднимет им настроение.",
        "Союзники в радиусе 3 клеток восстанавливают 5 выносливости"
            + " и получают +10 к решимости на 2 хода"]);
    t.eq(texts(tips.onQueryUIPerkTooltipData(id, "perk.bard_music"), [1, 2]), ["Музыка",
        "Мастерство игры на лютне и роге.\n\nПесни дают +15 к решимости вместо +10."
            + "\n\nЛютня больше не усыпляет союзников, только врагов. Игра на роге стоит 5 ОД вместо 6."
            + "\n\nПод барабан союзники восстанавливают 10 выносливости вместо 8."]);
});

test("ru: a lucky bard's lute", function (t) {
    local b = ::Tales.hireTough("minstrel_background");
    ::Tales.equip(b, "scripts/items/weapons/lute");
    b.getSkills().add(::new("scripts/skills/traits/lucky_trait"));
    local tip = ::TooltipScreen.getTooltipEvents()
        .onQuerySkillTooltipData(b.getID(), "actives.bard_play");
    t.eq(tip.filter(@(_, r) r.id == 11).map(@(r) plain(r.text)),
        ["Каждый союзник в этом радиусе засыпает с шансом 5%, а каждый враг с шансом 10%"]);
    b.getSkills().add(::new("scripts/skills/perks/perk_bard_music"));
    tip = ::TooltipScreen.getTooltipEvents()
        .onQuerySkillTooltipData(b.getID(), "actives.bard_play");
    t.eq(tip.filter(@(_, r) r.id == 11).map(@(r) plain(r.text)),
        ["Каждый враг в этом радиусе засыпает с шансом 10%"]);
});

test("ru: Rousing", function (t) {
    local b = ::Tales.hireTough("minstrel_background");
    ::Tales.equip(b, "scripts/items/weapons/lute");
    b.getSkills().add(::new("scripts/skills/perks/perk_bard_rousing"));
    local tips = ::TooltipScreen.getTooltipEvents(), id = b.getID();
    local texts = @(_rows) _rows.filter(@(_, r) "text" in r && (r.id <= 2 || r.id >= 10))
        .map(@(r) plain(r.text));
    t.eq(texts(tips.onQuerySkillTooltipData(id, "actives.bard_rousing")), ["Побудка",
        "Затянуть мотив, который приведёт ближайших союзников в чувство.",
        "Союзники в радиусе 4 клеток стряхивают с себя сон, ужас, растерянность и всё, "
            + "что выбило из них дух или ошеломило, но не оглушение",
        "Они получают +30 к инициативе на 2 хода",
        "За раунд можно сыграть только одну песню"]);
    t.eq(texts(tips.onQueryUIPerkTooltipData(id, "perk.bard_rousing")).slice(0, 2), ["Побудка",
        "Бодрящая песня для лютни или рога. Ближайшие союзники стряхивают с себя сон, ужас, "
            + "растерянность и всё, что выбило из них дух или ошеломило, но не оглушение."
            + "\n\nОни получают +30 к инициативе на 2 хода."
            + "\n\nБарабан даёт столько же инициативы, заглушает боль от травм"
            + " и с шансом 25% контузит каждого врага рядом."
            + "\n\nЗа раунд можно сыграть только одну песню."]);
});

test("ru: the Sing button tells of a brawl", function (t) {
    local town = ::Tales.townWith("building.tavern");
    local tavern = town.getBuilding("building.tavern");
    local event = ::World.Events.getEvent("event.bard_tavern");
    ::Tales.hire("minstrel_background");
    event.setTavern(tavern);
    event.countSong();
    ::World.State.getTownScreen().getTavernDialogModule().setTavern(tavern);
    local rows = ::TooltipScreen.getTooltipEvents()
        .onQueryUIElementTooltipData(null, "bard.Sing", null);
    t.eq(rows.map(@(r) plain(r.text)), ["Спеть для посетителей",
        "Бард споёт о подвигах отряда. Брошенные монеты можно забрать, а можно угостить на них"
            + " всю таверну.",
        "Эту песню тут уже слышали, шанс драки 35%. Выиграйте бой, и будет новая"]);
});

test("ru: the drum", function (t) {
    local b = ::Tales.hireTough("minstrel_background");
    ::Tales.equip(b, "scripts/items/weapons/barbarians/drum_item");
    local tips = ::TooltipScreen.getTooltipEvents(), id = b.getID();
    local texts = @(_rows) _rows.filter(@(_, r) "text" in r).map(@(r) plain(r.text));
    local item = b.getItems().getItemAtSlot(::Const.ItemSlot.Mainhand);
    t.eq(texts(tips.onQueryUIItemTooltipData(id, item.getInstanceID(), "entity")).slice(1, 2),
        ["Шкура, натянутая на полое бревно. Его бой не даёт усталым бойцам свалиться с ног,"
            + " но занимает обе руки."]);
    local rows = tips.onQuerySkillTooltipData(id, "actives.bard_drum")
        .filter(@(_, r) r.id <= 1 || r.id >= 10);
    t.eq(texts(rows), ["Бить в барабан",
        "Союзники в радиусе 4 клеток восстанавливают 8 выносливости",
        "Можно использовать раз в раунд"]);

    b.getSkills().add(::new("scripts/skills/perks/perk_bard_rousing"));
    rows = tips.onQuerySkillTooltipData(id, "actives.bard_frenzy")
        .filter(@(_, r) r.id <= 2 || r.id >= 10);
    t.eq(texts(rows), ["Боевой раж",
        "Отбивать бешеный ритм, от которого ближайшие союзники впадают в раж,"
            + " а у врагов звенит в ушах.",
        "Союзники в радиусе 4 клеток получают +30 к инициативе и не чувствуют временных травм"
            + " 2 хода",
        "Каждый враг в этом радиусе получает контузию с шансом 25%",
        "За раунд можно сыграть только одну песню"]);
    b.getSkills().add(::new("scripts/skills/effects/bard_frenzy_effect"));
    rows = tips.onQueryStatusEffectTooltipData(id, "effects.bard_frenzy")
        .filter(@(_, r) r.id <= 2 || r.id >= 10);
    t.eq(texts(rows), ["Боевой раж",
        "Барабанный бой гонит этого персонажа вперёд. Эффект спадёт через 2 хода.",
        "+30 к инициативе", "Не чувствует временных травм"]);
});
