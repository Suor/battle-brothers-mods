// mode: campaign seed=bbtest-battle
// mods: mod_AC@dev mod_msu stdlib@dev mod_pandoras_hobby
// include: lib/helpers.nut

// Companions of another mod (Pandora's Hobby's dreadwolf) grow in levels; a recipe eating ours passes on a name, half
// the levels and an earned quirk.

local function stashed(_id) {
    foreach (item in ::World.Assets.getStash().getItems())
        if (item != null && item.getID() == _id) return item;
    return null;
}

// A wardog of level 6 named "Ritter the Brave", with the ingredients of _blueprint in the stash.
local function ritter(_blueprint) {
    local dog = ::new("scripts/items/accessory/wardog_item");
    dog.setName("Ritter the Brave");
    dog.setXP(::Const.LevelXP[5]);
    dog.updateLevel();
    local stash = ::World.Assets.getStash();
    stash.add(dog);
    foreach (c in _blueprint.m.PreviewComponents)
        if (c.Instance.getID() != "accessory.wardog") stash.add(::new(::IO.scriptFilenameByHash(c.Instance.ClassNameHash)));
    _blueprint.m.TimesCrafted = 1;
    return dog;
}

local function earned(_dog) {
    local out = [];
    foreach (q in _dog.getQuirks())
        if (::Const.Companions.Library[_dog.getType()].BasicQuirks.find(q) == null) out.push(q);
    return out;
}

test("a recipe is named after the companion it eats", function (t) {
    local bp = ::new("scripts/crafting/blueprints/pandora/misc/ph_warwolf_01_blueprint");
    ritter(bp);
    t.eq(bp.getName(), "Ritter");
});

test("a recipe passes on the name, half the levels and an earned quirk", function (t) {
    local bp = ::new("scripts/crafting/blueprints/pandora/misc/ph_warwolf_01_blueprint");
    local dog = ritter(bp), quirks = earned(dog);
    bp.craft();
    local wolf = stashed("accessory.warwolf");
    t.eq([stashed("accessory.wardog"), wolf.getName().slice(0, 6), wolf.getName().find("Brave"), wolf.getLevel()],
        [null, "Ritter", null, 3]);
    local kept = earned(wolf).filter(@(_, q) quirks.find(q) != null);
    t.eq(kept.len(), 1, "one quirk of Ritter's");
});

test("a dreadwolf of a recipe is Ritter the Dreadwolf, of level 3", function (t) {
    local bp = ::new("scripts/crafting/blueprints/pandora/smith/ph_dreadwolf_02_blueprint");
    bp.isQualified = @() true;  // it takes followers of Pandora's Hobby
    ritter(bp);
    bp.craft();
    local wolf = stashed("accessory.ph_dreadwolf");
    t.eq([wolf.getName(), wolf.getType(), wolf.getLevel()], ["Ritter the Dreadwolf", ::Const.Companions.TypeList.Dreadwolf, 3]);
});

test("a dreadwolf grows, keeps it through a save, shows it in its tooltip", function (t) {
    local wolf = ::new("scripts/items/accessory/ph_dreadwolf_item");
    ::World.Assets.getStash().add(wolf);
    wolf.addXP(3000);
    local was = ::ACT.describe(wolf), gains = 0;
    foreach (v in wolf.m.Attributes) gains += v;
    t.eq([was[3] > 1, gains > 0, wolf.getAttributes().Hitpoints - wolf.m.Attributes.Hitpoints], [true, true, 120]);
    t.ok(wolf.getTooltip().len() > 5, "a tooltip");
    t.save("wolf");
    yield t.load("wolf");
    t.eq(::ACT.describe(stashed("accessory.ph_dreadwolf")), was);
});

test("an unleashed dreadwolf has its gains and quirks, and earns", function (t) {
    ::Tales.toughen();
    local bro = t.roster()[0], id = t.state.id <- bro.getID();
    local wolf = ::new("scripts/items/accessory/ph_dreadwolf_item");
    wolf.addXP(3000);
    ::Tales.equip(bro, wolf);
    local out = t.state.out <- {xp = wolf.getXP()};
    yield t.battle({spawn = "BanditRaiders", resources = 40, player = ::Tales.scripted([function (t) {
        local bro = ::Tactical.getEntityByID(t.state.id);
        local tile = ::Tales.freeNear(bro);
        bro.getSkills().getSkillByID("actives.ph_unleash_dreadwolf").onUse(bro, tile);
        local beast = tile.getEntity(), b = beast.getBaseProperties();
        t.state.out.hp <- [b.Hitpoints, beast.getHitpoints()];
        t.state.out.quirks <- bro.getItems().getItemAtSlot(::Const.ItemSlot.Accessory).getQuirks()
            .filter(@(_, q) !beast.getSkills().hasSkill(::new(q).getID()));
    }], @(t) ::Tactical.getEntityByID(t.state.id))});
    local gain = wolf.m.Attributes.Hitpoints;
    t.eq([out.hp, out.quirks], [[120 + gain, 120 + gain], []]);
    t.ok(wolf.getXP() > out.xp, "earned in battle");
});
