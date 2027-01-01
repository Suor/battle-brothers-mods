// Radius of each song and what an ally in a fight gains from it: 4 for the resolve,
// more when he is shaken. Those with IsForAllies are heard by all of them, others by his faction
local songs = {
    ["actives.bard_play"] = { // Proper Bard
        IsForAllies = true
        Radius = @(_skill) _skill.m.Radius,
        function gain(_ally, _entity) {
            local song = _ally.getSkills().getSkillByID("effects.bard_song");
            if (song != null && song.m.TurnsLeft >= ::Bard.Play.Turns) return 0;
            // A song still on only gets longer
            return (song == null ? 4 : 1)
                + (_ally.getFatigue() >= ::Bard.Play.FatigueRelief ? 1 : 0);
        }
    },
    ["actives.hd_battle_song"] = { // Hardened
        IsForAllies = false
        Radius = @(_skill) _skill.m.HD_Radius,
        function gain(_ally, _entity) {
            // Stacks with his own song only
            local song = _ally.getSkills().getSkillByID("effects.rf_inspired_by_song");
            if (song == null) return 4;
            local musician = song.m.Musician;
            return !::std.Util.isNull(musician) && musician.getID() == _entity.getID() ? 2 : 0;
        }
    }
};
songs["actives.bard_horn"] <- songs["actives.bard_play"];
songs["actives.bard_drum"] <- {
    IsForAllies = true
    Radius = @(_skill) _skill.m.Radius,
    // Twice the relief of a song, no resolve
    gain = @(_ally, _entity) _ally.getSkills().hasSkill("effects.bard_drum") ? 0
        : _ally.getFatigue() >= ::Bard.Drum.FatigueRelief ? 2 : 0
};
songs["actives.bard_frenzy"] <- {
    IsForAllies = true
    Radius = @(_skill) _skill.m.Radius,
    // While it lasts it only shocks more foes, the tired need rest more
    gain = @(_ally, _entity) _ally.getSkills().hasSkill("effects.bard_frenzy") ? 1 : 3
};
songs["actives.bard_rousing"] <- {
    IsForAllies = true
    Radius = @(_skill) _skill.m.Radius,
    // As the plain song for one to shake something off, more for one to get his turn back
    function gain(_ally, _entity) {
        local skills = _ally.getSkills(), ret = 0;
        foreach (id in ::Bard.Rousing.Cures) if (skills.hasSkill(id)) ret = 5;
        return skills.hasSkill("effects.sleeping") || skills.hasSkill("effects.horrified")
            ? 20 : ret;
    }
};
local possibleSkills = [];
foreach (id, _ in songs) possibleSkills.push(id);

// A bard plays for the allies in a fight, from where more of them hear him at little risk
this.autopilot_play_song <- this.inherit("scripts/ai/tactical/behaviors/ai_boost_stamina", {
    m = {
        FoeRange = 5,
        MaxChecks = 32,
        MaxDanger = 0.9, // Under a single free foe in reach
        DangerMult = 4.0,
        Radius = 0
    },
    function create() {
        this.m.ID = ::Const.AI.Behavior.ID.AP_PlaySong;
        this.m.Order = ::Const.AI.Behavior.Order.AP_PlaySong;
        this.m.PossibleSkills = possibleSkills;
        this.behavior.create();
        this.m.IsThreaded = true;
    }

    // The song giving the most with its listeners
    function getSong(_entity) {
        local best = null, most = -1;
        foreach (id in this.m.PossibleSkills) {
            local skill = _entity.getSkills().getSkillByID(id);
            if (skill == null || skill.isHidden()) continue;
            local listeners = this.getListeners(_entity, songs[id]), total = 0;
            foreach (l in listeners) total += l.Gain;
            if (total <= most) continue;
            most = total;
            best = {Skill = skill, Listeners = listeners};
        }
        return best;
    }

    // Allies in a fight with something to gain from the song
    function getListeners(_entity, _song) {
        local foes = [], ret = [];
        foreach (o in this.getAgent().getKnownOpponents())
            if (::std.Actor.isValidTarget(o.Actor)) foes.push({
                Tile = o.Actor.getTile()
                // Wolves bite from farther off in a turn, a tile takes 2 AP at least
                Range = ::Math.max(this.m.FoeRange, o.Actor.getActionPointsMax() / 2 + 1)
            });
        foreach (actors in ::Tactical.Entities.getAllInstances()) foreach (a in actors) {
            if (a.getID() == _entity.getID() || !::std.Actor.isValidTarget(a)) continue;
            if (_song.IsForAllies ? !a.isAlliedWith(_entity) || a.isNonCombatant()
                : a.getFaction() != _entity.getFaction()) continue;
            local morale = a.getMoraleState(), tile = a.getTile();
            if (morale == ::Const.MoraleState.Ignore) continue;
            if (!::std.Array.any(foes, @(foe) foe.Tile.getDistanceTo(tile) <= foe.Range)) continue;
            local gain = _song.gain(a, _entity);
            if (gain == 0) continue;
            gain += ::Math.max(0, ::Const.MoraleState.Steady - morale);
            ret.push({Tile = tile, Gain = gain});
        }
        return ret;
    }

    function getGain(_listeners, _tile, _radius) {
        local gain = 0;
        foreach (l in _listeners) if (l.Tile.getDistanceTo(_tile) <= _radius) gain += l.Gain;
        return gain;
    }

    // A walk's score grows with allies near the foe, not with its use: count the blow he walks for
    function weighWalks(_entity) {
        local attack = _entity.getSkills().getAttackOfOpportunity();
        if (attack == null) return;
        foreach (name in ["EngageMelee", "AP_MoveEngage"]) {
            local walk = this.getAgent().getBehavior(::Const.AI.Behavior.ID[name]);
            if (walk == null || walk.getScore() == 0
                || ::std.Util.isNull(walk.m.TargetActor)) continue;
            local blow = ::Const.AI.Behavior.Score.Attack * this.getFatigueScoreMult(attack)
                * this.queryTargetValue(_entity, walk.m.TargetActor, attack);
            walk.m.Score = ::Math.minf(walk.getScore(), blow);
        }
    }

    // As ai_engage_ranged sees it, but a foe held by an ally hardly counts: he rarely walks off
    function getDanger(_foes, _tile, _entity) {
        local danger = 0.0;
        foreach (foe in _foes) {
            if (foe.getTile().getDistanceTo(_tile) <= foe.getIdealRange()) {
                danger += 6.0;
                continue;
            }
            local d = this.queryActorTurnsNearTarget(foe, _tile, _entity);
            if (d.Turns > 1.0) continue;
            danger += d.InZonesOfControl > 0 ? 0.05 : 1.0 + (1.0 - d.Turns) * 3.0;
        }
        return danger;
    }

    // Tiles a turn's walk may reach where the song is worth over _min, the best first
    function getSpots(_entity, _listeners, _radius, _min) {
        local ap = _entity.getActionPoints(), myTile = _entity.getTile(), tiles = [], ret = [];
        // A tile takes 2 AP at least
        ::Tactical.queryTilesInRange(myTile, 1, ::Math.max(1, ap / 2), false, [],
            @(_tile, _tag) _tag.push(_tile), tiles);
        foreach (tile in tiles) {
            if (!tile.IsEmpty
                || tile.hasZoneOfControlOtherThan(_entity.getAlliedFactions())) continue;
            local gain = this.getGain(_listeners, tile, _radius);
            if (gain > _min)
                ret.push({Tile = tile, Gain = gain, Dist = tile.getDistanceTo(myTile)});
        }
        ret.sort(@(a, b) b.Gain <=> a.Gain || a.Dist <=> b.Dist);
        return ret;
    }

    function onEvaluate(_entity) {
        // Function is a generator.
        this.m.Skill = null;
        this.m.TargetTile = null;
        if (_entity.getActionPoints() < ::Const.Movement.AutoEndTurnBelowAP) return 0;
        if (_entity.getMoraleState() == ::Const.MoraleState.Fleeing) return 0;
        local pick = this.getSong(_entity);
        if (pick == null) return 0;

        local skill = pick.Skill, listeners = pick.Listeners;
        local song = songs[skill.getID()], radius = song.Radius(skill), myTile = _entity.getTile();
        local keepSafe = this.getAgent().getBehavior(::Const.AI.Behavior.ID.KeepSafe);
        local foes = this.getPotentialDanger(false);
        local danger = this.getDanger(foes, myTile, _entity);
        if (danger <= this.m.MaxDanger && !_entity.m._autopilot.careful) keepSafe.m.Score = 0;
        if (listeners.len() == 0) return 0;
        local score = ::Const.AI.Behavior.Score.AP_PlaySong
            * this.getProperties().BehaviorMult[this.m.ID];
        local gain = this.getGain(listeners, myTile, radius);
        local canPlay = skill.isUsable() && skill.isAffordable();
        // A song next turn is worth a half of the one now
        local worth = canPlay ? gain : gain * 0.5;
        // After playing here he gets to a better place all the same, a turn later
        local laterMult = canPlay && gain > 0 ? 0.25 : 0.5;

        if (!_entity.getCurrentProperties().IsRooted && !_entity.m._autopilot.careful
            && !myTile.hasZoneOfControlOtherThan(_entity.getAlliedFactions())) {
            // With no line to stand behind he'd only run
            local flee = danger > this.m.MaxDanger
                && this.getProperties().BehaviorMult[::Const.AI.Behavior.ID.KeepSafe] > 0;
            local limit = flee ? this.m.MaxDanger : ::Math.maxf(this.m.MaxDanger, danger);
            local best = null, checks = 0;
            local bestWorth = flee ? 0 : worth / (1 + danger * this.m.DangerMult);
            local fatigueLeft = _entity.getFatigueMax() - _entity.getFatigue();
            yield null;

            local time = ::Time.getExactTime();
            foreach (spot in this.getSpots(_entity, listeners, radius, bestWorth)) {
                if (spot.Gain <= bestWorth || checks >= this.m.MaxChecks) break;
                if (this.isAllottedTimeReached(time)) {
                    yield null;
                    time = ::Time.getExactTime();
                }
                local cost = ::Autopilot.walkCost(_entity, spot.Tile);
                if (cost == null || !cost.IsComplete) continue;
                local plays = canPlay
                    && fatigueLeft >= cost.FatigueRequired + skill.getFatigueCost()
                    && _entity.getActionPoints() >= cost.ActionPointsRequired
                        + skill.getActionPointCost();
                local spotWorth = plays ? spot.Gain : spot.Gain * laterMult;
                if (spotWorth <= bestWorth) continue;
                checks++;
                local spotDanger = this.getDanger(foes, spot.Tile, _entity);
                spotWorth /= 1 + spotDanger * this.m.DangerMult;
                if (spotDanger > limit || spotWorth <= bestWorth) continue;
                best = spot.Tile;
                bestWorth = spotWorth;
            }
            if (best != null) {
                this.m.TargetTile = best;
                this.m.Radius = 0;
                score *= 0.1 * bestWorth;
                if (flee) {
                    score = ::Math.maxf(score, keepSafe.getScore());
                    keepSafe.m.Score = 0;
                }
                if (canPlay) this.weighWalks(_entity);
                return score;
            }

            // Playing first would leave no AP to walk off
            if (flee && keepSafe.getScore() > 0) return 0;

            // Everybody is over a turn away
            if (gain == 0 && !flee) {
                local nearest = null;
                foreach (l in listeners)
                    if (nearest == null || l.Tile.getDistanceTo(myTile)
                        < nearest.getDistanceTo(myTile)) nearest = l.Tile;
                local cost = ::Autopilot.walkCost(_entity, nearest, radius);
                // Danger misses the foes surrounded or rooted
                if (cost == null || cost.Tiles == 0
                    || cost.End.hasZoneOfControlOtherThan(_entity.getAlliedFactions())
                    || this.getDanger(foes, cost.End, _entity) > limit) return 0;
                this.m.TargetTile = nearest;
                this.m.Radius = radius;
                return score * 0.5;
            }
        }
        if (gain == 0 || !canPlay) return 0;
        this.m.Skill = skill;
        this.weighWalks(_entity);
        // As vanilla's rally: 0.1 of the base score per point
        return score * 0.1 * gain * this.getFatigueScoreMult(skill);
    }

    function onExecute(_entity) {
        if (this.m.TargetTile == null) return this.ai_boost_stamina.onExecute(_entity);
        if (this.m.IsFirstExecuted) {
            // Sets the navigator's path
            local cost = ::Autopilot.walkCost(_entity, this.m.TargetTile, this.m.Radius);
            if (cost == null) return true;
            this.m.IsFirstExecuted = false;
            return false;
        }
        if (::Tactical.getNavigator().travel(_entity, _entity.getActionPoints(),
            _entity.getFatigueMax() - _entity.getFatigue())) return false;
        this.m.TargetTile = null;
        _entity.m._autopilot.stepped <- ::Time.getRound();
        return true;
    }
});
