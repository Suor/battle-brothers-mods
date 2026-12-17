// ::Live.patch(name, src, methods): a live hotfix till the game restarts, sent by live.py --watch before each patch
if (!("Live" in getroottable())) ::Live <- {Patched = {}};

// Where a method lives besides the prototypes: objects ::new() made copy it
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
    if (::Tactical.isActive())
        foreach (a in ::Tactical.Entities.getAllInstancesAsArray()) add(a);
    try {
        foreach (b in ::World.getPlayerRoster().getAll()) add(b);
        foreach (i in ::World.Assets.getStash().getItems()) if (i != null) r.push(i);
    } catch (e) {}  // no campaign
    return r;
}

// Swaps only the functions the prototype had: a descendant's override or another mod's wrapper stays.
// _more returns other objects to look in.
::Live.patch <- function (_name, _src, _methods, _more = null) {
    if (_name in ::Live.Patched) return "";
    local proto = ::Hooks.BBClass[_src].Prototype, old = {};
    foreach (k, f in _methods) old[k] <- proto[k];
    local swap = function (_o) {
        local n = 0;
        foreach (k, f in _methods)
            if (_o.rawin(k) && _o.rawget(k) == old[k]) {
                _o.rawset(k, f);
                n++;
            }
        return n > 0;
    };
    local protos = 0, objects = 0;
    foreach (c in ::Hooks.BBClass)
        if ("Prototype" in c && c.Prototype != null && swap(c.Prototype)) protos++;
    local all = ::Live.objects();
    if (_more != null) all.extend(_more());
    foreach (o in all) if (swap(o)) objects++;
    ::Live.Patched[_name] <- true;
    return "prototypes " + protos + ", objects " + objects;
}
