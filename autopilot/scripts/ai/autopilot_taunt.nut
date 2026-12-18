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
            if (!s.isAttack() || !s.onVerifyTarget(_foe.getTile(), _target.getTile())) continue;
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

    // A blow at least even odds to finish a foe beats pulling one off an ally
    function canFinish( _entity ) {
        local myTile = _entity.getTile(), ap = _entity.getActionPoints();
        foreach (s in _entity.getSkills().queryActives()) {
            if (!s.isAttack() || !s.isUsable() || s.getActionPointCost() > ap) continue;
            foreach (foe in queryTargetsInMeleeRange(s.getMinRange(), s.getMaxRange(), s.getMaxLevelDifference())) {
                if (!s.onVerifyTarget(myTile, foe.getTile()) || s.getHitchance(foe) < 50) continue;
                local d = s.getExpectedDamage(foe);
                if (d.HitpointDamage + d.DirectDamage >= foe.getHitpoints()) return true;
            }
        }
        return false;
    }

    // What taunt takes off the most threatened ally within the foe's range onto him: it hits one, a crowd of them
    // doesn't outweigh an attack
    function threatScore( _entity, _target ) {
        local range = maxRange(_target), mine = threat(_target, _entity), score = 0.0;
        // Foes he taunted already come at him too
        foreach (f in ::Tactical.Entities.getAllInstancesAsArray()) {
            if (!f.isAlive() || f.isAlliedWith(_entity) || !f.getSkills().hasSkill("effects.taunted")) continue;
            local o = f.getAIAgent().getForcedOpponent();
            if (o != null && o.getID() == _entity.getID()) mine += threat(f, _entity);
        }
        foreach (a in ::Tactical.Entities.getInstancesOfFaction(_entity.getFaction())) {
            if (a.getID() == _entity.getID() || !a.isAlive() || a.getTile().getDistanceTo(_target.getTile()) > range) continue;
            // Squared, so a share near death outweighs the same gap between two whole bros
            local more = ::Math.pow(threat(_target, a), 2) - ::Math.pow(mine, 2);
            if (more > 0) score = ::Math.maxf(score, more * 10);  // a tenth more per blow weighs as a Shieldwall
        }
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
        if (skill == null || canFinish(_entity)) return 0;

        local myTile = _entity.getTile();
        local best = null, bestScore = 0.0;
        foreach (target in queryTargetsInMeleeRange(skill.getMinRange(), skill.getMaxRange(), skill.getMaxLevelDifference())) {
            if (target.isNonCombatant() || target.getMoraleState() == ::Const.MoraleState.Fleeing) continue;
            if (target.getCurrentProperties().IsStunned || target.getSkills().hasSkill("effects.taunted")) continue;
            if (!skill.onVerifyTarget(myTile, target.getTile())) continue;
            // A foe with an ally in range strikes him rather than walk to the taunter
            if (target.getTile().getDistanceTo(myTile) > maxRange(target)) continue;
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
