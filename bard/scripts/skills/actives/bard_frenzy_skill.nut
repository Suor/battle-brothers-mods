// What Rousing is on a drum
this.bard_frenzy_skill <- this.inherit("scripts/skills/actives/bard_rousing_skill", {
    m = {},
    function create() {
        this.bard_rousing_skill.create();
        this.m.ID = "actives.bard_frenzy";
        this.m.Name = "Battle Trance";
        this.m.Description = "Beat a wild rhythm that drives nearby allies into a frenzy"
            + " and rings in the ears of the enemy.";
        this.m.Icon = "bard/active_frenzy.png";
        this.m.IconDisabled = "bard/active_frenzy_sw.png";
        this.m.Overlay = "bard_frenzy";
        this.m.SoundVolume = 1.5;
    }

    function getInstrument() {
        return this.getContainer().getSkillByID("actives.bard_drum");
    }

    function getTooltip() {
        local r = ::Bard.Rousing, ret = this.getDefaultUtilityTooltip();
        local good = ::std.Text.positive;
        ret.push({id = 10, type = "text", icon = "ui/icons/initiative.png",
            text = "Allies within " + this.m.Radius + " tiles gain " + good("+" + r.Initiative)
                + " Initiative and feel no temporary injuries for " + r.Turns + " turns"});
        ret.push({id = 11, type = "text", icon = "ui/icons/special.png",
            text = "Each enemy in range has a " + good(r.ShockChance + "%")
                + " chance to be shellshocked"});
        ret.push({id = 12, type = "text", icon = "ui/icons/warning.png",
            text = "Only one song can be played a round"});
        this.pushEngaged(ret);
        return ret;
    }

    function onUse(_user, _targetTile) {
        this.getInstrument().m.IsSpent = true;
        foreach (a in ::Tactical.Entities.getInstancesOfFaction(_user.getFaction())) {
            if (!this.isHeardBy(a)) continue;
            a.getSkills().add(::new("scripts/skills/effects/bard_frenzy_effect"));
            a.setDirty(true);
        }
        local foes = [];
        foreach (actors in ::Tactical.Entities.getAllInstances())
            foreach (a in actors)
                if (this.isHeardBy(a) && !a.isAlliedWith(_user) && !a.isNonCombatant())
                    foes.push(a);
        foreach (foe in foes)
            if (::Math.rand(1, 100) <= ::Bard.Rousing.ShockChance)
                foe.getSkills().add(::new("scripts/skills/effects/shellshocked_effect"));
        return true;
    }
});
