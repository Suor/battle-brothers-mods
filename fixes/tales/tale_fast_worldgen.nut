// mode: campaign
// matrix: vanilla, own_plains
// mods: mod_fixes@dev mod_hooks mod_msu
//       own_plains: mod_fx_own_plains

// The generator of worlds is faster, its worlds are vanilla's: these were made without the fix

local function world() {
    local size = ::World.getMapSize(), hash = 7;
    for (local x = 0; x < size.X; x++) for (local y = 0; y < size.Y; y++) {
        local tile = ::World.getTileSquare(x, y);
        foreach (v in [tile.Type, tile.TacticalType, tile.HasRoad ? 1 : 0])
            hash = (hash * 31 + v) % 16777213;
    }
    return hash;
}

local worlds = {QWERTYUIOP = 986756, TREWQYUIOP = 70300, EDCRFVTGBY = 1413090};
foreach (seed, hash in worlds) {
    local seed = seed, hash = hash;
    test("world " + seed, function (t) {
        yield t.newCampaign({seed = seed});
        t.eq(world(), hash);
    });
}

if (::Tales.factor("own_plains")) test("plains of another mod are laid on each map", function (t) {
    ::FxPlains = 0;
    yield t.newCampaign({seed = "EDCRFVTGBY"});
    local size = ::World.getMapSize();
    t.eq(::FxPlains > size.X * size.Y, true, "more than a map has: " + ::FxPlains);
});
