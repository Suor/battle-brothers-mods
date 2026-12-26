// mode: campaign seed=bbtest-battle fresh=1
// needs: worldgen saves
// matrix: vanilla, reforged, legends-19, legends-20
// mods: mod_fixes@dev mod_msu stdlib@dev
//       vanilla: mod_hooks
//       reforged: mod_reforged
//       19: mod_legends~=19.4
//       20: mod_legends

// Vanilla shows enemies nearby only once the company moves or time goes.

local function saveWithBrigands(t) {
    local at = ::World.State.getPlayer().getTile().SquareCoords;
    ::World.FactionManager.getFactionOfType(::Const.FactionType.Bandits)
        .spawnEntity(::World.getTileSquare(at.X + 1, at.Y), "Tale Brigands", false,
            ::Const.World.Spawn.BanditRaiders, 100)
        .setVisibleInFogOfWar(false);
    t.save("fixes_seen");
}
local function areHidden() {
    foreach (e in ::World.getAllEntitiesAtPos(::World.State.getPlayer().getPos(), 400.0))
        if (e.getName() == "Tale Brigands") return e.isHiddenToPlayer();
    return "not there";
}

test("enemies nearby are seen right after a load from a running campaign", function (t) {
    saveWithBrigands(t);
    yield t.load("fixes_seen");
    t.eq(areHidden(), false, "hidden");
});

test("enemies nearby are seen right after a load from the main menu", function (t) {
    saveWithBrigands(t);
    ::World.State.exitGame();
    yield t.until(function (t) {
        local screen = ::RootState.get("MainMenuState").m.MainMenuScreen;
        return !::Tales.inWorld() && !::LoadingScreen.isVisible()
            && screen.isVisible() && !screen.isAnimating();
    }, 6000, "the main menu");
    ::RootState.get("MainMenuState").campaign_menu_module_onLoadPressed("fixes_seen");
    yield t.until(@(t) ::Tales.inWorld() && !::LoadingScreen.isVisible(), 6000, "the campaign");
    t.eq([areHidden(), ::World.State.isPaused()], [false, true], "[hidden, paused]");
});
