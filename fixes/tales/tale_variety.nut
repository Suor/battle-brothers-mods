// mode: campaign seed=bbtest-battle fresh=1
// needs: worldgen
// matrix: vanilla, reforged, legends
// mods: mod_fixes@dev mod_msu
//       vanilla,reforged: mod_hooks
//       reforged: mod_reforged
//       legends: mod_legends

local V = @() ::HackFixes.Variety;

// Nothing seen yet, by this or an earlier test
local function forget() {
    local pd = ::HackFixes.msu.PersistentData;
    if (pd.hasFile(V().File)) pd.deleteFile(V().File);
    V().Data = null;
}

local function sorted(_a) {
    _a.sort();
    return _a;
}

test("a town entered remembers its contracts, the file keeps them", function (t) {
    forget();
    yield t.days(3, {quiet = true});
    local town;
    foreach (s in ::World.EntityManager.getSettlements()) if (s.getContracts().len() > 0) { town = s; break; }
    local types = {};
    foreach (c in town.getContracts()) types[c.getType()] <- true;
    town.onEnter();
    local now = V().clock(), expected = {};
    foreach (type, _ in types) expected[type] <- [1, now];
    t.eq(V().data().Contracts, expected);
    V().Data = null;
    t.eq(V().data().Contracts, expected);
});

test("days played add up across campaigns", function (t) {
    forget();
    V().data().Clock = 40;
    ::World.Flags.set("fx_SeenDay", ::World.getTime().Days);
    yield t.days(2, {quiet = true});
    t.eq(V().clock(), 42);
    t.eq(V().clock(), 42);
});

// Ids of the events fired from now on, into the array returned
local function recordFires() {
    local fired = [];
    foreach (e in ::World.Events.m.Events) {
        local fire = e.fire;
        e.fire <- function () {
            fired.push(this.getID());
            return fire();
        }
    }
    return fired;
}

test("an event fired is remembered", function (t) {
    forget();
    local fired = recordFires();
    yield t.days(30, {quiet = true, events = true});
    local seen = [];
    foreach (id, s in V().data().Events) seen.push(id);
    local unique = {};
    foreach (id in fired) unique[id] <- true;
    local ids = [];
    foreach (id, _ in unique) ids.push(id);
    t.ok(ids.len() > 0, "some event fired");
    t.eq(sorted(seen), sorted(ids));
});

test("the longer unseen the heavier, up to thrice", function (t) {
    forget();
    local now = V().clock();
    V().data().Events["event.a"] <- [3, now];
    V().data().Events["event.b"] <- [1, now - 50];
    V().data().Events["event.c"] <- [1, now - 200];
    t.eq([V().mult("Events", "event.a"), V().mult("Events", "event.b"), V().mult("Events", "event.c"),
          V().mult("Events", "event.unseen")], [1.0, 2.0, 3.0, 3.0]);
});

// Scores of _things updated by _update with the same rolls, all seen just now or never
local function scores(_things, _kind, _key, _update) {
    local out = {seen = [], unseen = []};
    foreach (pass in ["seen", "unseen"]) {
        forget();
        local now = V().clock();
        if (pass == "seen") foreach (x in _things) V().data()[_kind][_key(x)] <- [1, now];
        foreach (i, x in _things) {
            ::Math.seedRandom(1000 + i);
            _update(x);
            out[pass].push(x.m.Score);
        }
    }
    return out;
}

test("an event unseen weighs thrice, below the 500 of urgent ones", function (t) {
    local events = ::World.Events.m.Events.filter(@(_, _e) !_e.isSpecial());
    local s = scores(events, "Events", @(_e) _e.getID(), @(_e) _e.update());
    local expected = s.seen.map(@(_s) _s <= 0 || _s >= 500 ? _s : ::Math.min(499, ::Math.round(_s * 3.0)));
    t.ok(s.seen.filter(@(_, _s) _s > 0).len() > 0, "some event scores");
    t.eq(s.unseen, expected);
});

test("a contract unseen weighs thrice and rolls its odds again", function (t) {
    local actions = [], factions = ::World.FactionManager.getFactionsOfType(::Const.FactionType.Settlement);
    foreach (f in factions)
        foreach (a in f.m.Deck)
            if (::IO.scriptFilenameByHash(a.ClassNameHash).find("factions/contracts/") != null) actions.push(a);
    // towns full of contracts offer none: room for one more in each, as they had at the start
    local held = factions.map(@(_f) _f.m.Contracts);
    foreach (f in factions) { f.m.Contracts = []; f.m.LastContractTime = 0; }
    local s = scores(actions, "Contracts", @(_a) V().contractOf(_a), @(_a) _a.update());
    foreach (i, f in factions) f.m.Contracts = held[i];
    local scored = @(_l) _l.filter(@(_, _s) _s > 0).len();
    foreach (i, score in s.seen)
        if (score > 0) t.eq(s.unseen[i], ::Math.round(score * 3.0));
    t.ok(scored(s.unseen) > scored(s.seen), "more contracts offered: " + scored(s.unseen) + " vs " + scored(s.seen));
});
