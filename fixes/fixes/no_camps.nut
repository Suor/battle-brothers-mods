local mod = ::HackFixes.mh;

// Some contracts take the nearest camp of each of two factions, while one is enough for the offer:
// when a faction has none, its nearest camp is far away instead of null
local far = false;
local function farFrom(_tile) {
    local size = ::World.getMapSize();
    local c = _tile.SquareCoords;
    local tile = ::World.getTileSquare(c.X < size.X / 2 ? size.X - 1 : 0, c.Y < size.Y / 2 ? size.Y - 1 : 0);
    return {getTile = @() tile};
}
local function farAway(_fn) {
    return function (...) {
        far = true;
        try {
            local args = [this];
            args.extend(vargv);
            local ret = _fn.acall(args);
            far = false;
            return ret;
        } catch (e) {
            far = false;
            throw e;
        }
    }
}

mod.hook("scripts/factions/faction", function (q) {
    q.getNearestSettlement = @(__original) function (_tile, _notOfType = 0) {
        local ret = __original(_tile, _notOfType);
        if (ret != null || !far) return ret;
        local faction = this;
        ret = farFrom(_tile);
        ret.getBanner <- @() faction.getPartyBanner();
        return ret;
    }
});

mod.hook("scripts/contracts/contract", function (q) {
    q.getNearestLocationTo = @(__original) function (_home, _locations, _removeFromList = false) {
        local ret = __original(_home, _locations, _removeFromList);
        return ret == null && far ? farFrom(_home.getTile()) : ret;
    }
});

mod.hook("scripts/contracts/contracts/marauding_greenskins_contract", function (q) {
    q.start = @(__original) farAway(__original);
});

mod.hook("scripts/contracts/contracts/defend_settlement_bandits_contract", function (q) {
    q.createStates = @(__original) function () {
        __original();
        foreach (s in this.m.States) {
            if (s.ID == "Offer") s.end = farAway(s.end);
        }
    }
});

mod.hook("scripts/contracts/contracts/free_greenskin_prisoners_contract", function (q) {
    q.createScreens = @(__original) function () {
        __original();
        foreach (s in this.m.Screens) {
            foreach (option in s.Options) {
                if ("getResult" in option) option.getResult = farAway(option.getResult);
            }
        }
    }
});
