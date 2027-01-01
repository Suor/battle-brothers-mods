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
