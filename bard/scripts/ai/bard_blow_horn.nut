// Blows the horn once a fight is on, for two fellows at least with no song in their ears
this.bard_blow_horn <- this.inherit("scripts/ai/tactical/behaviors/ai_boost_stamina", {
    m = {
        FoeRange = 4,
        MinListeners = 2
    },
    function create() {
        this.ai_boost_stamina.create();
        this.m.PossibleSkills = ["actives.bard_horn"];
    }

    function onEvaluate(_entity) {
        this.m.Skill = null;
        if (_entity.getActionPoints() < ::Const.Movement.AutoEndTurnBelowAP
            || _entity.getMoraleState() == ::Const.MoraleState.Fleeing) return 0;
        local skill = this.selectSkill(this.m.PossibleSkills);
        if (skill == null) return 0;

        local here = _entity.getTile(), range = this.m.FoeRange;
        if (!::std.Array.any(this.getAgent().getKnownOpponents(), @(foe)
            ::std.Actor.isValidTarget(foe.Actor)
                && foe.Actor.getTile().getDistanceTo(here) <= range)) return 0;

        local listeners = 0;
        foreach (a in ::Tactical.Entities.getInstancesOfFaction(_entity.getFaction()))
            if (skill.isHeardBy(a) && !a.getSkills().hasSkill("effects.bard_song")
                && a.getMoraleState() != ::Const.MoraleState.Ignore) listeners++;
        if (listeners < this.m.MinListeners) return 0;

        this.m.Skill = skill;
        // Each weighs as one tired ally does to a drummer
        return ::Const.AI.Behavior.Score.Rally * this.getProperties().BehaviorMult[this.m.ID]
            * this.getFatigueScoreMult(skill) * listeners * 0.4;
    }
});
