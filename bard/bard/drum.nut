// Northern Expansion has a drum for the player already
if (!::Const.DLC.Wildmen || ::Hooks.hasMod("mod_north_expansion")) return;

::Bard.HasDrum = true;
// So does Hardened, there only a bard beats it our way
local isHardened = ::Hooks.hasMod("mod_hardened");
local function isDrummer(_actor) {
    return ::std.Util.isKindOf(_actor, "player")
        && (!isHardened || _actor.getSkills().hasSkill("background.minstrel"));
}

::Bard.mh.hook("scripts/items/weapons/barbarians/drum_item", function (q) {
    // The barbarians' beat reaches the whole field
    q.onEquip = @(__original) function () {
        __original();
        if (isDrummer(this.getContainer().getActor())) this.setBardSkill();
    }

    q.setBardSkill <- function () {
        foreach (s in clone this.m.SkillPtrs)
            if (s.getID() == "actives.drums_of_war") this.removeSkill(s);
        this.addSkill(::new("scripts/skills/actives/bard_drum_skill"));
        // Counted as a bow, so that the drummers keep back
        this.m.ItemType = this.m.ItemType & ~::Const.Items.ItemType.RangedWeapon;
        this.m.RangeMax = this.m.RangeIdeal = 1;
    }
});

if (isHardened) {
    ::Bard.mh.hook("scripts/entity/tactical/player", function (q) {
        q.onDeserialize = @(__original) function (_in) {
            __original(_in);
            // Items are loaded before the background
            local item = this.getItems().getItemAtSlot(::Const.ItemSlot.Mainhand);
            if (item != null && item.getID() == "weapon.barbarian_drum" && isDrummer(this)
                && !this.getSkills().hasSkill("actives.bard_drum")) item.setBardSkill();
        }
    });
    // It lists the skills a nobody would get
    local getSkills = ::Reforged.Items.getSkills;
    ::Reforged.Items.getSkills = function (_item) {
        foreach (s in _item.getSkills())
            if (s.getID() == "actives.bard_drum") return _item.getSkills();
        return getSkills(_item);
    }
    return;
}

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
});

::Bard.mh.hook("scripts/entity/world/settlement", function (q) {
    q.onUpdateShopList = @(__original) function (_id, _list) {
        local ret = __original(_id, _list);
        if (this.m.IsBardNorthern && _id == "building.marketplace")
            _list.push({R = 90, P = 1.0, S = "weapons/barbarians/drum_item"});
        return ret;
    }
});
