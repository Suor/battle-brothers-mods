// Test-only probe: counts event_manager.update and selectEvent calls, records ids of fired events (those
// fired by a selection apart, not by ambitions or contracts) and
// the most event_manager.update calls in one world frame while walking to a location.
// Loads with or without Events Delayed Fix, so the baseline tale counts the same way.
::EDFProbe <- {updates = 0, selections = 0, fired = [], selected = [], inSelection = false, maxPerEnterFrame = 0};
local mod = ::Hooks.register("mod_edf_probe", "1.0.0", "Events Delayed Fix probe (bbtales)");
mod.queue(">mod_events_delayed_fix", function () {
    mod.hook("scripts/events/event_manager", function (q) {
        q.update = @(__original) function () {
            ::EDFProbe.updates++;
            return __original();
        }
        q.selectEvent = @(__original) function () {
            ::EDFProbe.selections++;
            local gen = __original();
            while (true) {
                ::EDFProbe.inSelection = true;
                local done = resume gen;
                ::EDFProbe.inSelection = false;
                if (done == true) return true;
                yield false;
            }
        }
    });
    mod.hook("scripts/events/event", function (q) {
        q.fire = @(__original) function () {
            ::EDFProbe.fired.push(this.getID());
            if (::EDFProbe.inSelection) ::EDFProbe.selected.push(this.getID());
            return __original();
        }
    });
    mod.hook("scripts/states/world_state", function (q) {
        q.onUpdate = @(__original) function () {
            local before = ::EDFProbe.updates;
            local entering = this.m.AutoEnterLocation != null && !this.m.AutoEnterLocation.isNull();
            __original();
            local n = ::EDFProbe.updates - before;
            if (entering && n > ::EDFProbe.maxPerEnterFrame) ::EDFProbe.maxPerEnterFrame = n;
        }
    });
});
