this.bard_drum_skill <- this.inherit("scripts/skills/actives/bard_play_skill", {
    m = {},
    function create() {
        this.bard_play_skill.create();
        this.m.ID = "actives.bard_drum";
        this.m.Name = "Beat the Drum";
        this.m.Description = "Beat a steady rhythm that keeps nearby allies going.";
        this.m.Icon = "bard/active_drum.png";
        this.m.IconDisabled = "bard/active_drum_sw.png";
        this.m.Overlay = "active_163";
        this.m.SoundOnUse = ["sounds/enemies/dlc4/wardrums_01.wav",
            "sounds/enemies/dlc4/wardrums_02.wav", "sounds/enemies/dlc4/wardrums_03.wav"];
        this.m.RousingSounds = ["sounds/bard/rouse_drum_01.wav",
            "sounds/bard/rouse_drum_02.wav", "sounds/bard/rouse_drum_03.wav"];
        this.m.SoundVolume = 1.5;
        this.m.SleepChance = 0;
    }

    function getRelief() {
        return this.hasMusic() ? ::Bard.Music.DrumRelief : ::Bard.Drum.FatigueRelief;
    }

    function getTooltip() {
        local ret = this.getDefaultUtilityTooltip();
        ret.push({id = 10, type = "text", icon = "ui/icons/fatigue.png",
            text = "Allies within " + this.m.Radius + " tiles lose "
                + ::std.Text.positive(this.getRelief()) + " Fatigue"});
        ret.push({id = 12, type = "text", icon = "ui/icons/warning.png",
            text = "Can be used once a round"});
        this.pushEngaged(ret);
        return ret;
    }

    function onUse(_user, _targetTile) {
        this.m.IsSpent = true;
        foreach (a in ::Tactical.Entities.getInstancesOfFaction(_user.getFaction())) {
            if (!this.isHeardBy(a) || a.getSkills().hasSkill("effects.bard_drum")) continue;
            local effect = ::new("scripts/skills/effects/bard_drum_effect");
            effect.m.Relief = this.getRelief();
            a.getSkills().add(effect);
        }
        return true;
    }
});
