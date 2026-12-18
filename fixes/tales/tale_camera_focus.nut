// mode: campaign seed=bbtest-battle
// mods: mod_fixes@dev mod_hooks mod_msu

test("a mortar shell lands where the camera looks", function (t) {
    if (t.env != "game") return t.skip("a real camera");
    ::Tales.toughen();
    t.state.endTurns <- ::Tales.scripted([]);
    yield t.battle({faction = "Bandits", maxFrames = 6000, entities = [
        ::Tales.unit("Mortar", "objective/mortar", 1), ::Tales.unit("Engineer", "humans/engineer", 1)
    ], player = function (t) {
        local st = t.state, endTurns = st.endTurns;
        if (!::Tales.inBattle()) return endTurns();
        local mortar = null, engineer = null;
        foreach (e in ::Tales.hostiles()) {
            if (e.getType() == ::Const.EntityType.Mortar) mortar = e;
            if (e.getType() == ::Const.EntityType.Engineer) engineer = e;
        }
        if (mortar == null) return endTurns();
        if (!("ready" in st) && engineer != null) {
            st.ready <- true;
            // out of the screen showing the company, with an engineer next to it: it fires only then
            local bro = t.roster()[0].getTile(), size = ::Tactical.getMapSize(), far = null;
            for (local x = 0; x < size.X; x++)
                for (local y = 0; y < size.Y; y++) {
                    local tile = ::Tactical.getTileSquare(x, y);
                    if (tile.IsEmpty && (far == null || tile.getDistanceTo(bro) > far.getDistanceTo(bro))) far = tile;
                }
            ::Tactical.getNavigator().teleport(mortar, far, null, null, false);
            ::Tactical.getNavigator().teleport(engineer, ::Tales.freeNear(mortar), null, null, false);
        }
        local skill = mortar.getSkills().getSkillByID("actives.fire_mortar"), camera = ::Tactical.getCamera();
        if (!skill.isWaitingOnImpact()) {
            if ("shown" in st) ::Tales.killAll();
        } else {
            local tile = skill.m.AffectedTiles[0];
            // the camera left far off by someone's turn before
            if (!("away" in st) && ::Tactical.TurnSequenceBar.getActiveEntity() == mortar && mortar.getActionPoints() > 0) {
                local size = ::Tactical.getMapSize(), corner = ::Tactical.getTileSquare(0, 0);
                foreach (c in [[size.X - 1, 0], [0, size.Y - 1], [size.X - 1, size.Y - 1]]) {
                    local next = ::Tactical.getTileSquare(c[0], c[1]);
                    if (next.getDistanceTo(tile) > corner.getDistanceTo(tile)) corner = next;
                }
                camera.setPos(corner.Pos);
                st.away <- !camera.isInsideScreen(tile.Pos, 0);
            }
            // the shell whistles down, its points spent; frames outrun the camera here: where it heads counts
            if ("away" in st && !("shown" in st) && mortar.getActionPoints() == 0) {
                local events = ::Tactical.CameraDirector.m.Events, half = camera.worldToScreen(camera.getPos());
                local dest = events.len() != 0 && "TargetTile" in events[0] ? events[0].TargetTile.Pos : camera.getPos();
                st.shown <- ::Math.abs(dest.X - tile.Pos.X) <= half.X * camera.Zoom
                    && ::Math.abs(dest.Y - tile.Pos.Y) <= half.Y * camera.Zoom;
            }
        }
        endTurns();
    }});
    local st = t.state;
    t.eq([st.rawin("away") && st.away, st.rawin("shown") && st.shown], [true, true], "[camera away, the impact shown]");
});
