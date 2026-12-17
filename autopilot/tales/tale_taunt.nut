// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_autopilot_new@dev mod_ap_probe stdlib@dev
// include: lib/helpers.nut

// Taunt on AI: toughened Wendel, who doesn't walk, against one sturdy foe placed by _place(wendel, torkel, foe);
// the foe dies after round 2.

local Taunt = "actives.taunt";

local function tauntBattle(_t, _place, _foe = null) {
    ::APT.probeReset();
    local wendel = ::Tales.byName("Wendel");
    ::APT.noWalk(wendel);
    local p = ::APT.pilot({before = function (_e, t) {
        ::Tales.toughen([wendel], true);
        wendel.getSkills().add(::new("scripts/skills/actives/taunt"));
        local foe = ::Tales.hostiles()[0];
        foe.getBaseProperties().Hitpoints += 300;
        foe.getSkills().update();
        foe.setHitpoints(foe.getHitpointsMax());
        local tile = _place(wendel, ::Tales.byName("Torkel"), foe);
        t.ok(tile != null, "a tile for the foe");
        ::Tactical.getNavigator().teleport(foe, tile, null, null, false);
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
    t.probe("round 1 skills", uses("Wendel", 1));
    t.eq(taunts("Wendel", 1), 1, "round 1 taunts");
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

test("taunt: a ranged foe shooting at a weaker ally", function (t) {
    yield tauntBattle(t, function (wendel, torkel, foe) {
        foe.getSkills().add(::new("scripts/skills/effects/rooted_effect"));
        local w = wendel.getTile(), k = torkel.getTile();
        local bros = ::APT.company();
        return emptyAround(wendel, 3, @(x) x.getDistanceTo(w) >= 2 && x.getDistanceTo(k) <= 6
            && bros.filter(@(_, b) b.getTile().getDistanceTo(x) <= 1).len() == 0);
    }, ::Tales.unit("BanditMarksman", "enemies/bandit_marksman", 0));
    t.probe("round 1 skills", uses("Wendel", 1));
    t.eq(taunts("Wendel", 1), 1, "round 1 taunts");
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
