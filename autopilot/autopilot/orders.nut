local mod = ::Hooks.getMod("mod_autopilot_new");

// Where neither heights nor woods stand between us and foes
local Level = ["tactical.plains" "tactical.swamp" "tactical.steppe" "tactical.tundra"
    "tactical.snow" "tactical.desert" "tactical.oasis"];

// The whole company as one: waits for foes who come, so they spend their turns on the walk
::Autopilot.Orders <- {
    // What to do when most foes are of a kind, null - nothing.
    // form: "line" - fall back and form up, "stay" - wait where the battle starts
    // patience: rounds in a row foes don't come before the order is off
    // outshot: is it for foes with more shooters than us too
    // land: where, null - everywhere
    // With Legends nothing holds men on their places, it has an evaluation of walks of its own
    Against = "EngageMelee" in ::Autopilot ? {
        skeleton = {form = "line", patience = 2, outshot = false, land = null}
        bandit = {form = "stay", patience = 0, outshot = true,
            land = Level}
        orc = {form = "stay", patience = 2, outshot = false, land = null}
    } : {}
    Back = 2              // tiles to fall back
    Radius = 2            // how far from there to look for a better place
    MaxRounds = 6
    Hold = 1              // rounds those who stay keep their places once the lines met
    Step = 1              // how far they go from there for a blow
    Spear = true          // they raise a spearwall while waiting
}
// Kinds with no class of their own, by how its classes' names begin: rf_zombie_orc_* aren't orcs
local Kinds = {orc = ["orc_"], bandit = ["bandit_" "rf_bandit_"]};

// In tiles, neighbours are 1 apart. Tile.Pos won't do: it is flattened and moved by the level
local function pos(_tile) {
    local c = _tile.SquareCoords;
    return [c.X * 0.866, c.Y + (c.X % 2 == 0 ? 0.0 : 0.5)];
}
local function disc(_tile, _r) {
    local seen = {}, all = [_tile], front = [_tile];
    seen[_tile.ID] <- true;
    for (local i = 0; i < _r; i++) {
        local next = [];
        foreach (t in front) foreach (a in ::std.Tile.iterAdjacent(t))
            if (!(a.ID in seen)) { seen[a.ID] <- true; next.push(a); all.push(a); }
        front = next;
    }
    return all;
}
local function center(_tiles) {
    local x = 0.0, y = 0.0;
    foreach (t in _tiles) { local p = pos(t); x += p[0]; y += p[1]; }
    return [x / _tiles.len(), y / _tiles.len()];
}
local ours = @() ::Tactical.Entities.getInstancesOfFaction(::Const.Faction.Player)
    .filter(@(_, b) b.isAlive() && b.isPlacedOnMap());
local free = @(_t) _t.IsEmpty
    || _t.IsOccupiedByActor && _t.getEntity().getFaction() == ::Const.Faction.Player;

// 0 - the front, 1 - strikes over it, 2 - shoots
local function role(_bro) {
    local mode = "_autopilot" in _bro.m ? _bro.m._autopilot : null;
    if (mode != null && mode.ranged && !mode.throwing) return 2;
    return _bro.getIdealRange() == 1 || mode != null && mode.throwing ? 0 : 1;
}

// A tile for each by bro's id, null when there is no room
local function findPlaces() {
    local O = ::Autopilot.Orders, bros = ours();
    local foes = ::Tactical.Entities.getAllHostilesAsArray().filter(@(_, f) f.isPlacedOnMap());
    if (bros.len() < 3 || foes.len() == 0) return null;
    local from = center(bros.map(@(b) b.getTile())), to = center(foes.map(@(f) f.getTile()));
    // Rows are straight when they face one of 12 directions
    local step = PI / 6, k = floor(atan2(to[1] - from[1], to[0] - from[0]) / step + 0.5);
    local dx = cos(k * step), dy = sin(k * step);
    local width = k.tointeger() % 2 == 0 ? 0.866 : 1.0;
    local home = null, best = null, hx = from[0] - dx * O.Back, hy = from[1] - dy * O.Back;
    foreach (t in disc(bros[0].getTile(), 9)) {
        local p = pos(t), d = pow(p[0] - hx, 2) + pow(p[1] - hy, 2);
        if (best == null || d < best) { best = d; home = t; }
    }
    local groups = [[], [], []];
    foreach (b in bros) groups[role(b)].push(b);

    // Tiles of the front and of those behind for a line with its middle at _c, how wide it is
    local function lineAt(_c) {
        local c = pos(_c), rows = [[], [], []], n = groups[0].len();
        foreach (t in disc(_c, 5)) {
            if (!free(t)) continue;
            local p = pos(t), x = p[0] - c[0], y = p[1] - c[1];
            local depth = -(x * dx + y * dy) / width + 0.5;
            if (depth < 0 || depth >= 3) continue;
            rows[floor(depth).tointeger()].push([::Math.absf(-x * dy + y * dx), t]);
        }
        foreach (r in rows) r.sort(@(a, b) a[0] <=> b[0]);
        local behind = clone rows[1];
        behind.extend(rows[2]);
        if (rows[0].len() < n || behind.len() < bros.len() - n) return null;
        return {
            front = rows[0].slice(0, n).map(@(r) r[1])
            behind = behind.slice(0, bros.len() - n).map(@(r) r[1])
            width = n == 0 ? 0 : rows[0][n - 1][0]
        };
    }
    local line = null, topScore = 0;
    // A place too near the middle is one where foes catch us still forming up
    local gap = (to[0] - from[0]) * dx + (to[1] - from[1]) * dy;
    local ahead = ::Math.maxf(0.0, gap / 2 - 3);
    foreach (c in disc(home, O.Radius)) {
        local p = pos(c);
        if ((p[0] - from[0]) * dx + (p[1] - from[1]) * dy > ahead + 0.5) continue;
        local l = lineAt(c);
        if (l == null) continue;
        local score = -0.5 * home.getDistanceTo(c);
        foreach (t in l.front) if (t.IsBadTerrain) score -= 1.0;
        // Gaps make the line wider
        score -= 1.5 * (l.width - l.front.len() * 0.5);
        if (line == null || score > topScore) { line = l; topScore = score; }
    }
    if (line == null) return null;

    local places = {};
    local function assign(_bros, _tiles) {
        local pairs = [], taken = {};
        foreach (b in _bros) foreach (t in _tiles)
            pairs.push([b.getTile().getDistanceTo(t), b.getID(), t]);
        pairs.sort(@(x, y) x[0] <=> y[0] || x[1] <=> y[1] || x[2].ID <=> y[2].ID);
        foreach (p in pairs) if (!(p[1] in places) && !(p[2].ID in taken)) {
            places[p[1]] <- p[2];
            taken[p[2].ID] <- true;
        }
    }
    assign(groups[0], line.front);
    // Pikes nearer to the middle
    assign(groups[1], line.behind.slice(0, groups[1].len()));
    assign(groups[2], line.behind.slice(groups[1].len()));
    // On a height we wait where we are
    local rise = 0;
    foreach (b in groups[0]) rise += places[b.getID()].Level - b.getTile().Level;
    if (rise < 0) foreach (b in bros) places[b.getID()] = b.getTile();
    return places;
}

local function rowFor(_foes) {
    local land = ::Tactical.State.getStrategicProperties().TerrainTemplate;
    foreach (kind, row in ::Autopilot.Orders.Against) {
        if (row == null || row.land != null && row.land.find(land) == null) continue;
        local isOne = kind in Kinds
            ? @(_, f) ::std.Array.any(Kinds[kind], @(name) f.ClassName.find(name) == 0)
            : @(_, f) ::std.Util.isKindOf(f, kind);
        if (_foes.filter(isOne).len() * 2 > _foes.len()) return row;
    }
    return null;
}
local function startPlaces() {
    local places = {};
    foreach (b in ours()) places[b.getID()] <- b.getTile();
    return places;
}
// Foes with more shooters aren't waited for, unless the order is to wait for such too
::Autopilot.isOutshot <- function (_ours, _foes) {
    local order = ::std.Table.get(::Tactical.State.m, "autopilot_Order");
    if (order != null && order.row != null && order.row.outshot) return false;
    local shooters = @(_list) _list.filter(@(_, e) e.isArmedWithRangedWeapon()).len();
    return shooters(_foes) > shooters(_ours);
}
// Foes who attacked us come, though their strategy says otherwise till their first turn
local function foesCome(_foes) {
    if (::Time.getRound() <= 1) foreach (f in _foes)
        if (::Tactical.Entities.getStrategy(f.getFaction()).m.IsAttackingOnWorldmap) return true;
    return ::Autopilot.foesCome();
}
// Foes in a camp sit it out, a necromancer raises the dead meanwhile
local function isWaitBad(_foes) {
    return ::std.Array.any(_foes, @(f) f.getType() == ::Const.EntityType.Necromancer
        || ::Tactical.Entities.getStrategy(f.getFaction()).isDefendingCamp());
}

// The tile he is to wait for foes on, null when he is on his own. The order is given once a battle
::Autopilot.placeOf <- function (_bro) {
    local O = ::Autopilot.Orders, state = ::Tactical.State.m, round = ::Time.getRound();
    local bros = ours();
    // No order to a part of the company while the player leads the rest
    local led = O.Against.len() > 0 && !::std.Array.any(bros,
        @(b) ::std.Util.isKindOf(b, "player") && !::Autopilot.isUnderAIControl(b));
    if (!("autopilot_Order" in state)) {
        if (!led) return null;
        local foes = ::Tactical.Entities.getAllHostilesAsArray();
        // Autopilot may take over amid a fight, who stands idle then leaves others alone in it
        local row = ::std.Array.any(bros, @(b) ::Autopilot.isEngaged(b)) ? null : rowFor(foes);
        local form = row == null ? null : row.form;
        local places = form == "line" ? findPlaces() : form == "stay" ? startPlaces() : null;
        state.autopilot_Order <- {active = places != null, stays = form == "stay", row = row,
            places = places, since = round, came = round, met = null};
    }
    local order = state.autopilot_Order;
    if (!order.active) return null;
    local foes = ::Tactical.Entities.getAllHostilesAsArray();
    local come = foesCome(foes);
    if (come) order.came = round;
    if (order.met == null && ::std.Array.any(bros, @(b) ::Autopilot.isEngaged(b)))
        order.met = round;
    order.off <- !led ? "the player leads" : round - order.since >= O.MaxRounds ? "late"
        : order.met != null ? (order.stays && round - order.met < O.Hold ? null : "met")
        : !come && round - order.came >= order.row.patience ? "foes stay"
        : ::Autopilot.isOutshot(bros, foes) ? "outshot"
        : isWaitBad(foes) ? "waiting is bad" : null;
    order.active = order.off == null;
    return order.active && _bro.getID() in order.places ? order.places[_bro.getID()] : null;
}
::Autopilot.cancelOrder <- function () {
    if (!("autopilot_Order" in ::Tactical.State.m)) return;
    ::Tactical.State.m.autopilot_Order.active = false;
    ::Tactical.State.m.autopilot_Order.off <- "cancelled";
}

// He goes nowhere but to his place, a walk to strike from it stays
if ("EngageMelee" in ::Autopilot) ::Autopilot.EngageMelee.Chosen.push(["order", function (c, t, w) {
    if (w.useSkill || w.waitBefore) return false;
    local place = ::Autopilot.placeOf(c.e), end = w.path.End;
    if (place == null) return false;
    local swing = ::Autopilot.cheapestSwing(c.e);
    local step = ::Tactical.State.m.autopilot_Order.stays ? ::Autopilot.Orders.Step : 0;
    if (place.getDistanceTo(end) <= step
        && swing != null && c.ap - w.path.ActionPointsRequired >= swing
        && ::std.Array.any(c.foes, @(o) !o.Actor.isNull() && o.Actor.isAlive()
            && o.Actor.isPlacedOnMap() && o.Actor.getTile().getDistanceTo(end) <= c.reach))
        return false;
    if (c.e.isAbleToWait() && !::Autopilot.isEngaged(c.e)
        && ::Tactical.TurnSequenceBar.isOpponentStillToAct(c.e))
        w.waitBefore = true;
    else w.off = true;
    return true;
}]);

// The game's AI raises a wall only when it defends
mod.hook("scripts/ai/tactical/behaviors/ai_defend_spearwall", function (q) {
    q.onEvaluate = @(__original) function (_entity) {
        local order = ::std.Table.get(::Tactical.State.m, "autopilot_Order");
        if (!::Autopilot.Orders.Spear || order == null || !order.stays
            || !("_autopilot" in _entity.m)) return __original(_entity);
        local engage = this.getAgent().getBehavior(::Const.AI.Behavior.ID.EngageMelee);
        if (engage != null && engage.getScore() > 0 && !engage.m.IsWaitingBeforeMove) return 0;
        local strategy = this.getStrategy(), was = strategy.m.IsDefending;
        strategy.m.IsDefending = true;
        local score = __original(_entity);
        strategy.m.IsDefending = was;
        return score;
    }
});
