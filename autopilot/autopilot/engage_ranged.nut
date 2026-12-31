// Vanilla's ai_engage_ranged.selectBestTargetTile in parts, for our bros: a tile is scored by
// what can be shot from it and what covers it, then by the walk and the danger there.
// ::Autopilot.Weights switch parts off or weigh them.
local B = ::Const.AI.Behavior;

local Engage = ::Autopilot.EngageRanged <- {};

local function look(_b, _entity, _range, _lineOfFire) {
    local strategy = _b.getStrategy();
    return {
        b = _b, e = _entity, p = _b.getProperties()
        strategy = strategy, stats = strategy.getStats()
        weights = ::Autopilot.weightsFor(_entity)
        tile = _entity.getTile(), faction = _entity.getFaction(), skill = _b.m.Skill
        range = _range, lineOfFire = _lineOfFire
        vision = _entity.getCurrentProperties().getVision()
        center = null, radius = 0
        dangers = {}    // By foe and tile, what a path search gave
    };
}
local function searchRadius(_range) {
    return ::Math.min(12, ::Math.max(B.RangedEngageMinQueryRadius, _range));
}

// ---- Parts of a tile's score, each adds to t.TileScore ----
// Those before "cover" have to give something, or the tile is dropped

local Tile = Engage.Tile <- [];
local function part(_name, _func) { Tile.push([_name, _func]); }

part("polearms", function (c, t) {
    foreach (f in c.b.m.ValidTargets)
        if (t.Tile.getDistanceTo(f.Tile) <= f.Actor.getIdealRange()
            && !f.Actor.getCurrentProperties().IsStunned && f.Actor.isArmedWithMeleeWeapon())
            t.TileScore += B.RangedEngageInRangeOfPolearmBonus;
});
// Skills that hit an area know their best target themselves
local Areas = {
    ["actives.fire_handgonne"] = "AttackHandgonne",
    ["actives.miasma"] = "Miasma",
    ["actives.horror"] = "Horror"
};
part("targets", function (c, t) {
    local skill = c.skill, area = skill == null ? null : ::std.Table.get(Areas, skill.getID());
    if (area != null) t.TileScore += c.b.getAgent().getBehavior(B.ID[area])
        .selectBestTarget(t.Tile, c.e, skill) * B.RangedEngageTargetScoreMult;
    if (area != null || skill == null) return;
    local level = 0, n = 0;
    foreach (f in c.b.m.ValidTargets) {
        local high = c.lineOfFire ? ::Math.max(0, t.Tile.Level - f.Tile.Level) : 0;
        if (f.Tile.getDistanceTo(t.Tile) > c.range + high
            || !skill.onVerifyTarget(t.Tile, f.Tile)
            || c.lineOfFire && !t.Tile.hasLineOfSightTo(f.Tile, c.vision)) continue;
        level += f.Tile.Level;
        n++;
        local value = f.Score;
        local blocked = ::Const.Tactical.Common.getBlockedTiles(t.Tile, f.Tile, c.faction);
        if (blocked.len() != 0) value *= B.RangedEngageBlockedMult;
        foreach (tile in blocked) {
            if (!tile.IsOccupiedByActor || !tile.getEntity().isAlliedWith(c.e)) continue;
            value *= B.RangedEngageBlockedByAllyMult * (1.0 - c.p.TargetPriorityHittingAlliesMult);
            break;
        }
        t.TileScore += value * B.RangedEngageTargetScoreMult;
    }
    if (n > 0) t.Above = t.Tile.Level - level / n;
});
part("height", function (c, t) {
    if (t.Above > 0) t.TileScore += t.Above * B.RangedEngageLevelAdvantageMult;
});
part("cover", function (c, t) {
    if (c.stats.RangedAlliedVSEnemies > 3.0) return;
    local D = ::Const.Direction, D8 = ::Const.Direction8, dirs = [0, 0, 0, 0, 0, 0], n = 0;
    foreach (f in c.b.m.ValidTargets) {
        if (!f.IsRangedUnit) continue;
        local dist = f.Tile.getDistanceTo(t.Tile);
        if (dist > 10) continue;
        n++;
        local mult = 7.0 / dist, dir = t.Tile.getDirection8To(f.Tile);
        if (dir == D8.W) {
            dirs[D.NW] += 4 * mult;
            dirs[D.SW] += 4 * mult;
        } else if (dir == D8.E) {
            dirs[D.NE] += 4 * mult;
            dirs[D.SE] += 4 * mult;
        } else {
            dir = t.Tile.getDirectionTo(f.Tile);
            dirs[dir] += 4 * mult;
            dirs[dir > 0 ? dir - 1 : 5] += 3 * mult;
            dirs[dir < 5 ? dir + 1 : 0] += 3 * mult;
        }
    }
    if (n == 0) return;
    local protect = B.ID.Protect;
    for (local i = 0; i < 6; i++) {
        if (dirs[i] <= 1 || !t.Tile.hasNextTile(i)) continue;
        local tile = t.Tile.getNextTile(i);
        if (tile.IsEmpty || tile.ID == c.tile.ID) continue;
        local who = tile.getEntity(), mult = 1.0;
        if (!tile.IsOccupiedByActor) {
            if (who.isBlockingSight()) continue;
        } else if (!who.isAlliedWith(c.e) || c.b.isRangedUnit(who)) continue;
        if (c.strategy.isDefendingCamp() && t.Tile.getDistanceTo(c.center) == c.radius - 1)
            mult *= 1.25;
        if (tile.IsOccupiedByActor && who.getAIAgent().getProperties().BehaviorMult[protect] >= 1.0
            && who.getAIAgent().getBehavior(protect) != null) mult *= 1.25;
        t.TileScore += B.RangedEngageCoverMult * (dirs[i] / (n * 1.0))
            * (c.strategy.isDefending() ? 2.0 : 1.0) * c.coverMult * mult
            * c.p.OverallDefensivenessMult;
        t.IsTakingCover = true;
    }
});

// The tile with its score, null when it's no good
Engage.scoreTile <- function (c, _tile) {
    foreach (f in c.b.m.ValidTargets) if (_tile.getDistanceTo(f.Tile) <= 1) return null;
    local t = {Tile = _tile, Score = 0, TileScore = 0.0, IsTakingCover = false, Above = 0};
    if (::Autopilot.LogEngage) t.Parts <- {};
    foreach (part in Tile) {
        local name = part[0], w = ::std.Table.get(c.weights, name, 1), before = t.TileScore;
        if (name == "cover" && before <= 0) return null;
        if (w == 0) continue;
        part[1](c, t);
        if (w != 1) t.TileScore = before + (t.TileScore - before) * w;
        if (::Autopilot.LogEngage) t.Parts[name] <- t.TileScore - before;
    }
    t.Score = t.TileScore - c.tile.getDistanceTo(_tile) + (c.tile.ID == _tile.ID ? 1000.0 : 0.0);
    return t;
}

// ---- The walk and the danger ----

local function settingsFor(_entity) {
    local s = ::Tactical.getNavigator().createSettings();
    s.ActionPointCosts = _entity.getActionPointCosts();
    s.FatigueCosts = _entity.getFatigueCosts();
    s.FatigueCostFactor = 0.0;
    s.ActionPointCostPerLevel = _entity.getLevelActionPointCost();
    s.FatigueCostPerLevel = _entity.getLevelFatigueCost();
    s.AllowZoneOfControlPassing = false;
    s.ZoneOfControlCost = B.ZoneOfControlAPPenalty;
    s.AlliedFactions = _entity.getAlliedFactions();
    s.Faction = _entity.getFaction();
    return s;
}
local function walkFrom(_entity, _settings) {
    return ::Tactical.getNavigator().getCostForPath(_entity, _settings, _entity.getActionPoints(),
        _entity.getFatigueMax() - _entity.getFatigue());
}
local function dangerFrom(c, _foe, _tile) {
    local key = _foe.getID() + ":" + _tile.ID;
    if (key in c.dangers) return c.dangers[key];
    local far = ::Autopilot.isOverTurnsAway(_foe, _tile, B.RangedEngageKeepMinTurnsAway);
    return c.dangers[key] <- far ? 0.0 : c.b.getDangerFromActor(_foe, _tile, c.e);
}
// null when there is no way or it's too dangerous
Engage.walkTo <- function (c, t) {
    if (t.Tile.isSameTileAs(c.tile))
        return {ap = 0, danger = c.b.m.CurrentDanger, near = false, later = false};
    local settings = settingsFor(c.e);
    if (!::Tactical.getNavigator().findPath(c.tile, t.Tile, settings, 0)) return null;
    local path = walkFrom(c.e, settings), w = {ap = path.ActionPointsRequired, danger = 0.0};
    w.near <- path.IsComplete && path.Tiles <= 2;
    w.later <- !path.IsComplete && path.Tiles == 0;
    if (!path.IsComplete && c.b.hasNegativeTileEffect(path.End, c.e))
        w.ap += B.RangedEngageNegativeEffecAtStop;
    if (::std.Table.get(c.weights, "danger", 1) == 0) return w;
    local there = 0.0, stop = 0.0;
    foreach (foe in c.b.m.PotentialDanger) {
        there += dangerFrom(c, foe, t.Tile);
        stop += dangerFrom(c, foe, path.End);
        if (there > c.maxDanger || stop > c.maxDanger) return null;
    }
    w.danger = ::Math.maxf(there, stop);
    return w;
}

// ---- The search ----

local function nearest(_targets, _tile) {
    local min = 9000;
    foreach (f in _targets) min = ::Math.min(min, f.Tile.getDistanceTo(_tile));
    return min;
}
// Where to look around: a step to the middle of foes out of range
local function originFor(c) {
    local targets = c.b.m.ValidTargets, my = c.tile.SquareCoords, x = 0, y = 0, n = targets.len();
    if (c.range >= 99 || nearest(targets, c.tile) < c.range) return c.tile;
    foreach (f in targets) {
        x += f.Tile.SquareCoords.X;
        y += f.Tile.SquareCoords.Y;
    }
    x = ::Math.round(my.X * 0.75 + x / n * 0.25);
    y = ::Math.round(my.Y * 0.75 + y / n * 0.25);
    if (!::Tactical.isValidTile(x, y)) return c.tile;
    local origin = ::Tactical.getTileSquare(x, y);
    return origin.getDistanceTo(c.tile) > searchRadius(c.range) / 2 ? c.tile : origin;
}
// Foes are too far to look for a tile
local function walkTowards(c) {
    local m = c.b.m, radius = searchRadius(c.range), settings = settingsFor(c.e);
    m.ValidTargets.sort(c.b.onSortByDistance);
    foreach (f in m.ValidTargets) {
        if (!::Tactical.getNavigator().findPath(c.tile, f.Tile, settings, radius)
            || walkFrom(c.e, settings).Tiles == 0) continue;
        m.TargetDist = radius;
        m.TargetTile = f.Tile;
        m.TargetDanger = 0;
        return true;
    }
    return false;
}
local function setCamp(c) {
    local size = ::Tactical.getMapSize(), props = ::Tactical.State.getStrategicProperties();
    local camp = props == null ? null : props.LocationTemplate;
    if (camp != null) c.radius = ::Const.Tactical.Settings.CampRadius + camp.AdditionalRadius;
    c.center = ::Tactical.getTileSquare(size.X / 2 + (camp == null ? 0 : camp.ShiftX),
        size.Y / 2 + (camp == null ? 0 : camp.ShiftY));
}
local function outOfCamp(c, _tile) {
    return c.strategy.isDefending() && c.strategy.isDefendingCamp() && !c.b.m.IsInDangerThisRound
        && c.stats.EnemyRangedFiring < c.stats.AllyRangedFiring
        && _tile.getDistanceTo(c.center) > c.radius;
}
local function logChoice(c, t, w, _score) {
    ::logInfo("ap: engage ranged " + c.e.getName() + ", score " + _score + ", ap " + w.ap
        + ", danger " + w.danger + " of " + c.b.m.CurrentDanger + " " + ::std.Debug.pp(t.Parts));
}
Engage.selectTile <- function (_b, _entity, _range, _lineOfFire) {
    local m = _b.m, c = look(_b, _entity, _range, _lineOfFire), origin = originFor(c);
    c.coverMult <- ::Math.minf(10.0,
        (1.0 + c.stats.EnemyRangedFiring) / (1.0 + c.stats.AllyRangedFiring));
    if (nearest(m.ValidTargets, origin) > searchRadius(_range) && walkTowards(c)) return true;
    setCamp(c);
    yield null;
    local time = ::Time.getExactTime(), found = {
        AI = _b, Actor = _entity, Origin = c.tile, ValidTargets = m.ValidTargets, Range = _range
        IsAlliedWithPlayer = _entity.isAlliedWithPlayer(), Faction = c.faction, Tiles = []
        MapSize = ::Tactical.getMapSize()
    };
    _b.onQueryTargetTile(c.tile, found);
    ::Tactical.queryTilesInRange(origin, 1, searchRadius(_range), true, _entity.getAlliedFactions(),
        _b.onQueryTargetTile, found);
    if (_b.isAllottedTimeReached(time)) {
        yield null;
        time = ::Time.getExactTime();
    }
    found.Tiles.sort(_b.onSortByScore);

    local tiles = [], n = 0;
    foreach (o in found.Tiles) {
        if (_b.isAllottedTimeReached(time)) {
            yield null;
            time = ::Time.getExactTime();
        }
        if (outOfCamp(c, o.Tile)) continue;
        if (++n > B.RangedEngageFilterMaxAttempts && tiles.len() != 0) break;
        local t = Engage.scoreTile(c, o.Tile);
        if (t != null) tiles.push(t);
    }
    if (tiles.len() == 0) return true;
    tiles.sort(_b.onSortByScore);

    local best = null, walk = null, bestScore = -9000, stayScore = -9000;
    c.maxDanger <- m.CurrentDanger + 2 + c.p.EngageDangerTolerance;
    n = 0;
    foreach (t in tiles) {
        if (_b.isAllottedTimeReached(time)) {
            yield null;
            time = ::Time.getExactTime();
            c.dangers = {};
        }
        if (++n > B.RangedEngageMaxAttempts && best != null) break;
        local w = Engage.walkTo(c, t);
        if (w == null || w.danger > c.maxDanger) continue;
        local score = 0 - w.ap + t.TileScore - w.danger * B.RangedEngageDangerMult;
        if (t.Tile.isSameTileAs(c.tile)) stayScore = score;
        if (score < bestScore || score == bestScore && w.danger >= walk.danger) continue;
        best = t;
        walk = w;
        bestScore = score;
    }
    if (best == null) return true;
    if (::Autopilot.LogEngage) logChoice(c, best, walk, bestScore);
    local stay = bestScore <= stayScore || best.Tile.isSameTileAs(c.tile);
    m.TargetDist = 0;
    m.TargetTile = stay ? c.tile : best.Tile;
    m.TargetDanger = stay ? m.CurrentDanger : walk.danger;
    m.TargetAPCost = stay ? 0 : walk.ap;
    m.IsTargetNextToUs = !stay && walk.near;
    m.IsTargetForNextTurn = !stay && walk.later;
    if (!stay) {
        m.TargetScore = bestScore;
        m.IsTakingCover = best.IsTakingCover;
    }
    return true;
}

local mod = ::Hooks.getMod("mod_autopilot_new");
mod.hook("scripts/ai/tactical/behaviors/ai_engage_ranged", function (q) {
    q.selectBestTargetTile = @(__original) function (_entity, _maxRange, _considerLineOfFire,
            _visibleTileNeeded) {
        if (!("_autopilot" in _entity.m))
            return __original(_entity, _maxRange, _considerLineOfFire, _visibleTileNeeded);
        return Engage.selectTile(this, _entity, _maxRange, _considerLineOfFire);
    }
});
