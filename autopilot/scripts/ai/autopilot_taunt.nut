// Taunt pulls a foe, melee or ranged, off weaker allies onto a sturdy bro: a defensive move, scored as Shieldwall is.
this.autopilot_taunt <- this.inherit("scripts/ai/tactical/behavior", {
    m = {
        PossibleSkills = [
            "actives.taunt"
        ]
        Skill = null
        TargetTile = null
    },
    function create() {
        this.m.ID = ::Const.AI.Behavior.ID.AP_Taunt;
        this.m.Order = ::Const.AI.Behavior.Order.AP_Taunt;
        this.behavior.create();
    }

    // The share of _target's HP and armor _foe's best attack takes on average, twice if a hit kills
    function threat( _foe, _target ) {
        local left = ::Math.maxf(1.0, _target.getHitpoints()
            + _target.getArmor(::Const.BodyPart.Head) + _target.getArmor(::Const.BodyPart.Body));
        local ret = 0.0;
        foreach (s in _foe.getSkills().queryActives()) {
            if (!s.isAttack()) continue;
            local d = s.getExpectedDamage(_target), hp = d.HitpointDamage + d.DirectDamage;
            local t = s.getHitchance(_target) / 100.0 * ::Math.minf(1.0, (hp + d.ArmorDamage) / left);
            ret = ::Math.maxf(ret, hp >= _target.getHitpoints() ? t * 2 : t);
        }
        return ret;
    }

    function maxRange( _actor ) {
        local ret = 1;
        foreach (s in _actor.getSkills().queryActives()) if (s.isAttack()) ret = ::Math.max(ret, s.getMaxRange());
        return ret;
    }

    // A foe who can't get to the taunter attacks the ally holding him anyway: rooted, or held by more than two
    // zones of control, which the AI never walks out of
    function canCome( _entity, _target ) {
        local tile = _target.getTile();
        if (tile.getDistanceTo(_entity.getTile()) <= maxRange(_target)) return true;
        return !_target.getCurrentProperties().IsRooted
            && tile.getZoneOfControlCountOtherThan(_target.getAlliedFactions()) <= 2;
    }

    // What taunt takes off the most threatened ally within the foe's reach onto him: it hits one, a crowd of them
    // doesn't outweigh an attack; Reforged's defense debuff makes an adjacent foe worth it alone, unless it'd leave
    // an ally he threatens less for him
    function threatScore( _entity, _target ) {
        local reach = maxRange(_target), mine = threat(_target, _entity), score = 0.0, sturdier = false;
        foreach (a in ::Tactical.Entities.getInstancesOfFaction(_entity.getFaction())) {
            if (a.getID() == _entity.getID() || !a.isAlive() || a.getTile().getDistanceTo(_target.getTile()) > reach) continue;
            local more = threat(_target, a) - mine;
            if (more > 0) score = ::Math.maxf(score, more * 10);  // a tenth more per blow weighs as a Shieldwall
            else sturdier = true;
        }
        if (score == 0 && sturdier) return 0.0;
        if (::Hooks.hasMod("mod_reforged") && _target.getTile().getDistanceTo(_entity.getTile()) == 1) score += 0.5;
        return score;
    }

    function onEvaluate( _entity ) {
        m.Skill = null;
        m.TargetTile = null;
        if (_entity.getActionPoints() < ::Const.Movement.AutoEndTurnBelowAP) return 0;
        if (_entity.getMoraleState() == ::Const.MoraleState.Fleeing) return 0;
        if (_entity.getHitpoints() < _entity.getHitpointsMax() / 2) return 0;
        // Taunt, then walk, leaves the ally it was for: taunt once done walking, as the AI picks among close scores
        local walk = getAgent().getBehavior(::Const.AI.Behavior.ID.EngageMelee);
        if (walk != null && walk.getScore() > 0) return 0;
        local skill = selectSkill(m.PossibleSkills);
        if (skill == null) return 0;

        local myTile = _entity.getTile();
        local best = null, bestScore = 0.0;
        foreach (target in queryTargetsInMeleeRange(skill.getMinRange(), skill.getMaxRange(), skill.getMaxLevelDifference())) {
            if (target.isNonCombatant() || target.getMoraleState() == ::Const.MoraleState.Fleeing) continue;
            if (target.getCurrentProperties().IsStunned || target.getSkills().hasSkill("effects.taunted")) continue;
            if (!skill.onVerifyTarget(myTile, target.getTile()) || !canCome(_entity, target)) continue;
            local score = threatScore(_entity, target);
            if (score > bestScore) {
                best = target;
                bestScore = score;
            }
        }
        if (best == null) return 0;

        m.Skill = skill;
        m.TargetTile = best.getTile();
        return ::Const.AI.Behavior.Score.AP_Taunt * bestScore * getFatigueScoreMult(skill)
            * ::Math.maxf(0.25, getProperties().OverallDefensivenessMult) * getProperties().BehaviorMult[m.ID];
    }

    function onExecute( _entity ) {
        if (m.TargetTile != null && m.TargetTile.IsOccupiedByActor) {
            if (::Const.AI.VerboseMode)
                this.logInfo("* " + _entity.getName() + ": Taunting " + m.TargetTile.getEntity().getName() + "!");
            m.Skill.use(m.TargetTile);
            if (_entity.isAlive() && !_entity.isHiddenToPlayer()) getAgent().declareAction();
        }
        m.Skill = null;
        m.TargetTile = null;
        return true;
    }
});
