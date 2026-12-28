this.bard_roused_effect <- this.inherit("scripts/skills/skill", {
    m = {
        TurnsLeft = 0
    },
    function create() {
        this.m.ID = "effects.bard_roused";
        this.m.Name = "Roused";
        this.m.Icon = "bard/perk_rousing.png";
        this.m.Overlay = "bard_roused";
        this.m.Type = ::Const.SkillType.StatusEffect;
        this.m.IsActive = false;
        this.m.IsStacking = false;
        this.m.IsRemovedAfterBattle = true;
    }

    function getDescription() {
        return "A rousing tune has brought this character to their senses. It will last for "
            + this.m.TurnsLeft + " more turn(s).";
    }

    function getTooltip() {
        local ret = this.skill.getTooltip();
        ret.push({id = 10, type = "text", icon = "ui/icons/initiative.png",
            text = ::std.Text.positive("+" + ::Bard.Rousing.Initiative) + " Initiative"});
        return ret;
    }

    function onAdded() {
        this.onRefresh();
    }

    function onRefresh() {
        this.m.TurnsLeft = ::Bard.Rousing.Turns;
        // The game shows a new effect itself
        if (!this.m.IsNew)
            this.spawnIcon(this.m.Overlay, this.getContainer().getActor().getTile());
    }

    function onUpdate(_properties) {
        _properties.Initiative += ::Bard.Rousing.Initiative;
    }

    function onTurnEnd() {
        if (--this.m.TurnsLeft <= 0) this.removeSelf();
    }
});
