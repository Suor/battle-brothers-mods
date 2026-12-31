local mod = ::Hooks.getMod("mod_autopilot_new");

// Add our behaviors
::MSU.AI.addBehavior("AP_UnbagNet", "AP.UnbagNet", 35, 100);
::MSU.AI.addBehavior("AP_UnbagShield", "AP.UnbagShield", 36, 400);
::MSU.AI.addBehavior("AP_UnleashDog", "AP.UnleashDog", 37, 200);
::MSU.AI.addBehavior("AP_Tame", "AP.Tame", 38, 400);
::MSU.AI.addBehavior("AP_SwapQuiver", "AP.SwapQuiver", 39, 400);
::MSU.AI.addBehavior("AP_SummonBeast", "AP.SummonBeast", 40, 400);
::MSU.AI.addBehavior("AP_HealAlly", "AP.HealAlly", 41, 250);
// Score is per unit of cure weight, so 1.0 (worth the whole action) lands on par with attacking
::MSU.AI.addBehavior("AP_CleanseAlly", "AP.CleanseAlly", 42, ::Const.AI.Behavior.Score.Attack);
::MSU.AI.addBehavior("AP_ThrowBomb", "AP.ThrowBomb",
    ::Const.AI.Behavior.Order.ThrowBomb, ::Const.AI.Behavior.Score.ThrowBomb);
::MSU.AI.addBehavior("AP_VoiceOfDavkul", "AP.VoiceOfDavkul",
    ::Const.AI.Behavior.Order.BoostStamina, ::Const.AI.Behavior.Score.Rally);
// Vanilla's Rally, which Hardened halves for its leaders to fight more
// Ordered after ai_keep_safe to overrule it
::MSU.AI.addBehavior("AP_PlaySong", "AP.PlaySong",
    ::Const.AI.Behavior.Order.KeepSafe + 1, 130);
// After those it overrules
::MSU.AI.addBehavior("AP_ThrowSpot", "AP.ThrowSpot",
    ::Const.AI.Behavior.Order.AP_PlaySong + 1, ::Const.AI.Behavior.Score.Attack);
::MSU.AI.addBehavior("AP_Taunt", "AP.Taunt",
    ::Const.AI.Behavior.Order.Shieldwall, ::Const.AI.Behavior.Score.Shieldwall);
::MSU.AI.addBehavior("AP_BestialVigor", "AP.BestialVigor",
    ::Const.AI.Behavior.Order.Recover, ::Const.AI.Behavior.Score.Recover);
::MSU.AI.addBehavior("AP_AttackAlternate", "AP.AttackAlternate",
    ::Const.AI.Behavior.Order.AttackDefault - 1, ::Const.AI.Behavior.Score.Attack * 2);
::MSU.AI.addBehavior("AP_StepNHit", "AP.StepNHit",
    ::Const.AI.Behavior.Order.AttackDefault - 1, ::Const.AI.Behavior.Score.Attack);
// Moves that compete with engage_melee's walk
::MSU.AI.addBehavior("AP_Leap", "AP.Leap",
    ::Const.AI.Behavior.Order.EngageMelee - 1, ::Const.AI.Behavior.Score.Engage);
// Scored as engage_melee is, ordered before it to leave agent intentions to the walk
::MSU.AI.addBehavior("AP_MoveEngage", "AP.MoveEngage",
    ::Const.AI.Behavior.Order.EngageMelee - 1, ::Const.AI.Behavior.Score.Engage);
::MSU.AI.addBehavior("AP_FormUp", "AP.FormUp",
    ::Const.AI.Behavior.Order.EngageMelee - 1, 1000);
// Order and score of ai_pickup_weapon
::MSU.AI.addBehavior("AP_SeekWeapon", "AP.SeekWeapon", 35, 1000);

// When a 2-tile bro evaluates ai_engage_melee, make longer-reach non-ranged allies of the
// same faction report ideal range 2. The PreferCarefulEngage orbit-around-ally branch
// (ai_engage_melee.nut:207) then skips them via its `a.getIdealRange() == 2` clause — without
// this, a 2-tile bro orbits a whip wielder and ends up at a spot where nothing is in reach.
// A fleeing ally too, or one of ours not going to melee (a minstrel, a careful bro): he holds no line to stand behind.
local mimicReach2Faction = -1;
local function noMelee(_actor) {
    if (!("_autopilot" in _actor.m)) return false;
    local ID = ::Const.AI.Behavior.ID.EngageMelee, agent = _actor.getAIAgent();
    return agent.getBehavior(ID) == null || agent.m.Properties.BehaviorMult[ID] == 0;
}

mod.hook("scripts/entity/tactical/actor", function (q) {
    q.getIdealRange = @(__original) function () {
        local r = __original();
        if (mimicReach2Faction == this.getFaction() && (r > 2 && !this.hasRangedWeapon()
                || r == 1 && (this.getMoraleState() == ::Const.MoraleState.Fleeing || noMelee(this)))) return 2;
        return r;
    }
});

// Prefer doing something else than wandering around/waiting
mod.hook("scripts/ai/tactical/behaviors/ai_engage_melee", function (q) {
    // Reforged Juggernaut's charge, same shape as vanilla actives.charge
    q.m.PossibleSkills.push("actives.rf_swordmaster_charge");

    q.evaluate = @(__original) function (_entity) {
        if (!("_autopilot" in _entity.m)) return __original(_entity);

        local prev = mimicReach2Faction;
        if (_entity.getIdealRange() == 2) mimicReach2Faction = _entity.getFaction();
        local done;
        try { done = __original(_entity); }
        catch (e) { mimicReach2Faction = prev; throw e; }
        mimicReach2Faction = prev;

        if (done && this.m.IsWaitingBeforeMove && _entity.getIdealRange() == 2) this.m.Score /= 5;
        // Descendants share this evaluate
        if (done && this.getID() == ::Const.AI.Behavior.ID.EngageMelee) {
            local move = this.getAgent().getBehavior(::Const.AI.Behavior.ID.AP_MoveEngage);
            if (move != null && move.getScore() > 0 && move.m.MoveSkill != null
                && "BeatsWalk" in move.Moves[move.m.MoveSkill.getID()]) this.m.Score = 0;
        }
        return done;
    }
});

// A minstrel plays his lute for the party buff: a melee weapon only while a foe holds him in his zone of control
mod.hook("scripts/ai/tactical/behaviors/ai_switchto_melee", function (q) {
    // Vanilla takes the best scored one
    q.getWeaponScore = @(__original) function (_weapon) {
        local actor = getAgent().getActor();
        if (_weapon != null && _weapon.isInBag() && "_autopilot" in actor.m
            && !::Autopilot.canEquip(actor, _weapon)) return -1.0;
        return __original(_weapon);
    }
    q.onEvaluate = @(__original) function (_entity) {
        local score = __original(_entity);
        if (!("_autopilot" in _entity.m)) return score;
        // The only one in the bag is taken whatever its score
        if (m.WeaponToEquip != null && !::Autopilot.canEquip(_entity, m.WeaponToEquip)) {
            m.WeaponToEquip = null;
            score = ::Const.AI.Behavior.Score.Zero;
        }
        local items = _entity.getItems();
        local held = _entity.getTile().hasZoneOfControlOtherThan(_entity.getAlliedFactions());
        if (::Autopilot.isInstrument(items.getItemAtSlot(::Const.ItemSlot.Mainhand))) return held ? score : ::Const.AI.Behavior.Score.Zero;
        // A thrower behind the line waits for the foes to come in range
        local mode = _entity.m._autopilot, main = items.getItemAtSlot(::Const.ItemSlot.Mainhand);
        if (!held && mode.throwing && mode.behindLine && main != null
            && main.isItemType(::Const.Items.ItemType.Ammo) && main.getAmmo() > 0)
            return ::Const.AI.Behavior.Score.Zero;
        if (held || _entity.getMoraleState() == ::Const.MoraleState.Fleeing || _entity.getCurrentProperties().IsStunned
            || _entity.getActionPoints() < ::Const.Tactical.Settings.SwitchItemAPCost) return score;
        // Vanilla keeps a bow with an empty quiver till a foe is adjacent
        if (score == 0 && ::std.Table.get(_entity.m._autopilot, "lastStand")
            && _entity.isArmedWithRangedWeapon()) {
            local main = items.getItemAtSlot(::Const.ItemSlot.Mainhand), best = null, bestScore = 0;
            foreach (item in items.getAllItemsAtSlot(::Const.ItemSlot.Bag)) {
                if (!item.isItemType(::Const.Items.ItemType.MeleeWeapon)
                    || !items.isActionAffordable([main, item])) continue;
                local worth = getWeaponScore(item);
                if (worth > bestScore) { best = item; bestScore = worth; }
            }
            if (best != null) {
                m.WeaponToEquip = best;
                return ::Const.AI.Behavior.Score.SwitchToMelee
                    * getProperties().BehaviorMult[m.ID];
            }
        }
        foreach (item in items.getAllItemsAtSlot(::Const.ItemSlot.Bag))
            if (::Autopilot.isInstrument(item) && "_apPutAway" in item.m) {
                this.m.WeaponToEquip = item;
                return ::Const.AI.Behavior.Score.SwitchToMelee * this.getProperties().BehaviorMult[this.m.ID];
            }
        return score;
    }
    q.onExecute = @(__original) function (_entity) {
        local main = _entity.getItems().getItemAtSlot(::Const.ItemSlot.Mainhand), next = this.m.WeaponToEquip;
        if (::Autopilot.isInstrument(main) && next != null && !::Autopilot.isInstrument(next)) main.m._apPutAway <- true;
        if (::Autopilot.isInstrument(next) && "_apPutAway" in next.m) delete next.m._apPutAway;
        return __original(_entity);
    }
});

mod.hook("scripts/ai/tactical/behaviors/ai_attack_default", function (q) {
    q.m.PossibleSkills.extend([
        // Vanilla Legendary 1.5.1
        "actives.censer_strike"
        // CleverFool's mod
        "actives.gae_buidhe_thrust"
        "actives.gae_dearg_thrust"
        // Fantasy Brothers
        "actives.xxitem_leftsaa_skill" // Dual Attack
        "actives.sb_devablow_skill"
        // Pandora's Hobby
        "actives.ph_scalpel_stab"    // Bistoury, anatomist's starting weapon
        "actives.ph_vivisect"        // ditto
        "actives.ph_whack"           // Golden Whacker
        "actives.ph_magic_bonk"      // Hexe Wand
        "actives.ph_bro_slap"        // Artificer helm/armor
        "actives.DS_split" // Guts' Dragonslayer: a line strike, also the sword's only one for a single foe
        // Looks like these are already added
        // "actives.xx_a" // Cut with Ring blade
        // "actives.xx_b" // Throw Ring blade
    ]);
    // Reforged has a specialized behavior for lunge
    if (!::Hooks.hasMod("mod_reforged")) q.m.PossibleSkills.push("actives.lunge");

    // Rifle shoot moved to ai_attack_bow
    local pos = q.m.PossibleSkills.find("actives.xxitem_rifleaa_skill");
    if (pos != null) q.m.PossibleSkills.remove(pos)
})
mod.hook("scripts/ai/tactical/behaviors/ai_attack_bow", function (q) {
    q.m.PossibleSkills.extend([
        // Fantasy Brothers
        "actives.xxitem_rifleaa_skill"
        // Reforged, bow mastery
        "actives.rf_arrow_to_the_knee"
        // Time-Crossing Commando
        "actives.sniper_rifle_shot"
        "actives.sniper_rifle_headshot"
    ]);
    q.onExecute = @(__original) function (_entity) {
        if (!m.IsFirstExecuted && m.TargetTile != null
            && ::Autopilot.canTakeAim(_entity, m.SelectedSkill)
            && ::Const.Tactical.Common.getBlockedTiles(
                _entity.getTile(), m.TargetTile, _entity.getFaction()).len() > 0)
            _entity.getSkills().getSkillByID("actives.rf_take_aim").use(_entity.getTile());
        return __original(_entity);
    }
})
mod.hook("scripts/ai/tactical/behaviors/ai_reload", function (q) {
    q.m.PossibleSkills.push("actives.sniper_rifle_reload"); // Time-Crossing Commando
    // A magazine is reloadable once not full; topping it up is left to the end of turn auto reload
    q.onEvaluate = @(__original) function (_entity) {
        local score = __original(_entity);
        local s = m.Skill;
        if (s != null && s.getID() == "actives.sniper_rifle_reload" && s.getItem().getAmmo() > 0) return 0;
        return score;
    }
})
mod.hook("scripts/ai/tactical/behaviors/ai_attack_handgonne", function (q) {
    q.m.PossibleSkills.extend([
        // Fantasy Brothers
        "actives.sb_fireball_skill"
    ])
})

mod.hook("scripts/ai/tactical/behaviors/ai_engage_ranged", function (q) {
    q.m.PossibleSkills.extend([
        // Fantasy Brothers
        "actives.xxitem_rifleaa_skill"
        "actives.xxitem_deadbookaa_skill"
        // Time-Crossing Commando
        "actives.sniper_rifle_shot"
        "actives.sniper_rifle_headshot"
    ]);
})

mod.hook("scripts/ai/tactical/behaviors/ai_attack_split", function (q) {
    q.m.PossibleSkills.extend([
        "actives.excalibur_split" // CleverFool's mod
        "actives.DS_split"        // Guts' Dragonslayer, Guillotine Strike
    ]);
});
mod.hook("scripts/ai/tactical/behaviors/ai_attack_swing", function (q) {
    q.m.PossibleSkills.extend([
        "actives.censer_castigate" // Vanilla Legendary 1.5.1
        "actives.DS_shatter"       // Guts' Dragonslayer, Decimate
    ]);
});
mod.hook("scripts/ai/tactical/behaviors/ai_attack_thresh", function (q) {
    q.m.PossibleSkills.extend([
        "actives.DS_round_swing" // Guts' Dragonslayer, Steel Crescent
        "actives.ph_spin_to_win" // Pandora's Hobby, Golden Whacker
    ]);
});
mod.hook("scripts/ai/tactical/behaviors/ai_attack_splitshield", function (q) {
    q.m.PossibleSkills.extend([
        "actives.DS_split_shield" // Guts' Dragonslayer, Demolish Shield
    ]);
});
mod.hook("scripts/ai/tactical/behaviors/ai_defend_rotation", function (q) {
    q.m.PossibleSkills.extend([
        "actives.spin" // Heroic Scenario Pack
        "actives.rf_dynamic_duo_shuffle" // Reforged
    ]);
});
mod.hook("scripts/ai/tactical/behaviors/ai_boost_morale", function (q) {
    q.m.PossibleSkills.extend([
        "actives.rf_encourage" // Reforged, Supporter perk
    ]);
});
mod.hook("scripts/ai/tactical/behaviors/ai_always_use", function (q) {
    q.m.PossibleSkills.extend([
        "actives.coat_with_poison"
        "actives.coat_with_spider_poison"
        "actives.ph_coat_with_spider_poison" // Pandora's Hobby, Poison Pot
    ]);
});
mod.hook("scripts/ai/tactical/behaviors/ai_boost_stamina", function (q) {
    q.m.PossibleSkills.extend([
        "actives.nem_barbarian_drum" // North Expansion Mod
    ]);
});
mod.hook("scripts/ai/tactical/behaviors/ai_root", function (q) {
    q.m.PossibleSkills.extend([
        "actives.druid_entangle" // Druid
        "actives.legend_root"    // Legends
    ]);
});

// Boost rally when step_n_hit also wants to fire, so the weighted-random pick favors rally
// (bannermen / backrow polearm bros otherwise lose rally to step_n_hit too often).
// TODO: make it smarter somehow and maybe more universal?
mod.hook("scripts/ai/tactical/agent", function (q) {
    q.sortBehaviors = @(__original) function () {
        local snh = null, rally = null;
        foreach (b in this.m.Behaviors) {
            if (b.getID() == ::Const.AI.Behavior.ID.AP_StepNHit) snh = b;
            else if (b.getID() == ::Const.AI.Behavior.ID.Rally) rally = b;
        }
        if (snh != null && rally != null && snh.getScore() > 0 && rally.getScore() > 0) {
            rally.m.Score = rally.m.Score * 2.0;
        }
        __original();
    }
});

// Adjust fatigue score mult
mod.hook("scripts/ai/tactical/behavior", function (q) {
    // Lower these behaviors scores more significantly with fatigue cost/left considerations
    local altWeights = {
        ai_adrenaline = 0.5
        ai_attack_splitshield = 0.7
        ai_defend_knock_back = 0.8
        ai_defend_rotation = 0.7
        ai_defend_shieldwall = 0.8
        ai_disengage = 0.3
        ai_rally = 0
        ai_line_breaker = 0.5
        autopilot_tame = 0.5
    }
    q.getFatigueScoreMult = @(__original) function (_skill) {
        local entity = this.getAgent().getActor();
        if (!("_autopilot" in entity.m)) return __original(_skill);

        local mult = __original(_skill);
        if (this.ClassName == "ai_disengage"
                && "_autopilot" in entity.m && entity.m._autopilot.ranged) return mult;
        if (!(this.ClassName in altWeights) || altWeights[this.ClassName] == 0) return mult;

        // Calculate alternative mult for some skills
        local apPct = _skill.getActionPointCost() / (entity.getActionPointsMax() * 1.0);
        local fatigue = this.Math.max(0, _skill.getFatigueCost() - entity.getCurrentProperties().FatigueRecoveryRate * entity.getCurrentProperties().FatigueRecoveryRateMult * apPct);
        local currentFatigue = entity.getFatigue();
        local maxFatigue = entity.getFatigueMax();

        // A negative weight will make idle used over this, i.e. save stamina
        // TODO: take into account absolute amount of fatigue left? opponents left?
        local alt = (1.0 * (maxFatigue - currentFatigue - fatigue) / maxFatigue - 0.5);
        local w = altWeights[this.ClassName];
        local mixed = w * alt + (1 - w) * mult;
        // logInfo("ap: FATIGUE Mult = " + mult + " alt = " + alt + " mixed = " + mixed);
        return mixed;
    }
})

// Legends' backup throws leave a bro without that weapon for the rest of the battle
if (::Hooks.hasMod("mod_legends")) {
    local function hookBackupThrow(_script, _flag) {
        mod.hook("scripts/skills/actives/" + _script, function (q) {
            q.isUsable = @(__original) function () {
                // Legends 20 dropped the flags, its backup throws inherit these skills
                local backup = _flag == null || ::std.Util.isIn(_flag, m) && m[_flag];
                if (backup && !::Autopilot.conf("throwBackup")
                        && ::Autopilot.isUnderAIControl(getContainer().getActor())) return false;
                return __original();
            }
        });
    }
    hookBackupThrow("throw_axe", "IsBackupAxe");
    hookBackupThrow("throw_javelin", "IsBackupSpear");
    hookBackupThrow("legend_throw_knife_skill", null);
    // Legends 20+
    hookBackupThrow("legend_throw_backup_axe_skill", null);
    hookBackupThrow("legend_throw_backup_spear_skill", null);

    // Legends 20+: for a player-controlled bro, Full Draw ends his turn and switches entities right inside onUse,
    // which re-enters his AI's attack in progress; a bro on AI takes Legends' AI branch instead
    mod.hook("scripts/skills/actives/legend_full_draw_skill", function (q) {
        q.onUse = @(__original) function (_user, _targetTile) {
            if (!::Autopilot.isUnderAIControl(_user)) return __original(_user, _targetTile);
            m.Prepared = true;
            m.TargetTile = _targetTile;
            _targetTile.spawnDetail("mortar_target_02", ::Const.Tactical.DetailFlag.SpecialOverlay, false, true);
            ::Tactical.EventLog.logEx(::Const.UI.getColorizedEntityName(_user) + " draws the bow to it's maximum and prepares a shot");
            _user.setActionPoints(0);
            return true;
        }
    });
}
