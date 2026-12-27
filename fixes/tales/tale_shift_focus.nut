// mode: campaign
// mods: mod_fixes@dev mod_hooks mod_msu
// needs: worldgen

local Shift = 96, B = 12, Home = 39;

local function key(_key, _state) {
    ::World.State.onKeyInput({
        getKey = @() _key, getState = @() _state, getModifier = @() _key == Shift ? _state : 0
    });
}
// A tap is told by real time, and frames may be faster than 60 a second
local function now() { return ::Time.getRealTimeF(); }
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
    for (local end = now() + 0.5; now() < end;) { key(Shift, 1); yield t.frames(1); }
    t.eq(zoom(), 3.0, "while held");
    key(Shift, 0);
    t.eq(zoom(), 3.0, "released");
});

test("a tap centers the map after a release lost with the keyboard", function (t) {
    ::World.getCamera().Zoom = 3.0;
    for (local end = now() + 0.5; now() < end;) { key(Shift, 1); yield t.frames(1); }
    for (local end = now() + 0.5; now() < end;) yield t.frames(1);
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

// Whether the battle's camera goes to the active actor after these keys, each {key, state, frames}
local function battle(_name, _keys, _goes) {
    test("in battle: " + _name, function (t) {
        ::Tales.toughen();
        // the camera is on its way to the active bro as a turn begins
        foreach (k, v in {went = null, step = 0, away = null, wait = 60}) t.state[k] <- v;
        yield t.battle({entities = ::Tales.thugs(1), player = function (t) {
            local st = t.state, bar = ::Tactical.TurnSequenceBar, bro = bar.getActiveEntity();
            if (bro == null || !bro.isPlayerControlled()) return;
            local camera = ::Tactical.getCamera(), events = ::Tactical.CameraDirector.m.Events;
            if (st.wait > 0) return st.wait--;
            if (st.away == null) {
                camera.setPos(::Tactical.getTileSquare(0, 0).Pos);
                st.away = camera.getPos();
            }
            if (st.step < _keys.len()) {
                local k = _keys[st.step++];
                st.wait = k[2];
                return ::Tactical.State.onKeyInput({
                    getKey = @() k[0], getState = @() k[1], getModifier = @() 0
                });
            }
            local pos = camera.getPos();
            st.went = pos.X != st.away.X || pos.Y != st.away.Y || events.len() != 0;
            ::Tales.killAll();
        }});
        t.eq(t.state.went, _goes);
    });
}

local function held(_frames) {
    local keys = array(_frames, [Shift, 1, 0]);
    keys.push([Shift, 0, 30]);
    return keys;
}

battle("a tap of Shift goes to the active bro", held(5), true);
battle("Shift held for a combo leaves the camera alone", held(600), false);
battle("Shift with another key leaves the camera alone",
       [[Shift, 1, 0], [B, 1, 0], [B, 0, 0], [Shift, 0, 30]], false);
