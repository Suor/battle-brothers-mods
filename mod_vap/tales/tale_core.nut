// mode: campaign seed=bbtest-battle fresh=1
// matrix: vanilla, reforged
// mods: mod_vap@dev mod_msu stdlib@dev
//       reforged: mod_reforged

// Veteran Attrs and Perks: extra perk points on the levels set, rolls of 2 for veterans' talents.

local function setting(_name, _value) {
    ::VAP.Mod.ModSettings.getSetting(_name).set(_value);
}

// Perk points a bro gets levelling up to _level above what the game itself gives (Reforged does on
// some veteran levels), all levels at once.
local function levelUp(_bro, _level) {
    local points = @(l) l <= ::Const.XP.MaxLevelWithPerkpoints ? 1 : 0;
    local from = _bro.m.Level, before = _bro.m.PerkPoints;
    _bro.m.XP = ::Const.LevelXP[_level - 1];
    _bro.updateLevel();
    local got = _bro.m.PerkPoints - before;
    foreach (l in [15, 19, 23, 27, 31])
        if (::Hooks.hasMod("mod_reforged") && l > from && l <= _level) got--;
    for (local l = from + 1; l <= _level; l++) got -= points(l);
    return got;
}

test("a veteran gets a perk point on each level of the preset, once; kept by a load", function (t) {
    local bro = t.roster()[0];
    levelUp(bro, 11);
    t.eq([12, 13, 14, 15, 16, 17].map(@(l) levelUp(bro, l)), [0, 1, 0, 0, 1, 0], "12 to 17 by one");
    t.eq(levelUp(bro, 25), 2, "17 to 25 at once: 20 and 25");
    bro.updateLevel();
    local points = bro.m.PerkPoints, name = bro.getName();
    t.save("vap");
    yield t.load("vap");
    local loaded = t.roster().filter(@(_, b) b.getName() == name)[0];
    t.eq([loaded.m.Level, loaded.m.PerkPoints], [25, points], "level and perk points after a load");
    t.eq(levelUp(loaded, 31), 1, "25 to 31 after it");
});

test("every nth level, none", function (t) {
    setting("PerksMode", "every nth");
    local bro = t.roster()[1];
    levelUp(bro, 11);
    t.eq([12, 13, 14, 15].map(@(l) levelUp(bro, l)), [0, 1, 0, 1], "every 2nd after 11");
    setting("PerksMode", "none");
    t.eq(levelUp(bro, 31), 0, "none");
    setting("PerksMode", "preset");
});

test("a hired veteran gets the perks of his levels, once", function (t) {
    local bro = ::World.getPlayerRoster().create("scripts/entity/tactical/player");
    bro.setStartValuesEx(["farmhand_background"]);
    bro.m.Level = 16;
    local before = bro.m.PerkPoints;
    bro.onHired();
    t.eq(bro.m.PerkPoints - before, 2, "13 and 16");
});

test("origins' bros get the perks of their levels, once", function (t) {
    local roster = ::World.getPlayerRoster(), got = {}, want = {};
    foreach (file in ["lone_wolf", "raiders", "gladiators", "beast_hunters"]) {
        local origin = ::new("scripts/scenarios/world/" + file + "_scenario");
        foreach (mode in ["none", "preset"]) {
            foreach (bro in roster.getAll()) roster.remove(bro);
            ::World.Assets.getStash().clear();
            setting("PerksMode", mode);
            setting("PerksPreset", "1 2 3 4");
            ::Math.seedRandom(7);
            origin.onSpawnAssets();
            (mode == "none" ? want : got)[file] <- roster.getAll().map(function (b) {
                // the 1st level comes with no perk
                return b.m.PerkPoints + (mode == "none" ? ::Math.min(b.m.Level, 4) - 1 : 0);
            });
        }
    }
    setting("PerksPreset", "13, 16, 20, 25, 31");
    t.eq(got, want, "perk points");
});

test("a veteran's talents sometimes give 2, never rolled anew", function (t) {
    local bro = t.roster()[0];
    bro.m.Talents = [3, 0, 0, 0, 0, 0, 0, 0];
    local max = 0, other = 0;
    for (local i = 0; i < 200; i++) {
        bro.m.Attributes = array(::Const.Attributes.COUNT).map(@(_) []);
        local v = bro.getAttributeLevelUpValues();
        t.eq(bro.getAttributeLevelUpValues().hitpointsIncrease, v.hitpointsIncrease, "asked twice");
        max = ::Math.max(max, v.hitpointsIncrease);
        other = ::Math.max(other, v.braveryIncrease);
    }
    t.eq([max, other], [2, 1], "best rolls with 3 stars and none");
});
