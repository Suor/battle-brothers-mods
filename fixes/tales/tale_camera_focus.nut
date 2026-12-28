// mode: campaign seed=bbtest-battle
// mods: mod_fixes@dev mod_hooks mod_msu

test("a mortar shell lands where the camera looks", function (t) {
    if (t.env == "code") return t.skip("a real camera");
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

test("a blow at the top of the screen is not left under the round counter", function (t) {
    if (t.env == "code") return t.skip("a real camera");
    ::Tales.toughen();
    t.state.endTurns <- ::Tales.scripted([]);
    yield t.battle({entities = ::Tales.thugs(1), maxFrames = 6000, player = function (t) {
        local st = t.state, endTurns = st.endTurns;
        local foes = ::Tales.inBattle() ? ::Tales.hostiles() : [];
        if (foes.len() == 0) return endTurns();
        local thug = foes[0], bro = t.roster()[0], camera = ::Tactical.getCamera();
        if (!("ready" in st)) {
            st.ready <- true;
            ::Tactical.getNavigator().teleport(thug, ::Tales.freeNear(bro), null, null, false);
        }
        local half = camera.worldToScreen(camera.getPos()), zoom = camera.Zoom;
        local top = @(p, c) half.Y - (p.Y - c.Y) / zoom;  // a point's screen Y, the camera at c
        local high = thug.getPos().Y > bro.getPos().Y ? thug.getPos() : bro.getPos();
        if (::Tactical.TurnSequenceBar.getActiveEntity() == thug && thug.getActionPoints() == thug.getActionPointsMax()
            && !("away" in st)) {
            // both inside the screen, the higher one just under its top edge
            camera.setPos(::createVec(thug.getPos().X, high.Y - (half.Y - 160) * zoom));
            st.away <- top(high, camera.getPos()) < 200;
        }
        if ("away" in st && !("shown" in st) && thug.getActionPoints() < thug.getActionPointsMax()) {
            local events = ::Tactical.CameraDirector.m.Events;
            local dest = events.len() != 0 && "TargetTile" in events[0] ? events[0].TargetTile.Pos : camera.getPos();
            st.shown <- top(high, dest) >= 200;
            ::Tales.killAll();
        }
        endTurns();
    }});
    local st = t.state;
    t.eq([st.rawin("away") && st.away, st.rawin("shown") && st.shown], [true, true],
        "[the two under the round counter, then shown below it]");
});

test("an enemy below high rocks acts with the camera always following", function (t) {
    if (t.env == "code") return t.skip("a real camera");
    ::Tales.toughen();
    t.expectErrors("height_8.png"); // the game has no picture for a tooltip of rocks this high
    local settings = ::Settings.getGameplaySettings();
    settings.AlwaysFocusCamera = true;
    t.state.endTurns <- ::Tales.scripted([]);
    yield t.battle({entities = ::Tales.thugs(1), maxFrames = 6000, player = function (t) {
        local st = t.state, endTurns = st.endTurns;
        local foes = ::Tales.inBattle() ? ::Tales.hostiles() : [];
        if (foes.len() == 0) return endTurns();
        local thug = foes[0], bro = t.roster()[0], camera = ::Tactical.getCamera();
        if (!("ready" in st)) {
            st.ready <- true;
            local size = ::Tactical.getMapSize(), low = null;
            for (local y = 5; low == null; y++) {
                local tile = ::Tactical.getTileSquare(size.X / 2, y);
                if (tile.IsEmpty && tile.getNextTile(::Const.Direction.N).IsEmpty) low = tile;
            }
            // the two in a valley, impassable rocks up the screen
            for (local x = 0; x < size.X; x++)
                for (local y = 0; y < size.Y; y++)
                    ::Tactical.getTileSquare(x, y).Level = y < low.SquareCoords.Y + 3 ? 0 : 8;
            ::Tactical.getNavigator().teleport(thug, low, null, null, false);
            local near = low.getNextTile(::Const.Direction.N);
            ::Tactical.getNavigator().teleport(bro, near, null, null, false);
            low.addVisibilityForFaction(::Const.Faction.Player);
            thug.setDiscovered(true);
        }
        if (::Tactical.TurnSequenceBar.getActiveEntity() == thug) {
            if (!("away" in st)) {
                camera.setPos(::createVec(thug.getPos().X, thug.getPos().Y + 1200));
                st.away <- !camera.isInsideScreen(thug.getPos(), 0);
                st.frames <- 0;
            }
            // a hung turn never ends, one of a lone thug is over long before
            if (thug.getActionPoints() < thug.getActionPointsMax() && !("shown" in st))
                st.shown <- camera.isInsideScreen(thug.getPos(), 0);
            if ("shown" in st || ++st.frames == 1500) ::Tales.killAll();
        }
        endTurns();
    }});
    settings.AlwaysFocusCamera = false;
    local st = t.state;
    t.eq([st.rawin("away") && st.away, st.rawin("shown") && st.shown], [true, true],
        "[camera away, the thug acted in view]");
});
