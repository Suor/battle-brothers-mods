// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_autopilot_new@dev mod_ap_probe stdlib@dev
// include: lib/helpers.nut

// Torkel alone, a minstrel with a lute and a dagger in the bag; two thugs rooted 3 tiles off, kills them after round 6.
// Returns the main hands he held, in order.

local function minstrel(t, _adjacent) {
    ::Tales.toughen(null, true);
    ::APT.probeReset();
    local place = 18;
    foreach (bro in t.roster()) if (bro.getName() != "Torkel") bro.setPlaceInFormation(place++);
    local bro = ::Tales.byName("Torkel");
    ::Tales.equip(bro, "scripts/items/weapons/lute");
    ::APT.clearBag(bro);
    t.state.restore <- ::Tales.tolerateRfAI();
    ::APT.bag(bro, "scripts/items/weapons/dagger");
    local held = t.state.held <- [], near = [];
    local p = t.state.p <- ::APT.pilot({
        before = function (_e, t) {
            local nav = ::Tactical.getNavigator(), hs = ::Tales.hostiles(), home = bro.getTile();
            local far = [];
            for (local x = 0; x < 32; x++)
                for (local y = 0; y < 32; y++) {
                    local tile = ::Tactical.getTileSquare(x, y);
                    if (tile.IsEmpty && tile.getDistanceTo(home) == 3) far.push(tile);
                }
            foreach (i, h in hs) {
                h.getSkills().add(::new("scripts/skills/effects/rooted_effect"));
                if (i == 0 && _adjacent) { nav.teleport(h, ::Tales.freeNear(bro), null, null, false); near.push(h); }
                else nav.teleport(h, far[i * 3], null, null, false);
            }
        },
        each = function (_st, t) {
            if (::Time.getRound() > 6) { ::Tales.killAll(); return; }
            local main = bro.getItems().getItemAtSlot(::Const.ItemSlot.Mainhand);
            local id = main == null ? null : main.getID();
            if (held.len() == 0 || held.top() != id) held.push(id);
            // The foe next to him goes away once he has drawn the dagger
            if (id == "weapon.dagger" && near.len() > 0) near.pop().kill(null, null, ::Const.FatalityType.None, true);
        }});
    return t.battle({entities = ::Tales.thugs(3), player = p.fn, maxFrames = 30000});
}

local function report(t) {
    t.state.restore();
    t.probe("Torkel's picks", ::APT.autoBehaviors("Torkel").map(@(b) [b.round, b.what]));
}

test("no foe next to a minstrel: he keeps his lute out", function (t) {
    yield minstrel(t, false);
    report(t);
    t.eq([t.state.held, t.state.p.st.stuck], [["weapon.lute"], []], "the lute all along, no stuck turn");
});

test("a foe next to a minstrel: he draws the dagger, back to the lute once the foe is gone", function (t) {
    yield minstrel(t, true);
    report(t);
    t.eq([t.state.held, t.state.p.st.stuck], [["weapon.lute", "weapon.dagger", "weapon.lute"], []],
        "lute, dagger, lute, no stuck turn");
});

test("a minstrel behind fit bros keeps out of the foes' reach", {needs = ["map"]}, function (t) {
    ::Tales.toughen(null, true);
    local bro = ::Tales.byName("Torkel");
    ::Tales.equip(bro, "scripts/items/weapons/lute");
    ::APT.clearBag(bro);
    yield ::APT.behindLine(t, "Torkel");
    t.probe("turn ends", t.state.ends);
    t.probe("Torkel's picks", ::APT.autoBehaviors("Torkel").map(@(b) [b.round, b.what]));
    local chose = @(_who, _what) ::APT.autoBehaviors(_who).filter(@(_, b) b.what == _what).len() > 0;
    t.eq([chose("Torkel", "ai_keep_safe"), t.state.ends.filter(@(_, e) e[1] > 0)], [true, []],
         "steps back, no turn ends within a foe's reach");
    t.eq([chose("Bertel", "ai_engage_melee"), chose("Bertel", "ai_keep_safe")], [true, false],
         "fit Bertel engages, not keeps safe");
});
