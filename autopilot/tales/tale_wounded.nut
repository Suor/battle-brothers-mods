// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_autopilot_new@dev mod_ap_probe stdlib@dev
// include: lib/helpers.nut

// Badly wounded bros are careful: they don't approach enemies while others can hold the front.

local function chose(_who, _what) {
    return ::APT.autoBehaviors(_who).filter(@(_, b) b.what == _what).len() > 0;
}
// Down to _hp of his HP with no helmet and body armor: his staying power is his HP alone.
local function wound(_bro, _hp = 0.2) {
    local items = _bro.getItems();
    foreach (slot in [::Const.ItemSlot.Head, ::Const.ItemSlot.Body]) {
        local item = items.getItemAtSlot(slot);
        if (item != null) items.unequip(item);
    }
    _bro.setHitpoints((_bro.getHitpointsMax() * _hp).tointeger());
}
// An `each` of ::APT.pilot: t.state.first[name] is whether he was careful at his first AI evaluation,
// t.state.careful[name] whether ever.
local function watchCareful(_st, t) {
    if (!("first" in t.state)) { t.state.first <- {}; t.state.careful <- {}; }
    foreach (bro in ::APT.company()) {
        if (!::Autopilot.isUnderAIControl(bro) || !("careful" in bro.m._autopilot)) continue;
        local name = bro.getName(), careful = bro.m._autopilot.careful;
        if (!(name in t.state.first)) t.state.first[name] <- careful;
        if (careful) t.state.careful[name] <- true;
    }
}
// Not toughened, down to a few HP with his helmet whole and his body armor gone, as a bro the foes chopped at
local function battered(_bro) {
    local b = _bro.getBaseProperties();
    b.Hitpoints -= 200;
    _bro.getSkills().update();
    ::Tales.equip(_bro, "scripts/items/armor/padded_leather");
    ::Tales.equip(_bro, "scripts/items/helmets/nasal_helmet");
    _bro.getItems().getItemAtSlot(::Const.ItemSlot.Body).setCondition(0);
    _bro.setHitpoints(::Math.max(1, (_bro.getHitpointsMax() * 0.06).tointeger()));
}
local function wasCareful(t, _name) {
    return "careful" in t.state && _name in t.state.careful;
}
local function playSafe(_value) {
    ::Autopilot.msu.ModSettings.getSetting("playSafe").set(_value, false, false);
}

local function woundedMelee(t, _wound = wound) {
    ::Tales.toughen(null, true);
    ::APT.probeReset();
    _wound(::Tales.byName("Bertel"));
    local p = ::APT.pilot({each = watchCareful});
    return t.battle({entities = ::Tales.thugs(3), player = p.fn, maxFrames = 30000});
}

test("a wounded melee bro stays back while healthy allies fight", function (t) {
    yield woundedMelee(t);
    t.eq([t.state.first.Bertel, chose("Bertel", "ai_engage_melee"), chose("Wendel", "ai_engage_melee")],
         [true, false, true], "Bertel careful and not engaging, Wendel engaging");
    t.eq(t.result.survivors.enemies, 0, "company wins");
});

test("a battered bro with his helmet whole stays back while healthy allies fight", function (t) {
    yield woundedMelee(t, battered);
    local bertel = ::Tales.byName("Bertel");
    t.probe("Bertel's HP, head, body", [bertel.getHitpoints(), bertel.getHitpointsMax(),
        bertel.getArmor(::Const.BodyPart.Head), bertel.getArmorMax(::Const.BodyPart.Head),
        bertel.getArmor(::Const.BodyPart.Body), bertel.getArmorMax(::Const.BodyPart.Body)]);
    t.eq([t.state.first.Bertel, chose("Bertel", "ai_engage_melee")], [true, false], "Bertel careful and not engaging");
    t.eq(t.result.survivors.enemies, 0, "company wins");
});

test("play safe off: the same wounded bro engages", function (t) {
    playSafe(false);
    yield woundedMelee(t);
    playSafe(true);
    t.eq([wasCareful(t, "Bertel"), chose("Bertel", "ai_engage_melee")], [false, true], "Bertel engages");
});

test("the last bro standing still fights", {needs = ["map"]}, function (t) {
    ::Tales.toughen(null, true);
    ::APT.probeReset();
    ::Tales.byName("Torkel").setPlaceInFormation(18);
    ::Tales.byName("Wendel").setPlaceInFormation(19);
    wound(::Tales.byName("Bertel"));
    local p = ::APT.pilot({each = watchCareful});
    yield t.battle({entities = ::Tales.thugs(1), player = p.fn, maxFrames = 30000});
    t.eq(chose("Bertel", "ai_engage_melee"), true, "engages a foe holding his ground");
    t.eq(t.result.survivors.enemies, 0, "Bertel wins");
});

test("all bros wounded: they fight a foe holding his ground", function (t) {
    ::Tales.toughen(null, true);
    ::APT.probeReset();
    local names = [];
    foreach (bro in ::World.getPlayerRoster().getAll()) { wound(bro); names.push(bro.getName()); }
    local p = ::APT.pilot({each = watchCareful});
    yield t.battle({entities = ::Tales.thugs(1), player = p.fn, maxFrames = 30000});
    t.eq(t.result.survivors.enemies, 0, "company wins");
});

// Three thugs rooted 7 tiles away
local function farFoes(t) {
    local p = ::APT.pilot({
        before = function (_e, t) {
            local nav = ::Tactical.getNavigator(), far = [];
            local home = ::Tales.byName("Bertel").getTile();
            for (local x = 0; x < 32; x++)
                for (local y = 0; y < 32; y++) {
                    local tile = ::Tactical.getTileSquare(x, y);
                    if (tile.IsEmpty && tile.getDistanceTo(home) == 7) far.push(tile);
                }
            foreach (i, h in ::Tales.hostiles()) {
                nav.teleport(h, far[i * 3], null, null, false);
                h.getSkills().add(::new("scripts/skills/effects/rooted_effect"));
            }
        },
        each = function (_st, t) {
            watchCareful(_st, t);
            if (::Time.getRound() > 6) ::Tales.killAll();
        }});
    return t.battle({entities = ::Tales.thugs(3), player = p.fn, maxFrames = 30000});
}

test("all bros wounded, the foes can't come: they wait a round, then attack", function (t) {
    ::Tales.toughen(null, true);
    ::APT.probeReset();
    foreach (bro in t.roster()) wound(bro);
    yield farFoes(t);
    local walks = ::APT.autoBehaviors("Bertel").filter(@(_, b) b.what == "ai_engage_melee");
    t.probe("Bertel", ::APT.autoBehaviors("Bertel").map(@(b) [b.round, b.what]));
    t.eq([t.state.first.Bertel, walks.len() > 0 ? walks[0].round : null], [true, 2],
         "careful at first, the round he goes for the foes");
});

// Torkel with an empty quiver and a sword in the bag
local function noArrows() {
    ::APT.emptyQuiverArcher(["scripts/items/weapons/arming_sword"]);
}
local function firstWalk(_who) {
    local walks = ::APT.autoBehaviors(_who).filter(@(_, b) b.what == "ai_engage_melee");
    return walks.len() > 0 ? walks[0].round : null;
}

test("an archer out of arrows is no line: he and the wounded wait a round, then attack",
        function (t) {
    ::Tales.toughen(null, true);
    ::APT.probeReset();
    foreach (name in ["Bertel", "Wendel"]) wound(::Tales.byName(name));
    noArrows();
    yield farFoes(t);
    t.probe("Torkel", ::APT.autoBehaviors("Torkel").map(@(b) [b.round, b.what]));
    t.eq([t.state.first.Bertel, firstWalk("Bertel"), firstWalk("Torkel")], [true, 2, 2],
         "Bertel careful at first, the rounds Bertel and Torkel go for the foes");
});

test("an archer out of arrows stays back while a fit bro fights", function (t) {
    ::Tales.toughen(null, true);
    ::APT.probeReset();
    wound(::Tales.byName("Bertel"));
    noArrows();
    yield farFoes(t);
    t.eq([firstWalk("Wendel") != null, firstWalk("Bertel"), firstWalk("Torkel")],
         [true, null, null], "Wendel goes for the foes, Bertel and Torkel don't");
});

test("only an archer and a minstrel are fit: the wounded melee bro waits for the foe, then fights", function (t) {
    ::Tales.toughen(null, true);
    ::APT.probeReset();
    ::Tales.equip(::Tales.byName("Wendel"), "scripts/items/weapons/hunting_bow");
    ::Tales.equip(::Tales.byName("Wendel"), "scripts/items/ammo/quiver_of_arrows");
    ::Tales.equip(::Tales.byName("Torkel"), "scripts/items/weapons/lute");
    // Nothing to switch to: a minstrel with a knife at hand would hold the line
    foreach (name in ["Wendel", "Torkel"]) {
        local items = ::Tales.byName(name).getItems();
        foreach (item in items.getAllItemsAtSlot(::Const.ItemSlot.Bag)) items.removeFromBag(item);
    }
    wound(::Tales.byName("Bertel"));
    // Sturdy: the archer's shots don't finish him before he reaches Bertel
    local sturdy = function (_e, t) {
        foreach (h in ::Tales.hostiles()) {
            h.getBaseProperties().Hitpoints += 300;
            h.getSkills().update();
            h.setHitpoints(h.getHitpointsMax());
        }
    };
    local p = ::APT.pilot({before = sturdy, each = watchCareful});
    yield t.battle({entities = ::Tales.thugs(1), player = p.fn, maxFrames = 30000});
    t.eq([t.state.first.Bertel, chose("Bertel", "ai_attack_default")], [true, true], "waits for the foe, then fights");
});

test("a scratched bro in full armor counts as fine", function (t) {
    ::Tales.toughen(null, true);
    ::APT.probeReset();
    local bertel = ::Tales.byName("Bertel");
    ::Tales.equip(bertel, "scripts/items/armor/coat_of_plates");
    ::Tales.equip(bertel, "scripts/items/helmets/full_helm");
    bertel.setHitpoints((bertel.getHitpointsMax() * 0.6).tointeger());
    local p = ::APT.pilot({each = watchCareful});
    yield t.battle({entities = ::Tales.thugs(3), player = p.fn, maxFrames = 30000});
    t.eq([t.state.first.Bertel, chose("Bertel", "ai_engage_melee")], [false, true], "not careful, engages");
    t.eq(t.result.survivors.enemies, 0, "company wins");
});

test("a wounded bro behind a fit one keeps out of the foes' reach",
     {needs = ["map"]}, function (t) {
    ::Tales.toughen(null, true);
    wound(::Tales.byName("Bertel"));
    yield ::APT.behindLine(t, "Bertel");
    t.probe("turn ends", t.state.ends);
    t.probe("Bertel's picks", ::APT.autoBehaviors("Bertel").map(@(b) [b.round, b.what]));
    t.eq([chose("Bertel", "ai_keep_safe"), t.state.ends.filter(@(_, e) e[1] > 0)], [true, []],
         "steps back, no turn ends within a foe's reach");
    t.eq([chose("Wendel", "ai_engage_melee"), chose("Wendel", "ai_keep_safe")], [true, false],
         "fit Wendel engages, not keeps safe");
    t.eq(t.result.survivors.enemies, 0, "company wins");
});

test("a battered bro with his helmet whole keeps out of the foes' reach behind a fit one",
     {needs = ["map"]}, function (t) {
    ::Tales.toughen(null, true);
    battered(::Tales.byName("Bertel"));
    yield ::APT.behindLine(t, "Bertel");
    t.probe("turn ends", t.state.ends);
    t.probe("Bertel's picks", ::APT.autoBehaviors("Bertel").map(@(b) [b.round, b.what]));
    // Later foes may get round the line
    local reached = t.state.ends.filter(@(_, e) e[0] <= 2 && e[1] > 0);
    t.eq([chose("Bertel", "ai_engage_melee"), chose("Bertel", "ai_keep_safe"), reached],
         [false, true, []], "steps back, no turn ends within a foe's reach");
});
