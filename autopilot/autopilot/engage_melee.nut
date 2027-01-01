// Vanilla's ai_engage_melee.onEvaluate in parts, for our bros. Three questions apart:
// whom to go to (Foe), where to stand (Tile) and to go, wait or stay (Stance).
// ::Autopilot.Weights switch parts off or weigh them.
local B = ::Const.AI.Behavior, Zero = ::Const.AI.Behavior.Score.Zero;

local Engage = ::Autopilot.EngageMelee <- {};

local function look(_b, _entity) {
    local p = _b.getProperties(), ap = _entity.getActionPointsMax();
    return {
        b = _b, e = _entity, p = p
        strategy = _b.getStrategy()
        weights = ::Autopilot.weightsFor(_entity)
        tile = _entity.getTile()
        factions = _entity.getAlliedFactions()
        faction = _entity.getFaction()
        reach = _entity.getIdealRange()
        melee = _entity.isArmedWithMeleeWeapon()
        foes = _b.getAgent().getKnownOpponents()
        allies = _b.getAgent().getKnownAllies()
        attack = _entity.getSkills().getAttackOfOpportunity()
        immobile = _entity.getActionPointCostsRaw() == ::Const.ImmobileMovementAPCost
        skill = null
        zoc = 0          // Foes holding us
        inReach = 0      // Foes we can hit from here
        best = null      // The best of them
        bestValue = 0
        slow = 1.0 + ::Math.maxf(0.0, 1.0 - ap / 9.0)
        flank = 1.0 / p.EngageFlankingMult
        tiles = {}       // What doesn't depend on the foe, by tile ID
        magnets = null
        threats = null
    };
}
local function bySkill(c) { return c.skill != null && c.skill.isDisengagement(); }
local function spearsMatter(c) { return c.skill == null || c.skill.isSpearwallRelevant(); }
local function cautious(c) {
    return c.p.PreferCarefulEngage && !::Tactical.State.isAutoRetreat();
}

// ---- Tiles by themselves ----

local function negative(c, _tile) { return c.b.hasNegativeTileEffect(_tile, c.e); }
local function dangerous(c, _tile) {
    return negative(c, _tile) || _tile.Properties.IsMarkedForImpact;
}
// Fleeing ones aside
local function magnets(c) {
    if (c.magnets != null) return c.magnets;
    c.magnets = [];
    foreach (a in c.allies) {
        if (a.getMoraleState() == ::Const.MoraleState.Fleeing) continue;
        c.magnets.push([a.getTile(), a.getAIAgent().getProperties().OverallMagnetismMult
            * a.getCurrentProperties().TargetAttractionMult]);
    }
    return c.magnets;
}
local function formation(c, _tile) {
    local mult = c.p.OverallFormationMult;
    if (mult == 0) return 0.0;
    local max = B.EngageAllyFormationMaxDistance * 1.0, n = 0.0, near = 0.0, magnetism = 0.0;
    foreach (a in magnets(c)) {
        local dist = a[0].getDistanceTo(_tile);
        if (dist > max) continue;
        n += 1.0;
        near += 1.0 - (dist - 1) / max;
        magnetism += a[1];
    }
    if (n == 0) return 0.0;
    near /= n;
    return ::Math.pow(n * near * (magnetism / n) * mult * 0.5, mult * 0.5) * B.EngageFormationBonus;
}
// Tiles of the foes who may come: not fleeing, not held
local function threats(c) {
    if (c.threats != null) return c.threats;
    c.threats = [];
    foreach (o in c.foes) {
        if (o.Actor.getMoraleState() != ::Const.MoraleState.Fleeing
            && !o.Tile.hasZoneOfControlOtherThan(o.Actor.getAlliedFactions()))
            c.threats.push(o.Tile);
    }
    return c.threats;
}
// Those behind whom a reach weapon stands, a list of what each gives
local function cover(c, _tile, _halfForReach) {
    local D = ::Const.Direction, D8 = ::Const.Direction8, dirs = [0, 0, 0, 0, 0, 0], n = 0;
    foreach (tile in threats(c)) {
        local dist = _tile.getDistanceTo(tile);
        if (dist > 8) continue;
        n++;
        local mult = 2.0 / dist, dir = _tile.getDirection8To(tile);
        if (dir == D8.W) {
            dirs[D.NW] += 4 * mult;
            dirs[D.SW] += 4 * mult;
        } else if (dir == D8.E) {
            dirs[D.NE] += 4 * mult;
            dirs[D.SE] += 4 * mult;
        } else {
            dir = _tile.getDirectionTo(tile);
            dirs[dir] += 4 * mult;
            dirs[dir > 0 ? dir - 1 : 5] += 3 * mult;
            dirs[dir < 5 ? dir + 1 : 0] += 3 * mult;
        }
    }
    local covers = [];
    if (n == 0) return covers;
    for (local i = 0; i < 6; i++) {
        if (dirs[i] < 8 || !_tile.hasNextTile(i)) continue;
        local next = _tile.getNextTile(i);
        if (next.IsEmpty) continue;
        local who = next.getEntity();
        if (who.getID() == c.e.getID()
            || next.IsOccupiedByActor && who.getIdealRange() != 1) continue;
        local mult = _halfForReach && who.isActor() && who.getIdealRange() > 1 ? 0.5 : 1.0;
        covers.push(dirs[i] / n * B.EngageCoverWithReachWeaponMult * mult);
    }
    return covers;
}
local function tileFacts(c, _tile) {
    local id = _tile.ID;
    if (id in c.tiles) return c.tiles[id];
    return c.tiles[id] <- {
        distance = _tile.getDistanceTo(c.tile)
        zocs = _tile.getZoneOfControlCountOtherThan(c.factions)
        spears = c.b.querySpearwallValueForTile(c.e, _tile)
        dangerous = dangerous(c, _tile)
        formation = null
        cover = null
    };
}
// Others may have moved or died over a yield
local function forget(c) {
    c.tiles = {};
    c.magnets = c.threats = null;
}

// ---- Parts of a tile's score ----
// Each adds to t.TileScore, by which tiles are sorted, and to t.ScoreBonus, by which those
// reachable are compared. f is a foe, k is tileFacts(). They go in this order.

local Tile = Engage.Tile <- [];
local function part(_name, _func) { Tile.push([_name, _func]); }
local function both(t, _add) {
    t.TileScore += _add;
    t.ScoreBonus += _add;
}

part("value", @(c, f, t, k) both(t, f.value * B.EngageTargetValueMult));
part("skill", function (c, f, t, k) {
    if (t.IsSkillUsable) t.TileScore += B.EngageWithSkillBonus;
    else if (c.skill != null && t.DistanceFromTarget > 1) {
        for (local i = 0; i != 6; i++) {
            if (!t.Tile.hasNextTile(i)
                || !c.skill.isUsableOn(t.Tile.getNextTile(i), t.Tile)) continue;
            t.TileScore += B.EngageWithSkillNextTimeBonus;
            return;
        }
        t.TileScore -= B.EngageWithSkillBonus;
    }
});
part("range", function (c, f, t, k) {
    if (t.IsSkillUsable) return;
    local off = ::Math.abs(t.DistanceFromTarget - c.p.EngageRangeIdeal);
    if (off != 0) both(t, -(off * B.EngageNotIdealRangePenalty));
});
part("taken", function (c, f, t, k) { if (f.engaged != 0) both(t, -f.engaged); });
part("lock", function (c, f, t, k) {
    if (c.skill == null && t.DistanceFromTarget != 1 || f.held) return;
    t.ScoreMult *= B.EngageLockdownMult * f.lockDown;
    t.ScoreBonus += B.EngageLockOpponentBonus * f.lockDown;
});
part("height", function (c, f, t, k) {
    local mult = c.p.EngageOnGoodTerrainBonusMult;
    local level = t.LevelDifference * B.EngageTerrainLevelBonus;
    local around = t.Tile.TVTotal * B.EngageTVValueMult;
    t.TileScore += level * mult;
    t.TileScore += around * mult;
    t.ScoreBonus += (level + around) * mult;
});
part("outnumbered", function (c, f, t, k) {
    if (k.zocs == 0) return;
    local mult = c.p.EngageTargetMultipleOpponentsMult;
    both(t, -(k.zocs * B.EngageMultipleOpponentsPenalty * mult));
    if (k.zocs > 1 && mult != 0.0)
        t.ScoreMult *= ::Math.pow(1.0 / (B.EngageTargetMultipleOpponentsMult * mult), k.zocs);
});
part("reachInZoc", function (c, f, t, k) {
    if (k.zocs > 0 && c.reach > 1) both(t, -(k.zocs * B.EngageIntoZocWithReachWeaponPenalty));
});
part("spearwall", function (c, f, t, k) {
    if (spearsMatter(c)) both(t, -(B.EngageSpearwallTargetPenalty * k.spears));
});
part("line", function (c, f, t, k) {
    local depth = c.p.EngageEnemiesInLinePreference;
    if (depth <= 1) return;
    for (local d = 0; d < 6; d++) {
        if (!t.Tile.hasNextTile(d)) continue;
        local next = t.Tile.getNextTile(d);
        for (local i = 1; i < depth && next.hasNextTile(d); i++) {
            next = next.getNextTile(d);
            if (!next.IsOccupiedByActor) continue;
            local who = next.getEntity();
            if (!who.isAttackable() || who.isAlliedWith(c.e)) continue;
            both(t, c.b.queryTargetValue(c.e, who) * B.EngageLineTargetValueMult
                * c.p.TargetPriorityAoEMult);
        }
    }
});
part("ground", function (c, f, t, k) {
    if (t.Tile.IsBadTerrain) both(t, -(B.EngageBadTerrainPenalty * c.p.EngageOnBadTerrainPenaltyMult
        * (f.shooter ? 0.5 : 1.0)));
});
part("effect", function (c, f, t, k) {
    if (k.dangerous)
        both(t, -(B.EngageBadTerrainEffectPenalty * c.p.EngageOnBadTerrainPenaltyMult));
});
part("formation", function (c, f, t, k) {
    if (k.formation == null) k.formation = formation(c, t.Tile);
    both(t, k.formation);
});
part("cover", function (c, f, t, k) {
    if (c.reach <= 1 || !c.melee) return;
    if (k.cover == null) k.cover = cover(c, t.Tile, false);
    foreach (add in k.cover) both(t, add);
});

local function scoreTile(c, f, t, k) {
    foreach (part in Tile) {
        local name = part[0], w = name in c.weights ? c.weights[name] : 1;
        if (w == 0) continue;
        if (w == 1 && !::Autopilot.LogEngage) { part[1](c, f, t, k); continue; }
        local tile = t.TileScore, bonus = t.ScoreBonus, mult = t.ScoreMult;
        part[1](c, f, t, k);
        if (w != 1) {
            t.TileScore = tile + (t.TileScore - tile) * w;
            t.ScoreBonus = bonus + (t.ScoreBonus - bonus) * w;
            t.ScoreMult = mult * ::Math.pow(t.ScoreMult / mult, w);
        }
        if (::Autopilot.LogEngage) t.Parts[name] <- t.TileScore - tile;
    }
}

// ---- Whom to go to ----

// Foes free to hit our shooters and other valued ones within a turn are to be held
local function lockDown(c, _foe, _tile, _engaged) {
    if (_tile.getZoneOfControlCount(c.faction) != 0 || _engaged != 0) return 1.0;
    local value = 1.0;
    foreach (a in c.allies) {
        if (a.getCurrentProperties().TargetAttractionMult <= 1.0 && !c.b.isRangedUnit(a)) continue;
        local tile = a.getTile();
        if (!::Autopilot.isOverTurnsAway(_foe, tile, 1.0)
            && c.b.queryActorTurnsNearTarget(_foe, tile, _foe).Turns <= 1.0)
            value *= B.EngageMeleeProtectPriorityTargetMult * c.p.EngageLockDownTargetMult;
    }
    return value;
}
// Allies nearer to the foe go first
local function othersFirst(c, _tile) {
    local blind = c.p.IgnoreTargetValueOnEngage, score = 0.0, mine = c.tile.getDistanceTo(_tile);
    if (blind) score += ::Math.abs(c.tile.SquareCoords.Y - _tile.SquareCoords.Y) * 20.0;
    foreach (a in c.allies) {
        local p = a.getCurrentProperties(), tile = a.getTile();
        if (tile.getDistanceTo(_tile) < mine && p.RangedSkill <= p.MeleeSkill
            && a.getMoraleState() != ::Const.MoraleState.Fleeing
            && !tile.hasZoneOfControlOtherThan(a.getAlliedFactions())) score += blind ? 2.0 : 0.5;
    }
    return score;
}
// [name, function (c, f)] to change f.value or f.others, _foe itself is f.actor
Engage.Foe <- [];
Engage.foe <- function (c, _foe) {
    local tile = _foe.getTile(), held = tile.hasZoneOfControlOtherThan(_foe.getAlliedFactions());
    local shooter = !held && c.b.isRangedUnit(_foe);
    local engaged = (_foe.getAIAgent().getEngagementsDeclared(c.e)
        + tile.getZoneOfControlCount(c.faction) * 2)
        * B.EngageAlreadyEngagedPenaltyMult * c.p.EngageTargetAlreadyBeingEngagedMult;
    local value = c.p.IgnoreTargetValueOnEngage ? 0.5 : c.b.queryTargetValue(c.e, _foe);
    local free = !shooter && _foe.getMoraleState() != ::Const.MoraleState.Fleeing;
    local f = {
        actor = _foe, tile = tile, held = held, shooter = shooter, engaged = engaged, value = value
        lockDown = free ? lockDown(c, _foe, tile, engaged) : 1.0
        others = othersFirst(c, tile)
    };
    foreach (part in Engage.Foe)
        if (::std.Table.get(c.weights, part[0], 1) != 0) part[1](c, f);
    return f;
}

// ---- Where to stand ----

// In a fight already: only to somewhere better, near
local function worthLeaving(c, f, t, k) {
    if (c.skill == null ? c.inReach == 0 : c.zoc == 0) return true;
    local to = t.Tile, from = c.tile;
    if (to.Level < from.Level || to.IsBadTerrain && !from.IsBadTerrain) return false;
    if (k.distance > 4 || k.zocs > c.zoc || c.best == null) return false;
    if (to.Level > from.Level || to.IsBadTerrain != from.IsBadTerrain
        || negative(c, to) != negative(c, from)) return true;
    if (f.actor.getID() == c.best.getID()) return bySkill(c);
    return f.value >= c.bestValue * B.EngageBestValueMult;
}
local function inCamp(c, f) {
    if (!c.strategy.isDefending() || !c.strategy.isDefendingCamp()
        || c.strategy.getStats().ShortestDistanceToEnemy < 5) return true;
    local camp = ::Tactical.State.getStrategicProperties().LocationTemplate;
    local size = ::Tactical.getMapSize();
    local center = ::Tactical.getTileSquare(size.X / 2 + camp.ShiftX, size.Y / 2 + camp.ShiftY);
    local radius = ::Const.Tactical.Settings.CampRadius + camp.AdditionalRadius;
    return f.tile.getDistanceTo(center) <= radius + (c.e.isArmedWithShield() ? 1 : 0);
}
// Tiles not worth a look: function (c, f, tile, k), true - skip it
Engage.Skip <- [];
local function newTile(_tile, _distance, _others) {
    return {
        Tile = _tile, Actor = null, IsSkillUsable = false, LevelDifference = 0, TargetValue = 1.0
        IsTargetLocked = false, IsTargetLockable = false, LockDownMult = 1.0
        TileScore = _others, ScoreBonus = 0, ScoreMult = 1.0
        Distance = _distance, DistanceFromTarget = 0, Parts = null
    };
}
local function walkPenalty(c, _distance) {
    return -_distance * B.EngageDistancePenaltyMult * c.slow * c.flank;
}
// A tile to fight _f from, null if there is no sense in it
Engage.tileFor <- function (c, f, _tile) {
    if (_tile.isSameTileAs(c.tile)
        || _tile.Type == ::Const.Tactical.TerrainType.Impassable) return null;
    if (c.attack != null && !c.attack.onVerifyTarget(_tile, f.tile)) return null;
    if (!inCamp(c, f)) return null;
    local k = tileFacts(c, _tile);
    foreach (skip in Engage.Skip) if (skip(c, f, _tile, k)) return null;
    local far = _tile.getDistanceTo(f.tile);
    local t = newTile(_tile, k.distance, walkPenalty(c, k.distance) - f.others);
    if (!worthLeaving(c, f, t, k)) return null;
    if (c.skill != null) {
        if (far == 1 && c.skill.isUsableOn(_tile)) t.IsSkillUsable = true;
        else if (c.immobile) return null;
        else if (c.zoc > 0 && c.skill.isDisengagement()) t.IsSkillUsable = true;
    }
    t.Actor = f.actor;
    t.ScoreBonus = 0 - f.others;
    t.LevelDifference = _tile.Level - f.tile.Level;
    t.IsTargetLocked = f.held;
    t.IsTargetLockable = far == 1;
    t.TargetValue = f.value;
    if (far == 1) t.LockDownMult = f.lockDown;
    t.DistanceFromTarget = far;
    if (::Autopilot.LogEngage) t.Parts = {walk = t.TileScore};
    scoreTile(c, f, t, k);
    return t;
}
// A tile next to an ally for a reach weapon before the lines meet
Engage.tileBehind <- function (c, _tile) {
    local p = c.p, k = tileFacts(c, _tile);
    local t = newTile(_tile, k.distance, walkPenalty(c, k.distance));
    foreach (add in cover(c, _tile, true)) both(t, add);
    if (_tile.IsBadTerrain) both(t, -(B.EngageBadTerrainPenalty * p.EngageOnBadTerrainPenaltyMult));
    if (k.dangerous) both(t, -(B.EngageBadTerrainEffectPenalty * p.EngageOnBadTerrainPenaltyMult));
    if (k.zocs > 0) {
        local mult = p.EngageTargetMultipleOpponentsMult;
        both(t, -(k.zocs * B.EngageMultipleOpponentsPenalty * mult));
        if (k.zocs > 1 && mult != 0.0)
            t.ScoreMult *= ::Math.pow(1.0 / (B.EngageTargetMultipleOpponentsMult * mult), k.zocs);
        both(t, -(k.zocs * B.EngageIntoZocWithReachWeaponPenalty));
    }
    return t;
}
// Empty tiles near, that under _leaver too
local function tilesAround(_tile, _leaver = null) {
    local tiles = [];
    for (local i = 0; i < 6; i++) {
        if (!_tile.hasNextTile(i)) continue;
        local next = _tile.getNextTile(i);
        local isEmpty = next.IsEmpty
            || _leaver != null && next.ID == _leaver.getTile().ID;
        if (isEmpty && ::Math.abs(_tile.Level - next.Level) <= 1) tiles.push(next);
    }
    return tiles;
}

// ---- To go, to wait or to stay ----
// w is a walk to t: its path and what is decided of it. The first stance to return true is taken.

local Stance = Engage.Stance <- [];
local function stance(_name, _func) { Stance.push([_name, _func]); }

local function stop(w, _tile) {
    w.tile = _tile;
    w.waitAfter = true;
}
// A man with nothing better who gets no blow this turn
local function calmWalk(c, t, w) {
    return w.path.IsComplete && c.p.EngageRangeMax == 1 && cautious(c)
        && !c.p.IgnoreTargetValueOnEngage && !c.strategy.getStats().IsBeingKited
        && c.e.getActionPointsMax() >= 8 && c.ap - w.path.ActionPointsRequired < c.attackAP
        && !t.IsTargetLocked && t.TargetValue <= 1.0
        && t.LockDownMult < B.EngageMeleeProtectPriorityTargetMult * c.p.EngageLockDownTargetMult;
}
stance("breakAway", function (c, t, w) {
    if (c.zoc == 0 || !t.IsSkillUsable || !bySkill(c)) return false;
    if (c.skill.isUsableOn(w.path.First)) {
        w.useSkill = true;
        w.tile = w.path.First;
    } else if (c.zoc > 1) w.off = true;
    return true;
});
stance("beforeSpears", function (c, t, w) {
    if (!spearsMatter(c) || !(c.canShieldWall || c.hasRanged) || !w.spears
        || c.ap >= w.path.ActionPointsRequired + 4
        || c.p.EngageAgainstSpearwallMult == 0.0) return false;
    if (w.path.LastBeforeEnd.IsEmpty) stop(w, w.path.LastBeforeEnd);
    else if (c.e.isAbleToWait()) stop(w, c.tile);
    return true;
});
stance("letHimCome", function (c, t, w) {
    if (c.zoc != 0 || !c.e.isAbleToWait() || !calmWalk(c, t, w)) return false;
    local foe = t.Actor;
    if (foe.isTurnDone() || foe.getActionPoints() < 6 || foe.getIdealRange() >= 2) return false;
    local after = c.e.getTurnOrderInitiative() * foe.getCurrentProperties().InitiativeAfterWaitMult;
    if (!c.hasAdrenaline && after <= foe.getTurnOrderInitiative()) return false;
    return w.waitBefore = true;
});
stance("stopShort", function (c, t, w) {
    if (!calmWalk(c, t, w) || w.spears) return false;
    local stats = c.strategy.getStats(), path = w.path;
    if (stats.EnemyRangedReadyRatio > stats.AllyRangedReadyRatio + 0.5) return false;
    if (negative(c, c.tile) && !negative(c, path.End)) return false;
    if (c.b.isEngageRecommended(c.e, t.Tile)) return false;

    local end = path.End, last = path.LastBeforeEnd, prev = path.SecondLastBeforeEnd, near = null;
    for (local i = 0; i < 6; i++) {
        if (!last.hasNextTile(i)) continue;
        local h = last.getNextTile(i);
        if (!h.IsEmpty || h.getDistanceTo(end) > end.getDistanceTo(last)
            || c.apCosts[h.Type] > c.apCosts[end.Type]
            || h.hasZoneOfControlOtherThan(c.factions)) continue;
        if (near == null || h.TVLevelDisadvantage < near.TVLevelDisadvantage
            || near.IsBadTerrain && !h.IsBadTerrain
            || negative(c, near) && !negative(c, h)) near = h;
    }
    local apMax = c.e.getActionPointsMax(), to = null;
    local nextTurn = apMax - path.ActionPointsRequired >= c.attackAP;
    if (path.Tiles == 1 && nextTurn) to = c.tile;
    else if (last.IsEmpty && path.Tiles > 1 && last.ID != end.ID) to = last;
    else if (near != null) to = near;
    else if (path.Tiles == 2 && !last.IsEmpty && nextTurn) to = c.tile;
    else if (prev.IsEmpty && !last.IsEmpty && path.Tiles > 2
        && apMax - (c.apCosts[end.Type] + c.apCosts[last.Type]) >= c.attackAP) to = prev;

    if (to == null) return true;
    if (to.ID == c.tile.ID) w.tile = c.tile;
    else if ((!to.IsBadTerrain || t.Tile.IsBadTerrain) && to.Level >= t.Tile.Level
        && (!negative(c, to) || negative(c, t.Tile))
        && c.navigator.findPath(c.tile, to, w.settings, 0)) stop(w, to);
    return true;
});
stance("reachBehind", function (c, t, w) {
    local path = w.path;
    if (c.p.EngageRangeIdeal <= 1 || t.DistanceFromTarget >= c.p.EngageRangeIdeal
        || !path.IsComplete || !c.p.PreferCarefulEngage
        || c.e.getActionPointsMax() < 8 || w.spears) return false;
    local to = path.SecondLastBeforeEnd, last = path.LastBeforeEnd;
    if (!to.IsEmpty || !last.IsOccupiedByActor || path.Tiles <= 2) return true;
    local ally = last.getEntity();
    if (last.hasZoneOfControlOtherThan(ally.getAlliedFactions())
        || ally.getCurrentProperties().IsRooted) return true;
    if (t.TargetValue <= 0.9 && (!to.IsBadTerrain || t.Tile.IsBadTerrain)
        && (!negative(c, to) || negative(c, t.Tile))) stop(w, to);
    return true;
});
// A turn ends on the way: not in a hole, a swamp or a fire
stance("goodStop", function (c, t, w) {
    local path = w.path, end = path.End;
    if (path.IsComplete || c.p.IgnoreTargetValueOnEngage || !end.IsEmpty) return false;
    w.tile = end;
    local mult = c.p.EngageOnBadTerrainPenaltyMult, last = path.LastBeforeEnd;
    if (mult == 0.0) return true;

    if (!end.isSameTileAs(last) && !last.isSameTileAs(c.tile)) {
        local bad = negative(c, end);
        for (local i = 0; i < 6 && !bad; i++) {
            if (!end.hasNextTile(i)) continue;
            local h = end.getNextTile(i);
            bad = h.IsEmpty && (h.Level > end.Level || end.IsBadTerrain && !h.IsBadTerrain);
        }
        if (bad) {
            local to = end, back = false;
            if (last.IsEmpty && (end.TVLevelDisadvantage > last.TVLevelDisadvantage
                || end.IsBadTerrain && !last.IsBadTerrain
                || negative(c, end) && !negative(c, last))) {
                to = last;
                back = true;
            }
            for (local i = 0; i < 6; i++) {
                if (!last.hasNextTile(i)) continue;
                local h = last.getNextTile(i);
                if (!h.IsEmpty || h.getDistanceTo(end) > end.getDistanceTo(last)
                    || h.hasZoneOfControlOtherThan(c.factions)) continue;
                if (h.TVLevelDisadvantage < to.TVLevelDisadvantage
                    || to.IsBadTerrain && !h.IsBadTerrain
                    || negative(c, to) && !negative(c, h)) to = h;
            }
            if (!c.navigator.findPath(c.tile, to, w.settings, 0)) to = back ? last : null;
            if (to != null) {
                stop(w, to);
                w.score += B.EngageAvoidDisadvantageBonus;
            }
        }
    }
    w.score -= B.EngageLevelDisadvantagePenalty * w.tile.TVLevelDisadvantage;
    if (last.TVLevelDisadvantage > 0)
        w.mult *= ::Math.pow(B.EngageLevelDisadvantageMult, w.tile.TVLevelDisadvantage);
    if (w.tile.IsBadTerrain) w.score -= B.EngageBadTerrainPenalty * mult;
    if (negative(c, w.tile)) w.score -= B.EngageBadTerrainEffectPenalty * mult;
    return true;
});

local function pathCost(c, w) {
    return c.navigator.getCostForPath(c.e, w.settings, c.ap, c.fatigue);
}
// Two of ours one behind another to the north or to the south of _tile
local function intoFormation(c, _tile) {
    foreach (dir in [::Const.Direction.S, ::Const.Direction.N]) {
        local tile = _tile, n = 0;
        while (n < 2 && tile.hasNextTile(dir)) {
            tile = tile.getNextTile(dir);
            if (!tile.IsOccupiedByActor || tile.getEntity().getFaction() != c.faction) break;
            n++;
        }
        if (n == 2) return true;
    }
    return false;
}
local function clip(c, w, _tiles) {
    c.navigator.clipPathToDistance(c.tile, _tiles);
    w.path = pathCost(c, w);
    w.path.IsComplete = false;
    stop(w, w.path.End);
}
local function settingsFor(c, t) {
    local s = c.navigator.createSettings(), e = c.e;
    s.ActionPointCosts = c.apCosts;
    s.FatigueCosts = c.fatigueCosts;
    s.FatigueCostFactor = 0.0;
    s.ActionPointCostPerLevel = e.getLevelActionPointCost();
    s.FatigueCostPerLevel = e.getLevelFatigueCost();
    s.MaxLevelDifference = e.getMaxTraversibleLevels();
    s.AllowZoneOfControlPassing = c.b.m.IsIgnoringZOC;
    s.ZoneOfControlCost = B.ZoneOfControlAPPenalty;
    s.AlliedFactions = c.factions;
    s.Faction = c.faction;
    s.HiddenCost = c.p.OverallHideMult >= 1 ? -1 : 0;
    s.HeatCost = c.b.getAgent().isUsingHeat() && t.Distance >= B.EngageMinHeatDistance
        && c.p.EngageFlankingMult > 1.0 ? B.EngageHeatCost * c.p.EngageHeatCostMult : 0;
    return s;
}
// How to walk to t, null if no way or no sense
Engage.walkTo <- function (c, t) {
    local w = {
        settings = settingsFor(c, t), path = null, tile = t.Tile, score = t.ScoreBonus, mult = 1.0
        waitBefore = false, waitAfter = false, useSkill = false, attack = false, off = false
        spears = false, complete = false, stance = null
    };
    if (!c.navigator.findPath(c.tile, t.Tile, w.settings, 0)) return null;
    w.path = pathCost(c, w);
    if (w.path.Tiles == 0 || w.path.End.ID == c.tile.ID) return null;
    w.score -= w.path.ActionPointsRequired * c.slow * c.flank;

    local limit = c.p.EngageTileLimit, joined = c.strategy.getStats().IsEngaged;
    if (limit != 0 && c.navigator.NumPathWaypoints > limit && !joined) {
        if (!intoFormation(c, w.path.End)) clip(c, w, limit);
    } else if (limit != 0 && w.path.IsComplete && c.p.DontEngage) clip(c, w, limit - 1);
    if (c.inReach != 0 && !w.path.IsComplete) return null;
    if (cautious(c) && c.quick && c.e.isAbleToWait() && !joined && !w.path.IsComplete
        && w.path.End.getDistanceTo(t.Tile) == 1 && w.path.Tiles > 1
        && w.path.LastBeforeEnd.IsEmpty) {
        local left = c.tile.getDistanceTo(w.path.End) - 1;
        // A detour to the next tile, a step short of it is his own
        if (left == 0) {
            stop(w, c.tile);
            return w;
        }
        clip(c, w, left);
    }

    if (w.path.IsComplete && !t.IsTargetLocked && t.IsTargetLockable && t.LevelDifference >= 0
        && !t.Actor.getCurrentProperties().IsImmuneToZoneOfControl
        && (!t.Tile.IsBadTerrain || t.Actor.getTile().IsBadTerrain))
        w.score += B.EngageLockOpponentBonus * c.p.EngageLockDownTargetMult * t.LockDownMult;
    if (c.ap - w.path.ActionPointsRequired >= c.attackAP) {
        w.score += B.EngageReachAndAttackBonus;
        w.attack = true;
    }
    w.spears = c.b.querySpearwallValueForTile(c.e, w.path.End) != 0;

    foreach (s in Stance) {
        local weight = ::std.Table.get(c.weights, s[0], 1), score = w.score, mult = w.mult;
        if (weight == 0 || !s[1](c, t, w)) continue;
        if (weight != 1) {
            w.score = score + (w.score - score) * weight;
            w.mult = mult * ::Math.pow(w.mult / mult, weight);
        }
        w.stance = s[0];
        break;
    }
    if (w.off) return null;
    w.complete = w.tile.ID == t.Tile.ID;
    if (w.tile.IsHidingEntity) w.score += B.EngageEndTurnHiddenBonus * c.p.OverallHideMult;
    return w;
}

// ---- Before and after ----

// Blows taken on leaving, a mult of the score
local function leaving(c) {
    if (bySkill(c)) return ::Math.pow(B.EngageWithSkillToDisengagePOW, c.zoc);
    local sum = 0, skills = c.e.getSkills();
    for (local i = 0; i < 6; i++) {
        if (!c.tile.hasNextTile(i)) continue;
        local next = c.tile.getNextTile(i);
        if (!next.IsOccupiedByActor || ::Math.abs(next.Level - c.tile.Level) > 1) continue;
        local foe = next.getEntity();
        if (!foe.isExertingZoneOfControl() || foe.isAlliedWith(c.e)) continue;
        local attack = foe.getSkills().getAttackOfOpportunity();
        if (attack != null) sum += attack.getHitchance(c.e);
    }
    return ::Math.maxf(0.0, 1.0 - sum * 0.01 * (1.0 / c.p.EngageWhenAlreadyEngagedMult)
        * (skills.hasSkill("actives.knock_back") ? 2.0 : 1.0)
        * (skills.hasSkill("actives.footwork") ? 2.0 : 1.0));
}
// Those with shields go first against spears
local function shieldsToGo(c, _tile) {
    foreach (a in c.b.getAgent().getKnownAllies()) {
        local p = a.getCurrentProperties(), tile = a.getTile();
        if (!a.isTurnDone() && a.getMoraleState() != ::Const.MoraleState.Fleeing && !p.IsRooted
            && !p.IsStunned && !tile.hasZoneOfControlOtherThan(a.getAlliedFactions())
            && tile.getDistanceTo(_tile) <= 5 && a.isArmedWithShield()) return true;
    }
    return false;
}
local function levelMult(_score, _diff) {
    if (_diff > 0) return _score * B.EngageOnLevelDifferenceMult;
    if (_diff < 0) return _score * (1.0 / B.EngageOnLevelDifferenceMult);
    return _score;
}
// How good the choice is against doing something else; t is a tile, w - the walk there
local function finalScore(c, t, w, _score) {
    local m = c.b.m, to = w.tile, from = c.tile, foe = t.Actor, score = _score;
    // Where the turn ends if not at t
    local halt = w.useSkill || t.Tile.isSameTileAs(to) ? null : to;
    if (!c.p.IgnoreTargetValueOnEngage && w.complete && foe != null)
        score *= 1.0 + c.b.queryTargetValue(c.e, foe);
    if (w.waitBefore) ::logInfo("Waiting before move!");
    score *= t.ScoreMult * w.mult;
    local intentions = c.b.getAgent().getIntentions();
    intentions.Target = foe;
    intentions.TargetTile = to;
    intentions.IntermediateTargetTile = halt;
    intentions.APToReachTarget = w.ap;

    if (foe != null) {
        local at = foe.getTile();
        if (w.useSkill) score *= B.EngageWithSkillMult;
        else m.Skill = c.skill = null;
        if (w.attack) score *= B.EngageAndAttackMult;
        if (c.p.EngageOnGoodTerrainBonusMult != 0.0) {
            score = levelMult(score, to.Level - at.Level);
            if (!t.IsTargetLocked && t.IsTargetLockable)
                score = levelMult(score, to.Level - from.Level);
            if (halt != null) score = levelMult(score, halt.Level - at.Level);
        }
        if (c.p.EngageOnBadTerrainPenaltyMult != 0.0 && to.IsBadTerrain) {
            score *= B.EngageOnBadTerrainMult;
            if (halt != null) score *= B.EngageOnBadTerrainMult;
            if (!from.IsBadTerrain) score *= B.EngageOnBadTerrainMult;
        }
        if (c.p.EngageOnGoodTerrainBonusMult != 0.0) {
            if (!to.IsBadTerrain && at.IsBadTerrain && halt == null)
                score *= B.EngageOnTerrainAdvantage;
            if (from.IsBadTerrain && !to.IsBadTerrain) score *= B.EngageOnTerrainAdvantage;
            if (negative(c, from) && !negative(c, to)
                || from.Properties.IsMarkedForImpact && !to.Properties.IsMarkedForImpact)
                score *= B.EngageOnTerrainAdvantage;
        }
        if (spearsMatter(c))
            score *= ::Math.maxf(0.1, 1.0 - c.b.querySpearwallValueForTile(c.e, to) * 0.5);
    }
    if (c.inReach == 0) {
        local max = B.EngageAllyOpponentToAllyDistance, part = B.EngageAllyVsOpponentMult;
        local ally = c.b.queryAllyMagnitude(to, max), them = c.b.queryOpponentMagnitude(to, max);
        local ratio = ::Math.maxf(1.0, ally.Allies * ally.AverageDistanceScore)
            / ::Math.maxf(1.0, them.Opponents * them.AverageDistanceScore);
        score *= 1.0 - part + ratio * part;
        if (ally.Allies != 0)
            score = ::Math.maxf(score, c.b.interpolate(score, ally.AverageEngaged, 0.5));
        score *= ::Math.maxf(1.0,
            ::Math.minf(B.EngageInertiaMaxMult, m.Inertia * B.EngageInertiaMult));
    }
    return score;
}

// To act at all: a score to return at once or null
Engage.gate <- function (_b, _entity) {
    local m = _b.m, agent = _b.getAgent(), p = _b.getProperties(), ap = _entity.getActionPoints();
    if (ap < ::Const.Movement.AutoEndTurnBelowAP) return Zero;
    if (m.IsDoneThisTurn && ap < _entity.getActionPointsMax()) return Zero;
    if (_entity.getCurrentProperties().IsRooted) return Zero;
    if (_entity.getMoraleState() == ::Const.MoraleState.Fleeing) return Zero;
    local intentions = agent.getIntentions(), strategy = _b.getStrategy();
    local stats = strategy.getStats();
    if (intentions.IsDefendingPosition || intentions.IsRecuperating) return Zero;
    if (_entity.getFaction() != ::Const.Faction.PlayerAnimals && strategy.isDefending()
        && (strategy.isEscortedByPlayer() || !_entity.isArmedWithRangedWeapon()
            || strategy.isDefendingCamp() && stats.ShortestDistanceToEnemy >= 5)) return Zero;
    if (!agent.hasKnownOpponent()) return Zero;
    if (stats.IsEngaged || !_entity.isAbleToWait()) return null;

    local weights = ::Autopilot.weightsFor(_entity);
    local on = @(_name) ::std.Table.get(weights, _name, 1) != 0;
    // A reach weapon goes after those with shields
    local wait = 0, bar = ::Tactical.TurnSequenceBar;
    if (on("afterShields") && _entity.getIdealRange() == 2 && !p.IgnoreTargetValueOnEngage
        && bar.isAllyStillToAct(_entity) && _entity.isArmedWithMeleeWeapon()) {
        foreach (a in agent.getKnownAllies())
            if (!a.isTurnDone() && a.isArmedWithMeleeWeapon() && a.getIdealRange() == 1
                && a.getActionPoints() >= 4) {
                wait = ::std.Table.get(weights, "afterShields", 1);
                break;
            }
    }
    if (wait == 0 && on("delayedAttack")
        && strategy.isDelayedAttack() && bar.isOpponentStillToAct(_entity)) wait = 1;
    if (wait == 0) return null;
    m.IsWaitingBeforeMove = true;
    return B.Score.Engage * 1.0 * wait;
}
local function logChoice(c, _tiles, t, w) {
    local foe = t.Actor == null ? "nobody" : t.Actor.getName();
    ::logInfo("ap: engage " + c.e.getName() + " -> " + foe + ", stance " + w.stance + ", wait "
        + w.waitBefore + "/" + w.waitAfter + ", sum " + t.TileScore + " of " + _tiles.len()
        + (t.Parts == null ? "" : " " + ::std.Debug.pp(t.Parts)));
}
// [name, function (c, t, w)] to change the walk chosen, w.off is not to go at all.
// The first to return true wins.
Engage.Chosen <- [];
local function isWeak(c, _bro) { return c.b.isRangedUnit(_bro) || _bro.getIdealRange() > 1; }
// Leapers outnumbered by our front are sooner hunted down
local function enoughLeap(c) {
    local n = 0;
    foreach (o in c.foes)
        if (!o.Actor.isNull() && o.Actor.getMoraleState() != ::Const.MoraleState.Fleeing
            && o.Actor.getSkills().hasSkill("actives.darkflight")) n++;
    return n > 0 && n >= c.allies.filter(@(_, a) !isWeak(c, a)).len();
}
// Tiles to leap on beside our shooters with none else of ours near but _entity. One more man near
// is enough for a vampire to leap elsewhere
local function bareTiles(c) {
    local bare = {};
    foreach (a in c.allies) {
        if (!c.b.isRangedUnit(a)) continue;
        foreach (tile in tilesAround(a.getTile(), c.e)) bare[tile.ID] <- tile;
    }
    foreach (a in c.allies) {
        if (a.getID() == c.e.getID() || c.b.isRangedUnit(a)) continue;
        foreach (id, tile in clone bare)
            if (tile.getDistanceTo(a.getTile()) <= 1) delete bare[id];
    }
    return bare;
}
// Those who leap come by themselves, chasing them only bares our shooters
Engage.Chosen.push(["guardBack", function (c, t, w) {
    if (w.attack || w.useSkill || c.inReach != 0 || c.reach != 1 || !c.melee
        || isWeak(c, c.e) || !enoughLeap(c)) return false;
    local bare = bareTiles(c), spots = {};
    local covers = function (_tile) {
        local n = 0;
        foreach (b in bare) if (b.getDistanceTo(_tile) <= 1) n++;
        return n;
    };
    foreach (b in bare) foreach (tile in tilesAround(b))
        if (!(tile.ID in spots) && !negative(c, tile))
            spots[tile.ID] <- {tile = tile, covers = covers(tile)};
    local here = covers(c.tile), list = [], far = @(s) c.tile.getDistanceTo(s.tile);
    foreach (s in spots) if (far(s) * 2 <= c.ap && s.covers > here) list.push(s);
    list.sort(@(a, b) b.covers <=> a.covers || far(a) <=> far(b) || a.tile.ID <=> b.tile.ID);
    foreach (i, s in list) {
        if (i >= B.EngageMaxAttempts) break;
        if (!c.navigator.findPath(c.tile, s.tile, w.settings, 0)) continue;
        local path = pathCost(c, w);
        if (!path.IsComplete) continue;
        w.path = path;
        w.tile = s.tile;
        w.ap = path.ActionPointsRequired;
        w.complete = w.waitBefore = w.waitAfter = false;
        return true;
    }
    foreach (a in c.allies)
        if (isWeak(c, a) && a.getTile().getDistanceTo(c.tile) == 1) here++;
    w.off = here > 0;
    return w.off;
}]);
Engage.evaluate <- function (_b, _entity) {
    local m = _b.m, score = 1.0;
    m.OriginTile = m.TargetTile = m.TargetActor = null;
    m.TargetDistance = 0;
    m.IsIgnoringZOC = _entity.getCurrentProperties().IsImmuneToZoneOfControl;
    m.IsWaitingBeforeMove = false;
    local time = ::Time.getExactTime(), quick = Engage.gate(_b, _entity);
    if (quick != null) return quick;

    local c = look(_b, _entity), p = c.p, near = _b.queryTargetsInMeleeRange(p.EngageRangeMin,
        ::Math.max(c.reach, p.EngageRangeMax));
    c.inReach = near.len();
    c.zoc = c.tile.getZoneOfControlCountOtherThan(c.factions);
    c.skill = m.Skill = _b.selectSkill(m.PossibleSkills);
    if (c.skill == null && c.immobile || c.zoc > 2 && !bySkill(c)) return Zero;
    if (c.zoc != 0 && _entity.isArmedWithRangedWeapon()) return Zero;
    if (c.inReach > 0 && p.EngageWhenAlreadyEngagedMult == 0) return Zero;
    if (c.inReach > 0) {
        score *= c.zoc != 0 ? leaving(c) : ::Math.pow(B.EngageWhenAlreadyInRangeMult, c.inReach);
        if (score <= 0) return Zero;
    }
    foreach (foe in near) {
        local v = _b.queryTargetValue(_entity, foe);
        if (v > c.bestValue) {
            c.bestValue = v;
            c.best = foe;
        }
    }

    // The lines have met once half of those he may stand behind are engaged.
    // The strategy's IsEngaged won't do: the game never counts it for the player's side
    local tiles = [];
    local front = c.allies.filter(@(_, a) !_b.isRangedUnit(a) && a.getIdealRange() != 2);
    local met = front.filter(@(_, a) ::Autopilot.isEngaged(a)).len() * 2 >= front.len();
    if (c.reach == 2 && c.melee && p.PreferCarefulEngage && !p.IgnoreTargetValueOnEngage
        && c.best == null && !met
        && !("behindAllies" in c.weights && c.weights.behindAllies == 0)) {
        foreach (a in front) {
            if (a.getID() == _entity.getID()) continue;
            if (_b.isAllottedTimeReached(time)) {
                yield null;
                time = ::Time.getExactTime();
                forget(c);
            }
            foreach (tile in tilesAround(a.getTile())) tiles.push(Engage.tileBehind(c, tile));
        }
    }
    if (tiles.len() == 0) {
        foreach (o in c.foes) {
            if (o.Actor.isNull()) continue;
            if (c.skill != null && c.immobile
                && o.Actor.getTile().getDistanceTo(c.tile) > c.skill.getMaxRange() + 1) continue;
            local f = Engage.foe(c, o.Actor);
            foreach (tile in _b.queryDestinationsInRange(f.tile, p.EngageRangeMin,
                    ::Math.max(p.EngageRangeMax, p.EngageRangeIdeal))) {
                if (_b.isAllottedTimeReached(time)) {
                    yield null;
                    time = ::Time.getExactTime();
                    forget(c);
                }
                local t = Engage.tileFor(c, f, tile);
                if (t != null) tiles.push(t);
            }
        }
    }
    if (tiles.len() == 0) return Zero;
    tiles.sort(_b.onSortByScore);
    if (_b.isAllottedTimeReached(time)) {
        yield null;
        time = ::Time.getExactTime();
    }

    local skills = _entity.getSkills(), hasShieldWall = skills.hasSkill("effects.shieldwall");
    c.canShieldWall <- !hasShieldWall && skills.hasSkill("actives.shieldwall");
    c.hasAdrenaline <- skills.hasSkill("actives.adrenaline");
    c.quick <- c.hasAdrenaline || _entity.getTurnOrderInitiative() >= 125;
    c.hasRanged <- _entity.hasRangedWeapon();
    c.attackAP <- c.attack != null ? c.attack.getActionPointCost() : 4;
    c.navigator <- ::Tactical.getNavigator();
    c.apCosts <- _entity.getActionPointCosts();
    c.fatigueCosts <- _entity.getFatigueCosts();
    c.ap <- _entity.getActionPoints();
    c.fatigue <- _entity.getFatigueMax() - _entity.getFatigue();

    local best = null, walk = null, first = tiles[0];
    if (first.IsSkillUsable && (!c.skill.isDisengagement() || first.Distance == 1)) {
        best = first;
        walk = {tile = first.Tile, score = 0, mult = 1.0, waitBefore = false, waitAfter = false,
            off = false, useSkill = true, attack = false, complete = true,
            ap = c.skill.getActionPointCost(), stance = "skill"};
    } else {
        foreach (i, t in tiles) {
            if (i >= B.EngageMaxAttempts && best != null) break;
            if (_b.isAllottedTimeReached(time)) {
                yield null;
                time = ::Time.getExactTime();
            }
            local w = Engage.walkTo(c, t);
            if (w == null || w.score <= (walk == null ? -9999 : walk.score)) continue;
            w.ap <- w.path.ActionPointsRequired;
            w.waitAfter = w.waitAfter || t.Actor == null;
            best = t;
            walk = w;
        }
    }
    if (_b.isAllottedTimeReached(time)) yield null;
    if (best == null) return Zero;

    local mult = p.BehaviorMult[m.ID], bold = ::Math.minf(2.0, 1.0 / p.OverallDefensivenessMult);
    local ap = _entity.getActionPoints();
    if (::Autopilot.LogEngage) logChoice(c, tiles, best, walk);
    if (walk.tile.ID == c.tile.ID) {
        if (c.inReach != 0 || !walk.waitAfter || !_entity.isAbleToWait()
            || ap < 4 && (ap < 2 || !::Tactical.TurnSequenceBar.isAllyStillToAct(_entity)))
            return Zero;
        m.IsWaitingBeforeMove = true;
        return B.Score.Engage * score * mult * bold;
    }
    if (m.IsEngagedThisTurn && !walk.complete) return Zero;
    if (spearsMatter(c) && p.PreferCarefulEngage && p.EngageAgainstSpearwallMult != 0.0
        && !hasShieldWall && !c.canShieldWall && _entity.isAbleToWait()
        && _b.querySpearwallValueForTile(_entity, walk.tile) != 0.0
        && shieldsToGo(c, walk.tile)) return Zero;

    foreach (part in Engage.Chosen)
        if (::std.Table.get(c.weights, part[0], 1) != 0 && part[1](c, best, walk)) break;
    if (walk.off) return Zero;

    m.TargetTile = walk.tile;
    m.TargetActor = best.Actor;
    m.TargetDistance = 0;
    m.IsWaitingAfterMove = walk.waitAfter;
    m.IsWaitingBeforeMove = walk.waitBefore;
    return B.Score.Engage * finalScore(c, best, walk, score) * mult * bold;
}

local mod = ::Hooks.getMod("mod_autopilot_new");
mod.hook("scripts/ai/tactical/behaviors/ai_engage_melee", function (q) {
    q.onEvaluate = @(__original) function (_entity) {
        return "_autopilot" in _entity.m ? Engage.evaluate(this, _entity) : __original(_entity);
    }
});
