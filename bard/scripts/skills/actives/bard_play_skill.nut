this.bard_play_skill <- this.inherit("scripts/skills/skill", {
    m = {
        IsSpent = false,
        Radius = 0,
        SleepChance = 0,
        IsPlayedInMelee = false,
        RousingSounds = null
    },
    function create() {
        this.m.ID = "actives.bard_play";
        this.m.Name = "Play Lute";
        this.m.Description = "Strike up a tune, easing the weariness of nearby allies"
            + " and lifting their spirits.";
        this.m.Icon = "bard/active_play.png";
        this.m.IconDisabled = "bard/active_play_sw.png";
        this.m.Overlay = "bard_play";
        this.m.SoundOnUse = ["sounds/bard/play_01.wav", "sounds/bard/play_02.wav",
            "sounds/bard/play_03.wav"];
        this.m.RousingSounds = ["sounds/bard/rouse_lute_01.wav", "sounds/bard/rouse_lute_02.wav",
            "sounds/bard/rouse_lute_03.wav"];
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
        this.m.Radius = ::Bard.Play.Range;
        this.m.SleepChance = ::Bard.Play.SleepChance;
    }

    function hasMusic() {
        return this.getContainer().hasSkill("perk.bard_music");
    }

    function getResolve() {
        return this.hasMusic() ? ::Bard.Music.Resolve : ::Bard.Play.Resolve;
    }

    function getCost() {
        return 6;
    }

    function getSleepChance() {
        return this.hasMusic() ? 0 : this.m.SleepChance;
    }

    function getFoeSleepChance() {
        local chance = this.m.SleepChance;
        return chance > 0 && this.getContainer().hasSkill("trait.lucky")
            ? ::Bard.Play.LuckyFoeSleepChance : chance;
    }

    function getTooltip() {
        local p = ::Bard.Play, ret = this.getDefaultUtilityTooltip();
        local good = ::std.Text.positive, bad = ::std.Text.negative;
        ret.push({id = 10, type = "text", icon = "ui/icons/special.png",
            text = "Allies within " + this.m.Radius + " tiles lose " + good(p.FatigueRelief)
                + " Fatigue and gain " + good("+" + this.getResolve()) + " Resolve for "
                + p.Turns + " turns"});
        local ally = this.getSleepChance(), foe = this.getFoeSleepChance();
        if (ally == 0 && foe > 0)
            ret.push({id = 11, type = "text", icon = "ui/icons/special.png",
                text = "Each enemy in range has a " + good(foe + "%")
                    + " chance to fall asleep"});
        else if (foe > ally)
            ret.push({id = 11, type = "text", icon = "ui/icons/special.png",
                text = "Each ally in range has a " + bad(ally + "%")
                    + " chance to fall asleep, and each enemy a " + good(foe + "%") + " one"});
        else if (ally > 0)
            ret.push({id = 11, type = "text", icon = "ui/icons/special.png",
                text = "Each ally and enemy in range has a " + bad(ally + "%")
                    + " chance to fall asleep"});
        ret.push({id = 12, type = "text", icon = "ui/icons/warning.png",
            text = "Can be used once a round"});
        this.pushEngaged(ret);
        return ret;
    }

    function pushEngaged(_tooltip) {
        if (this.isEngaged())
            _tooltip.push({id = 13, type = "text", icon = "ui/tooltips/warning.png",
                text = "[color=" + ::Const.UI.Color.NegativeValue
                    + "]Can not be used because this character is engaged in melee[/color]"});
    }

    function isEngaged() {
        local actor = this.getContainer().getActor();
        return !this.m.IsPlayedInMelee && ::Tactical.isActive()
            && actor.getTile().hasZoneOfControlOtherThan(actor.getAlliedFactions());
    }

    function isUsable() {
        return this.skill.isUsable() && !this.m.IsSpent && !this.isEngaged();
    }

    function onTurnStart() {
        this.m.IsSpent = false;
    }

    function isHeardBy(_actor) {
        local user = this.getContainer().getActor();
        return _actor.getID() != user.getID() && ::std.Actor.isValidTarget(_actor)
            && _actor.getTile().getDistanceTo(user.getTile()) <= this.m.Radius;
    }

    // Guards of a caravan or a town as well as the company, but not donkeys
    function getListeners() {
        local user = this.getContainer().getActor(), ret = [];
        foreach (actors in ::Tactical.Entities.getAllInstances())
            foreach (a in actors)
                if (this.isHeardBy(a) && a.isAlliedWith(user) && !a.isNonCombatant()) ret.push(a);
        return ret;
    }

    // The undead and the like know no morale, nor sleep
    function getDrowsy() {
        local ret = [];
        foreach (actors in ::Tactical.Entities.getAllInstances())
            foreach (a in actors)
                if (this.isHeardBy(a) && !a.isNonCombatant()
                    && a.getMoraleState() != ::Const.MoraleState.Ignore
                    && !a.getCurrentProperties().IsStunned) ret.push(a);
        return ret;
    }

    function onUse(_user, _targetTile) {
        this.m.IsSpent = true;
        foreach (a in this.getListeners()) {
            a.getSkills().add(::new("scripts/skills/effects/bard_song_effect"));
            a.getSkills().getSkillByID("effects.bard_song").raiseResolve(this.getResolve());
        }
        this.lull();
        return true;
    }

    function lull() {
        local user = this.getContainer().getActor();
        local ally = this.getSleepChance(), foe = this.getFoeSleepChance();
        foreach (target in this.getDrowsy()) {
            if (::Math.rand(1, 100) > (target.isAlliedWith(user) ? ally : foe)) continue;
            target.getSkills().add(::new("scripts/skills/effects/sleeping_effect"));
            if (!target.isHiddenToPlayer())
                ::Tactical.EventLog.log(::Const.UI.getColorizedEntityName(target)
                    + " is lulled to sleep by the music");
        }
    }
});
