local def = ::HackFixes, mod = def.mh;

// Contracts and events the player hasn't seen for long come up more often. What was seen and when is kept across
// campaigns, in days played in all of them.
local Variety = def.Variety <- {
    File = "seen"
    MaxMult = 3.0
    HalfLife = 100.0  // days for a sighting to count half
    Data = null

    function data() {
        if (this.Data != null) return this.Data;
        local pd = def.msu.PersistentData;
        this.Data = pd.hasFile(this.File) ? pd.readFile(this.File) : {};
        foreach (k, v in {Clock = 0, Contracts = {}, Events = {}, Actions = {}})
            if (!(k in this.Data)) this.Data[k] <- v;
        // the first version kept no familiarity and one contract an action
        foreach (kind in ["Contracts", "Events"])
            foreach (s in this.Data[kind]) if (s.len() == 2) s.push(1.0);
        foreach (id, types in this.Data.Actions)
            if (typeof types == "string") this.Data.Actions[id] = {[types] = true};
        return this.Data;
    }
    function save() {
        def.msu.PersistentData.createFile(this.File, this.data());
    }
    // Days played in all campaigns: those this campaign gained since it last told
    function clock() {
        local d = this.data(), flags = ::World.Flags, day = ::World.getTime().Days;
        local last = flags.has("fx_SeenDay") ? flags.getAsInt("fx_SeenDay") : day;
        if (day > last) d.Clock += day - last;
        flags.set("fx_SeenDay", day);
        return d.Clock;
    }
    // _kind is Contracts, by type, or Events, by id; a sighting is [times, clock when last, familiarity then]
    function see(_kind, _keys) {
        if (_keys.len() == 0) return;
        local now = this.clock(), seen = this.data()[_kind];
        foreach (key in _keys) {
            if (key in seen) seen[key] = [seen[key][0] + 1, now, this.familiarity(_kind, key) + 1];
            else seen[key] <- [1, now, 1.0];
        }
        this.save();
    }
    // Each sighting counts 1 and halves in HalfLife, never seen is 0
    function familiarity(_kind, _key) {
        local seen = this.data()[_kind];
        if (!(_key in seen)) return 0.0;
        return seen[_key][2] * ::Math.pow(0.5, (this.clock() - seen[_key][1]) / this.HalfLife);
    }
    // 1 for what's familiar, up to MaxMult for what's forgotten or never seen
    function mult(_familiarity) {
        return 1.0 + (this.MaxMult - 1.0) * (1.0 - ::Math.minf(1.0, _familiarity));
    }
    // An action offers the contracts it made before, in any campaign: the most familiar of them
    function actionMult(_id) {
        local f = 0.0, actions = this.data().Actions;
        if (_id in actions) foreach (type, _ in actions[_id]) f = ::Math.maxf(f, this.familiarity("Contracts", type));
        return this.mult(f);
    }
}

local function isContractAction(_action) {
    return ::IO.scriptFilenameByHash(_action.ClassNameHash).find("factions/contracts/") != null;
}

mod.queue(">mod_msu", function () {
    if (!("msu" in def)) return;

    mod.hook("scripts/entity/world/settlement", function (q) {
        q.onEnter = @(__original) function () {
            local ret = __original();
            Variety.see("Contracts", this.getContracts().map(@(_c) _c.getType()));
            return ret;
        }
    })

    mod.hook("scripts/events/event", function (q) {
        q.fire = @(__original) function () {
            Variety.see("Events", [this.getID()]);
            return __original();
        }
        // above 500 an event jumps the queue, its weight stays below that
        q.update = @(__original) function () {
            __original();
            if (this.m.Score <= 0 || this.m.Score >= 500 || this.m.IsSpecial) return;
            local mult = Variety.mult(Variety.familiarity("Events", this.getID()));
            this.m.Score = ::Math.min(499, ::Math.max(1, ::Math.round(this.m.Score * mult)));
        }
    })

    mod.hook("scripts/factions/faction_action", function (q) {
        q.update = @(__original) function (_isNewCampaign = false) {
            __original(_isNewCampaign);
            if (!isContractAction(this)) return;
            local mult = Variety.actionMult(this.getID());
            // the action's own odds bound it more than its weight: an unseen one rolls them again
            for (local i = 1; i < mult && this.m.Score <= 0; i++) __original(_isNewCampaign);
            if (this.m.Score > 0) this.m.Score = ::Math.max(1, ::Math.round(this.m.Score * mult));
        }
        // learns what contracts an action makes, for good
        q.execute = @(__original) function (_isNewCampaign = false) {
            if (!isContractAction(this)) return __original(_isNewCampaign);
            local before = {};
            foreach (c in this.m.Faction.getContracts()) before[c.getID()] <- true;
            local ret = __original(_isNewCampaign);
            local actions = Variety.data().Actions, id = this.getID();
            foreach (c in this.m.Faction.getContracts()) {
                if (c.getID() in before) continue;
                if (!(id in actions)) actions[id] <- {};
                if (c.getType() in actions[id]) continue;
                actions[id][c.getType()] <- true;
                Variety.save();
            }
            return ret;
        }
    })
})
