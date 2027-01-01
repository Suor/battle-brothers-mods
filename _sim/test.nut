// Each kind of an intention done and not done, by what is fed to the listener: squirrel test.nut
::Const <- {Faction = {Player = 1}, MoraleState = {Fleeing = 1}, SkillType = {Active = 1}};
::Math <- {min = @(a, b) a < b ? a : b, max = @(a, b) a > b ? a : b, abs = @(a) a < 0 ? -a : a};
::Time <- {getRound = @() 1};
::std <- {Table = {get = @(t, k, d = null) k in t ? t[k] : d},
    Array = {function any(a, f) { foreach (x in a) if (f(x)) return true; return false; }}};
::Tales <- {function join(sep, a) {
    return a.len() == 0 ? "" : a.map(@(x) "" + x).reduce(@(x, y) x + sep + y);
}};
::Sim <- {};
All <- [[], []];
::Tactical <- {State = {m = {}}, Entities = {getAllInstances = @() All,
    getInstancesOfFaction = @(_) All[0]}};
dofile("intent.nut", true);

// The map is a line
function tile(x) {
    return {ID = x, Level = 0, IsVisibleForEntity = true, getDistanceTo = @(t) abs(t.ID - x)};
}
function actor(id, side, x) {
    local e = {x = x, ap = 9, morale = 0, skills = null, props = {IsStunned = false},
        agent = {m = {}, next = null, pickBehavior = @() this.next},
        getID = @() id, isAlive = @() true, isPlacedOnMap = @() true, isNonCombatant = @() false,
        isAlliedWith = @(o) o.side == side, side = side, getTile = @() tile(this.x),
        getMoraleState = @() this.morale, getIdealRange = @() 1, getCurrentProperties = @() props,
        getActionPoints = @() this.ap, getActionPointsMax = @() 9, getSkills = @() this.skills,
        getAIAgent = @() this.agent, function setAIAgent(a) { this.agent = a; },
        function onTurnStart() {}, function onTurnEnd() {}, function wait() {},
        function onAttacked(_by) {}, function onDeath(a, b, c, d) {}};
    local blow = {isAttack = @() true, isTargeted = @() true, isUsable = @() true,
        isRanged = @() false, getActionPointCost = @() 4, isAffordable = @() e.ap >= 4,
        getMinRange = @() 1, getMaxRange = @() 1, getMaxLevelDifference = @() 1};
    e.skills = {query = @(_) [blow], function onBeforeAnySkillExecuted(a, b, c, d) {}};
    All[side].push(e);
    return e;
}
local song = {isAttack = @() false}, blow = {isAttack = @() true};
local He, Foe;
local function go(name, to, more = {}) {
    local m = {TargetTile = tile(to)};
    foreach (k, v in more) m[k] <- v;
    He.agent.next = {m = m, getName = @() name};
    He.agent.pickBehavior();
    if (!("IsWaitingBeforeMove" in m)) He.x = to;
}
local function use(skill) { He.skills.onBeforeAnySkillExecuted(skill, null, null, false); }
local function turn(what = null) {
    He.ap = 9;
    He.onTurnStart();
    if (what != null) what();
    He.onTurnEnd();
}
local function test(name, foe, play, expected) {
    All = [[], []];
    ::Tactical.State.m = {};
    He = actor(1, 0, 0);
    Foe = actor(2, 1, foe);
    ::Sim.Intent.begin();
    play();
    local told = ::Sim.Intent.Told, got = [];
    if ("turns" in told) delete told.turns;
    local row = ::Sim.Intent.row();
    if (row != expected) throw name + ":\n  " + row + "\n  " + expected;
}
local idle = @() null;

test("walks, strikes the next turn", 5, function () {
    turn(@() go("Engage.Melee", 4));
    turn(@() use(blow));
}, "no blow:1:0:;strike:1:1:");
test("the bard of the user: a walk to strike, a song takes over", 7, function () {
    turn(function () { go("Engage.Melee", 3); go("AP.PlaySong", 1); });
    turn();
}, "back:1:0:Engage.Melee then AP.PlaySong=1;nearer:1:1:;play:1:0:didn't=1");
test("the same with the foe in reach of it", 4, function () {
    turn(function () { go("Engage.Melee", 3); go("AP.PlaySong", 1); use(song); });
    turn();
}, "back:1:0:Engage.Melee then AP.PlaySong=1;play:1:1:;strike:1:0:took AP.PlaySong=1");
test("goes back after a blow", 4, function () {
    turn(function () { go("Engage.Melee", 3); use(blow); go("KeepSafe", 0); });
    turn();
}, "safe:1:1:;strike:1:1:");
test("there and back by one behavior, to the same tile", 9, function () {
    turn(function () { go("AP.FormUp", 1); go("AP.FormUp", 0); });
}, "back:1:0:AP.FormUp then AP.FormUp=1");
test("back the next turn", 9, function () {
    turn(@() go("AP.FormUp", 1));
    turn(@() go("AP.FormUp", 0));
}, "back later:1:0:AP.FormUp then AP.FormUp=1");
test("steps back two turns later", 9, function () {
    turn(@() go("AP.FormUp", 1));
    turn();
    turn(@() go("AP.FormUp", 0));
}, "");
test("moved by others", 9, function () {
    turn(@() go("AP.FormUp", 1));
    He.x = 0;
    turn();
}, "");
test("no AP for the blow", 4, function () {
    turn(@() go("Engage.Melee", 3));
    He.onTurnStart();
    He.ap = 2;
    He.onTurnEnd();
}, "no blow:1:0:;strike:1:0:no AP=1");
test("fled, stunned", 4, function () {
    turn(@() go("Engage.Melee", 3));
    turn(@() He.morale = 1);
    He.morale = 0;
    turn(@() go("AP.ThrowSpot", 2));
    turn(@() He.props.IsStunned = true);
}, "no blow:1:0:;shoot:1:0:stunned=1;strike:1:0:fled=1");
test("waits for a foe who comes", 5, function () {
    turn(@() He.wait());
    Foe.x = 1;
    turn(@() use(blow));
}, "wait:1:1:");
test("waits for a foe who doesn't", 5, function () {
    turn(@() He.wait());
    turn();
}, "wait:1:0:nobody came=1");
test("waiting before a walk is no walk", 5, function () {
    turn(function () { go("Engage.Melee", 4, {IsWaitingBeforeMove = true}); He.wait(); });
    turn();
}, "wait:1:0:nobody came=1");
test("safe and not", 5, function () {
    turn(@() go("KeepSafe", 1));
    turn(@() go("KeepSafe", 2));
    He.onAttacked(Foe);
    turn();
}, "safe:2:1:shot=1");
test("fell on the way", 5, function () {
    turn(@() go("Engage.Melee", 4));
    He.onDeath(null, null, null, null);
}, "no blow:1:0:;strike:1:0:fell=1");

local function order(places, more) {
    local o = {active = true, stays = true, met = null, places = places};
    foreach (k, v in more) o[k] <- v;
    ::Tactical.State.m.autopilot_Order <- o;
}
test("on his place as foes come and later", 1, function () {
    order({[1] = tile(0)}, {});
    turn(@() use(blow));
    ::Time.getRound = @() 3;
    turn(@() use(blow));
    ::Time.getRound = @() 1;
}, "on tile:1:1:;order:1:1:;place later:1:1:;place:1:1:");
test("went off by himself", 3, function () {
    order({[1] = tile(0)}, {});
    turn(function () { go("Engage.Melee", 2); use(blow); });
}, "on tile:1:0:;order:1:1:;place:1:0:went by Engage.Melee=1;strike:1:1:");
test("left by the order's own rule", 3, function () {
    order({[1] = tile(0)}, {left = {[1] = "to a mate"}});
    turn(function () { go("Engage.Melee", 2); use(blow); });
}, "on tile:1:1:;order:1:1:;place:1:1:;strike:1:1:");
test("the order ended by itself", 1, function () {
    order({[1] = tile(0)}, {active = false, off = "foes stay"});
    turn(@() use(blow));
}, "order:1:0:foes stay=1");
test("the order is over as the lines met", 1, function () {
    order({[1] = tile(0)}, {active = false, stays = false, met = 1, off = "met"});
    turn(@() use(blow));
}, "on tile:1:1:;order:1:1:;place:1:1:");
test("the same of an order to stay", 3, function () {
    order({[1] = tile(0)}, {active = false, met = 1, off = "met"});
    turn(function () { go("Engage.Melee", 2); use(blow); });
}, "on tile:1:0:;order:1:1:;place:1:0:went by Engage.Melee=1;strike:1:1:");
