// mode: campaign
// needs: worldgen
// mods: mod_fixes@dev mod_fx_desert mod_hooks mod_msu

// A legendary place with no room for it is put closer to others or left out, camps are built anyway

local places = ["black_monolith", "goblin_city", "unhold_graveyard", "fountain_of_youth",
    "witch_hut", "waterwheel", "kraken_cult", "icy_cave_location", "tundra_elk_location",
    "ancient_watchtower", "land_ship", "ancient_statue", "ancient_temple", "sunken_library",
    "holy_site.meteorite", "holy_site.oracle", "holy_site.vulcano", "abandoned_village",
    "artifact_reliquary"];

local function find(_place) {
    foreach (l in ::World.EntityManager.getLocations())
        if (l.getTypeID() == "location." + _place) return l;
    return null;
}

local function missing() { return places.filter(@(_, p) find(p) == null); }

local function withoutCamps() {
    return ["Bandits", "Goblins", "Orcs", "Undead", "Zombies", "Barbarians", "OrientalBandits"]
        .filter(function (_, _type) {
            local faction = ::World.FactionManager.getFactionOfType(::Const.FactionType[_type]);
            return faction.getSettlements().len() < 5;
        });
}

local function toTown(_location) {
    return ::World.EntityManager.getSettlements()
        .map(@(s) s.getTile().getDistanceTo(_location.getTile()))
        .reduce(@(a, b) ::Math.min(a, b));
}

test("no desert: none of its places, all the rest is there", function (t) {
    ::FxDesert = 0;
    yield t.newCampaign({seed = "QWERTYUIOP"});
    t.eq(missing(), ["sunken_library", "holy_site.vulcano"]);
    t.eq(withoutCamps(), []);
});

test("desert near towns only: the library is closer to them", function (t) {
    ::FxDesert = 16;
    yield t.newCampaign({seed = "QWERTYUIOP"});
    t.eq(missing(), []);
    t.eq(withoutCamps(), []);
    t.ok(toTown(find("sunken_library")) <= 16, "as near as the desert is");
});

test("a place of another mod searched for too: it isn't counted nor let closer", function (t) {
    ::FxDesert = 0;
    ::FxOwn = 35;
    yield t.newCampaign({seed = "QWERTYUIOP"});
    t.eq(::FxOwn, 35);
    t.eq(missing(), ["sunken_library", "holy_site.vulcano"]);
    t.eq(withoutCamps(), []);
});

test("a place of another mod is stuck: none of the game's is left out for it", function (t) {
    ::FxDesert = null;
    ::FxOwn = 35;
    ::FxStuck = 200;
    yield t.newCampaign({seed = "QWERTYUIOP"});
    t.eq(missing(), []);
    t.eq(withoutCamps(), []);
});

test("room for all: the world is vanilla's", function (t) {
    ::FxDesert = null;
    ::FxOwn = null;
    yield t.newCampaign({seed = "QWERTYUIOP"});
    local hash = 7;
    foreach (l in ::World.EntityManager.getLocations()) {
        local at = l.getTile().SquareCoords;
        foreach (v in [at.X, at.Y, l.getTypeID().len()]) hash = (hash * 31 + v) % 16777213;
    }
    t.eq([::World.EntityManager.getLocations().len(), hash],
        [175, 15325647]);
});
