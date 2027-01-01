// More enemies around _tile than allies to share them with
::Autopilot.isOutnumberedAt <- function (_entity, _tile) {
    local allies = 0;
    foreach (a in ::std.Tile.iterAdjacentActors(_tile))
        if (a.getID() != _entity.getID() && a.isAlliedWith(_entity)) allies++;
    return _tile.getZoneOfControlCountOtherThan(_entity.getAlliedFactions()) > allies + 1;
}
// Cost of walking to within _range of _tile this turn, null if there is no way
::Autopilot.walkCost <- function (_entity, _tile, _range = 0) {
    // The game's search goes through a mate on _tile and back around him with no end
    if (_range > 0 && _tile.IsOccupiedByActor && _tile.getDistanceTo(_entity.getTile()) <= 1
        && _tile.getEntity().isAlliedWith(_entity)) return null;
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
// A throwing weapon is its own ammo
::Autopilot.isThrownOut <- function (_weapon) {
    return _weapon != null && _weapon.isItemType(::Const.Items.ItemType.RangedWeapon)
        && _weapon.getAmmoMax() > 0 && _weapon.getAmmo() == 0;
}
// _weapon needs no ammo, is loaded, or non-empty ammo of its type is in the Ammo slot or the bag
::Autopilot.hasAmmoFor <- function (_entity, _weapon) {
    if (::Autopilot.isThrownOut(_weapon)) return false;
    local type = ::Autopilot.ammoTypeFor(_weapon);
    if (type == null || "isLoaded" in _weapon && _weapon.isLoaded()) return true;
    local ammo = _entity.getItems().getItemAtSlot(::Const.ItemSlot.Ammo);
    if (ammo != null && ammo.getAmmo() > 0 && ammo.getAmmoType() == type) return true;
    return ::Autopilot.bagAmmo(_entity, type).len() > 0;
}
::Autopilot.canShoot <- function (_entity) {
    return _entity.isArmedWithRangedWeapon()
        && hasAmmoFor(_entity, _entity.getItems().getItemAtSlot(::Const.ItemSlot.Mainhand));
}
// Whether he may use Take Aim of Reforged and still shoot: nothing in the way matters then, no miss
// goes astray. For a handgonne it widens the blast instead
::Autopilot.canTakeAim <- function (_entity, _shot) {
    local aim = _entity.getSkills().getSkillByID("actives.rf_take_aim");
    return aim != null && ::Autopilot.isUnderAIControl(_entity) && aim.isUsable()
        && _shot.getID() != "actives.fire_handgonne" && ::Autopilot.weight(_entity, "aim") != 0
        && aim.getActionPointCost() + _shot.getActionPointCost() <= _entity.getActionPoints()
        && aim.getFatigueCost() + _shot.getFatigueCost()
            <= _entity.getFatigueMax() - _entity.getFatigue();
}
// Chances to hit _target and those a shot may go astray to, {hit, strays = [[actor, chance], ...]}.
// _known keeps hit chances between calls, for one skill used from one tile.
::Autopilot.shotOdds <- function (_skill, _user, _target, _known = null) {
    if (_known == null) _known = {};
    local function hitchance(_actor) {
        local id = _actor.getID();
        if (!(id in _known)) _known[id] <- _skill.getHitchance(_actor);
        return _known[id];
    }
    local C = ::Const.Combat, from = _user.getTile(), to = _target.getTile();
    local dist = from.getDistanceTo(to), props = _user.getCurrentProperties();
    local trust = ::Autopilot.weight(_user, "hit"), blocked = 0.0, strays = [];
    local hit = ::Math.minf(1.0, hitchance(_target) / 100.0 * trust);
    local function stray(_tile, _part) {
        if (!_tile.IsOccupiedByActor || _part <= 0) return;
        local actor = _tile.getEntity();
        local chance = ::Math.max(5, hitchance(actor) + props.HitChanceOnDiversion);
        strays.push([actor, _part * chance / 100.0]);
    }
    if (dist > 1) {
        local tiles = ::Const.Tactical.Common.getBlockedTiles(from, to, _user.getFaction());
        if (tiles.len() > 0)
            blocked = C.RangedAttackBlockedChance * props.RangedAttackBlockedChanceMult;
        if (blocked > 0 && ::Autopilot.canTakeAim(_user, _skill))
            return {hit = ::Math.minf(0.95, hit / (1.0 - blocked)), strays = []};
        foreach (tile in tiles) stray(tile, blocked / tiles.len());
    }
    if (dist > 2) {
        local miss = 1.0 - blocked - hit, behind = from.getDirectionTo(to);
        for (local dir = 0; dir < ::Const.Direction.COUNT; dir++) {
            if (!to.hasNextTile(dir)) continue;
            local tile = to.getNextTile(dir);
            if (tile.Level - to.Level > C.DiversionMaxLevelDifference) continue;
            // A miss goes to a random side only from afar, straight on otherwise
            if (dist >= C.DiversionSpreadMinDist) stray(tile, miss / ::Const.Direction.COUNT);
            else if (dir == behind) stray(tile, miss);
        }
    }
    return {hit = hit, strays = strays};
}
// AP left after walking to within _range of _tile this turn, -1 if out of reach
::Autopilot.apLeftAfterWalk <- function (_entity, _tile, _range = 0) {
    local cost = ::Autopilot.walkCost(_entity, _tile, _range);
    if (cost == null || !cost.IsComplete || cost.End.getDistanceTo(_tile) > _range) return -1;
    return _entity.getActionPoints() - cost.ActionPointsRequired;
}

// Skill ID to the IDs of behaviors listing it, other mods' too
local skillBehaviors = null;
local function getSkillBehaviors() {
    if (skillBehaviors != null) return skillBehaviors;
    skillBehaviors = {};
    // Bombs and poisons go by their settings, EngageRanged is a way to walk, not a use of the skill
    local ID = ::Const.AI.Behavior.ID;
    local skip = [ID.ThrowBomb, ID.AlwaysUse, ID.EngageRanged];
    foreach (id, script in ::MSU.AI.BehaviorIDToScriptMap) {
        if (skip.find(id) != null) continue;
        local behavior = ::new(script);
        if (!("PossibleSkills" in behavior.m)) continue;
        foreach (skill in behavior.m.PossibleSkills) {
            if (!(skill in skillBehaviors)) skillBehaviors[skill] <- [];
            skillBehaviors[skill].push(id);
        }
    }
    return skillBehaviors;
}
// Behaviors for the skills that none of the agent's own uses
::Autopilot.addSkillBehaviors <- function (_agent, _skills) {
    local ID = ::Const.AI.Behavior.ID, used = {};
    foreach (b in _agent.m.Behaviors)
        if ("PossibleSkills" in b.m && b.getID() != ID.EngageRanged)
            foreach (skill in b.m.PossibleSkills) used[skill] <- true;
    foreach (skill, ids in getSkillBehaviors()) {
        if (skill in used || !_skills.hasSkill(skill)) continue;
        foreach (id in ids) {
            if (id == ID.ThrowNet && !::Autopilot.conf("nets")) continue;
            if (_agent.getBehavior(id) == null)
                _agent.addBehavior(::new(::MSU.AI.getBehaviorScriptFromID(id)));
        }
    }
}

// Held to be played, not to fight with
::Autopilot.isInstrument <- function (_item) {
    if (_item == null) return false;
    local id = _item.getID();
    return id == "weapon.lute" || id == "weapon.barbarian_drum";
}

// Surely over _turns of walking away from _tile, told without a path search:
// each step costs at least the cheapest terrain
::Autopilot.isOverTurnsAway <- function (_actor, _tile, _turns) {
    if (!::std.Actor.isValidTarget(_actor)) return false;
    local costs = _actor.getActionPointCosts(), min = costs[1];
    for (local i = 2; i < costs.len(); i++) if (costs[i] < min) min = costs[i];
    return (_actor.getTile().getDistanceTo(_tile) - 1) * min > _turns * _actor.getActionPointsMax();
}
