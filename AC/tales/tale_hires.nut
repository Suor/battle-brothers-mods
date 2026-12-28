// mode: campaign seed=bbtest-battle fresh=1
// matrix: vanilla, reforged
// mods: mod_AC@dev mod_msu stdlib@dev
//       reforged: mod_reforged
// include: lib/helpers.nut

// What AC adds to the company in the world. Reforged rewrites how a bro is made and how strong
// the company is, ours has to come after it.

local Beastmaster = "background.companions_beastmaster";
// a large city
local City = "A large city surrounded by lush green meadows, orchards and fields. "
    + "Food stocks are usually filled to the brim.";

local function inTown(_description, _fn) {
    local town = ::Tales.townWith("building.marketplace"), was = town.m.Description;
    town.m.Description = _description;
    ::World.State.setLastEnteredTown(town);
    local ret = _fn(town);
    ::World.State.m.LastEnteredTown = null;
    town.m.Description = was;
    return ret;
}
local function hireIn(_description, _background = "houndmaster_background") {
    return inTown(_description, @(_) ::Tales.hire(_background));
}

local function describe(_bro) {
    local bg = _bro.getBackground();
    return [bg.getID(), bg.getName(), bg.m.Level, bg.m.DailyCostMult, bg.m.IsNew,
        bg.getDescription(),
        _bro.getSkills().getAllSkillsOfType(::Const.SkillType.Background).len()];
}

test("a houndmaster hired in a large city is a beastmaster, and stays one", function (t) {
    local ids = {city = hireIn(City).getID(), village = hireIn("A village.").getID(),
        farmhand = hireIn(City, "farmhand_background").getID()};
    local got = {}, bros = {};
    foreach (place, id in ids) {
        bros[place] <- describe(::Tales.byId(id));
        got[place] <- bros[place][0];
    }
    t.eq(got, {city = Beastmaster, village = "background.houndmaster",
        farmhand = "background.farmhand"});
    t.state.ids <- ids;
    t.state.bros <- bros;
    t.save("hired");
    yield t.load("hired");
    foreach (place, id in t.state.ids)
        t.eq(describe(::Tales.byId(id)), t.state.bros[place], place + " after a load");
});

test("a beastmaster is whole: talents, traits, HP", function (t) {
    local bro = hireIn(City);
    t.eq([::Tales.talentCount(bro), bro.getHitpoints() == bro.getHitpointsMax(),
        bro.getAttributeLevelUpValues().hitpointsIncrease > 0], [3, true, true],
        "[talents, full HP, levels up]");
});

test("a large city drafts houndmasters, twice as likely, once", function (t) {
    inTown(City, function (town) {
        local was = town.m.DraftList;
        town.m.DraftList = ["farmhand_background", "miller_background"];
        town.updateRoster(true);
        town.updateRoster(true);
        t.eq(town.m.DraftList, ["farmhand_background", "miller_background",
            "houndmaster_background", "houndmaster_background"]);
        town.m.DraftList = was;
    });
});

test("companions add to the company's strength", function (t) {
    local party = ::World.State.getPlayer(), bro = t.roster()[0];
    local old = bro.getItems().getItemAtSlot(::Const.ItemSlot.Accessory);
    if (old != null) bro.getItems().unequip(old);
    party.updateStrength();
    local alone = party.getStrength();
    local wolf = ::Tales.equip(bro, ::ACT.collar(::Const.Companions.TypeList.Direwolf));
    wolf.setLevel(11);
    party.updateStrength();
    local strength = ::Const.Companions.Library[wolf.getType()].PartyStrength;
    t.eq(party.getStrength() - alone, ::Math.round(11 * strength / 8.25).tofloat());
});

test("companions heal by the hour, worn and stashed", function (t) {
    local worn = ::Tales.equip(t.roster()[0], ::ACT.collar(::Const.Companions.TypeList.Wardog));
    local stashed = ::ACT.collar(::Const.Companions.TypeList.Spider);
    ::World.Assets.getStash().add(stashed);
    worn.setWounds(50);
    stashed.setWounds(1);
    ::World.Assets.m.LastHourUpdated = -1;
    ::World.Assets.update(::World.State);
    t.eq([worn.getWounds(), stashed.getWounds()], [48, 0]);
    ::World.Assets.getStash().remove(stashed);
});

test("an armor upgrade keeps the dog", function (t) {
    local bro = t.roster()[0], T = ::Const.Companions.TypeList;
    foreach (row in [["wardog", "WardogArmor", "WardogArmorHeavy"],
            ["warhound", "WarhoundArmor", "WarhoundArmorHeavy"]]) {
        local dog = ::Tales.equip(bro, "scripts/items/accessory/" + row[0] + "_item");
        dog.setName("Ritter");
        dog.addXP(3000);
        dog.setWounds(7);
        local was = ::ACT.describe(dog);
        foreach (i, upgrade in ["wardog_armor_upgrade_item", "wardog_heavy_armor_upgrade_item"]) {
            local used = ::new("scripts/items/misc/" + upgrade).onUse(bro);
            local now = ::ACT.describe(bro.getItems().getItemAtSlot(::Const.ItemSlot.Accessory));
            t.eq([used, now[2]], [true, T[row[i + 1]]], row[0] + " with " + upgrade);
            t.eq([now[1], now[3], now[4], now[5], now[6], now[7]],
                [was[1], was[3], was[4], was[5], was[6], was[7]], row[0] + " with " + upgrade);
        }
    }
});
