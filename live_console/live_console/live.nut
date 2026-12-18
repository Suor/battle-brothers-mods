// ::Live.hook(name, src, fn): a live hotfix written as a Modern Hooks hook, sent by live.py --watch (LIVE.md).
// It wraps the method where new() takes it from and in the objects already made, so it lasts till the game restarts.
::Live.Unwrap <- {};

// A patch's wrapper has src "live:<name>", which the copies new() makes keep, and called with ::Live.Unwrap
// gives back what it wraps
local Layer = @"return function (w, orig) {
    return function (...) {
        if (vargv.len() == 1 && vargv[0] == ::Live.Unwrap) return orig;
        vargv.insert(0, this);
        return w.acall(vargv);
    }
}";

// Objects made before a patch: each holds its own copy of every level of its class
::Live.objects <- function () {
    local r = [];
    local add = function (_actor) {
        r.push(_actor);
        r.extend(_actor.getSkills().m.Skills);
        r.extend(_actor.getItems().getAllItems());
        local agent = _actor.getAIAgent();
        if (agent != null) {
            r.push(agent);
            r.extend(agent.m.Behaviors);
        }
    };
    local unref = function (_o) {
        if (typeof _o == "table") return _o;
        if (typeof _o != "instance") return null;
        try { local t = _o.get(); return typeof t == "table" ? t : null; } catch (e) { return null; }
    };
    // a state and the screens and modules in its m
    local addState = function (_state) {
        local s = unref(_state);
        if (s == null) return;
        r.push(s);
        foreach (v in s.m) {
            local t = unref(v);
            if (t != null && t.rawin("ClassNameHash")) r.push(t);
        }
    };
    if (::Tactical.isActive()) {
        foreach (a in ::Tactical.Entities.getAllInstancesAsArray()) add(a);
        addState(::Tactical.State);
        foreach (o in [::Tactical.TurnSequenceBar, ::Tactical.CameraDirector]) {
            local t = unref(o);
            if (t != null) r.push(t);
        }
    }
    addState(::TooltipScreen);
    try {
        addState(::World.State);
        foreach (b in ::World.getPlayerRoster().getAll()) add(b);
        foreach (i in ::World.Assets.getStash().getItems()) if (i != null) r.push(i);
    } catch (e) {}  // no campaign
    return r;
}

// The tables holding _src's own level: its prototype, the copy in each descendant's prototype under SuperName,
// which new() copies, and the same in the objects
::Live.levels <- function (_src) {
    local hash = ::IO.scriptHashByFilename(_src), r = [];
    local walk = function (_t) {
        // a bounded walk: a chain looping back on itself would hang the game
        for (local t = _t, depth = 0; typeof t == "table" && depth < 30; depth++) {
            if (t.rawin("ClassNameHash") && t.rawget("ClassNameHash") == hash) r.push(t);
            t = t.rawin("SuperName") ? t.rawget(t.rawget("SuperName")) : null;
        }
    };
    foreach (c in ::Hooks.BBClass) if ("Prototype" in c && c.Prototype != null) walk(c.Prototype);
    foreach (o in ::Live.objects()) walk(o);
    return r;
}

// fn(q) sets q.method = @(__original) function (...) {...}, as in a hook; only methods _src has itself.
// Sent again, a patch replaces its own wrappers, so an edited one takes the place of the old.
::Live.hook <- function (_name, _src, _fn) {
    local q = {}.setdelegate({_set = function (k, v) { this.rawset(k, v) }});
    _fn(q);
    local src = "live:" + _name, layer = compilestring(Layer, src).call(getroottable());
    local n = 0, levels = ::Live.levels(_src);
    foreach (t in levels)
        foreach (k, wrap in q) {
            if (!t.rawin(k)) continue;
            local f = t.rawget(k);
            if (typeof f == "function" && f.getinfos().src == src) f = f.call(t, ::Live.Unwrap);
            t.rawset(k, layer(wrap(f), f));
            n++;
        }
    return format("%s: %d methods in %d tables", _src, n, levels.len());
}

// Methods to replace outright: _methods = {name = function (...) {...}}
::Live.patch <- function (_name, _src, _methods) {
    local constant = @(_f) @(_) _f;
    return ::Live.hook(_name, _src, function (q) {
        foreach (k, f in _methods) q[k] = constant(f);
    });
}

// A mod's hook file sent as is after `local mod = ::Live.mod("<name>")`
::Live.mod <- function (_name) {
    local res = [];
    return {
        Result = res
        hook = function (_src, _fn) { res.push(::Live.hook(_name, _src, _fn)); }
        queue = function (...) { vargv[vargv.len() - 1](); }
    };
}
