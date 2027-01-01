// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_autopilot_new@dev mod_bard@dev mod_ap_probe stdlib@dev
// include: lib/helpers.nut

// Torkel with javelins and a line before him. Spots are [x, y] on a clear patch made level,
// the foes to the east.

local Height = 5;
local function patch(Width) {
    for (local y = 4; y < 26 - Height; y++)
        for (local x = 4; x < 28 - Width; x += 2) {
            local tiles = [];
            for (local i = 0; i < Width * Height; i++)
                tiles.push(::Tactical.getTileSquare(x + i % Width, y + i / Width));
            if (tiles.filter(@(_, t) !t.IsEmpty
                || t.Type == ::Const.Tactical.TerrainType.Impassable).len() > 0) continue;
            foreach (tile in tiles) tile.Level = 0;
            return @(s) ::Tactical.getTileSquare(x + s[0], y + s[1]);
        }
    throw "no clear patch";
}
// _spots: who stands where, _foes: where the foes do; they and Bertel with Wendel stay put.
// _free: the foes may walk
local function throwing(t, _spots, _foes, _rounds, _bag = [], _free = false,
    _then = @() null, _width = 8, _foe = null) {
    ::Tales.toughen(null, true);
    ::APT.probeReset();
    local torkel = ::Tales.byName("Torkel");
    ::Tales.equip(torkel, "scripts/items/weapons/javelin");
    ::APT.clearBag(torkel);
    foreach (script in _bag) ::APT.bag(torkel, script);
    foreach (name in ["Bertel", "Wendel"]) ::APT.noWalk(::Tales.byName(name));
    local p = t.state.p <- ::APT.pilot({
        before = [function (_e, t) {
            local at = patch(_width), who = [], tiles = [];
            foreach (name, spot in _spots) {
                who.push(::Tales.byName(name));
                tiles.push(at(spot));
            }
            foreach (i, spot in _foes) {
                local foe = ::Tales.hostiles()[i];
                who.push(foe);
                tiles.push(at(spot));
                foe.getBaseProperties().Hitpoints += 1000;
                foe.getSkills().update();
                foe.setHitpoints(foe.getHitpointsMax());
                if (!_free) foe.getSkills().add(::new("scripts/skills/effects/rooted_effect"));
            }
            local nav = ::Tactical.getNavigator();
            foreach (i, a in who) nav.teleport(a, tiles[i], null, null, false);
            _then();
            t.state.placed <- [who, tiles.map(@(tile) tile.ID), at(_spots.Torkel)];
        }, function (_e, t) {
            local who = t.state.placed[0], ids = t.state.placed[1];
            return who.filter(@(i, a) a.getTile().ID != ids[i]).len() == 0;
        }],
        each = function (_st, t) {
            if (::Time.getRound() > _rounds) ::Tales.killAll();
        }});
    return t.battle({entities = _foe ? _foes.map(@(_) _foe) : ::Tales.thugs(_foes.len()),
        player = p.fn, maxFrames = 30000, terrain = "tactical.plains"});
}
local function picks(t) {
    local ret = ::APT.autoBehaviors("Torkel");
    t.probe("picks", ret.map(@(b) [b.round, b.what, b.scores]));
    t.eq(t.state.p.st.stuck, [], "no stuck turn");
    return ret.map(@(b) b.what);
}

test("steps to a clear line past an ally and throws", function (t) {
    yield throwing(t, {Torkel = [1, 2], Bertel = [4, 2], Wendel = [4, 4]}, [[5, 2]], 1);
    t.eq(picks(t).slice(0, 2), ["autopilot_throw_spot", "ai_attack_default"], "stepped, threw");
});

// 4 tiles nearer he'd have a throw for the next turn, but the foe free to come would have him
test("with a foe free to come doesn't step out of the line", {needs = ["map"]}, function (t) {
    ::APT.noWalk(::Tales.byName("Torkel"));
    yield throwing(t, {Torkel = [0, 2], Bertel = [1, 1], Wendel = [1, 3]}, [[7, 2]], 1, [], true);
    t.eq(picks(t)[0], "ai_idle", "stays");
});

// t.state.free: could the thrall get to Torkel as his turn starts, by round
local function watchReach(_t, _tool) {
    local free = _t.state.free <- [];
    return function () {
        local torkel = ::Tales.byName("Torkel"), foe = ::Tales.hostiles()[0];
        if (_tool != null) ::Tales.equip(torkel, _tool);
        local keepSafe = ::new("scripts/ai/tactical/behaviors/ai_keep_safe");
        local onTurn = foe.onTurnStart;
        foe.onTurnStart = function () {
            local d = keepSafe.queryActorTurnsNearTarget(foe, torkel.getTile(), torkel);
            free.push(d.Turns <= 1.0 && d.InZonesOfControl == 0);
            onTurn.call(this);
        };
    };
}
// Out in front alone he's all the foes' target. No order of the company is for barbarians
local Thrall = ::Tales.unit("BarbarianThrall", "humans/barbarian_thrall");
foreach (what, tool in {["a thrower"] = null, ["a bard"] = "scripts/items/tools/bard_horn"}) {
    local tool = tool;
    test(what + " lets a far foe come, then throws", {needs = ["map"]}, function (t) {
        yield throwing(t, {Torkel = [0, 2], Bertel = [1, 1], Wendel = [1, 3]}, [[9, 2]], 4, [],
            true, watchReach(t, tool), 10, Thrall);
        picks(t);
        local uses = ::APT.autoUses("Torkel").filter(@(_, u) u.what == "actives.throw_javelin");
        t.probe("free", t.state.free);
        t.eq([t.state.free[0], uses.len() > 0], [false, true], "in the foe's reach first, threw");
    });
}

test("walks up to a far foe who doesn't come, throws", {needs = ["map"]}, function (t) {
    yield throwing(t, {Torkel = [0, 2], Bertel = [1, 1], Wendel = [1, 3]}, [[9, 2]], 6, [],
        false, @() null, 10, Thrall);
    picks(t);
    t.ok(::APT.autoUses("Torkel").filter(@(_, u) u.what == "actives.throw_javelin").len() > 0,
         "threw");
});

test("throws first, fights with the sword from the bag once out of javelins", function (t) {
    yield throwing(t, {Torkel = [1, 2], Bertel = [4, 2], Wendel = [4, 4]}, [[5, 2]], 8,
        ["scripts/items/weapons/arming_sword"]);
    local all = picks(t), uses = ::APT.autoUses("Torkel").map(@(u) u.what);
    t.probe("uses", uses);
    t.eq([all[0], uses.find("actives.slash") != null], ["autopilot_throw_spot", true],
         "stepped to throw, slashed later");
});

test("a bard with AP for a throw only throws rather than walks for a song to come", function (t) {
    local then = function () {
        ::Tales.equip(::Tales.byName("Torkel"), "scripts/items/tools/bard_horn");
        ::Tales.byName("Torkel").setActionPoints(4);
    };
    yield throwing(t, {Torkel = [0, 2], Bertel = [7, 1], Wendel = [7, 3]}, [[3, 2]], 1,
        [], false, then);
    t.eq(picks(t)[0], "ai_attack_default", "threw");
});

// Reforged's Opportunist makes a throw free
test("a throw costing no AP doesn't break his turn", function (t) {
    local then = function () {
        local skill = ::Tales.byName("Torkel").getSkills().getSkillByID("actives.throw_javelin");
        skill.getActionPointCost <- @() 0;
    };
    yield throwing(t, {Torkel = [1, 2], Bertel = [4, 2], Wendel = [4, 4]}, [[5, 2]], 1,
        [], false, then);
    t.eq(picks(t).slice(0, 2), ["autopilot_throw_spot", "ai_attack_default"], "stepped, threw");
});

// Rooted, as he'd step to throw otherwise
test("with foes out of range keeps his javelins in hand behind the line", function (t) {
    local then = @() ::Tales.byName("Torkel").getSkills().add(
        ::new("scripts/skills/effects/rooted_effect"));
    yield throwing(t, {Torkel = [0, 2], Bertel = [1, 1], Wendel = [1, 3]}, [[7, 2]], 1,
        ["scripts/items/weapons/arming_sword"], false, then);
    t.eq(picks(t).filter(@(_, what) what == "ai_switchto_melee"), [], "no sword drawn");
});
