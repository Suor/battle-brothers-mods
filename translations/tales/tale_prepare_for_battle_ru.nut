// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_prepare_for_battle@../../../3rdparty/prepare_for_battle mod_msu
//       mod_hackflows_translations@dev mod_rosetta@dev stdlib@dev
// langs: ru
// needs: ui

test("the button to prepare for battle is in Russian", function (t) {
    yield t.until(@() !::World.State.getMenuStack().hasBacksteps(), 300, "the world map idle");
    ::World.State.m.CombatDialog.show([], ["banner_01"], ["banner_02"], true, true, "", null, "Отступить!");
    yield t.untilJs("$('.world-combat-dialog .l-prepare-button').length > 0");
    t.eq(t.js("$('.world-combat-dialog .l-prepare-button').text()"), "Подготовиться!");
    if (t.env == "app") {
        yield t.frames(60);
        t.probe("shot", t.shot("prepare"));
    }
});
