// These have a drum for the player already
if (!::Const.DLC.Wildmen || ::Hooks.hasMod("mod_hardened")
    || ::Hooks.hasMod("mod_north_expansion")) return;

::Bard.HasDrum = true;
::Bard.mh.hook("scripts/items/weapons/barbarians/drum_item", function (q) {
    q.create = @(__original) function () {
        __original();
        this.m.Description = "Hides stretched over a hollow log. Its beat keeps weary men going,"
            + " and takes both hands to make.";
        this.m.IconLarge = "tools/bard_drum.png";
        this.m.Icon = "tools/bard_drum_70x70.png";
        this.m.BlockedSlotType = ::Const.ItemSlot.Offhand;
        this.m.IsDoubleGrippable = false;
        this.m.IsDroppedAsLoot = true;
        this.m.Value = 200;
        // The price is by the share of it left
        this.m.Condition = this.m.ConditionMax = 1;
        this.m.StaminaModifier = -5;
        this.m.RegularDamage = this.m.RegularDamageMax = 0;
    }

    q.getTooltip = @(__original) function () {
        return ::Bard.getInstrumentTooltip(this, "Two-Handed");
    }

    // The barbarians' beat reaches the whole field
    q.onEquip = @(__original) function () {
        __original();
        if (!::std.Util.isKindOf(this.getContainer().getActor(), "player")) return;
        foreach (s in clone this.m.SkillPtrs)
            if (s.getID() == "actives.drums_of_war") this.removeSkill(s);
        this.addSkill(::new("scripts/skills/actives/bard_drum_skill"));
        // Counted as a bow, so that the drummers keep back
        this.m.ItemType = this.m.ItemType & ~::Const.Items.ItemType.RangedWeapon;
        this.m.RangeMax = this.m.RangeIdeal = 1;
    }
});

::Bard.mh.hook("scripts/entity/world/settlement", function (q) {
    q.onUpdateShopList = @(__original) function (_id, _list) {
        local ret = __original(_id, _list);
        if (this.m.IsBardNorthern && _id == "building.marketplace")
            _list.push({R = 90, P = 1.0, S = "weapons/barbarians/drum_item"});
        return ret;
    }
});
