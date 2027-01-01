// A thrower steps where he has a better throw at no more risk, and doesn't charge while he has one.
// Not ai_engage_ranged: it minds neither distance nor hit chance, so suits bows,
// and having it keeps a bro from drawing his melee weapon with nobody to throw at.
// Walks and sees danger as a bard.
this.autopilot_throw_spot <- this.inherit("scripts/ai/autopilot_play_song", {
    m = {
        MinGain = 1.2 // Times better a spot is to be worth a step
    },
    function create() {
        this.autopilot_play_song.create();
        this.m.ID = ::Const.AI.Behavior.ID.AP_ThrowSpot;
        this.m.Order = ::Const.AI.Behavior.Order.AP_ThrowSpot;
    }

    function getThrow(_entity) {
        local attack = this.getAgent().getBehavior(::Const.AI.Behavior.ID.AttackDefault);
        foreach (id in attack.m.PossibleSkills) {
            local skill = _entity.getSkills().getSkillByID(id);
            if (skill == null || !skill.isRanged() || !skill.isUsable()) continue;
            // Not a spare thrown from the bag, those have no ammo
            local item = skill.getItem();
            if (item != null && item.isItemType(::Const.Items.ItemType.RangedWeapon)) return skill;
        }
        return null;
    }

    // The best target's score for a throw from _tile
    function getScoreAt(_entity, _skill, _tile) {
        local targets = this.queryTargetsInMeleeRange(_skill.getMinRange(),
            _skill.getMaxRange() + _tile.Level, _skill.getMaxLevelDifference(), _tile);
        local vision = _entity.getCurrentProperties().getVision();
        targets = targets.filter(@(_, t) _tile.hasLineOfSightTo(t.getTile(), vision));
        if (targets.len() == 0) return 0;

        // Hit chance and the rest go by where he stands, so he does for a moment.
        // The frame, so that an error inside can't leave him there
        local actor = typeof _entity == "instance" ? _entity.get() : _entity;
        local getTile = actor.getTile, own = actor.rawin("getTile"), frame = ::Time.getFrame();
        actor.getTile <- @() ::Time.getFrame() == frame ? _tile : getTile.call(actor);
        local best = this.bad_queryBestRangedTarget(_entity, _skill, targets);
        if (own) actor.getTile = getTile;
        else delete actor.getTile;
        return ::Math.maxf(0, best.Score);
    }

    function countThrows(_entity, _skill, _cost = null) {
        local ap = _entity.getActionPoints();
        local fatigue = _entity.getFatigueMax() - _entity.getFatigue();
        if (_cost != null) {
            ap -= _cost.ActionPointsRequired;
            fatigue -= _cost.FatigueRequired;
        }
        // A perk might make a throw free
        return ::Math.min(_skill.getItem().getAmmo(),
            ::Math.min(ap / ::Math.max(1, _skill.getActionPointCost()),
                fatigue / ::Math.max(1, _skill.getFatigueCost())));
    }

    // Free tiles a turn's walk may reach, the nearest first
    function getTiles(_entity) {
        local myTile = _entity.getTile(), tiles = [], allied = _entity.getAlliedFactions();
        // A tile takes 2 AP at least
        ::Tactical.queryTilesInRange(myTile, 1, ::Math.max(1, _entity.getActionPoints() / 2),
            false, [], @(_tile, _tag) _tag.push(_tile), tiles);
        tiles = tiles.filter(@(_, t) t.IsEmpty && !t.hasZoneOfControlOtherThan(allied));
        tiles.sort(@(a, b) a.getDistanceTo(myTile) <=> b.getDistanceTo(myTile));
        return tiles;
    }

    function isFoeNear(_entity) {
        local myTile = _entity.getTile();
        foreach (o in this.getAgent().getKnownOpponents())
            if (::std.Actor.isValidTarget(o.Actor)
                && o.Actor.getTile().getDistanceTo(myTile) <= this.m.FoeRange) return true;
        return false;
    }

    function silence(_names) {
        foreach (name in _names) {
            local behavior = this.getAgent().getBehavior(::Const.AI.Behavior.ID[name]);
            if (behavior != null) behavior.m.Score = 0;
        }
    }

    // Does his walk to melee end where a foe free to come gets him? Shooters needn't come
    function isWalkRisky(_entity, _foes) {
        local walk = this.getAgent().getBehavior(::Const.AI.Behavior.ID.EngageMelee);
        if (walk == null || walk.getScore() == 0 || walk.m.IsWaitingBeforeMove
            || walk.m.TargetTile == null || !::Autopilot.foesCome()) return false;
        local cost = ::Autopilot.walkCost(_entity, walk.m.TargetTile, walk.m.TargetDistance);
        // A blow landing late might have killed one
        local foes = _foes.filter(@(_, foe) ::std.Actor.isValidTarget(foe)
            && !foe.isArmedWithRangedWeapon());
        return cost != null && this.getDanger(foes, cost.End, _entity) > this.m.MaxDanger;
    }

    function onEvaluate(_entity) {
        // Function is a generator.
        this.m.TargetTile = null;
        this.m.Radius = 0;
        if (_entity.getActionPoints() < ::Const.Movement.AutoEndTurnBelowAP) return 0;
        if (_entity.getMoraleState() == ::Const.MoraleState.Fleeing) return 0;
        // Out of javelins or in a foe's zone of control
        local skill = this.getThrow(_entity);
        if (skill == null) return 0;

        local myTile = _entity.getTile();
        local foes = this.getPotentialDanger(false);
        local danger = this.getDanger(foes, myTile, _entity);
        local throws = this.countThrows(_entity, skill);
        // A throw next turn is worth a half of the one now
        local worth = this.getScoreAt(_entity, skill, myTile) * (throws || 0.5)
            / (1 + danger * this.m.DangerMult);
        // Foes the company waits for come within his throw by themselves
        local waits = ::Autopilot.placeOf(_entity) != null
            && ::Tactical.State.m.autopilot_Order.stays;
        yield null;

        local best = null, bestScore = 0, bestWorth = worth * this.m.MinGain;
        if (!_entity.getCurrentProperties().IsRooted) {
            local limit = ::Math.maxf(this.m.MaxDanger, danger), checks = 0;
            local time = ::Time.getExactTime();
            foreach (tile in this.getTiles(_entity)) {
                if (checks >= this.m.MaxChecks) break;
                if (this.isAllottedTimeReached(time)) {
                    yield null;
                    time = ::Time.getExactTime();
                    // A blow landing late might have killed one
                    foes = foes.filter(@(_, foe) ::std.Actor.isValidTarget(foe));
                }
                local score = this.getScoreAt(_entity, skill, tile);
                if (score * ::Math.maxf(0.5, throws) <= bestWorth) continue;
                checks++;
                local cost = ::Autopilot.walkCost(_entity, tile);
                if (cost == null || !cost.IsComplete) continue;
                local left = this.countThrows(_entity, skill, cost);
                if (left == 0 && (worth > 0 || waits)) continue;
                local spotWorth = score * (left || 0.5);
                if (spotWorth <= bestWorth) continue;
                local spotDanger = this.getDanger(foes, tile, _entity);
                spotWorth /= 1 + spotDanger * this.m.DangerMult;
                if (spotDanger > limit || spotWorth <= bestWorth) continue;
                best = tile;
                bestScore = score;
                bestWorth = spotWorth;
            }
        }

        local canThrow = throws > 0 && worth > 0;
        if (best != null || canThrow
            || _entity.m._autopilot.behindLine && this.isFoeNear(_entity))
            this.silence(["EngageMelee", "AP_MoveEngage"]);
        else if (_entity.m._autopilot.behindLine && this.isWalkRisky(_entity, foes)) {
            this.silence(["AP_MoveEngage"]);
            // Others might have met the foes by then
            if (_entity.isAbleToWait()) this.getAgent().getBehavior(
                ::Const.AI.Behavior.ID.EngageMelee).m.IsWaitingBeforeMove = true;
            else this.silence(["EngageMelee"]);
        }
        if (best != null || canThrow) this.silence(["SwitchToMelee"]);
        // Nor does he walk for a song of the next turn, unless to safety
        local song = this.getSong(_entity);
        if (canThrow && danger <= this.m.MaxDanger
            && song != null && !song.Skill.isAffordable()) this.silence(["AP_PlaySong"]);
        if (best == null) return 0;
        this.silence(["AttackDefault"]);
        this.m.TargetTile = best;
        // As the throw itself is scored
        return ::Const.AI.Behavior.Score.AP_ThrowSpot * bestScore
            * this.getProperties().BehaviorMult[this.m.ID];
    }
});
