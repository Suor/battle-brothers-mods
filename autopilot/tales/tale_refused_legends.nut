// mode: campaign seed=bbtest-battle fresh=1
// matrix: legends19, legends20
// mods: mod_autopilot_new@dev mod_ap_probe mod_challenges@dev stdlib@dev
//       legends19: mod_legends==19.4.23
//       legends20: mod_legends==20.0.0
// include: lib/helpers.nut lib/legends_helpers.nut

// Legends' equip() puts a second one-hander into a free offhand and refuses one from the bag.

test("asked whether he can take an item: nothing about him changes", function (t) {
    ::Challenges.Mod.ModSettings.getSetting("noTwoHandedSwords").set(true);
    local bro = t.roster()[0], items = bro.getItems(), S = ::Const.ItemSlot;
    ::APT.clearBag(bro);
    foreach (slot in [S.Mainhand, S.Offhand]) {
        local item = items.getItemAtSlot(slot);
        if (item != null) items.unequip(item);
    }
    local knife = ::new("scripts/items/weapons/knife");
    items.equip(knife);
    local skills = bro.getSkills().m.Skills.map(@(s) s.getID());
    local can = ["weapons/hand_axe", "weapons/greatsword", "shields/wooden_shield"].map(function (p) {
        local item = ::APT.bag(bro, "scripts/items/" + p);
        local ret = ::Autopilot.canEquip(bro, item);
        items.removeFromBag(item);
        return ret;
    });
    t.eq(can, [true, false, true], "hand axe, greatsword banned by Challenges, wooden shield");
    t.ok(items.getItemAtSlot(S.Mainhand) == knife, "the knife still in hand");
    t.eq(items.getItemAtSlot(S.Offhand), null, "offhand");
    t.eq(bro.getSkills().m.Skills.map(@(s) s.getID()), skills, "skills");
});
