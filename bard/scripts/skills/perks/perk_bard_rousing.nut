this.perk_bard_rousing <- this.inherit("scripts/skills/skill", {
    m = {},
    function create() {
        this.m.ID = "perk.bard_rousing";
        local perk = ::Const.Perks.LookupMap[this.m.ID];
        this.m.Name = perk.Name;
        this.m.Description = perk.Tooltip;
        this.m.Icon = perk.Icon;
        this.m.IconDisabled = perk.IconDisabled;
        this.m.Type = ::Const.SkillType.Perk;
        this.m.Order = ::Const.SkillOrder.Perk;
        this.m.IsActive = false;
        this.m.IsStacking = false;
        this.m.IsHidden = false;
    }

    function onAdded() {
        if (!this.getContainer().hasSkill("actives.bard_rousing"))
            this.getContainer().add(::new("scripts/skills/actives/bard_rousing_skill"));
        if (!this.getContainer().hasSkill("actives.bard_frenzy"))
            this.getContainer().add(::new("scripts/skills/actives/bard_frenzy_skill"));
    }

    function onRemoved() {
        this.getContainer().removeByID("actives.bard_rousing");
        this.getContainer().removeByID("actives.bard_frenzy");
    }
});
