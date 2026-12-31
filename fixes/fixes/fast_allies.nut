local mod = ::HackFixes.mh;

// The player has no faction object, so for each of his men vanilla asks all the factions there are
// whether they are his allies, thousands of times a turn
local known = {}, at = -1;

mod.queue(function () {
    mod.hook("scripts/factions/faction_manager", function (q) {
        q.getAlliedFactions = @(__original) function (_f) {
            if (this.m.Factions[_f] != null || !::Tactical.isActive()) return __original(_f);
            local frame = ::Time.getFrame();
            if (at != frame) {
                at = frame;
                known = {};
            }
            if (!(_f in known)) known[_f] <- __original(_f);
            return clone known[_f];  // vanilla gives a new one each time
        }
    });
    mod.hook("scripts/factions/faction", function (q) {
        foreach (name in ["addAlly", "removeAlly", "cloneAlliesFrom", "setIsTemporaryEnemy"])
            q[name] = @(__original) function (_with) {
                __original(_with);
                at = -1;
            }
        q.updatePlayerRelation = @(__original) function () {
            __original();
            at = -1;
        }
    });
}, ::Hooks.QueueBucket.First);
