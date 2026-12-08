// mode: campaign seed=bbtest-battle
// mods: mod_AC@dev mod_msu stdlib@dev mod_pandoras_hobby

// Shots of a companion's tooltip with names of growing length: how long a name the UI fits.
// Run with --env app, by name (not a tale_ file, so suites skip it).

local function untilTooltip(t) {
    local tip = "$('.tooltip-module')";
    return t.untilJs(tip + ".hasClass('display-block') && !" + tip + ".hasClass('velocity-animating') && +" + tip + ".css('opacity') >= 0.99", 300);
}

foreach (name in ["Ritter the Dreadwolf", "Maximilian the Dreadwolf", "Bartholomaeus the Dreadwolf"]) {
    local n = name;
    test("the collar of " + n, function (t) {
        local wolf = ::new("scripts/items/accessory/ph_dreadwolf_item");
        wolf.addXP(3000);
        wolf.m.Name = n;
        ::Tales.equip(t.roster()[0], wolf);
        ::World.State.showCharacterScreen();
        yield t.untilJs("$('.paperdoll-item.has-slot-frame').length > 0");
        t.hover(".paperdoll-item.has-slot-frame:first");
        yield untilTooltip(t);
        yield t.frames(1);
        t.shot("name_" + n.len());
    });
}
