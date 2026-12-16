// An unarmed bro walks to a melee weapon on the ground within this turn's walk; ai_pickup_weapon picks it up there
this.autopilot_seek_weapon <- this.inherit("scripts/ai/tactical/behavior", {
    m = {
        TargetTile = null
    },
    function create() {
        this.m.ID = ::Const.AI.Behavior.ID.AP_SeekWeapon;
        this.m.Order = ::Const.AI.Behavior.Order.AP_SeekWeapon;
        this.behavior.create();
    }

    function onEvaluate( _entity ) {
        this.m.TargetTile = null;
        local props = _entity.getCurrentProperties();
        if (_entity.isArmed() || props.IsRooted || props.IsStunned || "_apSkipPickup" in _entity.m
            || _entity.getMoraleState() == ::Const.MoraleState.Fleeing) return 0;
        local home = _entity.getTile();
        // Leaving a zone of control is a free hit for the foe
        if (home.hasZoneOfControlOtherThan(_entity.getAlliedFactions())) return 0;

        local isOffhandFree = _entity.getItems().getItemAtSlot(::Const.ItemSlot.Offhand) == null;
        local best = null, bestAP = 99;
        local seen = {}, front = [home];
        seen[home.ID] <- true;
        // A tile takes 2 AP at least
        for (local d = 0; d < _entity.getActionPoints() / 2; d++) {
            local next = [];
            foreach (tile in front)
                foreach (a in ::std.Tile.iterAdjacent(tile))
                    if (!(a.ID in seen)) { seen[a.ID] <- true; next.push(a); }
            front = next;
            foreach (tile in front) {
                if (!tile.IsEmpty || !tile.IsContainingItems) continue;
                local fits = false;
                foreach (item in tile.Items)
                    if (item.isItemType(::Const.Items.ItemType.MeleeWeapon)
                        && (isOffhandFree || item.getBlockedSlotType() == null)) fits = true;
                if (!fits) continue;
                local cost = ::Autopilot.walkCost(_entity, tile);
                if (cost != null && cost.IsComplete && cost.Tiles > 0 && cost.ActionPointsRequired < bestAP) {
                    best = tile;
                    bestAP = cost.ActionPointsRequired;
                }
            }
        }
        if (best == null) return 0;
        this.m.TargetTile = best;
        return ::Const.AI.Behavior.Score.AP_SeekWeapon * this.getProperties().BehaviorMult[this.m.ID];
    }

    function onExecute( _entity ) {
        local nav = ::Tactical.getNavigator();
        if (this.m.IsFirstExecuted) {
            if (::Const.AI.VerboseMode) this.logInfo("* " + _entity.getName() + ": Going for a weapon on the ground");
            // Sets the navigator's path
            if (::Autopilot.walkCost(_entity, this.m.TargetTile) == null) return true;
            this.m.IsFirstExecuted = false;
            return false;
        }
        if (nav.travel(_entity, _entity.getActionPoints(), _entity.getFatigueMax() - _entity.getFatigue())
            || nav.isTravelling(_entity)) return false;
        // Picked up at once: Reforged's AI may keep the plan it made on the way
        local pickup = this.getAgent().getBehavior(::Const.AI.Behavior.ID.PickupWeapon);
        if (pickup != null && pickup.onEvaluate(_entity) > 0) pickup.onExecute(_entity);
        this.m.TargetTile = null;
        return true;
    }
})
