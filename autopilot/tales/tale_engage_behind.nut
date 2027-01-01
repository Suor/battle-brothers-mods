// mode: campaign seed=bbtest-battle fresh=1
// matrix: vanilla, reforged
// mods: mod_autopilot_new@dev mod_ap_probe stdlib@dev
//       reforged: mod_reforged
// include: lib/helpers.nut

// The lines have met and a man with a pitchfork can't strike this turn: he goes where he reaches
// a foe from the next one, not to a height 3 tiles off.

local Hills = ["14,17" "13,18" "13,19"];
local Men = {Wendel = [12, 15], Torkel = [14, 17], Bertel = [15, 15], Hans = [15, 16],
    Lutz = [15, 17]};
local Foes = [[16, 16], [16, 17]];

local function flatten() {
    for (local x = 6; x < 24; x++) for (local y = 7; y < 23; y++) {
        local tile = ::Tactical.getTileSquare(x, y);
        if (!tile.IsEmpty && !tile.IsOccupiedByActor) tile.removeObject();
        tile.Level = Hills.find(x + "," + y) == null ? 0 : 1;
    }
    ::Tactical.calculateTacticalValuesForTerrain();
}
// False till all are in place: one's tile may be taken by another yet to go
local function place() {
    local nav = ::Tactical.getNavigator(), done = true;
    local put = function (_who, _at) {
        local tile = ::Tactical.getTileSquare(_at[0], _at[1]);
        if (_who.getTile().ID == tile.ID) return;
        done = false;
        if (tile.IsEmpty && !nav.isTravelling(_who)) nav.teleport(_who, tile, null, null, false);
    };
    foreach (name, at in Men) put(::Tales.byName(name), at);
    foreach (i, foe in ::Tales.hostiles()) put(foe, Foes[i]);
    return done;
}

test("the lines have met: a pitchfork goes to 2 tiles from a foe", {needs = ["map"]}, function (t) {
    ::Tales.toughen(null, true);
    local restore = ::Tales.tolerateRfAI(), wendel = ::Tales.byName("Wendel");
    ::Tales.equip(wendel, "scripts/items/weapons/pitchfork");
    wendel.getBaseProperties().Initiative = 300;
    foreach (i, name in ["Hans", "Lutz"])
        ::Tales.equip(::Tales.hireTough("daytaler_background", 12 + i, name),
            "scripts/items/weapons/bludgeon");
    foreach (bro in t.roster()) if (bro != wendel) bro.m._isIgnored <- true;
    t.state.far <- null;
    local p = ::APT.pilot({
        before = [@(_e, t) flatten(), @(_e, t) place(), function (_e, t) {
            _e.setActionPoints(9);
            _e.m.IsWaitActionSpent = true;
        }],
        each = function (_st, t) {
            local wendel = ::Tales.byName("Wendel"), at = wendel.getTile();
            if (::Tactical.TurnSequenceBar.getActiveEntity() == wendel) return;
            if (t.state.far == null) t.state.far = ::Tales.hostiles()
                .map(@(f) f.getTile().getDistanceTo(at)).reduce(@(a, b) ::Math.min(a, b));
            ::Tales.killAll();
        }});
    yield t.battle({entities = ::Tales.thugs(2), player = p.fn, maxFrames = 30000,
        terrain = "tactical.plains"});
    restore();
    t.eq(p.st.stuck, [], "no stuck turn");
    t.eq(t.state.far, 2, "tiles to the nearest foe");
});
