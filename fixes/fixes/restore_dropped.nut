local def = ::HackFixes, mod = def.mh;

// With "Restore equipment" on, gear dropped in a battle and looted goes back on the bro who wore it. A broken shield
// can't be worn: it goes to repair and back on once it has some condition.
// If there is the same shield in the stash, waited by nobody, the bro takes it instead.
mod.queue(">mod_msu", ">mod_legends", ">mod_hardened", function () {
    local Key = "fx_RestoreTo";
    local repaired = false, toRestore = [];

    local function broByUID(_uid) {
        foreach (bro in ::World.getPlayerRoster().getAll())
            if (bro.getFlags().get("fx_UID") == _uid) return bro;
        return null;
    }
    // what took the item's place in the battle goes to the stash, into the slot the item frees
    local function putOn(_bro, _item) {
        local stash = ::World.Assets.getStash(), items = _bro.getItems();
        local found = stash.getItemByInstanceID(_item.getInstanceID());
        if (found == null) return;
        local cur = items.getItemAtSlot(_item.getSlotType());
        if (cur == "-1") return;
        stash.removeByIndex(found.index);
        if (cur != null) items.unequip(cur);
        if (items.equip(_item)) {
            if (cur != null) stash.add(cur);
            return;
        }
        if (cur != null) items.equip(cur);
        stash.insert(_item, found.index);
    }

    // as a paint set would make it
    local function inOurColors(_item) {
        if (!("onPaintInCompanyColors" in _item)) return false;
        local painted = ::new(::IO.scriptFilenameByHash(_item.ClassNameHash));
        painted.onPaintInCompanyColors();
        return _item.m.Variant == painted.m.Variant;
    }
    // The same shield for this one: in our colors if it was, else better not
    local function findSpare(_shield) {
        if (_shield.isItemType(::Const.Items.ItemType.Named)) return null;
        local ours = inOurColors(_shield), best = null, bestScore = -1;
        foreach (item in ::World.Assets.getStash().getItems()) {
            if (item == null || item.getID() != _shield.getID() || item.getFlags().has(Key)
                || item.getSlotType() == ::Const.ItemSlot.None) continue;
            local same = inOurColors(item) == ours;
            if (ours && !same) continue;
            local score = item.getCondition() + (same ? 10000 : 0);
            if (score > bestScore) best = item, bestScore = score;
        }
        return best;
    }

    // an item not in the stash yet may come with the loot later
    local function giveBack() {
        if (toRestore.len() == 0) return;
        local stash = ::World.Assets.getStash(), left = [];
        foreach (r in toRestore) {
            if (stash.getItemByInstanceID(r.item.getInstanceID()) == null) left.push(r);
            else if (r.item.getSlotType() != ::Const.ItemSlot.None) putOn(r.bro, r.item);
            else {
                r.item.getFlags().set(Key, def.broUID(r.bro));
                r.item.setToBeRepaired(true);
                left.push(r);
            }
        }
        toRestore = left;
    }
    // once all the loot is in and everybody has got his own
    local function giveSpares() {
        // only a painted one will do for them, so they choose first
        local ours = toRestore.filter(@(_, r) inOurColors(r.item));
        ours.extend(toRestore.filter(@(_, r) !inOurColors(r.item)));
        foreach (r in ours) {
            if (!r.item.isItemType(::Const.Items.ItemType.Shield)
                || r.bro.getItems().getItemAtSlot(::Const.ItemSlot.Offhand) != null) continue;
            local spare = findSpare(r.item);
            if (spare == null) continue;
            r.item.getFlags().remove(Key);
            putOn(r.bro, spare);
        }
        toRestore = [];
    }

    mod.hook("scripts/states/world/asset_manager", function (q) {
        q.saveEquipment = @(__original) function () {
            toRestore = [];
            __original();
        }
        q.restoreEquipment = @(__original) function () {
            local saved = m.RestoreEquipment;
            __original();
            foreach (s in saved) {
                local bro = ::Tactical.getEntityByID(s.ID);
                if (bro == null || !bro.isAlive()) continue;
                foreach (e in s.Slots)
                    if (e.Slot != ::Const.ItemSlot.Bag) toRestore.push({bro = bro, item = e.Item});
            }
            giveBack();
        }
        // Hardened takes any with the same id: a named one, not painted or waited by another bro
        if (q.contains("HD_isReplacement"))
            q.HD_isReplacement = @(__original) function (_item, _entry) {
                return (_entry.Slot != ::Const.ItemSlot.Offhand
                    || !_item.isItemType(::Const.Items.ItemType.Shield))
                    && __original(_item, _entry);
            }
        q.update = @(__original) function (_worldState) {
            __original(_worldState);
            if (!repaired) return;
            repaired = false;
            local ready = [];
            foreach (item in getStash().getItems())
                if (item != null && item.getFlags().has(Key) && item.getSlotType() != ::Const.ItemSlot.None)
                    ready.push(item);
            foreach (item in ready) {
                local bro = broByUID(item.getFlags().get(Key));
                item.getFlags().remove(Key);
                if (bro != null && bro.getItems().getItemAtSlot(item.getSlotType()) == null) putOn(bro, item);
            }
        }
    })
    // auto loot reaches the stash as the battle's screens close, which may come after restoreEquipment
    mod.hook("scripts/states/tactical_state", function (q) {
        q.onFinish = @(__original) function () {
            __original();
            giveBack();
            giveSpares();
        }
    })
    // stash iteration is left to update, repair runs inside one
    mod.hook("scripts/items/shields/shield", function (q) {
        q.improveCondition = @(__original) function (_a) {
            local ret = __original(_a);
            if (getFlags().has(Key)) repaired = true;
            return ret;
        }
    })
    // worn by anyone, it's no longer waiting for its bro
    mod.hook("scripts/items/item_container", function (q) {
        q.equip = @(__original) function (_item) {
            local ret = __original(_item);
            if (ret == true && _item.getFlags().has(Key)) _item.getFlags().remove(Key);
            return ret;
        }
    })
})
