// Test-only: while ::APSame.on, each choice to engage, of foes too, is made on the same field by
// Autopilot's parts and by vanilla. Those that differ go to ::APSame.diffs.
::APSame <- {on = false, diffs = [], ours = {melee = 0, ranged = 0}, seed = 1, vanilla = {}};
local S = ::APSame, mod = ::Hooks.register("mod_ap_same", "1.0.0", "Autopilot parts (bbtales)");
local Melee = ["OriginTile", "TargetTile", "TargetActor", "TargetDistance", "Skill",
    "IsWaitingAfterMove", "IsWaitingBeforeMove", "IsIgnoringZOC"];
local Ranged = ["TargetTile", "TargetScore", "TargetDist", "TargetDanger", "TargetAPCost",
    "IsTargetNextToUs", "IsTargetForNextTurn", "IsTakingCover"];
local Plans = ["Target", "TargetTile", "IntermediateTargetTile", "APToReachTarget"];

local function id(v) {
    if (typeof v == "instance" && v instanceof ::WeakTableRef) return v.isNull() ? null : v.getID();
    if (typeof v == "table") return v.getID();
    return typeof v == "instance" ? v.ID : v;
}
// Runs a generator on a copy of the state, all from the same seed
local function run(_b, _fields, _gen) {
    local r = null, plans = _b.getAgent().m.Intentions;
    ::Math.seedRandom(S.seed);
    while ((r = resume _gen) == null) continue;
    local out = {result = r, draw = ::Math.rand(1, 1000000)};
    foreach (f in _fields) out[f] <- id(_b.m[f]);
    foreach (f in Plans) out["plan" + f] <- id(plans[f]);
    return out;
}
local function finish(_result) {
    if (false) yield null;
    return _result;
}
local function both(_what, _b, _entity, _fields, _mine, _theirs) {
    local agent = _b.getAgent(), before = {}, plans = clone agent.m.Intentions;
    foreach (f in _fields) before[f] <- _b.m[f];
    local targets = "ValidTargets" in _b.m ? clone _b.m.ValidTargets : null;
    S.seed++;
    local mine = run(_b, _fields, _mine);
    foreach (f, v in before) _b.m[f] = v;
    if (targets != null) _b.m.ValidTargets = targets;
    agent.m.Intentions = plans;
    local theirs = run(_b, _fields, _theirs);
    if ("_autopilot" in _entity.m) S.ours[_what]++;
    foreach (f, v in theirs) if (mine[f] != v) S.diffs.push(_what + " " + _entity.getName()
        + " round " + ::Time.getRound() + ": " + f + " " + mine[f] + ", vanilla " + v);
    return finish(theirs.result);
}

local melee = "scripts/ai/tactical/behaviors/ai_engage_melee";
local ranged = "scripts/ai/tactical/behaviors/ai_engage_ranged";
mod.queue(function () {
    mod.hook(melee, function (q) { S.vanilla.melee <- q.onEvaluate; });
    mod.hook(ranged, function (q) { S.vanilla.ranged <- q.selectBestTargetTile; });
}, ::Hooks.QueueBucket.First);
mod.queue(">mod_autopilot_new", function () {
    mod.hook(melee, function (q) {
        q.onEvaluate = @(__original) function (_entity) {
            if (!S.on || this.getID() != ::Const.AI.Behavior.ID.EngageMelee)
                return __original(_entity);
            return both("melee", this, _entity, Melee,
                ::Autopilot.EngageMelee.evaluate(this, _entity),
                S.vanilla.melee.call(this, _entity));
        }
    });
    mod.hook(ranged, function (q) {
        q.selectBestTargetTile = @(__original) function (_entity, _range, _line, _visible) {
            if (!S.on) return __original(_entity, _range, _line, _visible);
            return both("ranged", this, _entity, Ranged,
                ::Autopilot.EngageRanged.selectTile(this, _entity, _range, _line),
                S.vanilla.ranged.call(this, _entity, _range, _line, _visible));
        }
    });
}, ::Hooks.QueueBucket.Early);
