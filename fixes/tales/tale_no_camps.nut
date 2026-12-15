// mode: campaign seed=bbtest-battle fresh=1
// needs: worldgen
// mods: mod_fixes@dev mod_hooks mod_msu

// A contract wants the nearest camp of each of two factions, offered when either has one near
local function town() {
    foreach (f in ::World.FactionManager.getFactionsOfType(::Const.FactionType.Settlement)) {
        if (!f.getSettlements()[0].isIsolated()) return f;
    }
}

local function withoutCamps(_type, _fn) {
    local faction = ::World.FactionManager.getFactionOfType(_type);
    local camps = faction.m.Settlements;
    faction.m.Settlements = [];
    try {
        _fn();
    } catch (e) {
        faction.m.Settlements = camps;
        throw e;
    }
    faction.m.Settlements = camps;
}

local function contract(_script, _faction) {
    local c = ::new("scripts/contracts/contracts/" + _script);
    c.setFaction(_faction.getID());
    c.setEmployerID(_faction.getRandomCharacter().getID());
    c.setHome(_faction.getSettlements()[0]);
    c.setOrigin(_faction.getSettlements()[0]);
    return c;
}

test("marauding greenskins goes after orcs with goblin camps all gone", function (t) {
    withoutCamps(::Const.FactionType.Goblins, function () {
        local c = contract("marauding_greenskins_contract", town());
        c.start();
        t.eq(c.m.Flags.get("IsOrcs"), true);
    });
});

test("marauding greenskins goes after goblins with orc camps all gone", function (t) {
    withoutCamps(::Const.FactionType.Orcs, function () {
        local c = contract("marauding_greenskins_contract", town());
        c.start();
        t.eq(c.m.Flags.get("IsOrcs"), false);
    });
});

test("defending from bandits takes no undead with undead camps all gone", function (t) {
    withoutCamps(::Const.FactionType.Zombies, function () {
        local c = contract("defend_settlement_bandits_contract", town());
        c.start();
        c.setState("Running");
        t.eq(c.m.Flags.get("IsUndead"), false);
    });
});

test("freed greenskin prisoners are pursued with orc camps all gone", function (t) {
    withoutCamps(::Const.FactionType.Orcs, function () {
        local c = contract("free_greenskin_prisoners_contract", town());
        c.start();
        // the battle site the screen comes on, as the contract makes it
        local tile = c.getTileToSpawnLocation(::World.State.getPlayer().getTile(), 3, 6);
        c.m.Destination = ::WeakTableRef(::World.spawnLocation("scripts/entity/world/locations/battlefield_location", tile.Coords));
        c.m.Destination.onSpawned();
        c.setScreen("Battlesite2");
        c.m.ActiveScreen.Options[0].getResult();
        t.eq(c.getActiveState().ID, "Pursuit");
    });
});
