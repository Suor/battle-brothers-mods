// mode: campaign seed=bbtest-battle fresh=1
// matrix: vanilla, reforged
// mods: mod_autopilot_new@dev mod_ap_probe stdlib@dev
//       reforged: mod_reforged
// include: lib/helpers.nut

// Wendel with a pike, a spot 2 tiles off and 3 foes rooted around it, so that each way there goes
// through their zones of control, where he may not step. Two of them he reaches from his place.

local function around(_tile, _dist) {
    local res = [];
    for (local x = 0; x < 32; x++)
        for (local y = 0; y < 32; y++) {
            local tile = ::Tactical.getTileSquare(x, y);
            if (tile.getDistanceTo(_tile) <= _dist) res.push(tile);
        }
    return res;
}
local function spotAmongFoes(_bro, _foes) {
    local nav = ::Tactical.getNavigator(), spot = null;
    for (local x = 8; spot == null && x < 24; x++)
        for (local y = 8; spot == null && y < 24; y++) {
            local tile = ::Tactical.getTileSquare(x, y);
            local other = around(tile, 3).filter(@(_, a) !a.IsEmpty || a.Type != tile.Type);
            if (other.len() == 0) spot = tile;
        }
    foreach (a in around(spot, 5)) a.Level = 0;
    local home = spot.getNextTile(4).getNextTile(5);
    nav.teleport(_bro, home, null, null, false);
    local spots = [home.getNextTile(1).getNextTile(0), home.getNextTile(2).getNextTile(3),
        spot.getNextTile(1).getNextTile(2)];
    foreach (i, tile in spots) {
        nav.teleport(_foes[i], tile, null, null, false);
        _foes[i].getSkills().add(::new("scripts/skills/effects/rooted_effect"));
    }
    return spot;
}

// How many steps Wendel plans in round 1 and how many blows he strikes; _setup(foes) before he
// starts, _spoil(step behavior, spot) once he is on AI
local function fight(t, _setup, _spoil = null) {
    ::Tales.toughen(null, true);
    ::APT.probeReset();
    local restore = ::Tales.tolerateRfAI(), wendel = ::Tales.byName("Wendel");
    ::Tales.equip(wendel, "scripts/items/weapons/pike");
    wendel.getItems().unequip(wendel.getItems().getItemAtSlot(::Const.ItemSlot.Offhand));
    foreach (bro in t.roster()) if (bro != wendel) bro.m._isIgnored <- true;
    local stats = wendel.getBaseProperties(), at = {ready = false};
    stats.Initiative = 300;
    // For 2 steps and a blow
    stats.ActionPoints = 10;
    local p = ::APT.pilot({
        before = function (_e, t) {
            local foes = ::Tales.hostiles();
            at.spot <- spotAmongFoes(_e, foes);
            _setup(foes);
        },
        each = function (_st, t) {
            if (!at.ready) {
                at.ready = true;
                local agent = wendel.getAIAgent(), id = ::Const.AI.Behavior.ID.AP_StepNHit;
                agent.getProperties().BehaviorMult[id] = 100.0;
                if (_spoil != null) _spoil(agent.getBehavior(id), at.spot);
            }
            if (::Time.getRound() > 1) ::Tales.killAll();
        }});
    local b = t.battle({entities = ::Tales.thugs(3), player = p.fn, maxFrames = 30000});
    local done = b.done;
    b.done = function () {
        done.call(this);
        restore();
        t.eq(p.st.stuck, [], "no stuck turn");
        local picks = ::APT.autoBehaviors("Wendel").filter(@(_, x) x.round == 1);
        t.state.steps <- picks.filter(@(_, x) x.what == "autopilot_step_n_hit").len();
        t.state.blows <- ::APT.autoUses("Wendel")
            .filter(@(_, x) x.round == 1 && x.what == "actives.impale").len();
        t.probe("picks", ::Tales.uniq(picks.map(@(x) x.what), true));
    };
    return b;
}

test("the only tile to strike from is behind foes' zones of control: no step there", function (t) {
    yield fight(t, function (_foes) {
        foreach (foe in _foes.slice(0, 2)) foe.m.IsAttackable = false;
    });
    t.eq(t.state.steps, 0, "steps planned");
});

test("the way is lost between the plan and the walk: he strikes instead", function (t) {
    yield fight(t, @(_foes) null, function (b, _spot) {
        local execute = b.onExecute;
        b.onExecute <- function (_entity) {
            if (this.m.IsFirstExecuted) this.m.TargetTile = _spot;
            return execute.call(this, _entity);
        };
    });
    t.eq([t.state.steps, t.state.blows], [1, 1], "steps tried, blows");
});
