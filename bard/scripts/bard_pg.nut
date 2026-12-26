if (!("DynamicPerks" in getroottable()) || typeof ::DynamicPerks == "string") return;

this.bard_pg <- ::inherit(::DynamicPerks.Class.SpecialPerkGroup, {
    m = {},
    function create() {
        this.special_perk_group.create();
        this.m.ID = "pg.bard";
        this.m.Name = "Bard";
        this.m.Icon = "bard/background_bard.png";
        this.m.Chance = 0;
        this.m.Tree = [[], [], [], ["perk.bard_music"], [], ["perk.bard_rousing"], []];
    }
});
