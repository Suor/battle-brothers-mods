// mode: campaign seed=bbtest-battle fresh=1
// matrix: vanilla, reforged, legends-19, legends-20
// mods: mod_autopilot_new@dev stdlib@dev
//       reforged: mod_reforged
//       19: mod_legends~=19.4
//       20: mod_legends

// The dead get up in a second. AI sees them as foes from its start, nobody acts till its end.

local function flatTiles(_n) {
    local size = ::Tactical.getMapSize(), S = ::Const.Direction.S, tiles = [];
    for (local x = 2; x < size.X - 2; x += 2) for (local y = 2; y < size.Y - 2; y += 2) {
        local tile = ::Tactical.getTileSquare(x, y);
        if (!tile.IsEmpty || !tile.IsVisibleForPlayer || !tile.hasNextTile(S)) continue;
        local south = tile.getNextTile(S);
        if (!south.IsDiscovered || tile.Level > south.Level) continue;
        tiles.push(tile);
        if (tiles.len() == _n) return tiles;
    }
    throw "no room for " + _n;
}
local rising = @(_e) _e.m.IsRaising && ::Time.getVirtualTimeF() - _e.m.RenderAnimationStartTime
    < ::Const.Combat.ResurrectAnimationTime - 0.001;
local raised = @() ::Tactical.Entities.getInstancesOfFaction(::Const.Faction.PlayerAnimals)
    .filter(@(_, e) e.isAlive());

// Whom an AI knew as it began to think of its first action of this turn, who was up as it acted
local function watch(_e, _seen) {
    // One seen by the player waits for 0.9 s before he acts, most of a rise
    _e.isHiddenToPlayer <- @() true;
    local agent = _e.getAIAgent(), evaluate = agent.evaluate;
    agent.evaluate <- function (_entity) {
        if (!("up" in _seen) && this.m.NextBehaviorToEvaluate == -3) {
            local ids = {};
            foreach (o in this.getStrategy().getKnownOpponents()) ids[o.Actor.getID()] <- true;
            _seen.known <- raised().filter(@(_, r) r.getID() in ids).len();
        }
        return evaluate.call(this, _entity);
    };
    foreach (b in agent.m.Behaviors) {
        local execute = b.execute;
        b.execute <- function (_entity) {
            if (!("up" in _seen)) _seen.up <- raised().filter(@(_, r) !rising(r)).len();
            return execute.call(this, _entity);
        };
    }
}

// The next to act is a foe, one of ours is raised with no camera on him, as a necromancer does
local function raiseBeforeFoe(_seen, _stuck) {
    local bar = ::Tactical.TurnSequenceBar, all = bar.m.CurrentEntities;
    if (all.len() < 2 || all[1].isPlayerControlled()) {
        if (!bar.m.IsLocked) bar.onNextTurnButtonPressed();
        return false;
    }
    watch(all[1], _seen);
    local e = ::Tales.spawn("scripts/entity/tactical/enemies/zombie", flatTiles(1)[0],
        ::Const.Faction.PlayerAnimals);
    // The original ends a rise as it draws him, which it doesn't off the screen
    if (_stuck) e.onRender <- @() null;
    e.riseFromGround();
    bar.initNextTurn();
}
local function battle(_seen, _step) {
    ::Tales.toughen(null, true);
    return {entities = [::Tales.unit("Zombie", "enemies/zombie")], faction = "Zombies",
        player = ::Tales.scripted(_step, @() ::Tales.hostiles()[0], @() "up" in _seen)};
}

local function beforeFoe(_seen, _stuck) {
    return battle(_seen, @() raiseBeforeFoe(_seen, _stuck));
}

test("a foe sees one raised before its turn and lets him get up", function (t) {
    local seen = t.state.seen <- {};
    yield t.battle(beforeFoe(seen, false));
    t.eq(seen, {known = 1, up = 1});
});

test("nobody waits longer for one raised off the screen", function (t) {
    // Legends 19: a turn over before its portrait is loaded breaks the page's timer
    t.expectErrors("entityImage.data('placeholder').velocity");
    local seen = t.state.seen <- {};
    yield t.battle(beforeFoe(seen, true));
    t.eq(seen, {known = 1, up = 1});
});

// Three die to rise as the next round starts, the foe acts first in it. The camera shows them one
// by one, here slower than the game counts to wait for it
local function dieBeforeRound(_seen) {
    return battle(_seen, function () {
        local foe = ::Tales.hostiles()[0];
        foe.getBaseProperties().Initiative = 1000;
        foe.getSkills().update();
        foreach (tile in flatTiles(3)) {
            local e = ::Tales.spawn("scripts/entity/tactical/enemies/zombie", tile,
                ::Const.Faction.PlayerAnimals);
            e.m.ResurrectionChance = 0;  // or he may rise by himself too
            e.kill();
            ::Time.scheduleEvent(::TimeUnit.Rounds, 1, ::Tactical.Entities.resurrect,
                tile.Properties.get("Corpse"));
        }
        local camera = ::Tactical.CameraDirector.get(), show = camera.addMoveToTileEvent;
        camera.addMoveToTileEvent <- function (...) {
            vargv.insert(0, this);
            show.acall(vargv);
            this.m.Events.top().CallbackDelay += 1000;
        }
        local round = ::Time.getRound(), start = foe.onTurnStart;
        foe.onTurnStart <- function () {
            if (::Time.getRound() > round && !("up" in _seen)) watch(foe, _seen);
            start.call(this);
        };
    });
}

test("the first of a round acts once all have got up", function (t) {
    local seen = t.state.seen <- {};
    yield t.battle(dieBeforeRound(seen));
    t.eq(seen, {known = 3, up = 3});
});

local function inPlayersTurn(_seen, _st) {
    return battle(_seen, function () {
        local ts = ::Tactical.State;
        if (!("e" in _st)) {
            if (ts.isInputLocked()) return false;
            _st.e <- ::Tales.spawn("scripts/entity/tactical/enemies/zombie", flatTiles(1)[0],
                ::Const.Faction.PlayerAnimals);
            _st.e.riseFromGround();
            _seen.attackable <- _st.e.isAttackable();
            _seen.locked <- ts.isInputLocked();
            local bar = ::Tactical.TurnSequenceBar, id = bar.getActiveEntity().getID();
            bar.onWaitTurnButtonPressed();
            bar.onNextTurnButtonPressed();
            _seen.his <- !bar.m.IsLocked && bar.getActiveEntity().getID() == id;
        }
        if (ts.isInputLocked()) return false;
        _seen.up <- !rising(_st.e);
    });
}

test("the player waits for one raised in his turn", function (t) {
    local seen = t.state.seen <- {};
    yield t.battle(inPlayersTurn(seen, {}));
    t.eq(seen, {attackable = true, his = true, locked = true, up = true});
});
