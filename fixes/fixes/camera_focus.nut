local mod = ::HackFixes.mh;

// An AI action shows its actor and target, moving the camera only as far as needed, and waits for it
local InView = 120, Margin = 200; // screen px; two of them so a just framed actor doesn't move the camera again
local Hud = 140; // screen px more on top: the round counter covers an actor standing there
local AlwaysFocus = false; // the setting, while think() hides it from vanilla's centering

// _v moved the least to keep each of _coords within _below under it and _above over it
local function clampInto(_v, _coords, _below, _above) {
    local lo = -100000.0, hi = 100000.0;
    foreach (c in _coords) {
        lo = ::Math.maxf(lo, c - _below);
        hi = ::Math.minf(hi, c + _above);
    }
    // they don't fit: show the first one
    if (lo > hi) { lo = _coords[0] - _below; hi = _coords[0] + _above; }
    return ::Math.minf(::Math.maxf(_v, lo), hi);
}

// The tile to center on to bring _points into view, null when they are; when they don't fit, shows _points[0]
local function tileToShow(_points) {
    local camera = ::Tactical.getCamera();
    local shown = true;
    foreach (p in _points)
        if (!camera.isInsideScreen(p, InView) || camera.worldToScreen(p).Y < InView + Hud) shown = false;
    if (shown) return null;

    local pos = camera.getPos(), half = camera.worldToScreen(pos), zoom = camera.Zoom;
    local dx = ::Math.maxf(0, half.X - Margin) * zoom;
    local x = clampInto(pos.X, _points.map(@(p) p.X), dx, dx);
    // world Y grows up the screen
    local y = clampInto(pos.Y, _points.map(@(p) p.Y), ::Math.maxf(0, half.Y - Margin - Hud) * zoom,
        ::Math.maxf(0, half.Y - Margin) * zoom);

    // high ground is drawn up to several tiles higher: look for the nearest in the whole column
    local size = ::Tactical.getMapSize(), best = null;
    local tx = ::Math.max(0, ::Math.min(size.X - 1, ::Math.round((x - 80) / 120.0)));
    for (local ty = 0; ty < size.Y; ty++) {
        local tile = ::Tactical.getTileSquare(tx, ty);
        if (best == null || ::Math.abs(tile.Pos.Y - y) < ::Math.abs(best.Pos.Y - y)) best = tile;
    }
    return best;
}

// under Swifter, which scales the delay and calls the original
mod.queue("<mod_swifter", function () {
    mod.hook("scripts/ai/tactical/agent", function (q) {
        q.adjustCameraToTarget = @(__original) function (_targetTile, _additionalDelay = 0) {
            local actor = this.m.Actor, hidden = actor.isHiddenToPlayer();
            if (hidden && !_targetTile.IsVisibleForPlayer) return;

            local camera = ::Tactical.getCamera(), myTile = actor.getTile();
            local level = ::Math.max(camera.getBestLevelForTile(myTile), camera.getBestLevelForTile(_targetTile));
            local tile = tileToShow(hidden ? [_targetTile.Pos] : [_targetTile.Pos, myTile.Pos]);
            local delay = ::Const.AI.Agent.ActionDelay + ::Const.AI.Agent.CameraAdditionalDelay;
            this.m.IsCameraReady = false;
            if (tile == null) {
                camera.Level = level;
                if (AlwaysFocus || ::Settings.getGameplaySettings().AlwaysFocusCamera) _additionalDelay += delay;
                ::Tactical.CameraDirector.addIdleEvent(0, this.onCameraReady, {Agent = this}, 0, _additionalDelay);
            } else {
                ::Tactical.CameraDirector.addMoveToTileEvent(0, tile, level, this.onCameraReady, {Agent = this},
                    ::Const.Tactical.Settings.CameraWaitForEventDelay, delay + _additionalDelay);
            }
        }

        // "Always Focus AI Movement" keeps the actor in view instead of centering it each frame
        q.think = @(__original) function (_evaluateOnly = false) {
            local settings = ::Settings.getGameplaySettings();
            if (!settings.AlwaysFocusCamera) return __original(_evaluateOnly);

            local actor = this.m.Actor, director = ::Tactical.CameraDirector;
            if (actor.isAlive() && this.m.IsTurnStarted && !this.m.IsFinished && !actor.isPlayerControlled()
                && !actor.isHiddenToPlayer() && director.isIdle() && !director.isDelayed()
                && !::Tactical.getCamera().isMoving()) {
                local tile = tileToShow([actor.getPos()]);
                // the nearest may still not show the actor, moving there each frame hangs the turn
                if (tile != null && !::Tactical.getCamera().isCenteredOnTile(tile))
                    ::Tactical.getCamera().moveToTile(tile);
            }

            AlwaysFocus = true;
            settings.AlwaysFocusCamera = false;
            try {
                __original(_evaluateOnly);
            } catch (e) {
                settings.AlwaysFocusCamera = true;
                AlwaysFocus = false;
                throw e;
            }
            settings.AlwaysFocusCamera = true;
            AlwaysFocus = false;
        }

        // vanilla lets a player-controlled actor (autopilot) act while the camera still moves to it
        q.isReady = @(__original) function () {
            return __original() && (this.m.IsCameraReady
                || ::Tactical.CameraDirector.isIdle() && !::Tactical.getCamera().isMoving());
        }
    });

    // a mortar shell lands where the camera looks, as lightning storm's does
    mod.hook("scripts/ai/tactical/behaviors/ai_mortar", function (q) {
        q.onExecute = @(__original) function (_entity) {
            if (this.m.IsFirstExecuted && this.m.Target == null && this.m.Skill.isWaitingOnImpact()) {
                this.m.IsFirstExecuted = false;
                this.getAgent().adjustCameraToTarget(this.m.Skill.m.AffectedTiles[0]);
                return false;
            }
            return __original(_entity);
        }
    });
})
