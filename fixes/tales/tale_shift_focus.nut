// mode: campaign
// mods: mod_fixes@dev mod_hooks mod_msu
// needs: worldgen

local Shift = 96, B = 12, Home = 39;

local function key(_key, _state) {
    ::World.State.onKeyInput({
        getKey = @() _key, getState = @() _state, getModifier = @() _key == Shift ? _state : 0
    });
}
local function zoom() { return ::World.getCamera().Zoom; }

test("a tap of Shift centers the map on the company", function (t) {
    ::World.getCamera().Zoom = 3.0;
    // a held key comes again each frame
    for (local i = 0; i < 5; i++) { key(Shift, 1); yield t.frames(1); }
    key(Shift, 0);
    t.eq(zoom(), 1.0);
});

test("Shift held for a combo leaves the map alone", function (t) {
    ::World.getCamera().Zoom = 3.0;
    // Super and PrintScreen never reach the scripts
    for (local i = 0; i < 60; i++) { key(Shift, 1); yield t.frames(1); }
    t.eq(zoom(), 3.0, "while held");
    key(Shift, 0);
    t.eq(zoom(), 3.0, "released");
});

test("a tap centers the map after a release lost with the keyboard", function (t) {
    ::World.getCamera().Zoom = 3.0;
    for (local i = 0; i < 60; i++) { key(Shift, 1); yield t.frames(1); }
    yield t.frames(60);
    for (local i = 0; i < 5; i++) { key(Shift, 1); yield t.frames(1); }
    key(Shift, 0);
    t.eq(zoom(), 1.0);
});

test("Shift with another key leaves the map alone", function (t) {
    ::World.getCamera().Zoom = 3.0;
    key(Shift, 1);
    yield t.frames(1);
    key(B, 1);
    key(B, 0);
    key(Shift, 0);
    t.eq(zoom(), 3.0);
});

test("Home still centers the map at once", function (t) {
    ::World.getCamera().Zoom = 3.0;
    key(Home, 1);
    t.eq(zoom(), 1.0);
});
