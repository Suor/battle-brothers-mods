// mode: campaign seed=bbtest-battle fresh=1
// matrix: vanilla, reforged, hardened
// mods: mod_bard@dev
//       reforged: mod_reforged==0.9.3
//       hardened: mod_hardened==1.27.2

local Play = "actives.bard_play", Song = "effects.bard_song";

local function bard() {
    foreach (b in ::World.getPlayerRoster().getAll())
        if (b.getBackground().getID() == "background.minstrel") return b;
    local b = ::Tales.hireTough("minstrel_background");
    ::Tales.equip(b, "scripts/items/weapons/lute");
    return b;
}
local function allies(_bard) {
    return ::World.getPlayerRoster().getAll().filter(@(_, b) b.getID() != _bard.getID());
}
local function play(_bard) {
    _bard.setActionPoints(9);
    return _bard.getSkills().getSkillByID(Play).use(_bard.getTile());
}
// An empty tile of the map's middle 5 tiles away from the actor
local function farFrom(_actor) {
    local here = _actor.getTile();
    for (local x = 8; x < 24; x++)
        for (local y = 8; y < 24; y++) {
            local tile = ::Tactical.getTileSquare(x, y);
            if (tile.IsEmpty && tile.getDistanceTo(here) == 5) return tile;
        }
}
// Two steps: teleports the allies, but the first _skip, next to the bard, waits for them to arrive
local function gather(_skip = 0) {
    local tiles = {};
    return [function (t) {
        local taken = [];
        foreach (i, a in allies(t.state.bard)) {
            if (i < _skip) continue;
            local tile = ::Tales.freeNear(t.state.bard, taken);
            taken.push(tile.ID);
            tiles[a.getID()] <- tile.ID;
            ::Tactical.getNavigator().teleport(a, tile, null, null, false);
        }
    }, function (t) {
        foreach (a in allies(t.state.bard))
            if (a.getID() in tiles && a.getTile().ID != tiles[a.getID()]) return false;
    }];
}
// A battle where _steps run on the company's first turn, then the enemies are killed
// Steps get `t`: a generator's locals read null in closures after a yield
local function battle(t, _steps, _until = @() true) {
    ::Tales.toughen(null, true);
    t.state.bard <- bard();
    if (typeof _steps == "function") _steps = [_steps];
    return t.battle({entities = ::Tales.thugs(2, 3), maxFrames = 20000,
        player = ::Tales.scripted(_steps, @() ::Tales.hostiles()[0], _until)});
}

test("the minstrel is called a bard, keeps its id", function (t) {
    local bg = ::Tales.recruit("minstrel_background").getBackground();
    t.eq([bg.getID(), bg.m.Name], ["background.minstrel", "Bard"]);
});

test("the bard, Play Lute and the song have names and icons of their own", function (t) {
    local b = bard(), song = ::new("scripts/skills/effects/bard_song_effect");
    local play = b.getSkills().getSkillByID(Play);
    t.eq(b.getBackground().getIcon(), "bard/background_bard.png");
    t.eq(play.m.Name, "Play Lute");
    t.eq([play.m.Icon, play.m.IconDisabled, play.m.Overlay],
        ["bard/active_play.png", "bard/active_play_sw.png", "bard_play"]);
    t.eq([song.m.Icon, song.m.Overlay], ["bard/effect_song.png", "bard_song"]);
    t.eq([::doesBrushExist(play.m.Overlay), ::doesBrushExist(song.m.Overlay)], [true, true]);
});

test("a lute plays and bashes, doesn't knock out", function (t) {
    local lute = ["actives.bash", "actives.knock_out", "actives.strike_down",
        "actives.hd_battle_song", Play], ids = [];
    foreach (s in bard().getSkills().getAllSkillsOfType(::Const.SkillType.Active))
        if (lute.find(s.getID()) != null) ids.push(s.getID());
    ids.sort();
    t.eq(ids, [Play, "actives.bash"]);
});

test("Play goes between Bash and Recover", function (t) {
    local b = bard(), ids = ["actives.bash", Play, "actives.recover"];
    b.getSkills().add(::new("scripts/skills/perks/perk_recover"));
    local shown = b.getSkills().query(::Const.SkillType.Active, false, true)
        .map(@(s) s.getID()).filter(@(_, id) ids.find(id) != null);
    t.eq(shown, ids);
});

test("Play: allies within 4 tiles rest and take heart, once a round", function (t) {
    local out = t.state.out <- {};
    local away = function (t) {
        local a = allies(t.state.bard)[0];
        t.state.far <- farFrom(t.state.bard);
        ::Tactical.getNavigator().teleport(a, t.state.far, null, null, false);
    };
    // A teleport animates outside code env
    local arrived = @(t) allies(t.state.bard)[0].getTile().ID == t.state.far.ID;
    local steps = gather(1);
    steps.extend([away, arrived, function (t) {
        local b = t.state.bard, out = t.state.out, others = allies(b), before = {};
        local gains = @() others.map(@(a)
            [a.getFatigue(), a.getCurrentProperties().getBravery() - before[a.getID()]]);
        foreach (a in others) {
            a.setFatigue(30);
            before[a.getID()] <- a.getCurrentProperties().getBravery();
        }
        b.setFatigue(0);
        out.used <- play(b);
        out.bard <- [b.getFatigue(), b.getSkills().hasSkill(Song)];
        out.n <- others.len();
        out.got <- gains();
        out.again <- [play(b), b.getFatigue()];
        // Another bard's song
        foreach (a in others.slice(1))
            a.getSkills().add(::new("scripts/skills/effects/bard_song_effect"));
        out.second <- gains();
    }]);
    yield battle(t, steps);
    // The first ally stands away, out of reach
    local expected = [[30, 0]];
    for (local i = 1; i < out.n; i++) expected.push([25, 10]);
    t.eq(out.used, true, "played");
    t.eq(out.bard, [20, false], "the bard pays and gets nothing");
    t.eq(out.got, expected, "fatigue and resolve gained");
    t.eq(out.again, [false, 20], "not played twice a round");
    t.eq(out.second, expected, "no more from a second bard the same round");
});

test("Play: the song fades after the ally's second turn", function (t) {
    local rounds = t.state.rounds <- {}, steps = gather();
    steps.push(function (t) {
        play(t.state.bard);
        t.state.start <- ::Tactical.TurnSequenceBar.getCurrentRound();
    });
    yield battle(t, steps, function (t) {
        local r = ::Tactical.TurnSequenceBar.getCurrentRound() - t.state.start;
        local sung = allies(t.state.bard).filter(@(_, a) a.getSkills().hasSkill(Song));
        if (!(r in t.state.rounds)) t.state.rounds[r] <- sung.len();
        return r >= 3;
    });
    local n = allies(t.state.bard).len();
    t.eq([rounds[0], rounds[1], rounds[3]], [n, n, 0], "allies with the song by round");
});

test("Play: is heard", function (t) {
    local heard = t.state.heard <- [];
    yield battle(t, function (t) {
        local sound = ::Sound, heard = t.state.heard;
        ::Sound = {play = @(_file, ...) heard.push(_file)};
        play(t.state.bard);
        ::Sound = sound;
    });
    t.eq(heard, ["sounds/bard/play_01.wav"]);
});

test("Play: can be played again next round", function (t) {
    local out = t.state.out <- {};
    yield battle(t, function (t) {
        play(t.state.bard);
        t.state.start <- ::Tactical.TurnSequenceBar.getCurrentRound();
    }, function (t) {
        local bar = ::Tactical.TurnSequenceBar, b = t.state.bard;
        if (bar.getCurrentRound() == t.state.start) return false;
        if (bar.getActiveEntity().getID() != b.getID()) return false;
        t.state.out.again <- play(b);
        return true;
    });
    t.eq(out.again, true);
});

test("Play: can't be played in an enemy's zone of control", function (t) {
    local out = t.state.out <- {};
    yield battle(t, function (t) {
        local b = t.state.bard, out = t.state.out, skill = b.getSkills().getSkillByID(Play);
        b.setActionPoints(9);
        out.free <- skill.isUsable();
        local thug = "scripts/entity/tactical/enemies/bandit_thug";
        ::Tales.spawn(thug, ::Tales.freeNear(b), ::Tales.hostiles()[0].getFaction());
        out.engaged <- skill.isUsable();
    });
    t.eq([out.free, out.engaged], [true, false]);
});

test("Play and the song explain themselves", function (t) {
    local play = bard().getSkills().getSkillByID(Play);
    local song = ::new("scripts/skills/effects/bard_song_effect");
    song.m.TurnsLeft = 2;
    local texts = @(_tooltip) _tooltip.filter(@(_, l) l.id >= 10).map(@(l) l.text);
    t.probe("play", texts(play.getTooltip()));
    local lines = [song.getDescription()];
    lines.extend(texts(song.getTooltip()));
    t.probe("song", lines);
});
