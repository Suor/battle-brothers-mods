// ai_throw_bomb for bros: throws what is in the offhand or slings it from the bag (Reforged), takes a bomb out of
// the bag where vanilla conjures one, and weighs flasks too
this.autopilot_throw_bomb <- ::inherit("scripts/ai/tactical/behaviors/ai_throw_bomb", {
    // Skill ID to its evaluator, sling ones are Reforged's for bombs in the bag
    Evaluators = {
        "actives.throw_fire_bomb": "evaluateFireBomb"
        "actives.sling_fire_bomb": "evaluateFireBomb"
        "actives.throw_daze_bomb": "evaluateDazeBomb"
        "actives.sling_daze_bomb": "evaluateDazeBomb"
        "actives.throw_acid_flask": "evaluateAcid"
        "actives.sling_acid_flask": "evaluateAcid"
        "actives.throw_holy_water": "evaluateHolyWater"
        "actives.sling_holy_water": "evaluateHolyWater"
        "actives.rf_throw_grave_chill_bomb": "evaluateGraveChill"
    }
    // Bag item ID to the skill it gives in the offhand
    Bombs = {
        "weapon.fire_bomb": "scripts/skills/actives/throw_fire_bomb_skill"
        "weapon.daze_bomb": "scripts/skills/actives/throw_daze_bomb_skill"
        "weapon.acid_flask": "scripts/skills/actives/throw_acid_flask"
        "weapon.holy_water": "scripts/skills/actives/throw_holy_water"
        "weapon.rf_grave_chill_bomb": "scripts/skills/actives/rf_throw_grave_chill_bomb_skill"
    }
    m = {
        BagItem = null
    },
    function create()
    {
        ai_throw_bomb.create();
        m.ID = ::Const.AI.Behavior.ID.AP_ThrowBomb;
        m.Order = ::Const.AI.Behavior.Order.AP_ThrowBomb;
        m.PossibleSkills = [];
        foreach (id, _ in Evaluators) m.PossibleSkills.push(id);
    }

    function onEvaluate( _entity )
    {
        m.Selection = null;
        m.Skill = null;
        m.BagItem = null;
        if (_entity.getActionPoints() < ::Const.Movement.AutoEndTurnBelowAP) return 0;
        if (_entity.getMoraleState() == ::Const.MoraleState.Fleeing) return 0;
        if (!getAgent().hasVisibleOpponent()) return 0;

        local best = null;
        foreach (id in m.PossibleSkills) {
            local skill = _entity.getSkills().getSkillByID(id);
            if (skill == null || !skill.isUsable() || !skill.isAffordable()) continue;
            local sel = evaluateBombs(_entity, skill);
            sel.Score *= getFatigueScoreMult(skill);
            if (sel.Score > 0 && (best == null || sel.Score > best.Score)) {
                best = sel;
                m.Skill = skill;
            }
        }
        local bag = evaluateBag(_entity);
        if (bag != null && (best == null || bag.Score > best.Score)) {
            best = bag;
            m.Skill = null;
            m.BagItem = bag.Item;
        }
        if (best == null) return 0;
        m.Selection = best;
        return ::Const.AI.Behavior.Score.AP_ThrowBomb * best.Score * getProperties().BehaviorMult[m.ID];
    }

    // The best bomb in the bag to take into a free offhand and throw this turn
    function evaluateBag( _entity )
    {
        local items = _entity.getItems();
        if (items.getItemAtSlot(::Const.ItemSlot.Offhand) != null) return null;
        local main = items.getItemAtSlot(::Const.ItemSlot.Mainhand);
        if (main != null && main.getBlockedSlotType() == ::Const.ItemSlot.Offhand) return null;

        local best = null, seen = {};
        foreach (item in items.getAllItemsAtSlot(::Const.ItemSlot.Bag)) {
            local id = item.getID();
            if (!(id in Bombs) || id in seen) continue;
            seen[id] <- true;
            if (!::Autopilot.canEquip(_entity, item)) continue;
            local skill = ::new(Bombs[id]);
            skill.setContainer(_entity.getSkills());
            if (_entity.getActionPoints() - items.getActionCost([item]) < skill.getActionPointCost()) continue;
            if (_entity.getFatigueMax() - _entity.getFatigue() < skill.getFatigueCost()) continue;
            local sel = evaluateBombs(_entity, skill);
            sel.Score *= getFatigueScoreMult(skill);
            sel.Item <- item;
            if (sel.Score > 0 && (best == null || sel.Score > best.Score)) best = sel;
        }
        return best;
    }

    function onExecute( _entity )
    {
        if (m.BagItem == null) return ai_throw_bomb.onExecute(_entity);

        local items = _entity.getItems();
        items.removeFromBag(m.BagItem);
        items.equip(m.BagItem);
        ::Autopilot.putBack(_entity, m.BagItem, null);
        items.payForAction([m.BagItem]);
        m.BagItem = null;
        return true;
    }

    function evaluateBombs( _entity, _skill = null )
    {
        local name = Evaluators[_skill.getID()], myTile = _entity.getTile(), tiles = [];
        // A bomb's blast covers the tiles around the target, the thrower's own at range 1
        local area = name == "evaluateFireBomb" || name == "evaluateDazeBomb";
        local minRange = area ? ::Math.max(2, _skill.getMinRange()) : _skill.getMinRange();
        local maxRange = _skill.getMaxRange() + (_skill.isRanged() ? myTile.Level : 0);
        ::Tactical.queryTilesInRange(myTile, minRange, maxRange, false, [], onQueryTile, tiles);
        return this[name](_entity, tiles, _skill);
    }

    // A flask hits the target and each bystander at its level or below with a 1 in 3 chance
    function evaluateFlask( _entity, _tiles, _skill, _isAffected )
    {
        local ret = {Score = 0, Target = null};
        foreach (tile in _tiles) {
            if (!tile.IsOccupiedByActor || !_skill.isUsableOn(tile)) continue;
            local target = tile.getEntity();
            if (target.isAlliedWith(_entity) || !_isAffected(target)) continue;

            local score = queryTargetValue(_entity, target, null);
            for (local i = 0; i < 6; i++) {
                if (!tile.hasNextTile(i)) continue;
                local next = tile.getNextTile(i);
                if (!next.IsOccupiedByActor || next.Level > tile.Level) continue;
                local e = next.getEntity();
                if (!_isAffected(e)) continue;
                if (e.isAlliedWith(_entity)) score -= 0.33 * (e.isPlayerControlled() ? 2 : 1);
                else score += 0.33 * queryTargetValue(_entity, e, null);
            }
            if (score > ret.Score) {
                ret.Score = score;
                ret.Target = tile;
            }
        }
        return ret;
    }

    function evaluateAcid( _entity, _tiles, _skill )
    {
        local B = ::Const.BodyPart;
        return evaluateFlask(_entity, _tiles, _skill, @(_e) !_e.getFlags().has("lindwurm")
            && _e.getArmor(B.Body) + _e.getArmor(B.Head) > 0 && !_e.getSkills().hasSkill("effects.acid"));
    }

    function evaluateHolyWater( _entity, _tiles, _skill )
    {
        return evaluateFlask(_entity, _tiles, _skill,
            @(_e) _e.getFlags().has("undead") && !_e.getSkills().hasSkill("effects.holy_water"));
    }

    function evaluateGraveChill( _entity, _tiles, _skill )
    {
        return evaluateFlask(_entity, _tiles, _skill,
            @(_e) _skill.isActorValid(_e) && !_e.getSkills().hasSkill("effects.rf_grave_chill"));
    }
});
