// mode: campaign seed=bbtest-battle fresh=1
// matrix: vanilla, reforged, hardened
// mods: mod_bard@dev stdlib@dev
//       reforged: mod_reforged
//       hardened: mod_hardened

local Play = "actives.bard_play", Song = "effects.bard_song";
local Horn = "actives.bard_horn", Music = "perk.bard_music";
local Rousing = "actives.bard_rousing", RousingPerk = "perk.bard_rousing";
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

// Icons over a tile fall one after another, an extra one is seen on its own later
test("a song shows one icon over an ally, new or renewed", function (t) {
    local icons = t.state.icons <- [], counts = t.state.counts <- {};
    yield battle(t, function (t) {
        ::Tactical.spawnIconEffect = function (_brush, ...) { t.state.icons.push(_brush); }
        local ally = allies(t.state.bard)[0], skills = ally.getSkills();
        foreach (name in ["bard_song", "bard_roused"]) {
            local add = @() skills.add(::new("scripts/skills/effects/" + name + "_effect"));
            t.state.icons.clear();
            add();
            t.state.counts[name] <- [t.state.icons.len()];
            // As if a round has passed
            if (name == "bard_song") skills.getSkillByID(Song).m.RestedRound = -1;
            add();
            t.state.counts[name].push(t.state.icons.len());
        }
    });
    t.eq(counts, {bard_song = [1, 2], bard_roused = [1, 2]}, "icons after the 1st and the 2nd");
});

test("Play: is heard", function (t) {
    local heard = t.state.heard <- [];
    yield battle(t, function (t) {
        local sound = ::Sound, heard = t.state.heard;
        ::Sound = {play = @(_file, ...) heard.push(_file)};
        play(t.state.bard);
        ::Sound = sound;
    });
    t.eq(heard.map(@(f) f.slice(0, 18)), ["sounds/bard/play_0"]);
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

test("Play: may lull each of those near, friend or foe, not the undead", function (t) {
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
        out.always <- sleepers();
        out.always.sort();
    });
    yield battle(t, steps);
    t.eq(out.can, out.near, "who may fall asleep");
    t.eq(out.never, 0, "asleep at 0%");
    t.eq(out.always, out.near, "asleep at 100%");
});

test("Play: a lucky bard lulls foes more often", function (t) {
    local out = t.state.out <- {};
    local steps = gather();
    steps.push(function (t) {
        local b = t.state.bard, out = t.state.out, skills = b.getSkills();
        local thug = ::Tales.spawn(Thug, farFrom(b, 3), ::Tales.hostiles()[0].getFaction());
        local skill = skills.getSkillByID(Play);
        local chances = @() [skill.getSleepChance(), skill.getFoeSleepChance()];
        skills.removeByID("trait.lucky");
        out.plain <- chances();
        skills.add(::new("scripts/skills/traits/lucky_trait"));
        out.lucky <- chances();
        skills.add(::new("scripts/skills/perks/perk_bard_music"));
        out.music <- chances();
        skills.removeByID("trait.lucky");
        out.plainMusic <- chances();
        skills.removeByID("perk.bard_music");
        skill.m.SleepChance = 0;
        skill.getFoeSleepChance = @() 100;
        play(b);
        out.asleep <- sleepers();
        out.foe <- thug.getID();
    });
    yield battle(t, steps);
    t.eq([out.plain, out.lucky, out.music, out.plainMusic],
        [[5, 5], [5, 10], [0, 10], [0, 5]], "chances, ally and foe");
    t.eq(out.asleep, [out.foe], "foes go by their own chance");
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
        out.fatigue <- skill.getFatigueCost();
        out.used <- play(b, Horn);
        out.left <- b.getActionPoints();
        out.heard <- allies(b).map(@(a) a.getSkills().hasSkill(Song));
    }]);
    yield battle(t, steps, @() true, hornblower);
    local heard = out.heard.map(@(_) true);
    heard[0] = false;
    t.eq([out.main, out.lute], ["weapon.arming_sword", false]);
    t.eq([out.chance, out.used, out.left], [0, true, 3], "sleep chance, blown, AP left");
    t.eq(out.fatigue, 15, "Fatigue");
    t.eq(out.heard, heard, "all but the one 4 tiles away hear");
});

test("Music: only foes are lulled, more resolve", function (t) {
    local out = t.state.out <- {}, steps = gather();
    steps.push(function (t) {
        local b = t.state.bard, out = t.state.out, ally = allies(b)[0];
        local bravery = @() ally.getCurrentProperties().getBravery();
        local was = bravery(), skill = b.getSkills().getSkillByID(Play);
        b.getSkills().add(::new("scripts/skills/perks/perk_bard_music"));
        skill.m.SleepChance = 100;
        b.getSkills().removeByID("trait.lucky");
        out.foe <- ::Tales.spawn(Thug, farFrom(b, 3),
            ::Tales.hostiles()[0].getFaction()).getID();
        play(b);
        out.asleep <- sleepers();
        out.gain <- bravery() - was;
        // One without the perk plays along
        ally.getSkills().add(::new("scripts/skills/effects/bard_song_effect"));
        out.kept <- bravery() - was;
        out.ap <- skill.getActionPointCost();
    });
    yield battle(t, steps);
    t.eq([out.asleep, out.gain, out.kept, out.ap], [[out.foe], 15, 15, 6]);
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

test("Music is in the bard's mastery row, Rousing in the sixth, in nobody else's", function (t) {
    local rows = ["minstrel_background", "farmhand_background"].map(function (bg) {
        local bro = ::Tales.recruit(bg);
        local data = ::UIDataHelper.convertEntityToUIData(bro, null), ret = [];
        local tree = "customPerkTree" in data ? data.customPerkTree
            : "perkTree" in data ? data.perkTree : ::Const.Perks.Perks;
        foreach (i, row in tree) foreach (p in row)
            if (p.ID == Music || p.ID == RousingPerk) ret.push([p.ID, i]);
        return ret;
    });
    t.eq(rows, [[[Music, 3], [RousingPerk, 5]], []]);
});

// Vanilla saves no trees
if (!::Tales.factor("vanilla")) test("a bard hired before the mod gets his perks on load",
    function (t) {
    local b = bard();
    b.getPerkTree().removePerkGroup("pg.bard");
    t.eq(b.getPerkTree().hasPerk(Music), false);
    t.save("old");
    yield t.load("old");
    t.eq([Music, RousingPerk].map(@(id) bard().getPerkTree().getPerkTier(id)), [4, 6]);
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
    local item = held(b, "Offhand");
    local texts = @(_tooltip) _tooltip.filter(@(_, l) "text" in l && l.id >= 2).map(@(l) l.text);
    t.probe("horn item", texts(item.getTooltip()));
    t.probe("horn", texts(skill.getTooltip()));
    t.probe("lute", texts(lute));
    t.probe("perk", ::Const.Perks.findById(Music).Tooltip);
    t.eq([item.m.ArmamentIcon, skill.m.Overlay].map(@(id) ::doesBrushExist(id)), [true, true]);
});

local function rouser() {
    local b = bard();
    b.getSkills().add(::new("scripts/skills/perks/perk_bard_rousing"));
    return b;
}
local effects = ["sleeping", "dazed", "horrified", "staggered", "distracted", "shellshocked"];
if (::Tales.factor("reforged")) effects.extend(["rf_worn_down", "rf_grieving_malaise"]);

test("Rousing: allies near shake off all but stun, act sooner, once a round among all songs",
    function (t) {
    local out = t.state.out <- {}, steps = gather();
    steps.push(function (t) {
        local b = t.state.bard, out = t.state.out, ally = allies(b)[0], skills = ally.getSkills();
        local has = @() effects.filter(@(_, e) skills.hasSkill("effects." + e));
        // Some hardy souls shrug statuses off half the time
        ally.getBaseProperties().IsResistantToAnyStatuses = false;
        local initiative = ally.getInitiative();
        foreach (e in effects) skills.add(::new("scripts/skills/effects/" + e + "_effect"));
        out.had <- has();
        play(b, Rousing);
        out.left <- has();
        out.gain <- ally.getInitiative() - initiative;
        skills.add(::new("scripts/skills/effects/stunned_effect"));
        b.getSkills().getSkillByID(Play).m.IsSpent = false;
        b.setFatigue(0);
        play(b, Rousing);
        out.stunned <- skills.hasSkill("effects.stunned");
        out.again <- [play(b, Rousing), play(b, Play)];
        out.song <- skills.hasSkill(Song);
    });
    yield battle(t, steps, @() true, rouser);
    t.eq(out.had, effects, "effects before");
    t.eq(out.left, [], "effects after");
    t.eq(out.gain, 30, "initiative");
    t.eq([out.stunned, out.song], [true, false], "still stunned, no Resolve song");
    t.eq(out.again, [false, false], "neither song twice a round");
});

test("Rousing: takes the instrument's reach, cost and place, needs one", function (t) {
    local out = t.state.out <- {};
    yield battle(t, function (t) {
        local b = t.state.bard, out = t.state.out, rousing = b.getSkills().getSkillByID(Rousing);
        local at = @() [rousing.isHidden(), rousing.m.Radius, rousing.getActionPointCost(),
            rousing.getFatigueCost(), rousing.m.SoundOnUse[0]];
        b.setActionPoints(9);
        out.lute <- at();
        b.getItems().unequip(held(b, "Mainhand"));
        b.getSkills().update();
        out.bare <- [rousing.isHidden(), rousing.isUsable()];
        ::Tales.equip(b, "scripts/items/tools/bard_horn");
        b.getSkills().add(::new("scripts/skills/perks/perk_bard_music"));
        out.horn <- at();
        ::Tales.spawn(Thug, ::Tales.freeNear(b), ::Tales.hostiles()[0].getFaction());
        out.engaged <- rousing.isUsable();
    }, @() true, rouser);
    t.eq(out.lute, [false, 4, 6, 20, "sounds/bard/rouse_lute_01.wav"], "with a lute");
    t.eq(out.bare, [true, false], "with bare hands: hidden, usable");
    t.eq(out.horn, [false, 3, 5, 15, "sounds/bard/rouse_horn_01.wav"],
        "with a horn and Music");
    t.eq(out.engaged, true, "blown amid a melee");
});

test("each instrument has three rousing tunes, the lute and the horn three more", function (t) {
    local files = ::IO.enumerateFiles("sounds/bard/").map(@(f) f + ".wav");
    files.sort();
    local horn = ::new("scripts/skills/actives/bard_horn_skill").m;
    local lute = ::new("scripts/skills/actives/bard_play_skill").m;
    local drum = ::new("scripts/skills/actives/bard_drum_skill").m;
    local sets = [horn.SoundOnUse, lute.SoundOnUse, drum.RousingSounds, horn.RousingSounds,
        lute.RousingSounds];
    t.eq(sets.map(@(s) s.len()), [3, 3, 3, 3, 3]);
    local all = [];
    foreach (s in sets) all.extend(s);
    t.eq(all, files);
});

test("Rousing explains itself", function (t) {
    local b = rouser(), rousing = b.getSkills().getSkillByID(Rousing);
    local effect = ::new("scripts/skills/effects/bard_roused_effect");
    t.probe("rousing", rousing.getTooltip().filter(@(_, l) l.id >= 10).map(@(l) l.text));
    t.probe("perk", ::Const.Perks.findById(RousingPerk).Tooltip);
    t.eq([rousing.m.Overlay, effect.m.Overlay].map(@(id) ::doesBrushExist(id)), [true, true]);
});

// 20 minstrels a town has for hire, its surroundings send others too
local function minstrels(_north) {
    local town = ::World.EntityManager.getSettlements()[0];
    local roster = ::World.getRoster(town.getID());
    town.m.IsBardNorthern = _north;
    town.m.DraftList = ["minstrel_background"];
    local ret = [];
    for (local i = 0; i < 1000 && ret.len() < 20; i++) {
        roster.clear();
        town.updateRoster(true);
        local all = roster.getAll().filter(
            @(_, b) b.getBackground().getID() == "background.minstrel");
        ret.extend(all.map(function (b) {
            local id = @(_slot) held(b, _slot) == null ? "" : held(b, _slot).getID();
            return {tools = [id("Mainhand"), id("Offhand")], body = id("Body"), head = id("Head"),
                cost = b.getHiringCost()};
        }));
    }
    return ret;
}

test("minstrels of the north come with a horn, in hides, armed", function (t) {
    local all = minstrels(true);
    t.probe("north", all);
    t.ok(all.len() >= 20, "enough hired: " + all.len());
    t.eq(::Tales.uniq(all.map(@(m) m.tools[1])), ["tool.bard_horn"], "in the left hand");
    local arms = ["weapon.antler_cleaver", "weapon.claw_club"];
    t.eq(all.filter(@(_, m) arms.find(m.tools[0]) == null), [], "in the right hand");
    local hides = ["armor.body.thick_furs", "armor.body.animal_hide_armor"];
    t.eq(all.filter(@(_, m) hides.find(m.body) == null).map(@(m) m.body), [], "other armor");
});

test("other minstrels keep their lutes", function (t) {
    local tools = ::Tales.uniq(minstrels(false).map(@(m) ::Tales.join("", m.tools)), true);
    t.eq(tools, ["", "weapon.lute"]);
});

test("towns of tundra and snow are the north", function (t) {
    local types = ["medium_tundra_village", "small_snow_fort", "large_farming_village"];
    t.eq(types.map(@(s) ::new("scripts/entity/world/settlements/" + s).m.IsBardNorthern),
        [true, true, false]);
});

// How many of the restocks of a market had the item
local function restocksWith(_id, _north, _times = 60) {
    local town = ::World.EntityManager.getSettlements().filter(
        @(_, s) s.hasBuilding("building.marketplace"))[0];
    town.m.IsBardNorthern = _north;
    local stash = town.getBuilding("building.marketplace").getStash(), ret = 0;
    for (local i = 0; i < _times; i++) {
        town.updateShop(true);
        if (stash.getItems().filter(
            @(_, item) item != null && item.getID() == _id).len() > 0) ret++;
    }
    return ret;
}

test("markets of the north sell a horn at times, others never do", function (t) {
    local north = restocksWith("tool.bard_horn", true);
    t.probe("restocks with a horn", north);
    t.ok(north > 0 && north < 60, "at times in the north: " + north);
    t.eq(restocksWith("tool.bard_horn", false), 0, "elsewhere");
});

local Drum = "actives.bard_drum", DrumItem = "scripts/items/weapons/barbarians/drum_item";
local drummer = function () {
    local b = bard();
    ::Tales.equip(b, DrumItem);
    return b;
};

test("a drum: allies within 4 tiles rest more, once a round, no resolve, nobody lulled",
        function (t) {
    local out = t.state.out <- {}, steps = gather();
    steps.push(function (t) {
        local b = t.state.bard, others = allies(b), out = t.state.out;
        local brave = @() others.map(@(a) a.getCurrentProperties().getBravery());
        local tired = @() others.map(@(a) a.getFatigue());
        foreach (a in others) a.setFatigue(30);
        b.setFatigue(0);
        local was = brave();
        out.used <- play(b, Drum);
        out.bard <- b.getFatigue();
        out.tired <- tired();
        out.brave <- brave()[0] - was[0];
        out.again <- play(b, Drum);
        others[0].getSkills().add(::new("scripts/skills/effects/bard_drum_effect"));
        out.second <- tired();
        out.asleep <- sleepers().len();
        out.chance <- b.getSkills().getSkillByID(Drum).getSleepChance();
        out.range <- b.getSkills().getSkillByID(Drum).m.Radius;
    });
    yield battle(t, steps, @() true, drummer);
    t.eq([out.used, out.bard, out.again], [true, 20, false]);
    t.eq(out.tired, out.tired.map(@(_) 22));
    t.eq(out.second, out.tired, "another drum the same turn");
    t.eq([out.brave, out.asleep, out.chance, out.range], [0, 0, 0, 4]);
});

test("a drum: with Music allies rest by 10", function (t) {
    local out = t.state.out <- {}, steps = gather();
    steps.push(function (t) {
        local b = t.state.bard, a = allies(b)[0];
        b.getSkills().add(::new("scripts/skills/perks/perk_bard_music"));
        a.setFatigue(30);
        play(b, Drum);
        t.state.out.tired <- a.getFatigue();
    });
    yield battle(t, steps, @() true, drummer);
    t.eq(out.tired, 20);
});

test("a drum takes both hands, is ours only in a brother's", function (t) {
    local b = drummer(), out = t.state.out <- {};
    ::Tales.equip(b, "scripts/items/tools/bard_horn");
    t.eq(held(b, "Mainhand"), null, "a horn takes a hand of the drum's");
    ::Tales.equip(b, DrumItem);
    t.eq([held(b, "Offhand"), held(b, "Mainhand").getID()], [null, "weapon.barbarian_drum"]);
    t.eq([b.getSkills().hasSkill(Drum), b.getSkills().hasSkill("actives.drums_of_war")],
        [true, false]);
    local steps = [function (t) {
        local chance = ::Bard.Barbarian.Chance;
        ::Bard.Barbarian.Chance = 0;
        local foe = ::Tales.spawn("scripts/entity/tactical/humans/barbarian_drummer",
            ::Tales.freeNear(t.state.bard), ::Tales.hostiles()[0].getFaction());
        ::Bard.Barbarian.Chance = chance;
        t.state.out.foe <- [foe.getSkills().hasSkill(Drum),
            foe.getSkills().hasSkill("actives.drums_of_war"),
            held(foe, "Mainhand").m.IsDroppedAsLoot];
        foe.killSilently();
    }];
    yield battle(t, steps);
    t.eq(out.foe, [false, true, true]);
});

local Frenzy = "actives.bard_frenzy";
local frenzied = function () {
    local b = drummer();
    b.getSkills().add(::new("scripts/skills/perks/perk_bard_rousing"));
    return b;
};

test("Rousing on a drum is a frenzy, on others a wake-up call", function (t) {
    local b = frenzied();
    local shown = @() [Rousing, Frenzy].map(@(id) !b.getSkills().getSkillByID(id).isHidden());
    t.eq(shown(), [false, true], "a drum");
    b.getItems().unequip(held(b, "Mainhand"));
    b.getSkills().update();
    t.eq(shown(), [false, false], "bare hands");
    ::Tales.equip(b, "scripts/items/weapons/lute");
    t.eq(shown(), [true, false], "a lute");
    b.getSkills().removeByID(RousingPerk);
    b.getSkills().update();
    t.eq(b.getSkills().hasSkill(Frenzy), false, "without the perk");
});

test("a frenzy: allies near act sooner and feel no injuries for 2 turns", function (t) {
    local out = t.state.out <- {}, steps = gather();
    steps.push(function (t) {
        local b = t.state.bard, a = allies(b)[0], skills = a.getSkills(), out = t.state.out;
        local at = @() [a.getCurrentProperties().getMeleeSkill(), a.getInitiative()];
        local healthy = at();
        skills.add(::new("scripts/skills/injury/broken_arm_injury"));
        out.hurt <- at()[0] < healthy[0];
        a.setFatigue(0);
        b.setFatigue(0);
        out.used <- play(b, Frenzy);
        out.cost <- [9 - b.getActionPoints(), b.getFatigue()];
        out.gain <- [at()[0] - healthy[0], at()[1] - healthy[1]];
        out.again <- [play(b, Frenzy), play(b, Drum)];
        local effect = skills.getSkillByID("effects.bard_frenzy");
        out.turns <- effect.m.TurnsLeft;
        effect.onTurnEnd();
        effect.onTurnEnd();
        skills.update();
        out.after <- [skills.hasSkill("effects.bard_frenzy"), at()[0] < healthy[0]];
        out.bard <- b.getSkills().hasSkill("effects.bard_frenzy");
    });
    yield battle(t, steps, @() true, frenzied);
    t.eq([out.hurt, out.used, out.cost], [true, true, [6, 20]]);
    t.eq(out.gain, [0, 30], "melee skill to a healthy one's, initiative");
    t.eq(out.again, [false, false], "one song a round");
    t.eq([out.turns, out.after, out.bard], [2, [false, true], false]);
});

test("a frenzy: injuries are suffered, felt only once it's over", function (t) {
    local out = t.state.out <- {}, steps = gather();
    steps.push(function (t) {
        local b = t.state.bard, a = allies(b)[0], skills = a.getSkills(), out = t.state.out;
        local ID = "injury.stabbed_guts";
        a.setHitpoints(a.getHitpointsMax());
        local tough = a.getFatigueMax(), was = a.getHitpoints();
        play(b, Frenzy);
        local hit = clone ::Const.Tactical.HitInfo;
        hit.DamageRegular = 20;
        hit.DamageDirect = 1.0;
        hit.BodyPart = ::Const.BodyPart.Body;
        hit.Injuries = [{ID = ID, Threshold = 0.01, Script = "injury/stabbed_guts_injury"}];
        local foe = ::Tales.hostiles()[0];
        a.onDamageReceived(foe, foe.getSkills().getAttackOfOpportunity(), hit);
        // The injury alone would leave him at 60%
        out.hurt <- [skills.hasSkill(ID), a.getHitpoints() > was * 0.7 && a.getHitpoints() < was];
        out.during <- [a.getFatigueMax() == tough, a.getCurrentProperties().IsAffectedByInjuries];
        skills.removeByID("effects.bard_frenzy");
        skills.update();
        out.after <- [a.getFatigueMax() < tough, a.getCurrentProperties().IsAffectedByInjuries];
    });
    yield battle(t, steps, @() true, frenzied);
    t.eq(out, {hurt = [true, true], during = [true, false], after = [true, true]});
});

foreach (chance in [0, 100]) {
    local chance = chance;
    test("a frenzy: enemies within 4 tiles are shellshocked, chance " + chance, function (t) {
        local out = t.state.out <- {};
        t.state.chance <- ::Bard.Rousing.ShockChance;
        ::Bard.Rousing.ShockChance = chance;
        local steps = gather();
        steps.push(function (t) {
            local b = t.state.bard, faction = ::Tales.hostiles()[0].getFaction();
            // Any near would stop a drummer
            t.state.near <- [2, 4].map(@(d) ::Tales.spawn(Thug, farFrom(b, d), faction));
            t.state.far <- ::Tales.spawn(Thug, farFrom(b, 5), faction);
            foreach (a in [t.state.near[0], t.state.near[1], t.state.far])
                a.getBaseProperties().IsResistantToAnyStatuses = false;
            play(b, Frenzy);
            local shocked = @(a) a.getSkills().hasSkill("effects.shellshocked");
            t.state.out.foes <- [shocked(t.state.near[0]), shocked(t.state.near[1]),
                shocked(t.state.far)];
            t.state.out.allies <- allies(b).filter(@(_, a) shocked(a)).len();
        });
        yield battle(t, steps, @() true, frenzied);
        ::Bard.Rousing.ShockChance = t.state.chance;
        t.eq(out, {foes = [chance == 100, chance == 100, false], allies = 0});
    });
}

test("a frenzy says what it does, has pictures and beats of its own", function (t) {
    local b = frenzied(), skill = b.getSkills().getSkillByID(Frenzy);
    local effect = ::new("scripts/skills/effects/bard_frenzy_effect");
    local texts = skill.getTooltip().filter(@(_, r) r.id >= 10).map(@(r) r.text);
    local good = ::std.Text.positive;
    t.eq(texts, ["Allies within 4 tiles gain " + good("+30") + " Initiative and feel no"
            + " temporary injuries for 2 turns",
        "Each enemy in range has a " + good("25%") + " chance to be shellshocked",
        "Only one song can be played a round"]);
    t.eq([skill.m.Icon, skill.m.IconDisabled, effect.m.Icon], ["bard/active_frenzy.png",
        "bard/active_frenzy_sw.png", "bard/effect_frenzy.png"]);
    t.eq([skill.m.Overlay, effect.m.Overlay].map(@(id) ::doesBrushExist(id)), [true, true]);
    t.eq(skill.m.SoundOnUse, ["sounds/bard/rouse_drum_01.wav", "sounds/bard/rouse_drum_02.wav",
        "sounds/bard/rouse_drum_03.wav"]);
    t.probe("perk", ::Const.Perks.findById(RousingPerk).Tooltip);
});

// Hardened has a drum of its own
if (!::Tales.factor("hardened")) test("the drum has its pictures and price", function (t) {
    local item = held(drummer(), "Mainhand");
    t.eq([item.getIcon(), item.getIconLarge(), item.getValue()],
        ["tools/bard_drum_70x70.png", "tools/bard_drum.png", 200]);
});

// Of a caravan or a town, not of the company
local function guard(_near) {
    local friends = [];
    foreach (f in ::World.FactionManager.getFactionsOfType(::Const.FactionType.Settlement))
        if (f.isAlliedWith(::Const.Faction.Player)) friends.push(f.getID());
    return ::Tales.spawn("scripts/entity/tactical/humans/caravan_guard",
        ::Tales.freeNear(_near), friends[0]);
}
foreach (tune in [
    [["lute"], Play, Song], [["arming_sword", "tools/bard_horn"], Horn, Song],
    [["barbarians/drum_item"], "actives.bard_drum", "effects.bard_drum"],
    [["lute"], Rousing, "effects.bard_roused"],
    [["barbarians/drum_item"], "actives.bard_frenzy", "effects.bard_frenzy"]
]) {
    local gear = tune[0], skill = tune[1], effect = tune[2];
    test("a caravan guard hears it too: " + skill, function (t) {
        yield battle(t, function (t) {
            local b = t.state.bard, ally = guard(b), foe = ::Tales.hostiles()[0];
            t.state.played <- play(b, skill);
            t.state.heard <- [ally, foe].map(@(a) a.getSkills().hasSkill(effect));
        }, @() true, function () {
            local b = rouser();
            foreach (item in gear)
                ::Tales.equip(b, "scripts/items/" + (item.find("tools/") == 0 ? "" : "weapons/") + item);
            return b;
        });
        t.eq([t.state.played, t.state.heard], [true, [true, false]], "[played, [guard, foe]]");
    });
}

if (::Tales.factor("hardened")) test("Hardened's drum is ours in the hands of a bard only",
        {needs = ["saves"]}, function (t) {
    local other = allies(bard())[0];
    local beats = @(_bro) [Drum, "actives.drums_of_war"]
        .map(@(id) _bro.getSkills().hasSkill(id));
    ::Tales.equip(other, DrumItem);
    drummer();
    t.eq([beats(bard()), beats(other)], [[true, false], [false, true]]);
    t.eq(held(bard(), "Mainhand").getValue(), held(other, "Mainhand").getValue(), "price");

    t.state.other <- other.getName();
    t.save("drums");
    yield t.load("drums");
    t.eq([beats(bard()), beats(::Tales.byName(t.state.other))],
        [[true, false], [false, true]], "loaded");
});

test("the drum says what it does", function (t) {
    local skill = drummer().getSkills().getSkillByID(Drum);
    // The game has the picture in a brush only
    t.eq([skill.m.Icon, skill.m.IconDisabled],
        ["bard/active_drum.png", "bard/active_drum_sw.png"]);
    local texts = skill.getTooltip().filter(@(_, r) r.id >= 10).map(@(r) r.text);
    local good = ::std.Text.positive;
    // Hardened adds what item it is by
    t.eq(texts.slice(0, 2), ["Allies within 4 tiles lose " + good(8) + " Fatigue",
        "Can be used once a round"]);
});

if (!::Tales.factor("hardened")) test("markets of the north sell a drum rarely, others never do",
        function (t) {
    local north = restocksWith("weapon.barbarian_drum", true, 300);
    t.probe("restocks with a drum", north);
    t.ok(north > 0 && north < 100, "rarely in the north: " + north);
    t.eq(restocksWith("weapon.barbarian_drum", false), 0, "elsewhere");
});

local Drummer = "scripts/entity/tactical/humans/barbarian_drummer";

test("a drummer may come with a horn, the band has no second such", function (t) {
    local out = t.state.out <- {};
    local steps = [function (t) {
        local taken = [], faction = ::Tales.hostiles()[0].getFaction(), horns = 0;
        local chance = ::Bard.Barbarian.Chance;
        ::Bard.Barbarian.Chance = 100;
        local band = [];
        for (local i = 0; i < 3; i++) {
            local tile = ::Tales.freeNear(t.state.bard, taken);
            taken.push(tile.ID);
            band.push(::Tales.spawn(Drummer, tile, faction));
        }
        ::Bard.Barbarian.Chance = chance;
        t.state.out.horns <- band.map(@(a) a.getSkills().hasSkill(Horn));
        t.state.out.drums <- band.map(@(a) a.getSkills().hasSkill("actives.drums_of_war"));
        t.state.out.fights <- band[0].getSkills().getAllSkillsOfType(::Const.SkillType.Active)
            .filter(@(_, s) s.isAttack()).len() > 0;
        t.state.out.name <- band[0].getName();
        t.state.out.cost <- band[0].getSkills().getSkillByID(Horn).getCost();
        foreach (a in band) a.killSilently();
    }];
    yield battle(t, steps);
    t.eq(out, {horns = [true, false, false], drums = [false, true, true],
        fights = true, name = "Barbarian Bard", cost = 5});
});

local function toughenBand() {
    foreach (a in ::Tales.hostiles()) {
        a.getBaseProperties().Hitpoints += 1000;
        a.getSkills().update();
        a.setHitpoints(a.getHitpointsMax());
    }
}
// Counts what their bard does, called anew for the skills of a weapon he draws later
local function watchBard(_uses) {
    foreach (a in ::Tales.hostiles()) {
        if (!a.getSkills().hasSkill(Horn)) continue;
        foreach (s in a.getSkills().getAllSkillsOfType(::Const.SkillType.Active)) {
            if (s.getID() != Horn && !s.isAttack() || "_watched" in s.m) continue;
            local kind = s.getID() == Horn ? "horn" : "attack", use = s.use;
            s.m._watched <- true;
            s.use <- function (_tile, _forFree = false) {
                _uses[kind]++;
                return use.call(this, _tile, _forFree);
            };
        }
    }
    return true;
}

test("a barbarian bard blows his horn and fights", function (t) {
    ::Tales.toughen(null, true);
    t.state.uses <- {horn = 0, attack = 0};
    local chance = ::Bard.Barbarian.Chance;
    local band = [::Tales.unit("BarbarianDrummer", "humans/barbarian_drummer", 0)];
    for (local i = 0; i < 2; i++)
        band.push(::Tales.unit("BarbarianThrall", "humans/barbarian_thrall", 0));
    ::Bard.Barbarian.Chance = 100;
    yield t.battle({entities = band, maxFrames = 40000,
        player = ::Tales.scripted([toughenBand],
            @() ::Tales.hostiles()[0], @(t) watchBard(t.state.uses) && ::Time.getRound() > 9)});
    ::Bard.Barbarian.Chance = chance;
    local uses = t.state.uses;
    t.probe("uses", uses);
    t.eq([uses.horn > 0, uses.attack > 1], [true, true]);
});
