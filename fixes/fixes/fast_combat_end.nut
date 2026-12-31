local isVanilla = ::HackFixes.isVanilla;

// Asked every frame of a battle, vanilla counts all the foes to know there is one
::HackFixes.mh.queue(function () {
    ::HackFixes.mh.hook("scripts/entity/tactical/tactical_entity_manager", function (q) {
        q.m.fx_CountsAsVanilla <- null;
        q.checkCombatFinished = @(__original) function (_forceFinish = false) {
            local m = this.m, units = m.Instances;
            if (_forceFinish || m.IsCombatFinished || m.Busy || ::Tactical.State.isScenarioMode()
                    || units[::Const.Faction.Player].len() == 0) return __original(_forceFinish);

            // Legends replaces a count in the object itself, no hook of a class sees that
            if (m.fx_CountsAsVanilla == null) {
                local file = "scripts/entity/tactical/tactical_entity_manager.nut";
                m.fx_CountsAsVanilla = isVanilla(this.getHostilesNum, file)
                    && isVanilla(this.isNoCombatantsLeft, file);
            }
            if (!m.fx_CountsAsVanilla) return __original(_forceFinish);

            local factions = ::World.FactionManager, n = factions.getFactions().len();
            for (local i = ::Const.Faction.Player + 2; i < n; i++) {
                if (units[i].len() == 0 || units[i][0].isNonCombatant()) continue;
                if (!factions.isAlliedWithPlayer(i)) return;
            }
            return __original(_forceFinish);
        }
    });
}, ::Hooks.QueueBucket.First);
