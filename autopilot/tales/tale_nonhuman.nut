// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_autopilot_new@dev mod_ap_probe mod_nonhuman_recruits stdlib@dev
// include: lib/helpers.nut

// Non-Human Recruits' bros: players in a monster's body, a beast's hands and armor are blocked.

local function fights(_t, _background) {
    ::APT.probeReset();
    ::Tales.toughen(null, true);
    ::Tales.hireTough(_background, 4, "Dorr");
    local p = ::APT.pilot({each = function (_st, t) {
        if (::Time.getRound() > 6) ::Tales.killAll();
    }});
    local b = _t.battle({entities = ::Tales.thugs(4), player = p.fn, maxFrames = 30000});
    local done = b.done;
    b.done = function () {
        done.call(this);
        _t.probe("picks", ::APT.autoBehaviors("Dorr").map(@(b) [b.round, b.what, b.scores]));
        _t.probe("uses", ::APT.autoUses("Dorr").map(@(u) [u.round, u.what]));
        _t.eq(p.st.stuck, [], "no stuck turn");
        _t.ok(::APT.autoUses("Dorr").len() > 0, "he acts");
    };
    return b;
}

foreach (kind in ["unhold", "orc_young", "orc_warrior", "orc_berserker", "nachzehrer"]) {
    local background = "nhr_" + kind + "_background";
    test(kind + " on AI fights, no stuck turn", function (t) { yield fights(t, background); });
}

test("an alp on AI puts foes to sleep", function (t) {
    yield fights(t, "nhr_alp_background");
    t.ok(::APT.autoUses("Dorr").filter(@(_, u) u.what == "actives.sleep").len() > 0, "sleep used");
});

test("a knife next to an unhold: he can't hold it and never goes for it", function (t) {
    ::APT.probeReset();
    ::Tales.toughen(null, true);
    ::Tales.hireTough("nhr_unhold_background", 4, "Dorr");
    local p = ::APT.pilot({
        before = function (_e, t) {
            local dorr = ::Tales.byName("Dorr"), knife = ::new("scripts/items/weapons/knife");
            dorr.getItems().addToBag(knife);
            knife.drop(::Tales.freeNear(dorr));
        },
        each = function (_st, t) {
            if (::Time.getRound() > 3) ::Tales.killAll();
        }});
    yield t.battle({entities = ::Tales.thugs(4), player = p.fn, maxFrames = 30000});
    local picks = ::APT.autoBehaviors("Dorr").map(@(b) b.what);
    t.probe("picks", picks);
    t.ok(picks.len() > 0, "he acts");
    t.eq(picks.filter(@(_, w) w == "autopilot_seek_weapon" || w == "ai_pickup_weapon"), [],
         "goes for the knife");
    t.eq(p.st.stuck, [], "no stuck turn");
});

// A lone foe next to him: his only attack hits in an arc or a line
foreach (kind, attack in {unhold = "actives.sweep", schrat = "actives.uproot"}) {
    local background = "nhr_" + kind + "_background", skill = attack;
    test(kind + " on AI hits a lone foe", function (t) {
        ::APT.probeReset();
        ::Tales.toughen(null, true);
        ::Tales.hireTough(background, 4, "Dorr");
        foreach (bro in t.roster()) if (bro.getName() != "Dorr") bro.m._isIgnored <- true;
        local p = ::APT.pilot({
            before = function (_e, t) {
                local foe = ::Tales.hostiles()[0], dorr = ::Tales.byName("Dorr");
                ::Tactical.getNavigator().teleport(foe, ::Tales.freeNear(dorr), null, null, false);
            },
            each = function (_st, t) {
                if (::Time.getRound() > 3) ::Tales.killAll();
            }});
        yield t.battle({entities = ::Tales.thugs(1), player = p.fn, maxFrames = 30000});
        t.probe("picks", ::APT.autoBehaviors("Dorr").map(@(b) [b.round, b.what, b.scores]));
        t.ok(::APT.autoUses("Dorr").filter(@(_, u) u.what == skill).len() > 0, skill + " used");
        t.eq(p.st.stuck, [], "no stuck turn");
    });
}

// His size is kept in his background, the game's feast asks him for it
test("a nachzehrer on AI feasts on the corpse he stands on", function (t) {
    ::APT.probeReset();
    ::Tales.toughen(null, true);
    ::Tales.hireTough("nhr_nachzehrer_background", 4, "Dorr");
    foreach (bro in t.roster()) if (bro.getName() != "Dorr") bro.m._isIgnored <- true;
    local p = ::APT.pilot({
        before = function (_e, t) {
            ::Tales.hostiles()[0].kill();
            ::Tactical.getNavigator().teleport(::Tales.byName("Dorr"),
                ::Tactical.Entities.getCorpses()[0], null, null, false);
        },
        each = function (_st, t) {
            if (::Time.getRound() > 3) ::Tales.killAll();
        }});
    yield t.battle({entities = ::Tales.thugs(2), player = p.fn, maxFrames = 30000});
    t.probe("picks", ::APT.autoBehaviors("Dorr").map(@(b) [b.round, b.what, b.scores]));
    t.ok(::APT.autoUses("Dorr").filter(@(_, u) u.what == "actives.gruesome_feast").len() > 0,
         "feast used");
    t.eq(p.st.stuck, [], "no stuck turn");
});
