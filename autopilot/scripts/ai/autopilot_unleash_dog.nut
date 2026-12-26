this.autopilot_unleash_dog <- this.inherit("scripts/ai/tactical/behavior", {
    m = {
        PossibleSkills = [
            "actives.unleash_wardog"
            "actives.unleash_wolf"
            "actives.unleash_direwolf"   // North Expansion
            "actives.unleash_companion"  // AC Legends
            "actives.ph_unleash_dreadwolf"  // Pandora's Hobby
            // Legends
            "actives.legend_unleash_hound"
            "actives.legend_unleash_sighthound"
            "actives.legend_unleash_wolf"
            "actives.legend_unleash_white_wolf"
            "actives.legend_unleash_bear"
            "actives.legend_unleash_warbear"
        ],
        Skill = null,
        TargetTile = null,
        Mode = "atwill",  // or "defensive", only when hard pressed, or "chase"; set from the "dogsMode" setting
    },
    function create()
    {
        this.m.ID = this.Const.AI.Behavior.ID.AP_UnleashDog;
        this.m.Order = this.Const.AI.Behavior.Order.AP_UnleashDog;
        this.behavior.create();
    }

    function onEvaluate( _entity )
    {
        this.m.Skill = null;
        this.m.TargetTile = null;

        local score = ::Const.AI.Behavior.Score.AP_UnleashDog;
        score *= this.getProperties().BehaviorMult[this.m.ID];

        if (_entity.getActionPoints() < this.Const.Movement.AutoEndTurnBelowAP) {
            return this.Const.AI.Behavior.Score.Zero;
        }
        if (_entity.getMoraleState() == this.Const.MoraleState.Fleeing) {
            return this.Const.AI.Behavior.Score.Zero;
        }

        // This also checks whether there is enough AP and Fatigue
        this.m.Skill = this.selectSkill(this.m.PossibleSkills);
        if (this.m.Skill == null) return this.Const.AI.Behavior.Score.Zero;
        // score *= this.getFatigueScoreMult(this.m.Skill);

        if (_entity.getSkills().hasSkill("background.houndmaster")) score *= 2;
        if (_entity.getSkills().hasSkill("background.companions_beastmaster")) score *= 3; // AC
        if (_entity.getSkills().hasSkill("trait.wolfmaster")) score *= 10; // North Expansion

        local spot = ::Autopilot.summonSpot(this, _entity, this.m.Skill);
        if (spot == null) return this.Const.AI.Behavior.Score.Zero;
        this.m.TargetTile = spot.Tile;

        // Kept for running down a rout
        if (m.Mode == "chase") {
            local fleeing = getAgent().getKnownOpponents().filter(@(_, o) !::std.Util.isNull(o.Actor)
                && o.Actor.getMoraleState() == ::Const.MoraleState.Fleeing);
            return fleeing.len() >= 2 ? score : ::Const.AI.Behavior.Score.Zero;
        }

        // Count allies and enemies around us
        local myTile = _entity.getTile();
        local us = 1, enemies = 0;
        foreach (actor in ::std.Tile.iterAdjacentActors(myTile)) {
            if (actor.isAlliedWith(_entity)) us++;
            else enemies++;
        }

        if (enemies > us) {
            ::logInfo("Defending with dog")
            // TODO: adjust score if having backstabber/underdog
            score *= enemies / us;
            return score;
        }
        if (enemies > 0 && (_entity.getHitpointsPct() < 0.5
                        || _entity.getSkills().hasSkillOfType(::Const.SkillType.TemporaryInjury))) {
            ::logInfo("Saving myself with dog")
            return score * 2;
        }

        local q = {
            Self = this
            Actor = _entity
            Weak = 0
            Strong = 0
        };
        ::Tactical.queryActorsInRange(myTile, 1, 7, this.onCollectWeak, q);
        delete q.Self;
        delete q.Actor;

        // Let the dog take some of them on before the lines meet, ahead of walking up to them
        if (q.Weak + q.Strong > 0 && isCompanyOutnumbered()) {
            ::logInfo("Evening the odds with dog")
            return score * 5;
        }

        if (m.Mode == "defensive") return ::Const.AI.Behavior.Score.Zero;

        // Go for goblins, geists, alps, fleeing and ranged enemies
        if (q.Weak > q.Strong) {
            ::logInfo("Bullying with dog")
            return score / 2 * (q.Weak - q.Strong) //* this.getFatigueScoreMult(this.m.Skill);
        }

        // Do not feel outnumbered and nobody to bully, maybe unleash just for fun :)
        // NOTE: we need this condition or this will happen all the time on low AP
        if (_entity.getActionPoints() >= _entity.getActionPointsMax()) {
            ::logInfo("Playing with dog")
            return 10 + enemies * score / 10;
        }

        return ::Const.AI.Behavior.Score.Zero;
    }

    // More foes in the battle than of us, dogs let out included, those fleeing don't count
    function isCompanyOutnumbered()
    {
        local fights = @(a) !::std.Util.isNull(a) && a.isAlive()
            && a.getMoraleState() != ::Const.MoraleState.Fleeing;
        return getAgent().getKnownOpponents().filter(@(_, o) fights(o.Actor)).len()
            > getAgent().getKnownAllies().filter(@(_, a) fights(a)).len();
    }

    function onCollectWeak( _actor, _tag )
    {
        if (!_actor.isAlive() || !_actor.isAttackable())
        {
            return;
        }

        if (!_actor.getTile().IsVisibleForEntity || _actor.isAlliedWith(_tag.Actor))
        {
            return;
        }

        local type = _actor.getType()
        if (type == ::Const.EntityType.Ghost
            || type == ::Const.EntityType.Alp
            || type == ::Const.EntityType.Spider
            // || type == ::Const.EntityType.Ghoul && _actor.getSize() == 1
            || _actor.m.Flags.has("goblin")
            || _actor.getMoraleState() == ::Const.MoraleState.Fleeing
            || _tag.Self.isRangedUnit(_actor)
            || _actor.getHitpointsPct() <= 0.25
        ) {
            _tag.Weak++;
            // _tag.Targets.push(_actor);
        } else {
            _tag.Strong++;
        }
    }

    function onExecute( _entity )
    {
        if (this.Const.AI.VerboseMode) {
            ::logInfo("* " + _entity.getName()
                + ": Unleashes " + (this.m.Skill.m.Item == null ? this.m.Skill : this.m.Skill.m.Item).getName() + "!");
        }

        this.m.Skill.use(this.m.TargetTile);

        if (!_entity.isHiddenToPlayer()) {
            this.getAgent().declareAction();
        }

        this.m.Skill = null;
        this.m.TargetTile = null;
        return true;
    }
});
