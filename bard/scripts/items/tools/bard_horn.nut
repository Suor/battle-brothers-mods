this.bard_horn <- this.inherit("scripts/items/weapons/weapon", {
    m = {},
    function create() {
        this.weapon.create();
        this.m.ID = "tool.bard_horn";
        this.m.Name = "Horn";
        this.m.Description = "An ox horn bound with brass. Its call carries over the din of battle,"
            + " and a hand is left free for a weapon.";
        this.m.IconLarge = "tools/bard_horn.png";
        this.m.Icon = "tools/bard_horn_70x70.png";
        this.m.SlotType = ::Const.ItemSlot.Offhand;
        this.m.ItemType = ::Const.Items.ItemType.Tool;
        this.m.AddGenericSkill = true;
        this.m.ShowQuiver = false;
        this.m.ShowArmamentIcon = true;
        this.m.ArmamentIcon = "icon_bard_horn";
        this.m.Value = 120;
        this.m.StaminaModifier = -2;
        this.m.IsDroppedAsLoot = true;
    }

    // The weapon's one lists damage
    function getTooltip() {
        return [
            {id = 1, type = "title", text = this.getName()}
            {id = 2, type = "description", text = this.getDescription()}
            {id = 3, type = "image", image = this.getIconLarge(), isLarge = true}
            {id = 66, type = "text", text = this.getValueString()}
            {id = 64, type = "text", text = "Worn in Offhand"}
            {id = 8, type = "text", icon = "ui/icons/fatigue.png",
                text = "Maximum Fatigue " + ::std.Text.negative(this.m.StaminaModifier)}
        ];
    }

    function onEquip() {
        this.weapon.onEquip();
        this.addSkill(::new("scripts/skills/actives/bard_horn_skill"));
    }
});
