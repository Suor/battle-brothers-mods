this.bard_horn_skill <- this.inherit("scripts/skills/actives/bard_play_skill", {
    m = {},
    function create() {
        this.bard_play_skill.create();
        this.m.ID = "actives.bard_horn";
        this.m.Name = "Play Horn";
        this.m.Description = "Blow the horn, easing the weariness of nearby allies"
            + " and lifting their spirits.";
        this.m.Icon = "bard/active_horn.png";
        this.m.IconDisabled = "bard/active_horn_sw.png";
        this.m.Overlay = "bard_horn";
        this.m.SoundOnUse = ["sounds/bard/horn_01.wav", "sounds/bard/horn_02.wav",
            "sounds/bard/horn_03.wav"];
        this.m.RousingSounds = ["sounds/bard/rouse_horn_01.wav", "sounds/bard/rouse_horn_02.wav",
            "sounds/bard/rouse_horn_03.wav"];
        this.m.FatigueCost = ::Bard.Horn.Fatigue;
        this.m.Radius = ::Bard.Horn.Range;
        this.m.SleepChance = 0;
        this.m.IsPlayedInMelee = true;
    }

    function getCost() {
        return this.hasMusic() ? ::Bard.Music.HornCost : this.bard_play_skill.getCost();
    }

    function onAfterUpdate(_properties) {
        this.m.ActionPointCost = this.getCost();
    }
});
