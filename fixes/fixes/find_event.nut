local mod = ::HackFixes.mh;

// The world map looks each special event up every frame, going through all the events
mod.queue(function () {
    mod.hook("scripts/events/event_manager", function (q) {
        q.m.fx_EventAt <- {};  // id -> place in m.Events
        q.getEvent = @(__original) function (_id) {
            local events = this.m.Events, at = this.m.fx_EventAt;
            if (_id in at && at[_id] < events.len()) {
                local event = events[at[_id]];
                if (event.getID() == _id) return event;
            }

            local event = __original(_id);
            local i = event == null ? null : events.find(event);
            if (i != null) at[_id] <- i;
            return event;
        }
    });
});
