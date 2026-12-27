// mode: campaign seed=bbtest-battle fresh=1
// matrix: legends19, legends20
// mods: mod_fixes@dev mod_msu stdlib@dev
//       legends19: mod_legends~=19.4
//       legends20: mod_legends

// Legends' barbarians fight with an axe in each hand and may put away the one in the main hand.
// Split Shield stays by the other axe, vanilla's AI looks up its damage in the empty hand.

test("an enemy with only an off-hand axe goes on fighting", function (t) {
    local st = {turns = 0};
    foreach (bro in t.roster()) ::Tales.equip(bro, "scripts/items/shields/wooden_shield");
    ::Tales.toughen(null, true);
    local arm = function () {
        local m = st.m <- ::Tales.hostiles()[0], items = m.getItems();
        foreach (it in items.getAllItemsAtSlot(::Const.ItemSlot.Bag)) items.removeFromBag(it);
        items.unequip(items.getItemAtSlot(::Const.ItemSlot.Offhand));
        ::Tales.equip(m, "scripts/items/weapons/hand_axe");
        local axe = items.getItemAtSlot(::Const.ItemSlot.Mainhand);
        items.equip(::new("scripts/items/weapons/hand_axe"));
        items.unequip(axe);
        items.addToBag(axe);
        ::Tactical.getNavigator().teleport(m, ::Tales.freeNear(t.roster()[0]), null, null, false);
        st.hands <- [::Const.ItemSlot.Mainhand, ::Const.ItemSlot.Offhand].map(function (s) {
            local it = items.getItemAtSlot(s);
            return it == null ? null : it.getID();
        });
        st.split <- m.getSkills().hasSkill("actives.split_shield");
    };
    local play = ::Tales.scripted([arm], @() null, @() ::Time.getRound() > 3);
    yield t.battle({entities = [::Tales.unit("BarbarianMarauder", "humans/barbarian_marauder")],
        player = play});
    t.eq([st.hands, st.split], [[null, "weapon.hand_axe"], true], "[hands, splits shields]");
});
