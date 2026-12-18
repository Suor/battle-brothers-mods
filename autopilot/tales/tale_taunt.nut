// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_autopilot_new@dev mod_ap_probe stdlib@dev
// include: lib/helpers.nut

// Taunt on AI: toughened Wendel, who doesn't walk, against one sturdy and steady foe placed by
// _place(wendel, torkel, foe); the foe dies after round 2. A _rooted foe gets roots once on his tile.

local Taunt = "actives.taunt";

local function tauntBattle(_t, _place, _foe = null, _rooted = false) {
    ::APT.probeReset();
    local wendel = ::Tales.byName("Wendel");
    ::APT.noWalk(wendel);
    local p = ::APT.pilot({before = function (_e, t) {
        ::Tales.toughen([wendel], true);
        wendel.getSkills().add(::new("scripts/skills/actives/taunt"));
        local foe = ::Tales.hostiles()[0];
        foe.getBaseProperties().Hitpoints += 300;
        foe.getBaseProperties().Bravery += 300;
        foe.getSkills().update();
        foe.setHitpoints(foe.getHitpointsMax());
        local tile = _place(wendel, ::Tales.byName("Torkel"), foe);
        t.ok(tile != null, "a tile for the foe");
        ::Tactical.getNavigator().teleport(foe, tile, null, null, false, 0.0);
        t.eq(foe.getTile().ID, tile.ID, "the foe on his tile");
        foreach (a in ::Tactical.Entities.getAllInstancesAsArray()) a.updateVisibilityForFaction();
        t.eq(foe.getTile().IsVisibleForPlayer, true, "the foe seen");
        if (_rooted) foe.getSkills().add(::new("scripts/skills/effects/rooted_effect"));
    }, each = function (_st, t) {
        if (::Time.getRound() > 2) ::Tales.killAll();
    }});
    local foes = _foe == null ? ::Tales.thugs(1) : [_foe];
    return _t.battle({entities = foes, player = p.fn, maxFrames = 30000});
}
local function emptyAround(_center, _dist, _pred) {
    local tiles = [];
    ::Tactical.queryTilesInRange(_center.getTile(), 1, _dist, false, [], @(_t, _tag) _tag.push(_t), tiles);
    foreach (t in tiles) if (t.IsEmpty && _pred(t)) return t;
    return null;
}
local function uses(_who, _round) {
    return ::APT.autoUses(_who).filter(@(_, u) u.round == _round && u.what != "actives.recover").map(@(u) u.what);
}
// Whom the foe aimed his skills at in _round
local function foeTargets(_round) {
    local bros = ::World.getPlayerRoster().getAll().map(@(b) b.getName());
    local ret = [];
    foreach (u in ::APProbe.uses)
        if (u.round == _round && bros.find(u.who) == null && bros.find(u.target) != null && ret.find(u.target) == null)
            ret.push(u.target);
    return ret;
}
local function taunts(_who, _round) {
    return uses(_who, _round).filter(@(_, w) w == Taunt).len();
}

test("taunt: a foe on a weaker ally, out of reach", function (t) {
    yield tauntBattle(t, function (wendel, torkel, _) {
        local w = wendel.getTile();
        return emptyAround(torkel, 1, @(x) x.getDistanceTo(w) == 2 || x.getDistanceTo(w) == 3);
    });
    t.eq(uses("Wendel", 1), [Taunt], "round 1 skills");
});

test("taunt: a foe on him and a weaker ally, in reach", function (t) {
    yield tauntBattle(t, function (wendel, torkel, _) {
        local tile = emptyAround(wendel, 1, @(x) true);
        ::Tactical.getNavigator().teleport(torkel, emptyAround({getTile = @() tile}, 1, @(x) true), null, null, false, 0.0);
        return tile;
    });
    local sc = ::APT.autoBehaviors("Wendel")[0].scores;
    t.probe("first pick", sc);
    t.eq(sc.autopilot_taunt > sc.ai_attack_default, true, "taunt above the attack");
});

test("taunt: a foe on him and several weaker allies weighs below his attack", function (t) {
    yield tauntBattle(t, function (wendel, _, __) {
        local tile = emptyAround(wendel, 1, @(x) true), at = {getTile = @() tile};
        foreach (b in ::APT.company())
            if (b.getID() != wendel.getID())
                ::Tactical.getNavigator().teleport(b, emptyAround(at, 1, @(x) true), null, null, false, 0.0);
        return tile;
    });
    local sc = ::APT.autoBehaviors("Wendel")[0].scores;
    t.probe("first pick", sc);
    t.eq(sc.autopilot_taunt < sc.ai_attack_default, true, "taunt below the attack");
});

// A rooted marksman 2-3 tiles from Wendel, none of us next to him, shooting at Torkel; Bertel doesn't walk up
local function shooterBattle(_t) {
    ::APT.noWalk(::Tales.byName("Bertel"));
    return tauntBattle(_t, function (wendel, torkel, foe) {
        local w = wendel.getTile(), k = torkel.getTile();
        local bros = ::APT.company();
        return emptyAround(wendel, 3, @(x) x.getDistanceTo(w) >= 2 && x.getDistanceTo(k) <= 6
            && bros.filter(@(_, b) b.getTile().getDistanceTo(x) <= 1).len() == 0);
    }, ::Tales.unit("BanditMarksman", "enemies/bandit_marksman", 0), true);
}

test("taunt: a ranged foe shooting at a weaker ally", function (t) {
    yield shooterBattle(t);
    t.probe("round 1 skills", uses("Wendel", 1));
    t.eq(taunts("Wendel", 1), 1, "round 1 taunts");
    t.eq(foeTargets(2), ["Wendel"], "round 2 foe's targets");
});

test("taunt: without enemy AI fixes a shooter ignores it, as in vanilla", function (t) {
    ::APT.setting("enemyFixes", false);
    yield shooterBattle(t);
    ::APT.setting("enemyFixes", true);
    t.eq(taunts("Wendel", 1), 1, "round 1 taunts");
    t.eq(foeTargets(2), ["Bertel"], "round 2 foe's targets");
});

test("taunt: not for a foe on nobody but him", function (t) {
    yield tauntBattle(t, function (wendel, torkel, _) {
        local others = ::APT.company().filter(@(_, b) b.getID() != wendel.getID());
        local far = @(d) @(x) others.filter(@(_, b) b.getTile().getDistanceTo(x) < d).len() == 0;
        local spot = emptyAround(wendel, 10, far(7));
        ::Tactical.getNavigator().teleport(wendel, spot, null, null, false, 0.0);
        return emptyAround(wendel, 1, far(6));
    });
    t.probe("round 1 skills", uses("Wendel", 1));
    t.eq(taunts("Wendel", 1), 0, "round 1 taunts");
});

local function outOfReach(wendel, torkel) {
    local w = wendel.getTile();
    return emptyAround(torkel, 1, @(x) x.getDistanceTo(w) == 2 || x.getDistanceTo(w) == 3);
}

test("taunt: not for a foe held by three weaker allies, out of reach", function (t) {
    ::Tales.hire("farmhand_background", null, "Hans");
    yield tauntBattle(t, function (wendel, torkel, foe) {
        foe.getBaseProperties().DamageTotalMult = 0.0; // none of the three falls before Wendel's turn
        local tile = outOfReach(wendel, torkel), at = {getTile = @() tile}, held = 1;
        foreach (b in ::APT.company()) {
            if (held == 3) break;
            if (b.getID() == wendel.getID() || b.getID() == torkel.getID()) continue;
            local spot = emptyAround(at, 1, @(x) x.getDistanceTo(wendel.getTile()) > 1);
            if (spot == null) break;
            ::Tactical.getNavigator().teleport(b, spot, null, null, false, 0.0);
            held++;
        }
        return held == 3 ? tile : null;
    });
    t.probe("round 1 skills", uses("Wendel", 1));
    t.eq(taunts("Wendel", 1), 0, "round 1 taunts");
});

test("taunt: not for a rooted foe on a weaker ally, out of reach", function (t) {
    yield tauntBattle(t, @(wendel, torkel, _) outOfReach(wendel, torkel), null, true);
    t.probe("round 1 skills", uses("Wendel", 1));
    t.eq(taunts("Wendel", 1), 0, "round 1 taunts");
});

test("taunt: a shooter held by a weaker ally, who'd come with a melee weapon", function (t) {
    yield tauntBattle(t, @(wendel, torkel, _) outOfReach(wendel, torkel),
        ::Tales.unit("BanditMarksman", "enemies/bandit_marksman", 0));
    t.probe("round 1 skills", uses("Wendel", 1));
    t.eq(taunts("Wendel", 1), 1, "round 1 taunts");
});

test("taunt: a rooted foe with a pike on a weaker ally, him at the pike's range", function (t) {
    yield tauntBattle(t, function (wendel, torkel, foe) {
        ::Tales.equip(foe, "scripts/items/weapons/pike");
        local w = wendel.getTile();
        return emptyAround(torkel, 1, @(x) x.getDistanceTo(w) == 2);
    }, null, true);
    t.probe("round 1 skills", uses("Wendel", 1));
    t.eq(taunts("Wendel", 1), 1, "round 1 taunts");
    t.eq(foeTargets(2), ["Wendel"], "round 2 foe's targets");
});
