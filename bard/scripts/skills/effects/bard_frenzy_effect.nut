this.bard_frenzy_effect <- this.inherit("scripts/skills/effects/bard_roused_effect", {
    m = {
        IsInjurable = true,
        HitFrame = null
    },
    function create() {
        this.bard_roused_effect.create();
        this.m.ID = "effects.bard_frenzy";
        this.m.Name = "Battle Trance";
        this.m.Icon = "bard/effect_frenzy.png";
        this.m.Overlay = "bard_frenzied";
        // Injuries look at it in their turn
        this.m.Order = ::Const.SkillOrder.Perk;
    }

    function getDescription() {
        return "The beat of a drum drives this character on. It will last for "
            + this.m.TurnsLeft + " more turn(s).";
    }

    function getTooltip() {
        local ret = this.bard_roused_effect.getTooltip();
        ret.push({id = 11, type = "text", icon = "ui/icons/special.png",
            text = "Not affected by temporary injuries"});
        return ret;
    }

    function onUpdate(_properties) {
        this.bard_roused_effect.onUpdate(_properties);
        this.m.IsInjurable = _properties.IsAffectedByInjuries;
        _properties.IsAffectedByInjuries = false;
    }

    // The game takes one who feels no injuries for one who can't get them
    function onAfterUpdate(_properties) {
        if (this.m.HitFrame == ::Time.getFrame())
            _properties.IsAffectedByInjuries = this.m.IsInjurable;
    }
});
