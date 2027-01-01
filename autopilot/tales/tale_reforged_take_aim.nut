// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_reforged mod_autopilot_new@dev mod_ap_probe stdlib@dev
// include: lib/helpers.nut

// Take Aim of Reforged right before a shot. Torkel has a light crossbow, the thug stands 3 tiles off
// in a line, Wendel beside the thug on the way or not. Torkel is rooted: free to walk he goes round
// what is in the way.

local Aim = "actives.rf_take_aim", Shoot = "actives.shoot_bolt", Reload = "actives.reload_bolt";

local function line(_dir) {
    for (local x = 6; x < 26; x++) for (local y = 6; y < 26; y++) {
        local first = ::Tactical.getTileSquare(x, y), all = [first], good = true;
        for (local i = 0; i < 3; i++) all.push(all.top().getNextTile(_dir));
        foreach (tile in all) for (local i = 0; i < 6; i++)
            if (!tile.IsEmpty || !tile.getNextTile(i).IsEmpty) good = false;
        if (!good) continue;
        foreach (tile in all) tile.Level = first.Level;
        return all;
    }
}
// Skills Torkel used in round 1, but the end of turn Recover try
local function shoots(t, _blocked, _expect, _ap = 9) {
    ::Tales.toughen(null, true);
    ::APT.probeReset();
    local torkel = ::Tales.byName("Torkel");
    foreach (bro in t.roster()) if (bro != torkel) bro.m._isIgnored <- true;
    torkel.getSkills().add(::new("scripts/skills/perks/perk_mastery_crossbow"));
    torkel.getBaseProperties().Initiative = 300;
    torkel.getBaseProperties().ActionPoints = _ap;
    local p = ::APT.pilot({
        before = function (_e, t) {
            local thug = ::Tales.hostiles()[0], all = line(::Const.Direction.N);
            local put = @(_who, _tile)
                ::Tactical.getNavigator().teleport(_who, _tile, null, null, false);
            thug.getBaseProperties().Hitpoints += 300;
            thug.getBaseProperties().ActionPoints = 0;
            thug.getSkills().update();
            thug.setHitpoints(thug.getHitpointsMax());
            put(torkel, all[0]);
            put(thug, all[3]);
            if (_blocked) put(::Tales.byName("Wendel"), all[2]);
            torkel.getSkills().add(::new("scripts/skills/effects/rooted_effect"));
        },
        each = function (_st, t) {
            if (::Time.getRound() > 1) ::Tales.killAll();
        }});
    local b = t.battle({entities = ::Tales.thugs(1), player = p.fn, maxFrames = 30000});
    local done = b.done;
    b.done = function () {
        done.call(this);
        t.eq(p.st.stuck, [], "no stuck turn");
        // A shot which missed is not "ok", so no ::APT.autoUses()
        t.eq(::APProbe.uses.filter(@(_, u) u.who == "Torkel" && u.round == 1
            && u.what != "actives.recover").map(@(u) u.what), _expect, "skills in round 1");
    };
    return b;
}

test("with a friend in the way", function (t) {
    yield shoots(t, true, [Aim, Shoot, Reload]);
});
test("not for a clear shot", function (t) {
    yield shoots(t, false, [Shoot, Reload]);
});
test("not without AP for the shot after it, nor a shot through a friend then", function (t) {
    yield shoots(t, true, [], 4);
});
test("the weight switches it off", function (t) {
    ::Autopilot.Weights.aim <- 0;
    yield shoots(t, true, []);
});
