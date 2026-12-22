// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_autopilot_new@dev mod_ap_probe stdlib@dev
// include: lib/helpers.nut

// A bro on AI gets the behaviors using his skills, whichever monster's or mage's they are.

// Behaviors _bro gets on AI with _skills on top of those he gets without
local function gains(_bro, _skills) {
    local had = {}, name = {};
    foreach (n, id in ::Const.AI.Behavior.ID) name[id] <- n;
    _bro.enableAIControl();
    foreach (b in _bro.getAIAgent().m.Behaviors) had[b.getID()] <- true;
    _bro.cancelAIControl();
    foreach (s in _skills) _bro.getSkills().add(::new("scripts/skills/actives/" + s));
    _bro.enableAIControl();
    local ret = _bro.getAIAgent().m.Behaviors.filter(@(_, b) !(b.getID() in had))
        .map(@(b) name[b.getID()]);
    _bro.cancelAIControl();
    ret.sort();
    return ret;
}

test("skills his agent has no behavior for bring theirs", function (t) {
    t.eq(gains(::Tales.byName("Bertel"), ["sleep_skill", "gruesome_feast", "horror_skill",
                                          "merge_golem_skill"]),
         ["GruesomeFeast", "Horror", "Merge", "Sleep"], "Bertel's new behaviors");
});

test("a skill one of his behaviors uses already brings nothing", function (t) {
    t.eq(gains(::Tales.byName("Bertel"), ["charge", "lunge_skill"]), [], "Bertel's new behaviors");
});

test("bombs, nets, poisons go by their settings", function (t) {
    ::APT.setting("nets", false);
    ::APT.setting("bombs", false);
    ::APT.setting("poisons", false);
    t.eq(gains(::Tales.byName("Torkel"), ["throw_fire_bomb_skill", "throw_net",
                                          "crack_the_whip_skill"]),
         [], "Torkel's new behaviors");
});

// Torkel, an archer with Rotation, next to Bertel; a foe next to _held of them only.
// The behaviors Torkel chose over three rounds
local function rotates(_t, _held) {
    ::Tales.toughen(null, true);
    ::APT.probeReset();
    local torkel = ::Tales.byName("Torkel"), bertel = ::Tales.byName("Bertel");
    torkel.getSkills().add(::new("scripts/skills/perks/perk_rotation"));
    foreach (bro in _t.roster()) if (bro.getName() != "Torkel") bro.m._isIgnored <- true;
    local held = _held == "Torkel" ? torkel : bertel, free = _held == "Torkel" ? bertel : torkel;
    return ::APT.pilot({
        before = function (_e, t) {
            local nav = ::Tactical.getNavigator(), foe = ::Tales.hostiles()[0];
            foreach (x in [6, 10, 14, 18, 22])
                foreach (y in [6, 10, 14, 18, 22]) {
                    local tile = ::Tactical.getTileSquare(x, y), ring = [tile];
                    foreach (a in ::std.Tile.iterAdjacent(tile)) ring.push(a);
                    if (ring.len() < 7) continue;
                    local bad = ring.filter(@(_, r) !r.IsEmpty || r.Level != tile.Level);
                    if (bad.len() > 0) continue;
                    nav.teleport(held, tile, null, null, false);
                    nav.teleport(free, tile.getNextTile(0), null, null, false);
                    nav.teleport(foe, tile.getNextTile(3), null, null, false);
                    foe.getSkills().add(::new("scripts/skills/effects/rooted_effect"));
                    return;
                }
            throw "no flat place";
        },
        each = function (_st, t) {
            if (::Time.getRound() > 3) ::Tales.killAll();
        }});
}

test("an archer held by a foe rotates out with a melee bro", {needs = ["map"]}, function (t) {
    local p = rotates(t, "Torkel");
    yield t.battle({entities = ::Tales.thugs(1), player = p.fn, maxFrames = 30000});
    t.probe("picks", ::APT.autoBehaviors("Torkel").map(@(b) [b.round, b.what, b.scores]));
    t.ok(::APT.autoUses("Torkel").filter(@(_, u) u.what == "actives.rotation").len() > 0,
         "rotates");
});

test("an archer behind a melee bro held by a foe stays there", {needs = ["map"]}, function (t) {
    local p = rotates(t, "Bertel");
    yield t.battle({entities = ::Tales.thugs(1), player = p.fn, maxFrames = 30000});
    t.probe("picks", ::APT.autoBehaviors("Torkel").map(@(b) [b.round, b.what, b.scores]));
    t.eq(::APT.autoUses("Torkel").filter(@(_, u) u.what == "actives.rotation"), [], "rotations");
});
