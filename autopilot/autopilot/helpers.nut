// More enemies around _tile than allies to share them with
::Autopilot.isOutnumberedAt <- function (_entity, _tile) {
    local allies = 0;
    foreach (a in ::std.Tile.iterAdjacentActors(_tile))
        if (a.getID() != _entity.getID() && a.isAlliedWith(_entity)) allies++;
    return _tile.getZoneOfControlCountOtherThan(_entity.getAlliedFactions()) > allies + 1;
}
// Cost of walking to within _range of _tile this turn, null if there is no way
::Autopilot.walkCost <- function (_entity, _tile, _range = 0) {
    local nav = ::Tactical.getNavigator(), s = nav.createSettings();
    s.ActionPointCosts = _entity.getActionPointCosts();
    s.FatigueCosts = _entity.getFatigueCosts();
    s.FatigueCostFactor = 0.0;
    s.ActionPointCostPerLevel = _entity.getLevelActionPointCost();
    s.FatigueCostPerLevel = _entity.getLevelFatigueCost();
    s.AllowZoneOfControlPassing = false;
    s.ZoneOfControlCost = 0;
    s.AlliedFactions = _entity.getAlliedFactions();
    s.Faction = _entity.getFaction();
    if (!nav.findPath(_entity.getTile(), _tile, s, _range)) return null;
    return nav.getCostForPath(_entity, s, _entity.getActionPoints(), _entity.getFatigueMax() - _entity.getFatigue());
}
// Vanilla's fatigue score mult for spending _fatigue
::Autopilot.fatigueScoreMult <- function (_entity, _fatigue) {
    if (_entity.getCurrentProperties().FatigueEffectMult == 0) return 1.0;
    return 0.4 + 0.6 * (1.0 - ::Math.maxf(0, _fatigue) / (_entity.getFatigueMax() - _entity.getFatigue()));
}
// AP of the cheapest melee attack the bro has, null if none
::Autopilot.cheapestSwing <- function (_entity) {
    local ap = null;
    foreach (s in _entity.getSkills().queryActives())
        if (s.isAttack() && !s.isRanged() && s.isUsable())
            ap = ap == null ? s.getActionPointCost() : ::Math.min(ap, s.getActionPointCost());
    return ap;
}
// The ammo type a weapon shoots from the Ammo slot, null if it needs none
::Autopilot.ammoTypeFor <- function (_weapon) {
    if (_weapon == null || !_weapon.isItemType(::Const.Items.ItemType.RangedWeapon) || _weapon.getAmmoMax() > 0)
        return null;
    local W = ::Const.Items.WeaponType, A = ::Const.Items.AmmoType;
    if (_weapon.isWeaponType(W.Bow)) return A.Arrows;
    if (_weapon.isWeaponType(W.Crossbow)) return A.Bolts;
    if (_weapon.isWeaponType(W.Firearm)) return A.Powder;
    return null;
}
// Non-empty ammo of _type in the bag
::Autopilot.bagAmmo <- function (_entity, _type) {
    // Throwing weapons and firelances are Ammo too, but have no getAmmoType()
    return _entity.getItems().getAllItemsAtSlot(::Const.ItemSlot.Bag).filter(
        @(_, item) item.getSlotType() == ::Const.ItemSlot.Ammo && item.getAmmo() > 0 && item.getAmmoType() == _type);
}
// _weapon needs no ammo, is loaded, or non-empty ammo of its type is in the Ammo slot or the bag
::Autopilot.hasAmmoFor <- function (_entity, _weapon) {
    local type = ::Autopilot.ammoTypeFor(_weapon);
    if (type == null || "isLoaded" in _weapon && _weapon.isLoaded()) return true;
    local ammo = _entity.getItems().getItemAtSlot(::Const.ItemSlot.Ammo);
    if (ammo != null && ammo.getAmmo() > 0 && ammo.getAmmoType() == type) return true;
    return ::Autopilot.bagAmmo(_entity, type).len() > 0;
}
// AP left after walking to within _range of _tile this turn, -1 if out of reach
::Autopilot.apLeftAfterWalk <- function (_entity, _tile, _range = 0) {
    local cost = ::Autopilot.walkCost(_entity, _tile, _range);
    if (cost == null || !cost.IsComplete || cost.End.getDistanceTo(_tile) > _range) return -1;
    return _entity.getActionPoints() - cost.ActionPointsRequired;
}
