// Radius of each song and what an ally in a fight gains from it: 2 for the resolve,
// more when he is shaken
local songs = {
    ["actives.bard_play"] = { // Proper Bard
        Radius = @(_skill) ::Bard.Play.Range,
        function gain(_ally, _entity) {
            local song = _ally.getSkills().getSkillByID("effects.bard_song");
            if (song != null && song.m.TurnsLeft >= ::Bard.Play.Turns) return 0;
            return _ally.getFatigue() >= ::Bard.Play.FatigueRelief ? 3 : 2;
        }
    },
    ["actives.hd_battle_song"] = { // Hardened
        Radius = @(_skill) _skill.m.HD_Radius,
        function gain(_ally, _entity) {
            // Stacks with his own song only
            local song = _ally.getSkills().getSkillByID("effects.rf_inspired_by_song");
            if (song == null) return 2;
            local musician = song.m.Musician;
            return !::std.Util.isNull(musician) && musician.getID() == _entity.getID() ? 2 : 0;
        }
    }
};
local possibleSkills = [];
foreach (id, _ in songs) possibleSkills.push(id);

// A bard plays for the allies in a fight, comes closer when all of them are out of earshot
this.autopilot_play_song <- this.inherit("scripts/ai/tactical/behaviors/ai_boost_stamina", {
    m = {
        FoeRange = 5,
        Radius = 0
    },
    function create() {
        this.m.ID = ::Const.AI.Behavior.ID.AP_PlaySong;
        this.m.Order = ::Const.AI.Behavior.Order.AP_PlaySong;
        this.m.PossibleSkills = possibleSkills;
        this.behavior.create();
    }

    function getSong(_entity) {
        foreach (id in this.m.PossibleSkills) {
            local skill = _entity.getSkills().getSkillByID(id);
            if (skill != null) return skill;
        }
        return null;
    }

    function getFighters(_entity) {
        local foes = [];
        foreach (o in this.getAgent().getKnownOpponents())
            if (::std.Actor.isValidTarget(o.Actor)) foes.push(o.Actor.getTile());
        local id = _entity.getID(), range = this.m.FoeRange;
        return ::Tactical.Entities.getInstancesOfFaction(_entity.getFaction()).filter(
            function (_, a) {
                if (a.getID() == id || !::std.Actor.isValidTarget(a)) return false;
                if (a.getMoraleState() == ::Const.MoraleState.Ignore) return false;
                local tile = a.getTile();
                foreach (foe in foes) if (foe.getDistanceTo(tile) <= range) return true;
                return false;
            });
    }

    function onEvaluate(_entity) {
        this.m.Skill = null;
        this.m.TargetTile = null;
        if (_entity.getActionPoints() < ::Const.Movement.AutoEndTurnBelowAP) return 0;
        if (_entity.getMoraleState() == ::Const.MoraleState.Fleeing) return 0;
        local skill = this.getSong(_entity);
        if (skill == null) return 0;

        local song = songs[skill.getID()], radius = song.Radius(skill), myTile = _entity.getTile();
        local score = ::Const.AI.Behavior.Score.AP_PlaySong
            * this.getProperties().BehaviorMult[this.m.ID];
        local gain = 0, nearest = null, distance = null;
        foreach (a in this.getFighters(_entity)) {
            local d = a.getTile().getDistanceTo(myTile);
            if (distance == null || d < distance) {
                nearest = a.getTile();
                distance = d;
            }
            if (d > radius) continue;
            local worth = song.gain(a, _entity);
            if (worth > 0)
                gain += worth + ::Math.max(0, ::Const.MoraleState.Steady - a.getMoraleState());
        }
        if (nearest == null) return 0;

        if (distance > radius) {
            if (_entity.getCurrentProperties().IsRooted || _entity.m._autopilot.careful
                || myTile.hasZoneOfControlOtherThan(_entity.getAlliedFactions())) return 0;
            local cost = ::Autopilot.walkCost(_entity, nearest, radius);
            if (cost == null || cost.Tiles == 0) return 0;
            this.m.TargetTile = nearest;
            this.m.Radius = radius;
            return score * 0.5;
        }
        if (gain == 0 || !skill.isUsable() || !skill.isAffordable()) return 0;
        this.m.Skill = skill;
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
        return true;
    }
});
