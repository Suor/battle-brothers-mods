// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_autopilot_new@dev mod_ap_probe stdlib@dev
// include: lib/helpers.nut

// The company waits for foes who come: falls back and forms up before ancient dead, stays where it
// starts before bandits on level ground and before orcs anywhere.

local S = {order = null, seen = null, home = null, far = 0, lasts = true};
// Other tales of a launch may have changed it
local Against = clone ::Autopilot.Orders.Against;
local company = @() ["Bertel", "Torkel", "Wendel"].map(@(n) ::Tales.byName(n));
local order = @() ::std.Table.get(::Tactical.State.m, "autopilot_Order");
local toFoes = @(_tile) ::Tales.hostiles().map(@(f) f.getTile().getDistanceTo(_tile))
    .reduce(@(a, b) ::Math.min(a, b));
local archers = @(_n) array(_n).map(@(_)
    ::Tales.unit("BanditMarksman", "enemies/bandit_marksman", 2));
local orcs = @(_n) array(_n).map(@(_) ::Tales.unit("OrcYoung", "enemies/orc_young", 2));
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
    ::Autopilot.Orders.Against = clone Against;
    S.order = S.seen = null;
    local p = t.state.p <- ::APT.pilot(_opts);
    return t.battle({entities = _foes, player = p.fn, maxFrames = 30000,
        seed = ::std.Table.get(_opts, "seed", 7),
        terrain = "land" in _opts ? _opts.land : "tactical.plains",
        enemyAttacks = !("setup" in _opts),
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

test("who steps off his place for a throw isn't led back before it", {needs = ["map"]},
function (t) {
    S.home = null;
    S.far = 0;
    yield battle(t, dead(3), {seed = 2,
        before = function (_e, t) {
            ::Tales.equip(company()[0], "scripts/items/weapons/javelin");
        },
        each = function (_st, t) {
            local him = company()[0], place = ::Autopilot.placeOf(him), round = ::Time.getRound();
            // [the round he left his place in, javelins he had then]
            if (S.home != null && round > S.home[0]) {
                S.seen = S.home[1] - him.getMainhandItem().getAmmo();
                return ::Tales.killAll();
            }
            if (place == null) return ::Tales.killAll();
            local off = him.getTile().getDistanceTo(place);
            if (off == 0) S.far = 1;
            else if (S.far == 1 && S.home == null)
                S.home = [round, him.getMainhandItem().getAmmo()];
        }});
    t.eq(S.seen, 1, "javelins thrown in the turn he left his place");
});

test("who falls back doesn't leave his place for a throw of the next turn", {needs = ["map"]},
function (t) {
    S.far = 0;
    S.home = null;
    yield battle(t, dead(3), {seed = 2, land = "tactical.hills",
        before = function (_e, t) {
            ::Tales.equip(company()[0], "scripts/items/weapons/javelin");
        },
        each = function (_st, t) {
            local him = company()[0], place = ::Autopilot.placeOf(him);
            if (place == null || ::Time.getRound() > 2) return ::Tales.killAll();
            local off = him.getTile().getDistanceTo(place);
            if (off == 0) S.home = place;
            if (S.home != null) S.far = ::Math.max(S.far, off);
        }});
    t.eq([S.home != null, S.far], [true, 0], "he gets to his place, tiles off it then");
});

// Those at the ends swap their places, so they are in each other's way
test("who goes to his place doesn't come back in the same turn", {needs = ["map"]}, function (t) {
    S.home = null;
    yield battle(t, dead(3), {before = @(_e, t) S.seen = [], each = function (_st, t) {
        local now = order(), all = company();
        if (now == null) return;
        if (!now.active || ::Time.getRound() > 3) return ::Tales.killAll();
        if (S.home == null) {
            S.home = {};
            local ids = all.map(@(b) b.getID()), places = now.places;
            ids.sort(@(a, b) places[a].SquareCoords.Y <=> places[b].SquareCoords.Y);
            local first = places[ids[0]];
            places[ids[0]] = places[ids[2]];
            places[ids[2]] = first;
        }
        foreach (b in all) {
            local turn = ::Time.getRound() + " " + b.getName(), tile = b.getTile().ID;
            if (!(turn in S.home)) S.home[turn] <- [tile];
            local path = S.home[turn];
            if (path.top() == tile) continue;
            if (path.find(tile) != null) S.seen.push(turn);
            path.push(tile);
        }
    }});
    t.eq(S.seen, [], "turns with a tile come back to");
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

test("waits for bandits where it starts till a round after the lines met", {needs = ["map"]},
function (t) {
    S.home = null;
    S.far = 0;
    S.lasts = true;
    yield battle(t, ::Tales.thugs(3), {
        before = function (_e, t) {
            level(false);
            S.home = company().map(@(b) b.getTile());
        },
        each = function (_st, t) {
            local now = order(), round = ::Time.getRound();
            if (now == null) return;
            if (now.met == null || round == now.met) {
                S.lasts = S.lasts && now.active;
                foreach (i, b in company())
                    S.far = ::Math.max(S.far, b.getTile().getDistanceTo(S.home[i]));
            } else {
                S.seen = company().map(@(b) ::Autopilot.placeOf(b));
                ::Tales.killAll();
            }
        }});
    t.eq(t.state.p.st.stuck, [], "no stuck turn");
    t.eq(S.lasts, true, "the order lasts while the lines meet");
    t.eq(S.far <= 1, true, "a step from their places at most");
    t.eq(S.seen, [null, null, null], "places a round later");
});

test("waits for bandits who shoot more", {needs = ["map"]}, function (t) {
    local foes = ::Tales.thugs(3);
    foes.extend(archers(2));
    yield given(t, foes);
    t.eq([S.order.active, S.order.stays], [true, true], "the order is given, to stay");
});

foreach (land, waits in {steppe = true, hills = false}) {
    local land = land, waits = waits;
    test((waits ? "waits" : "doesn't wait") + " for bandits in " + land, {needs = ["map"]},
    function (t) {
        yield given(t, ::Tales.thugs(3), {land = "tactical." + land});
        t.eq(S.order.active, waits, "the order is given");
    });
}

// It takes all his turn in a swamp
test("a thrower doesn't walk ahead for a throw of the next turn", {needs = ["map"]}, function (t) {
    yield battle(t, ::Tales.thugs(3), {land = "tactical.swamp",
        before = function (_e, t) {
            level(false);
            ::Tales.equip(company()[0], "scripts/items/weapons/javelin");
            S.home = company()[0].getTile();
        },
        each = function (_st, t) {
            if (S.seen != null || ::Time.getRound() < 2) return;
            S.seen = company()[0].getTile().getDistanceTo(S.home);
            ::Tales.killAll();
        }});
    t.eq(S.seen, 0, "tiles from his place after round 1");
});

test("waits for orcs in hills where it starts", {needs = ["map"]}, function (t) {
    yield given(t, orcs(3), {land = "tactical.hills"});
    t.eq([S.order.active, S.order.stays], [true, true], "the order is given, to stay");
});

test("doesn't wait for orcs whose goblins shoot more", {needs = ["map"]}, function (t) {
    local foes = orcs(3);
    foes.extend(array(2).map(@(_)
        ::Tales.unit("GoblinAmbusher", "enemies/goblin_ambusher", 2)));
    yield given(t, foes);
    t.eq(S.order.active, false, "the order is given");
});

test("doesn't wait for foes led by a necromancer", {needs = ["map"]}, function (t) {
    local foes = dead(2);
    foes.push(::Tales.unit("Necromancer", "enemies/necromancer", 2));
    yield given(t, foes);
    t.eq([S.order.active, S.order.off], [false, "waiting is bad"], "the order and why it is off");
});

test("doesn't wait for foes who shoot more", {needs = ["map"]}, function (t) {
    local foes = dead(3);
    foes.extend(archers(2));
    yield given(t, foes);
    t.eq([S.order.active, S.order.off], [false, "outshot"], "the order and why it is off");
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
    t.eq([S.order.active, S.order.off], [false, "waiting is bad"], "the order and why it is off");
});

test("waits on the height it starts on", {needs = ["map"]}, function (t) {
    yield given(t, dead(3), {before = @(_e, t) level(true)});
    t.eq(S.seen, [[0, 1], [0, 1], [0, 1]], "steps back and the level of places");
});

test("has no order when autopilot takes over amid a fight", {needs = ["map"]}, function (t) {
    yield given(t, ::Tales.thugs(3), {before = [function (_e, t) {
        level(false);
        local free = ::std.Tile.listAdjacent(company()[0].getTile()).filter(@(_, a) a.IsEmpty);
        ::Tactical.getNavigator().teleport(::Tales.hostiles()[0], free[0], null, null, false);
    }, @(_e, t) ::Autopilot.isEngaged(company()[0])]});
    t.eq(S.order.active, false, "the order is given");
});

foreach (kind, foes in {["ancient dead"] = dead, ["bandits"] = ::Tales.thugs}) {
    local foes = foes;
    test("one man on autopilot isn't ordered about before " + kind, {needs = ["map"]},
    function (t) {
        yield battle(t, foes(3), {press = false,
            before = @(_e, t) ::Tactical.TurnSequenceBar.onAIOneButtonPressed(),
            each = function (_st, t) {
                if (S.seen != null || ::Time.getRound() < 2) return;
                S.seen = [company().filter(@(_, b) ::Autopilot.isUnderAIControl(b)).len(),
                    order()];
                ::Tales.killAll();
            }});
        t.eq(S.seen, [1, null], "men on autopilot, the order");
    });
}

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
