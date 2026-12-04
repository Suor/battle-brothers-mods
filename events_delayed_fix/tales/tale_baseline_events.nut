// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_edf_probe mod_modern_hooks
// include: lib/edf.nut

// The same scenarios without Events Delayed Fix: what vanilla does.

test("baseline: events fired in 20 days", function (t) {
    local start = ::Time.getVirtualTimeF(), from = ::EDFProbe.fired.len(), sel = ::EDFProbe.selections;
    yield t.days(20, {events = true, quiet = true, speed = 16.0});
    // event.fire() sets CooldownUntil = now + Cooldown: those set past the start fired since
    local fired = ::World.Events.m.Events.filter(@(_, e) e.m.CooldownUntil > start).map(@(e) e.getID());
    fired.sort();
    t.probe("fired", fired);
    t.ok(fired.len() > 0, "some event fired");
    t.probe("fires, selections", [::EDFProbe.fired.len() - from, ::EDFProbe.selections - sel]);
});

test("baseline: a retinue reminder postpones the next real event", function (t) {
    // Past the campaign start: events under 500 score don't fire within 5 s of a battle, the start counts as one
    yield t.days(0.1, {events = true});
    ::EDFTales.unlockRetinueSlot();
    local em = ::World.Events;
    em.resetLastEventTime();
    local from = ::EDFProbe.selected.len();
    ::EDFTales.selectAmong([em.getEvent("event.retinue_slot")]);
    t.eq(em.m.ActiveEvent.getID(), "event.retinue_slot", "the reminder is up");
    yield t.days(1.0, {events = true, speed = 16.0});
    t.eq(::EDFTales.realFired(from), [], "no real event within a day");
});

test("baseline: events wait for a stale LastCheckTime after loading an earlier save", function (t) {
    t.save("early");
    yield t.days(3, {events = true, speed = 16.0});
    yield t.load("early");
    t.ok(::Time.getVirtualTimeF() - ::World.Events.m.LastCheckTime < 0, "LastCheckTime from the later time");
});

test("baseline: one event update per frame while walking to a town", function (t) {
    ::EDFProbe.maxPerEnterFrame = 0;
    ::EDFTales.walkToFarTown();
    yield t.days(0.2, {events = true});
    t.eq(::EDFProbe.maxPerEnterFrame, 1, "event_manager.update calls per frame");
});
