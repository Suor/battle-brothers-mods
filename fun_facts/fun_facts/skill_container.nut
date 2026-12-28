// Injuries got not from a hit: by an event, a potion and such
::FunFacts.mh.hook("scripts/skills/skill_container", function (q) {
    // The frame when injuries added are not to be recorded here: loaded or from a hit
    q.m.ff_SkipFrame <- null;

    q.add = @(__original) function (_skill, _order = 0) {
        __original(_skill, _order);
        if (this.m.ff_SkipFrame == ::Time.getFrame()) return;
        // The container is not set for one he already has
        if (!::FunFacts.isInjury(_skill) || _skill.getContainer() == null) return;

        local actor = this.getActor();
        if (!("FunFacts" in actor.m) || actor.m.FunFacts == null) return;
        // One struck down has died, his injury is only the price of coming back
        if (!actor.m.IsDying) actor.m.FunFacts.onInjury(null, _skill);
    }

    q.onDeserialize = @(__original) function (_in) {
        this.m.ff_SkipFrame = ::Time.getFrame();
        __original(_in);
        this.m.ff_SkipFrame = null;
    }
})
