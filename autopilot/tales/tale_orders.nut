// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_autopilot_new@dev mod_ap_probe stdlib@dev
// include: lib/helpers.nut

// The company falls back before foes who come and meets them in a line.

local S = {order = null, seen = null};
local company = @() ["Bertel", "Torkel", "Wendel"].map(@(n) ::Tales.byName(n));
local order = @() ::std.Table.get(::Tactical.State.m, "autopilot_Order");
local toFoes = @(_tile) ::Tales.hostiles().map(@(f) f.getTile().getDistanceTo(_tile))
    .reduce(@(a, b) ::Math.min(a, b));
local dead = @(_n) array(_n).map(@(_) ::Tales.unit("SkeletonLight", "enemies/skeleton_light", 2));

// Raises the tiles we start on, or none, over the rest
local function level(_up) {
    for (local x = 0; x < 32; x++) for (local y = 0; y < 32; y++) {
        local tile = ::Tactical.getTileSquare(x, y);
        tile.Level = _up && ::std.Array.any(company(),
            @(b) b.getTile().getDistanceTo(tile) <= 1) ? 1 : 0;
    }
}
local function battle(t, _foes, _opts) {
    if (!("before" in _opts)) _opts.before <- @(_e, t) level(false);
    ::Tales.toughen(null, true);
    S.order = S.seen = null;
    local p = t.state.p <- ::APT.pilot(_opts);
    return t.battle({entities = _foes, player = p.fn, maxFrames = 30000, seed = 7,
        terrain = "tactical.plains", enemyAttacks = !("setup" in _opts),
        setup = ::std.Table.get(_opts, "setup")});
}
// Stops at the order: whether it is given and how far back it sends each
local function given(t, _foes, _opts = {}) {
    _opts.each <- function (_st, t) {
        if (order() == null || S.order != null) return;
        S.order = clone order();
        S.seen = !S.order.active ? null : company().map(function (b) {
            local place = S.order.places[b.getID()];
            return [toFoes(place) - toFoes(b.getTile()), place.Level];
        });
        ::Tales.killAll();
    };
    return battle(t, _foes, _opts);
}

test("falls back before ancient dead and meets them in a line", {needs = ["map"]}, function (t) {
    yield battle(t, dead(3), {each = function (_st, t) {
        local all = company();
        if (S.order == null && order() != null) {
            S.order = clone order();
            t.state.back <- all.map(@(b)
                toFoes(S.order.places[b.getID()]) - toFoes(b.getTile()));
        }
        if (S.seen == null && ::std.Array.any(all, @(b) ::Autopilot.isEngaged(b)))
            S.seen = all.map(@(b) all.filter(@(_, a) a.getID() != b.getID())
                .map(@(a) a.getTile().getDistanceTo(b.getTile()))
                .reduce(@(a, b) ::Math.min(a, b)));
        if (S.seen != null || ::Time.getRound() > 6) ::Tales.killAll();
    }});
    t.eq(t.state.p.st.stuck, [], "no stuck turn");
    t.eq(t.state.back.map(@(d) d > 0), [true, true, true], "places further from foes");
    t.eq(S.seen, [1, 1, 1], "shoulder to shoulder as the lines meet");
});

test("falls back when most foes are ancient dead", {needs = ["map"]}, function (t) {
    local foes = dead(2);
    foes.extend(::Tales.thugs(1));
    yield given(t, foes);
    t.eq(S.order.active, true, "the order is given");
});

test("has no order when half the foes are others", {needs = ["map"]}, function (t) {
    local foes = dead(1);
    foes.extend(::Tales.thugs(1));
    yield given(t, foes);
    t.eq(S.order.active, false, "the order is given");
});

test("doesn't wait for foes led by a necromancer", {needs = ["map"]}, function (t) {
    local foes = dead(2);
    foes.push(::Tales.unit("Necromancer", "enemies/necromancer", 2));
    yield given(t, foes);
    t.eq(S.order.active, false, "the order is given");
});

test("doesn't wait for foes who shoot more", {needs = ["map"]}, function (t) {
    local foes = dead(3);
    foes.extend(array(2).map(@(_)
        ::Tales.unit("BanditMarksman", "enemies/bandit_marksman", 2)));
    yield given(t, foes);
    t.eq(S.order.active, false, "the order is given");
});

test("doesn't wait for foes in a camp", {needs = ["map"]}, function (t) {
    yield given(t, dead(2), {setup = function (_p) {
        local place = clone ::Const.Tactical.LocationTemplate;
        place.Template = ["tactical.human_camp", null];
        place.Fortification = ::Const.Tactical.FortificationType.Palisade;
        place.OwnedByFaction = _p.Entities[0].Faction;
        _p.LocationTemplate = place;
        _p.IsAttackingLocation = true;
        _p.CombatID = "LocationBattle";
    }});
    t.eq(S.order.active, false, "the order is given");
});

test("waits on the height it starts on", {needs = ["map"]}, function (t) {
    yield given(t, dead(3), {before = @(_e, t) level(true)});
    t.eq(S.seen, [[0, 1], [0, 1], [0, 1]], "steps back and the level of places");
});

test("one man on autopilot isn't ordered about", {needs = ["map"]}, function (t) {
    yield battle(t, dead(3), {press = false,
        before = @(_e, t) ::Tactical.TurnSequenceBar.onAIOneButtonPressed(),
        each = function (_st, t) {
            if (S.seen != null || ::Time.getRound() < 2) return;
            S.seen = [company().filter(@(_, b) ::Autopilot.isUnderAIControl(b)).len(), order()];
            ::Tales.killAll();
        }});
    t.eq(S.seen, [1, null], "men on autopilot, the order");
});

test("the order doesn't come back after autopilot is canceled", {needs = ["map"]}, function (t) {
    yield battle(t, dead(3), {each = function (_st, t) {
        local bar = ::Tactical.TurnSequenceBar;
        if (S.seen != null || order() == null) return;
        if (S.order == null) {
            S.order = clone order();
            bar.onCancelButtonPressed();
        }
        if (bar.m.IsOnAI || bar.m.CancelPending) return;
        foreach (b in company()) b.enableAIControl();
        S.seen = company().map(@(b) ::Autopilot.placeOf(b));
        ::Tales.killAll();
    }});
    t.eq(S.order.active, true, "the order was given");
    t.eq(S.seen, [null, null, null], "places once on autopilot again");
});
