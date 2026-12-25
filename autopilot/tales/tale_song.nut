// mode: campaign seed=bbtest-battle fresh=1
// matrix: bard, hardened
// mods: mod_autopilot_new@dev mod_ap_probe stdlib@dev
//       bard: mod_bard@dev
//       hardened: mod_hardened==1.27.2
// include: lib/helpers.nut

// Torkel with a lute, Bertel and Wendel side by side _away tiles off him, a sturdy rooted thug
// _foe tiles off Bertel on their far side. All is over after round _rounds.

local Hardened = ::Tales.factor("hardened");
local Song = Hardened ? "actives.hd_battle_song" : "actives.bard_play";

// A row where all of _spots, [x, y] off its start, are free
local function freeRow(_spots) {
    for (local y = 4; y < 27; y++)
        for (local x = 2; x < 28; x++) {
            local tiles = _spots.filter(@(_, s) x + s[0] < 32)
                .map(@(s) ::Tactical.getTileSquare(x + s[0], y + s[1]));
            local good = tiles.filter(@(_, t) t.IsEmpty
                && t.Type != ::Const.Tactical.TerrainType.Impassable);
            if (good.len() == _spots.len()) return tiles;
        }
    throw "no free row";
}
local function lute(t, _away, _foe, _rounds, _then = null) {
    ::Tales.toughen(null, true);
    ::APT.probeReset();
    local bro = ::Tales.byName("Torkel");
    ::Tales.equip(bro, "scripts/items/weapons/lute");
    ::APT.clearBag(bro);
    t.state.restore <- ::Tales.tolerateRfAI();
    // The two hold their place, whatever they'd like
    foreach (name in ["Bertel", "Wendel"]) ::APT.noWalk(::Tales.byName(name));
    local p = t.state.p <- ::APT.pilot({
        before = [function (_e, t) {
            local nav = ::Tactical.getNavigator(), foe = ::Tales.hostiles()[0];
            local who = [bro, ::Tales.byName("Bertel"), ::Tales.byName("Wendel"), foe];
            local tiles = freeRow([[0, 0], [_away, 0], [_away, 1], [_away + _foe, 0]]);
            foreach (i, a in who) nav.teleport(a, tiles[i], null, null, false);
            t.state.placed <- [who, tiles.map(@(tile) tile.ID)];
            foe.getBaseProperties().Hitpoints += 1000;
            foe.getSkills().update();
            foe.setHitpoints(foe.getHitpointsMax());
            foe.getSkills().add(::new("scripts/skills/effects/rooted_effect"));
            if (_then != null) _then(t);
        }, function (_e, t) {
            // A teleport animates outside code env
            local who = t.state.placed[0], ids = t.state.placed[1];
            return who.filter(@(i, a) a.getTile().ID != ids[i]).len() == 0;
        }],
        each = function (_st, t) {
            if (::Time.getRound() > _rounds) ::Tales.killAll();
        }});
    return t.battle({entities = ::Tales.thugs(1), player = p.fn, maxFrames = 30000});
}
local function songs(t) {
    t.state.restore();
    t.probe("Torkel's picks", ::APT.autoBehaviors("Torkel").map(@(b) [b.round, b.what, b.scores]));
    t.eq(t.state.p.st.stuck, [], "no stuck turn");
    return ::APT.autoUses("Torkel").filter(@(_, u) u.what == Song).map(@(u) u.round);
}

test("plays each round while allies in reach fight", function (t) {
    yield lute(t, 3, 1, 3);
    t.eq(songs(t), [1, 2, 3], "rounds played");
});

test("doesn't play with no foe near", function (t) {
    yield lute(t, 3, 12, 2);
    t.eq(songs(t), [], "rounds played");
});

test("comes to allies fighting out of reach, then plays", function (t) {
    yield lute(t, 12, 1, 6);
    local rounds = songs(t);
    t.ok(rounds.len() > 0 && rounds[0] > 1, "plays, but not at once");
    // Stops short of the fight
    local walks = ::APT.autoBehaviors("Torkel").filter(@(_, b) b.what == "ai_engage_melee");
    t.eq(walks, [], "never charges");
});

test("doesn't play over another's fresh song", function (t) {
    yield lute(t, 3, 1, 1, function (t) {
        foreach (name in ["Bertel", "Wendel"]) {
            local ally = ::Tales.byName(name), effect;
            if (Hardened) {
                effect = ::new("scripts/skills/effects/hd_inspired_by_song_effect");
                effect.init(ally, 40);
            } else effect = ::new("scripts/skills/effects/bard_song_effect");
            ally.getSkills().add(effect);
        }
        // Before the allies' turns wear it down
        ::Tales.byName("Torkel").getBaseProperties().Initiative += 500;
        ::Tales.byName("Torkel").getSkills().update();
    });
    t.eq(songs(t), [], "rounds played");
});

test("plays from behind the line", {needs = ["map"]}, function (t) {
    ::Tales.toughen(null, true);
    local bro = ::Tales.byName("Torkel");
    ::Tales.equip(bro, "scripts/items/weapons/lute");
    ::APT.clearBag(bro);
    t.state.restore <- ::Tales.tolerateRfAI();
    yield ::APT.behindLine(t, "Torkel");
    t.state.restore();
    t.probe("turn ends", t.state.ends);
    t.probe("Torkel's picks", ::APT.autoBehaviors("Torkel").map(@(b) [b.round, b.what]));
    t.ok(::APT.autoUses("Torkel").filter(@(_, u) u.what == Song).len() > 0, "plays");
    t.eq(t.state.ends.filter(@(_, e) e[1] > 0), [], "turn ends within a free foe's reach");
});
