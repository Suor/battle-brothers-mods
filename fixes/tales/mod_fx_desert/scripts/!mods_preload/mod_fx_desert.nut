// Turns the desert farther than FxDesert tiles from towns into steppe. Searches for a legendary
// place of its own before the game's, never finds it and holds those up for FxStuck runs.
local mod = ::Hooks.register("mod_fx_desert", "1.0.0", "Fixes test: less desert");
::FxDesert <- null;
::FxOwn <- null;
::FxStuck <- 0;
mod.queue(function () {
    mod.hook("scripts/factions/faction_manager", function (q) {
        q.runSimulation = @(__original) function () {
            if (::FxDesert == null) return __original();
            local size = ::World.getMapSize(), Type = ::Const.World.TerrainType;
            local towns = ::World.EntityManager.getSettlements().map(@(s) s.getTile());
            for (local x = 0; x < size.X; x++) for (local y = 0; y < size.Y; y++) {
                local tile = ::World.getTileSquare(x, y);
                if (tile.Type != Type.Desert) continue;
                local isNear = false;
                foreach (town in towns) if (tile.getDistanceTo(town) <= ::FxDesert) isNear = true;
                if (!isNear) tile.Type = Type.Steppe;
            }
            __original();
        }
    });
    mod.hook("scripts/factions/faction_action", function (q) {
        // How near to towns the place of its own was let
        q.getTileToSpawnLocation = @(__original) function (_tries = 10, _notOn = [], _toTowns = 7,
                _toTownsMax = 1000, _toAlliesMax = 1000, _toEnemies = 7, _toAllies = 7,
                _near = null, _minY = 0.0, _maxY = 1.0) {
            if (_notOn.len() == ::Const.World.TerrainType.COUNT)
                ::FxOwn = ::Math.min(::FxOwn, _toTowns);
            return __original(_tries, _notOn, _toTowns, _toTownsMax, _toAlliesMax, _toEnemies,
                _toAllies, _near, _minY, _maxY);
        }
    });
    mod.hook("scripts/factions/actions/build_unique_locations_action", function (q) {
        q.onExecute = @(__original) function (_faction) {
            if (::FxOwn == null) return __original(_faction);
            local nowhere = [];
            for (local i = 0; i < ::Const.World.TerrainType.COUNT; i++) nowhere.push(i);
            this.getTileToSpawnLocation(1, nowhere, 35, 1000, 1000, 7, 7);
            if (::FxStuck-- <= 0) __original(_faction);
        }
    });
}, ::Hooks.QueueBucket.Late);
