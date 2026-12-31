// mode: campaign seed=bbtest-battle fresh=1
// matrix: bard, hardened
// mods: mod_autopilot_new@dev mod_ap_probe stdlib@dev
//       bard: mod_bard@dev
//       hardened: mod_hardened
// include: lib/helpers.nut

// Torkel with a lute, Bertel and Wendel side by side _away tiles off him, a sturdy rooted thug
// _foe tiles off them on their far side. All is over after round _rounds. Bertel may stand
// closer, _bertel tiles off Torkel.

local Hardened = ::Tales.factor("hardened");
local Radius = Hardened ? 4 : ::Bard.Play.Range;
local Song = Hardened ? "actives.hd_battle_song" : "actives.bard_play";

// A row where all of _spots, [x, y] off its start, are free and _fits them
local function freeRow(_spots, _fits = @(_tiles) true) {
    for (local y = 4; y < 27; y++)
        for (local x = 2; x < 28; x++) {
            local tiles = _spots.filter(@(_, s) x + s[0] < 32)
                .map(@(s) ::Tactical.getTileSquare(x + s[0], y + s[1]));
            local good = tiles.filter(@(_, t) t.IsEmpty
                && t.Type != ::Const.Tactical.TerrainType.Impassable);
            if (good.len() == _spots.len() && _fits(tiles)) return tiles;
        }
    throw "no free row";
}
local function lute(t, _away, _foe, _rounds, _then = null, _bertel = null,
    _tool = "scripts/items/weapons/lute", _offhand = null) {
    ::Tales.toughen(null, true);
    ::APT.probeReset();
    local bro = ::Tales.byName("Torkel");
    ::Tales.equip(bro, _tool);
    if (_offhand != null) ::Tales.equip(bro, _offhand);
    ::APT.clearBag(bro);
    t.state.restore <- ::Tales.tolerateRfAI();
    // The two hold their place, whatever they'd like
    foreach (name in ["Bertel", "Wendel"]) ::APT.noWalk(::Tales.byName(name));
    local p = t.state.p <- ::APT.pilot({
        before = [function (_e, t) {
            local nav = ::Tactical.getNavigator(), foe = ::Tales.hostiles()[0];
            local who = [bro, ::Tales.byName("Bertel"), ::Tales.byName("Wendel"), foe];
            local tiles = freeRow([[0, 0], [_bertel || _away, 0], [_away, 1], [_away + _foe, 0]]);
            foreach (i, a in who) nav.teleport(a, tiles[i], null, null, false);
            t.state.placed <- [who, tiles.map(@(tile) tile.ID)];
            t.state.foeTile <- tiles[3];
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
            local at = bro.getTile();
            t.state.off <- ["Bertel", "Wendel"].map(
                @(name) ::Tales.byName(name).getTile().getDistanceTo(at));
            if (::Time.getRound() > _rounds) ::Tales.killAll();
        }});
    return t.battle({entities = ::Tales.thugs(1), player = p.fn, maxFrames = 30000});
}
local function songs(t, _song = Song) {
    t.state.restore();
    t.probe("Torkel's picks", ::APT.autoBehaviors("Torkel").map(@(b) [b.round, b.what, b.scores]));
    t.eq(t.state.p.st.stuck, [], "no stuck turn");
    return ::APT.autoUses("Torkel").filter(@(_, u) u.what == _song).map(@(u) u.round);
}

// [round, allies in earshot, all allies] of each song to come
local function countHeard(_bro, _radius) {
    local heard = [], play = _bro.getSkills().getSkillByID(Song), use = play.use;
    play.use <- function (_tile, _forFree = false) {
        local others = ::APT.company().filter(@(_, a) a.getID() != _bro.getID());
        local at = _bro.getTile();
        local near = others.filter(@(_, a) a.getTile().getDistanceTo(at) <= _radius);
        heard.push([::Time.getRound(), near.len(), others.len()]);
        return use.call(this, _tile, _forFree);
    };
    return heard;
}

test("plays each round while allies in reach fight", function (t) {
    yield lute(t, 3, 1, 3);
    t.eq(songs(t), [1, 2, 3], "rounds played");
});

// Hardened's song is for his own faction only
test("plays for a caravan guard: " + (Hardened ? "no" : "yes"), function (t) {
    yield lute(t, 3, 1, 2, function (t) {
        // As the undead, to whom nobody plays
        foreach (name in ["Bertel", "Wendel"])
            ::Tales.byName(name).m.MoraleState = ::Const.MoraleState.Ignore;
        local friends = [];
        foreach (f in ::World.FactionManager.getFactionsOfType(::Const.FactionType.Settlement))
            if (f.isAlliedWith(::Const.Faction.Player)) friends.push(f.getID());
        local guard = ::Tales.spawn("scripts/entity/tactical/humans/caravan_guard",
            ::Tales.freeNear({getTile = @() t.state.foeTile}), friends[0]);
        guard.getBaseProperties().Hitpoints += 1000;
        guard.getSkills().update();
        guard.setHitpoints(guard.getHitpointsMax());
    });
    t.eq(songs(t).len() > 0, !Hardened);
});

if (!Hardened) test("blows a horn too", function (t) {
    // Or he'd rather go and hit
    local stay = @(_t) ::APT.noWalk(::Tales.byName("Torkel"));
    yield lute(t, 2, 1, 3, stay, null, "scripts/items/tools/bard_horn");
    t.eq(songs(t, "actives.bard_horn"), [1, 2, 3], "rounds blown");
});

foreach (tired in [true, false]) {
    local tired = tired;
    if (!Hardened) test("beats a drum for " + (tired ? "the tired" : "nobody when all are fresh"),
            function (t) {
        yield lute(t, 2, 2, 2, function (t) {
            foreach (name in ["Bertel", "Wendel"]) {
                local a = ::Tales.byName(name);
                a.getBaseProperties().FatigueRecoveryRate = 0;
                a.getSkills().update();
                a.setFatigue(tired ? 60 : 0);
            }
        }, null, "scripts/items/weapons/barbarians/drum_item");
        t.eq(songs(t, "actives.bard_drum").len() > 0, tired);
    });
}

if (!Hardened) test("starts a frenzy, beats for the tired while it lasts", function (t) {
    ::Tales.byName("Torkel").getSkills().add(
        ::new("scripts/skills/perks/perk_bard_rousing"));
    yield lute(t, 3, 2, 2, function (t) {
        foreach (name in ["Bertel", "Wendel"]) {
            local a = ::Tales.byName(name);
            a.getBaseProperties().FatigueRecoveryRate = 0;
            a.getSkills().update();
            a.setFatigue(60);
        }
    }, null, "scripts/items/weapons/barbarians/drum_item");
    local frenzies = songs(t, "actives.bard_frenzy"), beats = songs(t, "actives.bard_drum");
    t.probe("rounds", [frenzies, beats]);
    t.eq([frenzies[0] < beats[0], beats.len() > 0], [true, true]);
});

if (!Hardened) test("rouses the shaken rather than plays, plays to others", function (t) {
    ::Tales.byName("Torkel").getSkills().add(
        ::new("scripts/skills/perks/perk_bard_rousing"));
    yield lute(t, 3, 1, 2, function (t) {
        foreach (name in ["Bertel", "Wendel"]) {
            local ally = ::Tales.byName(name);
            ally.getBaseProperties().IsResistantToAnyStatuses = false;
            ally.getSkills().add(::new("scripts/skills/effects/sleeping_effect"));
        }
        // Before they wake up themselves
        ::Tales.byName("Torkel").getBaseProperties().Initiative += 500;
        ::Tales.byName("Torkel").getSkills().update();
    });
    t.eq(songs(t, "actives.bard_rousing"), [1], "rounds roused");
    t.eq(songs(t), [2], "rounds played");
});

if (!Hardened) test("rouses one asleep of a tired company", function (t) {
    ::Tales.byName("Torkel").getSkills().add(
        ::new("scripts/skills/perks/perk_bard_rousing"));
    foreach (i, _ in array(2)) ::Tales.hireTough("sellsword_background");
    yield lute(t, 3, 1, 1, function (t) {
        foreach (b in ::Tactical.Entities.getInstancesOfFaction(::Const.Faction.Player))
            b.setFatigue(20);
        local ally = ::Tales.byName("Bertel");
        ally.getBaseProperties().IsResistantToAnyStatuses = false;
        ally.getSkills().add(::new("scripts/skills/effects/sleeping_effect"));
        ::Tales.byName("Torkel").getBaseProperties().Initiative += 500;
        ::Tales.byName("Torkel").getSkills().update();
    });
    t.eq(songs(t, "actives.bard_rousing"), [1], "rounds roused");
});

local blows = ["actives.bash", "actives.knock_out"];
if (!Hardened) test("doesn't break his lute on a foe", function (t) {
    yield lute(t, 2, -1, 3, @(_t) ::APT.bag(::Tales.byName("Torkel"),
        "scripts/items/weapons/dagger"));
    songs(t);
    t.eq(::APT.autoUses("Torkel").filter(@(_, u) blows.find(u.what) != null), []);
});

if (!Hardened) test("hits with the lute having nothing else", function (t) {
    yield lute(t, 2, -1, 3);
    songs(t);
    t.eq(::APT.autoUses("Torkel").filter(@(_, u) blows.find(u.what) != null).len() > 0, true);
});

test("doesn't play with no foe near", function (t) {
    yield lute(t, 3, 12, 2);
    t.eq(songs(t), [], "rounds played");
});

test("plays before a foe as fast as a wolf comes, 7 tiles off", function (t) {
    yield lute(t, 1, 7, 1, function (t) {
        local foe = ::Tales.hostiles()[0];
        foe.getBaseProperties().ActionPoints = 12;
        foe.getSkills().update();
    });
    t.eq(songs(t), [1]);
});

test("a new song weighs more than a walk to the foe", function (t) {
    if (Hardened) return;
    yield lute(t, 1, 4, 1, null, null, "scripts/items/weapons/arming_sword",
        "scripts/items/tools/bard_horn");
    songs(t);
    local first = ::APT.autoBehaviors("Torkel")[0].scores;
    t.eq([first.ai_engage_melee > 0, first.autopilot_play_song > first.ai_engage_melee],
        [true, true]);
});

test("comes to allies fighting out of reach, then plays", function (t) {
    yield lute(t, 12, 1, 6);
    local rounds = songs(t);
    t.ok(rounds.len() > 0 && rounds[0] > 1, "plays, but not at once");
    // Stops short of the fight
    local walks = ::APT.autoBehaviors("Torkel").filter(@(_, b) b.what == "ai_engage_melee");
    t.eq(walks, [], "never charges");
});

// Bertel and Wendel fight a thug each, free to walk off; Torkel is out of earshot
local function holding(t) {
    ::Tales.toughen(null, true);
    ::APT.probeReset();
    local bro = ::Tales.byName("Torkel"), away = Radius + 2;
    ::Tales.equip(bro, "scripts/items/weapons/lute");
    ::APT.clearBag(bro);
    t.state.restore <- ::Tales.tolerateRfAI();
    foreach (name in ["Bertel", "Wendel"]) ::APT.noWalk(::Tales.byName(name));
    t.state.heard <- countHeard(bro, Radius);
    local p = t.state.p <- ::APT.pilot({
        before = [function (_e, t) {
            local nav = ::Tactical.getNavigator(), foes = ::Tales.hostiles();
            local who = [bro, ::Tales.byName("Bertel"), ::Tales.byName("Wendel"), foes[0], foes[1]];
            local tiles = freeRow([[0, 0], [away, 0], [away, 1], [away, -1], [away, 2]]);
            foreach (i, a in who) nav.teleport(a, tiles[i], null, null, false);
            t.state.placed <- [who, tiles.map(@(tile) tile.ID)];
            foreach (foe in foes) {
                foe.getBaseProperties().Hitpoints += 1000;
                foe.getSkills().update();
                foe.setHitpoints(foe.getHitpointsMax());
            }
        }, function (_e, t) {
            local who = t.state.placed[0], ids = t.state.placed[1];
            return who.filter(@(i, a) a.getTile().ID != ids[i]).len() == 0;
        }],
        each = function (_st, t) {
            if (::Time.getRound() > 4) ::Tales.killAll();
        }});
    return t.battle({entities = ::Tales.thugs(2), player = p.fn, maxFrames = 30000});
}
test("comes to allies holding foes that could reach him", {needs = ["map"]}, function (t) {
    yield holding(t);
    songs(t);
    t.probe("heard", t.state.heard);
    // Hardened's song leaves AP to come and play the same turn
    local expected = [[2, 2], [3, 2], [4, 2]];
    if (Hardened) expected.insert(0, [1, 2]);
    t.eq(t.state.heard.map(@(h) h.slice(0, 2)), expected,
        "rounds played, who heard");
});

// Torkel acts first with _ap, Bertel and Wendel stand _away and _away + 1 off him, a thug at _foe;
// t.state.end is his [tiles to Bertel, tiles to the thug] after the first turn, t.state.turns
// the thug's turns to reach him then
local function approach(t, _away, _foe, _ap, _fits, _rooted) {
    ::Tales.toughen(null, true);
    ::APT.probeReset();
    local bro = ::Tales.byName("Torkel"), bertel = ::Tales.byName("Bertel");
    ::Tales.equip(bro, "scripts/items/weapons/lute");
    ::APT.clearBag(bro);
    bro.getBaseProperties().Initiative += 500;
    bro.getBaseProperties().ActionPoints = _ap;
    bro.getSkills().update();
    t.state.restore <- ::Tales.tolerateRfAI();
    foreach (name in ["Bertel", "Wendel"]) ::APT.noWalk(::Tales.byName(name));
    local end = bro.onTurnEnd;
    bro.onTurnEnd <- function () {
        end();
        if ("end" in t.state) return;
        local at = this.getTile();
        local foe = ::Tales.hostiles()[0];
        t.state.end <- [bertel, foe].map(@(a) a.getTile().getDistanceTo(at));
        t.state.turns <- ::new("scripts/ai/tactical/behaviors/ai_keep_safe")
            .queryActorTurnsNearTarget(foe, at, this).Turns;
    };
    local p = t.state.p <- ::APT.pilot({
        before = [function (_e, t) {
            local nav = ::Tactical.getNavigator(), foe = ::Tales.hostiles()[0];
            local who = [bro, bertel, ::Tales.byName("Wendel"), foe];
            local tiles = freeRow([[0, 0], [_away, 0], [_away + 1, 0], _foe], _fits);
            foreach (i, a in who) nav.teleport(a, tiles[i], null, null, false);
            t.state.placed <- [who, tiles.map(@(tile) tile.ID)];
            if (_rooted) foe.getSkills().add(::new("scripts/skills/effects/rooted_effect"));
        }, function (_e, t) {
            local who = t.state.placed[0], ids = t.state.placed[1];
            return who.filter(@(i, a) a.getTile().ID != ids[i]).len() == 0;
        }],
        each = function (_st, t) {
            if (::Time.getRound() > 1) ::Tales.killAll();
        }});
    return t.battle({entities = ::Tales.thugs(1), player = p.fn, maxFrames = 30000});
}

test("doesn't step next to a foe pinned down to be heard", {needs = ["map"]}, function (t) {
    // The only step into earshot is by the thug
    yield approach(t, Radius + 1, [2, 0], 3, function (_tiles) {
        for (local i = 0; i < 6; i++) {
            if (!_tiles[0].hasNextTile(i)) return false;
            local next = _tiles[0].getNextTile(i);
            if (next.getDistanceTo(_tiles[1]) <= Radius && next.getDistanceTo(_tiles[3]) > 1)
                return false;
        }
        return true;
    }, true);
    songs(t);
    t.eq(t.state.end, [Radius + 1, 2], "tiles to the ally and to the foe");
});

test("doesn't come where a free foe can reach him", {needs = ["map"]}, function (t) {
    yield approach(t, Radius + 2, [Radius + 1, 2], 9, @(_tiles) true, false);
    songs(t);
    t.ok(t.state.turns > 1, "out of the foe's reach, his turns: " + t.state.turns);
});

// What the song is worth over Bertel and Wendel, each of _tired Fatigue
foreach (what, d in {
    "fresh, no song yet": {tired = 0, song = false, gain = 8}
    "tired, no song yet": {tired = 20, song = false, gain = 10}
    "fresh, the song still on": {tired = 0, song = true, gain = 2}
    "tired, the song still on": {tired = 20, song = true, gain = 4}
}) {
    local d = d;
    if (!Hardened) test("values the song by its listeners: " + what, function (t) {
        yield lute(t, 3, 1, 1, function (t) {
            foreach (name in ["Bertel", "Wendel"]) {
                local ally = ::Tales.byName(name);
                ally.setFatigue(d.tired);
                if (!d.song) continue;
                local effect = ::new("scripts/skills/effects/bard_song_effect");
                effect.m.RestedRound = ::Tactical.TurnSequenceBar.getCurrentRound();
                ally.getSkills().add(effect);
                effect.m.TurnsLeft = 1;
                ally.setFatigue(d.tired);
            }
            ::Tales.byName("Torkel").getBaseProperties().Initiative += 500;
            ::Tales.byName("Torkel").getSkills().update();
        });
        t.eq(songs(t), [1], "rounds played");
        // 13 a point, 0.93 for the song's own fatigue
        local scores = ::APT.autoBehaviors("Torkel")[0].scores;
        t.eq(::Math.round(scores.autopilot_play_song / 13 / 0.9333), d.gain, "gain");
    });
}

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

foreach (tool in Hardened ? ["lute"] : ["lute", "barbarians/drum_item"]) {
    local tool = tool, song = tool == "lute" ? Song : "actives.bard_drum";
    test("plays from behind the line: " + tool, {needs = ["map"]}, function (t) {
        ::Tales.toughen(null, true);
        local bro = ::Tales.byName("Torkel");
        ::Tales.equip(bro, "scripts/items/weapons/" + tool);
        ::APT.clearBag(bro);
        t.state.restore <- ::Tales.tolerateRfAI();
        yield ::APT.behindLine(t, "Torkel");
        t.state.restore();
        t.probe("turn ends", t.state.ends);
        t.probe("Torkel's picks", ::APT.autoBehaviors("Torkel").map(@(b) [b.round, b.what]));
        t.ok(::APT.autoUses("Torkel").filter(@(_, u) u.what == song).len() > 0, "plays");
        t.eq(t.state.ends.filter(@(_, e) e[1] > 0), [], "turn ends within a free foe's reach");
    });
}

test("steps closer for more allies to hear", function (t) {
    yield lute(t, Radius + 1, 1, 3, null, Radius - 1);
    t.probe("Bertel and Wendel off", t.state.off);
    t.ok(songs(t).len() > 0, "plays");
    t.eq(t.state.off.filter(@(_, d) d > Radius), [], "allies out of earshot");
});

test("in a bigger fight plays for most, out of the foes' reach", {needs = ["map"]}, function (t) {
    ::APT.stressCompany();
    local bro = ::Tales.byName("Torkel");
    ::Tales.equip(bro, "scripts/items/weapons/lute");
    ::APT.clearBag(bro);
    t.state.restore <- ::Tales.tolerateRfAI();
    local heard = countHeard(bro, Radius);
    yield ::APT.behindLine(t, "Torkel", 8);
    t.state.restore();
    t.probe("heard", heard);
    t.probe("turn ends", t.state.ends);
    t.probe("Torkel's picks", ::APT.autoBehaviors("Torkel").map(@(b) [b.round, b.what]));
    t.ok(heard.len() > 0, "plays");
    t.eq(heard.filter(@(_, h) h[1] * 2 < h[2]), [], "songs less than a half hears");
    t.eq(t.state.ends.filter(@(_, e) e[1] > 0), [], "turn ends within a free foe's reach");
});
