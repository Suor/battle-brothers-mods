this.perk_bard_music <- this.inherit("scripts/skills/skill", {
    m = {},
    function create() {
        this.m.ID = "perk.bard_music";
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
});
