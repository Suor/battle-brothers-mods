// mode: campaign seed=bbtest-battle fresh=1
// needs: worldgen saves
// matrix: vanilla, legends
// mods: mod_fixes@dev mod_msu stdlib@dev
//       vanilla: mod_hooks
//       legends: mod_legends

// Some contracts keep a party itself in UnitsSpawned, where its ID belongs, so the contract forgets it at once
// and at the end leaves it with its orders, untouchable for others.

local function warlord() {
    local house = ::World.FactionManager.getFactionsOfType(::Const.FactionType.NobleHouse)[0];
    local c = ::new("scripts/contracts/contracts/confront_warlord_contract");
    c.setFaction(house.getID());
    c.setEmployerID(house.getRandomCharacter().getID());
    c.setHome(house.getSettlements()[0]);
    c.setOrigin(house.getSettlements()[0]);
    ::World.Contracts.addContract(c);
    c.start();
    ::World.Contracts.setActiveContract(c);
    c.setScreen("FinalConfrontation1");
    c.setScreen(null);
    return c;
}

test("a contract remembers its party", function (t) {
    local c = warlord(), id = c.m.Destination.getID();
    c.updateSpawnedUnits();
    t.eq(c.m.UnitsSpawned, [id]);
});

test("a contract remembers its party after a load", function (t) {
    local id = warlord().m.Destination.getID();
    t.save("warlord");
    yield t.load("warlord");
    local c = ::World.Contracts.getActiveContract();
    t.eq(c.m.Destination.getID(), id, "the warlord");
    t.eq(c.m.UnitsSpawned, [id]);
});

test("a contract's end frees its party", function (t) {
    local c = warlord(), party = c.m.Destination.get();
    t.eq(party.isAttackableByAI(), false, "untouchable");
    t.eq(party.getController().hasOrders(), true, "has orders");
    c.clearSpawnedUnits();
    t.eq(party.isAttackableByAI(), true, "attackable");
    t.eq(party.getController().hasOrders(), false, "no orders");
});
