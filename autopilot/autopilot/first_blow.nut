local mod = ::Hooks.getMod("mod_autopilot_new");

// Can the foe walk up to _tile and strike there before _entity's next turn, _now - in this round?
// As the crow flies on even ground.
local function canStrike(_foe, _entity, _tile, _now) {
    local props = _foe.getCurrentProperties();
    if (_foe.isNonCombatant() || props.IsStunned || _foe.isArmedWithRangedWeapon()
        || _foe.getMoraleState() == ::Const.MoraleState.Fleeing) return false;
    local toAct = !_foe.isTurnDone();
    if (!toAct && (_now || _foe.getTurnOrderInitiative() <= _entity.getTurnOrderInitiative()))
        return false;
    local attack = _foe.getSkills().getAttackOfOpportunity();
    if (attack == null) return false;
    local ap = (toAct ? _foe.getActionPoints() : _foe.getActionPointsMax())
        - attack.getActionPointCost();
    if (ap < 0) return false;
    local steps = props.IsRooted || ::Autopilot.isEngaged(_foe) ? 0 : ap / 2;
    return _foe.getTile().getDistanceTo(_tile) <= steps + _foe.getIdealRange();
}

// What to do instead of a walk that ends under the foes' first blow: wait for later in the round,
// walk only to a tile out of their reach or, with none, stay; null - go
local function betterThanWalk(_entity, _to, _range) {
    if (::Autopilot.isEngaged(_entity)) return null;
    local walk = ::Autopilot.walkCost(_entity, _to, _range);
    if (walk == null) return null;

    local foes = _entity.getAIAgent().getKnownOpponents()
        .filter(@(_, o) !o.Actor.isNull() && o.Actor.isAlive() && o.Actor.isPlacedOnMap())
        .map(@(o) o.Actor);
    local threatened = @(_tile, _now = false)
        ::std.Array.any(foes, @(f) canStrike(f, _entity, _tile, _now));

    local swing = ::Autopilot.cheapestSwing(_entity), reach = _entity.getIdealRange();
    if (swing != null && _entity.getActionPoints() - walk.ActionPointsRequired >= swing
        && ::std.Array.any(foes, @(f) f.getTile().getDistanceTo(walk.End) <= reach)) return null;
    if (!threatened(walk.End)) return null;
    if (_entity.isAbleToWait() && threatened(walk.End, true)) return {wait = true};

    // The company holds together, for foes who come and don't outshoot it
    local state = ::Tactical.State.m, round = ::Time.getRound();
    if (state.autopilot_HeldSince != null
        && round - state.autopilot_HeldSince >= ::Autopilot.HoldRounds) return null;
    local shooters = 0;
    foreach (f in foes) if (f.isArmedWithRangedWeapon()) shooters++;
    foreach (a in _entity.getAIAgent().getKnownAllies()) {
        if (!a.isPlacedOnMap()) continue;
        if (::Autopilot.isEngaged(a)) return null;
        if (a.isArmedWithRangedWeapon()) shooters--;
    }
    if (shooters > 0) return null;
    if (!::Autopilot.foesCome()) return null;
    if (state.autopilot_HeldSince == null) state.autopilot_HeldSince = round;

    local from = _entity.getTile(), last = walk.End.ID;
    for (local r = _range + 1; r < from.getDistanceTo(_to); r++) {
        walk = ::Autopilot.walkCost(_entity, _to, r);
        if (walk == null) break;
        if (walk.End.ID == last) continue;
        last = walk.End.ID;
        if (last != from.ID && !threatened(walk.End)) return {wait = false, tile = walk.End};
    }
    return {wait = false, tile = null};
}

mod.hook("scripts/ai/tactical/behaviors/ai_engage_melee", function (q) {
    q.evaluate = @(__original) function (_entity) {
        local done = __original(_entity);
        if (!done || ::Autopilot.HoldRounds == 0 || !("_autopilot" in _entity.m)
            || this.getID() != ::Const.AI.Behavior.ID.EngageMelee
            || _entity.m._autopilot.ranged || this.m.Score <= 0 || this.m.TargetTile == null
            || this.m.Skill != null || this.m.IsWaitingBeforeMove) return done;
        local better = betterThanWalk(_entity, this.m.TargetTile, this.m.TargetDistance);
        if (better == null) return done;
        if (better.wait) this.m.IsWaitingBeforeMove = true;
        else if (better.tile == null) this.m.Score = 0;
        else {
            this.m.TargetTile = better.tile;
            this.m.TargetActor = null;
            this.m.TargetDistance = 0;
        }
        return done;
    }
});
