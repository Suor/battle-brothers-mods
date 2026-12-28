if (!::Const.DLC.Wildmen) return;

local function isBard(_actor) {
    return _actor.getSkills().hasSkill("actives.bard_horn")
        && _actor.getType() == ::Const.EntityType.BarbarianThrall;
}

// At times one of the thralls blows a horn, fights as the rest do
::Bard.mh.hook("scripts/entity/tactical/humans/barbarian_thrall", function (q) {
    q.assignRandomEquipment = @(__original) function () {
        __original();
        if (::Math.rand(1, 100) > ::Bard.Barbarian.Chance) return;
        foreach (actors in ::Tactical.Entities.getAllInstances())
            if (::std.Array.any(actors, isBard)) return;
        this.makeBard();
    }

    q.makeBard <- function () {
        local items = this.getItems(), shield = items.getItemAtSlot(::Const.ItemSlot.Offhand);
        if (shield != null) items.unequip(shield);
        // No hand to spare
        if (!items.equip(::new("scripts/items/tools/bard_horn"))) return;
        this.setName("Barbarian Bard");
        this.getSkills().add(::new("scripts/skills/perks/perk_bard_music"));
        this.getAIAgent().addBehavior(::new("scripts/ai/bard_blow_horn"));
    }
});
