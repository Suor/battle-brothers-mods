local mod = ::HackFixes.mh, isVanilla = ::HackFixes.isVanilla;

// Making a map is the most of a campaign's start: several are made and all but one thrown away.
// Tiles and draws are vanilla's, so a seed gives the same world.
mod.queue(function () {
    mod.hook("scripts/mapgen/templates/world/worldmap_generator", function (q) {
        local file = "scripts/mapgen/templates/world/worldmap_generator.nut";
        local Type = ::Const.World.TerrainType, Ocean = Type.Ocean, Land = Type.Land;
        local function replace(_name, _func) {
            if (isVanilla(q[_name], file)) q[_name] = _func;
            else ::logWarning("mod_fixes: " + _name + "() is not vanilla's, left as it is");
        }
        local function lay(_templates, _tile, _x, _y, _type) {
            _tile.Type = 0;
            _templates[_type].fill({X = _x, Y = _y, W = 1, H = 1, IsEmpty = true}, null);
        }
        local function isPlain(_template, _name) {
            return isVanilla(_template.fill, "scripts/mapgen/map_template.nut")
                && isVanilla(_template.onFirstPass,
                    "scripts/mapgen/templates/world/tiles/" + _name + ".nut");
        }

        // Only a map to keep is painted
        replace("buildLandAndSea", @(__original) function (_rect) {
            if (!isPlain(this.m.Tiles[Land], "tile_plains")
                || !isPlain(this.m.Tiles[Ocean], "tile_ocean")) return __original(_rect);

            // The game looks for the overload on `this`
            local W = _rect.W, H = _rect.H, rand = ::Math.rand.bindenv(::Math);
            local tiles = this.m.WorldTiles;
            local left, right, top, bottom;
            do {
                left = rand(0, 1) == 1;
                right = rand(0, 1) == 1;
                top = rand(0, 1) == 1;
                bottom = rand(0, 1) == 1;
            } while (!left && !right && !top && !bottom);

            local near = @(_i, _n) _i < _n * 0.5 ? _i : _n - _i;
            local low = @(_i, _n) _i < _n * 0.5 ? _i * 0.65 : 0;
            local high = @(_i, _n) _i > _n * 0.5 ? (_i - _n * 0.5) * 0.65 : 0;
            local yNear = [], yLow = [], yHigh = [];
            for (local y = 0; y < H; y++) {
                yNear.push(near(y, H));
                yLow.push(bottom ? low(y, H) : 0);
                yHigh.push(top ? high(y, H) : 0);
            }

            local mult = ::Const.World.Settings.LandMassMult, brushes = [];  // 0 is the sea
            for (local x = 0; x < W; x++) {
                local column = tiles[x], brush = array(H, 0), xNear = near(x, W);
                local xLow = left ? low(x, W) : 0, xHigh = right ? high(x, W) : 0;
                brushes.push(brush);
                for (local y = 0; y < H; y++) {
                    // Floats, another order of adding may round another way
                    local chance = xNear + yNear[y] + xLow + xHigh + yLow[y] + yHigh[y];
                    if (rand(1, 100) <= chance * mult) {
                        brush[y] = rand(1, 4);
                        column[y].Type = Land;
                    } else column[y].Type = Ocean;
                }
            }

            local wet = ::Const.World.Settings.WaterConnectivity;
            local function flood(_x, _y) {
                if (brushes[_x][_y] == 0) return;
                local tile = tiles[_x][_y];
                if (rand(1, 100) > tile.getSurroundingTilesOfType(Ocean) * wet) return;
                tile.Type = Ocean;
                brushes[_x][_y] = 0;
            }
            if (rand(0, 1) == 0) {
                for (local x = 0; x < W; x++) for (local y = 0; y < H; y++) flood(x, y);
            } else {
                for (local y = 0; y < H; y++) for (local x = 0; x < W; x++) flood(x, y);
            }

            for (local x = 0; x < W; x++) for (local y = 0; y < H; y++) {
                if (brushes[x][y] == 0) continue;
                local tile = tiles[x][y];
                if (tile.getSurroundingTilesNotOfType(Ocean) > 1) continue;
                tile.Type = Ocean;
                brushes[x][y] = 0;
            }

            if (!this.isWorldAcceptable(_rect)) return;
            local plains = ::Const.World.TerrainTacticalType.Plains;
            for (local x = 0; x < W; x++) for (local y = 0; y < H; y++) {
                local tile = tiles[x][y], brush = brushes[x][y];
                tile.TacticalType = plains;
                if (brush == 0) tile.resetBrush();
                else tile.setBrush("world_grassland_0" + brush);
            }
        });

        replace("buildElevation", @(__original) function (_rect) {
            local W = _rect.W, H = _rect.H, rand = ::Math.rand.bindenv(::Math);
            local tiles = this.m.WorldTiles, templates = this.m.Tiles;
            local Mountains = Type.Mountains, Hills = Type.Hills;
            local function spread(_x, _y, _from, _odds, _type) {
                local tile = tiles[_x][_y], n = tile.getSurroundingTilesOfType(_from);
                if (rand(1, 100) <= n * _odds) lay(templates, tile, _x, _y, _type);
            }

            local south = ::Const.DLC.Desert ? H * 0.17 : -1;
            for (local x = 0; x < W; x++) for (local y = 0; y < H; y++) {
                local tile = tiles[x][y];
                if (tile.Type == Ocean || y <= south) continue;
                if (rand(1, 1000) <= 9) lay(templates, tile, x, y, Mountains);
            }

            local isHigh = @(_type) _type == Ocean || _type == Mountains;
            if (rand(0, 1) == 0) {
                for (local x = 0; x < W; x++) for (local y = 0; y < H; y++)
                    if (!isHigh(tiles[x][y].Type)) spread(x, y, Mountains, 30, Mountains);
            } else {
                for (local y = 0; y < H; y++) for (local x = 0; x < W; x++)
                    if (!isHigh(tiles[x][y].Type)) spread(x, y, Mountains, 30, Mountains);
            }
            for (local x = 0; x < W; x++) for (local y = 0; y < H; y++)
                if (tiles[x][y].Type == Land) spread(x, y, Mountains, 25, Hills);
            for (local y = 0; y < H; y++) for (local x = 0; x < W; x++)
                if (tiles[x][y].Type == Land) spread(x, y, Hills, 30, Hills);
        });

        replace("buildTerrainDLC", @(__original) function (_rect) {
            local W = _rect.W, H = _rect.H, rand = ::Math.rand.bindenv(::Math);
            local tiles = this.m.WorldTiles, templates = this.m.Tiles;
            local Steppe = Type.Steppe, Desert = Type.Desert, Swamp = Type.Swamp;
            local Snow = Type.Snow, Tundra = Type.Tundra;
            local snowline = H * ::Const.World.Settings.Snowline;
            // Most of the land has only land around: nothing to ask of its neighbours then
            local isInner = @(_tile) _tile.getSurroundingTilesNotOfType(Land) == 0;
            local function grow(_tile, _x, _y, _type, _chance) {
                if (_tile.Type == Land && rand(1, 100) <= _chance(_tile, _x, _y, isInner(_tile)))
                    lay(templates, _tile, _x, _y, _type);
            }
            // Added one by one, as floats round by the order
            local function addNear(_tile, _chance, _wood, _wood2, _sea) {
                for (local i = 0; i < 6; i++) {
                    if (!_tile.hasNextTile(i)) continue;
                    local type = _tile.getNextTile(i).Type;
                    if (type == Steppe) return -100;
                    if (type == _wood || type == _wood2) _chance += 30;
                    else if (type == Ocean) _chance -= _sea;
                }
                return _chance;
            }

            local isAutumnLeft = rand(0, 1) == 1;

            local function desert(_tile, _x, _y, _isInner) {
                if (!_isInner && _tile.getSurroundingTilesOfType(Swamp) != 0) return 0;
                local chance = 50 + _y * -0.8;
                if (_y > H * 0.19) chance *= 0.25;
                return _isInner ? chance : chance + 50 * _tile.getSurroundingTilesOfType(Desert)
                    + 25 * _tile.getSurroundingTilesOfType(Steppe);
            }
            for (local y = 0; y < H * 0.2; y++) for (local x = 0; x < W; x++)
                grow(tiles[x][y], x, y, Desert, desert);

            local function steppe(_tile, _x, _y, _isInner) {
                if (!_isInner && _tile.getSurroundingTilesOfType(Swamp) != 0) return 0;
                local chance = 16 + _y * -0.4;
                return _isInner ? chance : chance + 50 * _tile.getSurroundingTilesOfType(Steppe)
                    + 25 * _tile.getSurroundingTilesOfType(Desert)
                    + 5 * _tile.getSurroundingTilesOfType(Ocean);
            }
            for (local y = H * 0.15; y < H * 0.6; y++) for (local x = 0; x < W; x++)
                grow(tiles[x][y], x, y, Steppe, steppe);

            local function swamp(_tile, _x, _y, _isInner) {
                if (!_isInner && _tile.getSurroundingTilesOfType(Steppe) != 0) return 0;
                local chance = (_y < H * 0.5 ? _y : H - _y) * 0.025;
                return _isInner ? chance : chance + 30 * _tile.getSurroundingTilesOfType(Swamp)
                    + 10 * _tile.getSurroundingTilesOfType(Ocean);
            }
            for (local x = 0; x < W; x++) for (local y = H * 0.3; y < H * 0.8; y++)
                grow(tiles[x][y], x, y, Swamp, swamp);

            local Leaves = Type.LeaveForest, Autumn = Type.AutumnForest;
            local function leaves(_tile, _x, _y, _isInner) {
                local chance = (!isAutumnLeft ? W - _x : _x) * 0.025;
                return _isInner ? chance : chance + 30 * _tile.getSurroundingTilesOfType(Leaves)
                    - 10 * _tile.getSurroundingTilesOfType(Ocean);
            }
            local to = W * (isAutumnLeft ? 1.0 : 0.5);
            for (local x = isAutumnLeft ? W * 0.5 : 0; x < to; x++)
                for (local y = H * 0.2; y < H * 0.7; y++) grow(tiles[x][y], x, y, Leaves, leaves);

            local function autumn(_tile, _x, _y, _isInner) {
                local chance = (isAutumnLeft ? W - _x : _x) * 0.025;
                return _isInner ? chance : addNear(_tile, chance, Autumn, Autumn, 10);
            }
            to = W * (isAutumnLeft ? 0.5 : 1.0);
            for (local x = isAutumnLeft ? 0 : W * 0.5; x < to; x++)
                for (local y = H * 0.2; y < H * 0.75; y++) grow(tiles[x][y], x, y, Autumn, autumn);

            local Forest = Type.Forest, SnowyForest = Type.SnowyForest;
            local function forest(_tile, _x, _y, _isInner) {
                local chance = (_y < H * 0.75 ? _y : H - _y) * 0.07;
                if (_y > snowline) chance *= 5.0;
                return _isInner ? chance : addNear(_tile, chance, Forest, SnowyForest, 20);
            }
            for (local x = 0; x < W; x++) for (local y = H * 0.43; y < H; y++)
                grow(tiles[x][y], x, y, Forest, forest);

            for (local x = 0; x < W; x++) for (local y = snowline - 5; y < H; y++) {
                local tile = tiles[x][y];
                if (tile.Type != Land) continue;
                if (tile.getSurroundingTilesOfType(Snow) >= 4 || y >= snowline - rand(0, 5))
                    lay(templates, tile, x, y, Snow);
            }

            local tundra = @(_tile, _x, _y, _isInner) _isInner ? _y * 0.2
                : _y * 0.2 - 200 * _tile.getSurroundingTilesOfType(Swamp)
                    + 100 * _tile.getSurroundingTilesOfType(Tundra);
            for (local x = 0; x < W; x++) for (local y = H * 0.7; y < H; y++)
                grow(tiles[x][y], x, y, Tundra, tundra);

            foreach (type in [Desert, Steppe])
            for (local x = 0; x < W; x++) for (local y = 0; y < H * 0.65; y++) {
                local tile = tiles[x][y];
                if (tile.Type != type) continue;
                local chance = -1;
                for (local i = 0; i < 6; i++) {
                    if (!tile.hasNextTile(i)) continue;
                    local next = tile.getNextTile(i);
                    if (next.Type == type) chance += next.Subregion == 99 ? 18 : 1;
                }
                if (rand(1, 100) <= chance) tile.Subregion = 99;
            }

            for (local x = 0; x < W; x++) for (local y = 0; y < H * 0.15; y++) {
                local tile = tiles[x][y];
                if (tile.Type == Type.Plains) lay(templates, tile, x, y, Type.Oasis);
            }
        });

        replace("defragmentTerrain", @(__original) function (_rect) {
            local Steppe = Type.Steppe, tiles = this.m.WorldTiles;
            for (local pass = 0; pass < 2; pass++)
            for (local x = 0; x < _rect.W; x++) for (local y = 0; y < _rect.H; y++) {
                local tile = tiles[x][y], type = tile.Type;
                if (type != Land && type != Steppe) continue;
                // Fewer can't outweigh it
                if (tile.getSurroundingTilesNotOfType(Land) < 4) continue;

                local count = array(Type.COUNT, 0), best = null, most = 0, others = 0;
                for (local i = 0; i < 6; i++)
                    if (tile.hasNextTile(i)) count[tile.getNextTile(i).Type]++;
                for (local i = Land + 1; i < count.len(); i++) {
                    others += count[i];
                    if (count[i] > most) {
                        most = count[i];
                        best = i;
                    }
                }
                if (best == null || others < 4 - count[Ocean]) continue;
                lay(this.m.Tiles, tile, x, y, best);
            }
        });

        replace("removeStraits", @(__original) function (_rect) {
            local tiles = this.m.WorldTiles, isLand = array(6);
            local changed = true;
            for (local pass = 0; changed && pass < 8; pass++) {
                changed = false;
                for (local x = 0; x < _rect.W; x++) for (local y = 0; y < _rect.H; y++) {
                    local tile = tiles[x][y];
                    if (tile.Type != Ocean) continue;
                    // The open sea, the most of it, is no strait
                    if (tile.getSurroundingTilesNotOfType(Ocean) == 0) continue;

                    local isEdge = false;
                    for (local i = 0; i < 6 && !isEdge; i++) {
                        if (tile.hasNextTile(i)) isLand[i] = tile.getNextTile(i).Type != Ocean;
                        else isEdge = true;
                    }
                    if (isEdge) continue;

                    // The longest shore going round from a side, and the sea left beyond it
                    local from = 0, shore = 0, sea = 0;
                    for (local i = 0; i < 6; i++) {
                        local land = 0, rest = 6, ended = false;
                        for (local j = i; j < i + 6; j++) {
                            if (!isLand[j % 6]) {
                                if (land == 0) continue;
                                rest--;
                                ended = true;
                            } else if (!ended) {
                                rest--;
                                land++;
                            }
                        }
                        if (land > shore) {
                            shore = land;
                            sea = rest;
                            from = i;
                        }
                    }
                    if (sea <= 0) continue;

                    local land = 0;
                    for (local j = from; j < from + 6; j++) {
                        local next = tile.getNextTile(j % 6);
                        if (next.Type == Ocean) continue;
                        land++;
                        if (land <= shore && shore < 5) continue;
                        changed = true;
                        if (sea <= 3 && shore < 5) {
                            local at = next.SquareCoords;
                            lay(this.m.Tiles, next, at.X, at.Y, Ocean);
                            continue;
                        }

                        local count = array(Type.COUNT, 0), best = 0, most = 0;
                        for (local i = 0; i < 6; i++) count[tile.getNextTile(i).Type]++;
                        foreach (i, n in count) if (i != Ocean && n > most) {
                            most = n;
                            best = i;
                        }
                        lay(this.m.Tiles, tile, x, y, best == 0 ? Land : best);
                        break;
                    }
                }
            }
        });
    });
}, ::Hooks.QueueBucket.First);
