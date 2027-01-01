// mode: campaign
// matrix: vanilla, reforged, legends, own_spots
// mods: mod_fixes@dev mod_hooks mod_msu
//       reforged: mod_reforged
//       legends: mod_legends
//       own_spots: mod_fx_own_spots

// Robbers wait in woods by a road, those spots are looked for at each load

local own = ::Tales.factor("own_spots");

local function around(_tile) {
    local tiles = [];
    for (local i = 0; i < 6; i++) if (_tile.hasNextTile(i)) tiles.push(_tile.getNextTile(i));
    return tiles;
}

local function isByRoad(_tile) {
    foreach (near in around(_tile)) {
        if (near.HasRoad) return true;
        foreach (next in around(near)) if (next.HasRoad) return true;
    }
    return false;
}

local function isFar(_tile) {
    local min = ::Const.World.AI.Behavior.AmbushMinDistToSettlements;
    foreach (s in ::World.EntityManager.getSettlements()) {
        if (_tile.getDistanceTo(s.getTile()) <= min) return false;
    }
    return true;
}

// As vanilla does it: from each tile to roads
local function search() {
    local ids = [], size = ::World.getMapSize(), W = ::Const.World;
    for (local x = 0; x < size.X; x++) for (local y = 0; y < size.Y; y++) {
        local tile = ::World.getTileSquare(x, y), type = tile.Type;
        if (tile.HasRoad || W.TerrainTypeSpeedMult[type] < 0.5) continue;
        if (W.TerrainTypeVisibilityMult[type] >= 1.0) continue;
        if (W.TerrainTypeVisionRadiusMult[type] < 1.0) continue;
        if (isByRoad(tile) && isFar(tile)) ids.push(tile.ID);
    }
    return ids;
}

if (!own) test("the spots and their order are the same as looked for from each tile", function (t) {
    ::World.EntityManager.buildRoadAmbushSpots();
    local spots = ::World.EntityManager.getAmbushSpots();
    t.ok(spots.len() > 0);
    t.eq(spots.map(@(s) s.Tile.ID), search());
    t.eq(spots.map(@(s) s.Distance), spots.map(@(s) 0));
});

if (own) test("spots of another mod are left as they are", function (t) {
    ::World.EntityManager.buildRoadAmbushSpots();
    t.eq(::World.EntityManager.getAmbushSpots(), ["own"]);
});
