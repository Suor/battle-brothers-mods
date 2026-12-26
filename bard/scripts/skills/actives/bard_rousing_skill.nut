// Played on whatever instrument is held, at its reach and cost
this.bard_rousing_skill <- this.inherit("scripts/skills/actives/bard_play_skill", {
    m = {},
    function create() {
        this.bard_play_skill.create();
        this.m.ID = "actives.bard_rousing";
        this.m.Name = "Rousing";
        this.m.Description = "Strike up a tune that brings nearby allies to their senses.";
        this.m.Icon = "bard/active_rousing.png";
        this.m.IconDisabled = "bard/active_rousing_sw.png";
        this.m.Overlay = "bard_rousing";
    }

    function getInstrument() {
        local skills = this.getContainer(), lute = skills.getSkillByID("actives.bard_play");
        return lute != null ? lute : skills.getSkillByID("actives.bard_horn");
    }

    function onAfterUpdate(_properties) {
        local tool = this.getInstrument();
        if (tool == null) return;
        this.m.Radius = tool.m.Radius;
        this.m.IsPlayedInMelee = tool.m.IsPlayedInMelee;
        this.m.SoundOnUse = tool.m.RousingSounds;
        this.m.ActionPointCost = tool.getCost();
        this.m.FatigueCost = tool.m.FatigueCost;
    }

    function getTooltip() {
        local r = ::Bard.Rousing, ret = this.getDefaultUtilityTooltip();
        ret.push({id = 10, type = "text", icon = "ui/icons/special.png",
            text = "Allies within " + this.m.Radius + " tiles shake off everything that dazes,"
                + " puts to sleep, horrifies, staggers or distracts them, but not a stun"});
        ret.push({id = 11, type = "text", icon = "ui/icons/initiative.png",
            text = "They gain " + ::std.Text.positive("+" + r.Initiative) + " Initiative for "
                + r.Turns + " turns"});
        ret.push({id = 12, type = "text", icon = "ui/icons/warning.png",
            text = "Only one song can be played a round"});
        this.pushEngaged(ret);
        return ret;
    }

    function isHidden() {
        return this.getInstrument() == null || this.skill.isHidden();
    }

    function isUsable() {
        local tool = this.getInstrument();
        return tool != null && tool.isUsable() && this.skill.isUsable();
    }

    function onUse(_user, _targetTile) {
        this.getInstrument().m.IsSpent = true;
        foreach (a in ::Tactical.Entities.getInstancesOfFaction(_user.getFaction())) {
            if (!this.isHeardBy(a)) continue;
            foreach (id in ::Bard.Rousing.Cures) a.getSkills().removeByID(id);
            a.getSkills().add(::new("scripts/skills/effects/bard_roused_effect"));
            a.setDirty(true);
        }
        return true;
    }
});
