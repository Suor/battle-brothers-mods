// mode: campaign seed=bbtest-battle fresh=1
// matrix: vanilla, nested, reforged, legends
// mods: mod_fixes@dev stdlib@dev
//       nested: mod_msu mod_nested_tooltips
//       reforged: mod_reforged
//       legends: mod_legends
// needs: ui

// The page's own events, as from a mouse: at x, y a wheel's notch down or a move
local page = @"(function () {
    window.fx = {
        list: function () { return $('.character-screen .inventory-list-module .aciSb_cnt:visible')[0] },
        at: function (x, y) { return document.elementFromPoint(x, y) },
        wheel: function (x, y) {
            var e = new WheelEvent('mousewheel', {bubbles: true, cancelable: true, view: window,
                                                  clientX: x, clientY: y, deltaY: 3600});
            Object.defineProperties(e, {wheelDelta: {value: -3600}, wheelDeltaY: {value: -3600},
                                        wheelDeltaX: {value: 0}});
            fx.at(x, y).dispatchEvent(e);
        },
        move: function (x, y) {
            var to = fx.at(x, y);
            if (to !== fx.over)
                to.dispatchEvent(new MouseEvent('mouseover', {bubbles: true, clientX: x, clientY: y,
                                                              relatedTarget: fx.over || null}));
            fx.over = to;
            to.dispatchEvent(new MouseEvent('mousemove', {bubbles: true, clientX: x, clientY: y}));
        },
        // What the browser does by itself as another item comes under the mouse at rest
        settle: function (x, y) { fx.move(x, y) },
        shown: function () {
            return $('.ui-control-tooltip-module:visible').filter(function () {
                return $(this).text() !== '' }).length > 0;
        }
    };
})(), true";

test("a tooltip hides as its list scrolls and waits for the mouse to move", function (t) {
    yield t.until(@() !::World.State.getMenuStack().hasBacksteps(), 300, "the world map idle");
    local stash = ::World.Assets.getStash();
    stash.resize(200);
    for (local i = 0; i < 190; i++) stash.add(::new("scripts/items/weapons/arming_sword"));
    ::World.State.showCharacterScreen();
    yield t.until(@(t) !::World.State.m.CharacterScreen.isAnimating(), 120, "the screen faded in");
    t.js(page);
    yield t.untilJs("!!fx.list() && $(fx.list()).find('img').length > 50");
    yield t.frames(30);
    t.js("(function () { var r = fx.list().getBoundingClientRect();"
        + "fx.x = Math.round(r.left + 60); fx.y = Math.round(r.top + 160) })(), true");

    t.js("fx.move(fx.x, fx.y), true");
    yield t.untilJs("fx.shown()");
    local before = t.js("fx.list().scrollTop");

    t.js("fx.wheel(fx.x, fx.y), true");
    yield t.untilJs("fx.list().scrollTop > " + before + " && !fx.shown()", 60);
    t.js("fx.settle(fx.x, fx.y), true");
    yield t.frames(60);
    t.eq(t.js("fx.shown()"), false, "the mouse is at rest");

    t.js("fx.move(fx.x + 5, fx.y), true");
    yield t.untilJs("fx.shown()", 60);

    // A touchpad's scroll as modern-bb-engine gives it, the original turns it into a wheel's
    if (t.js("!!window.__bbTouchScroll")) {
        t.js("__bbTouchScroll(fx.x + 5, fx.y, -30, 10, true, false), true");
        yield t.untilJs("!fx.shown()", 60);
        yield t.frames(60);
        t.eq(t.js("fx.shown()"), false, "the fingers left");
        t.js("fx.move(fx.x, fx.y), true");
        yield t.untilJs("fx.shown()", 60);
    }

    // Nothing scrolled by hand: the list is only filled anew
    t.js("fx.list().scrollTop = 0, true");
    yield t.frames(30);
    t.eq(t.js("fx.shown()"), true, "scrolled by the game");
});
