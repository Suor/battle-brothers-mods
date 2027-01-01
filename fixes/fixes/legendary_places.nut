local mod = ::HackFixes.mh;

// Legendary places are built one by one, before any camp. One with no room for it held up the
// rest, and left bandits, greenskins and undead without camps.
mod.queue(function () {
    if (::Hooks.hasMod("mod_legends")) return;  // places them its own way
    // As the game builds them
    local order = ["BuildBlackMonolith", "BuildGoblinCity", "BuildUnholdGraveyard",
        "BuildFountainOfYouth", "BuildWitchHut", "BuildWaterWheel", "BuildKrakenCult",
        "BuildIcyCave", "BuildHuntingGround", "BuildAncientWatchTower", "BuildLandShip",
        "BuildAncientStatue", "BuildAncientTemple", "BuildSunkenLibrary", "BuildHolySite1",
        "BuildHolySite2", "BuildHolySite3", "BuildGolemLocation1", "BuildGolemLocation2"];
    // The game often finds room in a few runs, its worlds stay as they are then
    local usual = 10, closest = 5;
    mod.hook("scripts/factions/actions/build_unique_locations_action", function (q) {
        q.m.Misses <- null;

        q.create = @(__original) function () {
            __original();
            this.m.Misses = {};
        }

        q.getTileToSpawnLocation = @(__original) function (_tries = 10, _notOn = [], _toTowns = 7,
                _toTownsMax = 1000, _toAlliesMax = 1000, _toEnemies = 7, _toAllies = 7,
                _near = null, _minY = 0.0, _maxY = 1.0) {
            local due = null, search = _toTowns + "," + _toTownsMax + "," + _toEnemies + "," + _minY;
            foreach (flag in order) if (this.m[flag]) {
                due = flag;
                break;
            }
            foreach (type in _notOn) search += "," + type;
            if (!(search in this.m.Misses))
                this.m.Misses[search] <- {n = 0, due = due == null ? "" : due, isLeftOut = false};
            local misses = this.m.Misses[search];
            if (misses.due != due) {
                // Searched for with another place due, so it's for a place of another mod
                if (misses.isLeftOut) this.m[misses.due] = true;
                misses.isLeftOut = false;
                misses.due = "";
            }

            local isGames = misses.due == due;
            local closer = isGames ? ::Math.max(0, ::Math.min(closest, misses.n - usual)) : 0;
            local tile = __original(_tries, _notOn, _toTowns - closer, _toTownsMax, _toAlliesMax,
                _toEnemies - closer, _toAllies - closer, _near, _minY, _maxY);
            if (tile != null || !isGames || ++misses.n != usual + closest + 1) return tile;

            this.m[due] = false;
            misses.isLeftOut = true;
            ::logWarning("mod_fixes: no room for " + due.slice(5) + ", left out");
            return null;
        }
    });
});
