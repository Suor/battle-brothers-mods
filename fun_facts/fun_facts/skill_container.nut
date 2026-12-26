// Injuries got not from a hit: by an event, a potion and such
::mods_hookExactClass("skills/skill_container", function (o) {
    // The frame when injuries added are not to be recorded here: loaded or from a hit
    o.m.ff_SkipFrame <- null;

    local add = o.add;
    o.add = function (_skill, _order = 0) {
        add(_skill, _order);
        if (this.m.ff_SkipFrame == ::Time.getFrame()) return;
        // The container is not set for one he already has
        if (!::FunFacts.isInjury(_skill) || _skill.getContainer() == null) return;

        local actor = this.getActor();
        if (!("FunFacts" in actor.m) || actor.m.FunFacts == null) return;
        // One struck down has died, his injury is only the price of coming back
        if (!actor.m.IsDying) actor.m.FunFacts.onInjury(null, _skill);
    }

    local onDeserialize = o.onDeserialize;
    o.onDeserialize = function (_in) {
        this.m.ff_SkipFrame = ::Time.getFrame();
        onDeserialize(_in);
        this.m.ff_SkipFrame = null;
    }
})
