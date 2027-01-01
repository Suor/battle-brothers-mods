// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_reforged mod_autopilot_new@dev mod_ap_same mod_ap_probe mod_msu stdlib@dev
// include: lib/helpers.nut

// The engage AI made of parts: decides as vanilla's, and each part is switched by its knob.

local function recruit(_background, _weapon, _place, _ammo = null) {
    local bro = ::Tales.hire(_background, _place);
    ::Tales.equip(bro, "scripts/items/weapons/" + _weapon);
    if (_ammo != null) ::Tales.equip(bro, "scripts/items/ammo/" + _ammo);
}
local function same(t, _foes) {
    recruit("farmhand_background", "pitchfork", 11);
    recruit("hunter_background", "short_bow", 12, "quiver_of_arrows");
    recruit("daytaler_background", "bludgeon", 5);
    // Vanilla has no order to wait for bandits
    ::Autopilot.Orders.Against.bandit <- null;
    // Nor does it see that our men are engaged
    ::Autopilot.isEngaged <- @(_) false;
    ::APSame.on = true;
    yield t.battle({entities = ::Tales.thugs(_foes), player = ::APT.pilot({}).fn, seed = 5,
        maxFrames = 60000});
    ::APSame.on = false;
    t.probe("choices of ours", ::APSame.ours);
    t.eq(::APSame.ours.melee > 5, true, "ours chose where to go");
    t.eq(::APSame.ours.ranged > 1, true, "the archer chose where to shoot from");
    t.eq(::APSame.diffs, [], "other than vanilla");
}
test("decides as vanilla", {needs = ["map"]}, @(t) same(t, 6));

// _do(evaluate) on Bertel's turn, evaluate() gives the score and where he goes
local function onTurn(t, _do, _foes = null) {
    local p = ::APT.pilot({
        before = [function (_e, t) {
            local bro = ::Tales.byName("Bertel");
            bro.enableAIControl();
            local b = bro.getAIAgent().getBehavior(::Const.AI.Behavior.ID.EngageMelee);
            bro.getAIAgent().getStrategy().compileKnownOpponents();
            _do(bro, function () {
                local r = null, gen = ::Autopilot.EngageMelee.evaluate(b, bro);
                while ((r = resume gen) == null) continue;
                return {score = r, tile = b.m.TargetTile, waits = b.m.IsWaitingBeforeMove};
            });
            bro.cancelAIControl();
        }],
        each = @(_st, t) ::Tales.killAll()});
    return t.battle({entities = _foes == null ? ::Tales.thugs(3) : _foes, player = p.fn,
        maxFrames = 30000,
        terrain = "tactical.plains"});
}

local S = {calls = 0, seen = {}, change = null, stance = null};
local function askWeighed(_bro, _evaluate) {
    local isAsked = function () { S.calls = 0; _evaluate(); return S.calls > 0; };
    S.seen = {on = isAsked()};
    ::Autopilot.Weights.test <- 0;
    S.seen.off <- isAsked();
    _bro.m._autopilot.weights <- {test = 1};
    S.seen.own <- isAsked();
    delete _bro.m._autopilot.weights;
    delete ::Autopilot.Weights.test;
}
local function askChanged(_bro, _evaluate) {
    S.change = @(w) null;
    S.seen = {goes = _evaluate().score > 0};
    S.change = function (w) { w.waitBefore = true; };
    S.seen.waits <- _evaluate().waits;
    S.change = function (w) { w.off = true; };
    S.seen.stays <- _evaluate().score == 0;
}
::Autopilot.EngageMelee.Tile.push(["test", function (c, f, t, k) { S.calls++; }]);
::Autopilot.EngageMelee.Chosen.push(["test", function (c, t, w) { if (S.change) S.change(w); }]);

test("parts are switched by weights", {needs = ["map"]}, function (t) {
    yield onTurn(t, askWeighed);
    t.eq(S.seen, {on = true, off = false, own = true}, "is the part asked");
});

test("the walk chosen may be changed", {needs = ["map"]}, function (t) {
    yield onTurn(t, askChanged);
    t.eq(S.seen, {goes = true, waits = true, stays = true}, "what he does");
});

// Goes first of the stances, adds a known number
::Autopilot.EngageMelee.Stance.insert(0, ["testStance", function (c, t, w) {
    if (S.stance == null) return false;
    w.score += 100;
    S.stance.push(w);
    return true;
}]);
local function askNumbers(_bro, _evaluate) {
    local W = ::Autopilot.Weights, walked = function (_weight) {
        W.testStance <- _weight;
        S.stance = [];
        _evaluate();
        local score = ::Math.round(S.stance[0].score);
        S.stance = null;
        delete W.testStance;
        return score;
    };
    local one = walked(1);
    S.seen = {stance = [walked(2) - one, walked(0.5) - one]};

    ::Tales.equip(_bro, "scripts/items/weapons/pitchfork");
    _bro.getAIAgent().onUpdate();
    _bro.getAIAgent().compileKnownAllies();
    local waited = function (_weight) {
        W.afterShields <- _weight;
        local r = _evaluate();
        delete W.afterShields;
        return r.waits ? r.score : 0;
    };
    local wait = waited(1);
    S.seen.wait <- [wait > 0, waited(2) / wait, waited(0)];
}
test("stances and the wait for shields are weighed", {needs = ["map"]}, function (t) {
    recruit("daytaler_background", "bludgeon", 5);
    yield onTurn(t, askNumbers);
    t.eq(S.seen, {stance = [100, -50], wait = [true, 2, 0]}, "by the weights");
});

// How far from the archer he goes with the back row guarded and not
local function askGuard(_bro, _evaluate) {
    local archer = ::Tales.byName("Archer").getTile(), W = ::Autopilot.Weights;
    local far = @(r) r.score > 0 ? r.tile.getDistanceTo(archer) : "stays";
    _bro.getAIAgent().compileKnownAllies();
    S.seen = {before = _bro.getTile().getDistanceTo(archer), guards = far(_evaluate())};
    W.guardBack <- 0;
    S.seen.off <- far(_evaluate());
    delete W.guardBack;
}
local function guarding(t, _place, _foes) {
    ::Tales.equip(::Tales.byName("Torkel"), "scripts/items/weapons/bludgeon");
    local archer = ::Tales.hire("hunter_background", _place, "Archer");
    ::Tales.equip(archer, "scripts/items/weapons/short_bow");
    ::Tales.equip(archer, "scripts/items/ammo/quiver_of_arrows");
    // Before foes come in reach
    foreach (b in ::World.getPlayerRoster().getAll())
        if (b.getName() == "Bertel") b.getBaseProperties().Initiative = 500;
    return onTurn(t, askGuard, _foes);
}
local Vampires = @(_n = 5) array(_n).map(@(_) {ID = ::Const.EntityType.Vampire, Variant = 0,
    Strength = 20, Cost = 40, Row = 0, Script = "scripts/entity/tactical/enemies/vampire"});
test("stands by an archer when vampires come", {needs = ["map"]}, function (t) {
    yield guarding(t, 15, Vampires());
    t.probe("guard", S.seen);
    t.eq(S.seen.guards, 1, "beside the archer");
});
test("keeps beside him, on the side nobody covers", {needs = ["map"]}, function (t) {
    yield guarding(t, 13, Vampires());
    t.probe("guard", S.seen);
    t.eq(S.seen.guards, 1, "beside the archer still");
});
test("hunts them when they are few", {needs = ["map"]}, function (t) {
    yield guarding(t, 13, Vampires(2));
    t.probe("guard", S.seen);
    t.eq(S.seen.guards, S.seen.off, "the same tile");
});
test("goes for thugs as ever", {needs = ["map"]}, function (t) {
    yield guarding(t, 17, null);
    t.probe("guard", S.seen);
    t.eq(S.seen.guards, S.seen.off, "the same tile");
});
