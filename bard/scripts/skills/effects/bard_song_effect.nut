this.bard_song_effect <- this.inherit("scripts/skills/skill", {
    m = {
        TurnsLeft = 0,
        RestedRound = -1
    },
    function create() {
        this.m.ID = "effects.bard_song";
        this.m.Name = "Bard's Song";
        this.m.Icon = "skills/status_effect_105.png";
        this.m.Overlay = "status_effect_105";
        this.m.Type = ::Const.SkillType.StatusEffect;
        this.m.IsActive = false;
        this.m.IsStacking = false;
        this.m.IsRemovedAfterBattle = true;
    }

    function getDescription() {
        return "A tune still rings in this character's ears, lifting their spirits."
            + " It will last for "
            + this.m.TurnsLeft + " more turn(s).";
    }

    function getTooltip() {
        local ret = this.skill.getTooltip();
        ret.push({id = 10, type = "text", icon = "ui/icons/bravery.png",
            text = "[color=" + ::Const.UI.Color.PositiveValue + "]+" + ::Bard.Play.Resolve
                + "[/color] Resolve"});
        return ret;
    }

    function onAdded() {
        this.onRefresh();
    }

    // Playing again renews the song, but an ally rests from it once a round
    function onRefresh() {
        this.m.TurnsLeft = ::Bard.Play.Turns;
        local round = ::Tactical.TurnSequenceBar.getCurrentRound();
        if (this.m.RestedRound == round) return;
        this.m.RestedRound = round;
        local actor = this.getContainer().getActor();
        actor.setFatigue(::Math.max(0, actor.getFatigue() - ::Bard.Play.FatigueRelief));
        this.spawnIcon(this.m.Overlay, actor.getTile());
    }

    function onUpdate(_properties) {
        _properties.Bravery += ::Bard.Play.Resolve;
    }

    function onTurnEnd() {
        if (--this.m.TurnsLeft <= 0) this.removeSelf();
    }
});
