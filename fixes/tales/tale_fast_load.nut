// mode: campaign
// matrix: vanilla, reforged, legends
// mods: mod_fixes@dev mod_hooks mod_msu
//       reforged: mod_reforged
//       legends: mod_legends

// While a campaign loads men are updated once, not by each skill and item

local function numbers(_bro) {
    local p = _bro.getCurrentProperties(), ret = {};
    foreach (k, v in p)
        if (["integer", "float", "bool"].find(typeof v) != null) ret[k] <- v;
    ret.hp <- _bro.getHitpoints();
    ret.ap <- _bro.getActionPoints();
    ret.fatigue <- _bro.getFatigue();
    ret.skills <- _bro.getSkills().m.Skills.map(@(s) s.getID());
    ret.skills.sort();
    return ret;
}

local function men() {
    local ret = clone ::World.getPlayerRoster().getAll();
    foreach (f in ::World.FactionManager.getFactions())
        if (f != null) ret.extend(f.getRoster().getAll());
    return ret;
}

test("men are the same after a load", function (t) {
    local was = men().map(numbers);
    t.ok(was.len() > ::World.getPlayerRoster().getSize(), "councilmen too");
    t.save("men");
    yield t.load("men");
    t.eq(men().map(numbers), was);
});

test("and need no update more", function (t) {
    t.save("men");
    yield t.load("men");
    local was = men().map(numbers);
    foreach (man in men()) man.getSkills().update();
    t.eq(men().map(numbers), was);
});

test("men of a load broken by an error are updated after it", function (t) {
    local load = ::World.load, man = null, was = null, mid = null;
    ::World.load = function (_name) {
        man = ::World.getTemporaryRoster().create("scripts/entity/tactical/player");
        was = man.getCurrentProperties().MeleeSkill;
        man.getBaseProperties().MeleeSkill = 77;
        man.getSkills().update();
        mid = man.getCurrentProperties().MeleeSkill;
        throw "broken";
    }
    ::World.State.m.CampaignLoadTime = -10.0;
    local error = null;
    try { ::World.State.loadCampaign("men"); } catch (e) { error = e; }
    ::World.load = load;
    t.eq(error, "broken");
    t.eq(mid, was, "put off while loading");

    yield t.frames(1);
    man.getSkills().update();
    t.eq(man.getCurrentProperties().MeleeSkill, 77);
});
