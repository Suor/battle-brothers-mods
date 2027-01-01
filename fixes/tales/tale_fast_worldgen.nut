// mode: campaign
// matrix: vanilla, own_plains
// mods: mod_fixes@dev mod_hooks mod_msu
//       own_plains: mod_fx_own_plains

// The generator of worlds is faster, its worlds are vanilla's: these were made without the fix

local function add(_hash, _value) {
    if (typeof _value == "bool") _value = _value ? 1 : 0;
    return ((_hash * 31 + _value.tointeger() % 65521) % 16777213 + 16777213) % 16777213;
}

local function tiles() {
    local size = ::World.getMapSize(), hash = 7;
    for (local x = 0; x < size.X; x++) for (local y = 0; y < size.Y; y++) {
        local tile = ::World.getTileSquare(x, y);
        foreach (field in ["Type", "TacticalType", "Subregion", "Region", "RoadDirections",
                "RiverDirections", "HeatFromSettlements", "HasRoad", "HasRiver", "IsOccupied"])
            hash = add(hash, tile[field]);
    }
    return hash;
}

local function places() {
    local hash = 7;
    foreach (place in ::World.EntityManager.getLocations()) {
        local at = place.getTile().SquareCoords;
        foreach (v in [at.X, at.Y, place.getTypeID().len()]) hash = add(hash, v);
    }
    return hash;
}

local function camps() {
    return ["Bandits", "Goblins", "Orcs", "Undead", "Zombies", "Barbarians", "OrientalBandits"]
        .map(@(type) ::World.FactionManager.getFactionOfType(::Const.FactionType[type])
            .getSettlements().len());
}

local worlds = {
    QWERTYUIOP = [15548851, 15325647, [10, 13, 15, 16, 12, 8, 10]],
    TREWQYUIOP = [8616679, 4200333, [10, 13, 15, 16, 12, 8, 10]],
    EDCRFVTGBY = [12177656, 9596151, [10, 13, 15, 16, 12, 8, 10]]
};
foreach (seed, world in worlds) {
    local seed = seed, world = world;
    test("world " + seed, function (t) {
        yield t.newCampaign({seed = seed});
        t.eq([tiles(), places(), camps()], world);
    });
}

if (::Tales.factor("own_plains")) test("plains of another mod are laid on each map", function (t) {
    ::FxPlains = 0;
    yield t.newCampaign({seed = "EDCRFVTGBY"});
    local size = ::World.getMapSize();
    t.eq(::FxPlains > size.X * size.Y, true, "more than a map has: " + ::FxPlains);
});
