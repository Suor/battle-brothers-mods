// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_AC@dev mod_msu stdlib@dev
// include: lib/helpers.nut

// Companions on the combat results screen: a row for each unleashed or leveled up this battle,
// as vanilla's for a brother, with the quirks and attributes gained.

// A companion's own name, in the run's language
local function name(_item) {
    return "Rosetta" in getroottable() ? ::Rosetta.translate(_item.m.Name) : _item.m.Name;
}
local bro = @() ::World.getPlayerRoster().getAll()[0];
local hostile = @() ::Tales.hostiles()[0].getFaction();

// The companions' rows of the results screen, as it queries them
local function rows() {
    ::Tactical.CombatResultRoster <- [bro()];
    local ret = [];
    foreach (row in ::Tactical.State.m.TacticalCombatResultScreen.onQueryStatistics())
        if ("acImages" in row) ret.push(row);
    return ret;
}
local function tooltip(_row, _element) {
    local events = ::TooltipEvents;
    local id = "ac.results." + _row.id + "/" + _element;
    return events.general_queryUIElementTooltipData(null, id, null);
}
local function texts(_tooltip) {
    local ret = [];
    foreach (line in _tooltip) ret.push(line.text);
    return ret;
}
// A collar of _type, _short of the next level from level 1
local function collar(_type, _short) {
    local item = ::ACT.collar(_type);
    item.setLevel(1);
    item.setXP(::Const.LevelXP[1] - _short);
    return item;
}
local function unleashed(_bro, _item) {
    ::Tales.equip(_bro, _item);
    local unleash = _bro.getSkills().getSkillByID("actives.unleash_companion");
    unleash.onUse(_bro, ::Tales.freeNear(_bro));
    return _item.getEntity();
}
local function thugAt(_tile) {
    return ::Tales.spawn("scripts/entity/tactical/enemies/bandit_thug", _tile, hostile());
}
// [hitpoints, armor]
local function durability(_actor) {
    local b = ::Const.BodyPart;
    return [_actor.getHitpoints(), _actor.getArmor(b.Body) + _actor.getArmor(b.Head)];
}
local function lost(_before, _actor) {
    local now = durability(_actor);
    return [_before[0] - now[0], _before[1] - now[1]];
}

test("an unleashed wardog: kills, damage, XP and what its level up gave", function (t) {
    ::Tales.toughen();
    local out = t.state.out <- {};
    yield t.battle({entities = ::Tales.thugs(1), player = ::Tales.scripted([function (t) {
        local out = t.state.out;
        local item = out.item <- collar(::Const.Companions.TypeList.Wardog, 1);
        local dog = unleashed(bro(), item);
        out.before <- ::ACT.describe(item);
        out.before[7] = clone out.before[7];
        local thug = out.thug <- thugAt(::Tales.freeNear(dog));
        out.hp <- durability(thug);
        t.rolls([1], {range = [1, 100]});
        ::Tales.attack(dog).attackEntity(dog, thug);
    }, ::Tales.wait(60), function (t) {
        local out = t.state.out;
        out.dealt <- lost(out.hp, out.thug);
        local dog = out.item.getEntity();
        out.hp = durability(dog);
        t.rolls([1], {range = [1, 100]});
        ::Tales.attack(out.thug).attackEntity(out.thug, dog);
    }, ::Tales.wait(60), function (t) {
        local out = t.state.out;
        out.received <- lost(out.hp, out.item.getEntity());
        delete out.thug;
        ::Tales.killAll(out.item.getEntity());
        out.rows <- rows();
        out.attributes <- texts(tooltip(out.rows[0], "attributes"));
        out.level <- texts(tooltip(out.rows[0], "level"));
        out.quirk <- texts(tooltip(out.rows[0], "quirk.0"));
        out.dealtTip <- texts(tooltip(out.rows[0], "dealt"));
        out.receivedTip <- texts(tooltip(out.rows[0], "received"));
    }], bro)});

    local out = t.state.out, item = out.item, row = out.rows[0];
    local after = ::ACT.describe(item);
    t.eq([item.getFlags().getAsInt("ac.Battles"), item.getFlags().getAsInt("ac.Kills")], [1, 2],
        "the collar counts [battles, kills]");
    t.probe("before, after", [out.before, after]);
    t.ok(out.dealt[0] + out.dealt[1] > 0, "the bite hit");
    t.ok(out.received[0] > 0, "the thug hit back");
    local good = "[color=" + ::Const.UI.Color.PositiveValue + "]";
    local bad = "[color=" + ::Const.UI.Color.NegativeValue + "]";
    t.eq([out.dealtTip[0], out.dealtTip[2], out.dealtTip[3]], ["Damage Dealt",
        "Dealt " + good + out.dealt[0] + "[/color] damage to hitpoints",
        "Dealt " + good + out.dealt[1] + "[/color] damage to armor"], "the damage dealt, split");
    t.eq([out.receivedTip[0], out.receivedTip[2], out.receivedTip[3]], ["Damage Received",
        "Received " + bad + out.received[0] + "[/color] hitpoint damage",
        "Received " + bad + out.received[1] + "[/color] armor damage"],
        "the damage received, split");
    t.eq(out.rows.len(), 1, "one companion row");
    t.eq([row.name, row.title, row.killsMade, row.xpReceived],
        [name(item), "", 2, after[4] - out.before[4]], "[name, title, kills, XP]");
    t.eq([row.damageDealt, row.damageReceived],
        [out.dealt[0] + out.dealt[1], out.received[0] + out.received[1]],
        "damage [dealt, received]");
    t.eq([row.leveledUp, row.isDead, row.isSurvivor], [true, false, false],
        "[leveled up, dead, survivor]");
    t.eq(row.acImages, [row.imagePath], "its portrait on the field");
    t.eq(row.imagePath.find("tacticalentity(") == 0, true, "a procedural portrait");

    local gains = [], names = ["Hitpoints", "Fatigue", "Resolve", "Initiative", "Melee Skill",
        "Ranged Skill", "Melee Defense", "Ranged Defense"];
    foreach (i, v in after[6]) {
        local gain = v - out.before[6][i];
        local color = "[color=" + ::Const.UI.Color.PositiveValue + "]+";
        if (gain != 0) gains.push(color + gain + "[/color] " + names[i]);
    }
    gains.sort();
    out.attributes.remove(0);
    out.attributes.sort();
    t.eq(out.attributes, gains, "the attributes tooltip: each gain");
    t.eq(out.level, ["Leveled Up", "This companion has reached level " + item.getLevel() + "."],
        "the level tooltip");

    local quirks = [];
    foreach (q in after[7]) if (out.before[7].find(q) == null) quirks.push(::new(q));
    t.eq(row.acQuirks.len(), quirks.len(), "a quirk icon per quirk gained");
    local quirk = quirks[0];
    t.eq([row.acQuirks[0], out.quirk],
        [quirk.getIconColored(), [quirk.getName(), quirk.getDescription()]],
        "[the first quirk's icon, its tooltip]");
});

test("a quirk that is an active skill shows its icon", function (t) {
    ::Tales.toughen();
    local out = t.state.out <- {};
    yield t.battle({entities = ::Tales.thugs(1), player = ::Tales.scripted([function (t) {
        local item = collar(::Const.Companions.TypeList.Wardog, 200);
        unleashed(bro(), item);
        item.m.Quirks.push("scripts/skills/actives/throw_dirt_skill");
        t.state.out.rows <- rows();
    }], bro)});
    t.eq(t.state.out.rows[0].acQuirks, ["skills/active_215.png"], "Throw Dirt's icon");
});

test("a leashed collar shows only when it levels up, by its icon", function (t) {
    ::Tales.toughen();
    local out = t.state.out <- {};
    yield t.battle({entities = ::Tales.thugs(2), player = ::Tales.scripted([function (t) {
        local out = t.state.out, bros = t.roster();
        out.idle <- collar(::Const.Companions.TypeList.Wardog, 200);
        out.leveled <- collar(::Const.Companions.TypeList.Warhound, 1);
        ::Tales.equip(bros[0], out.idle);
        ::Tales.equip(bros[1], out.leveled);
        ::Tales.killAll(bros[2]);
        out.rows <- rows();
    }], bro)});

    local out = t.state.out;
    t.eq(out.idle.getLevel(), 1, "the idle collar stays at level 1");
    t.eq(out.rows.len(), 1, "one companion row");
    local row = out.rows[0];
    t.eq([row.name, row.leveledUp, row.acImages, row.imagePath],
        [name(out.leveled), true, [], "ui/items/" + out.leveled.getIcon()],
        "[name, leveled up, portraits, image]");
});

test("a wardog killed in battle shows dead, drawn from its corpse stub", function (t) {
    ::Tales.toughen();
    local out = t.state.out <- {};
    yield t.battle({entities = ::Tales.thugs(1), player = ::Tales.scripted([function (t) {
        local out = t.state.out;
        local dog = unleashed(bro(), collar(::Const.Companions.TypeList.Wardog, 100));
        out.alive <- dog.getImagePath();
        dog.kill(null, null);
        out.accessory <- bro().getItems().getItemAtSlot(::Const.ItemSlot.Accessory);
        out.rows <- rows();
    }], bro)});

    local out = t.state.out, row = out.rows[0];
    t.eq(out.accessory, null, "AC takes a dead beast's collar off");
    t.eq([row.isDead, row.isSurvivor, row.leveledUp], [true, false, false],
        "[dead, survivor, leveled up]");
    local image = row.acImages[0];
    t.eq([row.acImages.len(), image == out.alive, image.find("tacticalentity(") == 0],
        [1, false, true], "[portraits, the living one's, procedural]");
});

test("the undead a tome raises share its row, a portrait each", function (t) {
    ::Tales.toughen();
    local out = t.state.out <- {};
    yield t.battle({entities = ::Tales.thugs(1), player = ::Tales.scripted([function (t) {
        local out = t.state.out, b = bro();
        local tome = out.tome <- collar(::Const.Companions.TypeList.TomeReanimation, 100);
        ::Tales.equip(b, tome);
        local raise = b.getSkills().getSkillByID("actives.raise_companion");
        local tiles = [];
        for (local i = 0; i < 2; i++) {
            local tile = ::Tales.freeNear(b);
            tiles.push(tile);
            thugAt(tile).kill(b, ::Tales.attack(b));
            raise.onUse(b, tile);
        }
        out.raised <- [];
        foreach (tile in tiles) out.raised.push(tile.getEntity().getImagePath());
        out.rows <- rows();
    }], bro)});

    local out = t.state.out;
    t.eq(out.rows.len(), 1, "one row for the tome");
    local row = out.rows[0];
    t.eq([row.name, row.isDead, row.acImages], [name(out.tome), false, out.raised],
        "[name, dead, portraits]");
});

// All the cases on one screen: a wardog leveled up, a tome's undead, a wardog dead and a collar
// leveled up on the leash
local Screen = {};
local screenSteps = [
    function (t) {
        local dog = unleashed(t.roster()[0], collar(::Const.Companions.TypeList.Wardog, 1));
        local thug = thugAt(::Tales.freeNear(dog));
        t.rolls([1], {range = [1, 100]});
        ::Tales.attack(dog).attackEntity(dog, thug);
        Screen.thug <- thug;
        Screen.dog <- dog;
    }
    ::Tales.wait(60)
    function (t) {
        local bros = t.roster();
        Screen.thug.kill(Screen.dog, ::Tales.attack(Screen.dog));
        delete Screen.thug;
        delete Screen.dog;

        ::Tales.equip(bros[1], collar(::Const.Companions.TypeList.TomeReanimation, 100));
        local raise = bros[1].getSkills().getSkillByID("actives.raise_companion");
        for (local i = 0; i < 3; i++) {
            local tile = ::Tales.freeNear(bros[1]);
            thugAt(tile).kill(bros[1], ::Tales.attack(bros[1]));
            raise.onUse(bros[1], tile);
        }

        unleashed(bros[2], collar(::Const.Companions.TypeList.Warhound, 100)).kill(null, null);
        Screen.leashed <- collar(::Const.Companions.TypeList.Wardog, 1);
        ::Tales.equip(bros[3], Screen.leashed);
        thugAt(::Tales.freeNear(bros[3])).kill(bros[3], ::Tales.attack(bros[3]));

        // A brother levels up as the battle ends, the screen opens before it
        bros[0].addXP(::Const.LevelXP[bros[0].getLevel()], false);
        bros[0].updateLevel();
        ::Tactical.CombatResultRoster <- bros;
        ::Tactical.State.m.TacticalCombatResultScreen.show();
    }
    @(t) t.js("$('.statistic-container').length == 8"
        + " && !$('.tactical-combat-result-screen').is(':animated')") == true
    ::Tales.wait(90)
    function (t) {
        // Per companion row: [name, portraits, level-up overlays, overlays below, name fits]
        Screen.rows <- t.js("$('.statistic-container').slice(4).map(function () {"
            + " var l = $(this).find('.column.is-left'), n = $(this).find('.name')[0];"
            + " return [[$(n).text(), l.children('img').length,"
            + " l.find('.levelup-overlays-container img').length,"
            + " l.find('.overlays-container img').length,"
            + " n.scrollWidth <= n.clientWidth]]; }).get()");
        Screen.bro <- t.js("$('.statistic-container:eq(0) .levelup-overlays-container img').length");
        Screen.shot <- t.shot("ac_results");
        t.hover(".statistic-container:eq(4) .overlays-container img:last");
    }
    @(t) t.js("$('.tooltip-module').hasClass('display-block')") == true
    ::Tales.wait(30)
    function (t) {
        Screen.tooltip <- t.js("$('.tooltip-module').find('.title, .text')"
            + ".map(function () { return $(this).text(); }).get()");
        Screen.tooltipShot <- t.shot("ac_results_tooltip");
        t.unhover(".statistic-container:eq(4) .overlays-container img:last");
        Screen.titles <- [];
    }
];
// The titles of the tooltips every companion row shows alike
foreach (at in [".column.is-left > img:first", ".value-container:eq(0)", ".value-container:eq(1)",
    ".value-container:eq(2)", ".value-container:eq(3)"]) {
    local target = ".statistic-container:eq(4) " + at;
    screenSteps.extend([
        @(t) t.js("$('.tooltip-module').hasClass('display-block')") == false
        @(t) t.hover(target)
        // Not a fixed wait: Nested Tooltips lock one hovered for a second
        @(t) t.js("$('.tooltip-module.display-block').css('opacity') > 0.95") == true
        function (t) {
            Screen.titles.push(t.js("$('.tooltip-module.display-block .title').first().text()"));
            Screen.lines <- t.js("$('.tooltip-module.display-block .text').length");
            Screen.numberShot <- t.shot("ac_results_number_tooltip");
            t.unhover(target);
        }
    ]);
}
screenSteps.push(@(t) ::Tactical.State.m.TacticalCombatResultScreen.hide());

test("the screen: portraits, level up, quirk and attribute icons, their tooltip", {needs = ["ui"]},
function (t) {
    ::Tales.hireTough();
    ::Tales.toughen();
    yield t.battle({entities = ::Tales.thugs(1), player = ::Tales.scripted(screenSteps, bro)});
    t.probe("shots", [Screen.shot, Screen.tooltipShot, Screen.numberShot]);
    local rows = Screen.rows;
    t.eq(rows.len(), 4, "four companion rows");
    t.eq(Screen.bro, 1, "a brother's level up, as a companion's");
    t.eq([rows[0][1], rows[1][1], rows[2][1], rows[3][1]], [1, 3, 1, 1],
        "portraits: [wardog, tome, dead, leashed]");
    // The level up above, a quirk and the attributes below; the tome levels from the brothers' kills
    t.eq([rows[0][2], rows[1][2], rows[2][2], rows[3][2]], [1, 1, 0, 1], "level-up overlays");
    t.eq([rows[0][3], rows[1][3], rows[2][3], rows[3][3]], [2, 2, 0, 2], "overlays below");
    t.eq([rows[0][4], rows[1][4], rows[2][4], rows[3][4]], [true, true, true, true],
        "names fit, a long one wrapped");
    t.eq(Screen.tooltip[0], "Attributes Raised", "the arrow's tooltip");
    t.eq(Screen.tooltip.len(), 4, "three attributes raised");
    t.eq(Screen.titles, [rows[0][0] + "'s Collar (100%)", "Kills", "Damage Dealt",
        "Experience Gained", "Damage Received"], "tooltips of the portrait and the numbers");
    t.eq(Screen.lines, 2, "the damage received, to hitpoints and to armor");
});

local function stubBrushes(_item) {
    local stub = ::Const.Companions.Results.Records["ac." + _item.getInstanceID()].Actors[0].Stub;
    local ret = [];
    foreach (name in ["body0", "body1", "armor0", "head0", "head_frenzy0"])
        if (stub.hasSprite(name)) ret.push(stub.getSprite(name).getBrush().Name);
    return ret;
}

test("a dead companion's portrait is its corpse, as its own onDeath() lays it", function (t) {
    ::Tales.toughen();
    local out = t.state.out <- {};
    yield t.battle({entities = ::Tales.thugs(1), player = ::Tales.scripted([function (t) {
        local out = t.state.out, bros = t.roster();
        out.brushes <- [];
        out.expected <- [];
        local types = [::Const.Companions.TypeList.Wardog, ::Const.Companions.TypeList.Snake,
            ::Const.Companions.TypeList.Direwolf];
        foreach (i, type in types) {
            local item = collar(type, 100);
            local beast = unleashed(bros[i], item);
            local body = beast.getSprite("body").getBrush().Name;
            local head = beast.hasSprite("head") ? beast.getSprite("head").getBrush().Name : null;
            out.expected.push(i == 0 ? [body + "_dead", head + "_dead"]
                : i == 1 ? ["bust_snake_body_0" + beast.m.Variant + "_dead",
                    "bust_snake_body_0" + beast.m.Variant + "_head_dead"]
                : ["bust_direwolf_01_body_dead", head + "_dead"]);
            beast.kill(null, null);
            out.brushes.push(stubBrushes(item));
        }
    }], bro)});
    t.eq(t.state.out.brushes, t.state.out.expected, "corpse layers: [wardog, snake, direwolf]");
});

test("a companion killed for good goes into the obituary", function (t) {
    ::Tales.toughen();
    local out = t.state.out <- {};
    yield t.battle({entities = ::Tales.thugs(1), player = ::Tales.scripted([function (t) {
        local out = t.state.out;
        local item = out.item <- collar(::Const.Companions.TypeList.Wardog, 100);
        local dog = unleashed(bro(), item);
        thugAt(::Tales.freeNear(dog)).kill(dog, ::Tales.attack(dog));
        local thug = thugAt(::Tales.freeNear(dog));
        out.killer <- thug.getKilledName();
        dog.setHitpoints(1);
        t.rolls([1], {range = [1, 100]});
        ::Tales.attack(thug).attackEntity(thug, dog);
    }, ::Tales.wait(60)], bro)});

    local out = t.state.out, fallen = ::World.Statistics.getFallen()[0];
    t.eq([fallen.Name, fallen.TimeWithCompany, fallen.Kills, fallen.Battles, fallen.Expendable],
        [name(out.item), 1, 1, 1, false], "[name, days, kills, battles, expendable]");
    local by = " by " + out.killer, killed = fallen.KilledBy;
    t.eq(killed.slice(killed.len() - by.len()), by, "killed by the thug");
});
