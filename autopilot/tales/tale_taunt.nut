// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_autopilot_new@dev mod_ap_probe stdlib@dev
// include: lib/helpers.nut

// Taunt on AI: toughened Wendel, who doesn't walk unless _walks, against one sturdy and steady foe placed by
// _place(wendel, torkel, foe) on Wendel's first turn, the turns before it passed; the foe dies after round 2. A _rooted
// foe gets roots once on his tile.

local Taunt = "actives.taunt";

local function tauntBattle(_t, _place, _foe = null, _rooted = false, _walks = false, _foes = 1) {
    ::APT.probeReset();
    local wendel = ::Tales.byName("Wendel");
    if (!_walks) ::APT.noWalk(wendel);
    local p = ::APT.pilot({before = function (_e, t) {
        if (_e.getID() != wendel.getID()) return "pass";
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
    local foes = _foe == null ? ::Tales.thugs(_foes) : [_foe];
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
// Whom the foe, the one not on autopilot, aimed his skills at in _round
local function foeTargets(_round) {
    local ret = [];
    foreach (u in ::APProbe.uses)
        if (u.round == _round && !u.auto && u.target != null && u.target != u.who && ret.find(u.target) == null)
            ret.push(u.target);
    return ret;
}
local function outOfRange(wendel, torkel) {
    local w = wendel.getTile();
    return emptyAround(torkel, 1, @(x) x.getDistanceTo(w) == 2 || x.getDistanceTo(w) == 3);
}
local function taunts(_who, _round) {
    return uses(_who, _round).filter(@(_, w) w == Taunt).len();
}

test("taunt: not for a foe on a weaker ally, out of range, he'd strike the ally anyway", function (t) {
    yield tauntBattle(t, function (wendel, torkel, foe) {
        ::Tales.equip(foe, "scripts/items/weapons/hand_axe");  // a thug's own may hit 2 tiles off
        local w = wendel.getTile();
        return emptyAround(torkel, 1, @(x) x.getDistanceTo(w) == 2 || x.getDistanceTo(w) == 3);
    });
    t.probe("round 1 skills", uses("Wendel", 1));
    t.eq(taunts("Wendel", 1), 0, "round 1 taunts");
});

test("taunt: a foe on him and a weaker ally, in range", function (t) {
    yield tauntBattle(t, function (wendel, torkel, foe) {
        ::Tales.equip(foe, "scripts/items/weapons/hand_axe");  // a stick threatens nobody enough
        foreach (slot in [::Const.ItemSlot.Body, ::Const.ItemSlot.Head]) {
            local it = torkel.getItems().getItemAtSlot(slot);
            if (it != null) torkel.getItems().unequip(it);
        }
        torkel.setHitpoints(torkel.getHitpointsMax() / 2);
        local tile = emptyAround(wendel, 1, @(x) true);
        ::Tactical.getNavigator().teleport(torkel, emptyAround({getTile = @() tile}, 1, @(x) true), null, null, false, 0.0);
        return tile;
    });
    local sc = ::APT.autoBehaviors("Wendel")[0].scores;
    t.probe("first pick", sc);
    t.eq(sc.autopilot_taunt > sc.ai_attack_default, true, "taunt above the attack");
});

// The foe next to Wendel, Torkel next to the foe; _torkel(torkel) readies Torkel. Wendel's first scores.
local function inRange(_t, _torkel) {
    return tauntBattle(_t, function (wendel, torkel, _) {
        _torkel(torkel);
        local tile = emptyAround(wendel, 1, @(x) true);
        ::Tactical.getNavigator().teleport(torkel, emptyAround({getTile = @() tile}, 1, @(x) true), null, null, false, 0.0);
        return tile;
    });
}
local function firstScores(_who) {
    return ::APT.autoBehaviors(_who)[0].scores;
}

test("taunt: an ally in plate with few HP is safe, below the attack", function (t) {
    yield inRange(t, function (torkel) {
        ::Tales.equip(torkel, "scripts/items/armor/coat_of_plates");
        ::Tales.equip(torkel, "scripts/items/helmets/full_helm");
        torkel.setHitpoints(40);
    });
    local sc = firstScores("Wendel");
    t.probe("first pick", sc);
    t.eq(sc.autopilot_taunt < sc.ai_attack_default, true, "taunt below the attack");
});

// What the taunt behavior sees, taken during the placement
local Seen = {};

test("taunt: a foe's threat counts only attacks fit for the ally, not Split Shield on a bro without a shield", function (t) {
    yield tauntBattle(t, function (wendel, torkel, foe) {
        ::Tales.equip(foe, "scripts/items/weapons/hand_axe");
        local chop = foe.getSkills().getSkillByID("actives.chop"), d = chop.getExpectedDamage(torkel);
        local left = torkel.getHitpoints() + torkel.getArmor(::Const.BodyPart.Head) + torkel.getArmor(::Const.BodyPart.Body);
        Seen.chop <- chop.getHitchance(torkel) / 100.0 * ::Math.minf(1.0, d.TotalDamage / left);
        Seen.threat <- ::new("scripts/ai/autopilot_taunt").threat(foe, torkel);
        return emptyAround(torkel, 1, @(x) true);
    });
    t.eq(Seen.threat, Seen.chop, "threat");
});

// A foe with an axe, as frail as he comes, next to Wendel and Torkel; _torkel(torkel) readies Torkel
local function fair(_t, _torkel) {
    ::Math.seedRandom(1);
    return inRange(_t, function (torkel) {
        local foe = ::Tales.hostiles()[0];
        ::Tales.equip(foe, "scripts/items/weapons/hand_axe");
        foe.getBaseProperties().Hitpoints -= 300;
        foe.getSkills().update();
        foe.setHitpoints(foe.getHitpointsMax());
        _torkel(torkel);
    });
}
local function inMail(_torkel) {
    ::Tales.equip(_torkel, "scripts/items/armor/mail_shirt");
    ::Tales.equip(_torkel, "scripts/items/helmets/kettle_hat");
}
local function bareDying(_torkel) {
    local items = _torkel.getItems();
    foreach (slot in [::Const.ItemSlot.Body, ::Const.ItemSlot.Head]) {
        local it = items.getItemAtSlot(slot);
        if (it != null) items.unequip(it);
    }
    _torkel.setHitpoints(10);
}
local function tauntOf(_sc) {
    return _sc.rawin("autopilot_taunt") ? _sc.autopilot_taunt : 0;
}

test("taunt: not for a whole ally in mail at the start", function (t) {
    yield fair(t, inMail);
    local sc = firstScores("Wendel");
    t.probe("first pick", sc);
    t.eq(tauntOf(sc) < sc.ai_attack_default * 0.25, true, "taunt out of the picks");
});

test("taunt: a whole ally in light armor weighs well below the attack", function (t) {
    yield fair(t, function (torkel) {
        ::Tales.equip(torkel, "scripts/items/armor/padded_surcoat");
        ::Tales.equip(torkel, "scripts/items/helmets/hood");
    });
    local sc = firstScores("Wendel");
    t.probe("first pick", sc);
    t.eq(tauntOf(sc) < sc.ai_attack_default * 0.5, true, "taunt below half the attack");
});

test("taunt: above the attack for a bare ally a blow from death", function (t) {
    yield fair(t, bareDying);
    local sc = firstScores("Wendel");
    t.probe("first pick", sc);
    t.eq(tauntOf(sc) > sc.ai_attack_default, true, "taunt above the attack");
});

test("taunt: an ally a blow from death weighs more than a whole one", function (t) {
    yield inRange(t, @(_) null);
    local whole = firstScores("Wendel").autopilot_taunt;
    yield inRange(t, @(torkel) torkel.setHitpoints(5));
    local dying = firstScores("Wendel").autopilot_taunt;
    t.probe("whole, dying", [whole, dying]);
    t.eq(dying > whole, true, "dying above whole");
});

test("taunt: not when a blow would likely finish the foe", function (t) {
    yield tauntBattle(t, function (wendel, torkel, foe) {
        foe.setHitpoints(1);
        local tile = emptyAround(wendel, 1, @(x) true);
        ::Tactical.getNavigator().teleport(torkel, emptyAround({getTile = @() tile}, 1, @(x) true), null, null, false, 0.0);
        return tile;
    });
    local sc = firstScores("Wendel");
    t.probe("first pick", sc);
    t.eq(sc.rawin("autopilot_taunt") ? sc.autopilot_taunt : 0, 0, "taunt score");
});

test("taunt: a foe he already taunted makes another one weigh less", function (t) {
    yield tauntBattle(t, function (wendel, torkel, foe) {
        ::Tales.equip(foe, "scripts/items/weapons/hand_axe");
        bareDying(torkel);
        local tile = emptyAround(wendel, 1, @(x) true);
        ::Tactical.getNavigator().teleport(torkel, emptyAround({getTile = @() tile}, 1, @(x) true), null, null, false, 0.0);
        ::Tactical.getNavigator().teleport(foe, tile, null, null, false, 0.0);
        local other = ::Tales.hostiles()[1];
        ::Tales.equip(other, "scripts/items/weapons/hand_axe");
        local spot = emptyAround(wendel, 1, @(x) x.ID != tile.ID && x.getDistanceTo(torkel.getTile()) > 1);
        ::Tactical.getNavigator().teleport(other, spot, null, null, false, 0.0);
        other.getSkills().add(::new("scripts/skills/effects/taunted_effect"));
        local b = ::new("scripts/ai/autopilot_taunt");
        other.getAIAgent().setForcedOpponent(torkel);
        Seen.free <- b.threatScore(wendel, foe);
        other.getAIAgent().setForcedOpponent(wendel);
        Seen.taunted <- b.threatScore(wendel, foe);
        return tile;
    }, null, false, false, 2);
    t.probe("free, taunted", [Seen.free, Seen.taunted]);
    t.eq(Seen.free > 0, true, "a score to lower");
    t.eq(Seen.taunted < Seen.free, true, "with one on him below without");
});

// Walking after a taunt leaves the ally it was for: a bro who'd walk taunts after he's done walking
test("taunt: not while he'd still walk", function (t) {
    yield tauntBattle(t, @(wendel, torkel, _) outOfRange(wendel, torkel), null, false, true);
    local both = ::APT.autoBehaviors("Wendel").filter(@(_, b) b.round == 1
        && ::std.Table.get(b.scores, "autopilot_taunt", 0) > 0 && ::std.Table.get(b.scores, "ai_engage_melee", 0) > 0);
    t.probe("round 1", ::APT.autoBehaviors("Wendel").filter(@(_, b) b.round == 1));
    t.eq(both.len(), 0, "picks with both taunt and walk");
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

test("taunt: without enemy AI fixes a shooter ignores it, as in vanilla",
     {needs = ["map"]}, function (t) {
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

test("taunt: not for a foe held by three weaker allies, out of range", function (t) {
    ::Tales.hire("farmhand_background", null, "Hans");
    yield tauntBattle(t, function (wendel, torkel, foe) {
        foe.getBaseProperties().DamageTotalMult = 0.0; // none of the three falls before Wendel's turn
        local tile = outOfRange(wendel, torkel), at = {getTile = @() tile}, held = 1;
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

test("taunt: not for a rooted foe on a weaker ally, out of range", function (t) {
    yield tauntBattle(t, @(wendel, torkel, _) outOfRange(wendel, torkel), null, true);
    t.probe("round 1 skills", uses("Wendel", 1));
    t.eq(taunts("Wendel", 1), 0, "round 1 taunts");
});

test("taunt: a shooter held by a weaker ally, who'd come with a melee weapon", function (t) {
    yield tauntBattle(t, @(wendel, torkel, _) outOfRange(wendel, torkel),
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
