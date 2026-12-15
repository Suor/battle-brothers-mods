local mod = ::HackFixes.mh;

// Show how much ammo we are short of
mod.queue(">mod_msu", function () {
    local function getAmmoRequired() {
        local roster = ::World.getPlayerRoster().getAll();
        local ammo = 0, d;
        foreach (bro in roster) {
            local items = bro.getItems().getAllItems();
            foreach (item in items) {
                if (!isKindOf(item, "ammo") && !isKindOf(item, "weapon")) continue;

                local d = item.getAmmoMax() - item.getAmmo();
                if (d <= 0) continue;
                ammo += d * item.getAmmoCost()
            }
        }
        return ammo.tointeger();
    }
    mod.hook("scripts/ui/screens/tooltip/tooltip_events", function (q) {
        q.general_queryUIElementTooltipData = @(__original)
            function (_entityId, _elementId, _elementOwner)
        {
            local ret = __original(_entityId, _elementId, _elementOwner);
            if (_elementId == "assets.Ammo") {
                local ammoReq = getAmmoRequired();
                if (ammoReq >= 1) {
                    ret.top().text += format("\n\nShort of %s ammo to refill.",
                                             ::HackFixes.Text.negative(ammoReq));
                }
            }
            return ret;
        }
    })
})
