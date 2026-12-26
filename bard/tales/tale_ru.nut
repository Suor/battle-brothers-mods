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
        "Затянуть мотив, который снимет усталость с ближайших союзников и поднимет им настроение.",
        "Союзники в радиусе 4 клеток теряют 5 усталости и получают +10 к решимости на 2 хода",
        "Можно использовать раз в раунд",
        "Нельзя использовать, пока персонаж вовлечён в ближний бой"]);
    t.eq(out.song, ["Песня барда",
        "В ушах этого персонажа всё ещё звучит мелодия, и на душе у него веселее. "
            + "Эффект спадёт через 2 хода.",
        "+10 к решимости"]);
    t.eq(out.last, "В ушах этого персонажа всё ещё звучит мелодия, и на душе у него веселее. "
        + "Эффект спадёт через 1 ход.");
});
