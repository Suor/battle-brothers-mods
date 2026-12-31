// mode: campaign seed=bbtest-battle fresh=1
// matrix: vanilla, reforged, legends, own_flee
// mods: mod_fixes@dev mod_hooks mod_msu stdlib@dev
//       reforged: mod_reforged
//       legends: mod_legends
//       own_flee: mod_fx_own_flee

// A party seeing nobody comes to what vanilla does by asking each of its behaviors

local ID = ::Const.World.AI.Behavior.ID;

local function behavior(_controller, _id) {
    return _controller.m.Behaviors.filter(@(_, b) b.m.ID == _id)[0];
}
local function vanilla(_controller, _party) {
    foreach (b in _controller.m.Behaviors) b.evaluate(_party);
    _controller.m.IsEvaluationInProgress = true;
    _controller.m.IsEvaluating = false;
    _controller.m.ActiveBehavior = _controller.pickBehavior();
}
// What it comes to from a state all other than that
local function outcome(_controller, _party, _evaluate) {
    foreach (b in _controller.m.Behaviors) {
        b.m.Score = 7;
        b.m.IsFirstExecuted = false;
    }
    behavior(_controller, ID.Attack).m.Target = _party;
    _controller.m.ActiveBehavior = null;
    _controller.m.IsEvaluating = true;
    _controller.m.IsEvaluationInProgress = false;
    _evaluate(_controller, _party);
    local active = _controller.m.ActiveBehavior;
    local target = behavior(_controller, ID.Attack).m.Target;
    return {
        scores = _controller.m.Behaviors.map(@(b) [b.m.ID, b.m.Score, b.m.IsFirstExecuted])
        target = target == null ? null : target.getID()
        active = active == null ? null : active.m.ID
        evaluating = [_controller.m.IsEvaluating, _controller.m.IsEvaluationInProgress,
            _controller.m.NextBehaviorToEvaluate]
    };
}

test("what parties come to", function (t) {
    local parties = [];
    foreach (f in ::World.FactionManager.getFactions())
        if (f != null) parties.extend(f.getUnits().filter(@(_, u) u.getController() != null));
    local party = parties[0], c = party.getController(), seen = [];
    local note = function (_what) {
        local ours = outcome(c, party, @(_c, _p) _c.evaluate(_p));
        seen.push([_what, ours, outcome(c, party, vanilla)]);
    }
    c.m.KnownOpponents = [];
    c.clearOrders();
    note("nobody around, no orders");
    local move = ::new("scripts/ai/world/orders/move_order");
    move.setDestination(party.getTile());
    c.addOrder(move);
    note("ordered to move");
    behavior(c, ID.Attack).setEnabled(false);
    note("not to attack");
    behavior(c, ID.Attack).setEnabled(true);
    c.clearOrders();
    c.onOpponentSighted(::World.State.getPlayer());
    note("the company seen");

    foreach (s in seen) t.eq(s[1], s[2], s[0]);
    t.eq(seen.slice(0, 3).map(@(s) s[1].active), ::Tales.factor("own_flee")
        ? [ID.Flee, ID.Flee, ID.Flee] : [ID.Idle, ID.Move, ID.Move], "what they do");
});
