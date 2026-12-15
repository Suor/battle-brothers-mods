// mode: campaign seed=bbtest-battle fresh=1
// needs: worldgen saves
// matrix: vanilla, reforged, hardened, legends
// mods: mod_fixes@dev mod_msu
//       vanilla: mod_hooks
//       reforged: mod_reforged
//       hardened: mod_reforged mod_hardened
//       legends: mod_legends

// With "Restore equipment" on, a weapon dropped in a battle and looted goes back on its bro, the one he picked up
// instead goes to the stash; a shield broken in the battle goes back on once repaired a bit.
// Legends: a broken shield is lost outside the arena.

local function stashed(_item) {
    return ::World.Assets.getStash().getItemByInstanceID(_item.getInstanceID()) != null;
}

test("dropped gear goes back on after the battle", function (t) {
    local gs = ::Settings.getGameplaySettings();
    gs.RestoreEquipment = true;
    gs.AutoLoot = true;
    ::World.Assets.m.IsBlacksmithed = true;  // a destroyed shield falls to the ground, not to pieces
    ::World.Assets.m.ArmorParts = 100;

    local bro = t.roster()[0], name = bro.getName();
    local s = t.state;
    s.id <- bro.getID();
    s.sword <- ::Tales.equip(bro, "scripts/items/weapons/arming_sword");
    s.shield <- ::Tales.equip(bro, "scripts/items/shields/kite_shield");
    s.spear <- ::new("scripts/items/weapons/militia_spear");
    yield t.battle({resources = 40, player = ::Tales.scripted(function (t) {
        local s = t.state, bro = ::Tactical.getEntityByID(s.id);
        s.sword.drop();
        bro.getItems().equip(s.spear);
        s.shield.applyShieldDamage(1000);
    }, @(t) ::Tactical.getEntityByID(t.state.id))});

    local items = bro.getItems(), sword = s.sword, shield = s.shield;
    t.eq([items.getItemAtSlot(::Const.ItemSlot.Mainhand) == sword, stashed(s.spear)], [true, true], "the sword is back");
    if (::Tales.factor("legends")) {
        t.eq(stashed(shield), false, "Legends drops a broken shield only in the arena");
        return;
    }
    t.eq([items.getItemAtSlot(::Const.ItemSlot.Offhand), stashed(shield), shield.getCondition(), shield.isToBeRepaired()],
        [null, true, 0, true], "the broken shield waits in the stash");

    t.save("restore_dropped");
    yield t.load("restore_dropped");
    bro = ::Tales.byName(name);
    yield t.days(0.5);
    local worn = bro.getItems().getItemAtSlot(::Const.ItemSlot.Offhand);
    t.ok(worn != null, "a shield on");
    t.eq([worn.getID(), worn.getCondition() > 0, worn.getFlags().has("fx_RestoreTo")], ["shield.kite_shield", true, false]);
});
