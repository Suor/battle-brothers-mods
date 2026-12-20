// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_autopilot_new@dev mod_ap_probe stdlib@dev
// include: lib/helpers.nut

// A bro with no weapon in hand (Bertel alone, thugs rooted 6 tiles off) arms himself.

local function tilesAt(_home, _dist) {
    local tiles = [];
    for (local x = 0; x < 32; x++)
        for (local y = 0; y < 32; y++) {
            local tile = ::Tactical.getTileSquare(x, y);
            if (tile.IsEmpty && tile.getDistanceTo(_home) == _dist) tiles.push(tile);
        }
    return tiles;
}

// Bertel's main hand as it changes goes to t.state.main; _setup(bertel, home, a foe's tile) runs on the first player turn
local function unarmed(_t, _setup) {
    ::Tales.toughen(null, true);
    ::APT.probeReset();
    foreach (bro in _t.roster()) if (bro.getName() != "Bertel") bro.m._isIgnored <- true;
    local bertel = ::Tales.byName("Bertel"), main = _t.state.main <- [];
    ::APT.clearBag(bertel);
    _t.state.restore <- ::Tales.tolerateRfAI();
    local p = _t.state.p <- ::APT.pilot({
        before = function (_e, t) {
            local nav = ::Tactical.getNavigator(), home = bertel.getTile(), far = tilesAt(home, 6);
            foreach (i, h in ::Tales.hostiles()) {
                nav.teleport(h, far[i * 3], null, null, false);
                h.getSkills().add(::new("scripts/skills/effects/rooted_effect"));
            }
            _setup(bertel, home, far[0]);
        },
        each = function (_st, t) {
            if (::Time.getRound() > 3) { ::Tales.killAll(); return; }
            local item = bertel.getItems().getItemAtSlot(::Const.ItemSlot.Mainhand);
            local id = item == null ? null : item.getID();
            if (main.len() == 0 || main.top() != id) main.push(id);
        }});
    return _t.battle({entities = ::Tales.thugs(2), player = p.fn, maxFrames = 30000});
}

local function report(t) {
    t.state.restore();
    t.probe("picks", ::APT.autoBehaviors("Bertel").map(@(b) [b.round, b.what]));
    t.eq(t.state.main, [null, "weapon.woodcutters_axe"], "Bertel's main hand");
    t.eq(t.state.p.st.stuck, [], "no stuck turn");
}

test("his axe on the ground 2 tiles behind him: he walks over and picks it up",
     {needs = ["map"]}, function (t) {
    yield unarmed(t, function (_bro, _home, _foe) {
        local back = null;
        foreach (tile in tilesAt(_home, 2))
            if (back == null || tile.getDistanceTo(_foe) > back.getDistanceTo(_foe)) back = tile;
        _bro.getItems().getItemAtSlot(::Const.ItemSlot.Mainhand).drop(back);
    });
    report(t);
});

test("a knife next to him, his axe 2 tiles behind: he goes for the axe", function (t) {
    yield unarmed(t, function (_bro, _home, _foe) {
        // The cheapest walk of 2 tiles leaves him the AP to pick the axe up
        local back = null, side = null, backAP = 99;
        foreach (tile in tilesAt(_home, 2)) {
            local cost = ::Autopilot.walkCost(_bro, tile);
            if (cost != null && cost.IsComplete && cost.ActionPointsRequired < backAP) {
                back = tile;
                backAP = cost.ActionPointsRequired;
            }
        }
        foreach (tile in tilesAt(_home, 1))
            if (side == null || tile.getDistanceTo(_foe) < side.getDistanceTo(_foe)) side = tile;
        local items = _bro.getItems(), knife = ::new("scripts/items/weapons/knife");
        items.getItemAtSlot(::Const.ItemSlot.Mainhand).drop(back);
        items.addToBag(knife);
        knife.drop(side);
    });
    report(t);
});

test("his axe on the ground, Engage Melee zeroed: he stays unarmed", function (t) {
    yield unarmed(t, function (_bro, _home, _foe) {
        local back = null, enable = _bro.enableAIControl;
        _bro.enableAIControl <- function () {
            enable();
            local agent = this.getAIAgent(), onUpdate = agent.onUpdate;
            agent.onUpdate = function () {
                onUpdate();
                this.m.Properties.BehaviorMult[::Const.AI.Behavior.ID.EngageMelee] = 0.0;
            };
        };
        foreach (tile in tilesAt(_home, 2))
            if (back == null || tile.getDistanceTo(_foe) > back.getDistanceTo(_foe)) back = tile;
        _bro.getItems().getItemAtSlot(::Const.ItemSlot.Mainhand).drop(back);
    });
    t.state.restore();
    t.probe("picks", ::APT.autoBehaviors("Bertel").map(@(b) [b.round, b.what]));
    t.eq(t.state.main, [null], "Bertel's main hand");
    t.eq(t.state.p.st.stuck, [], "no stuck turn");
});

test("his axe in the bag: he draws it", function (t) {
    yield unarmed(t, function (_bro, _home, _foe) {
        local items = _bro.getItems(), axe = items.getItemAtSlot(::Const.ItemSlot.Mainhand);
        items.unequip(axe);
        items.addToBag(axe);
    });
    report(t);
});
