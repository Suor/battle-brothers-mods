// mode: campaign seed=bbtest-battle fresh=1
// matrix: vanilla, reforged, hardened, legends
// mods: mod_fixes@dev mod_msu
//       vanilla: mod_hooks
//       reforged: mod_reforged
//       hardened: mod_reforged mod_hardened
//       legends: mod_legends

// With "Restore equipment" on, a bro whose shield broke in a battle gets the same one from the
// stash, if there is any.

local Kite = "scripts/items/shields/kite_shield", Heater = "scripts/items/shields/heater_shield";
local Named = "scripts/items/shields/named/named_golden_round_shield";
local Offhand = ::Const.ItemSlot.Offhand;

local function shield(_script, _variant = null) {
    local item = ::new(_script);
    if (_variant == "ours") item.onPaintInCompanyColors();
    else if (_variant != null) item.setVariant(_variant);
    return item;
}

// Bros wearing these shields break them in a battle, with the spares in the stash
local function broken(t, _worn, _spares, _blacksmith = true) {
    local gs = ::Settings.getGameplaySettings();
    gs.RestoreEquipment = true;
    gs.AutoLoot = true;
    // or a destroyed shield falls to pieces, not to the ground
    ::World.Assets.m.IsBlacksmithed = _blacksmith;
    local s = t.state, stash = ::World.Assets.getStash();
    s.bros <- t.roster().slice(0, _worn.len());
    s.ids <- s.bros.map(@(b) b.getID());
    s.worn <- _worn;
    s.spares <- _spares;
    foreach (i, bro in s.bros) {
        local items = bro.getItems(), cur = items.getItemAtSlot(Offhand);
        local main = items.getItemAtSlot(::Const.ItemSlot.Mainhand);
        if (main != null) items.unequip(main);
        if (cur != null) items.unequip(cur);
        items.equip(_worn[i]);
    }
    foreach (item in _spares) stash.add(item);
    return t.battle({resources = 40, player = ::Tales.scripted(function (t) {
        foreach (item in t.state.worn) item.applyShieldDamage(1000);
    }, @(t) ::Tactical.getEntityByID(t.state.ids[0]))});
}
// the number of the spare each bro got
local function worn(t) {
    return t.state.bros.map(function (b) {
        local item = b.getItems().getItemAtSlot(Offhand);
        return item == null ? null : t.state.spares.find(item);
    });
}
// the broken shields come back to wait, but Legends loses them outside the arena
local function waits(t) {
    local waits = !::Tales.factor("legends");
    return t.state.worn.map(@(s) waits && s.getFlags().has("fx_RestoreTo"));
}

test("one spare goes to one bro, the other waits for his own", function (t) {
    yield broken(t, [shield(Kite, 1), shield(Kite, 2)], [shield(Kite, 3)]);
    t.eq(worn(t), [0, null]);
    if (!::Tales.factor("legends")) t.eq(waits(t), [false, true]);
});

test("a shield in the company colors is replaced only by one in them", function (t) {
    yield broken(t, [shield(Kite, "ours"), shield(Heater, "ours")],
        [shield(Kite, 3), shield(Heater, 3), shield(Kite, "ours")]);
    t.eq(worn(t), [2, null]);
});

test("an unpainted shield leaves the painted ones to others", function (t) {
    yield broken(t, [shield(Kite, 1)], [shield(Kite, "ours"), shield(Kite, 3)]);
    t.eq(worn(t), [1]);
});

test("the only painted one goes to who had it painted", function (t) {
    yield broken(t, [shield(Kite, 1), shield(Kite, "ours")], [shield(Kite, "ours")]);
    t.eq(worn(t), [null, 0]);
});

test("a shield waited by another bro is left to him", function (t) {
    local spare = shield(Kite, 3);
    spare.getFlags().set("fx_RestoreTo", 1000);
    yield broken(t, [shield(Kite, 1)], [spare]);
    t.eq(worn(t), [null]);
});

test("a named shield is never replaced", function (t) {
    yield broken(t, [shield(Named)], [shield(Named)]);
    t.eq(worn(t), [null]);
    if (!::Tales.factor("legends")) t.eq(waits(t), [true]);
});

test("a shield fallen to pieces is replaced too", function (t) {
    yield broken(t, [shield(Kite, 1)], [shield(Kite, 3)], false);
    t.eq(worn(t), [0]);
});

test("a broken spare or another kind of shield won't do", function (t) {
    local spare = shield(Kite, 3);
    spare.setCondition(0);
    yield broken(t, [shield(Kite, 1)], [spare, shield(Heater, 3)]);
    t.eq(worn(t), [null]);
});
