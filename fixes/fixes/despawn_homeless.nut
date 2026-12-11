local mod = ::HackFixes.mh;

// Despawn units, with no location of their faction
mod.queue(">mod_msu", function () {
    local function isNull(_obj) {
        return _obj == null || (_obj instanceof ::WeakTableRef && _obj.isNull());
    }

    mod.hook("scripts/factions/faction", function (q) {
        q.update = @(__original) function (_ignoreDelay = false, _isNewCampaign = false) {
            foreach (u in this.m.Units) {
                if (u.getTroops().len() == 0) continue;

                if (!_ignoreDelay && this.m.Settlements.len() != 0)
                {
                    if (u.getFlags().has("IsMercenaries")) continue;

                    if (u.isAlive() && !u.getController().hasOrders())
                    {
                        local home = this.getNearestSettlement(u.getTile());
                        if (isNull(home)) {
                            ::logWarning("fixes: bad unit: " + u.getName() + ", despawning...")
                            local despawn = ::new("scripts/ai/world/orders/despawn_order");
                            u.getController().addOrder(despawn);
                        }
                    }
                }
            }

            __original(_ignoreDelay, _isNewCampaign);
        }
    })
})
