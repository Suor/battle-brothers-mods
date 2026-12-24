// mode: campaign
// needs: worldgen ui
// mods: mod_compact_combat_log@../../../3rdparty/mod_compact_combat_log mod_reforged
//       mod_hackflows_translations@dev mod_rosetta@dev mod_hooks
// langs: ru

// Compact Combat Log tells the game's lines by their English words: one it doesn't know stays
// in the log as is, and the damage or whatever it's about isn't shown.

::CLRu <- {};

::CLRu.hit <- function (_foe, _regular, _armor) {
    local info = clone ::Const.Tactical.HitInfo;
    info.DamageRegular = _regular;
    info.DamageArmor = _armor;
    info.DamageDirect = 0.0;
    info.BodyPart = ::Const.BodyPart.Body;
    local bro = ::World.getPlayerRoster().getAll()[0];
    _foe.onDamageReceived(bro, ::Tales.attack(bro), info);
};

// [what makes the game write that line about the foe, what the log shows for it]
::CLRu.Events <- {
    armor = [@(foe) ::CLRu.hit(foe, 0, 10), "Разбойник: Прорыв -10(55)"]
    armorDestroyed = [@(foe) ::CLRu.hit(foe, 0, 400), "Разбойник: Прорыв -65×"]
    wound = [function (foe) {
        ::CLRu.strip(foe);
        ::CLRu.hit(foe, 5, 0);
    }, "Разбойник: Прорыв  -5(50)"]
    kill = [function (foe) {
        ::CLRu.strip(foe);
        ::CLRu.hit(foe, 900, 0);
    }, "Разбойник: Прорыв  -900 dead"]
    struckDown = [function (_) {
        local bro = ::World.getPlayerRoster().getAll()[1];
        bro.setName("Dorr");
        bro.setTitle("");
        bro.m.BaseProperties.SurviveWithInjuryChanceMult = 1000.0;
        bro.getSkills().update();
        ::CLRu.strip(bro);
        ::CLRu.hit(bro, 900, 0);
    }, "Dorr: Прорыв  -900 Struck down"]
    shield = [function (foe) {
        ::Tales.equip(foe, "scripts/items/shields/wooden_shield");
        local bro = ::World.getPlayerRoster().getAll()[0], skill = ::Tales.attack(bro);
        ::CompactLog.LastEventByUser[bro.getID()] <- ::CompactLog.newEventID();
        skill.onShieldHit({User = bro, Skill = skill, TargetEntity = foe,
                           Shield = foe.getOffhandItem()});
    }, "-1(99)"]
};

::CLRu.strip <- function (_actor) {
    local body = _actor.getItems().getItemAtSlot(::Const.ItemSlot.Body);
    if (body != null) _actor.getItems().unequip(body);
}

// The sighted come first, how many depends on the map
::CLRu.sighted <- "Discovered: Разбойник (N)";
::CLRu.log <- @(t) t.js("$('.tactical-screen .ui-control.list .scroll-container').first().text()"
    + ".replace(/\\(\\d\\)/, '(N)')");

foreach (name, event in ::CLRu.Events) {
    local n = name, e = event;
    test(n, function (t) {
        ::Tales.toughen();
        t.state.event <- e;
        yield t.battle({entities = ::Tales.thugs(3), player = ::Tales.scripted([
            ::Tales.wait(60),
            function (t) {
                local foe = ::Tales.hostiles()[0];
                foe.setHitpoints(foe.getHitpointsMax());
                ::Tales.equip(foe, "scripts/items/armor/gambeson");
                t.state.event[0](foe);
            },
            ::Tales.wait(30),
            function (t) {
                local log = ::CLRu.log(t), wanted = t.state.event[1];
                // Morale checks of those around may follow
                wanted = ::CLRu.sighted + wanted;
                t.eq(log.slice(0, ::Math.min(log.len(), wanted.len())), wanted);
            }
        ], @() ::World.getPlayerRoster().getAll()[0], @() true)});
    });
}
