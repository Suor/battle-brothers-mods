local mod = ::Hooks.getMod("mod_autopilot_new");
local Actor = ::std.Actor;

// Fix crash with skill loosing container,
// happens when actor looses a skill while evaluating possible targets,
// i.e. weapon breaks as a result of previous attack delayed calc.
mod.hookTree("scripts/skills/skill", function (q) {
    q.onVerifyTarget = @(__original) function (_originTile, _targetTile) {
        if (this.m.Container == null ||  this.m.Container.isNull()) return false;
        return __original(_originTile, _targetTile);
    }
    // Wrap MSU broken weapon bug, i.e. skill loosing container between onEvaluate and onExecute
    q.use = @(__original) function (_targetTile, _forFree = false) {
        if (this.m.Container == null ||  this.m.Container.isNull()) return false;
        return __original(_targetTile, _forFree);
    }
})

// Fix crash after ranged actor killing somebody or enemy dying while ranged actor is thinking
mod.hook("scripts/ai/tactical/behaviors/ai_engage_ranged", function (q) {
    // Walk in the general direction of the closest reachable known opponent. Used as a fallback
    // when the vanilla candidate-tile search produced nothing — usually because no tile within
    // search radius has line of sight to any enemy. Vanilla only enters this branch when enemies
    // are >12 tiles away (see ai_engage_ranged.nut:381–411), which leaves an autopilot ranged
    // bro stuck on Idle when enemies are closer but visually blocked.
    local function walkBlindly(_b, _entity, _maxRange) {
        // Bail if the bro no ranged weapon - wait until switched to ranged.
        // NOTE: might also trigger bug where a guy stepping 1 tile back and forth.
        if (!_entity.isArmedWithRangedWeapon()) return false;
        local navigator = ::Tactical.getNavigator();
        local myTile = _entity.getTile();
        local settings = navigator.createSettings();
        settings.ActionPointCosts = _entity.getActionPointCosts();
        settings.FatigueCosts = _entity.getFatigueCosts();
        settings.FatigueCostFactor = 0.0;
        settings.ActionPointCostPerLevel = _entity.getLevelActionPointCost();
        settings.FatigueCostPerLevel = _entity.getLevelFatigueCost();
        settings.AllowZoneOfControlPassing = false;
        settings.ZoneOfControlCost = ::Const.AI.Behavior.ZoneOfControlAPPenalty;
        settings.AlliedFactions = _entity.getAlliedFactions();
        settings.Faction = _entity.getFaction();
        local stopAt = ::Math.min(12,
            ::Math.max(::Const.AI.Behavior.RangedEngageMinQueryRadius, _maxRange));
        _b.m.ValidTargets.sort(_b.onSortByDistance);
        foreach (target in _b.m.ValidTargets) {
            if (!navigator.findPath(myTile, target.Tile, settings, stopAt)) continue;
            local cost = navigator.getCostForPath(_entity, settings,
                _entity.getActionPoints(), _entity.getFatigueMax() - _entity.getFatigue());
            if (cost.Tiles == 0) continue;
            _b.m.TargetDist = stopAt;
            _b.m.TargetTile = target.Tile;
            _b.m.TargetDanger = 0;
            return true;
        }
        return false;
    }

    local function cleanup(_b) {
        _b.m.ValidTargets = _b.m.ValidTargets.filter(@(_, t) Actor.isAlive(t.Actor));
        _b.m.PotentialDanger = _b.m.PotentialDanger.filter(@(_, a) Actor.isAlive(a));
    }

    q.selectBestTargetTile = @(__original) function (_entity, _maxRange, _considerLineOfFire, _visibleTileNeeded) {
        // The line `targetScore *= BlockedByAllyMult * (1.0 - TargetPriorityHittingAlliesMult)` in
        // vanilla selectBestTargetTile (~line 541) inverts the convention used everywhere else:
        //     lower mult = less willing to hit allies
        // We also extend the range to [-1, 1] so player bros can set mult to -0.9 for an extra
        // strong friendly-fire avoidance (via subtraction in ai_attack_bow etc.). Here we remap
        // [-1, 1] -> [1, 0] so the formula `0.5 * (1 - f(mult))` yields (1 + mult) / 4:
        //     mult=-1.0 -> 0.0 (fully ditched), -0.9 -> 0.025, 0.1 -> 0.275, 1.0 -> 0.5 (lich)
        local props = this.getProperties();
        local savedMult = props.TargetPriorityHittingAlliesMult;
        props.TargetPriorityHittingAlliesMult = (1.0 - savedMult) / 2.0;

        local ret;
        local gen = __original(_entity, _maxRange, _considerLineOfFire, _visibleTileNeeded);

        while (true) {
            // The problem with this is while we go through tiles a target might become invalid,
            // usually after a ranged bro shoots someone and we are evaluating his next shot
            cleanup(this);
            ret = resume gen;
            if (ret != null) {
                props.TargetPriorityHittingAlliesMult = savedMult;
                if (this.m.TargetTile == null && "_autopilot" in _entity.m
                        && this.m.ValidTargets.len() > 0
                        && walkBlindly(this, _entity, _maxRange)) {
                    ::logInfo("autopilot: " + _entity.getName()
                         + " walking blindly toward known enemy");
                }
                return ret;
            }
            yield ret;
        }
    }
})

// Fix melee target or entity breaking (dying, going out of map) between onEvaluate and onExecute
mod.hook("scripts/ai/tactical/behaviors/ai_engage_melee", function (q) {
    q.onExecute = @(__original) function (_entity) {
        if (!Actor.isAlive(_entity)
            || this.m.TargetActor != null && !Actor.isValidTarget(this.m.TargetActor)) return true;
        return __original(_entity);
    }
})

// A path costs one whose fatigue builds up faster as much as its steps do. Counted cheaper, it's
// chosen by AI again and again, no step of it is made and the turn never ends.
mod.hook("scripts/entity/tactical/actor", function (q) {
    q.getFatigueCosts = @(__original) function () {
        local mult = this.getCurrentProperties().FatigueEffectMult;
        return __original().map(@(c) ::Math.ceil(c * mult).tointeger());
    }
    q.getLevelFatigueCost = @(__original) function () {
        return ::Math.ceil(__original() * this.getCurrentProperties().FatigueEffectMult)
            .tointeger();
    }
})

// A kill by fire comes with no skill, Reforged's Feral Rage reads it, and the error leaves the dead
// one in the battle, which never ends then. Only a melee kill angers, so fire doesn't
if (::Hooks.hasMod("mod_reforged"))
        mod.hook("scripts/skills/perks/perk_rf_feral_rage", function (q) {
    q.onTargetKilled = @(__original) function (_targetEntity, _skill) {
        if (_skill != null) __original(_targetEntity, _skill);
    }
})

// Break out of ai_engage_melee spin: vanilla onExecute can return true with zero tile/AP
// progress (e.g. findPath fails post-eval), then evaluate picks the same TargetTile from an
// unchanged world and the bro cycles ~1/sec. Detector: full onExecute series returned true
// but the bro neither moved, spent AP, nor took a wait turn. State on _entity.m._apStuck so
// the entityWaitTurn hook below can flag .waited without reaching into the behavior.
mod.hook("scripts/ai/tactical/behaviors/ai_engage_melee", function (q) {
    q.evaluate = @(__original) function (_entity) {
        if ("_apStuck" in _entity.m && _entity.m._apStuck.disabled) {
            this.m.Score = 0;
            return true;
        }
        // Vanilla resumes the generator an error has killed forever, hanging the battle.
        // Its own such error comes when he is to wait where he stands, so wait.
        if (this.m.Thread != null && this.m.Thread.getstatus() == "dead") {
            this.m.Thread = null;
            this.m.TargetTile = null;
            this.m.IsWaitingBeforeMove = _entity.isAbleToWait();
            this.m.Score = !this.m.IsWaitingBeforeMove ? 0
                : ::Const.AI.Behavior.Score.Engage * this.getProperties().BehaviorMult[this.m.ID];
            return true;
        }
        return __original(_entity);
    }
    q.onBeforeExecute = @(__original) function (_entity) {
        __original(_entity);
        _entity.m._apStuck <- {
            tileID = _entity.getTile().ID
            ap = _entity.getActionPoints()
            waited = false
            disabled = false
        }
    }
    q.onExecute = @(__original) function (_entity) {
        local result = __original(_entity);
        if (!result) return result;
        local s = _entity.m._apStuck;
        if (_entity.getTile().ID == s.tileID && _entity.getActionPoints() == s.ap && !s.waited) {
            ::logWarning("autopilot: " + _entity.getName()
                + " engage_melee made no progress, disabling");
            s.disabled = true;
        }
        return result;
    }
})

mod.hook("scripts/ui/screens/tactical/modules/turn_sequence_bar/turn_sequence_bar",
        function (q) {
    q.entityWaitTurn = @(__original) function (_entity) {
        local result = __original(_entity);
        if (result && _entity != null && "_apStuck" in _entity.m) {
            _entity.m._apStuck.waited = true;
        }
        return result;
    }
    // Unfreeze the turn bar after a JS/SQ desync. onEntityEntersFirstSlot returns null when JS
    // asks to promote an entity squirrel no longer has - which happens when the active entity
    // dies on its own turn (e.g. a delayed riposte): initNextTurn advances the squirrel queue and
    // sets IsLocked, but the JS-side removeEntity never lands, so JS keeps the dead entity in the
    // first slot. Its promotion returns null, onEntityEnteredFirstSlotFully never fires, IsLocked
    // stays true and the battle hangs. Drop the ghost on the JS side so it advances to the next,
    // real entity and the lock clears. (Self-healing: chains over several ghosts if needed.)
    q.onEntityEntersFirstSlot = @(__original) function (_entityId) {
        local res = __original(_entityId);
        if (res == null && this.findEntityByID(this.m.AllEntities, _entityId) == null) {
            ::logWarning("autopilot: turn bar JS/SQ desync, dropping ghost id=" + _entityId);
            this.m.JSHandle.call("removeEntity", _entityId);
        }
        return res;
    }
})

mod.hook("scripts/ai/tactical/behavior", function (q) {
    // Sometimes _tile might be 0 ???
    q.querySpearwallValueForTile = @(__original) function (_entity, _tile) {
        if (!_tile) return 0.0;
        return __original(_entity, _tile);
    }
    // Note the reverse params order
    q.hasNegativeTileEffect = @(__original) function (_tile, _entity) {
        if (!_tile) return 0.0;
        return __original(_tile, _entity);
    }

    // For player actors whether somebody is ranged or not is decided by his vision,
    // so a throwing guy in a big hat at night suddenly becomes not ranged for AI.
    // This makes 2-tile bros start to hide behind such guy :)
    q.isRangedUnit = @(__original) function (_entity) {
        if (typeof _entity == "instance" && _entity.isNull()) return false;
        if ("_autopilot" in _entity.m) {
            return _entity.m._autopilot.ranged || _entity.hasRangedWeapon();
        }
        return __original(_entity);
    }
})

// ai_attack_knockout.getBestTarget() tries to call .getExpectedDamage` on attack of oppotunity of
// the _entity, if there is none combat hangs up
mod.hook("scripts/ai/tactical/behaviors/ai_attack_knock_out", function (q) {
    q.getBestTarget = @(__original) function (_entity, _skill, _targets) {
        local skills = _entity.getSkills();
        local attackSkill = skills.getAttackOfOpportunity();
        if (attackSkill != null) return __original(_entity, _skill, _targets);

        local function mock_getAttackOfOpportunity() {
            return {
                function getActionPointCost() {return 4}
                function getExpectedDamage(target) {
                    return {ArmorDamage = 0, DirectDamage = 0, HitpointDamage = 0, TotalDamage = 0}
                }
            }
        }
        local mock = {
            function getSkills() {
                return {
                    getAttackOfOpportunity = mock_getAttackOfOpportunity
                }.setdelegate(skills)
            }
        }.setdelegate(_entity.get());

        return __original(mock, _skill, _targets);
    }
})


// Locked bag slots are counted as empty, so drawing a two-hander from a full bag bags the shield and loses the old weapon
mod.hook("scripts/items/item_container", function (q) {
    q.getNumberOfEmptySlots = @(__original) function (_slotType) {
        if (_slotType != ::Const.ItemSlot.Bag) return __original(_slotType);
        local n = 0, bag = this.m.Items[_slotType];
        for (local i = 0; i < ::Math.min(bag.len(), this.m.UnlockedBagSlots); i++)
            if (bag[i] == null) n++;
        return n;
    }
})

// Fix hang when pickup weapon is selected but entity can't actually equip it (e.g. animals)
mod.hook("scripts/ai/tactical/behaviors/ai_pickup_weapon", function (q) {
    q.onEvaluate = @(__original) function (_entity) {
        if ("_apSkipPickup" in _entity.m) return this.Const.AI.Behavior.Score.Zero;
        if (::Autopilot.isUnderAIControl(_entity)
            && ::Autopilot.weaponsToPick(_entity, _entity.getTile()).len() == 0) return 0;
        return __original(_entity);
    }
    q.onExecute = @(__original) function (_entity) {
        // Vanilla tries the first melee weapon on the tile only
        if (::Autopilot.isUnderAIControl(_entity)) {
            local onTile = _entity.getTile().Items;
            local fit = ::Autopilot.weaponsToPick(_entity, _entity.getTile());
            if (fit.len() > 0) {
                onTile.remove(onTile.find(fit[0]));
                onTile.insert(0, fit[0]);
            }
        }
        local ret = __original(_entity);
        if (ret && !_entity.isArmed()) {
            ::logWarning("autopilot: " + _entity.getName() + " failed to pick up weapon, disabling");
            _entity.m._apSkipPickup <- true;
        }
        return ret;
    }
})

// Vanilla compares a shooter's targets without their value, so taunt and priorities don't pull him:
// a target alone gets its full score, so pick the best of them one by one
mod.hook("scripts/ai/tactical/behaviors/ai_attack_bow", function (q) {
    q.selectBestTargetAndSkill = @(__original) function (_entity, _targets, _skills) {
        if (!::Autopilot.fixesAI(_entity)) return __original(_entity, _targets, _skills);
        local best = null, bestScore = 0.0, myTile = _entity.getTile();
        local ours = "_autopilot" in _entity.m;
        local known = _skills.map(@(_) {hits = {}, values = {}});
        foreach (t in _targets) {
            if (!ours) {
                local score = __original(_entity, [t], _skills);
                if (score > bestScore) { best = t; bestScore = score; }
                continue;
            }
            if (t.Actor.isNull() || !t.Actor.getTile().IsVisibleForEntity) continue;
            local tile = t.Actor.getTile();
            foreach (i, s in _skills) {
                if (!s.isInRange(tile) || !s.onVerifyTarget(myTile, tile)) continue;
                local score = this.scoreRangedTarget(_entity, t.Actor, s, known[i]);
                if (score > bestScore) { best = t; bestScore = score; }
            }
        }
        if (ours && best == null) {  // Any shot does more harm than good
            this.m.TargetTile = null;
            this.m.SelectedSkill = null;
            return 0.0;
        }
        return __original(_entity, best == null ? _targets : [best], _skills);
    }
})

// The great delayed melee kill fix.
// Same problem as with ranged kill, but the fix is more complicated - we wrap all the known
// opponents and allies into special WeakTableRef descendant, which will save the day when
// some code will try to access bad actor.
mod.hook("scripts/ai/tactical/strategy", function (q) {
    q.onOpponentSighted = @(__original) function (_entity) {
        __original(ActorRef(_entity));
    }
})
mod.hook("scripts/ai/tactical/agent", function (q) {
    q.compileKnownAllies = @(__original) function () {
        __original();
        this.m.KnownAllies = this.m.KnownAllies.map(@(e) ::ActorRef(e));
    }
})

// How soon a foe gets to a tile takes a path search, and a shooter asks it of every foe for each
// tile he weighs, the same ones again, over all the frames he thinks. The answers hold till someone
// moves, dies or changes in what a path depends on.
local soon = {At = -1, Checked = false, Field = null, Known = null};
local function field(_entity) {
    local ret = "" + _entity.getID();
    foreach (e in ::Tactical.Entities.getAllInstancesAsArray()) {
        if (!e.isPlacedOnMap()) continue;
        local p = e.getCurrentProperties();
        ret += " " + e.getID() + ":" + e.getTile().ID + ":" + e.getFaction()
            + ":" + e.isExertingZoneOfControl() + ":" + e.m.IsExertingZoneOfOccupation
            + ":" + e.getActionPointsMax() + ":" + p.MovementAPCostMult
            + ":" + p.MovementAPCostAdditional + ":" + e.m.ActionPointCosts
            + ":" + e.m.LevelActionPointCost;
    }
    return ret;
}
mod.hook("scripts/ai/tactical/agent", function (q) {
    q.evaluate = @(__original) function (_entity) {
        soon.At = ::Time.getFrame();
        soon.Checked = false;
        __original(_entity);
        soon.At = -1;
    }
})

mod.hook("scripts/ai/tactical/behavior", function (q) {
    q.queryTargetValue = @(__original) function (_entity, _target, _skill = null) {
        if (!Actor.isValidTarget(_target)) return 0;
        return __original(_entity, _target, _skill);
    }
    q.queryActorTurnsNearTarget = @(__original) function (_actor, _target, _entity) {
        if (!Actor.isValidTarget(_actor) || !Actor.isValidTarget(_entity)) return {
            Turns = 9000.0
            TurnsWithAttack = 9000.0
            InZonesOfControl = false
            InZonesOfOccupation = false
        }
        if (soon.At != ::Time.getFrame()) return __original(_actor, _target, _entity);
        if (!soon.Checked) {
            local now = field(_entity);
            if (now != soon.Field) soon.Known = {};
            soon.Field = now;
            soon.Checked = true;
        }
        local known = soon.Known, key = _actor.getID() + ":" + _target.ID;
        if (!(key in known)) known[key] <- __original(_actor, _target, _entity);
        return clone known[key];
    }
})

// One too far to be a danger is told without a path search
mod.hook("scripts/ai/tactical/behaviors/ai_engage_ranged", function (q) {
    q.getDangerFromActor = @(__original) function (_actor, _target, _entity) {
        local turns = ::Const.AI.Behavior.RangedEngageKeepMinTurnsAway;
        if (::Autopilot.isOverTurnsAway(_actor, _target, turns)) return 0.0;
        return __original(_actor, _target, _entity);
    }
})

// One rising from the ground is no target for a second, so AI doesn't know him, while others act.
// He is a foe from the start now, and nobody starts to act nor is given orders till all are up.
mod.hook("scripts/camera/tactical_camera_director", function (q) {
    // By time, not by IsRaising: off the screen it lasts till he is drawn
    q.m.autopilot_RisingTill <- 0.0;
    q.autopilot_isRising <- @() ::Time.getVirtualTimeF() < this.m.autopilot_RisingTill;
    q.autopilot_isToRise <- function () {
        foreach (e in this.m.Events)
            if (e.State != ::Const.Tactical.CameraEventState.WaitOnFinalization
                && typeof e.Tag == "table" && "IsResurrectable" in e.Tag) return true;
        return false;
    }
})
mod.hook("scripts/entity/tactical/actor", function (q) {
    q.riseFromGround = @(__original) function (_speedMult = 1.0) {
        __original(_speedMult);
        if (this.m.IsRaising) this.m.IsAttackable = true;
        local camera = ::Tactical.CameraDirector;
        if (this.getTile().IsVisibleForPlayer)
            camera.m.autopilot_RisingTill = ::Math.maxf(camera.m.autopilot_RisingTill,
                ::Time.getVirtualTimeF() + ::Const.Combat.ResurrectAnimationTime * _speedMult);
        // Foes are looked for as a turn starts, the first of a round has started his
        local all = ::Tactical.TurnSequenceBar.getCurrentEntities();
        local agent = all.len() == 0 ? null : all[0].getAIAgent();
        if (agent != null) agent.getStrategy().compileKnownOpponents();
    }
})
mod.hook("scripts/ai/tactical/agent", function (q) {
    q.m.autopilot_IsActing <- false;
    q.think = @(__original) function (_evaluateOnly = false) {
        if (!::Tactical.CameraDirector.autopilot_isToRise()) __original(_evaluateOnly);
    }
    q.evaluate = @(__original) function (_entity) {
        this.m.autopilot_IsActing = false;
        __original(_entity);
    }
    // False is "not done yet", he is asked again the next frame
    q.execute = @(__original) function (_entity) {
        if (!this.m.autopilot_IsActing
            && ::Tactical.CameraDirector.autopilot_isRising()) return false;
        this.m.autopilot_IsActing = true;
        return __original(_entity);
    }
})
mod.hook("scripts/states/tactical_state", function (q) {
    q.isInputLocked = @(__original) function () {
        return __original() || ::Tactical.CameraDirector.autopilot_isRising();
    }
})
// The buttons don't ask if the input is locked
mod.hook("scripts/ui/screens/tactical/modules/turn_sequence_bar/turn_sequence_bar", function (q) {
    foreach (name in ["onNextTurnButtonPressed", "onWaitTurnButtonPressed",
            "onEndTurnAllButtonPressed", "onWaitTurnAllButtonPressed",
            "onShieldWallButtonPressed", "onIgnoreButtonPressed"])
        q[name] = @(__original) function () {
            if (!::Tactical.CameraDirector.autopilot_isRising()) __original();
        }
})

local function getBound(_actor, _index) {
    local result = _actor[_index];
    if (typeof result == "function") result = result.bindenv(_actor);
    return result;
}
::ActorRef <- class extends WeakTableRef {
    r_Suffix = "<not-set>";

    constructor(_obj) {
        if (typeof _obj == "instance" && _obj instanceof ::WeakTableRef) {
            _obj = _obj.get()
        }
        if (_obj != null && typeof _obj != "table") throw "Passed something unexpected here";
        if (_obj != null) {
            this.WeakTable = _obj.weakref();
            this.r_Suffix = " of " + _obj.getName();
        }
    }

    function _get(_index) {
        if (_index in this) return this[_index];
        else if (this.WeakTable == null) {
            if (_index in ::ActorFake) {
                ::logWarning("autopilot: null ActorRef, saving " + _index + this.r_Suffix);
                return getBound(::ActorFake, _index);
            }
            ::logWarning("autopilot: null ActorRef, crashing " + _index + this.r_Suffix);
            throw "null ActorRef, index = " + _index + this.r_Suffix;
        }
        else {
            if (_index == "getTile" && !this.WeakTable.isPlacedOnMap()) {
                ::logWarning("autopilot: bad ActorRef, saving " + _index + this.r_Suffix);
                return getBound(::ActorFake, _index);
            }
            return getBound(this.WeakTable, _index);
        }
    }
}
::ActorFake <- {
    function getID() {return "<no-id>"}
    function getTile() {return ::Tactical.getTileSquare(0, 0)}
    function isAlive() {return false}
    function isDying() {return true}
    function isPlacedOnMap() {return false}
    function isTurnDone() {return true}
    function getCurrentProperties() {return clone ::Const.CharacterProperties}
    function getAlliedFactions() {return []}
    function getMoraleState() {return ::Const.MoraleState.Fleeing}
    function getAIAgent() {
        return {
            function getEngagementsDeclared(_entity) {return 0}
        }
    }
}

// A dog let out by its owner's death amid the move to the next turn goes right after him in the
// page, so it has to be next in the queue too, or the battle hangs
mod.hook("scripts/ui/screens/tactical/modules/turn_sequence_bar/turn_sequence_bar",
        function (q) {
    q.insertEntity = @(__original) function (_entity) {
        local ret = __original(_entity), queue = this.m.CurrentEntities;
        // Dead of his turn's end he is still in the queue, and the first is dropped next
        if (this.m.IsLocked && queue.len() > 1 && queue[0] == _entity
                && !queue[1].isAlive()) {
            queue.remove(0);
            queue.insert(1, _entity);
        }
        return ret;
    }
    // Anyone added to the page's bar makes it report its first one anew, 0.4 s later. If he waits
    // meanwhile, that would unlock the bar early and the next one's turn end before it starts
    q.onEntityEnteredFirstSlotFully = @(__original) function (_entityId) {
        local first = this.m.CurrentEntities.len() == 0 ? null : this.m.CurrentEntities[0];
        local entry = this.findEntityByID(this.m.CurrentEntities, _entityId);
        if (entry != null && entry.entity != first && entry.entity.isWaitActionSpent()) return;
        return __original(_entityId);
    }
    q.initNextTurnBecauseOfWait = @(__original) function () {
        // One who waits leaves the first slot too, vanilla notes it only for the dead
        this.m.LastCurrentRemoveTime = ::Time.getRealTimeF();
        return __original();
    }
})
