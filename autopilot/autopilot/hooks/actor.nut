local mod = ::Hooks.getMod("mod_autopilot_new");

mod.hook("scripts/entity/tactical/actor", function (q) {
    // AC gives a grown companion over to the player, on autopilot its own AI plays it
    q.setAIAgent = @(__original) function (_agent) {
        if (_agent != null && _agent.getID() == ::Const.AI.Agent.ID.Player && m.AIAgent != null
                && ClassName.find("companions_") == 0 && !("autopilot_OwnAgent" in m))
            m.autopilot_OwnAgent <- m.AIAgent;
        __original(_agent);
    }

    q.addAutoSkill <- function(skillId) {
        if(!("autoSkills" in m)) m.autoSkills <- [];
        m.autoSkills.append(skillId);
    }

    q.clearAutoSkills <- function() {
        if("autoSkills" in m) m.autoSkills.clear();
    }

    q.processAutoSkills <- function() {
        if (m.MoraleState != Const.MoraleState.Fleeing && "autoSkills" in m)
        {
            local skills = getSkills();
            foreach(id in m.autoSkills)
            {
                local skill = skills.getSkillByID(id);
                if (skill != null && skill.isUsable() && skill.isAffordable())
                    skill.use(getTile());
            }

            m.autoSkills.clear();
        }
    }

    q.onTurnStart = @(__original) function () {
        __original();
        processAutoSkills();
    }

    q.onTurnResumed = @(__original) function () {
        __original();
        processAutoSkills();
    }

    q.onTurnEnd = @(__original) function () {
        if (::std.Util.isKindOf(this, "player")
                && getMoraleState() != Const.MoraleState.Fleeing
                && !::Tactical.State.isAutoRetreat() && isPlacedOnMap()) {
            local freewake = ::Autopilot.conf("freewake");
            local bandages = ::Autopilot.conf("bandages");
            local skills = getSkills(), tile = getTile();
            // The turn bar is locked by now and reports no one acting, while some of these skills check
            // it's his turn (Reforged's Recover, Unstoppable): unlock it for them, if the turn is still his
            local bar = ::Tactical.TurnSequenceBar, locked = bar.m.IsLocked, current = bar.m.CurrentEntities;
            if (current.len() != 0 && current[0].getID() == getID()) bar.m.IsLocked = false;
            ::Tactical.State.m.autopilot_TurnEndingFrame = ::Time.getFrame();
            local function tryUseSkill(id, t) {
                local s = skills.getSkillByID(id);
                // MSU tells skills of a refused use too, Reforged's Unstoppable loses its stacks on a refused Recover
                return s != null && s.isUsable() && s.isAffordable() && s.use(t);
            }

            // see if we can help ourselves first
            if (freewake) tryUseSkill("actives.break_free", tile);
            if (bandages) tryUseSkill("actives.bandage_ally", tile); // reaches range 0, i.e. self
            if (::Autopilot.conf("reload")) {
                foreach (s in ["actives.reload_bolt", "actives.reload_handgonne", "actives.sniper_rifle_reload"])
                    tryUseSkill(s, tile);
            }

            // then try to help adjacent allies
            local allySkills = [];
            if (freewake) allySkills.extend(["actives.wake_ally", "actives.break_ally_free"]);
            if (bandages) allySkills.push("actives.bandage_ally");
            foreach(s in allySkills)
            {
                foreach(ally in ::std.Tile.iterAdjacentActors(tile))
                {
                    // A spent bandage removes its item and this skill with it, so the next
                    // bandage's skill is a different object — refetch it every time.
                    local skill = skills.getSkillByID(s);
                    if(skill == null || !skill.isUsable() || !skill.isAffordable()) break;

                    if(!ally.isAlliedWith(this)) continue;

                    local tries = s == "actives.bandage_ally" ? 1 : 3;
                    for(local i = 0; i < tries && skill.use(ally.getTile()); i++) { }
                }
            }

            // finally, use the recover skill if it'd help
            if (::Autopilot.conf("recover")
                    && getFatigue() > m.CurrentProperties.FatigueRecoveryRate)
                tryUseSkill("actives.recover", tile);
            bar.m.IsLocked = locked;
            ::Tactical.State.m.autopilot_TurnEndingFrame = -1;
        }

        __original();
        clearAutoSkills();
    }
})
