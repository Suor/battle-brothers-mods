// mode: campaign seed=bbtest-battle fresh=1
// matrix: vanilla, reforged, hardened
// mods: mod_bard@dev stdlib@dev
//       reforged: mod_reforged==0.9.3
//       hardened: mod_hardened==1.27.2

local Play = "actives.bard_play", Song = "effects.bard_song";
local Horn = "actives.bard_horn", Music = "perk.bard_music";
local Skeleton = "scripts/entity/tactical/enemies/skeleton_light";
local Thug = "scripts/entity/tactical/enemies/bandit_thug";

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
local function play(_bard, _id = Play) {
    _bard.setActionPoints(9);
    return _bard.getSkills().getSkillByID(_id).use(_bard.getTile());
}
local function hornblower() {
    local b = bard();
    ::Tales.equip(b, "scripts/items/weapons/arming_sword");
    ::Tales.equip(b, "scripts/items/tools/bard_horn");
    return b;
}
local held = @(_bro, _slot) _bro.getItems().getItemAtSlot(::Const.ItemSlot[_slot]);
// Actors asleep
local function sleepers() {
    local ret = [];
    foreach (faction in ::Tactical.Entities.getAllInstances())
        foreach (a in faction) if (a.getSkills().hasSkill("effects.sleeping")) ret.push(a.getID());
    return ret;
}
// An empty tile of the map's middle _dist tiles away from the actor
local function farFrom(_actor, _dist = 5) {
    local here = _actor.getTile();
    for (local x = 8; x < 24; x++)
        for (local y = 8; y < 24; y++) {
            local tile = ::Tactical.getTileSquare(x, y);
            if (tile.IsEmpty && tile.getDistanceTo(here) == _dist) return tile;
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
local function battle(t, _steps, _until = @() true, _bard = bard) {
    ::Tales.toughen(null, true);
    t.state.bard <- _bard();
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
        ::Tales.spawn(Thug, ::Tales.freeNear(b), ::Tales.hostiles()[0].getFaction());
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

test("Play: lulls one of those near, friend or foe, not the undead", function (t) {
    local out = t.state.out <- {};
    local steps = gather();
    steps.push(function (t) {
        local b = t.state.bard, out = t.state.out, faction = ::Tales.hostiles()[0].getFaction();
        local thug = ::Tales.spawn(Thug, farFrom(b, 3), faction);
        ::Tales.spawn(Skeleton, farFrom(b, 2), faction);
        ::Tales.spawn(Thug, farFrom(b, 5), faction);
        local skill = b.getSkills().getSkillByID(Play);
        local near = allies(b).map(@(a) a.getID());
        near.push(thug.getID());
        near.sort();
        out.near <- near;
        out.can <- skill.getDrowsy().map(@(a) a.getID());
        out.can.sort();
        skill.m.SleepChance = 0;
        play(b);
        out.never <- sleepers().len();
        skill.m.SleepChance = 100;
        skill.m.IsSpent = false;
        b.setFatigue(0);
        play(b);
        out.always <- sleepers().filter(@(_, id) near.find(id) != null).len();
        out.all <- sleepers().len();
    });
    yield battle(t, steps);
    t.eq(out.can, out.near, "who may fall asleep");
    t.eq([out.never, out.always, out.all], [0, 1, 1], "asleep at 0% and at 100%");
});

test("a horn is blown in the left hand, amid a melee, heard within 3 tiles, lulls nobody",
    function (t) {
    local out = t.state.out <- {}, steps = gather(1);
    steps.extend([function (t) {
        t.state.far <- farFrom(t.state.bard, 4);
        ::Tactical.getNavigator().teleport(allies(t.state.bard)[0], t.state.far, null, null, false);
    }, @(t) allies(t.state.bard)[0].getTile().ID == t.state.far.ID, function (t) {
        local b = t.state.bard, out = t.state.out;
        local skill = b.getSkills().getSkillByID(Horn);
        out.main <- held(b, "Mainhand").getID();
        out.lute <- b.getSkills().hasSkill(Play);
        ::Tales.spawn(Thug, ::Tales.freeNear(b), ::Tales.hostiles()[0].getFaction());
        out.chance <- skill.m.SleepChance;
        out.used <- play(b, Horn);
        out.left <- b.getActionPoints();
        out.heard <- allies(b).map(@(a) a.getSkills().hasSkill(Song));
    }]);
    yield battle(t, steps, @() true, hornblower);
    local heard = out.heard.map(@(_) true);
    heard[0] = false;
    t.eq([out.main, out.lute], ["weapon.arming_sword", false]);
    t.eq([out.chance, out.used, out.left], [0, true, 3], "sleep chance, blown, AP left");
    t.eq(out.heard, heard, "all but the one 4 tiles away hear");
});

test("Music: no lulling, more resolve", function (t) {
    local out = t.state.out <- {}, steps = gather();
    steps.push(function (t) {
        local b = t.state.bard, out = t.state.out, ally = allies(b)[0];
        local bravery = @() ally.getCurrentProperties().getBravery();
        local was = bravery(), skill = b.getSkills().getSkillByID(Play);
        b.getSkills().add(::new("scripts/skills/perks/perk_bard_music"));
        skill.m.SleepChance = 100;
        play(b);
        out.asleep <- sleepers().len();
        out.gain <- bravery() - was;
        // One without the perk plays along
        ally.getSkills().add(::new("scripts/skills/effects/bard_song_effect"));
        out.kept <- bravery() - was;
        out.ap <- skill.getActionPointCost();
    });
    yield battle(t, steps);
    t.eq([out.asleep, out.gain, out.kept, out.ap], [0, 15, 15, 6]);
});

test("Music: the better song takes over a plain one", function (t) {
    local out = t.state.out <- {}, steps = gather();
    steps.push(function (t) {
        local b = t.state.bard, ally = allies(b)[0], was = ally.getCurrentProperties().getBravery();
        ally.getSkills().add(::new("scripts/skills/effects/bard_song_effect"));
        b.getSkills().add(::new("scripts/skills/perks/perk_bard_music"));
        play(b);
        t.state.out.gain <- ally.getCurrentProperties().getBravery() - was;
    });
    yield battle(t, steps);
    t.eq(out.gain, 15);
});

test("Music: a horn and a sword's hit fit into a turn", function (t) {
    local out = t.state.out <- {};
    yield battle(t, function (t) {
        local b = t.state.bard, skills = b.getSkills(), out = t.state.out;
        skills.add(::new("scripts/skills/perks/perk_bard_music"));
        play(b, Horn);
        out.left <- b.getActionPoints();
        out.slash <- skills.getSkillByID("actives.slash").getActionPointCost();
    }, @() true, hornblower);
    t.eq(out.left, 4, "AP left");
    t.eq(out.left >= out.slash, true, "enough for a slash");
});

test("Music is in the bard's mastery row, in nobody else's", function (t) {
    local rows = ["minstrel_background", "farmhand_background"].map(function (bg) {
        local bro = ::Tales.recruit(bg);
        local data = ::UIDataHelper.convertEntityToUIData(bro, null), ret = [];
        local tree = "customPerkTree" in data ? data.customPerkTree
            : "perkTree" in data ? data.perkTree : ::Const.Perks.Perks;
        foreach (i, row in tree) foreach (p in row) if (p.ID == Music) ret.push(i);
        return ret;
    });
    t.eq(rows, [[3], []]);
});

// Vanilla saves no trees
if (!::Tales.factor("vanilla")) test("a bard hired before the mod gets Music on load", function (t) {
    local b = bard();
    b.getPerkTree().removePerkGroup("pg.bard");
    t.eq(b.getPerkTree().hasPerk(Music), false);
    t.save("old");
    yield t.load("old");
    t.eq(bard().getPerkTree().getPerkTier(Music), 4);
});

test("Music can be learned", function (t) {
    local b = bard();
    b.m.PerkPoints = 1;
    b.unlockPerk(Music);
    t.eq([b.getSkills().hasSkill(Music), b.m.PerkPoints], [true, 0]);
});

test("the horn and Music explain themselves", function (t) {
    local lute = bard().getSkills().getSkillByID(Play).getTooltip();
    local b = hornblower(), skill = b.getSkills().getSkillByID(Horn);
    local item = held(b, "Offhand"), texts = @(_tooltip) _tooltip.filter(@(_, l) "text" in l && l.id >= 2).map(@(l) l.text);
    t.probe("horn item", texts(item.getTooltip()));
    t.probe("horn", texts(skill.getTooltip()));
    t.probe("lute", texts(lute));
    t.probe("perk", ::Const.Perks.findById(Music).Tooltip);
    t.eq([item.m.ArmamentIcon, skill.m.Overlay].map(@(id) ::doesBrushExist(id)), [true, true]);
});
