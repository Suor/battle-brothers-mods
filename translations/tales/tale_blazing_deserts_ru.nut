// mode: campaign
// needs: worldgen
// mods: blazing_deserts_plus@../../../3rdparty/blazing_deserts_plus
//       mod_hackflows_translations@dev mod_rosetta@dev mod_hooks
// langs: ru

// Tags, %VARS% and what's left of English after them
local markup = regexp("\\[img\\][^\\[]*|\\[[^\\]]*\\]|%[A-Z_]+%"), english = regexp("[A-Za-z][A-Za-z]+");
local function isEnglish(_s) {
    for (local m; (m = markup.search(_s)) != null;) _s = _s.slice(0, m.begin) + _s.slice(m.end);
    return english.search(_s) != null;
}
local untranslated = @(_strs) _strs.filter(@(_, s) isEnglish(s));

local function arenaTown() {
    return ::World.EntityManager.getSettlements()
        .filter(@(_, s) s.isSouthern() && s.hasBuilding("building.arena"))[0];
}
local function window() {
    local module = ::new("scripts/ui/screens/world/world_town_screen/town_arena_dialog_module");
    module.setArenaBuilding(arenaTown().getBuilding("building.arena"));
    return module.queryArenaInformation();
}

test("the arena window is in Russian", function (t) {
    local w = window(), strs = [w.Title];
    foreach (fight in w.Fights) {
        strs.extend([fight.Name, fight.Text]);
        strs.extend(fight.Conditions.map(@(c) c.Text));
    }
    t.eq(untranslated(strs), []);
});

test("a fight of any name and place is in Russian", function (t) {
    local places = [], names = [], strs = [];
    foreach (list in ::BDP.Arena.CompositionTitles) places.extend(list);
    places.extend(["the Arena", "the Ring", "the Coliseum", "Bloodsport"]);
    foreach (key, list in ::BDP.Arena.CompositionNames)
        if (key != "Mercenaries") names.extend(list);
        else strs.extend(list);
    strs.extend(::BDP.Crownlings.CrownlingCompanyNames);
    foreach (name in names) strs.push(name + " of " + places[0]);
    foreach (place in places) strs.push(names[0] + " of " + place);
    t.eq(untranslated(strs.map(::Rosetta._)), []);
    t.eq(::Rosetta._("Direwolves of Bleak Forest"), "Лютоволки Мрачного леса");
    t.eq(::Rosetta._("Gladiators of Аль-Хазиф"), "Гладиаторы (Аль-Хазиф)");
});

test("an arena's name agrees with what it is called", function (t) {
    t.eq(["The Great Arena", "The Gilded Pits of the Sands", "The Crimson Coliseum of Хасан",
          "The Fighting Pit of the South"].map(::Rosetta._),
         ["Великая арена", "Золотые ямы Песков", "Багровый колизей (Хасан)",
          "Бойцовая яма Юга"]);
});

test("the arena's event is in Russian", function (t) {
    ::World.Assets.m.Name = "Псы";
    local arena = ::World.Arena.getArenas()[0];
    ::World.Arena.setCurrentArena(arena);
    ::World.Arena.setCurrentComposition(arena.getCompositions()[0].getID());
    ::World.Arena.setChosenBros([]);
    local event = ::new("scripts/events/events/special/arena_event");
    event.onPrepare();
    local strs = [];
    foreach (id in ["ArenaFight", "ArenaVictory", "ArenaDefeat"]) {
        event.setScreen(event.getScreen(id));
        strs.extend([event.getUITitle(), event.getUIContent()[0].text]);
        strs.extend(event.getUIButtons().map(@(b) b.text));
        foreach (list in event.getUIList()) strs.extend(list.items.map(@(i) i.text));
    }
    t.eq(untranslated(strs), []);

    event.m.Title = "In The Great Arena...";
    t.eq([event.getUITitle() ::Rosetta._("In Хасан...")], ["Великая арена..." "In Хасан..."]);
});

test("the arena's bonuses are in Russian", function (t) {
    local gain = @(_n, _for) ::Rosetta._("You gain [color=#1e861e]" + _n + "[/color] Crowns" + _for);
    t.eq([gain(170, " for fielding a partial force"), gain(130, " for your casualties")],
         ["Вы получаете [color=#1e861e]170[/color] крон за бой неполным составом",
          "Вы получаете [color=#1e861e]130[/color] крон за павших братьев"]);
});

test("the arena window's buttons are in Russian", function (t) {
    t.eq(t.js("(function () {"
        + "var m = new WorldTownScreenArenaDialogModule(null), box = $('<div/>');"
        + "m.createDIV(box);"
        + "var labels = function () { return [m.mLeaveButton, m.mChooseBrotherButton,"
        + "m.mSelectFightButton].map(function (b) { return b.text(); }).join() };"
        + "var ret = labels(); m.mSelectFightButton.changeButtonText('Start');"
        + "m.mLeaveButton.changeButtonText('Back'); return ret + ' ' + labels(); })()"),
        "Уйти,Взять,Выбрать Назад,Взять,Начать");
});
