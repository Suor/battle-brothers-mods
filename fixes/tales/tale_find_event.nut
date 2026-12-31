// mode: campaign
// mods: mod_fixes@dev mod_hooks mod_msu

// The game looks events up by id every frame, going through all of them

local function search(_id) {
    foreach (e in ::World.Events.m.Events) if (e.getID() == _id) return e;
    return null;
}

test("each event is found as by going through them", function (t) {
    local events = ::World.Events.m.Events, wrong = [];
    for (local i = 0; i < 2; i++)
        foreach (e in events) if (::World.Events.getEvent(e.getID()) != search(e.getID())) wrong.push(e.getID());
    t.eq(wrong, []);
    t.eq(::World.Events.getEvent("event.no_such"), null);
});

test("an event moved, removed or replaced", function (t) {
    local all = ::World.Events, events = all.m.Events, last = events.top(), id = last.getID();
    t.eq(all.getEvent(id) == last, true, "found");
    events.insert(0, events.pop());
    t.eq(all.getEvent(id) == last, true, "moved");
    events.remove(0);
    t.eq(all.getEvent(id), null, "removed");
    local other = ::new("scripts/events/event");
    other.m.ID = id;
    events.push(other);
    t.eq(all.getEvent(id) == other, true, "replaced");
});
