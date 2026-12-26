local function color(_text, _kind) {
    return "[color=" + ::Const.UI.Color[_kind + "Value"] + "]" + _text + "[/color]";
}

this.bard_play_skill <- this.inherit("scripts/skills/skill", {
    m = {
        IsSpent = false
    },
    function create() {
        this.m.ID = "actives.bard_play";
        this.m.Name = "Play Lute";
        this.m.Description = "Strike up a tune, easing the weariness of nearby allies"
            + " and lifting their spirits.";
        this.m.Icon = "bard/active_play.png";
        this.m.IconDisabled = "bard/active_play_sw.png";
        this.m.Overlay = "bard_play";
        this.m.SoundOnUse = ["sounds/bard/play_01.wav"];
        this.m.Type = ::Const.SkillType.Active;
        this.m.Order = ::Const.SkillOrder.NonTargeted;
        this.m.IsSerialized = false;
        this.m.IsActive = true;
        this.m.IsTargeted = false;
        this.m.IsStacking = false;
        this.m.IsAttack = false;
        this.m.IsVisibleTileNeeded = false;
        this.m.ActionPointCost = 6;
        this.m.FatigueCost = 20;
        this.m.MinRange = 0;
        this.m.MaxRange = 0;
    }

    function getTooltip() {
        local p = ::Bard.Play, ret = this.getDefaultUtilityTooltip();
        ret.push({id = 10, type = "text", icon = "ui/icons/special.png",
            text = "Allies within " + p.Range + " tiles lose "
                + color(p.FatigueRelief, "Positive") + " Fatigue and gain "
                + color("+" + p.Resolve, "Positive") + " Resolve for " + p.Turns + " turns"});
        ret.push({id = 11, type = "text", icon = "ui/icons/warning.png",
            text = "Can be used once a round"});
        if (this.isEngaged())
            ret.push({id = 12, type = "text", icon = "ui/tooltips/warning.png",
                text = color("Can not be used because this character is engaged in melee",
                    "Negative")});
        return ret;
    }

    function isEngaged() {
        local actor = this.getContainer().getActor();
        return ::Tactical.isActive()
            && actor.getTile().hasZoneOfControlOtherThan(actor.getAlliedFactions());
    }

    function isUsable() {
        return this.skill.isUsable() && !this.m.IsSpent && !this.isEngaged();
    }

    function onTurnStart() {
        this.m.IsSpent = false;
    }

    function onUse(_user, _targetTile) {
        this.m.IsSpent = true;
        local myTile = _user.getTile();
        foreach (a in ::Tactical.Entities.getInstancesOfFaction(_user.getFaction())) {
            if (a.getID() == _user.getID() || !a.isAlive() || !a.isPlacedOnMap()) continue;
            if (a.getTile().getDistanceTo(myTile) > ::Bard.Play.Range) continue;
            a.getSkills().add(::new("scripts/skills/effects/bard_song_effect"));
        }
        return true;
    }
});
