// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_events_delayed_fix@dev mod_edf_probe mod_modern_hooks
// include: lib/edf.nut

// The reminder and the no-event selection come from a direct selectEvent() among chosen events:
// the chance roll can't be steered through the game.

test("core: events fired in 20 days", function (t) {
    local start = ::Time.getVirtualTimeF(), from = ::EDFProbe.fired.len(), sel = ::EDFProbe.selections;
    yield t.days(20, {events = true, quiet = true, speed = 16.0});
    // event.fire() sets CooldownUntil = now + Cooldown: those set past the start fired since
    local fired = ::World.Events.m.Events.filter(@(_, e) e.m.CooldownUntil > start).map(@(e) e.getID());
    fired.sort();
    t.probe("fired", fired);
    t.ok(fired.len() > 0, "some event fired");

    // Vanilla-like rate: GlobalMinDelay between events, no more than one selection per game hour
    local n = ::EDFProbe.fired.len() - from, selections = ::EDFProbe.selections - sel;
    local secs = 20 * ::World.getTime().SecondsPerDay;
    t.probe("fires, selections", [n, selections]);
    t.ok(n <= secs / ::Const.Events.GlobalMinDelay + 3, "fires bounded by GlobalMinDelay");
    t.ok(selections <= 20 * 24, "selections at most hourly");
});

test("a retinue reminder doesn't postpone the next real event", function (t) {
    // Past the campaign start: events under 500 score don't fire within 5 s of a battle, the start counts as one
    yield t.days(0.1, {events = true});
    ::EDFTales.unlockRetinueSlot();
    local em = ::World.Events;
    em.resetLastEventTime();
    local before = em.m.LastEventTime, from = ::EDFProbe.selected.len();
    ::EDFTales.selectAmong([em.getEvent("event.retinue_slot")]);
    t.eq(em.m.ActiveEvent.getID(), "event.retinue_slot", "the reminder is up");
    t.eq(em.m.LastEventTime, before, "LastEventTime kept");

    // Vanilla waits GlobalMinDelay, 2+ days, after any event
    yield t.days(1.0, {events = true, speed = 16.0});
    local real = ::EDFTales.realFired(from);
    t.probe("real events in a day", real);
    t.ok(real.len() > 0, "a real event within a day");
});

test("no busy loop while enemies are nearby", function (t) {
    // Past the campaign start: events under 500 score don't fire within 5 s of a battle, the start counts as one
    yield t.days(0.1, {events = true});
    ::EDFTales.unlockRetinueSlot();
    local em = ::World.Events;
    em.resetLastEventTime();
    local party = ::EDFTales.hostileNear();
    // Scored under 500 with enemies nearby: the selection ends with no event
    ::EDFTales.selectAmong([em.getEvent("event.retinue_slot")]);
    t.eq(em.m.ActiveEvent, null, "no event");
    t.ok(em.m.EDF_RetryAt != null, "a retry pending");

    local sel = ::EDFProbe.selections, updates = ::EDFProbe.updates;
    yield t.days(0.5, {events = true, speed = 16.0});
    t.probe("updates in half a day", ::EDFProbe.updates - updates);
    t.eq(::EDFProbe.selections - sel, 0, "no selection while enemies are nearby");

    party.die();
    yield t.days(0.2, {events = true, speed = 16.0});
    t.ok(::EDFProbe.selections - sel > 0, "the retry runs once they are gone");
});

test("events are checked right after loading an earlier save", function (t) {
    t.save("early");
    yield t.days(3, {events = true, speed = 16.0});
    yield t.load("early");
    // event_manager outlives a load, and vanilla doesn't save LastCheckTime
    t.ok(::Time.getVirtualTimeF() - ::World.Events.m.LastCheckTime > ::World.getTime().SecondsPerHour * 2,
        "no stale LastCheckTime");
});

test("one event update per frame while walking to a town", function (t) {
    ::EDFProbe.maxPerEnterFrame = 0;
    ::EDFTales.walkToFarTown();
    yield t.days(0.2, {events = true});
    t.eq(::EDFProbe.maxPerEnterFrame, 1, "event_manager.update calls per frame");
});
