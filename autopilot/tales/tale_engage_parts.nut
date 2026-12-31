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
local function onTurn(t, _do) {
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
    return t.battle({entities = ::Tales.thugs(3), player = p.fn, maxFrames = 30000,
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
