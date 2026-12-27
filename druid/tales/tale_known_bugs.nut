// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_druid@dev mod_hooks stdlib@dev
// include: lib/kb1_body.nut

test("DR-KB1: a summoned beast is ours, faces right and acts", ::DRKB1.summon);
test("DR-KB1: every beast type is ours, faces right and acts", ::DRKB1.everyType);

// ::Tactical.State stays as null after the first battle.
test("DR-KB4: Beastform taken in the world after a battle puts the crossbow in the bag", function (t) {
    yield t.battle({entities = ::Tales.thugs(1), player = @(t) ::Tales.killAll()});
    local bro = t.roster()[0], items = bro.getItems();
    foreach (item in items.getAllItems()) items.unequip(item);
    local bow = ::Tales.equip(bro, "scripts/items/weapons/light_crossbow");
    bro.getSkills().add(::new("scripts/skills/perks/perk_druid_beastform"));
    t.eq([items.getItemAtSlot(::Const.ItemSlot.Mainhand) == null, items.getItemAtBagSlot(0) == bow],
        [true, true], "[hands empty, in the bag]");
});
