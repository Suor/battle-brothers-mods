// mode: campaign
// needs: worldgen ui
// matrix: old, new
// mods: mod_hackflows_translations@dev mod_rosetta@dev mod_hooks
//       old: mod_modular_vanilla[default]==0.9.3
//       new: mod_modular_vanilla[default]==0.9.5
// langs: ru

// Modular Vanilla writes the battle log's lines in English over the русификатор's.
// Without Reforged: in Russian it comes with a Framework having its own translation of these

::MVRu <- {};

::MVRu.hit <- function (_foe, _regular) {
    local info = clone ::Const.Tactical.HitInfo;
    info.DamageRegular = _regular;
    info.DamageDirect = 0.0;
    info.BodyPart = ::Const.BodyPart.Body;
    local bro = ::World.getPlayerRoster().getAll()[0];
    _foe.onDamageReceived(bro, ::Tales.attack(bro), info);
}

::MVRu.strip <- function (_actor) {
    local body = _actor.getItems().getItemAtSlot(::Const.ItemSlot.Body);
    if (body != null) _actor.getItems().unequip(body);
}

// An attack with this chance to hit
::MVRu.attack <- function (_foe, _skill) {
    local bro = ::World.getPlayerRoster().getAll()[0];
    bro.m.BaseProperties.MeleeSkill = _skill;
    bro.getSkills().update();
    ::Math.seedRandom(1);
    ::Tales.attack(bro).attackEntity(bro, _foe);
}

// [what makes the game write the line, the line with its numbers as N]
::MVRu.Events <- {
    hit = [@(foe) ::MVRu.attack(foe, 1000),
           "Dorr, используя умение 'Прорыв', попадает по персонажу Разбойник"
               + " (шанс: N, выпало: N)."]
    miss = [@(foe) ::MVRu.attack(foe, -1000),
            "Dorr, используя умение 'Прорыв', промахивается по персонажу Разбойник"
                + " (шанс: N, выпало: N)."]
    wound = [function (foe) {
        ::MVRu.strip(foe);
        ::MVRu.hit(foe, 5);
    }, "Тело персонажа Разбойник получает N урона."]
    // The game's own line since 0.9.4
    explode = [function (foe) {
        local skill = ::new("scripts/skills/actives/explode_skill");
        foe.getSkills().add(skill);
        skill.onUse(foe, foe.getTile());
    }, "Разбойник разорван в клочья!"]
};

foreach (name, event in ::MVRu.Events) {
    local n = name, e = event;
    test("ru: the battle log's " + n, function (t) {
        ::Tales.toughen();
        t.state.event <- e;
        yield t.battle({entities = ::Tales.thugs(3), player = ::Tales.scripted([
            ::Tales.wait(60),
            function (t) {
                local bro = ::World.getPlayerRoster().getAll()[0];
                bro.setName("Dorr");
                bro.setTitle("");
                local foe = ::Tales.hostiles()[0];
                foe.setHitpoints(foe.getHitpointsMax());
                t.js("$('.tactical-screen .ui-control.list .scroll-container').first().empty()");
                t.state.event[0](foe);
            },
            ::Tales.wait(30),
            function (t) {
                local log = t.js("$('.tactical-screen .ui-control.list .scroll-container')"
                    + ".first().text().replace(/\\d+/g, 'N')");
                t.ok(log.find(t.state.event[1]) != null, log);
                t.eq([log.find(" uses "), log.find(" is hit ")], [null, null], log);
            }
        ], @() ::World.getPlayerRoster().getAll()[0], @() true)});
    });
}
