// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_autopilot_new@dev stdlib@dev

// The game's search for a path never ends for who stands beside a mate he is to come near, when
// the way leads through the mate (VANILLA_BUGS.md, V28)

// A tile with all around it free and level
local function findFlat() {
    local size = ::Tactical.getMapSize();
    for (local x = 4; x < size.X - 4; x++) for (local y = 4; y < size.Y - 4; y++) {
        local tile = ::Tactical.getTileSquare(x, y), flat = tile.IsEmpty;
        for (local d = 0; d < 6 && flat; d++) flat = tile.hasNextTile(d)
            && tile.getNextTile(d).IsEmpty && tile.getNextTile(d).Level == tile.Level;
        if (flat) return tile;
    }
}

test("who stands beside a mate already has no way to come nearer", function (t) {
    local roster = ::World.getPlayerRoster();
    while (roster.getSize() < 7) {
        local bro = roster.create("scripts/entity/tactical/player");
        bro.setStartValuesEx(["sellsword_background"]);
        bro.setPlaceInFormation(roster.getSize());
    }
    t.state.seen <- null;
    yield t.battle({entities = ::Tales.thugs(1), fight = false, maxFrames = 6000,
            terrain = "tactical.plains", player = function (t) {
        local me = ::Tactical.TurnSequenceBar.getActiveEntity();
        if (me == null || !me.isPlayerControlled() || t.state.seen != null) return;
        local men = ::Tactical.Entities.getInstancesOfFaction(::Const.Faction.Player)
            .filter(@(_, b) b.getID() != me.getID());
        local mate = findFlat(), put = function (_bro, _tile) {
            _bro.removeFromMap();
            ::Tactical.addEntityToMap(_bro, _tile.Coords.X, _tile.Coords.Y);
        };
        put(men[0], mate);
        foreach (i, dir in [0, 1, 2, 4, 5]) put(men[1 + i], mate.getNextTile(dir));
        t.state.seen = ::Autopilot.walkCost(men[1], mate, 1);
        ::Tales.killAll();
    }});
    t.eq(t.state.seen, null);
});
