local mod = ::HackFixes.mh;

// The accessory an arena collar replaced goes back on once the collar is off. Legends keeps the collar in a bag.
// Wraps Hardened's restore, which picks the accessory by ID: the wrong one of two dogs.
mod.queue(">mod_hardened", function () {
    if (::Hooks.hasMod("mod_legends")) return;

    local Collar = "accessory.arena_collar", Key = "fx_ArenaReplaced";
    local replaced = null;  // the accessory just taken off, a collar may be going on in its place

    // entity IDs don't survive a load
    local function broUID(_bro) {
        local flags = _bro.getFlags();
        if (!flags.has("fx_UID")) {
            ::World.Statistics.getFlags().increment("fx_LastUID");
            flags.set("fx_UID", ::World.Statistics.getFlags().getAsInt("fx_LastUID"));
        }
        return flags.get("fx_UID");
    }

    local function restore(_bro) {
        local uid = _bro.getFlags().get("fx_UID"), stash = ::World.Assets.getStash();
        if (uid == false) return;
        foreach (i, item in stash.getItems()) {
            if (item == null || item.getFlags().get(Key) != uid) continue;
            item.getFlags().remove(Key);
            if (_bro.getItems().getItemAtSlot(::Const.ItemSlot.Accessory) != null) return;
            stash.removeByIndex(i);
            if (!_bro.getItems().equip(item)) stash.insert(item, i);
            return;
        }
    }

    mod.hook("scripts/items/item_container", function (q) {
        q.unequip = @(__original) function (_item) {
            local ret = __original(_item);
            if (ret == true && _item.getSlotType() == ::Const.ItemSlot.Accessory && _item.getID() != Collar)
                replaced = {items = this, item = _item};
            return ret;
        }
        q.equip = @(__original) function (_item) {
            local prev = replaced;
            replaced = null;
            local ret = __original(_item);
            if (ret == true && _item.getID() == Collar && prev != null && prev.items == this)
                prev.item.getFlags().set(Key, broUID(getActor()));
            return ret;
        }
    });

    mod.hook("scripts/ui/screens/character/character_screen", function (q) {
        q.general_onDropItemIntoStash = @(__original) function (_data) {
            local bro = ::Tactical.getEntityByID(_data[0]);
            local item = bro == null ? null : bro.getItems().getItemByInstanceID(_data[1]);
            local ret = __original(_data);
            if (item == null || item.getID() != Collar || ::Tactical.isActive() || "error" in ret
                || bro.getItems().getItemAtSlot(::Const.ItemSlot.Accessory) != null) return ret;
            restore(bro);
            return ::UIDataHelper.convertStashAndEntityToUIData(bro, null, false, m.InventoryFilter);
        }
    });

    foreach (contract in ["arena_contract", "arena_tournament_contract"]) {
        mod.hook("scripts/contracts/contracts/" + contract, function (q) {
            q.onClear = @(__original) function () {
                if (m.IsActive) foreach (bro in ::World.getPlayerRoster().getAll()) {
                    local item = bro.getItems().getItemAtSlot(::Const.ItemSlot.Accessory);
                    if (item != null && item.getID() == Collar) bro.getItems().unequip(item);
                    restore(bro);
                }
                __original();
            }
        });
    }
});
