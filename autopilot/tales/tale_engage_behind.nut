// mode: campaign seed=bbtest-battle fresh=1
// matrix: vanilla, reforged
// mods: mod_autopilot_new@dev mod_ap_probe stdlib@dev
//       reforged: mod_reforged
// include: lib/helpers.nut

// A man with a pitchfork can't strike this turn. The lines have met: he goes where he reaches a foe
// from the next one, not to a height 3 tiles off. Only a man on the flank is held: he stays behind
// the line.

local Hills = ["14,17" "13,18" "13,19"];
local Met = {
    men = {Wendel = [12, 15], Torkel = [14, 17], Bertel = [15, 15], Hans = [15, 16],
        Lutz = [15, 17]}
    foes = [[16, 16], [16, 17]]
};
local Flank = {
    men = {Wendel = [12, 15], Torkel = [12, 16], Bertel = [13, 14], Hans = [13, 15],
        Lutz = [13, 9]}
    foes = [[14, 9], [18, 14]]
};

local function flatten() {
    for (local x = 6; x < 24; x++) for (local y = 7; y < 23; y++) {
        local tile = ::Tactical.getTileSquare(x, y);
        if (!tile.IsEmpty && !tile.IsOccupiedByActor) tile.removeObject();
        tile.Level = Hills.find(x + "," + y) == null ? 0 : 1;
    }
    ::Tactical.calculateTacticalValuesForTerrain();
}
// False till all are in place: one's tile may be taken by another yet to go
local function place(_at) {
    local nav = ::Tactical.getNavigator(), done = true;
    local put = function (_who, _at) {
        local tile = ::Tactical.getTileSquare(_at[0], _at[1]);
        if (_who.getTile().ID == tile.ID) return;
        done = false;
        // Who stands there goes first, or two after each other's tiles never part
        local who = tile.IsOccupiedByActor ? tile.getEntity() : _who;
        local to = tile.IsEmpty ? tile : ::Tactical.getTileSquare(6, 21);
        if (to.IsEmpty && !nav.isTravelling(who)) nav.teleport(who, to, null, null, false);
    };
    foreach (name, at in _at.men) put(::Tales.byName(name), at);
    foreach (i, foe in ::Tales.hostiles()) put(foe, _at.foes[i]);
    return done;
}

// Where Wendel ends the turn goes to t.state.at, how far from a foe to t.state.far
local function turn(t, _at) {
    ::Tales.toughen(null, true);
    local restore = ::Tales.tolerateRfAI(), wendel = ::Tales.byName("Wendel");
    ::Tales.equip(wendel, "scripts/items/weapons/pitchfork");
    wendel.getBaseProperties().Initiative = 300;
    foreach (i, name in ["Hans", "Lutz"])
        ::Tales.equip(::Tales.hireTough("daytaler_background", 12 + i, name),
            "scripts/items/weapons/bludgeon");
    foreach (bro in t.roster()) if (bro != wendel) bro.m._isIgnored <- true;
    t.state.far <- null;
    t.state.at <- null;
    local p = ::APT.pilot({
        before = [@(_e, t) flatten(), @(_e, t) place(_at), function (_e, t) {
            _e.setActionPoints(9);
            _e.m.IsWaitActionSpent = true;
        }],
        each = function (_st, t) {
            local wendel = ::Tales.byName("Wendel"), at = wendel.getTile();
            if (::Tactical.TurnSequenceBar.getActiveEntity() == wendel) return;
            if (t.state.far == null) {
                t.state.at = [at.SquareCoords.X, at.SquareCoords.Y];
                t.state.far = ::Tales.hostiles().map(@(f) f.getTile().getDistanceTo(at))
                    .reduce(@(a, b) ::Math.min(a, b));
            }
            ::Tales.killAll();
        }});
    local b = t.battle({entities = ::Tales.thugs(2), player = p.fn, maxFrames = 30000,
        terrain = "tactical.plains"});
    local done = b.done;
    b.done = function () {
        done.call(this);
        restore();
        t.eq(p.st.stuck, [], "no stuck turn");
    };
    return b;
}

test("the lines have met: he goes to 2 tiles from a foe", {needs = ["map"]}, function (t) {
    yield turn(t, Met);
    t.eq(t.state.far, 2, "tiles to the nearest foe");
});
test("one of the front is held far off: he stays behind the rest", {needs = ["map"]}, function (t) {
    yield turn(t, Flank);
    t.eq(t.state.at, [12, 14], "his tile");
});
