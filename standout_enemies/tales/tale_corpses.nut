// mode: campaign seed=bbtest-battle fresh=1
// matrix: vanilla, reforged
// mods: mod_standout_enemies@dev mod_msu stdlib@dev
//       reforged: mod_reforged

// A quirk outlives its bearer once: goes to the corpse and to who rises from it, from a wolfrider
// to the goblin who lost the wolf or the wolf who lost the goblin. The classes differ in depth:
// a zombie and a skeleton are actors, a yeoman and a knight are zombies, a wolfrider is a goblin.
// Humans, a brother too, rise as a class of their own, zombie_player.

// A quirk noting in _log whom it was applied to
local function testQuirk(_log) {
    return {pp = "Test", XPMult = 2.0, Prefix = "Tested", apply = @(e) _log.push(e.ClassName)};
}

test("a risen dead has the quirk of his corpse, once", function (t) {
    local types = {zombie = "Zombie", zombie_yeoman = "ZombieYeoman", zombie_knight = "ZombieKnight",
        skeleton_medium = "SkeletonMedium", bandit_raider = "BanditRaider"};
    local units = [];
    foreach (script, type in types) units.push(::Tales.unit(type, "enemies/" + script));
    local got = t.state.got <- {};
    yield t.battle({entities = units, player = ::Tales.scripted([
        function (t) {
            local se = ::StandoutEnemies;
            foreach (e in ::Tales.hostiles()) {
                local applied = [], quirk = testQuirk(applied);
                local name = e.ClassName, row = t.state.got[name] <- {};
                e.m.ResurrectionValue <- 10.0;
                se.applyQuirk(e, quirk);
                se.quirkName(e, quirk);
                local tile = e.getTile();
                e.kill();
                local corpse = tile.Properties.get("Corpse");
                row.corpse <- [corpse.se_Quirk == quirk, corpse.Value];
                corpse.Faction = e.getFaction();
                local risen = ::Tactical.Entities.onResurrect(corpse, true);
                row.applied <- applied;
                row.risen <- [risen.ClassName, risen.m.se_Quirk == quirk];
                row.named <- risen.getName().find("Tested") != null;
            }
        },
        function () { ::Tales.killAll(); }
    ])});
    foreach (script, _ in types) {
        local human = script == "bandit_raider", risen = human ? "zombie_player" : script;
        t.eq(got[script], {
            // the quirk makes both the bearer's and his corpse's value higher, a human has just 8
            corpse = [true, human ? 16.0 : 40.0], applied = [script, risen], risen = [risen, true],
            named = true
        }, script);
    }
});

local function goblins() {
    return ::Tales.hostiles().filter(@(_, e) e.ClassName.find("goblin") == 0);
}

// Kills _e for good or for a mount or a rider to be left, by where the last hit was
local function killBy(_e, _part) {
    _e.m.LastBodyPartHit = ::Const.BodyPart[_part];
    _e.kill();
}

foreach (c in [
    {name = "a goblin who lost his wolf", part = "Body", left = "goblin_fighter"}
    {name = "a wolf who lost its rider", part = "Head", left = "wolf"}
]) {
    local heir = c;
    test(heir.name + " keeps the quirk, once", function (t) {
        local got = t.state.got <- {};
        local units = ::Tales.thugs(1); // or the battle ends with the wolf
        units.push(::Tales.unit("GoblinWolfrider", "enemies/goblin_wolfrider"));
        yield t.battle({entities = units,
            player = ::Tales.scripted([
                function (t) {
                    local applied = t.state.got.applied <- [];
                    ::StandoutEnemies.applyQuirk(goblins()[0], testQuirk(applied));
                    killBy(goblins()[0], heir.part);
                },
                // the engine calls onAfterDeath, which leaves one of them, on its next tick
                function (t) {
                    local left = ::Tales.hostiles().filter(@(_, e) e.ClassName == heir.left);
                    if (left.len() == 0) return false;
                    t.state.got.left <- left.map(@(e)
                        ["se_Quirk" in e.m, e.getName().find("Tested") == 0]);
                },
                function () { ::Tales.killAll(); }
            ])});
        t.eq(got, {left = [[true, true]], applied = ["goblin_wolfrider", heir.left]},
            "who's left and who got the quirk");
    });
}

// The numbers Agile changes, and what may come twice with them
local function stats(_e) {
    local b = _e.getBaseProperties(), out = {XP = _e.m.XP, HitpointsMax = _e.getHitpointsMax()};
    foreach (k in ["ActionPoints", "Initiative", "Stamina", "FatigueRecoveryRate", "MeleeSkill",
            "MeleeDefense", "HitpointsMult", "DamageTotalMult", "BraveryMult"]) out[k] <- b[k];
    out.adrenalin <- _e.getSkills().m.Skills.filter(@(_, s) s.getID() == "perk.adrenaline").len();
    return out;
}

local function countAgile(_e) {
    local n = 0, name = _e.getName(), at = -1;
    local agile = ::Tales.tr({en = "Agile", ru = "Проворный"});
    while ((at = name.find(agile, at + 1)) != null) n++;
    return n;
}

local function raise(_e) {
    local tile = _e.getTile(), faction = _e.getFaction();
    _e.kill();
    local corpse = tile.Properties.get("Corpse");
    corpse.Faction = faction;
    return ::Tactical.Entities.onResurrect(corpse, true);
}

// Agile rolls nothing, so an heir of an Agile one is to be an heir of a plain one made Agile once
local function compareHeirs(_plain, _agile) {
    local clean = !("se_Quirk" in _plain.m), before = stats(_plain);
    ::StandoutEnemies.applyQuirk(_plain, ::StandoutEnemies.Quirk.Fast);
    local once = stats(_plain), got = stats(_agile), differ = [];
    foreach (k, v in once) if (got[k] != v) differ.push([k, v, got[k]]);
    return {clean = clean, differ = differ, ap = got.ActionPoints - before.ActionPoints,
        agile = countAgile(_agile)};
}
local same = {clean = true, differ = [], ap = 3, agile = 1};

test("Agile risen, also twice, are as strong as made Agile once", function (t) {
    local types = {zombie = "Zombie", zombie_knight = "ZombieKnight",
        skeleton_medium = "SkeletonMedium", bandit_raider = "BanditRaider"};
    local units = [];
    foreach (script, type in types)
        for (local i = 0; i < 2; i++) units.push(::Tales.unit(type, "enemies/" + script));
    local got = t.state.got <- {};
    yield t.battle({entities = units, player = ::Tales.scripted([
        function (t) {
            local se = ::StandoutEnemies, pairs = {player = t.roster().slice(0, 2)};
            // or he may be just knocked out
            foreach (bro in pairs.player) bro.getBaseProperties().SurviveWithInjuryChanceMult = 0;
            foreach (e in ::Tales.hostiles()) {
                if (!(e.ClassName in pairs)) pairs[e.ClassName] <- [];
                pairs[e.ClassName].push(e);
            }
            foreach (name, p in pairs) {
                se.applyQuirk(p[1], se.Quirk.Fast);
                se.quirkName(p[1], se.Quirk.Fast);
                local once = p.map(raise), twice = once.map(raise);
                t.state.got[name] <- [twice[1].ClassName, compareHeirs(twice[0], twice[1])];
            }
        },
        function () { ::Tales.killAll(); }
    ])});
    t.eq(got, {zombie = ["zombie", same], zombie_knight = ["zombie_knight", same],
        skeleton_medium = ["skeleton_medium", same], bandit_raider = ["zombie_player", same],
        player = ["zombie_player", same]}, "an heir of an Agile one vs one made Agile once");
});

test("Agile left of wolfriders are as strong as made Agile once", function (t) {
    local got = t.state.got <- {}, units = ::Tales.thugs(1);
    for (local i = 0; i < 4; i++)
        units.push(::Tales.unit("GoblinWolfrider", "enemies/goblin_wolfrider"));
    yield t.battle({entities = units, player = ::Tales.scripted([
        function (t) {
            foreach (i, e in goblins()) {
                if (i % 2) ::StandoutEnemies.applyQuirk(e, ::StandoutEnemies.Quirk.Fast);
                killBy(e, i < 2 ? "Body" : "Head");
            }
        },
        function (t) {
            local all = ::Tales.hostiles();
            foreach (name in ["goblin_fighter", "wolf"]) {
                local left = all.filter(@(_, e) e.ClassName == name);
                if (left.len() < 2) return false;
                local quirked = left.filter(@(_, e) "se_Quirk" in e.m);
                local plain = left.filter(@(_, e) !("se_Quirk" in e.m));
                t.state.got[name] <- quirked.len() == 1 ? compareHeirs(plain[0], quirked[0])
                    : quirked.len() + " of 2 have a quirk";
            }
        },
        function () { ::Tales.killAll(); }
    ])});
    t.eq(got, {goblin_fighter = same, wolf = same},
        "an heir of an Agile one vs one made Agile once");
});

// BUGS.md KB9: a zombie bites only with an empty hand
test("SE-KB9: a Quickshot gets a bow, but not when he rises", function (t) {
    local got = t.state.got <- {}, units = [];
    for (local i = 0; i < 2; i++)
        units.push(::Tales.unit("BanditMarksman", "enemies/bandit_marksman"));
    yield t.battle({entities = units, player = ::Tales.scripted([
        function (t) {
            local weapon = function (e) {
                local item = e.getItems().getItemAtSlot(::Const.ItemSlot.Mainhand);
                return item && item.getID();
            }
            foreach (i, e in ::Tales.hostiles()) {
                local items = e.getItems(), row = t.state.got[i ? "crossbow" : "unarmed"] <- {};
                items.clear();
                if (i) items.equip(::new("scripts/items/weapons/crossbow"));
                ::StandoutEnemies.applyQuirk(e, ::StandoutEnemies.Quirk.Quickshot);
                row.alive <- weapon(e);
                local risen = raise(e);
                row.risen <- weapon(risen);
                row.bites <- risen.getSkills().getSkillByID("actives.zombie_bite").isUsable();
            }
        },
        function () { ::Tales.killAll(); }
    ])});
    local shot = {alive = "weapon.hunting_bow", risen = null, bites = true};
    t.eq(got, {unarmed = shot, crossbow = shot}, "weapons alive and risen");
});
