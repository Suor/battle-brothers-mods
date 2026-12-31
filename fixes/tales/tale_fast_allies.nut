// mode: campaign seed=bbtest-battle fresh=1
// matrix: vanilla, reforged, legends
// mods: mod_fixes@dev mod_hooks mod_msu stdlib@dev
//       reforged: mod_reforged
//       legends: mod_legends

// The allies of the player's men are remembered for a frame of a battle: they are the same as
// asked of each faction, through all that changes them, and what is given may be spoilt freely.
// So are all the hostiles, through all that changes who is there.

local function asked(_f) {
    local manager = ::World.FactionManager, own = manager.m.Factions[_f];
    if (own != null) return manager.getAlliedFactions(_f);
    local ret = [1, 2];
    foreach (i, f in manager.m.Factions) if (f != null && f.isAlliedWith(_f)) ret.push(i);
    return ret;
}
local function given(_f) { return ::World.FactionManager.getAlliedFactions(_f); }

test("allies in a battle", function (t) {
    t.state.seen <- null;
    yield t.battle({entities = ::Tales.thugs(1), fight = false, maxFrames = 6000,
            player = function (t) {
        if (t.state.seen != null) return ::Tales.killAll();
        local seen = t.state.seen = [], foe = ::Tales.hostiles()[0].getFaction();
        local f = ::World.FactionManager.getFaction(foe);
        local note = function (_what) {
            seen.push([_what, given(1), asked(1), given(2), asked(2)]);
        }
        note("at first");
        given(1).clear();
        note("a given list spoilt");
        f.addAlly(1);
        note("a new ally");
        f.setIsTemporaryEnemy(true);
        note("a temporary enemy");
        f.setIsTemporaryEnemy(false);
        f.removeAlly(1);
        note("no ally any more");
        f.m.PlayerRelation = 100.0;
        f.updatePlayerRelation();
        note("a friend by relation");
        seen.push(["changed at all", seen[2][1].len() - seen[0][1].len(),
            seen[5][1].len() - seen[4][1].len()]);
    }});
    local changed = t.state.seen.pop();
    t.eq(changed, ["changed at all", 1, 1]);
    foreach (s in t.state.seen) t.eq([s[1], s[3]], [s[2], s[4]], s[0]);
});

test("each man gets what his faction does", function (t) {
    t.state.wrong <- null;
    yield t.battle({entities = ::Tales.thugs(2), fight = false, maxFrames = 6000,
            player = function (t) {
        if (t.state.wrong != null) return ::Tales.killAll();
        t.state.wrong = ::Tactical.Entities.getAllInstancesAsArray().filter(function (_, a) {
            local all = a.getAlliedFactions(), want = asked(a.getFaction());
            if (all.len() != want.len()) return true;
            foreach (i, f in all) if (f != want[i]) return true;
            return false;
        }).map(@(a) a.getName());
    }});
    t.eq(t.state.wrong, []);
});

local function hostiles() {
    local ret = [];
    foreach (i, all in ::Tactical.Entities.getAllInstances())
        if (!::World.FactionManager.isAlliedWithPlayer(i)) ret.extend(all);
    return ret.map(@(a) a.getID());
}

test("hostiles in a battle", function (t) {
    t.state.seen <- null;
    yield t.battle({entities = ::Tales.thugs(3), fight = false, maxFrames = 6000,
            player = function (t) {
        if (t.state.seen != null) return ::Tales.killAll();
        local seen = t.state.seen = [], all = ::Tactical.Entities;
        local note = function (_what) {
            seen.push([_what, all.getAllHostilesAsArray().map(@(a) a.getID()), hostiles()]);
        }
        local thug = ::Tales.hostiles()[0], own = thug.getFaction();
        local f = ::World.FactionManager.getFaction(own);
        note("at first");
        all.getAllHostilesAsArray().clear();
        note("a given list spoilt");
        all.removeInstance(thug);
        note("one gone");
        all.addInstance(thug);
        note("and back");
        thug.setFaction(::Const.Faction.PlayerAnimals);
        note("one on our side");
        thug.setFaction(own);
        f.addAlly(1);
        note("all are allies");
        f.removeAlly(1);
        note("and hostile again");
    }});
    foreach (s in t.state.seen) t.eq(s[1], s[2], s[0]);
    t.eq(t.state.seen.map(@(s) s[1].len()), [3, 3, 2, 3, 2, 0, 3], "how many");
});

test("hostiles are let go with the battle", function (t) {
    t.state.seen <- null;
    yield t.battle({entities = ::Tales.thugs(1), fight = false, maxFrames = 6000,
            player = function (t) {
        if (t.state.seen != null) return ::Tales.killAll();
        local all = ::new("scripts/entity/tactical/tactical_entity_manager"), man = {};
        local ref = man.weakref();
        all.m.Instances[::Tales.hostiles()[0].getFaction()].push(man);
        man = null;
        local asked = all.getAllHostilesAsArray().len();
        all.clear();
        t.state.seen = [asked, ref.ref()];
    }});
    t.eq(t.state.seen, [1, null], "asked of, held");
});
