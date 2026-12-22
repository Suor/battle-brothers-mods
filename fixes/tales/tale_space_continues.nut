// mode: campaign
// mods: mod_fixes@dev stdlib@dev
// needs: ui

local function space() {
    return ::World.State.onKeyInput({getKey = @() 40, getState = @() 0});
}
local Pressed = [];
local function onOk() { Pressed.push(1); }
local function eventReady() {
    local s = ::World.State.getEventScreen();
    return s.isVisible() && !s.isAnimating() && !s.isJustShown();
}

test("Space picks the only option of an event", function (t) {
    ::Tales.Autoplay = false;
    t.ok(::World.Events.fire("event.broken_wagon", false), "fired");
    yield t.until(eventReady, 600, "the event is shown");
    t.eq(space(), true);
    t.eq(::World.Events.m.ActiveEvent == null, true, "no active event");
    yield t.until(@() !::World.State.getEventScreen().isVisible(), 600, "the event is closed");
    ::Tales.Autoplay = true;
});

test("Space leaves an event of two options alone", function (t) {
    ::Tales.Autoplay = false;
    local ev = ::World.Events.getEvent("event.wildman_offers_mushrooms");
    ev.m.Wildman = t.roster()[0];
    ev.m.OtherGuy = t.roster()[1];
    t.ok(::World.Events.fire(ev.getID(), false), "fired");
    yield t.until(eventReady, 600, "the event is shown");
    space();
    t.eq(::World.Events.m.ActiveEvent == ev, true, "still active");
    ::World.Events.processInput(1);
    ::Tales.Autoplay = true;
});

test("Space presses Ok of a dialog with no Cancel", function (t) {
    ::World.State.showDialogPopup("Title", "Text", onOk, null, true);
    yield t.until(@() ::DialogScreen.isVisible() && !::DialogScreen.isAnimating(), 600, "shown");
    t.eq(space(), true);
    t.eq(Pressed, [1]);
    yield t.until(@() !::DialogScreen.isVisible(), 600, "closed");
});
