// mode: campaign seed=bbtest-battle fresh=1
// needs: worldgen saves
// matrix: vanilla, reforged, legends-19, legends-20
// mods: mod_fixes@dev mod_msu stdlib@dev
//       vanilla: mod_hooks
//       reforged: mod_reforged
//       19: mod_legends~=19.4
//       20: mod_legends

// Vanilla shows them only once the company moves or time goes
test("enemies nearby are seen right after a load", function (t) {
    local at = ::World.State.getPlayer().getTile().SquareCoords, tile = ::World.getTileSquare(at.X + 1, at.Y);
    local party = ::World.FactionManager.getFactionOfType(::Const.FactionType.Bandits)
        .spawnEntity(tile, "Tale Brigands", false, ::Const.World.Spawn.BanditRaiders, 100);
    party.setVisibleInFogOfWar(false);
    t.save("fixes_seen");
    yield t.load("fixes_seen");
    local found = null;
    foreach (e in ::World.getAllEntitiesAtPos(::World.State.getPlayer().getPos(), 400.0))
        if (e.getName() == "Tale Brigands") found = e;
    t.eq([found != null, found != null && found.isHiddenToPlayer()], [true, false], "[there, hidden]");
});
