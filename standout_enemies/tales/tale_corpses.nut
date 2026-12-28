// mode: campaign seed=bbtest-battle fresh=1
// matrix: vanilla, reforged
// mods: mod_standout_enemies@dev mod_msu stdlib@dev
//       reforged: mod_reforged

// A quirk outlives its bearer once: goes to the corpse and to who rises from it, from a wolfrider
// to the goblin who lost the wolf. The classes differ in depth: a zombie and a skeleton are actors,
// a yeoman and a knight are zombies, a wolfrider is a goblin.

// A quirk noting in _log whom it was applied to
local function testQuirk(_log) {
    return {pp = "Test", XPMult = 2.0, Prefix = "Tested", apply = @(e) _log.push(e.ClassName)};
}

test("a risen dead has the quirk of his corpse, once", function (t) {
    local types = {zombie = "Zombie", zombie_yeoman = "ZombieYeoman", zombie_knight = "ZombieKnight",
        skeleton_medium = "SkeletonMedium"};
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
                row.named <- risen.getName().find("Tested") == 0;
            }
        },
        function () { ::Tales.killAll(); }
    ])});
    foreach (script, _ in types) {
        t.eq(got[script], {
            // the quirk makes both the bearer's and his corpse's value higher
            corpse = [true, 40.0], applied = [script, script], risen = [script, true], named = true
        }, script);
    }
});

local function goblins() {
    return ::Tales.hostiles().filter(@(_, e) e.ClassName.find("goblin") == 0);
}

test("a goblin who lost his wolf keeps the quirk, once", function (t) {
    local got = t.state.got <- {};
    local units = ::Tales.thugs(1); // or the battle ends with the wolf
    units.push(::Tales.unit("GoblinWolfrider", "enemies/goblin_wolfrider"));
    yield t.battle({entities = units,
        player = ::Tales.scripted([
            function (t) {
                local e = goblins()[0], applied = t.state.got.applied <- [];
                ::StandoutEnemies.applyQuirk(e, testQuirk(applied));
                e.m.LastBodyPartHit = ::Const.BodyPart.Body;
                e.kill();
            },
            // the engine calls onAfterDeath, which leaves the goblin, on its next tick
            function (t) {
                local left = goblins();
                if (left.len() == 0) return false;
                t.state.got.left <- left.map(@(g) [g.ClassName, "se_Quirk" in g.m]);
            },
            function () { ::Tales.killAll(); }
        ])});
    t.eq(got, {left = [["goblin_fighter", true]], applied = ["goblin_wolfrider", "goblin_fighter"]},
        "who's left and who got the quirk");
});
