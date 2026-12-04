// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_autopilot_new@dev mod_ap_probe stdlib@dev
// include: lib/helpers.nut

// Weapon swaps with the bag.

test("KB37: a two-hander drawn from a full bag: the old weapon goes to the bag, the shield to the ground", function (t) {
    ::Tales.toughen(null, true);
    local seen = t.state.seen <- {};
    local p = ::APT.pilot({before = function (_e, t) {
        local wendel = ::Tales.byName("Wendel"), items = wendel.getItems();
        local spear = items.getItemAtSlot(::Const.ItemSlot.Mainhand), shield = items.getItemAtSlot(::Const.ItemSlot.Offhand);
        ::APT.clearBag(wendel);
        local axe = ::APT.bag(wendel, "scripts/items/weapons/woodcutters_axe");
        ::APT.bag(wendel, "scripts/items/accessory/bandage_item");
        local b = ::new("scripts/ai/tactical/behaviors/ai_switchto_melee");
        b.setAgent(wendel.getAIAgent());
        b.m.WeaponToEquip = axe;
        b.onExecute(wendel);
        t.state.seen.slots <- [axe, spear, shield].map(@(i) i.getCurrentSlotType());
        t.state.seen.ground <- wendel.getTile().Items.map(@(i) i.getID());
        t.state.seen.shield <- shield.getID();
    }});
    yield t.battle({entities = ::Tales.thugs(3), player = p.fn, maxFrames = 30000});
    local S = ::Const.ItemSlot;
    t.eq(seen.slots, [S.Mainhand, S.Bag, S.None], "axe, spear, shield");
    t.eq(seen.ground, [seen.shield], "items on Wendel's tile");
});
