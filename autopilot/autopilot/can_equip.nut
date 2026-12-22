local mod = ::Hooks.getMod("mod_autopilot_new");

// Mods refuse an item in equip() itself, so that is asked: here is its innermost hook, reached with
// the item asked about only when no one refused, null tells that from a mod's false.
// The frame, so that an error inside can't leave the question open
local asked = null, askedFrame = -1;

mod.hook("scripts/items/item_container", function (q) {
    q.equip = @(__original) function (_item) {
        if (asked != null && asked == _item && askedFrame == ::Time.getFrame()) return null;
        return __original(_item);
    }
    // What he holds there is to give way, so it's no reason to refuse
    q.getItemAtSlot = @(__original) function (_slotType) {
        if (asked != null && askedFrame == ::Time.getFrame()
            && _slotType == asked.getSlotType()) return null;
        return __original(_slotType);
    }
});

// Whether he may take _item in hand once what he holds is put away
::Autopilot.canEquip <- function (_entity, _item) {
    local items = _entity.getItems(), main = items.getItemAtSlot(::Const.ItemSlot.Mainhand);
    foreach (slot in [_item.getSlotType(), _item.getBlockedSlotType()])
        // Blocked for good, not by the two-hander he holds
        if (slot != null && items.hasBlockedSlot(slot)
            && (main == null || main.getBlockedSlotType() != slot)) return false;
    asked = _item;
    askedFrame = ::Time.getFrame();
    local ret = items.equip(_item);
    asked = null;
    return ret != false;
}

// Weapons on _tile that ai_pickup_weapon may give him
::Autopilot.weaponsToPick <- function (_entity, _tile) {
    local isOffhandFree = _entity.getItems().getItemAtSlot(::Const.ItemSlot.Offhand) == null;
    return _tile.Items.filter(@(_, item) item.isItemType(::Const.Items.ItemType.MeleeWeapon)
        && (isOffhandFree || item.getBlockedSlotType() == null)
        && ::Autopilot.canEquip(_entity, item));
}

// An item taken out of the bag and refused by equip() is in no slot, lost:
// back it goes, _old in its place too
::Autopilot.putBack <- function (_entity, _item, _old) {
    if (_item == null || _item.getCurrentSlotType() != ::Const.ItemSlot.None) return;
    ::logWarning("autopilot: " + _entity.getName() + " failed to equip " + _item.getName());
    local items = _entity.getItems();
    if (_old != null && _old.isInBag()) {
        items.removeFromBag(_old);
        items.equip(_old);
    }
    if (!items.addToBag(_item)) _item.drop(_entity.getTile());
}

foreach (script in ["ai_switchto_melee", "ai_switchto_ranged"]) {
    mod.hook("scripts/ai/tactical/behaviors/" + script, function (q) {
        q.onExecute = @(__original) function (_entity) {
            if (!("_autopilot" in _entity.m)) return __original(_entity);
            local next = m.WeaponToEquip;
            local old = _entity.getItems().getItemAtSlot(::Const.ItemSlot.Mainhand);
            local ret = __original(_entity);
            ::Autopilot.putBack(_entity, next, old);
            return ret;
        }
    });
}
