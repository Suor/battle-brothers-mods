// mode: campaign seed=bbtest-battle origin=scenario.bard fresh=1
// matrix: vanilla, reforged
// mods: mod_bard@dev stdlib@dev
//       reforged: mod_reforged

// The Merry Band origin: uneven relations, songs in taverns, rowdy recruits.

local function relation(_faction) {
    return ::World.FactionManager.getFaction(_faction).getPlayerRelation();
}
// Relations with everybody hiring, the lowest first
local function relations() {
    local ret = [];
    foreach (type in ["Settlement", "NobleHouse", "OrientalCityState"])
        foreach (f in ::World.FactionManager.getFactionsOfType(::Const.FactionType[type]))
            ret.push(f.getPlayerRelation());
    ret.sort();
    return ret;
}
local function nearest() {
    local here = ::World.State.getPlayer().getTile(), best = null, dist = 9999;
    foreach (s in ::World.EntityManager.getSettlements()) {
        local d = s.getTile().getDistanceTo(here);
        if (d >= dist) continue;
        dist = d;
        best = s;
    }
    return best;
}
local function tavern() {
    return ::Tales.townWith("building.tavern").getBuilding("building.tavern");
}
local function song(_tavern) {
    local e = ::World.Events.getEvent("event.bard_tavern");
    e.setTavern(_tavern);
    return e;
}
// Sings, answers with the option, gives the first screen's ID
local function sing(_tavern, _option = 0) {
    local e = song(_tavern);
    e.fire();
    local ret = e.m.ActiveScreen.ID;
    e.processInput(_option);
    e.clear();
    return ret;
}
// Repeats a song till the wanted screen comes up, the event left on it
local function singTill(_tavern, _screen) {
    local e = song(_tavern);
    for (local i = 0; i < 100; i++) {
        e.setTavern(_tavern);
        e.fire();
        if (e.m.ActiveScreen.ID == _screen) return e;
        e.clear();
    }
    throw "no " + _screen + " in 100 songs";
}

test("a bard with a horn and three northerners, one bruised", function (t) {
    local bros = t.roster(), bard = bros[0];
    t.eq(bros.map(@(b) b.getBackground().getID()), ["background.minstrel",
        "background.barbarian", "background.brawler", "background.wildman"]);
    t.eq(bard.getSkills().hasSkill("actives.bard_horn"), true);
    t.eq(bros.map(@(b) b.getSkills().hasSkill("injury.bruised_leg")),
        [false, false, true, false]);
    local dressed = bros.filter(@(_, b)
        b.getItems().getItemAtSlot(::Const.ItemSlot.Body) != null
            && b.getItems().getItemAtSlot(::Const.ItemSlot.Mainhand) != null);
    t.eq(dressed.len(), 4);
});

test("starts in the north by a town of 30, others are 35 to 65", function (t) {
    local town = nearest(), all = relations();
    t.eq(town.m.IsBardNorthern, true);
    // A new campaign lives through a day, bad relations have mended a bit
    t.eq(relation(town.getFaction()), 30.25);
    t.eq([all[0], all[1] >= 35, all.top() <= 65], [30.25, true, true]);
    t.eq([all[1] < 50, all.top() > 50], [true, true], "some worse, some better");
});

test("relations drift to the middle as ever", {needs = ["worldgen"]}, function (t) {
    local f = ::World.FactionManager.getFactionsOfType(::Const.FactionType.Settlement)[0];
    f.setPlayerRelation(30.0);
    f.normalizeRelation();
    local bad = f.getPlayerRelation();
    f.setPlayerRelation(60.0);
    f.normalizeRelation();
    t.eq([bad, f.getPlayerRelation()], [30.25, 59.75]);
});

test("loud fame: relations change by half more both ways", function (t) {
    local f = ::World.FactionManager.getFactionsOfType(::Const.FactionType.NobleHouse)[0];
    f.setPlayerRelation(50.0);
    f.addPlayerRelation(10.0);
    local up = f.getPlayerRelation();
    f.addPlayerRelation(-20.0);
    t.eq([up, f.getPlayerRelation()], [65.0, 35.0]);
});

test("rowdy fellows are cheaper, the pious dearer", function (t) {
    local cost = function (_background) {
        local b = ::Tales.recruit(_background);
        b.m.HiringCost = 1000;
        return b.getHiringCost();
    };
    t.eq(["brawler", "barbarian", "monk", "witchhunter", "farmhand"]
        .map(@(b) cost(b + "_background")), [700, 700, 1300, 1300, 1000]);
});

test("barbarians look for work in the north only", function (t) {
    local came = {north = 0, south = 0};
    foreach (s in ::World.EntityManager.getSettlements()) {
        for (local i = 0; i < 40; i++) {
            ::World.getRoster(s.getID()).clear();
            s.updateRoster(true);
            foreach (b in ::World.getRoster(s.getID()).getAll())
                if (b.getBackground().getID() == "background.barbarian")
                    came[s.m.IsBardNorthern ? "north" : "south"]++;
        }
    }
    t.eq([came.north > 0, came.south], [true, 0]);
});

test("the first song in a tavern is safe, so is one after a battle", function (t) {
    local place = tavern(), screens = [];
    for (local i = 0; i < 20; i++) {
        screens.push(sing(place));
        ::World.Assets.getOrigin().onBattleWon([]);
    }
    t.eq(screens.filter(@(_, s) s == "Song").len(), 20);
    t.eq(song(place).getBrawlChance(), 0);
});

test("songs in a row risk a brawl, each more, another tavern is not tired yet", function (t) {
    local place = tavern(), chances = [];
    for (local i = 0; i < 6; i++) {
        chances.push(song(place).getBrawlChance());
        song(place).countSong();
    }
    t.eq(chances, [0, 35, 55, 75, 95, 95]);
    foreach (s in ::World.EntityManager.getSettlements()) {
        if (!s.hasBuilding("building.tavern") || s.getID() == place.getSettlement().getID())
            continue;
        t.eq(song(s.getBuilding("building.tavern")).getBrawlChance(), 0);
        return;
    }
    t.fail("no second tavern");
});

test("the coins are taken: money, no friends", function (t) {
    local place = tavern(), faction = place.getSettlement().getFaction();
    local money = ::World.Assets.getMoney(), was = relation(faction);
    local coins = song(place).getCoins();
    sing(place, 0);
    t.eq([::World.Assets.getMoney() - money, relation(faction)], [coins, was]);
});

test("a round for everybody: friends and cheer as from a paid one, no money", function (t) {
    local place = tavern(), faction = place.getSettlement().getFaction();
    ::World.Assets.setMoney(0);
    ::World.FactionManager.getFaction(faction).setPlayerRelation(40.0);
    foreach (b in t.roster()) b.m.Mood = 3.0;
    local e = singTill(place, "Song");
    e.processInput(1);
    t.eq(e.m.ActiveScreen.ID, "Round");
    t.eq([::World.Assets.getMoney(), relation(faction) > 43, place.m.RoundsGiven], [0, true, 1]);
    // As many rounds as it takes for all to cheer up
    for (local i = 0; i < 60; i++) {
        singTill(place, "Song").processInput(1);
        ::World.Assets.getOrigin().onBattleWon([]);
    }
    local glad = t.roster().filter(@(_, b) b.getMood() > 3.0);
    local drunk = t.roster().filter(@(_, b) b.getSkills().hasSkill("effects.drunk"));
    t.eq([glad.len(), drunk.len() > 0], [4, true]);
});

test("a brawl: somebody is hurt, the town is cross, no coins", function (t) {
    local place = tavern(), faction = place.getSettlement().getFaction();
    ::World.FactionManager.getFaction(faction).setPlayerRelation(50.0);
    foreach (b in t.roster()) b.setHitpoints(b.getHitpointsMax());
    song(place).countSong();
    local money = ::World.Assets.getMoney();
    singTill(place, "Brawl");
    local hurt = t.roster().filter(@(_, b) b.getHitpoints() < b.getHitpointsMax());
    t.eq([hurt.len() > 0, relation(faction), ::World.Assets.getMoney()], [true, 42, money]);
});

test("songs sung are kept in a save", function (t) {
    local town = tavern().getSettlement().getID();
    ::World.Assets.getOrigin().onBattleWon([]);
    song(tavern()).countSong();
    t.save("sung");
    yield t.load("sung");
    local place = ::World.getEntityByID(town).getBuilding("building.tavern");
    t.eq(song(place).getBrawlChance(), 35);
});

test("no bard, no song", function (t) {
    t.eq(::Bard.canSing(), true);
    ::World.getPlayerRoster().remove(t.roster()[0]);
    t.eq(::Bard.canSing(), false);
});

test("the bard has 3 talents of two stars or more, one is to hit with", function (t) {
    local roster = ::World.getPlayerRoster(), A = ::Const.Attributes, bad = [], hits = {};
    for (local i = 0; i < 40; i++) {
        roster.clear();
        ::World.Assets.getOrigin().onSpawnAssets();
        local bard = roster.getAll()[0], talents = bard.getTalents();
        local stars = talents.filter(@(_, s) s > 0);
        local melee = talents[A.MeleeSkill] > 0, ranged = talents[A.RangedSkill] > 0;
        // Level ups are rolled by the same talents, never the least with stars
        local low = talents.filter(@(a, s) s > 0 && bard.m.Attributes[a].filter(
            @(_, up) up <= ::Const.AttributesLevelUp[a].Min).len() > 0);
        if (bard.getBackground().getID() != "background.minstrel" || stars.len() != 3
            || stars.find(1) != null || !melee && !ranged || low.len() > 0)
            bad.push(::std.Debug.pp(talents));
        if (melee) hits.melee <- true;
        if (ranged) hits.ranged <- true;
    }
    t.eq([bad, hits.len()], [[], 2]);
});

test("the bard is armed for his better skill, by its maximum and stars", function (t) {
    local roster = ::World.getPlayerRoster(), A = ::Const.Attributes, bard = t.roster()[0];
    local throws = function (_melee, _ranged, _meleeStars, _rangedStars) {
        local props = bard.getBaseProperties(), talents = bard.getTalents();
        props.MeleeSkill = _melee;
        props.RangedSkill = _ranged;
        talents[A.MeleeSkill] = _meleeStars;
        talents[A.RangedSkill] = _rangedStars;
        return ::World.Assets.getOrigin().isThrower(bard);
    };
    t.eq([throws(57, 42, 0, 0), throws(56, 42, 0, 0), throws(57, 41, 0, 0)],
        [false, true, false], "by a maximum of each");
    t.eq([throws(57, 33, 0, 2), throws(57, 32, 0, 2), throws(57, 32, 0, 3)],
        [true, false, true], "a star is 5");
    t.eq([throws(47, 42, 2, 0), throws(47, 42, 3, 0), throws(47, 32, 2, 3)],
        [false, false, true], "stars in both");

    local armed = {}, bad = [];
    for (local i = 0; i < 40; i++) {
        roster.clear();
        ::World.Assets.getOrigin().onSpawnAssets();
        local one = roster.getAll()[0];
        local weapon = one.getItems().getItemAtSlot(::Const.ItemSlot.Mainhand);
        local isThrown = weapon.isItemType(::Const.Items.ItemType.RangedWeapon);
        armed[weapon.getID()] <- true;
        if (isThrown != ::World.Assets.getOrigin().isThrower(one)
            || !one.getSkills().hasSkill("actives.bard_horn")) bad.push(weapon.getID());
    }
    local ids = ::std.Table.keys(armed);
    ids.sort();
    t.eq([bad, ids], [[], ["weapon.antler_cleaver", "weapon.claw_club", "weapon.javelin",
                           "weapon.throwing_axe"]]);
});

if (::Tales.factor("reforged"))
test("a thrower has Throwing in his tree, in place of another weapon", function (t) {
    local roster = ::World.getPlayerRoster(), bad = [], thrown = 0;
    local weapons = ::DynamicPerks.PerkGroupCategories.findById("pgc.rf_weapon").getGroups();
    for (local i = 0; i < 60; i++) {
        roster.clear();
        ::World.Assets.getOrigin().onSpawnAssets();
        local bard = roster.getAll()[0], tree = bard.getPerkTree();
        if (!::World.Assets.getOrigin().isThrower(bard)) continue;
        thrown++;
        local his = weapons.filter(@(_, id) tree.hasPerkGroup(id));
        if (!tree.hasPerkGroup("pg.rf_throwing") || his.len() < 2
            || tree.getPerkTier("perk.mastery.throwing") != 4) bad.push(his);
    }
    t.eq([bad, thrown > 0], [[], true]);

    local tree = ::Tales.recruit("minstrel_background").getPerkTree();
    local teach = function (_groups) {
        foreach (id in weapons) if (tree.hasPerkGroup(id)) tree.removePerkGroup(id);
        foreach (id in _groups) tree.addPerkGroup("pg.rf_" + id);
        ::World.Assets.getOrigin().teachToThrow(tree);
        return weapons.filter(@(_, id) tree.hasPerkGroup(id)).map(@(id) id.slice(6));
    }
    t.eq(teach(["axe", "bow"]), ["axe", "throwing"], "a bow goes first");
    t.eq(teach(["crossbow", "sword"]), ["sword", "throwing"], "so does a crossbow");
    t.eq(teach(["sword", "throwing"]), ["sword", "throwing"], "has it already");
    t.eq(teach(["sword"]), ["throwing"]);
    t.eq([tree.hasPerk("perk.mastery.sword"), tree.hasPerk("perk.mastery.throwing")],
        [false, true]);
});
