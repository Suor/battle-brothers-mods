// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_standout_enemies@dev mod_msu stdlib@dev
// needs: ui

// Screenshots of quirk ornaments next to the vanilla champion's, in a row of 4: rows below
// meet the map's edge. A cell is [quirk or ornament brush, entity]. Run with
// --env app, by name (not a tale_ file, so suites skip it).

// A free tile near x, y with nothing higher in front of it (below on screen) to hide its socket
local function spot(_x, _y) {
    foreach (dy in [0 1 2 3 4 5 6])
        foreach (dx in [0 -1 1]) {
            local x = _x + dx, y = _y - dy;
            if (!::Tactical.isValidTileSquare(x, y)) continue;
            local tile = ::Tactical.getTileSquare(x, y), clear = tile.IsEmpty;
            for (local fx = x - 1; clear && fx <= x + 1; fx++)
                for (local fy = y - 2; clear && fy < y; fy++)
                    clear = ::Tactical.isValidTileSquare(fx, fy)
                        && ::Tactical.getTileSquare(fx, fy).Level <= tile.Level;
            if (clear) return tile;
        }
    throw format("no clear tile near %d, %d", _x, _y);
}

local function shoot(t, _name, _cells) {
    t.state.cells <- _cells;
    t.state.name <- _name;
    t.state.phase <- "setup";
    t.state.shot <- null;
    yield t.battle({entities = ::Tales.thugs(1), fight = false, maxFrames = 6000,
                    player = function (t) {
        local camera = ::Tactical.getCamera();
        switch (t.state.phase) {
            case "setup":
                if (::LoadingScreen.isVisible() || ::Tactical.State.isInputLocked()) return;
                local se = ::StandoutEnemies, at = t.roster()[0].getTile().SquareCoords;
                local faction = ::Tales.hostiles()[0].getFaction();
                for (local x = at.X - 4; x <= at.X + 9; x++)
                    for (local y = at.Y - 8; y <= at.Y - 2; y++)
                        if (::Tactical.isValidTileSquare(x, y))
                            ::Tactical.getTileSquare(x, y).Level = 0;
                foreach (i, c in t.state.cells) {
                    local x = at.X - 2 + 3 * (i % 4), y = at.Y - 4 - 3 * (i / 4);
                    local e = ::Tales.spawn("scripts/entity/tactical/" + c[1], spot(x, y), faction);
                    if (c[0] in se.Quirk) {
                        se.applyQuirk(e, se.Quirk[c[0]]);
                        se.quirkName(e, se.Quirk[c[0]]);
                    }
                    else
                        e.getSprite("miniboss").setBrush(c[0]);
                }
                t.state.center <- ::Tactical.getTileSquare(at.X + 1, at.Y - 4);
                t.state.phase = "center";
                return;
            case "center":
                camera.moveToTile(t.state.center);
                t.state.phase = "shoot";
                t.state.wait <- 200;  // spawn icons, as berserker rage's, fade out
                return;
            case "shoot":
                if (camera.isMoving() || t.state.wait-- > 0) return;
                t.state.shot = t.shot(t.state.name);
                t.state.phase = "done";
                ::Tales.killAll();
        }
    }});
    t.probe("shot", t.state.shot);
}

local orc = "enemies/orc_berserker";
test("orcs", @(t) shoot(t, "orcs", [["bust_miniboss_greenskins" orc], ["se_lion_greenskins" orc],
    ["se_snarl_greenskins" orc], ["se_fox_greenskins" orc]]));
local enemy = @(q, script) [q, "enemies/" + script];
test("quirks 1", @(t) shoot(t, "quirks_1", [enemy("Big", "bandit_raider"),
    enemy("Fearless", "orc_warrior"), enemy("Furious", "orc_berserker"), enemy("Sly", "ghoul")]));
test("quirks 2", @(t) shoot(t, "quirks_2", [enemy("Stubborn", "zombie"),
    enemy("Dreadful", "orc_warlord"), enemy("Cursed", "skeleton_light"),
    enemy("Headshot", "bandit_marksman")]));
test("quirks 3", @(t) shoot(t, "quirks_3", [enemy("Quickshot", "bandit_marksman"),
    enemy("Sly", "goblin_fighter"), ["bust_miniboss_greenskins" "enemies/orc_warrior"],
    enemy("SkilledNecro", "necromancer")]));
test("quirks 4", @(t) shoot(t, "quirks_4", [enemy("Fast", "ghoul"), enemy("Fast", "bandit_thug"),
    ["Fearless" "humans/barbarian_thrall"], enemy("Fearless", "bandit_thug")]));
test("quirks 5", @(t) shoot(t, "quirks_5", [enemy("Masterwork", "zombie"),
    ["bust_miniboss" "enemies/zombie"], enemy("Masterwork", "zombie_yeoman")]));
local thug = "enemies/bandit_thug";
test("brushes", @(t) shoot(t, "brushes", [["se_bull" thug], ["se_heart" thug], ["se_daggers" thug],
    ["se_fox" thug]]));
