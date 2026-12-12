// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_rosetta@dev mod_stupid_game@dev mod_hooks mod_msu stdlib@dev

// Tempered's tooltip in Russian: the language is switched on by hand, the tooltip queried as the JS does.

local function plain(_text) {
    local re = regexp(@"\[/?color[^\]]*\]"), m;
    while ((m = re.search(_text)) != null) _text = _text.slice(0, m.begin) + _text.slice(m.end);
    return _text;
}

test("Tempered in Russian", function (t) {
    local bro = t.roster()[0];
    local flags = bro.getFlags();
    flags.set("sg.Cultist", 5);
    flags.set("sg.Endurance", 3);
    flags.set("sg.Quickness", 4);
    flags.set("sg.Resolve", 5);
    flags.set("sg.Mad", 6);
    flags.set("sg.TeamPlayer", 7);
    flags.set("sg.Finger", 8);
    flags.set("sg.Ear", 9);
    ::StupidGame.refresh(bro, ["Mad"]);

    ::Rosetta.activate("ru");
    local tooltip = ::TooltipScreen.getTooltipEvents().onQueryStatusEffectTooltipData(bro.getID(), "trait.sg_tempered");
    ::Rosetta.activate(null);

    t.eq(tooltip.map(@(e) plain(e.text)), [
        "Закалённый"
        "То, через что прошёл этот человек, сломало бы любого другого. А его закалило."
        "9+ убийств за один бой"
        "+10 к решимости"
        "При гибели соратников не происходит проверки боевого духа"
        "При потере здоровья не происходит проверки боевого духа"
        "+2 к восстановлению выносливости за ход"
        "+20 к очкам здоровья"
        "+5 к защите в ближнем бою"
        "+5 к защите в дальнем бою"
        "Ранения, полученные в текущем бою, на него не действуют"
        "Выжил без брони и с четвертью здоровья на 3-й день"
        "Каждый полученный удар снижает урон на 5%, вплоть до 25%"
        "Сотня убитых, по двое за бой"
        "Убив противника в свой ход, восстанавливает 1 ОД"
        "Выжил в бою, где полегла половина отряда на 5-й день"
        "Проваленная проверка боевого духа перебрасывается"
        "Получил лишний уровень"
        "Новое! Один из двоих, кто устоял на 6-й день"
        "+5 ко всем характеристикам"
        "Невосприимчив к умениям, воздействующим на разум"
        "Убил двух своих в одном бою на 7-й день"
        "На 50% меньше шанс попасть по своим"
        "Лишился пальца на 8-й день"
        "+5 к защите в ближнем бою"
        "Лишился уха на 9-й день"
        "+5 к защите в дальнем бою"
    ], "tooltip");
});
