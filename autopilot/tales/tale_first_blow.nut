// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_autopilot_new@dev mod_ap_probe stdlib@dev
// include: lib/helpers.nut

// Bros don't end a walk under the foes' first blow, and shoot whom they can hit.

// A clear level row of tiles easy to walk, _len long
local function row(_len) {
    local costs = ::Tales.byName("Bertel").getActionPointCosts();
    for (local y = 6; y < 26; y++)
        for (local x = 6; x < 28 - _len; x++) {
            local tiles = [];
            for (local i = 0; i < _len; i++) tiles.push(::Tactical.getTileSquare(x + i, y));
            if (tiles.filter(@(_, t) !t.IsEmpty
                || t.Type == ::Const.Tactical.TerrainType.Impassable
                || costs[t.Type] > 2).len() > 0) continue;
            foreach (tile in tiles) tile.Level = 0;
            return tiles;
        }
    throw "no clear row";
}
// One killed before he lands crashes the game, and his tile is the new one already in flight
local placed = @(_e, t) !::Tactical.getNavigator().IsTravelling && t.state.spots
    .filter(@(_, s) s[0].getTile().ID != s[1].ID).len() == 0;
local function sturdy(_foe) {
    _foe.getBaseProperties().Hitpoints += 1000;
    _foe.getSkills().update();
    _foe.setHitpoints(_foe.getHitpointsMax());
}
// Bertel alone against thugs in a row, the first _dist tiles away, _then(foe) before the start.
// One thug would hold his ground, three come.
local function duel(t, _dist, _foes, _rounds, _then = @(_f) null) {
    // Waiting for bandits he goes a step at most, here two are needed
    ::Autopilot.Orders.Against.bandit <- null;
    ::Tales.toughen(null, true);
    ::APT.probeReset();
    ::Tales.equip(::Tales.byName("Bertel"), "scripts/items/weapons/arming_sword");
    ::Tales.byName("Torkel").setPlaceInFormation(18);
    ::Tales.byName("Wendel").setPlaceInFormation(19);
    local p = t.state.p <- ::APT.pilot({
        before = [function (_e, t) {
            local tiles = row(_dist + _foes), nav = ::Tactical.getNavigator();
            t.state.spots <- [[::Tales.byName("Bertel"), tiles[0]]];
            foreach (i, foe in ::Tales.hostiles()) {
                sturdy(foe);
                _then(foe);
                t.state.spots.push([foe, tiles[_dist + i]]);
            }
            foreach (s in t.state.spots) nav.teleport(s[0], s[1], null, null, false);
        }, function (_e, t) {
            if (!placed(_e, t)) return false;
            ::APT.probeReset();
        }],
        each = function (_st, t) {
            if (::Time.getRound() > _rounds) ::Tales.killAll();
        }});
    return t.battle({entities = ::Tales.thugs(_foes), player = p.fn, maxFrames = 30000,
        terrain = "tactical.plains"});
}
// Misses too: use() tells of a hit
local attacks = @() ::APProbe.uses.filter(@(_, u) u.target != null && u.target != u.who)
    .map(@(u) u.who);

test("lets quicker foes come and strikes first", {needs = ["map"]}, function (t) {
    yield duel(t, 4, 3, 2, function (_foe) {
        _foe.getBaseProperties().Initiative += 200;
        _foe.getSkills().update();
    });
    t.probe("Bertel", ::APT.autoBehaviors("Bertel").map(@(b) [b.round, b.what]));
    local who = attacks();
    t.probe("attacks", who);
    t.eq(t.state.p.st.stuck, [], "no stuck turn");
    t.eq(who.len() > 0 ? who[0] : null, "Bertel", "the first blow");
});

test("goes for a foe who doesn't come", {needs = ["map"]}, function (t) {
    yield duel(t, 6, 1, 5, @(f) f.getSkills().add(::new("scripts/skills/effects/rooted_effect")));
    local rounds = ::APProbe.uses.filter(@(_, u) u.who == "Bertel" && u.target != null)
        .map(@(u) u.round);
    t.probe("Bertel's attacks", rounds);
    t.eq(rounds.len() > 0 && rounds[0] <= 4, true, "strikes by the 4th round");
});

test("an archer shoots whom he can hit", {needs = ["map"]}, function (t) {
    ::Tales.toughen(null, true);
    ::APT.probeReset();
    foreach (name in ["Bertel", "Wendel"]) ::APT.noWalk(::Tales.byName(name));
    local torkel = ::Tales.byName("Torkel");
    ::Tales.equip(torkel, "scripts/items/weapons/hunting_bow");
    ::Tales.equip(torkel, "scripts/items/ammo/quiver_of_arrows");
    ::APT.clearBag(torkel);
    local p = ::APT.pilot({
        before = [function (_e, t) {
            local tiles = row(7), nav = ::Tactical.getNavigator(), foes = ::Tales.hostiles();
            t.state.spots <- [[::Tales.byName("Torkel"), tiles[0]], [foes[0], tiles[6]],
                [foes[1], tiles[4]]];
            foreach (f in foes) {
                f.getSkills().add(::new("scripts/skills/effects/rooted_effect"));
            }
            // Almost dead and bare, but there is hardly a way to hit him
            foreach (slot in [::Const.ItemSlot.Head, ::Const.ItemSlot.Body]) {
                local item = foes[0].getItems().getItemAtSlot(slot);
                if (item != null) foes[0].getItems().unequip(item);
            }
            foes[0].getBaseProperties().RangedDefense += 90;
            foes[0].getSkills().update();
            foes[0].setHitpoints(25);
            foes[0].setName("Hard");
            foes[1].setName("Easy");
            foreach (s in t.state.spots) nav.teleport(s[0], s[1], null, null, false);
        }, placed],
        each = function (_st, t) {
            if (!("chances" in t.state)) {
                local shot = ::Tales.byName("Torkel").getSkills()
                    .getSkillByID("actives.quick_shot");
                t.state.chances <- ::Tales.hostiles()
                    .map(@(f) [f.getName(), shot.getHitchance(f)]);
                t.probe("chances", t.state.chances);
            }
            if (::Time.getRound() > 3) ::Tales.killAll();
        }});
    yield t.battle({entities = ::Tales.thugs(2), player = p.fn, maxFrames = 30000,
        terrain = "tactical.plains"});
    local shots = ::APProbe.uses.filter(@(_, u) u.who == "Torkel" && u.target != null)
        .map(@(u) u.target);
    t.probe("shots", shots);
    t.eq(shots.len() > 0 ? shots[0] : null, "Easy", "whom he shoots first");
});

test("an archer doesn't shoot over a bro", {needs = ["map"]}, function (t) {
    local torkel = ::Tales.byName("Torkel");
    ::Tales.equip(torkel, "scripts/items/weapons/hunting_bow");
    ::Tales.equip(torkel, "scripts/items/ammo/quiver_of_arrows");
    local p = ::APT.pilot({before = [function (_e, t) {
        local tiles = row(11), nav = ::Tactical.getNavigator(), foes = ::Tales.hostiles();
        // Easier to kill, but Bertel is in the line of fire
        foes[0].setName("Behind");
        foes[0].setHitpoints(10);
        foes[1].setName("Open");
        t.state.spots <- [[::Tales.byName("Torkel"), tiles[5]], [foes[0], tiles[0]],
            [::Tales.byName("Bertel"), tiles[1]], [foes[1], tiles[10]]];
        foreach (s in t.state.spots) nav.teleport(s[0], s[1], null, null, false);
    }, function (_e, t) {
        // The chance to hit counts only a seen tile as an obstacle
        if (!placed(_e, t) || !t.state.spots[2][1].IsVisibleForPlayer) return false;
        local torkel = ::Tales.byName("Torkel");
        torkel.enableAIControl();
        local shot = torkel.getSkills().getSkillByID("actives.quick_shot");
        local bow = torkel.getAIAgent().getBehavior(::Const.AI.Behavior.ID.AttackBow);
        local pick = function (_foes) {
            bow.m.TargetTile = null;
            bow.selectBestTargetAndSkill(torkel,
                _foes.map(@(f) {Actor = ::WeakTableRef(f)}), [shot]);
            return bow.m.TargetTile == null ? null : bow.m.TargetTile.getEntity().getName();
        }
        local foes = ::Tales.hostiles();
        t.probe("chances", foes.map(@(f) [f.getName(), shot.getHitchance(f)]));
        t.state.picks <- [pick(foes), pick([foes[1]]), pick([foes[0]])];
        torkel.cancelAIControl();
    }], each = function (_st, t) { if ("picks" in t.state) ::Tales.killAll(); }});
    yield t.battle({entities = ::Tales.thugs(2), player = p.fn, maxFrames = 30000,
        terrain = "tactical.plains"});
    t.eq(t.state.picks, ["Open", "Open", null], "whom he shoots: both there, Open, Behind");
});
