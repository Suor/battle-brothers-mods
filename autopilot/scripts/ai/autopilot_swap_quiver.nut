this.autopilot_swap_quiver <- this.inherit("scripts/ai/tactical/behavior", {
    m = {
        QuiverToEquip = null
    },
    function create() {
        this.m.ID = ::Const.AI.Behavior.ID.AP_SwapQuiver;
        this.m.Order = ::Const.AI.Behavior.Order.AP_SwapQuiver;
        this.behavior.create();
    }

    function onEvaluate(_entity) {
        this.m.QuiverToEquip = null;
        local scoreMult = this.getProperties().BehaviorMult[this.m.ID];

        if (_entity.getMoraleState() == ::Const.MoraleState.Fleeing) return 0;
        if (_entity.getCurrentProperties().IsStunned) return 0;
        if (!_entity.getItems().isActionAffordable([])) return 0;

        if (this.queryTargetsInMeleeRange().len() != 0) return 0;

        local items = _entity.getItems();
        local ammoItem = items.getItemAtSlot(::Const.ItemSlot.Ammo);
        local ammoType = ::Autopilot.ammoTypeFor(items.getItemAtSlot(::Const.ItemSlot.Mainhand));
        if (ammoType == null) {
            if (ammoItem == null) return 0;
            ammoType = ammoItem.getAmmoType();
        }
        if (ammoItem != null && ammoItem.getAmmo() > 0 && ammoItem.getAmmoType() == ammoType) return 0;

        local quivers = ::Autopilot.bagAmmo(_entity, ammoType).filter(
            @(_, item) ::Autopilot.canEquip(_entity, item));
        if (quivers.len() == 0) return 0;

        quivers.sort(@(a, b) a.getAmmo() <=> b.getAmmo());
        this.m.QuiverToEquip = quivers.top();

        return ::Const.AI.Behavior.Score.AP_SwapQuiver * scoreMult;
    }

    function onExecute(_entity) {
        if (::Const.AI.VerboseMode) {
            this.logInfo("* " + _entity.getName() + ": Swapping quiver to '"
                              + this.m.QuiverToEquip.getID() + "'!");
        }

        _entity.getItems().removeFromBag(this.m.QuiverToEquip);

        local ammoItem = _entity.getItems().getItemAtSlot(::Const.ItemSlot.Ammo);
        if (ammoItem != null) {
            _entity.getItems().unequip(ammoItem);
            _entity.getItems().addToBag(ammoItem);
        }

        _entity.getItems().equip(this.m.QuiverToEquip);
        ::Autopilot.putBack(_entity, this.m.QuiverToEquip, ammoItem);
        _entity.getItems().payForAction([]);
        this.m.QuiverToEquip = null;
        return true;
    }
})
