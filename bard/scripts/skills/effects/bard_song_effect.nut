this.bard_song_effect <- this.inherit("scripts/skills/skill", {
    m = {
        TurnsLeft = 0,
        Resolve = 0,
        RestedRound = -1
    },
    function create() {
        this.m.ID = "effects.bard_song";
        this.m.Name = "Bard's Song";
        this.m.Icon = "bard/effect_song.png";
        this.m.Overlay = "bard_song";
        this.m.Type = ::Const.SkillType.StatusEffect;
        this.m.IsActive = false;
        this.m.IsStacking = false;
        this.m.IsRemovedAfterBattle = true;
        this.m.Resolve = ::Bard.Play.Resolve;
    }

    // A plainer song doesn't spoil a better one still heard
    function raiseResolve(_resolve) {
        if (_resolve <= this.m.Resolve) return;
        this.m.Resolve = _resolve;
        this.getContainer().update();
    }

    function getDescription() {
        return "A tune still rings in this character's ears, lifting their spirits."
            + " It will last for "
            + this.m.TurnsLeft + " more turn(s).";
    }

    function getTooltip() {
        local ret = this.skill.getTooltip();
        ret.push({id = 10, type = "text", icon = "ui/icons/bravery.png",
            text = ::std.Text.positive("+" + this.m.Resolve) + " Resolve"});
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
        // The game shows a new effect itself
        if (!this.m.IsNew) this.spawnIcon(this.m.Overlay, actor.getTile());
    }

    function onUpdate(_properties) {
        _properties.Bravery += this.m.Resolve;
    }

    function onTurnEnd() {
        if (--this.m.TurnsLeft <= 0) this.removeSelf();
    }
});
