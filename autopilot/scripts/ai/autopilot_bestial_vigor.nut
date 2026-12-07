// Reforged's Bestial Vigor, once a battle: Recover that is welcome when engaged, halves the fatigue at hand
// and adds 3 AP, so it waits until no attack is left this turn.
this.autopilot_bestial_vigor <- this.inherit("scripts/ai/tactical/behavior", {
    m = {
        PossibleSkills = [
            "actives.rf_bestial_vigor"
        ]
        Skill = null
    },
    function create() {
        this.m.ID = ::Const.AI.Behavior.ID.AP_BestialVigor;
        this.m.Order = ::Const.AI.Behavior.Order.AP_BestialVigor;
        this.behavior.create();
    }

    function onEvaluate( _entity ) {
        m.Skill = null;
        if (_entity.getMoraleState() == ::Const.MoraleState.Fleeing) return 0;
        if (_entity.getCurrentProperties().IsStunned) return 0;
        local fatigue = _entity.getFatigue(), fatigueMax = _entity.getFatigueMax();
        if (fatigue < fatigueMax / 2 || fatigue <= _entity.getCurrentProperties().FatigueRecoveryRate + 5) return 0;
        local skill = selectSkill(m.PossibleSkills);
        if (skill == null) return 0;

        local targets = [];
        foreach (o in getAgent().getKnownOpponents()) {
            local a = o.Actor;
            if (::std.Util.isNull(a) || !a.isAttackable()) continue;
            targets.push(a.getTile());
        }
        local ap = _entity.getActionPoints(), myTile = _entity.getTile();
        foreach (s in _entity.getSkills().queryActives()) {
            local apCost = s.getActionPointCost(), fatigueCost = s.getFatigueCost();
            if (!s.isAttack() || !s.isUsable() || apCost == 0) continue;
            if (!targets.filter(@(_, t) s.isInRange(t, myTile) && s.onVerifyTarget(myTile, t)).len()) continue;
            if (ap >= apCost && fatigue + fatigueCost <= fatigueMax) return 0;
        }
        m.Skill = skill;
        return ::Const.AI.Behavior.Score.AP_BestialVigor * getProperties().BehaviorMult[m.ID];
    }

    function onExecute( _entity ) {
        if (::Const.AI.VerboseMode) this.logInfo("* " + _entity.getName() + ": Using Bestial Vigor!");
        m.Skill.use(_entity.getTile());
        if (!_entity.isHiddenToPlayer()) getAgent().declareAction();
        m.Skill = null;
        return true;
    }
});
