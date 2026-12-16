// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_autopilot_new@dev mod_ap_probe stdlib@dev
// include: lib/helpers.nut

// A reach-2 bro (Wendel, pike) on Autopilot, Bertel in front of him toward thugs rooted 6 tiles off, Torkel in reserve.

local function tilesAt(_home, _dist) {
    local seen = {}, front = [_home];
    seen[_home.ID] <- true;
    for (local d = 0; d < _dist; d++) {
        local next = [];
        foreach (tile in front)
            foreach (a in ::std.Tile.iterAdjacent(tile))
                if (!(a.ID in seen)) { seen[a.ID] <- true; next.push(a); }
        front = next;
    }
    return front.filter(@(_, x) x.IsEmpty);
}

// Wendel's nearest distance to a thug goes to s.start when set up and s.least over 3 rounds
local function behindBertel(s, _fleeing, _lute = false) {
    ::Tales.toughen(null, true);
    ::APT.probeReset();
    ::Tales.byName("Torkel").setPlaceInFormation(19);
    local wendel = ::Tales.byName("Wendel"), bertel = ::Tales.byName("Bertel");
    ::Tales.equip(wendel, "scripts/items/weapons/pike");
    wendel.getItems().unequip(wendel.getItems().getItemAtSlot(::Const.ItemSlot.Offhand));
    if (_lute) {
        ::Tales.equip(bertel, "scripts/items/weapons/lute");
        bertel.getBaseProperties().Initiative = 300;
    } else bertel.m._isIgnored <- true;
    s.restore <- ::Tales.tolerateRfAI();
    local nearest = @() ::Tales.hostiles().map(@(h) h.getTile().getDistanceTo(wendel.getTile()))
        .reduce(@(a, b) a < b ? a : b);
    return ::APT.pilot({
        before = [function (_e, t) {
            local nav = ::Tactical.getNavigator(), home = wendel.getTile();
            local far = tilesAt(home, 6);
            foreach (i, h in ::Tales.hostiles()) {
                nav.teleport(h, far[i], null, null, false);
                h.getSkills().add(::new("scripts/skills/effects/rooted_effect"));
            }
            local front = null;
            foreach (a in ::std.Tile.iterAdjacent(home))
                if ((a.IsEmpty || a.getEntity() == bertel)
                    && (front == null || a.getDistanceTo(far[0]) < front.getDistanceTo(far[0]))) front = a;
            if (bertel.getTile().ID != front.ID) nav.teleport(bertel, front, null, null, false);
        }, function (_e, t) {
            if (nearest() < 6) return false;
            s.start <- nearest();
            s.least <- s.start;
        }],
        each = function (_st, t) {
            if (_fleeing) bertel.setMoraleState(::Const.MoraleState.Fleeing);
            local d = nearest();
            if (d < s.least) s.least = d;
            if (::Time.getRound() > 3) ::Tales.killAll();
        }});
}

local function report(t, p) {
    t.state.restore();
    t.probe("Wendel's picks", ::APT.autoBehaviors("Wendel").map(@(b) [b.round, b.what]));
    t.eq(p.st.stuck, [], "no stuck turn");
}

test("a fleeing ally in front of a reach-2 bro: he advances on the foes, not stays behind him", function (t) {
    local p = behindBertel(t.state, true);
    yield t.battle({entities = ::Tales.thugs(2), player = p.fn, maxFrames = 30000});
    report(t, p);
    t.eq([t.state.start, t.state.least <= 3], [6, true], "Wendel came within 3 tiles of a thug");
});

test("a minstrel with a lute in front of a reach-2 bro: he advances on the foes, not stays behind him", function (t) {
    local p = behindBertel(t.state, false, true);
    yield t.battle({entities = ::Tales.thugs(2), player = p.fn, maxFrames = 30000});
    report(t, p);
    t.eq([t.state.start, t.state.least <= 3], [6, true], "Wendel came within 3 tiles of a thug");
});

test("control: a steady ally in front, he keeps the spot behind him", function (t) {
    local p = behindBertel(t.state, false);
    yield t.battle({entities = ::Tales.thugs(2), player = p.fn, maxFrames = 30000});
    report(t, p);
    t.eq([t.state.start, t.state.least], [6, 6], "Wendel stayed behind Bertel");
});
