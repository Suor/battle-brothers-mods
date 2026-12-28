local function hookFaction(q) {
    q.m.ca_Camps <- [];

    q.ca_addCamp <- function (_camp) {
        _camp.addFaction(this.getID());
        _camp.updatePlayerRelation();
        this.m.ca_Camps.push(_camp);
    }
    q.ca_getCamps <- function () {
        return this.m.ca_Camps
    }

    local function findBy(arr, func) {
        foreach (i, item in arr) {
            if (func(item)) return i;
        }
    }

    q.removeSettlement = @(__original) function (_s) {
        __original(_s);
        local i = findBy(this.m.ca_Camps, @(c) c.getID() == _s.getID());
        if (i != null) this.m.ca_Camps.remove(i);
    }

    // We store camps as settlements, but separate them after loading,
    // leaving them there confuses lots of actions and contracts trying to use them as towns.
    q.onSerialize = @(__original) function (_out) {
        local onlySettlements = clone this.m.Settlements;
        this.m.Settlements.extend(this.m.ca_Camps);
        __original(_out);
        this.m.Settlements = onlySettlements;
    }

    q.onDeserialize = @(__original) function (_in) {
        __original(_in);
        local mixed = this.m.Settlements;
        this.m.Settlements = mixed.filter(@(_, s) ::isKindOf(s, "settlement"));
        this.m.ca_Camps = mixed.filter(@(_, s) !::isKindOf(s, "settlement"));
    }
}

::CampsAndArtifacts.mh.hook("scripts/factions/noble_faction", hookFaction);
::CampsAndArtifacts.mh.hook("scripts/factions/city_state_faction", hookFaction);
