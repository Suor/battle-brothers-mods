local mod = ::HackFixes.mh;

// Some contracts push a party itself to UnitsSpawned, where its ID belongs
local function toIDs(_units) {
    foreach (i, unit in _units) {
        if (typeof unit == "table") _units[i] = unit.getID();
    }
}

mod.hook("scripts/contracts/contract", function (q) {
    q.updateSpawnedUnits = @(__original) function () {
        toIDs(this.m.UnitsSpawned);
        return __original();
    }
    q.clearSpawnedUnits = @(__original) function () {
        toIDs(this.m.UnitsSpawned);
        return __original();
    }
    q.onSerialize = @(__original) function (_out) {
        toIDs(this.m.UnitsSpawned);
        return __original(_out);
    }
});
