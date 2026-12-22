// Shared by the tale_refused* tales, after lib/helpers.nut.

::APR <- {};

local function tilesAt(_home, _dist) {
    local tiles = [];
    for (local x = 0; x < 32; x++)
        for (local y = 0; y < 32; y++) {
            local tile = ::Tactical.getTileSquare(x, y);
            if (tile.IsEmpty && tile.getDistanceTo(_home) == _dist) tiles.push(tile);
        }
    return tiles;
}
// What Bertel (alone, a cleared bag, thugs rooted 6 tiles off) holds and has in the bag, each change of it
::APR.gear <- function(_bro) {
    local items = _bro.getItems(), main = items.getItemAtSlot(::Const.ItemSlot.Mainhand);
    return [main == null ? null : main.getID(),
            items.getAllItemsAtSlot(::Const.ItemSlot.Bag).map(@(i) i.getID())];
}
::APR.inHand <- function(_bro, _script) {
    local items = _bro.getItems(), main = items.getItemAtSlot(::Const.ItemSlot.Mainhand);
    if (main != null) items.unequip(main);
    if (_script != null) items.equip(::new(_script));
}
::APR.drop <- function (_bro, _scripts, _dist) {
    foreach (tile in tilesAt(_bro.getTile(), _dist)) {
        local cost = ::Autopilot.walkCost(_bro, tile);
        if (cost == null || !cost.IsComplete || cost.ActionPointsRequired > 5) continue;
        foreach (script in typeof _scripts == "array" ? _scripts : [_scripts])
            ::APT.bag(_bro, script).drop(tile);
        return;
    }
    throw "no tile to drop at";
}
::APR.fights <- function(_t, _setup) {
    ::Tales.toughen(null, true);
    ::APT.probeReset();
    foreach (bro in _t.roster()) if (bro.getName() != "Bertel") bro.m._isIgnored <- true;
    local bertel = ::Tales.byName("Bertel"), log = _t.state.log <- [];
    ::APT.clearBag(bertel);
    local p = _t.state.p <- ::APT.pilot({
        before = function (_e, t) {
            local nav = ::Tactical.getNavigator(), far = tilesAt(bertel.getTile(), 6);
            foreach (i, h in ::Tales.hostiles()) {
                nav.teleport(h, far[i * 3], null, null, false);
                h.getSkills().add(::new("scripts/skills/effects/rooted_effect"));
            }
            _setup(bertel);
        },
        each = function (_st, t) {
            if (::Time.getRound() > 4) { ::Tales.killAll(); return; }
            local now = ::APR.gear(bertel);
            if (log.len() == 0 || ::Tales.repr(log.top()) != ::Tales.repr(now)) log.push(now);
        }});
    return _t.battle({entities = ::Tales.thugs(2), player = p.fn, maxFrames = 30000});
}
::APR.report <- function(_t, _gear) {
    _t.probe("picks", ::APT.autoBehaviors("Bertel").map(@(b) [b.round, b.what]));
    _t.eq(_t.state.log, _gear, "in hand and in the bag");
    _t.eq(_t.state.p.st.stuck, [], "no stuck turn");
}
