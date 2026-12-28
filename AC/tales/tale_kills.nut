// mode: campaign seed=bbtest-battle fresh=1
// matrix: vanilla, reforged
// mods: mod_AC@dev mod_msu stdlib@dev
//       reforged: mod_reforged
// include: lib/helpers.nut

// What AC does as actors appear and die. The classes differ in depth and in which of the methods
// we hook they have themselves.

test("bros know how to tame, once, others don't", function (t) {
    local got = t.state.got <- {};
    yield t.battle({entities = ::Tales.thugs(1), player = ::Tales.scripted([function (t) {
        local tames = @(e) e.getSkills().getAllSkillsByID("actives.companions_tame").len();
        t.state.got.bros <- t.roster().map(tames);
        t.state.got.thugs <- ::Tales.hostiles().map(tames);
    }, @() ::Tales.killAll()])});
    t.eq(got, {bros = t.roster().map(@(_) 1), thugs = [0]});
});

test("a bro's kill gives experience to his companion and to others'", function (t) {
    ::Tales.toughen();
    local collars = t.state.collars <- [];
    foreach (bro in t.roster().slice(0, 2))
        collars.push(::Tales.equip(bro, ::ACT.collar(::Const.Companions.TypeList.Wardog)));
    local got = t.state.got <- {};
    yield t.battle({entities = ::Tales.thugs(2), player = ::Tales.scripted([function (t) {
        local victim = ::Tales.hostiles()[0], xp = victim.getXPValue(), killer = t.roster()[0];
        local bros = ::Tactical.Entities.getInstancesOfFaction(::Const.Faction.Player).len();
        local before = t.state.collars.map(@(c) c.getXP());
        victim.kill(killer, ::Tales.attack(killer));
        local share = xp * (1.0 - ::Const.XP.XPForKillerPct);
        share = ::Math.max(1, ::Math.floor(share / bros));
        t.state.got.gained <- [t.state.collars[0].getXP() - before[0],
            t.state.collars[1].getXP() - before[1]];
        local taken = @(xp) ::Math.floor(xp * 0.67 * ::Const.Combat.GlobalXPMult);
        t.state.got.expected <- [taken(share) + taken(::Math.floor(xp * ::Const.XP.XPForKillerPct)),
            taken(share)];
    }, @() ::Tales.killAll()])});
    t.eq(got.gained, got.expected);
});

// Our dead of _script kills a thug: XP the first bro gained of it, and what a plain addXP() gives
local function deadKill(t, _script, _used) {
    local bro = t.roster()[0], enemy = ::Tales.hostiles()[0].getFaction();
    local dead = ::Tales.spawn("scripts/entity/tactical/enemies/" + _script,
        ::Tales.freeTile(_used), ::Const.Faction.PlayerAnimals);
    local victim = ::Tales.spawn("scripts/entity/tactical/enemies/bandit_thug",
        ::Tales.freeTile(_used), enemy);
    local was = bro.m.XP, xp = victim.getXPValue();
    victim.kill(dead, ::Tales.attack(dead));
    local gained = bro.m.XP - was;
    bro.addXP(::Math.max(1, ::Math.floor(xp / t.roster().len())));
    // Reforged shares it itself, by the damage done, none here
    return [gained, ::Tales.hasMod("mod_reforged") ? 0 : bro.m.XP - was - gained];
}

test("our risen dead share the experience of their kills", function (t) {
    local got = t.state.got <- {};
    yield t.battle({entities = ::Tales.thugs(1), player = ::Tales.scripted([function (t) {
        local used = {};
        foreach (script in ["zombie", "zombie_yeoman", "zombie_knight", "skeleton_light",
                "skeleton_heavy"])
            t.state.got[script] <- deadKill(t, script, used);
    }, @() ::Tales.killAll()])});
    foreach (script, row in got) t.eq(row[0], row[1], script);
});

// How many times the drop is rolled and what it leaves for a _script killed by _killer
local function dropsOf(_script, _killer, _used, _faction) {
    local tile = ::Tales.freeTile(_used), rolls = 0, rand = ::Math.rand;
    local e = ::Tales.spawn("scripts/entity/tactical/enemies/" + _script, tile, _faction);
    ::Math.rand = function (...) {
        if (vargv.len() == 2 && vargv[1] == 1000) {
            rolls++;
            return 1;
        }
        return vargv.len() == 2 ? rand(vargv[0], vargv[1]) : rand();
    }
    e.kill(_killer, ::Tales.attack(_killer));
    ::Math.rand = rand;
    local left = tile.Items.filter(@(_, i) "setType" in i).map(@(i) i.getType());
    return [rolls, left.len() == 0 ? null : left[0]];
}

test("a necromancer drops a tome, a webknecht's eggs a webknecht", function (t) {
    local got = t.state.got <- {};
    yield t.battle({entities = ::Tales.thugs(1), player = ::Tales.scripted([function (t) {
        local used = {}, enemy = ::Tales.hostiles()[0].getFaction();
        foreach (script in ["necromancer", "spider_eggs", "bandit_thug"])
            t.state.got[script] <- dropsOf(script, t.roster()[0], used, enemy);
    }, @() ::Tales.killAll()])});
    local T = ::Const.Companions.TypeList;
    t.eq(got, {necromancer = [1, T.TomeReanimation], spider_eggs = [1, T.Spider],
        bandit_thug = [0, null]}, "[rolls, dropped]");
});

local Dead = ["zombie", "zombie_bodyguard", "zombie_yeoman", "zombie_knight"];
local function zombies() {
    return ::Tales.hostiles().filter(@(_, e) ::isKindOf(e, "zombie")).len();
}

test("enemy dead raise the men they kill, the zombie's descendants too", function (t) {
    ::Tales.toughen();
    local got = t.state.got <- {claimed = {}, risen = 0};
    yield t.battle({entities = ::Tales.thugs(1), player = ::Tales.scripted([function (t) {
        local used = {}, enemy = ::Tales.hostiles()[0].getFaction();
        foreach (script in Dead) {
            local dead = ::Tales.spawn("scripts/entity/tactical/enemies/" + script,
                ::Tales.freeTile(used), enemy);
            local tile = ::Tales.freeTile(used);
            local victim = ::Tales.spawn("scripts/entity/tactical/enemies/bandit_thug",
                tile, enemy);
            victim.kill(dead, ::Tales.attack(dead));
            local corpse = tile.Properties.get("Corpse");
            // vanilla marks a corpse to rise as no more resurrectable, others would raise it twice
            t.state.got.claimed[script] <- [corpse.Faction == enemy, corpse.IsResurrectable];
        }
        t.state.before <- zombies();
        t.state.round <- ::Time.getRound();
    }], @(t) t.roster()[0], function (t) {
        // they rise in 2-3 rounds
        if (::Time.getRound() < t.state.round + 4) return false;
        t.state.got.risen = zombies() - t.state.before;
        return true;
    })});
    foreach (script in Dead) t.eq(got.claimed[script], [true, false], script);
    t.eq(got.risen, Dead.len(), "risen");
});
