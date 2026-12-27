// mode: campaign seed=bbtest-battle fresh=1
// mods: mod_legends mod_retinue_ups@dev stdlib@dev

// Legends 20 has camping tools in place of followers, none of them has a promotion. The mod should stay out
// of the way. A tool goes to a slot of its own, whatever slot it's hired to.

local R = @() ::World.Retinue;
local TOOLS = 3;
local function hireTools() {
    foreach (f in R().m.Followers.filter(@(_, f) f.isVisible()).slice(0, TOOLS)) R().setFollower(0, f);
}
local campfire = @() ::World.State.m.CampfireScreen;
local hireSlot = @() ::World.State.m.CampfireScreen.m.HireDialogModule.m.CurrentSlot;
local click = @(_t, _slot) _t.js(format("$('img.slot%d').last().trigger('click') && 0", _slot));
local function slots() { return R().m.Slots.map(@(f) f == null ? null : f.getID()); }

test("nobody with a promotion can be hired", function (t) {
    local promotable = R().m.Followers.filter(@(_, f) f.ru_hasPromotion());
    t.eq(promotable.len(), 8, "followers with a promotion");
    t.eq(promotable.filter(@(_, f) f.isVisible()).map(@(f) f.getID()), [], "of them for hire");
});

test("tools stay over hires, Ctrl clicks, save and load", function (t) {
    hireTools();
    local before = slots();
    t.eq(before.filter(@(_, id) id != null).len(), TOOLS, "all in their slots");
    foreach (i, _ in before) {
        t.eq(campfire().ru_onSlotCtrlClicked(i), {Result = 999}, "slot " + i);
    }
    t.save("ru_tools");
    yield t.load("ru_tools");
    t.eq(slots(), before, "after the load");
});

test("a click on a tool does nothing, on a free slot opens hiring", {needs = ["ui"]}, function (t) {
    hireTools();
    foreach (i, id in slots()) {
        if (i != 6) t.state[id == null ? "free" : "taken"] <- i; // slot 6 has click areas of its own
    }
    ::World.State.m.WorldScreen.hide();
    campfire().show(); // Legends has no button for it
    yield t.untilJs("$('img.slot9').length == 2");
    yield t.until(@() !campfire().isAnimating());

    campfire().m.HireDialogModule.setCurrentSlot(-1);
    click(t, t.state.taken);
    yield t.frames(30);
    t.eq(hireSlot(), -1, "a tool");
    click(t, t.state.free);
    yield t.until(@(t) hireSlot() == t.state.free);
});
