local mod = ::HackFixes.mh, isVanilla = ::HackFixes.isVanilla;

// Asked at each load, vanilla looks for a road around every wood and swamp of the map
mod.queue(function () {
    mod.hook("scripts/entity/world/entity_manager", function (q) {
        if (!isVanilla(q.buildRoadAmbushSpots, "scripts/entity/world/entity_manager.nut")) return;

        // The order is vanilla's: parties sort the spots by distance, equal ones as they come
        q.buildRoadAmbushSpots = @() function () {
            local world = ::World, size = world.getMapSize(), sizeX = size.X, sizeY = size.Y;
            local hides = ::Const.World.TerrainTypeVisibilityMult;
            local sees = ::Const.World.TerrainTypeVisionRadiusMult;
            local speeds = ::Const.World.TerrainTypeSpeedMult;
            local covers = [], byRoad = {};
            for (local x = 0; x < sizeX; x++) for (local y = 0; y < sizeY; y++) {
                local tile = world.getTileSquare(x, y);
                if (!tile.HasRoad) {
                    local type = tile.Type;
                    if (hides[type] >= 1.0 || sees[type] < 1.0 || speeds[type] < 0.5) continue;
                    covers.push(tile);
                    continue;
                }
                for (local i = 0; i < 6; i++) {
                    if (!tile.hasNextTile(i)) continue;
                    local next = tile.getNextTile(i);
                    byRoad[next.ID] <- true;
                    for (local j = 0; j < 6; j++) {
                        if (next.hasNextTile(j)) byRoad[next.getNextTile(j).ID] <- true;
                    }
                }
            }

            local minDist = ::Const.World.AI.Behavior.AmbushMinDistToSettlements;
            local towns = this.m.Settlements.map(@(s) s.getTile());
            local spots = this.m.RoadAmbushTiles = [];
            foreach (tile in covers) {
                if (!(tile.ID in byRoad)) continue;
                local isFar = true;
                foreach (town in towns) if (tile.getDistanceTo(town) <= minDist) {
                    isFar = false;
                    break;
                }
                if (isFar) spots.push({Tile = tile, Distance = 0});
            }
        }
    });
}, ::Hooks.QueueBucket.First);
