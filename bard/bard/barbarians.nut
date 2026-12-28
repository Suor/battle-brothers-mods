if (!::Const.DLC.Wildmen) return;

local function isBard(_actor) {
    return _actor.getSkills().hasSkill("actives.bard_horn")
        && _actor.getType() == ::Const.EntityType.BarbarianDrummer;
}

// At times a horn comes in place of the drum, its bard fights as the rest do
::Bard.mh.hook("scripts/entity/tactical/humans/barbarian_drummer", function (q) {
    q.assignRandomEquipment = @(__original) function () {
        __original();
        if (::Math.rand(1, 100) > ::Bard.Barbarian.Chance) return;
        foreach (actors in ::Tactical.Entities.getAllInstances())
            if (::std.Array.any(actors, isBard)) return;
        this.makeBard();
    }

    q.makeBard <- function () {
        local items = this.getItems(), drum = items.getItemAtSlot(::Const.ItemSlot.Mainhand);
        local spare = items.getAllItemsAtSlot(::Const.ItemSlot.Bag);
        if (drum == null || spare.len() == 0) return;
        items.unequip(drum);
        items.removeFromBag(spare[0]);
        items.equip(spare[0]);
        items.equip(::new("scripts/items/tools/bard_horn"));
        // As often as thralls have something to throw
        if (::Math.rand(1, 100) <= 40)
            items.addToBag(::new(::std.Rand.choice(["scripts/items/weapons/throwing_axe",
                "scripts/items/weapons/javelin"])));

        this.setName("Barbarian Bard");
        this.getSkills().add(::new("scripts/skills/perks/perk_bard_music"));
        local agent = ::new("scripts/ai/tactical/agents/barbarian_melee_agent");
        agent.setActor(this);
        agent.addBehavior(::new("scripts/ai/bard_blow_horn"));
        this.setAIAgent(agent);
    }
});
