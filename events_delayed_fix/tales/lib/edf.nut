// Shared by the tales with Events Delayed Fix and the baseline without it; counts come from mod_edf_probe.
::EDFTales <- {
    // Events selected and fired since ::EDFProbe.selected[_from], the retinue slot reminder left out
    function realFired(_from) {
        return ::EDFProbe.selected.slice(_from).filter(@(_, id) id != "event.retinue_slot");
    }

    // Renown enough for the first retinue slot: the reminder event scores
    function unlockRetinueSlot() {
        while (::World.Retinue.getNumberOfUnlockedSlots() == 0) ::World.Assets.addBusinessReputation(100);
    }

    // A whole event selection among _events only, called directly: the game's chance roll can't be steered
    function selectAmong(_events) {
        local em = ::World.Events, all = em.m.Events;
        em.m.Events = _events;
        local gen = em.selectEvent();
        while (resume gen != true) {}
        em.m.Events = all;
    }

    // A brigand party standing still next to the company
    function hostileNear() {
        local f = ::World.FactionManager.getFactionOfType(::Const.FactionType.Bandits);
        local p = f.spawnEntity(::World.State.getPlayer().getTile(), "Brigands", false,
            ::Const.World.Spawn.BanditRaiders, 100);
        p.setMovementSpeed(0.0);
        p.setAttackableByAI(false);
        return p;
    }

    // Heading for the farthest settlement, as a click on it does
    function walkToFarTown() {
        local player = ::World.State.getPlayer(), far = null;
        foreach (s in ::World.EntityManager.getSettlements())
            if (far == null || s.getTile().getDistanceTo(player.getTile()) > far.getTile().getDistanceTo(player.getTile()))
                far = s;
        ::World.State.m.AutoEnterLocation = ::WeakTableRef(far);
        player.setDestination(far.getPos());
    }
}
