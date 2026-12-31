local mod = ::HackFixes.mh;

// The player has no faction object, so for each of his men vanilla asks all the factions there are
// whether they are his allies, thousands of times a turn. Traits hating or fearing someone gather
// all the hostiles at each update.
local known = {}, at = -1;
local function recall(_key, _ask) {
    local frame = ::Time.getFrame();
    if (at != frame) {
        at = frame;
        known = {};
    }
    if (!(_key in known)) known[_key] <- _ask();
    return clone known[_key];  // vanilla gives a new one each time
}

// The men are let go too, not held after the battle
local function forget() {
    known = {};
    at = -1;
}

mod.queue(function () {
    mod.hook("scripts/factions/faction_manager", function (q) {
        q.getAlliedFactions = @(__original) function (_f) {
            if (this.m.Factions[_f] != null || !::Tactical.isActive()) return __original(_f);
            return recall(_f, @() __original(_f));
        }
    });
    mod.hook("scripts/entity/tactical/tactical_entity_manager", function (q) {
        q.getAllHostilesAsArray = @(__original) function () {
            return recall("hostiles", @() __original());
        }
        q.addInstance = @(__original) function (_actor) {
            __original(_actor);
            forget();
        }
        q.removeInstance = @(__original) function (_actor, _removeMax = false) {
            __original(_actor, _removeMax);
            forget();
        }
        q.clear = @(__original) function () {
            __original();
            forget();
        }
    });
    mod.hook("scripts/factions/faction", function (q) {
        foreach (name in ["addAlly", "removeAlly", "cloneAlliesFrom", "setIsTemporaryEnemy"])
            q[name] = @(__original) function (_with) {
                __original(_with);
                forget();
            }
        q.updatePlayerRelation = @(__original) function () {
            __original();
            forget();
        }
    });
}, ::Hooks.QueueBucket.First);
