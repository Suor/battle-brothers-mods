local mod = ::Hooks.getMod("mod_autopilot_new");

// Low on HP whatever his armor, as blows go partly through it; or on HP and armor, each part weighted by its hit chance
local function wounded(_bro) {
    local B = ::Const.BodyPart, low = ::Autopilot.CarefulBelow;
    local hp = _bro.getHitpoints(), hpMax = _bro.getHitpointsMax();
    if (hp < low * hpMax) return true;
    local head = ::Const.CharacterProperties.HitChance[B.Head] / 100.0, body = 1 - head;
    local now = hp + head * _bro.getArmor(B.Head) + body * _bro.getArmor(B.Body);
    local max = hpMax + head * _bro.getArmorMax(B.Head) + body * _bro.getArmorMax(B.Body);
    return now < low * max;
}
local function isShooter(_bro) {
    return "_autopilot" in _bro.m && _bro.m._autopilot.ranged && !_bro.m._autopilot.throwing;
}
// Badly wounded bros don't approach enemies while some other bro is fit to hold the line in melee.
// Stops at the first fit one, so it's all the bros only when all are wounded.
local function holdsLine(_bro) {
    if (isShooter(_bro)) return false;  // even with a sword drawn
    local main = _bro.getItems().getItemAtSlot(::Const.ItemSlot.Mainhand);
    return _bro.isArmedWithMeleeWeapon() && _bro.getIdealRange() == 1
        && !::Autopilot.isInstrument(main);
}
local function engaged(_bro) {
    return _bro.getTile().hasZoneOfControlOtherThan(_bro.getAlliedFactions());
}
// A foe holding its ground never comes, waiting for him is a stalemate
local function foeDefends() {
    foreach (e in ::Tactical.Entities.getAllHostilesAsArray()) {
        local strategy = ::Tactical.Entities.getStrategy(e.getFaction());
        if (strategy != null && strategy.isDefending()) return true;
    }
    return false;
}
// None of the foes got closer to us by himself over the last round: rooted, say, or shooting
local function foesStay() {
    local state = ::Tactical.State.m, seen = state.autopilot_FoesSeen, round = ::Time.getRound();
    if (seen != null && seen.round == round) return seen.stay;
    local bros = ::Tactical.Entities.getInstancesOfFaction(::Const.Faction.Player)
        .filter(@(_, b) b.isPlacedOnMap());
    local function reach(_tile) {
        return bros.map(@(b) b.getTile().getDistanceTo(_tile)).reduce(@(a, b) ::Math.min(a, b));
    }
    local tiles = {}, stay = seen != null && seen.round == round - 1;
    foreach (e in ::Tactical.Entities.getAllHostilesAsArray()) {
        if (!e.isPlacedOnMap()) continue;
        local id = e.getID(), tile = tiles[id] <- e.getTile();
        if (stay && id in seen.tiles && reach(tile) < reach(seen.tiles[id])) stay = false;
    }
    state.autopilot_FoesSeen = {round = round, tiles = tiles, stay = stay};
    return stay;
}
::Autopilot.isEngaged <- engaged;
::Autopilot.foesCome <- @() !foeDefends() && !foesStay();
// Who a contract has us guard: an envoy, an elder's son. Guests who came to fight are armed.
local function isWard(_bro) {
    if (!_bro.isGuest()) return false;
    local items = _bro.getItems(), Slot = ::Const.ItemSlot;
    local own = clone items.getAllItemsAtSlot(Slot.Bag);
    own.push(items.getItemAtSlot(Slot.Mainhand));
    foreach (item in own)
        if (item != null && item != -1 && item.isItemType(::Const.Items.ItemType.Weapon))
            return false;
    return true;
}
local function lineHeld(_bro, _allies) {
    foreach (a in _allies)
        if (a.getID() != _bro.getID() && ::std.Util.isKindOf(a, "player")
            && holdsLine(a) && !wounded(a)) return true;
    return false;
}
// No line to stand behind, and the foes won't come or already have: everyone fights
local function nobodySafe(_bro, _allies) {
    if (lineHeld(_bro, _allies)) return false;
    if (engaged(_bro)) return true;
    foreach (a in _allies)
        if (::std.Util.isKindOf(a, "player") && engaged(a)) return true;
    return foeDefends() || foesStay();
}
local function isCareful(_bro, _allies) {
    return ::Autopilot.conf("playSafe") && wounded(_bro) && !nobodySafe(_bro, _allies);
}

mod.hook("scripts/entity/tactical/player", function (q) {
    // ai_gruesome_feast asks for it, a recruited nachzehrer keeps it in his background
    q.getSize <- function () {
        local background = getBackground();
        return ::std.Util.isIn("getSize", background) ? background.getSize() : 1;
    }

    q.enableAIControl <- function() {
        m._oldAgent <- getAIAgent();
        local mode = m._autopilot <- {ranged = false, throwing = false};
        mode.ranged <- isArmedWithRangedWeapon();
        if (isWard(this)) mode.ward <- true;
        local own = ::Autopilot.WeightsOf(this);
        if (own != null) mode.weights <- own;

        // Check if throwing
        local weapon = m.Items.getItemAtSlot(::Const.ItemSlot.Mainhand);
        mode.throwing <- mode.ranged && weapon.isItemType(Const.Items.ItemType.Ammo);

        // if armed with a throwing weapon, use the melee AI instead of the ranged AI.
        mode.agent <- mode.ranged && !mode.throwing ? "military_ranged" : "military_melee";
        local agent = new("scripts/ai/tactical/agents/" + mode.agent + "_agent");

        // agent.compileKnownAllies optimizes itself to no-op for the player faction, but we need it to work
        agent.compileKnownAllies = function () {
            local instances = this.Tactical.Entities.getAllInstances();
            this.m.KnownAllies = [];
            foreach( i, faction in instances )
            {
                if (faction.len() == 0 || this.m.Actor.getFaction() != i && !this.m.Actor.isAlliedWith(i))
                {
                    continue;
                }

                foreach( entity in faction )
                {
                    if (entity.isAlive() && !entity.isDying() && entity.isPlacedOnMap())
                    {
                        this.m.KnownAllies.push(entity);
                    }
                }
            }
        }
        // Do not let onUpdate overwrite our weights permanently
        local onUpdate = agent.onUpdate;
        agent.onUpdate = function () {
            if (!("autopilot_mults" in this)) {
                this.autopilot_mults <- clone m.Properties.BehaviorMult;
                this.autopilot_hit <- m.Properties.TargetPriorityHitchanceMult;
            }
            m.Properties.BehaviorMult = array(m.Properties.BehaviorMult.len(), 1.0);
            onUpdate();
            for (local i = 0; i < this.autopilot_mults.len(); i++) {
                m.Properties.BehaviorMult[i] *= this.autopilot_mults[i];
            }
            // A minstrel is kept for his lute's party buff, not for charging in, with it or the weapon he drew instead
            local items = m.Actor.getItems(), main = items.getItemAtSlot(::Const.ItemSlot.Mainhand);
            local minstrel = ::Autopilot.isInstrument(main);
            foreach (item in items.getAllItemsAtSlot(::Const.ItemSlot.Bag))
                if (::Autopilot.isInstrument(item) && "_apPutAway" in item.m) minstrel = true;
            if (minstrel) m.Properties.BehaviorMult[::Const.AI.Behavior.ID.EngageMelee] = 0.0;

            local mode = m.Actor.m._autopilot, ID = ::Const.AI.Behavior.ID;
            if (::Autopilot.placeOf(m.Actor) != null)
                m.Properties.BehaviorMult[ID.EngageRanged] = 0.0;
            // A lute breaks on the first foe, draw what's in the bag
            if (::Autopilot.isInstrument(main) && ::std.Array.any(
                    items.getAllItemsAtSlot(::Const.ItemSlot.Bag),
                    @(it) it.isItemType(::Const.Items.ItemType.MeleeWeapon)
                        && !::Autopilot.isInstrument(it)))
                foreach (id in [ID.AttackDefault, ID.KnockOut])
                    m.Properties.BehaviorMult[id] = 0.0;
            if (mode.throwing) mode.behindLine <- lineHeld(m.Actor, m.KnownAllies);
            mode.careful <- isCareful(m.Actor, m.KnownAllies);
            if (mode.careful) {
                foreach (id in [ID.EngageMelee, ID.AP_StepNHit, ID.AP_Leap])
                    m.Properties.BehaviorMult[id] = 0.0;
            }
            // Nothing to shoot, and no one is left to keep him from the foes
            mode.lastStand <- isShooter(m.Actor) && !minstrel && !::Autopilot.canShoot(m.Actor)
                && nobodySafe(m.Actor, m.KnownAllies);
            if (mode.lastStand && !mode.careful) m.Properties.BehaviorMult[ID.EngageMelee] = 1.0;
            // Out of the foes' reach behind the line; with no line to stand behind he'd only run
            if (!("ward" in mode)
                && (!(minstrel || mode.careful) || m.Actor.isArmedWithRangedWeapon()
                    || !lineHeld(m.Actor, m.KnownAllies)))
                m.Properties.BehaviorMult[ID.KeepSafe] = 0.0;

            local trust = ::Autopilot.weight(m.Actor, "hit");
            m.Properties.TargetPriorityHitchanceMult = this.autopilot_hit * trust;
            foreach (name, w in ::Autopilot.weightsFor(m.Actor))
                if (name in ID) m.Properties.BehaviorMult[ID[name]] *= w;
        }

        // Make backrow more active
        if (!mode.ranged && this.getIdealRange() == 2) {
            agent.m.Properties.BehaviorMult[Const.AI.Behavior.ID.Disengage] = 2.0;
            agent.m.Properties.EngageFlankingMult = 5.0;  // Like wolfrider :)
        }
        if (mode.throwing) {
            // Prefer attacking over engaging, i.e. wandering around
            agent.m.Properties.BehaviorMult[Const.AI.Behavior.ID.EngageMelee] = 0.5;
            // TODO: separate throwing only from hybrids
            // agent.m.Properties.BehaviorMult[Const.AI.Behavior.ID.SwitchToMelee] = 0.5;
            // agent.m.Properties.BehaviorMult[Const.AI.Behavior.ID.Disengage] = 2.0;
            // This guys are supposed to hit and injure
            agent.removeBehavior(Const.AI.Behavior.ID.Protect);
            agent.addBehavior(::new("scripts/ai/autopilot_throw_spot"));
        }
        if (mode.ranged) {
            agent.m.Properties.BehaviorMult[Const.AI.Behavior.ID.Disengage] = 5.0;
        }

        // Our behaviors
        agent.addBehavior(::new("scripts/ai/autopilot_attack_alternate"));
        agent.addBehavior(::new("scripts/ai/autopilot_step_n_hit"));
        agent.addBehavior(::new("scripts/ai/autopilot_unbag_shield"));
        agent.addBehavior(::new("scripts/ai/autopilot_swap_quiver"));
        agent.addBehavior(::new("scripts/ai/autopilot_cleanse_ally"));
        agent.addBehavior(::new("scripts/ai/autopilot_heal_ally"));
        agent.addBehavior(::new("scripts/ai/autopilot_bestial_vigor"));
        agent.addBehavior(::new("scripts/ai/autopilot_taunt"));
        agent.addBehavior(::new("scripts/ai/autopilot_play_song"));
        local dogsMode = ::Autopilot.conf("dogsMode");
        if (dogsMode != "never") {
            local dogs = ::new("scripts/ai/autopilot_unleash_dog");
            dogs.m.Mode = dogsMode;
            agent.addBehavior(dogs);
        }
        if (::Autopilot.conf("bombs")) agent.addBehavior(::new("scripts/ai/autopilot_throw_bomb"));
        if (::Autopilot.conf("nets")) {
            agent.addBehavior(::new("scripts/ai/autopilot_unbag_net"));
            agent.addBehavior(::new("scripts/ai/tactical/behaviors/ai_attack_throw_net"));
        }
        agent.addBehavior(::new("scripts/ai/autopilot_move_engage"));
        agent.addBehavior(::new("scripts/ai/autopilot_form_up"));
        if (::Hooks.hasMod("mod_legends")) agent.addBehavior(::new("scripts/ai/autopilot_leap"));
        // Legends 20 backup throws are skills of their own that no AI behavior lists; ours only, not enemies'
        local attack = agent.getBehavior(::Const.AI.Behavior.ID.AttackDefault);
        if (attack != null && ::Hooks.hasMod("mod_legends")) {
            local skills = clone attack.m.PossibleSkills;
            skills.extend(["actives.legend_throw_backup_axe", "actives.legend_throw_backup_spear"]);
            attack.m.PossibleSkills = skills;
        }

        // The melee agent draws a ranged weapon from the bag (ai_switchto_ranged) but can't use it
        if (mode.agent == "military_melee") {
            agent.addBehavior(::new("scripts/ai/tactical/behaviors/ai_attack_bow"));
            agent.addBehavior(::new("scripts/ai/tactical/behaviors/ai_reload"));
        }
        // Military agents don't have this
        agent.addBehavior(::new("scripts/ai/tactical/behaviors/ai_disengage"));
        agent.addBehavior(::new("scripts/ai/tactical/behaviors/ai_keep_safe"));
        agent.addBehavior(::new("scripts/ai/tactical/behaviors/ai_adrenaline"));
        agent.addBehavior(::new("scripts/ai/tactical/behaviors/ai_pickup_weapon"));
        agent.addBehavior(::new("scripts/ai/autopilot_seek_weapon"));
        agent.addBehavior(::new("scripts/ai/tactical/behaviors/ai_line_breaker"));
        agent.addBehavior(::new("scripts/ai/tactical/behaviors/ai_rally"));
        // Reforged's Encourage (Supporter perk), a goblin overseer behavior in vanilla
        agent.addBehavior(::new("scripts/ai/tactical/behaviors/ai_boost_morale"));
        // Poisons; vanilla skills here are all entity-granted to enemies
        if (::Autopilot.conf("poisons")) agent.addBehavior(::new("scripts/ai/tactical/behaviors/ai_always_use"));
        // Bandit-only behavior; Reforged hangs Throw Pocket Sand and shield bash off it
        agent.addBehavior(::new("scripts/ai/tactical/behaviors/ai_distract"));

        // military doesn't have it, but bandit does
        agent.addBehavior(::new("scripts/ai/tactical/behaviors/ai_attack_deathblow"));

        // If we somehow get drum, say with North Expansion mod
        agent.addBehavior(::new("scripts/ai/tactical/behaviors/ai_boost_stamina"));

        // Only works because we overwrite break_free.onEvaluate()
        agent.m.Properties.BehaviorMult[Const.AI.Behavior.ID.BreakFree] = 2.5;

        // Should not be needed as long as we set IsControlledByPlayer to true
        agent.removeBehavior(Const.AI.Behavior.ID.Retreat); // retreat is always chosen for players if available, so remove it

        // Reduce friendly fire. Vanilla range is [0, 1] (lower = less willing to hit allies);
        // we extend to [-1, 1] for an even stronger avoidance. Mostly this works as is.
        agent.m.Properties.TargetPriorityHittingAlliesMult = -0.8;

        // AC (Accessory Companions)
        if (getSkills().hasSkill("actives.companions_tame")) {
            agent.addBehavior(::new("scripts/ai/autopilot_tame"));
        }

        // Cultist prophet
        if (getSkills().hasSkill("actives.voice_of_davkul")) {
            agent.addBehavior(::new("scripts/ai/autopilot_voice_of_davkul"));
        }

        // Necromancers
        local necroSkills = [
            "actives.raise_undead"
            "actives.possess_undead"
            "actives.raise_companion" // AC
        ]
        local skills = getSkills()
        if (::std.Array.any(necroSkills, @(s) skills.hasSkill(s))) {
            agent.addBehavior(::new("scripts/ai/tactical/behaviors/ai_raise_undead"));
            agent.addBehavior(::new("scripts/ai/tactical/behaviors/ai_possess_undead"));
            // This adds keep safe distance behavior
            agent.addBehavior(::new("scripts/ai/tactical/behaviors/ai_engage_ranged"));

            agent.removeBehavior(::Const.AI.Behavior.ID.Protect);

            agent.m.Properties.BehaviorMult[::Const.AI.Behavior.ID.EngageMelee] = 0.5;
            agent.m.Properties.BehaviorMult[::Const.AI.Behavior.ID.EngageRanged] = 0.5;
        }

        // Druid: summon beasts and root foes; regrowth rides along in autopilot_heal_ally
        if (::Hooks.hasMod("mod_druid") || getSkills().hasSkill("actives.spawn_spider"))
            agent.addBehavior(::new("scripts/ai/autopilot_summon_beast"));
        // Druid's and Legends' roots
        if (::Hooks.hasMod("mod_druid") || ::Hooks.hasMod("mod_legends"))
            agent.addBehavior(::new("scripts/ai/tactical/behaviors/ai_root"));

        // Fantasy Brothers: prefer shooting to walking
        if (getSkills().hasSkill("actives.xxitem_rifleaa_skill")) {
            agent.m.Properties.BehaviorMult[Const.AI.Behavior.ID.EngageRanged] = 0.1;
        }

        // Load behaviors for any skills, which declare those. Mostly Reforged stuff.
        foreach (skill in getSkills().getSkillsByFunction(@(s) s.m.AIBehaviorID)) {
            // Reforged tags throw_net with AIBehaviorID, which would sneak it past the "nets" toggle
            if (!::Autopilot.conf("nets") && skill.m.AIBehaviorID == ::Const.AI.Behavior.ID.ThrowNet) continue;
            agent.addBehavior(::new(::MSU.AI.getBehaviorScriptFromID(skill.m.AIBehaviorID)));
        }

        ::Autopilot.addSkillBehaviors(agent, getSkills());

        // A beast's only attack, good for a lone foe too
        local ID = ::Const.AI.Behavior.ID;
        foreach (skill, id in {["actives.uproot"] = ID.Split, ["actives.sweep"] = ID.Swing}) {
            local behavior = agent.getBehavior(id);
            if (behavior != null && getSkills().hasSkill(skill)) behavior.m.MinTargets = 1;
        }

        // Do not pick up weapons by unarmed bros nor by those whose hand is blocked, say a beast's
        // Legends before 2025-01-18 names it mastery_fist
        if (getSkills().hasSkill("perk.legend_mastery_unarmed") || getSkills().hasSkill("perk.legend_mastery_fist")
                || getItems().hasBlockedSlot(::Const.ItemSlot.Mainhand)) {
            agent.removeBehavior(Const.AI.Behavior.ID.PickupWeapon);
            agent.removeBehavior(Const.AI.Behavior.ID.AP_SeekWeapon);
        }

        if ("ward" in mode) {
            local keep = [ID.KeepSafe, ID.Disengage, ID.BreakFree, ID.Flee, ID.AttackDefault,
                          ID.Idle];
            foreach (b in clone agent.m.Behaviors)
                if (keep.find(b.getID()) == null) agent.removeBehavior(b.getID());
        }

        agent.finalizeBehaviors();
        agent.setActor(this);
        setAIAgent(agent);
    }

    // BUG? this being here and not in actor may break if non-player is added to player faction
    // Q: Move this and .enableAIControl() to actor? Maybe factor out AI "setup" code
    q.cancelAIControl <- function() {
        if (!::Autopilot.isUnderAIControl(this)) return;

        local agent = getAIAgent();
        if(agent.ClassName != "player_agent")
        {
            if(agent.getID() != Const.AI.Agent.ID.CharmedPlayer) setAIAgent(m._oldAgent);
            local skill = getSkills().getSkillByID("effects.charmed");
            if(skill != null) skill.m.OriginalAgent = m._oldAgent;
        }
        // Return control
        // this.m.IsControlledByPlayer = true;
        delete m._oldAgent;
        delete m._autopilot;
    }

    q.onDeath = @(__original) function (killer, skill, tile, fatalityType) {
        // if a bro dies while under AI control it may hang around as a "ghost"
        this.cancelAIControl();
        __original(killer, skill, tile, fatalityType);
    }

    q.onCombatFinished = @(__original) function () {
        clearAutoSkills();
        cancelAIControl();
        if("_isIgnored" in m) delete m._isIgnored;
        __original();

        foreach (skill in getSkills().m.Skills) {
            if (skill.m.IsRemovedAfterBattle) {
                ::logInfo("autopilot: Skill " + skill.getID() + " should be removed, garbage = "
                    + skill.isGarbage());
            }
        }

        // getSkills().removeByID("effects.hex_slave");
        // getSkills().removeByID("effects.charmed");
        // local charmed = this.getSkills().getSkillByID("effects.charmed");
        // if (charmed) {
            // actor.setFaction(this.m.OriginalFaction);
            // actor.getFlags().set("Charmed", false);
        // }
    }

    q.querySwitchableItems <- function() {
        local items = [], inv = getItems();

        for (local itemType = Const.Items.ItemType, i = 0; i < inv.getUnlockedBagSlots(); i++)
        {
            local item = inv.getItemAtBagSlot(i);
            if(item == null) continue;
            local slot = item.getSlotType();
            if(slot == Const.ItemSlot.None || slot == Const.ItemSlot.Bag) continue;
            // TODO: check blocked slot?
            local currentItem = inv.getItemAtSlot(slot);
            if(item != null &&
                  (item.isItemType(itemType.Weapon) || item.isItemType(itemType.Tool) || item.isItemType(itemType.Shield) ||
                    item.isItemType(itemType.Accessory) || (item.isItemType(itemType.Ammo) && item.m.Ammo != 0)) &&
                  inv.isActionAffordable(currentItem != null ? [currentItem, item] : [item]))
            {
                items.append(item);
            }
        }
        return items;
    }
})
